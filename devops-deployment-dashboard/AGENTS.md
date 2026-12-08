# AGENTS.md

Durable notes for AI agents (and humans) working in this repo. Feature docs and
configuration live in `README.md`.

## What this is

Self-hosted DevOps deployment dashboard: a Laravel 12 REST API (`backend/`) plus a
React + TypeScript + Vite SPA (`frontend/`), run with Docker Compose and fronted by
nginx. Applications, servers, containers, deployments, rollbacks, health checks,
GitHub webhooks, audit logs, notifications, and RBAC.

## Environment

- The host has **no `php`, `node`, `make`, or `gh`**. Only Docker (29.x) with the
  Compose plugin (2.x). Build and test through containers.
- Task runner is the source of truth: `./dev.sh <command>` (`./dev.sh help`). The
  `Makefile` just forwards to it for people who have `make`.
- `.env` is gitignored and local-only. `SEED_DEMO=true` creates demo users with
  known passwords — never enable it in production.
- Git remote: `git@github.com:pankayke/Devops-dashboard.git` over SSH
  (`~/.ssh/id_ed25519`). Never force-push.

## Common commands

```bash
./dev.sh up              # build + start the stack, prints the URL
./dev.sh test            # backend + frontend + shell-script suites
./dev.sh test-backend    # PHPUnit in an isolated container
./dev.sh test-frontend   # Vitest + lint + build in a throwaway Node container
./dev.sh test-scripts    # backup/restore against a throwaway MySQL
./dev.sh lint            # Pint + Larastan + ESLint + shellcheck
./dev.sh stan            # Larastan alone
./dev.sh lint-scripts    # shellcheck over dev.sh and docker/
./dev.sh logs <service>  # follow logs
./dev.sh shell           # shell into the app container
```

## Testing conventions

- Backend tests **must** run via `./dev.sh test-backend` (a throwaway container from
  `devops-dashboard-app:local`). Do **not** use `docker compose exec app php artisan
  test`: the app service's live `.env` (MySQL/Redis) overrides `phpunit.xml` and
  breaks 13 tests. `phpunit.xml` forces sqlite `:memory:`, array cache, and
  `SERVER_DRIVER=fake`.
- Frontend tests run in `node:22-alpine` with `npm ci` into a named volume.
- Shell scripts (`dev.sh`, `docker/`) are checked with shellcheck in the
  `koalaman/shellcheck` container; `docker/backup/test.sh` exercises the backup
  and restore scripts against its own MySQL container. Keep its scratch
  directory inside the repo (`mktemp -d "$ROOT/..."`): some sandboxes and remote
  Docker daemons do not share host paths from outside the project into a
  container, and the test would then assert against an empty directory.

## Conventions

- Backend formatting: Pint (`./dev.sh lint-backend`). Static analysis: Larastan
  level 3 (`./dev.sh stan`), a hard CI gate. Frontend: ESLint.
- Larastan needs `--memory-limit=1G`; the image's php.ini caps at 128M.
  Level 3 passes with no broad ignores. Keep relation generics, resource mixins,
  and cast-property annotations accurate; do not add broad suppressions.
- GitHub Actions are pinned to commit SHAs (Dependabot updates them). Keep it
  that way: `setup-php@v2` is an *annotated* tag, so resolve it one hop further
  to the commit, not the tag object.
- Do not add code comments unless they explain a non-obvious decision; match the
  existing style.
- Only commit or push when asked.
- Secrets (SSH keys, GitHub tokens, webhook secrets, `deploy_env_encrypted`) are
  encrypted at rest; never log or return them.

## Architecture notes

- Deployment flow: `RunDeploymentJob`/`RollbackRunner` call a driver in
  `app/Services/Drivers/` (`ssh`, `local`, `fake`). Path/name/tag validation lives in
  `app/Services/PathGuard.php`; `test_command` is allowlisted in the Store requests.
- **Registration is closed on purpose.** The app runs shell commands on remote hosts
  and mounts the Docker socket, so accounts are admin-provisioned. The first admin
  comes from `php artisan app:create-admin` (`./dev.sh admin`); do not add a
  self-signup endpoint without revisiting that.
- `RoleSeeder` runs unconditionally in `docker/php/entrypoint.sh`, not behind
  `SEED_DEMO`: `users.role_id` is a NOT NULL foreign key, so an empty `roles`
  table means no account can be created at all.
