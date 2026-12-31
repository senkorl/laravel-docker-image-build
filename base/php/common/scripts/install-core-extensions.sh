#!/bin/sh
set -eu

docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp
docker-php-ext-install -j "$(nproc)" \
    bcmath exif gd gettext gmp intl mysqli pcntl pdo_mysql pdo_pgsql pgsql soap sockets zip "$@"
