#!/bin/sh
set -eu
: "${RESTIC_REPOSITORY:?Configure an off-host restic repository}"
: "${RESTIC_PASSWORD_FILE:?Configure the encryption password file}"
latest="$(find /backups -maxdepth 1 -name '*.sql.gz' -type f -mtime -2 | sort | tail -n 1)"
[ -n "$latest" ] || { echo "No recent database dump; refusing an incomplete recovery snapshot." >&2; exit 1; }
gzip -t "$latest"
restic backup "$latest" /recovery --tag dashboard
restic check
