#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
scratch="$(mktemp -d "$ROOT/.offsite-tests.XXXXXX")"
cleanup() {
    docker run --rm -v "$scratch:/fixture" alpine:3.22 sh -c 'rm -rf /fixture/repository /fixture/restored' >/dev/null 2>&1 || true
    rm -rf "$scratch"
}
trap cleanup EXIT
mkdir -p "$scratch/backups" "$scratch/recovery/storage"
printf 'integration-encryption-password\n' > "$scratch/password"
printf 'APP_KEY=integration-recovery-key\n' > "$scratch/recovery/dashboard.env"
printf '%s\n' '-- MySQL dump' 'CREATE TABLE fixture (id INT);' > "$scratch/dump.sql"
gzip -c "$scratch/dump.sql" > "$scratch/backups/test.sql.gz"
restic_run() {
    docker run --rm -v "$scratch:/fixture" -v "$scratch/backups:/backups:ro" \
      -v "$scratch/recovery:/recovery:ro" -v "$ROOT/docker/backup:/scripts:ro" \
      -e RESTIC_REPOSITORY=/fixture/repository -e RESTIC_PASSWORD_FILE=/fixture/password \
      --entrypoint /bin/sh restic/restic:0.18.1 "$@"
}
restic_run -c 'restic init'
restic_run /scripts/offsite.sh
restic_run -c 'restic restore latest --target /fixture/restored'
restic_run -c 'cmp /fixture/backups/test.sql.gz /fixture/restored/backups/test.sql.gz && cmp /fixture/recovery/dashboard.env /fixture/restored/recovery/dashboard.env'
if restic_run -c 'RESTIC_PASSWORD=incorrect RESTIC_PASSWORD_FILE= restic snapshots' >/dev/null 2>&1; then
    echo 'Encrypted repository accepted an incorrect password.' >&2
    exit 1
fi
echo 'PASS: encrypted recovery snapshot restores the SQL dump and application key; incorrect password rejected.'
