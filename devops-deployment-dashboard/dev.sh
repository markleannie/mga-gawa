#!/usr/bin/env bash
#
# DevOps Deployment Dashboard — task runner.
#
# Usage: ./dev.sh <command> [args]
# Run `./dev.sh help` for the command list.
#
# The Makefile targets simply forward to this script, so make is optional.

set -euo pipefail
cd "$(dirname "$0")"

COMPOSE=(docker compose)
APP_IMAGE="devops-dashboard-app:local"
NODE_IMAGE="node:22-alpine"
NODE_VOLUME="dashboard_node_modules"
SHELLCHECK_IMAGE="koalaman/shellcheck:stable"
# Everything the PHP and JS suites never see: the backup and restore scripts.
SHELL_SCRIPTS=(
  dev.sh
  docker/backup/backup.sh
  docker/backup/restore.sh
  docker/backup/loop.sh
  docker/backup/test.sh
  docker/backup/offsite.sh
  docker/backup/test-offsite.sh
  docker/backup/offsite-loop.sh
  docker/integration/test.sh
  docker/integration/start.sh
  docker/e2e/start.sh
  docker/php/entrypoint.sh
)

log() { printf '\033[36m==>\033[0m %s\n' "$*"; }
die() { printf '\033[31merror:\033[0m %s\n' "$*" >&2; exit 1; }

need_docker() {
  command -v docker >/dev/null 2>&1 || die "docker is not installed."
  docker compose version >/dev/null 2>&1 || die "docker compose plugin is not available."
}

cmd_init() {
  if [ -f .env ]; then
    log ".env already exists; leaving it untouched."
    return 0
  fi
  [ -f .env.example ] || die ".env.example is missing."
  cp .env.example .env
  local key db root redis
  key="base64:$(openssl rand -base64 32 | tr -d '\n')"
  db="$(openssl rand -hex 24)"
  root="$(openssl rand -hex 24)"
  redis="$(openssl rand -hex 24)"
  sed -i "s|^APP_KEY=.*|APP_KEY=${key}|" .env
  sed -i "s|^DB_PASSWORD=.*|DB_PASSWORD=${db}|" .env
  sed -i "s|^DB_ROOT_PASSWORD=.*|DB_ROOT_PASSWORD=${root}|" .env
  sed -i "s|^REDIS_PASSWORD=.*|REDIS_PASSWORD=${redis}|" .env
  log "Wrote .env with a generated APP_KEY and DB/Redis passwords."
}

cmd_url() {
  printf 'Dashboard: http://localhost:8080\n'
  printf 'No accounts exist on a fresh install. Create the first admin with:\n'
  printf '  docker compose exec app php artisan app:create-admin\n'
  printf 'Demo login: admin@demo.local / ChangeMeAdmin!23  (only if SEED_DEMO=true)\n'
}

cmd_up() {
  need_docker
  cmd_init
  mkdir -p backups
  "${COMPOSE[@]}" up -d --build
  "${COMPOSE[@]}" ps
  cmd_url
}

cmd_down() {
  need_docker
  "${COMPOSE[@]}" down
}

cmd_restart() {
  need_docker
  "${COMPOSE[@]}" restart app queue scheduler nginx
}

cmd_build() {
  need_docker
  "${COMPOSE[@]}" build
}

cmd_ps() {
  need_docker
  "${COMPOSE[@]}" ps
}

cmd_logs() {
  need_docker
  "${COMPOSE[@]}" logs -f "${1:-}"
}

cmd_shell() {
  need_docker
  "${COMPOSE[@]}" exec app sh
}

cmd_migrate() {
  need_docker
  "${COMPOSE[@]}" exec app php artisan migrate --force
}

cmd_admin() {
  need_docker
  # Interactive prompt unless every value is passed, so both a first setup and
  # a scripted recovery use the same command.
  "${COMPOSE[@]}" exec app php artisan app:create-admin "$@"
}

cmd_seed() {
  need_docker
  "${COMPOSE[@]}" exec app php artisan db:seed --force
}

