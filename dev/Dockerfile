# syntax=docker/dockerfile:1

ARG NODE_IMAGE=laravel-docker-images/node:22
ARG NGINX_IMAGE=laravel-docker-images/nginx:stable
ARG PHP_IMAGE=laravel-docker-images/php-fpm:8.3

FROM ${NODE_IMAGE} AS node
FROM ${NGINX_IMAGE} AS web
FROM ${PHP_IMAGE} AS development

COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/npm
COPY --from=node /opt/yarn /opt/yarn
COPY --from=web /opt/nginx-runtime /opt/nginx-runtime
COPY nginx.conf /etc/laravel-nginx.conf
COPY zz-local-fastcgi.conf /usr/local/etc/php-fpm.d/
COPY --chmod=755 nginx start-dev /usr/local/bin/

RUN --mount=type=tmpfs,target=/tmp set -eu; \
    ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm; \
    ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx; \
    ln -s /opt/yarn/bin/yarn /usr/local/bin/yarn; \
    ln -s /opt/yarn/bin/yarnpkg /usr/local/bin/yarnpkg; \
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
CMD ["/usr/local/bin/start-dev"]
