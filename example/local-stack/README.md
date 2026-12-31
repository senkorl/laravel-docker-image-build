# Laravel 本地开发环境

Laravel 应用、队列 worker、MySQL、Redis 和 Elasticsearch 都在本机 Docker 运行。

## 准备项目

先在镜像仓库根目录构建应用、队列、数据库、缓存和搜索镜像。

```sh
docker buildx bake --load dev83 php83 mysql84 redis74 elasticsearch819
```

把 [`docker-compose.yaml`](docker-compose.yaml) 复制到 Laravel 项目根目录，在该目录执行以下命令。

```sh
export LARAVEL_UID="$(id -u)" LARAVEL_GID="$(id -g)"
```

## 启动

`init` 会安装 Composer 依赖，在没有 `.env` 时从 `.env.example` 创建配置，并只在 `APP_KEY` 为空时生成密钥。初始化成功后，Compose 会启动 `app` 和 `worker`。

### 日常启动

已完成数据库迁移的项目可直接启动整套服务。

```sh
docker compose -f docker-compose.yaml up -d --wait
```

### 首次初始化数据库

先启动 `app`、Elasticsearch 以及 `app` 依赖的服务。迁移完成后再启动队列。

```sh
docker compose -f docker-compose.yaml up -d --wait app elasticsearch
docker compose -f docker-compose.yaml exec app php artisan migrate
docker compose -f docker-compose.yaml up -d --wait worker
```

## 队列

`worker` 使用 PHP CLI 镜像运行 `php artisan queue:work`，队列连接取自项目的 `.env`。使用 Redis 队列时，设置 `QUEUE_CONNECTION=redis`。可用 `docker compose -f docker-compose.yaml logs -f worker` 查看日志。

## 地址与配置

应用通过容器网络访问 MySQL、Redis 和 Elasticsearch，数据保存在 Compose 的命名卷中。可在项目的 `.env` 或终端里设置 `LARAVEL_HTTP_PORT`、`LARAVEL_PHP_VERSION`、`LARAVEL_DB_DATABASE`、`LARAVEL_DB_USERNAME` 和 `LARAVEL_DB_PASSWORD`。MySQL 在首次初始化数据卷时读取数据库和账号设置。

默认访问地址为 [http://127.0.0.1:8080](http://127.0.0.1:8080)。

如果项目已有另一套正在运行的 Compose 服务，可在启动命令中加 `-p laravel-example`，使用独立的容器和卷。后续命令也使用相同的项目名。

## 在 Laravel 中连接 Elasticsearch

Elasticsearch 在 Compose 网络中的地址是 `https://elasticsearch:9200`，用户名为 `elastic`。本地开发密码默认为 `elastic-local`，可以在首次启动前通过 `LARAVEL_ELASTICSEARCH_PASSWORD` 设置。

将 Elasticsearch 的 CA 证书复制到 Laravel 项目后，在所用客户端中配置 HTTPS 地址、认证信息和容器内的 CA 路径 `/app/elasticsearch-ca.crt`。

```sh
docker compose -f docker-compose.yaml cp elasticsearch:/usr/share/elasticsearch/config/certs/http_ca.crt ./elasticsearch-ca.crt
```

## 停止

```sh
docker compose -f docker-compose.yaml down
```
