group "default" {
  targets = [
    "php72", "php73", "php74", "php83", "fpm", "nginx", "node22",
    "mysql84", "redis74", "elasticsearch819",
    "laravel-install", "laravel-nginx-php-fpm",
  ]
}

target "php72" {
  context    = "base/php"
  dockerfile = "7.2/Dockerfile"
  tags       = ["senkorl/php:7.2"]
}

target "php73" {
  context    = "base/php"
  dockerfile = "7.3/Dockerfile"
  tags       = ["senkorl/php:7.3"]
}

target "php74" {
  context    = "base/php"
  dockerfile = "7.4/Dockerfile"
  tags       = ["senkorl/php:7.4"]
}

target "php83" {
  context    = "base/php"
  dockerfile = "8.3/Dockerfile"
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
  name       = "fpm${replace(php, ".", "")}"
  context    = "base/php"
  dockerfile = "${php}/Dockerfile"
  matrix = {
    php = ["7.2", "7.3", "7.4", "8.3"]
  }
  args = {
    PHP_VARIANT = "fpm"
  }
  tags = ["senkorl/php-fpm:${php}"]
}

target "laravel-install" {
  name    = "laravel-install${replace(php, ".", "")}"
  context = "laravel/install"
  matrix = {
    php = ["7.2", "7.3", "7.4", "8.3"]
  }
  contexts = {
    php_base  = "target:php${replace(php, ".", "")}"
    node_base = "target:node22"
  }
  args = {
    PHP_IMAGE  = "php_base"
    NODE_IMAGE = "node_base"
  }
  tags = ["senkorl/laravel-install:${php}"]
}

target "laravel-nginx-php-fpm" {
  name    = "laravel-nginx-php-fpm${suffix}${replace(php, ".", "")}"
  context = "laravel/nginx-php-fpm"
  matrix = {
    php    = ["7.2", "7.3", "7.4", "8.3"]
    suffix = ["", "-prod"]
  }
  target = suffix == "" ? "development" : "production"
  contexts = {
    nginx_base = "target:nginx"
    php_base   = "target:fpm${replace(php, ".", "")}"
  }
  args = {
    NGINX_IMAGE = "nginx_base"
    PHP_IMAGE   = "php_base"
  }
  tags = ["senkorl/laravel-nginx-php-fpm:${php}-alpine-${suffix == "" ? "dev" : "prod"}"]
}
