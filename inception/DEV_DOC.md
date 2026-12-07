# Developer Documentation

## 1. Prerequisites

The development environment requires:

- A Linux virtual machine.
- Docker Engine.
- Docker Compose V2.
- GNU Make.
- Git.
- An available HTTPS port (443).

Verify the installed tools:

    docker --version
    docker compose version
    make --version
    git --version

## 2. Project Structure

    inception/
    |-- Makefile
    |-- README.md
    |-- USER_DOC.md
    |-- DEV_DOC.md
    |-- .gitignore
    |-- secrets/
    |   |-- db_password.txt
    |   |-- db_root_password.txt
    |   |-- wp_admin_password.txt
    |   |-- wp_user_password.txt
    |-- srcs/
        |-- .env
        |-- docker-compose.yml
        |-- requirements/
            |-- mariadb/
            |   |-- Dockerfile
            |   |-- conf/
            |   |   |-- 50-server.cnf
            |   |-- tools/
            |       |-- init.sh
            |-- wordpress/
            |   |-- Dockerfile
            |   |-- conf/
            |   |   |-- www.conf
            |   |-- tools/
            |       |-- init.sh
            |-- nginx/
                |-- Dockerfile
                |-- conf/
                |   |-- nginx.conf
                |-- tools/
                    |-- init.sh

## 3. Environment Configuration

Create a local srcs/.env file with the following configuration:

    LOGIN=igurses
    DOMAIN_NAME=igurses.42.fr
    MYSQL_DATABASE=wordpress
    MYSQL_USER=wpuser
    WP_TITLE=Inception
    WP_ADMIN_USER=ibrahim
    WP_ADMIN_EMAIL=ibrahim@example.com
    WP_USER=berat
    WP_USER_EMAIL=berat@example.com

The WordPress administrator username must not contain admin or Admin.

The .env file contains non-sensitive configuration values.

## 4. Docker Secrets

Create the secrets directory:

    mkdir -p secrets
    chmod 700 secrets

Create the required password files if they do not already exist:

    touch secrets/db_password.txt
    touch secrets/db_root_password.txt
    touch secrets/wp_admin_password.txt
    touch secrets/wp_user_password.txt

Use a text editor to enter a strong password into each file.
Do not leave the files empty.

