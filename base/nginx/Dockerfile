FROM nginx:1.30.9-alpine

# Keep Nginx compatible with the older Alpine releases used by some PHP images.
RUN set -eu; \
    runtime=/opt/nginx-runtime; \
    mkdir -p "$runtime/bin" "$runtime/lib" "$runtime/conf"; \
    cp /usr/sbin/nginx "$runtime/bin/"; \
    cp /etc/nginx/mime.types /etc/nginx/fastcgi_params "$runtime/conf/"; \
    dependencies="$(ldd /usr/sbin/nginx)"; \
    loader="$(printf '%s\n' "$dependencies" | awk '$1 ~ /^\/lib\/ld-musl-/ { print $1; exit }')"; \
    test -n "$loader"; \
    cp -L "$loader" "$runtime/lib/ld-musl.so.1"; \
    printf '%s\n' "$dependencies" | awk '$2 == "=>" && $3 ~ /^\// { print $1, $3 }' | \
    while read -r soname source; do \
        cp -L "$source" "$runtime/lib/$soname"; \
    done
