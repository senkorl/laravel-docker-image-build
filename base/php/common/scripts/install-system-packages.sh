#!/bin/sh
set -eu

apk add --no-cache --virtual .php-build-deps \
    $PHPIZE_DEPS \
    cyrus-sasl-dev \
    freetype-dev \
    gettext-dev \
    gmp-dev \
    icu-dev \
    imagemagick-dev \
    libjpeg-turbo-dev \
    libmemcached-dev \
    libpng-dev \
    libwebp-dev \
    libxml2-dev \
    libzip-dev \
    linux-headers \
    pax-utils \
    zlib-dev \
    "$1"
