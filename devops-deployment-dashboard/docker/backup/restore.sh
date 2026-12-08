#!/bin/sh
# Restore a dump produced by backup.sh into the live MySQL instance.
#
# Refuses to run without an explicit --yes because this writes to the database
# the running dashboard depends on. The dump is fully decompressed and sanity
# checked first: discovering the file was truncated after the schema has already
# been half-replayed is not a recoverable state.

set -eu

DUMPS="${BACKUP_DIR:-/backups}"
FILE=""
CONFIRM=""

for arg in "$@"; do
    case "$arg" in
        --yes) CONFIRM="yes" ;;
        -*) : ;;
        *) FILE="$arg" ;;
    esac
done

if [ -z "$FILE" ]; then
    echo "Usage: restore.sh <dump.sql.gz> [--yes]" >&2
    echo "Browse dumps with: ls $DUMPS" >&2
    exit 64
fi

if [ "$CONFIRM" != "yes" ]; then
    echo "This writes to the live database. Re-run with --yes to proceed." >&2
    exit 65
fi

if [ -f "$DUMPS/$FILE" ]; then
    SOURCE="$DUMPS/$FILE"
elif [ -f "$FILE" ]; then
    SOURCE="$FILE"
else
    echo "No such dump: $DUMPS/$FILE" >&2
    exit 66
fi

: "${MYSQL_ROOT_PASSWORD:?MYSQL_ROOT_PASSWORD is not set}"
DB_HOST="${MYSQL_HOST:-mysql}"

TMP_SQL="$(mktemp)"
MYSQL_CNF=""
cleanup() { rm -f "$TMP_SQL" "$MYSQL_CNF"; }
trap cleanup EXIT HUP INT TERM

echo "Reading $SOURCE ..." >&2

# gunzip -c exits non-zero on a truncated member. In a `gunzip | mysql`
# pipeline that status would be lost and mysql would happily replay a partial
# dump and report success, so the dump is staged in full before mysql sees it.
gunzip -c "$SOURCE" > "$TMP_SQL"

if ! grep -q 'MySQL dump' "$TMP_SQL"; then
    echo "$SOURCE is not a mysqldump archive; nothing was restored" >&2
    exit 1
fi

echo "Replaying $(wc -c < "$TMP_SQL") bytes into $DB_HOST ..." >&2

MYSQL_CNF="$(mktemp)"
chmod 600 "$MYSQL_CNF"
printf '[client]\nuser=root\npassword=%s\nhost=%s\n' "$MYSQL_ROOT_PASSWORD" "$DB_HOST" > "$MYSQL_CNF"

# mysqldump --all-databases emits CREATE DATABASE IF NOT EXISTS plus
# DROP TABLE IF EXISTS per table, so a restore overwrites the tables it contains
# and leaves everything else in place. It is a merge, not a rewind: rows added
# since the dump was taken survive unless that table was in the dump.
mysql --defaults-extra-file="$MYSQL_CNF" < "$TMP_SQL"

cleanup
trap - EXIT HUP INT TERM

echo "Restored $SOURCE"