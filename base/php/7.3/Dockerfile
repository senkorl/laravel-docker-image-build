# syntax=docker/dockerfile:1.29.0

ARG PHP_VARIANT=cli

FROM php:7.3.33-${PHP_VARIANT}-buster

COPY common/apt/buster.list /etc/apt/sources.list

RUN --mount=type=bind,source=common/scripts,target=/tmp/php-scripts \
    set -eu; \
    base_packages=$(apt-mark showmanual); \
    sh /tmp/php-scripts/install-system-packages.sh; \
    sh /tmp/php-scripts/install-bundled-extensions.sh opcache; \
    sh /tmp/php-scripts/install-third-party-extensions.sh 5.3.7; \
    sh /tmp/php-scripts/purge-build-deps.sh "$base_packages"

COPY common/conf.d/zz-runtime.ini /usr/local/etc/php/conf.d/
ENV PHP_DISPLAY_ERRORS=0
WORKDIR /app

RUN --mount=type=bind,source=verify.php,target=/tmp/verify.php \
    php /tmp/verify.php 7.3
