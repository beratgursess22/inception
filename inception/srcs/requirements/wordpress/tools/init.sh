#!/bin/bash

set -e

DB_PASSWORD=$(cat /run/secrets/db_password)
WP_ADMIN_PASSWORD=$(cat /run/secrets/wp_admin_password)
WP_USER_PASSWORD=$(cat /run/secrets/wp_user_password)

mkdir -p /var/www/html /run/php

cd /var/www/html

echo "Waiting for MariaDB..."

DB_READY=0

for i in $(seq 1 30); do
    if MYSQL_PWD="$DB_PASSWORD" mariadb \
        -h mariadb \
        -P 3306 \
        -u "$MYSQL_USER" \
        "$MYSQL_DATABASE" \
        -e "SELECT 1" >/dev/null 2>&1; then

        DB_READY=1
        break
    fi

    sleep 2
done

if [ "$DB_READY" -ne 1 ]; then
    echo "Error: MariaDB connection failed." >&2
    exit 1
fi

echo "MariaDB is ready."

if [ ! -f wp-includes/version.php ]; then

    echo "Downloading WordPress..."

    wp core download --allow-root

fi

if [ ! -f wp-config.php ]; then

    echo "Creating WordPress configuration..."

    wp config create \
        --dbname="$MYSQL_DATABASE" \
        --dbuser="$MYSQL_USER" \
        --dbhost=mariadb:3306 \
        --dbcharset=utf8mb4 \
        --allow-root \
        --prompt=dbpass < /run/secrets/db_password >/dev/null 2>&1

fi

if ! wp core is-installed --allow-root; then

    echo "Installing WordPress..."

    wp core install \
        --url="https://${DOMAIN_NAME}" \
        --title="$WP_TITLE" \
        --admin_user="$WP_ADMIN_USER" \
        --admin_email="$WP_ADMIN_EMAIL" \
        --skip-email \
        --allow-root \
        --prompt=admin_password < /run/secrets/wp_admin_password >/dev/null 2>&1

fi

if ! wp user get "$WP_USER" --allow-root >/dev/null 2>&1; then

    echo "Creating WordPress user..."

    wp user create \
        "$WP_USER" \
        "$WP_USER_EMAIL" \
        --role=author \
        --allow-root \
        --prompt=user_pass < /run/secrets/wp_user_password >/dev/null 2>&1

fi

chown -R www-data:www-data /var/www/html /run/php
chmod 640 /var/www/html/wp-config.php

echo "WordPress is ready."
echo "Starting PHP-FPM..."

exec php-fpm8.2 -F
