#!/bin/sh
set -e
cd /var/www/html

mkdir -p storage/framework/cache/data storage/framework/sessions storage/framework/views storage/logs bootstrap/cache
# Capital X grants execute only where it already applies (directories), so the
# tracked .gitignore files keep mode 644 instead of being marked executable.
chmod -R ug+rwX storage bootstrap/cache || true

if [ ! -f vendor/autoload.php ] && [ "${APP_ENV:-local}" = "production" ]; then
    echo "Production image has no dependencies; rebuild the image." >&2
    exit 1
fi

if [ ! -f vendor/autoload.php ]; then
    composer install --no-interaction --prefer-dist --no-scripts
    composer dump-autoload --optimize
fi

if [ -z "${APP_KEY:-}" ]; then
    echo "APP_KEY is required. Run ./dev.sh init or configure a persistent key." >&2
    exit 1
fi

if [ "${RUN_MIGRATIONS:-false}" = "true" ]; then
    php artisan migrate --force
    # Roles are a foreign key target for every user row, so they must exist in
    # production too. RoleSeeder is an idempotent updateOrCreate, unlike the demo
    # dataset below which is deliberately gated behind SEED_DEMO.
    php artisan db:seed --class=RoleSeeder --force
    if [ "${SEED_DEMO:-false}" = "true" ]; then
        php artisan db:seed --force
    fi
fi

exec "$@"
