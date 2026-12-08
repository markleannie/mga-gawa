#!/bin/sh
set -eu
cd /var/www/html
touch /tmp/e2e.sqlite
php artisan migrate --force
php artisan db:seed --class=RoleSeeder --force
php /fixtures/seed.php
chown www-data:www-data /tmp/e2e.sqlite
chmod 600 /tmp/e2e.sqlite
exec php-fpm
