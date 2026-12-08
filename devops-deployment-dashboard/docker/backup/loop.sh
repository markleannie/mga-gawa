#!/bin/sh
# Entry point for the scheduled backup service. The first dump runs on "up",
# then every BACKUP_INTERVAL_SECONDS. A failed dump must not kill the container,
# or no dump would ever run again; it is retried after BACKUP_RETRY_SECONDS
# instead of waiting a whole interval, so a MySQL instance that is still
# starting costs minutes rather than a day of backups.

: "${BACKUP_INTERVAL_SECONDS:=86400}"
: "${BACKUP_RETRY_SECONDS:=300}"

while true; do
    if /backup/backup.sh; then
        sleep "$BACKUP_INTERVAL_SECONDS"
    else
        echo "backup run failed; retrying in ${BACKUP_RETRY_SECONDS}s" >&2
        sleep "$BACKUP_RETRY_SECONDS"
    fi
done