group "default" {
  targets = ["php72", "php73", "php74", "php83", "node22", "mysql84", "redis74", "elasticsearch819", "nginx", "fpm", "dev"]
}

target "php72" {
  context    = "base/php"
  dockerfile = "7.2/Dockerfile"
  tags       = ["laravel-images/php:7.2"]
}

target "php73" {
  context    = "base/php"
  dockerfile = "7.3/Dockerfile"
  tags       = ["laravel-images/php:7.3"]
}

target "php74" {
  context    = "base/php"
  dockerfile = "7.4/Dockerfile"
  tags       = ["laravel-images/php:7.4"]
}

target "php83" {
  context    = "base/php"
  dockerfile = "8.3/Dockerfile"
  tags       = ["laravel-images/php:8.3"]
}

target "node22" {
  context = "base/node"
  tags    = ["laravel-images/node:22"]
}

target "mysql84" {
  context = "base/mysql"
  tags    = ["laravel-images/mysql:8.4"]
}

target "redis74" {
  context = "base/redis"
  tags    = ["laravel-images/redis:7.4"]
}

target "elasticsearch819" {
  context = "base/elasticsearch"
  tags    = ["laravel-images/elasticsearch:8.19"]
}

target "nginx" {
  context = "base/nginx"
  tags    = ["laravel-images/nginx:stable"]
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
  tags = ["laravel-images/php-fpm:${php}"]
}

target "dev" {
  name    = "dev${replace(php, ".", "")}"
  context = "dev"
  matrix = {
    php = ["7.2", "7.3", "7.4", "8.3"]
  }
  contexts = {
    node_base  = "target:node22"
    nginx_base = "target:nginx"
    php_base   = "target:fpm${replace(php, ".", "")}"
  }
  args = {
    NODE_IMAGE  = "node_base"
    NGINX_IMAGE = "nginx_base"
    PHP_IMAGE   = "php_base"
  }
  tags = ["laravel-images/dev:${php}"]
}
