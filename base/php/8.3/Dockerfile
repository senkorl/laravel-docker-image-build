# syntax=docker/dockerfile:1.29.0

ARG PHP_VARIANT=cli

FROM composer:2.9.8 AS composer
FROM php:8.3.38-${PHP_VARIANT}-bookworm

COPY 8.3/debian.sources /etc/apt/sources.list.d/debian.sources
RUN --mount=type=bind,source=common/scripts/install-system-packages.sh,target=/tmp/install-system-packages.sh \
    sh /tmp/install-system-packages.sh

RUN --mount=type=bind,source=common/scripts/install-core-extensions.sh,target=/tmp/install-core-extensions.sh \
    sh /tmp/install-core-extensions.sh ftp

RUN --mount=type=bind,source=common/scripts/install-development-extensions.sh,target=/tmp/install-development-extensions.sh \
    sh /tmp/install-development-extensions.sh 3.4.5

COPY --from=composer /usr/bin/composer /usr/local/bin/composer
COPY common/conf.d/ /usr/local/etc/php/conf.d/
ENV PHP_DISPLAY_ERRORS=0
WORKDIR /app

RUN --mount=type=bind,source=verify.php,target=/tmp/verify.php \
    php /tmp/verify.php 8.3 && composer --version
