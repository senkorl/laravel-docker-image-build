group "default" {
  targets = ["php74", "php83"]
}

target "php74" {
  context    = "php"
  dockerfile = "7.4/Dockerfile"
  tags       = ["laravel-docker/php:7.4"]
}

target "php83" {
  context    = "php"
  dockerfile = "8.3/Dockerfile"
  tags       = ["laravel-docker/php:8.3"]
}