# One-shot backup/restore. The `backup` compose service already dumps on a
# schedule; these are for an immediate snapshot or a recovery. `run` starts
# MySQL if it is not running, so a backup works when the stack is down.
#
# ./backups is created here rather than left to Docker: Docker makes a missing
# bind-mount directory root-owned, which leaves the host user unable to delete
# the dumps it just wrote.
cmd_backup() {
  need_docker
  mkdir -p backups
  "${COMPOSE[@]}" run --rm backup /backup/backup.sh
}

cmd_restore() {
  need_docker
  if [ -z "$1" ]; then
    log "usage: ./dev.sh restore <dump.sql.gz>"
    return 1
  fi
  "${COMPOSE[@]}" run --rm backup /backup/restore.sh "$1" --yes
}

cmd_fresh() {
  need_docker
  "${COMPOSE[@]}" exec app php artisan migrate:fresh --seed --force
}

# Backend tests and lint run in a throwaway container rather than `compose exec`
# into the app service: the service carries the live .env (MySQL/Redis), and
# those real environment variables would take precedence over phpunit.xml.
ensure_app_image() {
  need_docker
  if ! docker image inspect "$APP_IMAGE" >/dev/null 2>&1; then
    log "Building $APP_IMAGE (first run only)..."
    docker build --target development -t "$APP_IMAGE" -f docker/php/Dockerfile .
  fi
}

run_backend() {
  ensure_app_image
  docker run --rm --entrypoint php \
    -v "$PWD/backend:/var/www/html" -w /var/www/html \
    "$APP_IMAGE" "$@"
}

cmd_test_backend() {
  run_backend artisan test "$@"
}

cmd_lint_backend() {
  run_backend vendor/bin/pint --test
}

# The image's php.ini caps memory at 128M, which is not enough for PHPStan's
# parallel worker to boot the framework.
cmd_stan() {
  ensure_app_image
  docker run --rm --entrypoint php \
    -v "$PWD/backend:/var/www/html" -w /var/www/html \
    "$APP_IMAGE" vendor/bin/phpstan analyse --memory-limit=1G "$@"
}

cmd_test_frontend() {
  need_docker
  docker run --rm -v "$PWD/frontend:/app" -v "$NODE_VOLUME:/app/node_modules" -w /app "$NODE_IMAGE" \
    sh -c "npm ci && npm test && npm run lint && npm run build"
}

# Spins up a throwaway MySQL container to prove a dump is real and that a broken
# dump or restore fails loudly. Both scripts can go wrong silently, which no PHP
# or JS assertion would notice.
cmd_test_scripts() {
  need_docker
  ./docker/backup/test.sh
}

cmd_lint_frontend() {
  need_docker
  docker run --rm -v "$PWD/frontend:/app" -v "$NODE_VOLUME:/app/node_modules" -w /app "$NODE_IMAGE" \
    sh -c "npm ci && npm run lint"
}

cmd_lint_scripts() {
  need_docker
  # The image has no shellcheck and the host has no PHP/Node toolchain, so this
  # runs in its own container against the same paths CI checks.
  docker run --rm -v "$PWD:/mnt" -w /mnt "$SHELLCHECK_IMAGE" "${SHELL_SCRIPTS[@]}"
}

cmd_test() {
  cmd_test_backend
  cmd_test_frontend
  cmd_test_scripts
}

cmd_lint() {
  cmd_lint_backend
  cmd_stan
  cmd_lint_frontend
  cmd_lint_scripts
}

cmd_test_e2e() {
  ensure_app_image
  local project="dashboard-e2e-$$"
  trap 'docker compose -p "$project" -f docker-compose.e2e.yml down -v >/dev/null 2>&1' RETURN
  docker compose -p "$project" -f docker-compose.e2e.yml up -d --build app nginx
  local result=0
  docker compose -p "$project" -f docker-compose.e2e.yml run --rm browser || result=$?
  if [ "$result" -ne 0 ]; then
    docker compose -p "$project" -f docker-compose.e2e.yml exec -T app sh -c 'sed -n "/ERROR/p" storage/logs/laravel.log' || true
  fi
  docker compose -p "$project" -f docker-compose.e2e.yml down -v
  trap - RETURN
  return "$result"
}

