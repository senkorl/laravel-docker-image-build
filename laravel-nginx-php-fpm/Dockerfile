# syntax=docker/dockerfile:1.29.0

ARG NODE_IMAGE=senkorl/node:22
ARG NGINX_IMAGE=senkorl/nginx:stable
ARG PHP_IMAGE=senkorl/php-fpm:8.3

FROM ${NGINX_IMAGE} AS web
FROM ${PHP_IMAGE} AS runtime

COPY --from=web /opt/nginx-runtime /opt/nginx-runtime
COPY nginx/nginx.conf /etc/laravel-nginx.conf
COPY --chmod=755 nginx/nginx /usr/local/bin/nginx

COPY php-fpm/zz-local-fastcgi.conf /usr/local/etc/php-fpm.d/
COPY --chmod=755 runtime/start-laravel-nginx-php-fpm /usr/local/bin/start-laravel-nginx-php-fpm

RUN --mount=type=tmpfs,target=/tmp set -eu; \
    php-fpm --test; \
    nginx -t; \
    php --version

EXPOSE 8080
STOPSIGNAL SIGTERM
CMD ["/usr/local/bin/start-laravel-nginx-php-fpm"]

FROM ${NODE_IMAGE} AS node
FROM runtime AS development

COPY --from=composer:2.9.8 /usr/bin/composer /usr/local/bin/composer
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/npm
COPY --from=node /opt/yarn /opt/yarn
RUN --mount=type=bind,source=install-xdebug.sh,target=/tmp/install-xdebug.sh \
    --mount=type=bind,source=link-node-tools.sh,target=/tmp/link-node-tools.sh set -eu; \
    apt-get update; \
    apt-get install -y --no-install-recommends $PHPIZE_DEPS git unzip; \
    rm -rf /var/lib/apt/lists/*; \
    sh /tmp/install-xdebug.sh; \
    sh /tmp/link-node-tools.sh; \
    composer --version; \
    node --version; \
    npm --version; \
    npx --version; \
    yarn --version; \
    php -r 'exit(extension_loaded("xdebug") && ini_get("xdebug.mode") === "off" ? 0 : 1);'

FROM runtime AS production

RUN set -eu; \
    for tool in composer node npm npx yarn git gcc g++ make; do \
        if command -v "$tool" >/dev/null; then \
            printf 'Unexpected development tool: %s\n' "$tool" >&2; \
            exit 1; \
        fi; \
    done; \
    php -r 'exit(extension_loaded("xdebug") ? 1 : 0);'
