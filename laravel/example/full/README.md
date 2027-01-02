# full

在本机 Docker 中运行 Laravel Web、队列、MySQL、Redis 和 Elasticsearch。

## 准备项目

1. 在镜像仓库根目录构建安装镜像、开发版 Web 镜像，以及 MySQL、Redis 和 Elasticsearch 镜像。

   ```sh
   docker buildx bake --load laravel-install83 laravel-nginx-php-fpm-dev83 mysql84 redis74 elasticsearch819
   ```

2. 将 [docker-compose.yaml](docker-compose.yaml) 复制到 Laravel 项目根目录。之后的 Compose 命令都在该目录执行。
3. 设置容器使用的 UID 和 GID，使容器创建的项目文件归当前用户所有。

   ```sh
   export LARAVEL_UID="$(id -u)" LARAVEL_GID="$(id -g)"
   ```

示例默认使用 PHP 8.3。可通过 `LARAVEL_PHP_VERSION` 选择已构建的版本。

## 启动

`init` 会安装 Composer 依赖，缺少 `.env` 时从 `.env.example` 创建，并在 `APP_KEY` 为空时生成密钥。初始化成功后，Compose 会启动 Web 和队列。

如果需要与另一套 Compose 环境并行运行，可用 `-p laravel-example` 为本示例指定独立的项目名。后续命令也使用这个项目名。

### 日常启动

数据库迁移已完成时，直接启动整套服务。

```sh
docker compose -f docker-compose.yaml up -d --wait
```

### 首次初始化数据库

先启动 Web 和依赖服务，完成迁移后再启动队列。

```sh
docker compose -f docker-compose.yaml up -d --wait app elasticsearch
docker compose -f docker-compose.yaml exec app php artisan migrate
docker compose -f docker-compose.yaml up -d --wait worker
```

## 应用地址

Web 默认访问地址为 [http://127.0.0.1:8080](http://127.0.0.1:8080)。

可通过 `LARAVEL_HTTP_PORT` 调整宿主机端口。

Web 和队列默认开启 Xdebug。每个 Web 请求都会尝试连接宿主机 IDE 的 `9003` 端口。在 PhpStorm 中开启 PHP 调试监听，并把项目目录映射到容器内的 `/app`。需要关闭时，将 `XDEBUG_MODE` 设为 `off` 后重新执行启动命令。

## 队列

`worker` 通过 PHP CLI 运行 `php artisan queue:work`，队列连接由项目的 `.env` 决定。要使用本机 Redis 队列，在项目的 `.env` 中设置 `QUEUE_CONNECTION=redis`。

调试队列时，先在 PhpStorm 开启监听，再启动 `worker`。如果它已使用当前配置运行，执行 `docker compose -f docker-compose.yaml restart worker`，让队列进程重新连接 IDE。

```sh
docker compose -f docker-compose.yaml logs -f worker
```

## 服务连接

以下地址供同一 Compose 网络内的 Laravel 容器使用。

| 服务 | Compose 默认值 | 接入方式 |
| --- | --- | --- |
| MySQL | `mysql:3306`，库名和用户名为 `laravel`，密码为 `laravel-local` | Compose 注入 `DB_*`。可用 `LARAVEL_DB_DATABASE`、`LARAVEL_DB_USERNAME` 和 `LARAVEL_DB_PASSWORD` 覆盖库名和账号 |
| Redis | `redis://redis:6379`，默认免密码 | Compose 注入 `REDIS_URL`、`REDIS_HOST` 和 `REDIS_PORT` |
| Elasticsearch | `https://elasticsearch:9200`，用户名为 `elastic`，密码为 `elastic-local` | 在 Laravel 的搜索客户端配置地址、认证和 CA 证书。可在首次启动前设置 `LARAVEL_ELASTICSEARCH_PASSWORD` |

三种服务都用 Compose 命名卷保存数据。MySQL 在首次初始化数据卷时读取库名和账号设置。

Elasticsearch 启动后，把 CA 证书复制到 Laravel 项目根目录，再把搜索客户端的 CA 路径设为 `/app/elasticsearch-ca.crt`。

```sh
docker compose -f docker-compose.yaml cp elasticsearch:/usr/share/elasticsearch/config/certs/http_ca.crt ./elasticsearch-ca.crt
```

## 停止

```sh
docker compose -f docker-compose.yaml down
```
