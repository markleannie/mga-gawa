# DevOps Deployment Dashboard

Self-hosted dashboard for deploying Laravel/Symfony-style applications to remote
Docker hosts over SSH: applications, servers, containers, deployments, rollbacks,
health checks, GitHub webhook triggers, audit logs, notifications, and RBAC.

- `backend/` — Laravel 12 REST API (PHP 8.3), Sanctum cookie auth, Redis queue
- `frontend/` — React 18 + TypeScript + Vite + Tailwind SPA
- `docker/` — PHP-FPM and nginx images (the nginx image builds the SPA in a Node stage), plus `backup/` and its integration test
- `nginx/` — reverse proxy and static asset serving
- `dev.sh` / `Makefile` — task runner for the commands below

## Requirements

Docker with the Compose plugin, and Node 22 + PHP 8.3 (with `sqlite`, `pcntl`)
if you want to run the app or the test suite outside containers.

## Getting started

```bash
./dev.sh init   # writes .env and fills in APP_KEY + DB/Redis passwords
./dev.sh up     # build and start the stack
```

`./dev.sh` wraps the common Docker Compose and container-test commands; run
`./dev.sh help` for the full list, or `make <target>` if you have `make`
installed (the Makefile just forwards to `dev.sh`). If you prefer to do it by
hand, copy `.env.example` to `.env`, set `APP_KEY` and the three password
variables, then run `docker compose up -d --build`.

The app is served on <http://localhost:8080>. Only nginx publishes a port;
MySQL and Redis stay on the internal Compose network and both require passwords.

Migrations run automatically in the `migrate` service before the app starts, and
the three RBAC roles are seeded there too — a role is a foreign key target for
every user row, so they are created on every boot regardless of `SEED_DEMO`.

### Create the first administrator

There is no self-service signup: this dashboard runs shell commands on remote
hosts and mounts the Docker socket, so accounts stay admin-provisioned. On a
fresh install that leaves nobody able to sign in, so create the first admin
directly:

```bash
docker compose exec app php artisan app:create-admin
```

It prompts for the name, email, and password. Pass `--name`, `--email`,
`--password`, and `--role` for unattended use. If you lose access to an existing
account, the same command with `--force` resets its password:

```bash
docker compose exec app php artisan app:create-admin \
  --name=Ops --email=ops@example.com --force
```

Passwords must be at least 12 characters and mix cases, numbers, and symbols.
Once an admin exists, everyone else is created from **Users** in the dashboard.

### Demo data

Demo users and applications are **not** seeded by default, because they use
known passwords. To opt in:

```bash
SEED_DEMO=true docker compose up -d
```

This creates `admin@demo.local` / `ChangeMeAdmin!23` (plus `developer@` and
`viewer@` equivalents) and three fake applications. Change or delete these
accounts before exposing the dashboard.

## Local development

Run the API and SPA on the host, with containers for MySQL and Redis only:

```bash
docker compose up -d mysql redis

cd backend
cp .env.example .env && php artisan key:generate
composer install
php artisan migrate
php artisan serve            # http://127.0.0.1:8000

cd ../frontend
npm install
npm run dev                  # http://localhost:5173, proxies /api to :8000
```

## Tests and checks

```bash
./dev.sh test           # backend PHPUnit + frontend Vitest/lint/build + backup scripts
./dev.sh lint           # backend Pint + Larastan + frontend ESLint + shellcheck
```

The backup and restore scripts have their own suite, `./dev.sh test-scripts`. It
starts a throwaway MySQL container and asserts that a dump really contains the
data, that a dump which cannot run fails loudly *and archives nothing*, and that
restore refuses a truncated archive or a valid gzip file that is not a dump —
before replaying a good one and checking the rows come back. Both scripts can fail
in the one way tests must catch: silently.

`./dev.sh lint-scripts` runs shellcheck over `dev.sh` and everything in
`docker/`, in a container, since the host has no shell tooling.

The backend suite must not run inside the `app` service: that service loads the
live `.env`, and its real MySQL/Redis environment variables take precedence over
`phpunit.xml`. `./dev.sh test-backend` therefore runs PHPUnit in a throwaway
container from the same image. Run the individual commands on the host only if
you have PHP 8.3 with `sqlite`:

```bash
cd backend  && php artisan test          # PHPUnit, sqlite in-memory
cd backend  && vendor/bin/pint --test     # formatting
cd backend  && vendor/bin/phpstan analyse --memory-limit=1G   # static analysis
cd frontend && npm test                  # Vitest
cd frontend && npm run lint              # ESLint
cd frontend && npm run build             # typecheck + production build
```

