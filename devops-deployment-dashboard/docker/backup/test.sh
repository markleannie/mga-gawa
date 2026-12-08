#!/bin/sh
# Integration test for backup.sh / restore.sh against a throwaway MySQL instance.
# Neither the PHP nor the JS suite can see these scripts, and the failure they
# guard against is silent: a dump that never happened gets filed as a good
# backup, and restoring a truncated archive reports success.
#
# Uses its own network and containers, so it never touches the compose stack or
# ./backups. Run with ./dev.sh test-scripts (CI runs it too).

set -eu

ROOT="$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)"
IMAGE="mysql:8.4"
PASSWORD="test-root-password"
DB="devops_dashboard"
SUFFIX="$$"
NETWORK="backup-test-$SUFFIX"
MYSQL="backup-test-mysql-$SUFFIX"
# Inside the repository rather than /tmp: the dump directory is bind-mounted into
# the container, and some hosts (sandboxes, remote Docker contexts) will not
# share a path outside the project. The trap removes it either way.
TMP="$(mktemp -d "$ROOT/.backup-test.XXXXXX")"

pass=0
fail=0

cleanup() {
    docker rm -f "$MYSQL" >/dev/null 2>&1 || true
    docker network rm "$NETWORK" >/dev/null 2>&1 || true
    rm -rf "$TMP"
}
trap cleanup EXIT HUP INT TERM

ok() {
    pass=$((pass + 1))
    printf 'ok   %s\n' "$1"
}

no() {
    fail=$((fail + 1))
    printf 'FAIL %s\n' "$1" >&2
}

check() {
    if [ "$1" -eq 0 ]; then ok "$2"; else no "$2"; fi
}

# Compares a command's output against an expected value.
check_is() {
    if [ "$1" = "$2" ]; then ok "$3"; else no "$3 (expected '$2', got '$1')"; fi
}

# Asserts a command succeeds, printing its output when it does not.
expect_success() {
    description=$1
    shift
    if "$@" > "$TMP/last.log" 2>&1; then
        ok "$description"
    else
        no "$description"
        cat "$TMP/last.log" >&2
    fi
}

# Asserts a command fails. Both scripts exit non-zero on every refusal, so the
# status is the contract; the message is what tells an operator why.
expect_failure() {
    description=$1
    shift
    if "$@" > "$TMP/last.log" 2>&1; then
        no "$description"
        cat "$TMP/last.log" >&2
    else
        ok "$description"
    fi
}

# Runs one of the scripts with the shared credentials and dump directory.
script() {
    docker run --rm --network "$NETWORK" \
        -e MYSQL_ROOT_PASSWORD="$PASSWORD" \
        -e MYSQL_HOST="$MYSQL" \
        -e BACKUP_DIR=/backups \
        -v "$ROOT/docker/backup:/backup:ro" \
        -v "$TMP:/backups" \
        "$IMAGE" "$@"
}

# MYSQL_PWD keeps the password off the command line, which also removes the
# "Using a password on the command line" warning that would bury real errors.
sql() {
    docker exec -e MYSQL_PWD="$PASSWORD" "$MYSQL" mysql -uroot -N -B -e "$1"
}

rows() {
    sql "select count(*) from $DB.probe"
}

echo "# starting a throwaway MySQL"
docker network create "$NETWORK" >/dev/null
docker run -d --rm --network "$NETWORK" --name "$MYSQL" \
    -e MYSQL_ROOT_PASSWORD="$PASSWORD" -e MYSQL_DATABASE="$DB" \
    "$IMAGE" >/dev/null

# Initialization restarts the server, so the socket appears, refuses the
# password, and disappears again before the instance is really up.
attempt=0
until sql 'select 1' >/dev/null 2>&1; do
    attempt=$((attempt + 1))
    [ "$attempt" -lt 90 ] || { echo "MySQL never became ready" >&2; exit 1; }
    sleep 1
done

sql "create table $DB.probe (id int primary key, note varchar(32))"
sql "insert into $DB.probe values (1, 'kept')"

echo "# a dump must contain what it was taken from"
expect_success 'backup.sh succeeds against a live database' script /backup/backup.sh
DUMP=""
for candidate in "$TMP"/*.sql.gz; do
    DUMP="$(basename "$candidate")"
    break
done
# The backticks are literal SQL, not a subshell.
# shellcheck disable=SC2016
if [ -n "$DUMP" ] && script gzip -dc "/backups/$DUMP" | grep -q 'CREATE TABLE `probe`'; then
    ok "the dump holds the seeded table"
else
    no "the dump holds the seeded table"
fi

check_is "$(script stat -c '%a' "/backups/$DUMP")" "600" "dump permissions protect credentials and application data"

echo "# a dump that cannot run must fail loudly and archive nothing"
BEFORE="$(find "$TMP" -maxdepth 1 -type f | wc -l)"
expect_failure 'a wrong password fails the dump' docker run --rm --network "$NETWORK" \
    -e MYSQL_ROOT_PASSWORD=wrong-password -e MYSQL_HOST="$MYSQL" -e BACKUP_DIR=/backups \
    -v "$ROOT/docker/backup:/backup:ro" -v "$TMP:/backups" \
    "$IMAGE" /backup/backup.sh
grep -q 'Access denied' "$TMP/last.log"
check $? "the real mysqldump error is reported instead of a password warning"
expect_failure 'an unreachable server fails the dump' docker run --rm --network "$NETWORK" \
    -e MYSQL_ROOT_PASSWORD="$PASSWORD" -e MYSQL_HOST=mysql-nowhere -e BACKUP_DIR=/backups \
    -v "$ROOT/docker/backup:/backup:ro" -v "$TMP:/backups" \
    "$IMAGE" /backup/backup.sh
check_is "$(find "$TMP" -maxdepth 1 -type f | wc -l)" "$BEFORE" "a failed dump leaves no archive behind"

echo "# restore refuses before it touches the database"
expect_failure 'restore without --yes is refused' script /backup/restore.sh "$DUMP"
expect_failure 'restore of a missing file is refused' script /backup/restore.sh no-such-dump.sql.gz --yes

script head -c 2048 "/backups/$DUMP" > "$TMP/truncated.sql.gz"
printf 'not a dump\n' | gzip > "$TMP/notadump.sql.gz"
expect_failure 'restore of a truncated archive is refused' script /backup/restore.sh truncated.sql.gz --yes
expect_failure 'restore of a valid gzip that is not a dump is refused' script /backup/restore.sh notadump.sql.gz --yes
check_is "$(rows)" "1" "a refused restore leaves the database untouched"

echo "# a real restore puts back a deleted row"
sql "delete from $DB.probe"
check_is "$(rows)" "0" "the probe row is gone before the restore"
expect_success 'restore.sh succeeds' script /backup/restore.sh "$DUMP" --yes
check_is "$(rows)" "1" "the row from the dump is back"

printf '\n%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]