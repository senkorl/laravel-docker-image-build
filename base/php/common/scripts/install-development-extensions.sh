#!/bin/sh
set -eu

download_extension() {
    name=$1
    release_url=$2
    extension_dir="/usr/src/php/ext/$name"

    mkdir "$extension_dir"
    curl --fail --silent --show-error --location --retry 3 --connect-timeout 15 --max-time 120 \
        "$release_url" --output "/tmp/$name.tar.gz"
    tar -xzf "/tmp/$name.tar.gz" --strip-components=1 -C "$extension_dir"
    rm "/tmp/$name.tar.gz"
}

xdebug_version=$1
redis_version=${2:-6.1.0}
docker-php-source extract

download_extension redis "https://codeload.github.com/phpredis/phpredis/tar.gz/refs/tags/$redis_version"
download_extension memcached https://codeload.github.com/php-memcached-dev/php-memcached/tar.gz/refs/tags/v3.3.0
download_extension imagick https://codeload.github.com/Imagick/imagick/tar.gz/refs/tags/3.8.0
download_extension xdebug "https://codeload.github.com/xdebug/xdebug/tar.gz/refs/tags/$xdebug_version"

docker-php-ext-install -j "$(nproc)" redis memcached imagick xdebug
docker-php-source delete
