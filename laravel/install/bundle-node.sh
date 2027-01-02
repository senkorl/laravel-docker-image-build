#!/bin/sh
set -eu

node=/usr/local/bin/node
libraries=/opt/node-runtime/lib
mkdir -p "$libraries"

dependencies=$(ldd "$node")
loader=$(printf '%s\n' "$dependencies" | awk '$1 ~ /^\/lib\/ld-musl-/ { print $1; exit }')
test -n "$loader"
cp -L "$loader" "$libraries/ld-musl.so.1"
printf '%s\n' "$dependencies" | awk '$2 == "=>" && $3 ~ /^\// { print $1, $3 }' |
while read -r soname source; do
    if [ "$source" = "$loader" ]; then
        ln -s ld-musl.so.1 "$libraries/$soname"
    else
        cp -L "$source" "$libraries/$soname"
    fi
done

# Set the ELF interpreter so Node and its child processes use the bundled libraries.
patchelf --set-interpreter "$libraries/ld-musl.so.1" --set-rpath "$libraries" "$node"
