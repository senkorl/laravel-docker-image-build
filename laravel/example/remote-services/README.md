# 远程服务

在本机 Docker 中运行 Laravel Web 和队列，连接远程测试环境的数据库、Redis 等服务。

## 准备项目

1. 在镜像仓库根目录构建安装镜像和开发版 Web 镜像。

   ```sh
   docker buildx bake --load laravel-install83 laravel-nginx-php-fpm-dev83
   ```

2. 将 [docker-compose.yaml](docker-compose.yaml) 复制到 Laravel 项目根目录。之后的 Compose 命令都在该目录执行。
3. 在复制后的 Compose 文件顶部找到共享的 `environment`，填入测试环境的连接信息。 [服务连接](#服务连接)
4. 设置容器使用的 UID 和 GID，使容器创建的项目文件归当前用户所有。

   ```sh
   export LARAVEL_UID="$(id -u)" LARAVEL_GID="$(id -g)"
   ```

示例默认使用 PHP 8.3。可通过 `LARAVEL_PHP_VERSION` 选择已构建的版本。

## 启动

`init` 会安装 Composer 依赖，缺少 `.env` 时从 `.env.example` 创建，并在 `APP_KEY` 为空时生成密钥。初始化成功后，Compose 会启动 Web 和队列。

```sh
docker compose -f docker-compose.yaml up -d --wait
```

## 应用地址

Web 默认访问地址为 [http://127.0.0.1:8080](http://127.0.0.1:8080)。

可通过 `LARAVEL_HTTP_PORT` 调整宿主机端口。

Web 和队列默认开启 Xdebug。每个 Web 请求都会尝试连接宿主机 IDE 的 `9003` 端口。在 PhpStorm 中开启 PHP 调试监听，并把项目目录映射到容器内的 `/app`。需要关闭时，将 `XDEBUG_MODE` 设为 `off` 后重新执行启动命令。

## 队列

`worker` 通过 PHP CLI 运行 `php artisan queue:work`，默认使用 Redis。可用 `QUEUE_CONNECTION` 选择队列连接。部分旧项目使用 `QUEUE_DRIVER`。

调试队列时，先在 PhpStorm 开启监听，再启动 `worker`。如果它已使用当前配置运行，执行 `docker compose -f docker-compose.yaml restart worker`，让队列进程重新连接 IDE。

```sh
docker compose -f docker-compose.yaml logs -f worker
```

## 服务连接

MySQL 和 Redis 的默认地址是占位值。用实际测试环境的连接参数覆盖它们，Web 和队列会收到同一组变量。

| 服务 | Compose 默认值 | 接入方式 |
| --- | --- | --- |
| MySQL | `db.test.example:3306`，库名和用户名为 `laravel` | 提供 `DB_HOST` 和 `DB_PASSWORD`，按需覆盖其他 `DB_*` 变量 |
| Redis | `redis.test.example:6379` | 提供 `REDIS_HOST`，有认证时填写 `REDIS_PASSWORD`，有专用 ACL 用户时填写 `REDIS_USERNAME` |
| Elasticsearch | 由项目决定 | 使用项目的搜索客户端配置。需要由 Compose 注入的变量可加入文件顶部共享的 `environment` |

例如，把共享的 `environment` 中对应的几行改成测试环境的实际值。

```yaml
    DB_HOST: "your-test-db.example"
    DB_PASSWORD: "your-test-db-password"
    REDIS_HOST: "your-test-redis.example"
    REDIS_PASSWORD: "your-test-redis-password"
```

## 停止

```sh
docker compose -f docker-compose.yaml down
```
