# syntax=docker/dockerfile:1.29.0

ARG PHP_VARIANT=cli

FROM php:7.2.34-${PHP_VARIANT}-alpine3.12 AS upstream

FROM alpine:3.25 AS iconv

# PHP 7.2 has iconv built in. Resolve its calls with GNU libiconv without a global LD_PRELOAD.
RUN --mount=from=upstream,source=/usr/local,target=/mnt/php \
    set -eu; \
    apk add --no-cache patchelf; \
    for binary in bin/php sbin/php-fpm; do \
        if [ -x "/mnt/php/$binary" ]; then \
            install -D "/mnt/php/$binary" "/out/$binary"; \
            patchelf --no-sort --add-needed /usr/lib/preloadable_libiconv.so "/out/$binary"; \
        fi; \
    done

FROM upstream

RUN --mount=type=bind,source=common/scripts,target=/tmp/php-scripts \
    set -eu; \
    sh /tmp/php-scripts/install-system-packages.sh postgresql-dev; \
    sh /tmp/php-scripts/install-bundled-extensions.sh opcache; \
    sh /tmp/php-scripts/install-third-party-extensions.sh 5.3.7; \
    sh /tmp/php-scripts/purge-build-deps.sh

COPY common/conf.d/zz-runtime.ini /usr/local/etc/php/conf.d/
COPY --from=iconv /out/ /usr/local/
ENV PHP_DISPLAY_ERRORS=0
WORKDIR /app

RUN --mount=type=bind,source=verify.php,target=/tmp/verify.php \
    apk add --no-cache gnu-libiconv imagemagick \
    && php /tmp/verify.php 7.2
