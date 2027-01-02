# syntax=docker/dockerfile:1.29.0

ARG NGINX_IMAGE=senkorl/nginx:stable
ARG PHP_IMAGE=senkorl/php-fpm:8.3

FROM ${NGINX_IMAGE} AS web
FROM ${PHP_IMAGE} AS runtime

COPY --from=web /opt/nginx-runtime /opt/nginx-runtime
COPY nginx/nginx.conf /etc/laravel-nginx.conf
COPY --chmod=755 nginx/nginx /usr/local/bin/nginx

COPY php-fpm/zz-local-fastcgi.conf /usr/local/etc/php-fpm.d/
COPY --chmod=755 runtime/start /usr/local/bin/start

RUN --mount=type=tmpfs,target=/tmp set -eu; \
    php-fpm --test; \
    nginx -t; \
    php --version; \
    for tool in composer node npm npx yarn git gcc g++ make; do \
        if command -v "$tool" >/dev/null; then \
            printf 'Unexpected development tool: %s\n' "$tool" >&2; \
            exit 1; \
        fi; \
    done; \
    php -r 'exit(extension_loaded("xdebug") ? 1 : 0);'

EXPOSE 8080
STOPSIGNAL SIGTERM
CMD ["/usr/local/bin/start"]

FROM runtime AS production

FROM ${PHP_IMAGE} AS xdebug

RUN --mount=type=bind,source=build-xdebug.sh,target=/tmp/build-xdebug.sh set -eu; \
    apt-get update; \
    apt-get install -y --no-install-recommends $PHPIZE_DEPS; \
    rm -rf /var/lib/apt/lists/*; \
    sh /tmp/build-xdebug.sh

FROM runtime AS development

RUN --mount=type=bind,from=xdebug,source=/tmp/xdebug.so,target=/tmp/xdebug.so set -eu; \
    cp /tmp/xdebug.so "$(php-config --extension-dir)/xdebug.so"; \
    printf '%s\n' 'zend_extension=xdebug' 'xdebug.mode = "off"' > "$PHP_INI_DIR/conf.d/zz-xdebug.ini"; \
    php -r 'exit(extension_loaded("xdebug") && ini_get("xdebug.mode") === "off" ? 0 : 1);'
