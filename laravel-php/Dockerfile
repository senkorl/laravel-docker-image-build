# syntax=docker/dockerfile:1.29.0

ARG NODE_IMAGE=senkorl/node:22
ARG NGINX_IMAGE=senkorl/nginx:stable
ARG PHP_IMAGE=senkorl/php-fpm:8.3

FROM ${NODE_IMAGE} AS node
FROM ${NGINX_IMAGE} AS web
FROM ${PHP_IMAGE} AS runtime

COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/npm
COPY --from=node /opt/yarn /opt/yarn
RUN --mount=type=bind,source=node/link-tools.sh,target=/tmp/link-node-tools.sh \
    sh /tmp/link-node-tools.sh

COPY --from=web /opt/nginx-runtime /opt/nginx-runtime
COPY nginx/nginx.conf /etc/laravel-nginx.conf
COPY --chmod=755 nginx/nginx /usr/local/bin/nginx

COPY php-fpm/zz-local-fastcgi.conf /usr/local/etc/php-fpm.d/
COPY --chmod=755 runtime/start-laravel-php /usr/local/bin/start-laravel-php

RUN --mount=type=tmpfs,target=/tmp set -eu; \
    php-fpm --test; \
    nginx -t; \
    php --version; \
    composer --version; \
    node --version; \
    npm --version; \
    npx --version; \
    yarn --version

EXPOSE 8080
STOPSIGNAL SIGTERM
CMD ["/usr/local/bin/start-laravel-php"]
