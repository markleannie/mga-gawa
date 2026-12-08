#!/bin/sh
set -eu
while true; do
    if /bin/sh /scripts/offsite.sh; then
        sleep "${OFFSITE_INTERVAL_SECONDS:-86400}"
    else
        echo "Off-host backup failed; retrying." >&2
        sleep "${OFFSITE_RETRY_SECONDS:-300}"
    fi
done