CI runs the same commands in `.github/workflows/tests.yml`, with the three
GitHub Actions pinned to commit SHAs so a retagged upstream release cannot
change what CI executes. Dependabot (`.github/dependabot.yml`) opens the
updates instead, grouped so that Laravel and the Vite/Rollup families move as a
unit rather than one PR per package. A third job covers the shell scripts: it
runs shellcheck and the backup/restore integration test against a real MySQL,
which no PHP or JS assertion can cover.

Larastan runs at level 3 as a hard gate, with no broad error suppressions.
Model relationships declare their related types, cast properties have explicit
annotations where needed, and resources identify the models they wrap.

The `--memory-limit=1G` is required: `php.ini` in the image caps memory at
128M, which is not enough for PHPStan's parallel worker to boot the framework.

## Deployment flow

1. `POST /api/applications/{id}/deploy` (or a GitHub webhook) creates a
   `queued` deployment and dispatches `RunDeploymentJob` after commit.
2. Requests lock the application row to prevent competing deploys and rollbacks.
   The job atomically claims a queued record; duplicate or expired jobs do nothing.
3. Checkout of the queued SHA (or the saved branch tip for a manual deploy),
   optional allowlisted tests, `docker compose up`, and readiness verification
   run in order. Readiness retries within `READINESS_WINDOW_SECONDS` (default 60).
4. On success the deployment records its commit and image tag and updates the
   application's current version. On failure the real error message is stored on
   the deployment, written to `deployment_logs`, and the job is recorded in
   `failed_jobs`.
5. Rollback restores the image tag of the deployment preceding the one you
   select. Historical deployments keep their status, so rollback can be repeated.

### Automatic rollback

`docker compose up` replaces the running container, so by the time the readiness
check runs the previous version is already gone. If that check fails, the runner
queues its own rollback of the last known good image rather than leaving the
broken version serving with only a log line as recourse. It appears in the
deployment list like any other rollback, with `trigger_source` `rollback` and no
human actor.

Only a failed readiness check triggers this. A test or `compose up` failure
happens before the container is replaced, so the deployed version is still
healthy and a rollback would achieve nothing. Set
`AUTO_ROLLBACK_ON_FAILURE=false` to turn the behaviour off, and
`CHECK_LEAKED_PASSWORDS=true` to add a Have I Been Pwned lookup to every account
write (requires outbound internet).

### Image references

`applications.image_repository` holds the bare repository (for example
`ghcr.io/acme/api`) and each deployment gets its own tag, stored on
`deployments.image_tag`. `applications.docker_image` records what is currently
running. Tags are never appended to an already-tagged reference.

## Configuration

All settings live in `.env`. See `.env.example` for the full list; the ones that
matter most:

| Variable | Purpose |
| --- | --- |
| `DEPLOY_ROOT` | Remote directory all deployment paths must sit under (default `/opt/apps`) |
| `SERVER_DRIVER` | `ssh` for real hosts, `local` for the local Docker socket, `fake` for tests |
| `DOCKER_SOCKET` | Socket path used by the `local` driver |
| `GITHUB_WEBHOOK_MAX_AGE` | Replay window in seconds for webhook delivery IDs |
| `SANCTUM_STATEFUL_DOMAINS` | Origins allowed to use cookie auth |
| `TRUSTED_PROXIES` | CIDRs allowed to set `X-Forwarded-*` (defaults to loopback) |
| `NOTIFICATION_CHANNELS` | Where platform events go: `database`, `mail`, `slack` (default `database`) |
| `SLACK_WEBHOOK_URL` | Incoming webhook for the `slack` channel; empty disables it |
| `BACKUP_INTERVAL_SECONDS` | How often the `backup` service dumps (default 86400) |

## Notifications

Deployments, health checks, container state, and rollbacks raise platform events.
They are stored in the database and shown under **Settings → Notifications** by
default, which means a failed deploy is only visible to someone already looking
at the dashboard. Two more channels are available and both are opt-in:

```bash
NOTIFICATION_CHANNELS=database,mail,slack
SLACK_WEBHOOK_URL=https://hooks.slack.com/services/T000/B000/XXXX
```

- `database` — the in-app inbox. Always safe to enable.
- `mail` — a plain message with a link into the deployment or application. It
  honours `MAIL_MAILER`, which is `log` by default, so a message only reaches a
  real inbox once a transport is configured.
