#!/bin/sh
set -eu

. "$(dirname "$0")/../download-extension.sh"

redis_version=$1
docker-php-source extract

download_extension redis "https://codeload.github.com/phpredis/phpredis/tar.gz/refs/tags/$redis_version"
download_extension memcached https://codeload.github.com/php-memcached-dev/php-memcached/tar.gz/refs/tags/v3.3.0
download_extension imagick https://codeload.github.com/Imagick/imagick/tar.gz/refs/tags/3.8.0

docker-php-ext-install -j "$(nproc)" redis memcached imagick
docker-php-source delete
