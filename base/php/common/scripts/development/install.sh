#!/bin/sh
set -eu

. "$(dirname "$0")/../download-extension.sh"

apt-get update
apt-get install -y --no-install-recommends $PHPIZE_DEPS git unzip
rm -rf /var/lib/apt/lists/*

docker-php-source extract
download_extension xdebug "https://codeload.github.com/xdebug/xdebug/tar.gz/refs/tags/$1"
docker-php-ext-install -j "$(nproc)" xdebug
docker-php-source delete
