# 本地应用连接测试中间件

在本机 Docker 运行 Laravel 代码。`app` 通过 Nginx 和 PHP-FPM 处理 Web 请求，`worker` 通过 PHP CLI 处理队列任务。两个服务通过同一份 `.env` 连接测试环境的数据库、Redis、Elasticsearch 等中间件。

## 准备项目

在镜像仓库根目录构建应用和队列镜像。

```sh
docker buildx bake --load dev83 php83
```

将 [`docker-compose.yaml`](docker-compose.yaml) 复制到 Laravel 项目根目录，并准备好容器可访问的测试环境 `.env`。

在 Laravel 项目根目录设置用户映射。

```sh
export LARAVEL_UID="$(id -u)" LARAVEL_GID="$(id -g)"
```

项目还没有 `vendor/` 时，运行 `docker compose -f docker-compose.yaml run --rm app composer install`。

## 启动

```sh
docker compose -f docker-compose.yaml up -d --wait
```

默认访问地址为 [http://127.0.0.1:8080](http://127.0.0.1:8080)。可通过 `LARAVEL_HTTP_PORT` 调整宿主机端口，通过 `LARAVEL_PHP_VERSION` 选择已构建的 PHP 版本。

## 队列

`worker` 使用 PHP CLI 镜像执行 `php artisan queue:work`，队列连接由项目 `.env` 中的 `QUEUE_CONNECTION` 决定。

```sh
docker compose -f docker-compose.yaml logs -f worker
```

## 停止

```sh
docker compose -f docker-compose.yaml down
```
