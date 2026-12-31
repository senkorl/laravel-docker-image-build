ARG NODE_IMAGE=laravel-docker/node:22
ARG PHP_IMAGE=laravel-docker/php:8.3

FROM ${NODE_IMAGE} AS node
FROM ${PHP_IMAGE} AS development

COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/npm
COPY --from=node /opt/yarn /opt/yarn

RUN set -eu; \
    ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm; \
    ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx; \
    ln -s /opt/yarn/bin/yarn /usr/local/bin/yarn; \
    ln -s /opt/yarn/bin/yarnpkg /usr/local/bin/yarnpkg; \
    php --version; \
    composer --version; \
    node --version; \
    npm --version; \
    npx --version; \
    yarn --version
