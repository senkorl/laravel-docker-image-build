#!/bin/sh
set -eu

apt-get update
apt-get install -y --no-install-recommends \
    libfreetype6-dev \
    libgmp-dev \
    libicu-dev \
    libjpeg62-turbo-dev \
    libmagickwand-dev \
    libmemcached-dev \
    libpng-dev \
    libpq-dev \
    libsasl2-dev \
    libwebp-dev \
    libxml2-dev \
    libzip-dev \
    zlib1g-dev
