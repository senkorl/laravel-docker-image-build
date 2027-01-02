# syntax=docker/dockerfile:1.29.0

ARG PHP_VARIANT=cli

FROM php:8.3.38-${PHP_VARIANT}-bookworm

COPY 8.3/debian.sources /etc/apt/sources.list.d/debian.sources

RUN --mount=type=bind,source=common/scripts/install-extensions.sh,target=/tmp/install-extensions.sh \
    sh /tmp/install-extensions.sh 6.1.0 ftp

COPY common/conf.d/zz-runtime.ini /usr/local/etc/php/conf.d/
ENV PHP_DISPLAY_ERRORS=0
WORKDIR /app

RUN --mount=type=bind,source=verify.php,target=/tmp/verify.php \
    php /tmp/verify.php 8.3
