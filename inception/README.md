*This project has been created as part of the 42 curriculum by igurses.*

# Inception

## Description

Inception is a system administration project that aims to introduce
containerization and service management using Docker and Docker Compose.

The project creates a small web infrastructure inside a virtual machine.
Each service runs in its own container and is built from a custom Dockerfile
using Debian Bookworm as the base image.

The infrastructure consists of three services:

- NGINX: Web server providing HTTPS access using TLS 1.2 and TLS 1.3.
- WordPress: Content management system running with PHP-FPM.
- MariaDB: Database server storing WordPress data.

All services communicate through a dedicated Docker bridge network.
Only NGINX is published to the host machine through port 443.

## Architecture

    Client / Browser
           |
       HTTPS:443
           |
         NGINX
           |
     FastCGI:9000
           |
    WordPress / PHP-FPM
           |
        TCP:3306
           |
         MariaDB

Two named Docker volumes are used:

- wordpress_data: Stores WordPress files and uploaded content.
- mariadb_data: Stores MariaDB database files.

The WordPress volume is shared between WordPress and NGINX.
NGINX accesses this volume in read-only mode.

## Project Design

Each service has its own Dockerfile, configuration files and initialization
script. No ready-made application images are used.

Initialization scripts prepare the services before starting their main
processes in the foreground. The exec command allows the main service
process to run as PID 1 inside its container.

Docker Compose manages service configuration, networking, volumes,
secrets and restart policies.

Sensitive passwords are provided through Docker Secrets.
Non-sensitive configuration values are stored in a local .env file.

## Virtual Machines vs Docker

Virtual machines run their own operating system and kernel using
virtualized hardware.

Docker containers share the kernel of the host operating system while
isolating processes, filesystems and network resources.

Containers are generally lighter, faster to start and require fewer
resources than virtual machines.

This project runs Docker inside a virtual machine to provide an isolated
development and evaluation environment.

## Secrets vs Environment Variables

Environment variables are useful for storing configuration values such
as database names, usernames and domain names.

Docker Secrets provide sensitive information to authorized containers
through files under /run/secrets/.

Passwords are not hardcoded in Dockerfiles or committed to Git.
Secrets are read by initialization scripts when required.

Docker Compose file-based secrets improve separation of sensitive
information but do not automatically encrypt the source files.

## Docker Network vs Host Network

A Docker bridge network provides an isolated network where containers
can communicate using their service names.

Host networking removes this network isolation by allowing a container
to use the host network directly.

This project uses a dedicated bridge network named inception.
WordPress and MariaDB communicate internally without publishing their
ports to the host.

## Docker Volumes vs Bind Mounts

Docker volumes are persistent storage resources managed by Docker.

Bind mounts directly connect a specific host file or directory to a
container.

Volumes are used in this project to preserve WordPress and MariaDB data
independently of the container lifecycle.

Docker storage is configured under /home/igurses/data/ on the evaluation
virtual machine.

## Instructions

### Requirements

- Linux virtual machine
- Docker Engine
- Docker Compose
- Make
- Git

### Configuration

Create the local srcs/.env file and the required password files inside
the secrets directory before starting the project.

Configure the domain name in /etc/hosts:

    127.0.0.1 igurses.42.fr

For detailed setup instructions, see DEV_DOC.md.

### Start the project

    make

### Stop and remove containers

    make down

### Display service status

    make ps

### Display logs

    make logs

### Access the website

    https://igurses.42.fr

### Access the administration panel

    https://igurses.42.fr/wp-admin/

A browser warning may appear because the project uses a self-signed
SSL/TLS certificate.

### Remove the infrastructure and persistent data

    make fclean

WARNING: This command removes persistent volumes and their data.

## Resources

- Docker Documentation: https://docs.docker.com/
- Docker Compose: https://docs.docker.com/compose/
- Dockerfile Reference: https://docs.docker.com/reference/dockerfile/
- NGINX Documentation: https://nginx.org/en/docs/
- MariaDB Documentation: https://mariadb.com/docs/
- WordPress Documentation: https://wordpress.org/documentation/
- WP-CLI Documentation: https://wp-cli.org/
- PHP-FPM Documentation: https://www.php.net/manual/en/install.fpm.php
- OpenSSL Documentation: https://docs.openssl.org/

## AI Usage

ChatGPT was used as a learning and development assistant during this
project.

It was used to explain Docker concepts, configuration files, shell
scripts, service communication, database initialization, TLS
configuration and debugging procedures.

AI was also used to suggest code improvements, testing commands and
documentation content.

The project implementation and evaluation require understanding,
reviewing and testing the suggested solutions.