Set appropriate permissions:

    chmod 600 secrets/*.txt
    chmod 600 srcs/.env

Docker Compose makes the required secrets available to each authorized
container through files under /run/secrets/.

Never commit these files to Git.

## 5. Domain Configuration

Edit the host file:

    sudo nano /etc/hosts

Add the following entry:

    127.0.0.1 igurses.42.fr

Verify domain resolution:

    getent hosts igurses.42.fr

## 6. Persistent Storage Configuration

The evaluation environment stores Docker data under:

    /home/igurses/data/

For a fresh, dedicated evaluation virtual machine, configure Docker's
data-root setting in:

    /etc/docker/daemon.json

Required configuration:

    {
        "data-root": "/home/igurses/data"
    }

Create the storage directory:

    sudo mkdir -p /home/igurses/data

If daemon.json already contains other settings, preserve them and add
the data-root property to the existing JSON configuration.

Restart Docker after configuration:

    sudo systemctl restart docker

Verify the Docker storage location:

    docker info --format '{{.DockerRootDir}}'

WARNING: Changing data-root on an existing Docker installation does
not automatically migrate existing images, containers or volumes.
Back up existing data before changing this setting.

## 7. Building and Starting the Project

Build and start all services:

    make

The Makefile uses Docker Compose to build the custom images and
start the containers.

The project uses Debian Bookworm as its base image.

## 8. Makefile Commands

| Command | Description |
|---------|-------------|
| make | Build images and start services |
| make build | Build Docker images |
| make down | Remove containers and the project network |
| make stop | Stop running containers |
| make start | Start existing stopped containers |
| make restart | Restart containers |
| make ps | Display container status |
| make logs | Display service logs |
| make clean | Remove containers and the project network |
| make fclean | Remove containers, images and volumes |
| make re | Perform a complete rebuild including volume removal |

The fclean and re targets are destructive operations because they
remove persistent data.

## 9. Docker Compose Commands

The Compose configuration is located at:

    srcs/docker-compose.yml

Build the images:

    docker compose -p inception -f srcs/docker-compose.yml build

Start the services:

    docker compose -p inception -f srcs/docker-compose.yml up -d

Display container status:

    docker compose -p inception -f srcs/docker-compose.yml ps

Stop and remove containers:

    docker compose -p inception -f srcs/docker-compose.yml down

Display service logs:

    docker compose -p inception -f srcs/docker-compose.yml logs

## 10. Service Configuration

### NGINX

Configuration file:

    srcs/requirements/nginx/conf/nginx.conf

NGINX listens on port 443 and supports TLS 1.2 and TLS 1.3.

The initialization script generates a self-signed SSL/TLS certificate
when required.

NGINX forwards PHP requests to WordPress through FastCGI.

### WordPress

Configuration file:

    srcs/requirements/wordpress/conf/www.conf

PHP-FPM listens on port 9000.

The initialization script waits for MariaDB, downloads WordPress,
creates its configuration and installs the required users when needed.

WP-CLI is used to automate WordPress configuration.

### MariaDB

Configuration file:

    srcs/requirements/mariadb/conf/50-server.cnf

MariaDB listens on port 3306 and runs using the mysql system user.

The initialization script prepares the database, creates the required
database user and configures database permissions.

The database is initialized only when necessary.

## 11. Docker Network

The project uses a dedicated bridge network named inception.

Inspect the network:

    docker network ls
    docker network inspect inception

Docker provides internal DNS resolution using service names.

Verify service name resolution:

    docker exec nginx getent hosts wordpress
    docker exec wordpress getent hosts mariadb

Only NGINX publishes a port to the host.

## 12. Docker Volumes and Data Persistence

The project uses two named volumes:

- mariadb_data
- wordpress_data

MariaDB stores its database files in:

    /var/lib/mysql

WordPress stores its application files in:

    /var/www/html

NGINX shares the WordPress volume in read-only mode.

Inspect the volumes:

    docker volume ls
    docker volume inspect mariadb_data
    docker volume inspect wordpress_data

On the configured evaluation virtual machine, Docker volume data is
stored under:

    /home/igurses/data/volumes/

Removing containers does not remove named volumes unless volume
removal is explicitly requested.

## 13. Accessing Containers

NGINX:

    docker exec -it nginx bash

WordPress:

    docker exec -it wordpress bash

MariaDB:

    docker exec -it mariadb bash

Exit a container shell:

    exit

## 14. Database Management

Connect to MariaDB using the root account:

    docker exec -it mariadb mariadb -u root --protocol=socket

Alternatively, connect through TCP using the root password:

    docker exec -it mariadb mariadb --protocol=TCP -h 127.0.0.1 -u root -p

Example SQL commands:

    SHOW DATABASES;
    USE wordpress;
    SHOW TABLES;
    SELECT ID, user_login FROM wp_users;

Exit MariaDB:

    exit;

## 15. WordPress Management

List WordPress users:

    docker exec wordpress wp user list --allow-root

Display the WordPress version:

    docker exec wordpress wp core version --allow-root

List WordPress pages:

    docker exec wordpress wp post list --post_type=page --allow-root

List comments:

    docker exec wordpress wp comment list --allow-root

## 16. TLS Verification

Test the NGINX configuration:

    docker exec nginx nginx -t

Verify TLS 1.2:

    openssl s_client -connect igurses.42.fr:443 -tls1_2 -brief < /dev/null

Verify TLS 1.3:

    openssl s_client -connect igurses.42.fr:443 -tls1_3 -brief < /dev/null

Inspect the certificate:

    docker exec nginx openssl x509 -in /etc/nginx/ssl/inception.crt -noout -subject -issuer -dates

Test HTTPS:

    curl -kI https://igurses.42.fr

Test HTTP:

    curl -I http://igurses.42.fr

HTTPS should work, while HTTP access should fail.

## 17. Modifying Service Configuration

Configuration files can be modified to change service behavior.

For example, to change the PHP-FPM port from 9000 to 9001:

1. Change the listen port in the WordPress www.conf file.
2. Update EXPOSE in the WordPress Dockerfile.
3. Update fastcgi_pass in the NGINX configuration.
4. Update any corresponding port declarations in Docker Compose.
5. Rebuild and restart the infrastructure.

    make down
    make

Verify that the website remains accessible:

    curl -kI https://igurses.42.fr

Restore the original configuration after the test if required.

Do not use make fclean or make re for configuration changes when
existing persistent data must be preserved.

## 18. Testing Persistence

1. Sign in to WordPress.
2. Modify a page and save the changes.
3. Add a comment using the regular WordPress account.
4. Reboot the virtual machine.
5. Start the project again.
6. Verify that the page and comment are still available.

    sudo reboot

After restarting:

    make
    make ps

## 19. Security Considerations

- Do not commit passwords or secrets to Git.
- Do not publish MariaDB or PHP-FPM ports to the host.
- Use HTTPS for external website access.
- Run service processes with appropriate system users.
- Use persistent volumes for application data.
- Avoid infinite loops and artificial container keep-alive commands.
- Run the main service process in the foreground.
- Use exec to replace initialization scripts with the main process.
