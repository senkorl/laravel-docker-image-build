# Laravel 使用示例

## 复制 Compose 示例到 Laravel 项目

先在镜像仓库根目录构建应用、队列、数据库和缓存镜像。

```sh
docker buildx bake --load dev83 php83 mysql84 redis74
```

把 [`docker-compose.yaml`](docker-compose.yaml) 复制到 Laravel 项目根目录。在已安装依赖并完成数据库迁移的项目中运行以下命令。

```sh
export LARAVEL_UID="$(id -u)" LARAVEL_GID="$(id -g)"
docker compose -f docker-compose.yaml up -d --wait
```

首次初始化项目时，先启动 `app` 及其依赖，再在容器中安装 PHP 依赖。

```sh
test -f .env || cp .env.example .env
export LARAVEL_UID="$(id -u)" LARAVEL_GID="$(id -g)"
docker compose -f docker-compose.yaml up -d --wait app
docker compose -f docker-compose.yaml exec app composer install
```

如果 `.env` 的 `APP_KEY` 为空，运行 `docker compose -f docker-compose.yaml exec app php artisan key:generate`。准备好配置后，运行 `docker compose -f docker-compose.yaml exec app php artisan migrate` 初始化数据库。最后运行 `docker compose -f docker-compose.yaml up -d --wait worker` 启动队列进程。

`worker` 使用 PHP CLI 镜像运行 `php artisan queue:work`，队列连接取自项目的 `.env`。使用 Redis 队列时，设置 `QUEUE_CONNECTION=redis`。可用 `docker compose -f docker-compose.yaml logs -f worker` 查看日志。

打开 [http://127.0.0.1:8080](http://127.0.0.1:8080)。应用通过容器网络访问 MySQL 和 Redis，数据保存在 Compose 的命名卷中。可在项目的 `.env` 或终端里设置 `LARAVEL_HTTP_PORT`、`LARAVEL_PHP_VERSION`、`LARAVEL_DB_DATABASE`、`LARAVEL_DB_USERNAME` 和 `LARAVEL_DB_PASSWORD`。MySQL 在首次初始化数据卷时读取数据库和账号设置。

如果项目已有另一套正在运行的 Compose 服务，可在启动命令中加 `-p laravel-example`，使用独立的容器和卷。后续命令也使用相同的项目名。

在项目根目录运行 `docker compose -f docker-compose.yaml down` 可关闭示例。

## 在 Laravel 项目中使用

在 Laravel 项目根目录运行。以下示例把容器的开发服务器映射到本机的 `8080` 端口。

```sh
docker run --rm -v "$PWD:/app" laravel-images/php:8.3 composer install

docker run --rm -it -p 127.0.0.1:8080:8000 -v "$PWD:/app" \
  laravel-images/php:8.3 php artisan serve --host=0.0.0.0 --port=8000
```

使用组合镜像运行 CatchAdmin 时，可以在同一容器内安装后端和前端依赖。

```sh
docker run --rm -v "$PWD:/app" laravel-images/dev:8.3 composer install
docker run --rm -v "$PWD:/app" -w /app/web laravel-images/dev:8.3 yarn install
```

两版镜像的 Xdebug 默认关闭。调试时可传入 `-e XDEBUG_MODE=debug`。从 Docker Desktop 容器连接宿主机 IDE 时可同时传入 `-e XDEBUG_CONFIG=client_host=host.docker.internal`。

## 在组合容器中使用 Nginx + PHP-FPM

先为 Laravel 项目安装 Composer 依赖并配置 `.env`。在镜像仓库根目录运行 `docker buildx bake --load dev83`，然后在 Laravel 项目根目录运行以下命令。

```sh
docker run --rm --name laravel-dev \
  --user "$(id -u):$(id -g)" \
  -p 127.0.0.1:8080:8080 -v "$PWD:/app" \
  laravel-images/dev:8.3
```

打开 [http://127.0.0.1:8080](http://127.0.0.1:8080)。Nginx 的站点根目录是 `/app/public`，PHP-FPM 在同一容器内监听 `127.0.0.1:9000`。旧项目可构建 `dev74` 并使用 `laravel-images/dev:7.4`。

## 启动 MySQL 和 Redis

先在终端导出本地开发用的 `MYSQL_ROOT_PASSWORD`，再运行以下命令。示例使用宿主机端口 `3307` 和 `6380`。

```sh
docker run -d --name laravel-mysql -p 127.0.0.1:3307:3306 \
  -e MYSQL_ROOT_PASSWORD -e MYSQL_DATABASE=laravel \
  -v laravel-mysql-data:/var/lib/mysql laravel-images/mysql:8.4

docker run -d --name laravel-redis -p 127.0.0.1:6380:6379 \
  -v laravel-redis-data:/data laravel-images/redis:7.4
```
