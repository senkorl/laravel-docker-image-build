# 单独运行镜像

## PHP CLI 和 Artisan

在 Laravel 项目根目录运行。用开发版镜像安装 Composer 依赖，再用独立 PHP CLI 镜像运行 Artisan。以下示例把开发服务器映射到本机的 `8080` 端口。

```sh
docker run --rm -v "$PWD:/app" senkorl/laravel-nginx-php-fpm:8.3-dev composer install

docker run --rm -it -p 127.0.0.1:8080:8000 -v "$PWD:/app" \
  senkorl/php:8.3 php artisan serve --host=0.0.0.0 --port=8000
```

## 本地开发版

已有 Composer 依赖和 `.env` 的项目可以直接运行组合镜像。在镜像仓库根目录运行 `docker buildx bake --load laravel-nginx-php-fpm-dev83`，然后在 Laravel 项目根目录运行以下命令。

```sh
docker run --rm --name laravel-nginx-php-fpm \
  --user "$(id -u):$(id -g)" \
  -p 127.0.0.1:8080:8080 -v "$PWD:/app" \
  senkorl/laravel-nginx-php-fpm:8.3-dev
```

打开 [http://127.0.0.1:8080](http://127.0.0.1:8080)。Nginx 的站点根目录是 `/app/public`，并通过容器内的 Unix socket `/tmp/laravel-nginx-php-fpm/fpm.sock` 连接 PHP-FPM。旧项目可按 PHP 版本构建 `laravel-nginx-php-fpm-dev72`、`laravel-nginx-php-fpm-dev73` 或 `laravel-nginx-php-fpm-dev74`，并使用对应的 `senkorl/laravel-nginx-php-fpm:<PHP 版本>-dev` 镜像标签。

PHP CLI、PHP-FPM 和组合镜像默认记录 PHP 错误日志，并关闭错误显示。本地调试时可传入 `-e PHP_DISPLAY_ERRORS=1`，两个本地 Compose 示例默认会开启。Laravel 自身的错误页由应用的 `APP_DEBUG` 控制。

使用开发版运行 CatchAdmin 时，可以在同一容器内安装后端和前端依赖。

```sh
docker run --rm -v "$PWD:/app" senkorl/laravel-nginx-php-fpm:8.3-dev composer install
docker run --rm -v "$PWD:/app" -w /app/web senkorl/laravel-nginx-php-fpm:8.3-dev yarn install
```

## Xdebug

开发版镜像内置 Xdebug，默认关闭。调试时可传入 `-e XDEBUG_MODE=debug`。从 Docker Desktop 容器连接宿主机 IDE 时可同时传入 `-e XDEBUG_CONFIG=client_host=host.docker.internal`。

## 线上生产版

运行 `docker buildx bake --load laravel-nginx-php-fpm83` 构建 `senkorl/laravel-nginx-php-fpm:8.3`。用开发版镜像作为应用 Dockerfile 的构建阶段，安装 Composer 生产依赖并构建前端资源。最终阶段以生产版为基础，把应用代码、`vendor/` 和前端产物放入 `/app` 下各自的目录。

部署时给 PHP-FPM 运行用户 `storage/` 和 `bootstrap/cache/` 的写权限，注入 `APP_ENV=production`、`APP_DEBUG=false` 和应用需要的环境变量。容器默认执行 `start-laravel-nginx-php-fpm`，通过 `8080` 端口提供 HTTP 服务。

## 启动 MySQL 和 Redis

先在终端导出本地开发用的 `MYSQL_ROOT_PASSWORD`，再运行以下命令。示例使用宿主机端口 `3307` 和 `6380`。

```sh
docker run -d --name laravel-mysql -p 127.0.0.1:3307:3306 \
  -e MYSQL_ROOT_PASSWORD -e MYSQL_DATABASE=laravel \
  -v laravel-mysql-data:/var/lib/mysql senkorl/mysql:8.4

docker run -d --name laravel-redis -p 127.0.0.1:6380:6379 \
  -v laravel-redis-data:/data senkorl/redis:7.4
```

## 启动 Elasticsearch

先在镜像仓库根目录运行 `docker buildx bake --load elasticsearch819`。在终端导出本地使用的 `ELASTIC_PASSWORD` 后，启动单节点服务。

```sh
docker run -d --name laravel-elasticsearch \
  -p 127.0.0.1:9200:9200 \
  -e discovery.type=single-node -e ELASTIC_PASSWORD \
  -v laravel-elasticsearch-data:/usr/share/elasticsearch/data \
  senkorl/elasticsearch:8.19
```

容器启动后，复制它生成的 CA 证书，再使用 `elastic` 账号验证 HTTPS 连接。

```sh
docker cp laravel-elasticsearch:/usr/share/elasticsearch/config/certs/http_ca.crt ./elasticsearch-ca.crt
curl --cacert ./elasticsearch-ca.crt --user elastic https://localhost:9200/_cluster/health
```
