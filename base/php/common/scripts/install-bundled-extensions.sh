#!/bin/sh
set -eu

if php -r 'exit(PHP_VERSION_ID < 70400 ? 0 : 1);'; then
    docker-php-ext-configure gd --with-freetype-dir=/usr --with-jpeg-dir=/usr --with-png-dir=/usr --with-webp-dir=/usr
    docker-php-ext-configure zip --with-libzip
else
    docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp
fi

docker-php-ext-install -j "$(nproc)" \
    bcmath exif gd gettext gmp intl mysqli pcntl pdo_mysql pdo_pgsql pgsql soap sockets zip "$@"