cmd_help() {
  cat <<'EOF'
DevOps Deployment Dashboard — commands

  init              Create .env with generated APP_KEY and DB/Redis passwords
  prod-build        Build immutable production API and UI images
  prod-up           Start HTTPS production stack (requires a domain)
  prod-admin        Create a production administrator
  offsite-init      Initialize encrypted off-host backup repository
  offsite-backup    Upload a recovery snapshot (requires .env.backup and password)
  offsite-restore   Restore a snapshot into ./recovery (leaves live data alone)
  offsite-check     Check encrypted backup repository integrity
  up                Build and start the full stack in the background
  down, stop        Stop the stack (keeps the database volume)
  restart           Restart app, queue, scheduler and nginx
  build             Build all images
  ps                Show service status
  logs [service]    Follow logs (all services if none given)
  shell             Open a shell in the app container
  migrate           Run database migrations
  admin             Create an administrator, or reset one with --force
  seed              Seed the demo dataset (known passwords — local use only)
  backup            Take an immediate database dump into ./backups
  restore <file>    Restore a dump into the live database (destructive)
  fresh             Drop all tables, re-migrate and seed
  test-offsite      Verify encrypted recovery snapshots and restore
  test-integration  Test MySQL concurrency, Redis persistence and real SSH/Docker
  test-e2e          Run browser smoke test against a disposable stack
  test              Run the backend, frontend, and shell-script suites
  test-backend      Run the backend PHPUnit suite
  test-frontend     Run frontend tests, lint and build in a throwaway Node container
  test-scripts      Run the backup/restore integration test against a throwaway MySQL
  lint              Run backend Pint, Larastan, frontend ESLint, and shellcheck
  lint-backend      Check backend formatting with Pint
  stan              Run Larastan static analysis
  lint-frontend     Run frontend ESLint
  lint-scripts      Run shellcheck over dev.sh and the docker scripts
  url               Print the dashboard URL and admin bootstrap hint
  help              Show this message
EOF
}

main() {
  local cmd="${1:-help}"
  shift || true
  case "$cmd" in
    help|-h|--help) cmd_help ;;
    init) cmd_init ;;
    url) cmd_url ;;
    prod-build) need_docker; docker compose -f docker-compose.production.yml build app nginx ;;
    prod-up) need_docker; mkdir -p backups; docker compose -f docker-compose.production.yml up -d ;;
    prod-admin) need_docker; docker compose -f docker-compose.production.yml exec app php artisan app:create-admin "$@" ;;
    offsite-init) need_docker; docker compose -f docker-compose.production.yml run --rm --no-deps --entrypoint restic offsite init ;;
    offsite-backup) need_docker; docker compose -f docker-compose.production.yml run --rm --no-deps offsite /scripts/offsite.sh ;;
    offsite-restore) need_docker; mkdir -p recovery; docker compose -f docker-compose.production.yml run --rm --no-deps -v "$PWD/recovery:/restore" --entrypoint restic offsite restore "${1:-latest}" --target /restore ;;
    offsite-check) need_docker; docker compose -f docker-compose.production.yml run --rm --no-deps --entrypoint restic offsite check ;;
    up) cmd_up ;;
    down|stop) cmd_down ;;
    restart) cmd_restart ;;
    build) cmd_build ;;
    ps) cmd_ps ;;
    logs) cmd_logs "$@" ;;
    shell|sh) cmd_shell ;;
    migrate) cmd_migrate ;;
    admin) cmd_admin "$@" ;;
    seed) cmd_seed ;;
    backup) cmd_backup ;;
    restore) cmd_restore "$1" ;;
    fresh) cmd_fresh ;;
    test-offsite) need_docker; ./docker/backup/test-offsite.sh ;;
    test-integration) ensure_app_image; ./docker/integration/test.sh ;;
    test-e2e) cmd_test_e2e ;;
    test) cmd_test ;;
    test-backend) cmd_test_backend "$@" ;;
    test-frontend) cmd_test_frontend ;;
    test-scripts) cmd_test_scripts ;;
    lint) cmd_lint ;;
    lint-backend) cmd_lint_backend ;;
    stan) cmd_stan "$@" ;;
    lint-frontend) cmd_lint_frontend ;;
    lint-scripts) cmd_lint_scripts ;;
    *) die "unknown command: $cmd (try ./dev.sh help)" ;;
  esac
}

main "$@"
