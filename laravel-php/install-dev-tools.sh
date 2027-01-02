#!/bin/sh
set -eu

apt-get update
apt-get install -y --no-install-recommends $PHPIZE_DEPS git unzip
rm -rf /var/lib/apt/lists/*

xdebug_version=$(php -r 'echo PHP_VERSION_ID < 80000 ? "3.1.6" : "3.4.5";')
xdebug_archive=/tmp/xdebug.tar.gz
docker-php-source extract
mkdir /usr/src/php/ext/xdebug
curl --fail --silent --show-error --location --retry 3 --connect-timeout 15 --max-time 120 \
    "https://codeload.github.com/xdebug/xdebug/tar.gz/refs/tags/$xdebug_version" --output "$xdebug_archive"
tar -xzf "$xdebug_archive" --strip-components=1 -C /usr/src/php/ext/xdebug
rm "$xdebug_archive"
docker-php-ext-install -j "$(nproc)" xdebug
docker-php-source delete
printf '%s\n' 'xdebug.mode = "off"' > "$PHP_INI_DIR/conf.d/zz-xdebug.ini"

ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm
ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx
ln -s /opt/yarn/bin/yarn /usr/local/bin/yarn
ln -s /opt/yarn/bin/yarnpkg /usr/local/bin/yarnpkg
