# laravel-docker-image-build

基于 Docker 官方镜像构建 Laravel 本地开发环境，提供 PHP CLI 和 Nginx + PHP-FPM 两种启动方式。PHP、Node.js 和 Nginx 可单独构建。组合镜像在同一个容器中运行 Nginx 和 PHP-FPM，并提供 Node.js 工具链。MySQL 和 Redis 作为独立的开发服务镜像。项目代码在运行容器时通过卷挂载。

| 镜像 | 基础 | 用途 |
| --- | --- | --- |
| `laravel-images/php:7.4` | `php:7.4.33-cli-bullseye` | 使用 PHP 7.4 的旧项目 |
| `laravel-images/php:8.3` | `php:8.3-cli-bookworm` | CatchAdmin V5 及其他支持 PHP 8.3 的项目 |
| `laravel-images/php-fpm:7.4` | `php:7.4.33-fpm-bullseye` | PHP 7.4 FastCGI 进程 |
| `laravel-images/php-fpm:8.3` | `php:8.3-fpm-bookworm` | PHP 8.3 FastCGI 进程 |
| `laravel-images/nginx:stable` | `nginx:stable-alpine` | 提供独立的 Nginx 镜像和供组合镜像复制的运行时 |
| `laravel-images/node:22` | `node:22-bookworm-slim` | Node.js 22、npm、npx 和 Yarn Classic |
| `laravel-images/mysql:8.4` | `mysql:8.4` | MySQL 8.4 LTS 数据库 |
| `laravel-images/redis:7.4` | `redis:7.4-alpine` | Redis 缓存、会话和队列 |
| `laravel-images/dev:7.4` | Nginx + PHP-FPM 7.4 + Node.js 22 | 旧项目的 PHP 和前端工具链 |
| `laravel-images/dev:8.3` | Nginx + PHP-FPM 8.3 + Node.js 22 | CatchAdmin V5 的 PHP 和前端工具链 |

## 构建

在仓库根目录运行。Buildx Bake 会把构建结果加载到本机 Docker。

```sh
docker buildx bake --load            # 构建全部镜像
docker buildx bake --load php74      # 只构建 PHP 7.4
docker buildx bake --load php83      # 只构建 PHP 8.3
docker buildx bake --load node22     # 只构建 Node.js 22
docker buildx bake --load mysql84    # 只构建 MySQL 8.4
docker buildx bake --load redis74    # 只构建 Redis 7.4
docker buildx bake --load nginx      # 只构建 Nginx
docker buildx bake --load fpm83      # 只构建 PHP-FPM 8.3
docker buildx bake --load fpm74      # 只构建 PHP-FPM 7.4
docker buildx bake --load dev83      # 组合镜像，PHP-FPM 8.3
docker buildx bake --load dev74      # 组合镜像，PHP-FPM 7.4
```

也可以直接使用版本目录中的 Dockerfile。两个 Dockerfile 的构建上下文都是 `base/php/`，以便访问共享脚本和配置。

```sh
docker build -f base/php/7.4/Dockerfile -t laravel-images/php:7.4 base/php
docker build -f base/php/8.3/Dockerfile -t laravel-images/php:8.3 base/php
```

`dev/Dockerfile` 使用 Nginx、Node.js 和 PHP-FPM 三个基础镜像。基础镜像已加载到本机 Docker 时，可直接构建。

```sh
docker build -t laravel-images/dev:8.3 dev
docker build --build-arg PHP_IMAGE=laravel-images/php-fpm:7.4 -t laravel-images/dev:7.4 dev
```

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

## 复制 Compose 示例到 Laravel 项目

先在镜像仓库中构建应用、队列、数据库和缓存镜像。

```sh
docker buildx bake --load dev83 php83 mysql84 redis74
```

把 [`example/docker-compose.yaml`](example/docker-compose.yaml) 复制到 Laravel 项目根目录。在已安装依赖并完成数据库迁移的项目中运行以下命令。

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

## 启动 MySQL 和 Redis

先在终端导出本地开发用的 `MYSQL_ROOT_PASSWORD`，再运行以下命令。示例使用宿主机端口 `3307` 和 `6380`。

```sh
docker run -d --name laravel-mysql -p 127.0.0.1:3307:3306 \
  -e MYSQL_ROOT_PASSWORD -e MYSQL_DATABASE=laravel \
  -v laravel-mysql-data:/var/lib/mysql laravel-images/mysql:8.4

docker run -d --name laravel-redis -p 127.0.0.1:6380:6379 \
  -v laravel-redis-data:/data laravel-images/redis:7.4
```

## PHP 扩展

| 用途 | 扩展 |
| --- | --- |
| Laravel 基础 | Ctype、cURL、DOM、Fileinfo、Filter、Hash、Mbstring、OpenSSL、PCRE、PDO、Session、Tokenizer、XML |
| 数据库 | PDO MySQL、MySQLi、PDO PostgreSQL、PgSQL、PDO SQLite、SQLite3 |
| 缓存和队列 | Redis、Memcached、PCNTL、POSIX |
| 图片和文档 | GD（JPEG、PNG、WebP、FreeType）、Imagick、Exif、ZIP、SimpleXML、XMLReader、XMLWriter |
| 其他 | BCMath、GMP、Intl、Gettext、FTP、SOAP、Sockets、Sodium、OPcache、Xdebug |

每次构建会检查 Composer、扩展是否加载及数据库驱动是否存在，并实际执行 SQLite 查询、GD 能力检查、Imagick 图片创建和 ZIP 读写。构建完成后可查看模块列表。

```sh
docker run --rm laravel-images/php:7.4 php -m
docker run --rm laravel-images/php:8.3 php -m
```

## 维护

- `base/php/7.4/Dockerfile` 和 `base/php/8.3/Dockerfile` 分别指定基础镜像、该版本需补装的内置扩展和 Xdebug 版本。7.4 的 Debian 软件源配置放在同目录。
- `base/php/common/scripts/` 按系统依赖、PHP 内置扩展、第三方扩展三个构建步骤分开。修改共享扩展时，同时更新 `base/php/verify.php` 检查项。
- `base/php/common/conf.d/` 保存开发参数和 Xdebug 配置。调整这里的配置会应用到两个版本。
- `base/node/Dockerfile` 定义独立的 Node.js 环境。
- `base/mysql/Dockerfile` 和 `base/redis/Dockerfile` 分别定义数据库和缓存镜像。
- `base/nginx/Dockerfile` 提供独立的 Nginx 镜像和供组合镜像复制的运行时。
- `dev/nginx/` 管理 Laravel 的 Web 入口和 Nginx 启动命令。
- `dev/php-fpm/` 配置 PHP-FPM 的 FastCGI 监听地址。
- `dev/node/` 在组合镜像中安装 npm、npx 和 Yarn 的命令入口。
- `dev/runtime/` 管理容器内的 Nginx 和 PHP-FPM 进程。
- `dev/Dockerfile` 定义组合镜像，`docker-bake.hcl` 负责关联基础镜像构建目标。
