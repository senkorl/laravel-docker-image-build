# syntax=docker/dockerfile:1.29.0

ARG PHP_IMAGE=senkorl/php:8.3
ARG NODE_IMAGE=senkorl/node:22

FROM ${NODE_IMAGE} AS node

RUN --mount=type=bind,source=bundle-node.sh,target=/tmp/bundle-node.sh set -eu; \
    apk add --no-cache patchelf; \
    sh /tmp/bundle-node.sh

FROM ${PHP_IMAGE}

COPY --from=composer:2.9.8 /usr/bin/composer /usr/local/bin/composer
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /opt/node-runtime /opt/node-runtime
COPY --from=node /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/npm
COPY --from=node /opt/yarn /opt/yarn

RUN --mount=type=bind,source=link-node-tools.sh,target=/tmp/link-node-tools.sh set -eu; \
    apk add --no-cache git unzip; \
    sh /tmp/link-node-tools.sh; \
    composer --version; \
    node --version; \
    npm --version; \
    npx --version; \
    yarn --version; \
    node -e 'if (process.execPath !== "/usr/local/bin/node") process.exit(1)'; \
    if command -v nginx >/dev/null || command -v php-fpm >/dev/null; then \
        printf 'The install image requires a PHP CLI base.\n' >&2; \
        exit 1; \
    fi
