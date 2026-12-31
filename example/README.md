# Laravel 使用示例

## Compose 示例

| 示例 | 服务 | 用途 |
| --- | --- | --- |
| [仅启动应用](app-only/README.md) | app | 通过 Laravel 的 `.env` 连接测试环境 |
| [包含本地中间件](with-middleware/README.md) | app、init、worker、MySQL、Redis、Elasticsearch | 在本机运行应用及其依赖 |

选择一个示例，将该目录里的 `docker-compose.yaml` 复制到 Laravel 项目根目录。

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

已有 Composer 依赖和 `.env` 的项目可以直接运行组合镜像。首次初始化可用[包含本地中间件的 Compose 示例](with-middleware/README.md)。在镜像仓库根目录运行 `docker buildx bake --load dev83`，然后在 Laravel 项目根目录运行以下命令。

```sh
docker run --rm --name laravel-dev \
  --user "$(id -u):$(id -g)" \
  -p 127.0.0.1:8080:8080 -v "$PWD:/app" \
  laravel-images/dev:8.3
```

打开 [http://127.0.0.1:8080](http://127.0.0.1:8080)。Nginx 的站点根目录是 `/app/public`，PHP-FPM 在同一容器内监听 `127.0.0.1:9000`。旧项目可按 PHP 版本构建 `dev72`、`dev73` 或 `dev74`，并使用对应的 `laravel-images/dev:<PHP 版本>` 镜像标签。

## 启动 MySQL 和 Redis

先在终端导出本地开发用的 `MYSQL_ROOT_PASSWORD`，再运行以下命令。示例使用宿主机端口 `3307` 和 `6380`。

```sh
docker run -d --name laravel-mysql -p 127.0.0.1:3307:3306 \
  -e MYSQL_ROOT_PASSWORD -e MYSQL_DATABASE=laravel \
  -v laravel-mysql-data:/var/lib/mysql laravel-images/mysql:8.4

docker run -d --name laravel-redis -p 127.0.0.1:6380:6379 \
  -v laravel-redis-data:/data laravel-images/redis:7.4
```

## 启动 Elasticsearch

先在镜像仓库根目录运行 `docker buildx bake --load elasticsearch819`。在终端导出本地使用的 `ELASTIC_PASSWORD` 后，启动单节点服务。

```sh
docker run -d --name laravel-elasticsearch \
  -p 127.0.0.1:9200:9200 \
  -e discovery.type=single-node -e ELASTIC_PASSWORD \
  -v laravel-elasticsearch-data:/usr/share/elasticsearch/data \
  laravel-images/elasticsearch:8.19
```

容器启动后，复制它生成的 CA 证书，再使用 `elastic` 账号验证 HTTPS 连接。

```sh
docker cp laravel-elasticsearch:/usr/share/elasticsearch/config/certs/http_ca.crt ./elasticsearch-ca.crt
curl --cacert ./elasticsearch-ca.crt --user elastic https://localhost:9200/_cluster/health
```
