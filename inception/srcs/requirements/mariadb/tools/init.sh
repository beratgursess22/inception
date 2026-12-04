#!/bin/bash

set -e

DB_PASSWORD=$(cat /run/secrets/db_password)
DB_ROOT_PASSWORD=$(cat /run/secrets/db_root_password)

mkdir -p /run/mysqld /var/lib/mysql
chown -R mysql:mysql /run/mysqld /var/lib/mysql

if [ ! -f /var/lib/mysql/.initialized ]; then

    echo "Initializing MariaDB..."

    if [ ! -d /var/lib/mysql/mysql ]; then
        mariadb-install-db \
            --user=mysql \
            --datadir=/var/lib/mysql \
            --skip-test-db \
            --auth-root-authentication-method=socket
    fi

    mariadbd --user=mysql --skip-networking &
    DB_PID=$!

    for i in $(seq 1 30); do
        if mariadb --user=root --protocol=socket \
            -e "SELECT 1" >/dev/null 2>&1; then
            break
        fi

        sleep 1
    done

    mariadb --user=root --protocol=socket <<EOF
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;

CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%'
IDENTIFIED BY '${DB_PASSWORD}';

GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.*
TO '${MYSQL_USER}'@'%';

SET PASSWORD FOR 'root'@'localhost' = PASSWORD('${DB_ROOT_PASSWORD}');

FLUSH PRIVILEGES;
EOF

    mariadb-admin --user=root --protocol=socket shutdown

    wait "$DB_PID"

    touch /var/lib/mysql/.initialized

    echo "MariaDB initialization completed."

fi

echo "Starting MariaDB server..."

exec mariadbd --user=mysql
