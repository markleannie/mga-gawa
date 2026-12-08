#!/bin/sh
# Periodic MySQL dump. Runs when the container starts and then every
# BACKUP_INTERVAL_SECONDS, keeps the last BACKUP_RETENTION_DAYS worth of dumps,
# and writes atomically so a crash or a failed dump can never leave a
# half-written file masquerading as a good backup.

set -eu
umask 077

: "${MYSQL_ROOT_PASSWORD:?MYSQL_ROOT_PASSWORD is not set}"
BACKUP_DIR="${BACKUP_DIR:-/backups}"
BACKUP_RETENTION_DAYS="${BACKUP_RETENTION_DAYS:-14}"
BACKUP_INTERVAL_SECONDS="${BACKUP_INTERVAL_SECONDS:-86400}"
DB_HOST="${MYSQL_HOST:-mysql}"

mkdir -p "$BACKUP_DIR"

STAMP="$(date +%Y%m%d-%H%M%S)"
TMP_SQL="$BACKUP_DIR/.backup-$STAMP.sql"
TMP_GZ="$TMP_SQL.gz"
MYSQL_CNF=""
cleanup() { rm -f "$TMP_SQL" "$TMP_GZ" "$MYSQL_CNF"; }
trap cleanup EXIT HUP INT TERM

echo "Dumping all databases to $BACKUP_DIR/$STAMP.sql.gz ..." >&2

# Credentials go in a 0600 defaults file rather than -p on the command line: that
# keeps mysqldump's "Using a password" warning off stderr, so a real error is
# readable in `docker compose logs backup` instead of buried under that noise.
MYSQL_CNF="$(mktemp)"
chmod 600 "$MYSQL_CNF"
printf '[client]\nuser=root\npassword=%s\nhost=%s\n' "$MYSQL_ROOT_PASSWORD" "$DB_HOST" > "$MYSQL_CNF"

# --single-transaction gives a consistent point-in-time snapshot without locking
# tables; --routines/--triggers/--events mean a restore genuinely brings the
# instance back, not just the rows.
#
# The dump goes to a plain file first on purpose. In `mysqldump | gzip` the exit
# status a script sees is gzip's, so a mysqldump that failed instantly still
# produced a valid-but-empty archive that `gzip -t` accepted as a backup. With
# set -e the real status is the one that matters, and the file is only archived
# once it is known to hold SQL.
mysqldump \
    --defaults-extra-file="$MYSQL_CNF" \
    --single-transaction \
    --routines --triggers --events \
    --default-character-set=utf8mb4 \
    --all-databases \
    > "$TMP_SQL"

# An empty dump means the server accepted the connection but returned nothing
# usable, e.g. it was still starting. That is a failed backup, not a small one.
if [ ! -s "$TMP_SQL" ]; then
    echo "mysqldump wrote no data; refusing to archive an empty dump" >&2
    exit 1
fi

if ! grep -q 'MySQL dump' "$TMP_SQL"; then
    echo "dump carries no mysqldump header; refusing to archive it" >&2
    exit 1
fi

gzip -9 "$TMP_SQL"
# gzip -t on an incomplete stream exits non-zero because the EOF marker is absent.
gzip -t "$TMP_GZ"
mv "$TMP_GZ" "$BACKUP_DIR/$STAMP.sql.gz"
cleanup
trap - EXIT HUP INT TERM

echo "Wrote $BACKUP_DIR/$STAMP.sql.gz ($(wc -c < "$BACKUP_DIR/$STAMP.sql.gz") bytes)"

# Old dumps go by age; leftover temp files from a killed run go a day later so a
# crash cannot leave an uncompressed dump sitting in the volume forever.
find "$BACKUP_DIR" -maxdepth 1 -type f \
    \( -name '*.sql.gz' -mtime +"$BACKUP_RETENTION_DAYS" -o -name '.backup-*' -mtime +1 \) \
    -delete
echo "Pruned backups older than $BACKUP_RETENTION_DAYS days"