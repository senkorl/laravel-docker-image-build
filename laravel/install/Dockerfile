# syntax=docker/dockerfile:1.29.0

ARG PHP_IMAGE=senkorl/php:8.3
ARG NODE_IMAGE=senkorl/node:22

FROM ${NODE_IMAGE} AS node
FROM ${PHP_IMAGE}

COPY --from=composer:2.9.8 /usr/bin/composer /usr/local/bin/composer
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/npm
COPY --from=node /opt/yarn /opt/yarn

RUN --mount=type=bind,source=link-node-tools.sh,target=/tmp/link-node-tools.sh set -eu; \
    apt-get update; \
    apt-get install -y --no-install-recommends git unzip libstdc++6; \
    rm -rf /var/lib/apt/lists/*; \
    sh /tmp/link-node-tools.sh; \
    composer --version; \
    node --version; \
    npm --version; \
    npx --version; \
    yarn --version; \
    if command -v nginx >/dev/null || command -v php-fpm >/dev/null; then \
        printf 'The install image requires a PHP CLI base.\n' >&2; \
        exit 1; \
    fi
