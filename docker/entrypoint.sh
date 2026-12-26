#!/bin/sh
set -eu

mkdir -p storage/app/private storage/app/public storage/framework/cache/data storage/framework/sessions storage/framework/views storage/logs bootstrap/cache
if [ -z "${APP_KEY:-}" ]; then
    if [ ! -f storage/.app-key ]; then
        (umask 077; php -r 'echo "base64:".base64_encode(random_bytes(32));' > storage/.app-key)
    fi
    APP_KEY=$(cat storage/.app-key)
    export APP_KEY
fi
if [ "${DB_CONNECTION:-sqlite}" = "sqlite" ] && [ -z "${DB_URL:-}" ]; then
    export DB_DATABASE="${DB_DATABASE:-/var/www/html/storage/database.sqlite}"
    if [ "$DB_DATABASE" != ":memory:" ]; then
        touch "$DB_DATABASE"
    fi
fi
chown -R www-data:www-data storage bootstrap/cache

if [ "${1:-}" = "apache2-foreground" ]; then
    if [ "${RUN_MIGRATIONS:-true}" = "true" ]; then
        su -s /bin/sh www-data -c 'php artisan migrate --force'
    fi
fi

exec docker-php-entrypoint "$@"
