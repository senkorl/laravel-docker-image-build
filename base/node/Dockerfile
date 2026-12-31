FROM node:22.24.0-bookworm-slim

RUN set -eu; \
    mv "/opt/yarn-v${YARN_VERSION}" /opt/yarn; \
    ln -sfn /opt/yarn/bin/yarn /usr/local/bin/yarn; \
    ln -sfn /opt/yarn/bin/yarnpkg /usr/local/bin/yarnpkg; \
    node --version; \
    npm --version; \
    yarn --version

WORKDIR /app
