# syntax=docker/dockerfile:1.29.0

ARG PHP_VARIANT=cli

FROM composer:2.9.8 AS composer
FROM php:8.3.38-${PHP_VARIANT}-bookworm AS runtime

COPY 8.3/debian.sources /etc/apt/sources.list.d/debian.sources

RUN --mount=type=bind,source=common/scripts/runtime,target=/tmp/php-scripts/runtime \
    --mount=type=bind,source=common/scripts/download-extension.sh,target=/tmp/php-scripts/download-extension.sh \
    sh /tmp/php-scripts/runtime/install.sh 6.1.0 ftp

COPY common/conf.d/zz-runtime.ini /usr/local/etc/php/conf.d/
ENV PHP_DISPLAY_ERRORS=0
WORKDIR /app

RUN --mount=type=bind,source=verify.php,target=/tmp/verify.php \
    php /tmp/verify.php 8.3

FROM runtime AS development

COPY --from=composer /usr/bin/composer /usr/local/bin/composer
COPY common/conf.d/zz-xdebug.ini /usr/local/etc/php/conf.d/
RUN --mount=type=bind,source=common/scripts/development,target=/tmp/php-scripts/development \
    --mount=type=bind,source=common/scripts/download-extension.sh,target=/tmp/php-scripts/download-extension.sh \
    --mount=type=bind,source=verify.php,target=/tmp/verify.php \
    sh /tmp/php-scripts/development/install.sh 3.4.5 \
    && php /tmp/verify.php 8.3 development \
    && composer --version
