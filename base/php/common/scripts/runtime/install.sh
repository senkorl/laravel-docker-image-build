#!/bin/sh
set -eu

scripts=$(dirname "$0")
redis_version=$1
shift
base_packages=$(apt-mark showmanual)
build_packages="$(printf '%s' "$PHPIZE_DEPS" | tr '[:space:]' ' ') libc6-dev"

sh "$scripts/install-system-packages.sh"
sh "$scripts/install-core-extensions.sh" "$@"
sh "$scripts/install-runtime-extensions.sh" "$redis_version"

apt-mark auto '.*' >/dev/null
set --
for package in $base_packages; do
    case " $build_packages " in
        *" $package "*) ;;
        *) set -- "$@" "$package" ;;
    esac
done
apt-mark manual "$@" >/dev/null

# Retain the Debian libraries linked by PHP and the installed extensions.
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
