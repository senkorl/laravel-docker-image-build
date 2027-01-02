group "default" {
  targets = ["php72", "php73", "php74", "php83", "node22", "mysql84", "redis74", "elasticsearch819", "nginx", "fpm", "laravel-php"]
}

target "php72" {
  context    = "base/php"
  dockerfile = "7.2/Dockerfile"
  target     = "development"
  tags       = ["senkorl/php:7.2"]
}

target "php73" {
  context    = "base/php"
  dockerfile = "7.3/Dockerfile"
  target     = "development"
  tags       = ["senkorl/php:7.3"]
}

target "php74" {
  context    = "base/php"
  dockerfile = "7.4/Dockerfile"
  target     = "development"
  tags       = ["senkorl/php:7.4"]
}

target "php83" {
  context    = "base/php"
  dockerfile = "8.3/Dockerfile"
  target     = "development"
  tags       = ["senkorl/php:8.3"]
}

target "node22" {
  context = "base/node"
  tags    = ["senkorl/node:22"]
}

target "mysql84" {
  context = "base/mysql"
  tags    = ["senkorl/mysql:8.4"]
}

target "redis74" {
  context = "base/redis"
  tags    = ["senkorl/redis:7.4"]
}

target "elasticsearch819" {
  context = "base/elasticsearch"
  tags    = ["senkorl/elasticsearch:8.19"]
}

target "nginx" {
  context = "base/nginx"
  tags    = ["senkorl/nginx:stable"]
}

target "fpm" {
  name       = "fpm${suffix}${replace(php, ".", "")}"
  context    = "base/php"
  dockerfile = "${php}/Dockerfile"
  matrix = {
    php    = ["7.2", "7.3", "7.4", "8.3"]
    suffix = ["", "-dev"]
  }
  target = suffix == "" ? "runtime" : "development"
  args = {
    PHP_VARIANT = "fpm"
  }
  tags = ["senkorl/php-fpm:${php}${suffix}"]
}

target "laravel-php" {
  name    = "laravel-php${suffix}${replace(php, ".", "")}"
  context = "laravel-php"
  matrix = {
    php    = ["7.2", "7.3", "7.4", "8.3"]
    suffix = ["", "-dev"]
  }
  target = suffix == "" ? "production" : "development"
  contexts = merge({
    nginx_base = "target:nginx"
    php_base   = "target:fpm${suffix}${replace(php, ".", "")}"
  }, suffix == "" ? {} : { node_base = "target:node22" })
  args = merge({
    NGINX_IMAGE = "nginx_base"
    PHP_IMAGE   = "php_base"
  }, suffix == "" ? {} : { NODE_IMAGE = "node_base" })
  tags = ["senkorl/laravel-php:${php}${suffix}"]
}
