#!/bin/sh
set -eu

download_extension() {
    name=$1
    url=$2
    extension_dir="/usr/src/php/ext/$name"
    archive="/tmp/$name.tar.gz"

    mkdir "$extension_dir"
    curl --fail --silent --show-error --location --retry 3 --connect-timeout 15 --max-time 120 \
        "$url" --output "$archive"
    tar -xzf "$archive" --strip-components=1 -C "$extension_dir"
    rm "$archive"
}

redis_version=$1
shift
base_packages=$(apt-mark showmanual)
build_packages="$(printf '%s' "$PHPIZE_DEPS" | tr '[:space:]' ' ') libc6-dev"

apt-get update
apt-get install -y --no-install-recommends \
    libfreetype6-dev \
    libgmp-dev \
    libicu-dev \
    libjpeg62-turbo-dev \
    libmagickwand-dev \
    libmemcached-dev \
    libpng-dev \
    libpq-dev \
    libsasl2-dev \
    libwebp-dev \
    libxml2-dev \
    libzip-dev \
    zlib1g-dev

if php -r 'exit(PHP_VERSION_ID < 70400 ? 0 : 1);'; then
    docker-php-ext-configure gd --with-freetype-dir=/usr --with-jpeg-dir=/usr --with-png-dir=/usr --with-webp-dir=/usr
    docker-php-ext-configure zip --with-libzip
else
    docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp
fi

docker-php-source extract
download_extension redis "https://codeload.github.com/phpredis/phpredis/tar.gz/refs/tags/$redis_version"
download_extension memcached https://codeload.github.com/php-memcached-dev/php-memcached/tar.gz/refs/tags/v3.3.0
download_extension imagick https://codeload.github.com/Imagick/imagick/tar.gz/refs/tags/3.8.0

docker-php-ext-install -j "$(nproc)" \
    bcmath exif gd gettext gmp intl mysqli pcntl pdo_mysql pdo_pgsql pgsql soap sockets zip \
    redis memcached imagick "$@"
docker-php-source delete

# Keep the base packages and the libraries used by PHP, then remove build dependencies.
apt-mark auto '.*' >/dev/null
set --
for package in $base_packages; do
    case " $build_packages " in
        *" $package "*) ;;
        *) set -- "$@" "$package" ;;
    esac
done
apt-mark manual "$@" >/dev/null

ldd "$(command -v php)" "$(php-config --extension-dir)"/*.so \
    | awk '/=> \// {
        library = $(NF - 1)
        if (library !~ /^\/usr\/local\//) {
            sub(/^\/(usr\/)?/, "", library)
            print "*" library
        }
    }' \
    | sort -u \
    | xargs -r dpkg-query --search \
    | cut -d: -f1 \
    | sort -u \
    | xargs -r apt-mark manual

apt-get purge -y --auto-remove -o APT::AutoRemove::RecommendsImportant=false
rm -rf /var/lib/apt/lists/*