- `slack` — a Slack-compatible incoming webhook (Mattermost and similar servers
  accept the same payload), with a link back into the dashboard. A webhook that
  is unreachable is logged as a warning and never fails the job that raised the
  event.

Unknown channel names are ignored rather than passed to the notification sender,
which would throw inside the deployment job that raised the event. Active
channels are listed on the admin-only Settings page; the webhook URL itself is
never returned by the API.

## GitHub integration

Register a repository webhook pointing at `POST /api/webhooks/github`, set the
same secret on GitHub and on the application's integration record, and enable it.
The processor verifies the `X-Hub-Signature-256` HMAC, rejects replayed delivery
IDs, and only deploys on a `push` to the configured branch or a `workflow_run`
that concluded `success`. Branch deletions and other branches are ignored.

## Scheduled work

`php artisan schedule:work` runs:

- health checks every minute (each application honours its own `health_check_interval`)
- container snapshot sync and server metrics every five minutes
- `model:prune` daily for `health_checks`, `deployment_logs`, and `audit_logs`

## Backups

The `backup` service dumps **every** database in the MySQL instance into
`./backups` when it starts and then every `BACKUP_INTERVAL_SECONDS` (default a
day), pruning dumps older than `BACKUP_RETENTION_DAYS` (default 14). One-shot
commands, both of which start MySQL if the stack is down:

```bash
./dev.sh backup                      # immediate dump
./dev.sh restore 20261003-005009.sql.gz   # replay a dump (destructive, no prompt)
```

Each dump is written to a temp file, checked for SQL content, gzipped, verified
with `gzip -t`, and only then renamed into place — so an interrupted or failed
run can never leave a truncated archive that looks like a good backup. A dump
that comes back empty (MySQL still starting, say) is treated as a failure, not a
small backup, and is retried after `BACKUP_RETRY_SECONDS` (default 300) instead
of a whole interval later.

`restore` decompresses and sanity checks the archive before replaying it, for
the same reason: a truncated dump discovered halfway through is not recoverable.
Note that a restore is a **merge**, not a rewind. `mysqldump --all-databases`
emits `CREATE DATABASE IF NOT EXISTS` and `DROP TABLE IF EXISTS` per table, so
the tables in the dump are overwritten while anything added since the dump was
taken survives. To go all the way back, restore into a fresh MySQL volume.

`./backups` is a gitignored directory on the same host as the database, so it is
not an off-host copy: move it to object storage or another machine if the host
itself is the thing you are protecting against.

## Operations notes

- The queue worker runs with `--tries=1` on purpose: a retry would re-run a
  half-applied deployment. Failures land in `failed_jobs` for manual review.
- `REDIS_QUEUE_RETRY_AFTER` must stay above the worker `--timeout`, or long
  deployments are released back to the queue while still running.
- Mounting `/var/run/docker.sock` gives container start/stop access equivalent
  to host root. Only mount it for the `local` driver on a trusted host.
- SSH private keys, GitHub tokens, and webhook secrets are encrypted at rest and
  never returned by the API.
- `GET /api/ready` reports database, cache/Redis, and queue-backend readiness
  (HTTP 503 when degraded); `GET /up` only proves PHP-FPM is alive. The deploy
  workflow gates on `/api/ready`. A reachable queue is not a live worker — an
  empty queue looks the same either way — so the dashboard warns when a
  deployment has sat in `queued` longer than `QUEUE_STALL_SECONDS` (default 300).
- nginx sends a Content-Security-Policy that allows only this origin plus the
  Google Fonts stylesheet and font files the SPA loads. Anything else —
  an injected `<script>`, a third-party asset — cannot run with the session
  cookie that makes deploys possible. `style-src` keeps `'unsafe-inline'`
  because React sets style attributes; `script-src` does not need it. If you add
  a CDN, an analytics tag, or an external avatar host, widen the policy in
  `nginx/default.conf` deliberately rather than loosening `script-src`.
