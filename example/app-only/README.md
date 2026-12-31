# 仅启动 Laravel 应用

这份示例只启动 `app`。数据库、Redis、Elasticsearch 和队列连接由 Laravel 项目的 `.env` 提供，可使用测试环境中从容器可访问的地址。

在镜像仓库根目录构建应用镜像。

```sh
docker buildx bake --load dev83
```

将 [`docker-compose.yaml`](docker-compose.yaml) 复制到 Laravel 项目根目录。准备好测试环境的 `.env` 和 Composer 依赖后，在项目根目录启动。

```sh
export LARAVEL_UID="$(id -u)" LARAVEL_GID="$(id -g)"
docker compose -f docker-compose.yaml up -d --wait
```

项目还没有 `vendor/` 时，可在启动前运行 `docker compose -f docker-compose.yaml run --rm app composer install`。

默认访问地址为 [http://127.0.0.1:8080](http://127.0.0.1:8080)。可通过 `LARAVEL_HTTP_PORT` 调整宿主机端口，通过 `LARAVEL_PHP_VERSION` 选择已构建的 PHP 版本。运行 `docker compose -f docker-compose.yaml down` 可关闭示例。
