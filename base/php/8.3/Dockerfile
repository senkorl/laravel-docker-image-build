# syntax=docker/dockerfile:1.29.0

ARG PHP_VARIANT=cli

FROM php:8.3.38-${PHP_VARIANT}-bookworm

COPY 8.3/debian.sources /etc/apt/sources.list.d/debian.sources

RUN --mount=type=bind,source=common/scripts,target=/tmp/php-scripts \
    set -eu; \
    base_packages=$(apt-mark showmanual); \
    sh /tmp/php-scripts/install-system-packages.sh; \
    sh /tmp/php-scripts/install-bundled-extensions.sh ftp; \
    sh /tmp/php-scripts/install-third-party-extensions.sh 6.1.0; \
    sh /tmp/php-scripts/purge-build-deps.sh "$base_packages"

COPY common/conf.d/zz-runtime.ini /usr/local/etc/php/conf.d/
ENV PHP_DISPLAY_ERRORS=0
WORKDIR /app

RUN --mount=type=bind,source=verify.php,target=/tmp/verify.php \
    php /tmp/verify.php 8.3
