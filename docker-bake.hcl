group "default" {
  targets = ["php74", "php83", "node22", "mysql84", "redis74", "dev"]
}

target "php74" {
  context    = "base/php"
  dockerfile = "7.4/Dockerfile"
  tags       = ["laravel-docker/php:7.4"]
}

target "php83" {
  context    = "base/php"
  dockerfile = "8.3/Dockerfile"
  tags       = ["laravel-docker/php:8.3"]
}

target "node22" {
  context = "base/node"
  tags    = ["laravel-docker/node:22"]
}

target "mysql84" {
  context = "base/mysql"
  tags    = ["laravel-docker/mysql:8.4"]
}

target "redis74" {
  context = "base/redis"
  tags    = ["laravel-docker/redis:7.4"]
}

target "dev" {
  name    = "dev${replace(php, ".", "")}"
  context = "dev"
  matrix = {
    php = ["7.4", "8.3"]
  }
  contexts = {
    node_base = "target:node22"
    php_base  = "target:php${replace(php, ".", "")}"
  }
  args = {
    NODE_IMAGE = "node_base"
    PHP_IMAGE  = "php_base"
  }
  tags = ["laravel-docker/dev:${php}"]
}