- `./backups` holds the dumps on the same host as the database; see
  [Backups](#backups).
- `APP_KEY` is left blank in `.env.example` on purpose. `./dev.sh init` generates
  a real one; a committed key would let anyone decrypt session cookies and
  `deploy_env_encrypted` values.
- Every service caps CPU/memory and rotates its json-file logs (10 MB × 3) so a
  single service cannot exhaust the host.
## Recovery and deployment reliability

A webhook deployment checks out its exact SHA in detached HEAD mode. The SSH
host key is checked before authentication. Manual deployments use the saved
branch, and their recorded SHA is the code actually built. Application settings
can change while a job is waiting without redirecting it to another branch.

Queue dispatch failures and worker failure callbacks persist a failed status.
`deployments:reconcile` runs every minute, expiring queued records older than an
hour and running records older than 35 minutes. Configure longer deadlines with
`QUEUED_EXPIRY_SECONDS` and `RUNNING_EXPIRY_SECONDS`; their minimums protect jobs
within the worker's 30-minute timeout and 1900-second queue reservation. Expired
jobs cannot execute later. A timeout does not prove a remote command stopped:
inspect the host before retrying. The queue service has a 31-minute graceful
shutdown window so a normal deployment can finish during a stack update. The
scheduler uses Docker init so shutdown signals reach its PHP process.

Redis uses a named volume and AOF with an every-second fsync policy. This survives
container recreation; a sudden host failure can still lose the latest second of
writes. Database and queue delivery are separate systems, so inspect failed or
expired records instead of automatically replaying deployments.

Additional checks, all through Docker:

```bash
./dev.sh test-integration  # disposable MySQL concurrency, Redis, real SSH and Docker
./dev.sh test-e2e          # real SPA/API login, two deploys, rollback and MFA recovery
./dev.sh test-offsite      # encrypted snapshot, integrity check and staged restore
```

The integration daemon is isolated Docker-in-Docker; its test container needs
privileged mode. None of these tests mount the host Docker socket or use the live
stack's database. CI runs these checks, and deployment waits for all checks on the
same revision. To enable deployment, set `DEPLOY_ENABLED=true` as a GitHub
repository variable and provide `DEPLOY_HOST`, `DEPLOY_USER`, `DEPLOY_SSH_KEY`,
`DEPLOY_PATH`, and `DEPLOY_HOST_FINGERPRINT` as production environment secrets.
Actions are pinned to commit SHAs. Production deployments are serialized and
check out the tested revision rather than pulling an advancing branch.

## Two-factor authentication

Open **Profile → Two-factor authentication**, enter your account password, and
add the displayed setup key to an authenticator. Confirm its six-digit code to
activate protection. Save the recovery codes privately; each is single use.
Login accepts an authenticator code or a recovery code alongside your password.
Disabling protection or replacing recovery codes requires your password and a
valid second factor. Pending enrollment does not block login.

Production requires enrollment for admins and developers before accessing the
rest of the dashboard. Profile and sign-out remain accessible. Development can
opt into this with `REQUIRE_PRIVILEGED_MFA=true`.

If all factors are lost, a host administrator can reset the password and MFA
explicitly, then enroll again. Password-only recovery keeps existing MFA intact:

```bash
./dev.sh prod-admin --name=Ops --email=ops@example.com --force --reset-two-factor
```

The password is prompted privately. Registration remains closed.

## HTTPS production setup

The development stack remains available at `http://localhost:8080`. Use the
standalone production file once you have a domain whose DNS points to the host
and ports 80/443 are reachable:

```bash
./dev.sh init
# Set DASHBOARD_DOMAIN and ACME_EMAIL in .env; keep APP_KEY and passwords stable.
./dev.sh prod-build
./dev.sh prod-up
./dev.sh prod-admin
```

Caddy obtains and renews certificates and sends HSTS. nginx is internal-only;
its production config forwards HTTPS correctly to Laravel. Production derives
application URL, cookie-auth domain, frontend URL and CORS origin from
`DASHBOARD_DOMAIN`, forces secure cookies, disables debug/demo seeding, and
requires privileged MFA. Caddy's certificate state and app storage have named
volumes. Do not expose nginx separately or combine the production and development
Compose files. The production backend image includes locked dependencies without
development packages, runs as `www-data`, and has no backend source bind mount or
Docker socket. Production servers must use SSH.

Production and development use separate Compose filenames but the default
project name can coincide. When running both on one machine, use distinct
`COMPOSE_PROJECT_NAME` values and distinct networks/subnets. Before moving an
existing installation to production, take a verified backup; recover uploaded
files into the production `app_storage` volume and preserve the original
`APP_KEY`. MySQL/Redis volumes belong to the chosen Compose project. A missing
application key fails startup rather than generating incompatible temporary keys.

For manual production maintenance:

```bash
docker compose -f docker-compose.production.yml exec app php artisan app:ready
docker compose -f docker-compose.production.yml logs --tail=100 queue scheduler
```

## Encrypted off-host recovery snapshots

Local SQL dumps use mode `0600`. The optional restic service encrypts a recent
verified dump together with application storage and `.env` (including the key
needed to decrypt stored credentials). Configure a remote repository; the sample
uses an S3-compatible endpoint:

```bash
cp .env.backup.example .env.backup
mkdir -p .secrets
# Write a strong unique password into .secrets/restic_password with your editor.
chmod 600 .env.backup .secrets/restic_password
# Set RESTIC_REPOSITORY and remote access credentials in .env.backup.
./dev.sh offsite-init
./dev.sh offsite-backup
./dev.sh offsite-check
```

Keep a separate offline copy of the restic password. It is not stored inside its
own encrypted repository. Enable scheduled uploads with:

```bash
docker compose -f docker-compose.production.yml --profile offsite up -d offsite
```

An upload requires a dump less than two days old and checks repository integrity
after uploading. Failed uploads retry after five minutes. Snapshots are retained
until an operator deliberately expires them; local dump retention does not
remove remote recovery history. This repository contains setup templates only:
no domain, remote account, or backup destination is assumed.

To recover, first restore into staging without touching live data:

```bash
./dev.sh offsite-restore latest
```

Inspect `./recovery/backups/` and `./recovery/recovery/` privately. Restore the saved
`dashboard.env` as `.env` on the recovery host, preserve its `APP_KEY`, restore
storage into the production `app_storage` volume, and build/start the production
stack. Pause queue/scheduler while replaying SQL. The database restore is a merge
with per-table replacement, not a complete instance rewind:

```bash
docker compose -f docker-compose.production.yml stop queue scheduler
# Copy the selected recovered SQL archive into ./backups, then:
docker compose -f docker-compose.production.yml run --rm backup /backup/restore.sh DUMP.sql.gz --yes
docker compose -f docker-compose.production.yml run --rm migrate
docker compose -f docker-compose.production.yml up -d queue scheduler
docker compose -f docker-compose.production.yml exec app php artisan app:ready
```

Verify login, decryption of stored credentials, application files and deployment
history before allowing new deployments. Database dumps and storage are captured
at different moments; schedule recovery snapshots during a quiet period if your
application needs cross-resource consistency. See [Redis persistence](https://redis.io/docs/latest/management/persistence/),
[Caddy reverse proxy configuration](https://caddyserver.com/docs/caddyfile/directives/reverse_proxy),
and [restic recovery](https://restic.readthedocs.io/en/stable/050_restore.html) for
provider configuration and durability details.

### Upgrade an existing development stack without losing Redis data

Set `SEED_DEMO=false` in `.env` before upgrading so repeat seeding cannot reset
existing demo-account passwords.

The previous Compose configuration did not manage a named Redis volume. Before
its first recreation under the new configuration, preserve its data while
workers are paused. These commands keep credentials inside the container:

```bash
docker compose stop app queue scheduler
docker compose exec -T redis sh -c 'REDISCLI_AUTH="$REDIS_PASSWORD" redis-cli SAVE'
docker compose cp redis:/data ./redis-recovery
docker compose stop redis
docker compose create redis
docker compose run --rm --no-deps -v "$PWD/redis-recovery:/import:ro" --entrypoint sh redis -c 'cp -a /import/. /data/'
# Load the old RDB first, then convert it to AOF before the new service starts.
docker compose run -d --no-deps --name dashboard-redis-migration --entrypoint sh redis -c 'exec redis-server --appendonly no --requirepass "$REDIS_PASSWORD"'
docker exec dashboard-redis-migration sh -c 'REDISCLI_AUTH="$REDIS_PASSWORD" redis-cli CONFIG SET appendonly yes'
docker exec dashboard-redis-migration sh -c 'REDISCLI_AUTH="$REDIS_PASSWORD" redis-cli INFO persistence'
# Wait for aof_rewrite_in_progress:0, aof_rewrite_scheduled:0,
# aof_last_bgrewrite_status:ok, and aof_base_size greater than zero.
docker stop dashboard-redis-migration
docker rm dashboard-redis-migration
./dev.sh up
```

Do this once before updating Redis. Starting with AOF enabled against only an
RDB file can skip the old snapshot; the conversion step preserves existing keys. `redis-recovery` is ignored by Git and image
builds; remove it after verifying sessions and queued jobs. The additive MFA
migration runs through the migration service when the updated stack starts.
