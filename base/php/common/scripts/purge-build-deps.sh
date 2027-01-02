#!/bin/sh
set -eu

# Register the libraries linked by the extensions before removing build packages.
runtime_deps=$(scanelf --needed --nobanner --format '%n#p' --recursive "$(php-config --extension-dir)" \
    | tr ',' '\n' \
    | sort -u \
    | awk 'NF && system("test -e /usr/local/lib/" $1) != 0 { print "so:" $1 }')

apk add --no-cache --virtual .php-extension-rundeps $runtime_deps
apk del --no-network .php-build-deps
