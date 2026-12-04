#!/bin/bash

set -e

SSL_DIR="/etc/nginx/ssl"
CERT_FILE="$SSL_DIR/inception.crt"
KEY_FILE="$SSL_DIR/inception.key"

DOMAIN_NAME="igurses.42.fr"

mkdir -p "$SSL_DIR"

if [ ! -s "$CERT_FILE" ] || [ ! -s "$KEY_FILE" ]; then

    echo "Generating SSL certificate..."

    openssl req -x509 \
        -nodes \
        -days 365 \
        -newkey rsa:2048 \
        -keyout "$KEY_FILE" \
        -out "$CERT_FILE" \
        -subj "/C=TR/ST=Istanbul/L=Istanbul/O=42/OU=Inception/CN=${DOMAIN_NAME}" \
        -addext "subjectAltName=DNS:${DOMAIN_NAME}"

fi

chmod 600 "$KEY_FILE"
chmod 644 "$CERT_FILE"

echo "Checking NGINX configuration..."

nginx -t

echo "Starting NGINX..."

exec nginx -g "daemon off;"
