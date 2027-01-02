# syntax=docker/dockerfile:1.29.0

ARG PHP_VARIANT=cli

FROM php:7.2.34-${PHP_VARIANT}-alpine3.12

RUN --mount=type=bind,source=common/scripts,target=/tmp/php-scripts \
    set -eu; \
    sh /tmp/php-scripts/install-system-packages.sh postgresql-dev; \
    sh /tmp/php-scripts/install-bundled-extensions.sh opcache; \
    sh /tmp/php-scripts/install-third-party-extensions.sh 5.3.7; \
    sh /tmp/php-scripts/purge-build-deps.sh

COPY common/conf.d/zz-runtime.ini /usr/local/etc/php/conf.d/
ENV PHP_DISPLAY_ERRORS=0
WORKDIR /app

RUN apk add --no-cache gnu-libiconv imagemagick

# Use GNU libiconv for PHP 7.2's built-in iconv on Alpine 3.12.
ENV LD_PRELOAD=/usr/lib/preloadable_libiconv.so

RUN --mount=type=bind,source=verify.php,target=/tmp/verify.php \
    php /tmp/verify.php 7.2
