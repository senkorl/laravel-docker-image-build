# 本地应用连接测试中间件

在本机 Docker 运行 Laravel 代码。`app` 通过 Nginx 和 PHP-FPM 处理 Web 请求，`worker` 通过 PHP CLI 处理队列任务。两个服务共享 Compose 注入的连接变量，用于连接测试环境的中间件。

## 准备项目

在镜像仓库根目录构建应用和队列镜像。

```sh
docker buildx bake --load dev83 php83
```

将 [`docker-compose.yaml`](docker-compose.yaml) 复制到 Laravel 项目根目录。

在 Laravel 项目根目录设置用户映射。

```sh
export LARAVEL_UID="$(id -u)" LARAVEL_GID="$(id -g)"
```

项目还没有 `vendor/` 时，运行 `docker compose -f docker-compose.yaml run --rm app composer install`。

## 中间件连接

Compose 默认使用 MySQL（端口 `3306`，库名和用户名为 `laravel`）和 Redis（端口 `6379`），队列默认使用 Redis。默认主机名 `db.test.example` 和 `redis.test.example` 是占位地址。

启动前，用终端环境变量、项目 `.env` 或单独的环境文件提供实际地址和认证信息。只需填写要覆盖的值。以下示例中的地址和密码需替换成测试环境的值。

```dotenv
DB_HOST=your-test-db.example
DB_PASSWORD=your-test-db-password
REDIS_HOST=your-test-redis.example
REDIS_PASSWORD=your-test-redis-password
```

Elasticsearch 等依赖使用项目或客户端定义的变量名。需要时，将对应变量名加到 Compose 顶部共享的 `environment` 中，并按上述方式提供值。

## 启动

```sh
docker compose -f docker-compose.yaml up -d --wait
```

如果连接变量放在单独的 `.env.middleware`，启动时指定该文件。

```sh
docker compose --env-file .env.middleware -f docker-compose.yaml up -d --wait
```

默认访问地址为 [http://127.0.0.1:8080](http://127.0.0.1:8080)。可通过 `LARAVEL_HTTP_PORT` 调整宿主机端口，通过 `LARAVEL_PHP_VERSION` 选择已构建的 PHP 版本。

## 队列

`worker` 使用 PHP CLI 镜像执行 `php artisan queue:work`，队列连接由项目的队列配置决定，通常使用 `QUEUE_CONNECTION`，部分旧项目使用 `QUEUE_DRIVER`。

```sh
docker compose -f docker-compose.yaml logs -f worker
```

## 停止

```sh
docker compose -f docker-compose.yaml down
```
