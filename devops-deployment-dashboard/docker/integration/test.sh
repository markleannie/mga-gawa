#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"
scratch="$(mktemp -d "$ROOT/.integration-tests.XXXXXX")"
prefix="dashboard-integration-$$"
cleanup() {
    docker rm -f "$prefix-mysql" "$prefix-redis" "$prefix-ssh" "$prefix-engine" >/dev/null 2>&1 || true
    docker network rm "$prefix" >/dev/null 2>&1 || true
    docker volume rm "$prefix-redis" >/dev/null 2>&1 || true
    rm -rf "$scratch"
}
trap cleanup EXIT
docker network create "$prefix" >/dev/null
docker volume create "$prefix-redis" >/dev/null
docker run -d --name "$prefix-mysql" --network "$prefix" --network-alias mysql -e MYSQL_ROOT_PASSWORD=integration -e MYSQL_DATABASE=integration mysql:8.4 >/dev/null
start_redis() {
    docker run -d --name "$prefix-redis" --network "$prefix" --network-alias redis -v "$prefix-redis:/data" redis:7-alpine redis-server --appendonly "${1:-yes}" --appendfsync always >/dev/null
}
start_redis no
docker run -d --privileged --name "$prefix-engine" --network "$prefix" --network-alias engine -e DOCKER_TLS_CERTDIR= docker:29-dind >/dev/null
docker build -t devops-dashboard-integration-ssh:local docker/integration >/dev/null
docker run -d --name "$prefix-ssh" --network "$prefix" --network-alias ssh devops-dashboard-integration-ssh:local >/dev/null
wait_for() {
    for _ in {1..90}; do
        if "$@" >/dev/null 2>&1; then return; fi
        sleep 1
    done
    docker logs --tail=25 "$prefix-ssh" >&2 || true
    docker logs --tail=25 "$prefix-engine" >&2 || true
    echo 'Integration fixture did not become ready.' >&2
    exit 1
}
wait_for docker exec "$prefix-mysql" mysqladmin ping -uroot -pintegration
wait_for docker exec "$prefix-ssh" test -f /root/first-sha
wait_for docker exec "$prefix-ssh" docker info
docker cp "$prefix-ssh:/root/.ssh/test_key" "$scratch/test_key" >/dev/null
docker cp "$prefix-ssh:/etc/ssh/ssh_host_ed25519_key.pub" "$scratch/host_key.pub" >/dev/null
docker cp "$prefix-ssh:/root/first-sha" "$scratch/first-sha" >/dev/null
run_php() {
    docker run --rm --network "$prefix" --entrypoint php \
      -v "$ROOT/backend:/var/www/html" -v "$scratch:/fixture:ro" -w /var/www/html \
      -e APP_ENV=integration -e 'APP_KEY=base64:2fl+Ktvkfl+Fuz4Qp/A75G2RTiWVA/ZoIfex2nN6xqM=' \
      -e DB_CONNECTION=mysql -e DB_HOST=mysql -e DB_DATABASE=integration -e DB_USERNAME=root -e DB_PASSWORD=integration \
      -e REDIS_HOST=redis -e REDIS_PASSWORD=null -e CACHE_STORE=redis -e QUEUE_CONNECTION=redis \
      -e SERVER_DRIVER=ssh -e NOTIFICATION_CHANNELS=database devops-dashboard-app:local "$@"
}
run_php artisan migrate --force
run_php artisan db:seed --class=RoleSeeder --force
run_php tests/integration.php
docker exec "$prefix-redis" redis-cli SAVE >/dev/null
docker exec "$prefix-redis" redis-cli CONFIG SET appendonly yes >/dev/null
wait_for docker exec "$prefix-redis" sh -c 'redis-cli INFO persistence | grep -q "aof_rewrite_in_progress:0" && redis-cli INFO persistence | grep -q "aof_rewrite_scheduled:0" && redis-cli INFO persistence | grep -Eq "aof_base_size:[1-9][0-9]*"'
docker rm -f "$prefix-redis" >/dev/null
start_redis
wait_for docker exec "$prefix-redis" redis-cli ping
run_php tests/integration.php persistence

run_php artisan queue:work --stop-when-empty --sleep=1 --tries=1 --timeout=1800
run_php tests/integration.php completed