- A failed post-deploy readiness check auto-queues a rollback
  (`AUTO_ROLLBACK_ON_FAILURE`). It must run *after* the deployment is persisted as
  failed, because `RollbackService` refuses to queue while one is in flight.
  Only the readiness check qualifies — every earlier failure happens before
  `composeUp` replaces the container.
- Webhook replay protection uses the cache (`CACHE_STORE`); a multi-instance deploy
  needs a shared store (Redis).
- nginx is the only published port (`8080:80`). It proxies `/api`, `/sanctum`, `/up`
  to php-fpm and serves the SPA, and rewrites `X-Forwarded-*` so client headers
  cannot be spoofed. That rewrite is why the `auth` rate limiter keys on the
  submitted email as well as the IP: every client shares one `$remote_addr`.
- `/api/ready` checks the database, cache/Redis, and the queue backend (503 when
  degraded); `/up` is liveness-only. The deploy workflow gates on `app:ready`, which uses the same checks.
  A reachable queue is not a live worker, so stalled deployments are reported by
  `/api/dashboard` instead.
- Password rules live in one place, `app/Support/PasswordPolicy.php`. Compose
  before adding another `min:12`: length alone accepts `aaaaaaaaaaaa`.
- Platform events go to `config('devops.notification_channels')`, validated
  against a known list: an unrecognised name would make the notification sender
  throw inside the deployment job that raised the event. `slack` is a hand-rolled
  channel (`app/Notifications/Channels/SlackWebhookChannel.php`) that logs and
  swallows webhook failures rather than pushing retries into `failed_jobs`.
- nginx sends a Content-Security-Policy (`nginx/default.conf`). The only external
  origins allowed are the Google Fonts stylesheet and font files. Widen it
  deliberately if a feature needs another origin; never add `'unsafe-inline'` to
  `script-src`.
- The `backup` service (`docker/backup/*.sh`) dumps all databases into
  `./backups`. In a `cmd | cmd` pipeline `/bin/sh` reports the *last* status, so
  a failed `mysqldump` used to write a valid-but-empty archive that `gzip -t`
  accepted. Both scripts stage to a file first and sanity check it; keep it that
  way rather than piping straight into `gzip`/`mysql`. Also note a restore merges
  (per-table `DROP TABLE IF EXISTS`), it does not rewind.
- `.env.example` ships a blank `APP_KEY` and blank DB/Redis passwords on purpose.
- Compose pins the network to `172.30.0.0/24`; `TRUSTED_PROXIES` must match it.

## Product name

The canonical name is **DevOps Deployment Dashboard** (`APP_NAME` in `.env.example`).
Keep `frontend/src/constants.ts` (`APP_NAME`), `frontend/index.html` `<title>`,
login/404/sidebar, `config/app.php`, and the README in lockstep.

## Production and integration checks

- `docker-compose.production.yml` is standalone: immutable images, SSH-managed
  servers, no Docker socket, Caddy TLS, secure cookies, and mandatory MFA for
  admins/developers. Do not combine it with the development Compose file.
- `./dev.sh test-integration` creates disposable MySQL/Redis/SSH and a privileged
  Docker-in-Docker daemon. It tests real git checkout, Compose rollback,
  concurrent queue requests, and Redis recreation without using the host socket.
- `./dev.sh test-e2e` creates a disposable SQLite/fake-driver stack and tests the
  real browser, cookie/CSRF authentication, deploy/rollback, and MFA recovery.
- `./dev.sh test-offsite` checks encrypted restic snapshots and staged recovery.
  The offsite service is opt-in and needs `.env.backup` plus
  `.secrets/restic_password`. Keep encryption passwords outside the repository.
- Reconciliation expires abandoned jobs after conservative deadlines. A worker
  timeout can leave remote processes running: inspect the host before retrying.
- Fortify supplies MFA primitives, but its routes are disabled to preserve closed
  registration and the existing API envelope. Enrollment is confirmed before
  enforcement. MFA secrets/recovery codes remain hidden and encrypted.

## Roadmap / next steps

1. Activate production TLS when a domain exists, and configure an off-host
   encrypted backup repository. Setup and recovery instructions are in README.md.
2. Raise Larastan beyond level 3 as a separate typing improvement.
3. Tailwind v4 migration remains a separate change. Existing frontend dependency
   advisories should be checked with a current audit before choosing that upgrade.
