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
