# syntax=docker/dockerfile:1.29.0

ARG PHP_VARIANT=cli

FROM php:7.3.33-${PHP_VARIANT}-buster

COPY common/apt/buster.list /etc/apt/sources.list

RUN --mount=type=bind,source=common/scripts/install-extensions.sh,target=/tmp/install-extensions.sh \
    sh /tmp/install-extensions.sh 5.3.7 opcache

COPY common/conf.d/zz-runtime.ini /usr/local/etc/php/conf.d/
ENV PHP_DISPLAY_ERRORS=0
WORKDIR /app

RUN --mount=type=bind,source=verify.php,target=/tmp/verify.php \
    php /tmp/verify.php 7.3
