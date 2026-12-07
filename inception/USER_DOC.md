# User Documentation

## 1. Available Services

The Inception project provides three services:

- NGINX: Provides secure HTTPS access to the website.
- WordPress: Allows users to view, create and manage website content.
- MariaDB: Stores website content, users, comments and settings.

## 2. Starting the Infrastructure

Open a terminal and navigate to the project directory.

Start the infrastructure:

    make

Check whether all services are running:

    make ps

The NGINX, WordPress and MariaDB containers should be running.

## 3. Stopping the Infrastructure

To stop the services without removing containers:

    make stop

To start the stopped services again:

    make start

To stop and remove containers and the project network:

    make down

Persistent volumes are preserved by these commands.

## 4. Accessing the Website

Open a web browser and navigate to:

    https://igurses.42.fr

The website is available through HTTPS only.

A security warning may appear because the SSL/TLS certificate is
self-signed. Verify that the address is correct before accepting the
certificate in the local evaluation environment.

## 5. Accessing the Administration Panel

Open the following address:

    https://igurses.42.fr/wp-admin/

Enter the administrator username and password configured during the
initial WordPress installation.

The administrator can:

- Create and edit pages.
- Create and edit posts.
- Manage users.
- Manage comments.
- Change website settings.
- Manage themes and plugins.

## 6. Regular WordPress Users

The project provides a second WordPress account with the Author role.

This user can create and manage their own posts and interact with the
website according to the assigned permissions and discussion settings.

Users can sign in through:

    https://igurses.42.fr/wp-login.php

## 7. Managing Credentials

Usernames and non-sensitive configuration values are defined in:

    srcs/.env

Sensitive passwords are stored in local files:

    secrets/db_password.txt
    secrets/db_root_password.txt
    secrets/wp_admin_password.txt
    secrets/wp_user_password.txt

These files must not be committed to the Git repository or shared
with unauthorized users.

WordPress account passwords can be changed through the administration
panel.

Changing a secret file after the initial installation does not
automatically update an existing database or WordPress account password.

Existing credentials must be updated in the corresponding service.
The relevant secret files and application configuration must also be
kept consistent.

## 8. Checking Service Status

Display all project containers:

    make ps

Display service logs:

    make logs

Press Ctrl+C to exit the log display.

Check HTTPS connectivity:

    curl -kI https://igurses.42.fr

The -k option is used here because the project uses a self-signed
certificate.

## 9. Troubleshooting

If the website cannot be accessed:

1. Check that all three containers are running.
2. Check that the domain is configured in /etc/hosts.
3. Check that port 443 is available.
4. Inspect the service logs.
5. Restart the infrastructure if necessary.

Restart the services:

    make restart

Inspect individual service logs:

    docker logs nginx
    docker logs wordpress
    docker logs mariadb

## 10. Data Persistence

WordPress files and database data are stored in persistent Docker
volumes.

Website content, users, comments and configuration are preserved when
containers are stopped, restarted or recreated without deleting volumes.

The data should also remain available after restarting the virtual
machine.

WARNING:

The following commands delete persistent volumes:

    make fclean
    make re

Do not use these commands unless you intend to remove existing
website and database data.
