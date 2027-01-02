# syntax=docker/dockerfile:1.29.0

ARG PHP_VARIANT=cli

FROM php:7.4.33-${PHP_VARIANT}-alpine3.16

RUN --mount=type=bind,source=common/scripts,target=/tmp/php-scripts \
    set -eu; \
    apk add --no-cache icu-data-full; \
    sh /tmp/php-scripts/install-system-packages.sh libpq-dev; \
    sh /tmp/php-scripts/install-bundled-extensions.sh opcache; \
    sh /tmp/php-scripts/install-third-party-extensions.sh 6.1.0; \
    sh /tmp/php-scripts/purge-build-deps.sh

COPY common/conf.d/zz-runtime.ini /usr/local/etc/php/conf.d/
ENV PHP_DISPLAY_ERRORS=0
WORKDIR /app

RUN --mount=type=bind,source=verify.php,target=/tmp/verify.php \
    apk add --no-cache imagemagick \
    && php /tmp/verify.php 7.4
