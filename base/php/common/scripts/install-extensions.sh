#!/bin/sh
set -eu

scripts_dir=$(dirname "$0")
redis_version=$1
shift
base_packages=$(apt-mark showmanual)
build_packages="$(printf '%s' "$PHPIZE_DEPS" | tr '[:space:]' ' ') libc6-dev"

sh "$scripts_dir/install-system-packages.sh"
sh "$scripts_dir/install-bundled-extensions.sh" "$@"
sh "$scripts_dir/install-third-party-extensions.sh" "$redis_version"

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
