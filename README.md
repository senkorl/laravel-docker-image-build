# laravel-docker-image-build

构建 Laravel 线上运行和本地开发所需的 Docker 镜像。`laravel-php` 镜像提供 Nginx、PHP-FPM 和 Node.js，容器默认启动 Nginx 和 PHP-FPM。仓库也提供独立的 PHP CLI 和中间件镜像。

## 使用示例

[查看 Laravel 使用示例](laravel-example/README.md)

## 镜像

| 镜像 | 基础 | 用途 |
| --- | --- | --- |
| `senkorl/php:7.2` | `php:7.2.34-cli-buster` | 使用 PHP 7.2 的旧项目 |
| `senkorl/php:7.3` | `php:7.3.33-cli-buster` | 使用 PHP 7.3 的旧项目 |
| `senkorl/php:7.4` | `php:7.4.33-cli-bullseye` | 使用 PHP 7.4 的旧项目 |
| `senkorl/php:8.3` | `php:8.3.38-cli-bookworm` | CatchAdmin V5 及其他支持 PHP 8.3 的项目 |
| `senkorl/php-fpm:7.2` | `php:7.2.34-fpm-buster` | PHP 7.2 FastCGI 进程 |
| `senkorl/php-fpm:7.3` | `php:7.3.33-fpm-buster` | PHP 7.3 FastCGI 进程 |
| `senkorl/php-fpm:7.4` | `php:7.4.33-fpm-bullseye` | PHP 7.4 FastCGI 进程 |
| `senkorl/php-fpm:8.3` | `php:8.3.38-fpm-bookworm` | PHP 8.3 FastCGI 进程 |
| `senkorl/nginx:stable` | `nginx:1.30.9-alpine` | 提供独立的 Nginx 镜像和供组合镜像复制的运行时 |
| `senkorl/node:22` | `node:22.24.0-bookworm-slim` | Node.js 22、npm、npx 和 Yarn Classic |
| `senkorl/mysql:8.4` | `mysql:8.4.13` | MySQL 8.4 LTS 数据库 |
| `senkorl/redis:7.4` | `redis:7.4.12-alpine` | Redis 缓存、会话和队列 |
| `senkorl/elasticsearch:8.19` | `docker.elastic.co/elasticsearch/elasticsearch:8.19.27` | Elasticsearch 搜索服务 |
| `senkorl/laravel-php:7.2` | Nginx + PHP-FPM 7.2 + Node.js 22 | 使用 PHP 7.2 的旧项目 |
| `senkorl/laravel-php:7.3` | Nginx + PHP-FPM 7.3 + Node.js 22 | 使用 PHP 7.3 的旧项目 |
| `senkorl/laravel-php:7.4` | Nginx + PHP-FPM 7.4 + Node.js 22 | 使用 PHP 7.4 的旧项目 |
| `senkorl/laravel-php:8.3` | Nginx + PHP-FPM 8.3 + Node.js 22 | CatchAdmin V5 的 PHP 和前端工具链 |

## 构建

在仓库根目录运行。Buildx Bake 会把构建结果加载到本机 Docker。

```sh
docker buildx bake --load            # 构建全部镜像
docker buildx bake --load php72      # 只构建 PHP 7.2
docker buildx bake --load php73      # 只构建 PHP 7.3
docker buildx bake --load php74      # 只构建 PHP 7.4
docker buildx bake --load php83      # 只构建 PHP 8.3
docker buildx bake --load node22     # 只构建 Node.js 22
docker buildx bake --load mysql84    # 只构建 MySQL 8.4
docker buildx bake --load redis74    # 只构建 Redis 7.4
docker buildx bake --load elasticsearch819  # 只构建 Elasticsearch 8.19
docker buildx bake --load nginx      # 只构建 Nginx
docker buildx bake --load fpm83      # 只构建 PHP-FPM 8.3
docker buildx bake --load fpm74      # 只构建 PHP-FPM 7.4
docker buildx bake --load fpm73      # 只构建 PHP-FPM 7.3
docker buildx bake --load fpm72      # 只构建 PHP-FPM 7.2
docker buildx bake --load laravel-php83      # 组合镜像，PHP-FPM 8.3
docker buildx bake --load laravel-php74      # 组合镜像，PHP-FPM 7.4
docker buildx bake --load laravel-php73      # 组合镜像，PHP-FPM 7.3
docker buildx bake --load laravel-php72      # 组合镜像，PHP-FPM 7.2
```

也可以直接使用版本目录中的 Dockerfile。PHP 基础镜像 Dockerfile 的构建上下文都是 `base/php/`，以便访问共享脚本和配置。

```sh
docker build -f base/php/7.2/Dockerfile -t senkorl/php:7.2 base/php
docker build -f base/php/7.3/Dockerfile -t senkorl/php:7.3 base/php
docker build -f base/php/7.4/Dockerfile -t senkorl/php:7.4 base/php
docker build -f base/php/8.3/Dockerfile -t senkorl/php:8.3 base/php
```

`laravel-php/Dockerfile` 使用 Nginx、Node.js 和 PHP-FPM 三个基础镜像。基础镜像已加载到本机 Docker 时，可直接构建。

```sh
docker build -t senkorl/laravel-php:8.3 laravel-php
docker build --build-arg PHP_IMAGE=senkorl/php-fpm:7.4 -t senkorl/laravel-php:7.4 laravel-php
docker build --build-arg PHP_IMAGE=senkorl/php-fpm:7.3 -t senkorl/laravel-php:7.3 laravel-php
docker build --build-arg PHP_IMAGE=senkorl/php-fpm:7.2 -t senkorl/laravel-php:7.2 laravel-php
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
docker run --rm senkorl/php:7.2 php -m
docker run --rm senkorl/php:7.3 php -m
docker run --rm senkorl/php:7.4 php -m
docker run --rm senkorl/php:8.3 php -m
```

## 维护

外部基础镜像和 Dockerfile 构建前端使用明确的版本标签，PHP 扩展源码按版本下载。PHP 8.3 的 Debian 软件包来自 `base/php/8.3/debian.sources` 中的日期快照。更新依赖版本后，重新构建对应的 Bake 目标。

- `base/php/` 下的各版本目录指定对应的基础镜像和扩展版本。PHP 7.2 和 7.3 共用 `base/php/common/apt/buster.list` 中的 Debian Buster 归档软件源。
- `base/php/common/scripts/` 按系统依赖、PHP 内置扩展、第三方扩展三个构建步骤分开。修改共享扩展时，同时更新 `base/php/verify.php` 检查项。
- `base/php/common/conf.d/` 保存开发参数和 Xdebug 配置。调整这里的配置会应用到两个版本。
- `base/node/Dockerfile` 定义独立的 Node.js 环境。
- `base/mysql/`、`base/redis/` 和 `base/elasticsearch/` 分别定义数据库、缓存和搜索服务镜像。
- `base/nginx/Dockerfile` 提供独立的 Nginx 镜像和供组合镜像复制的运行时。
- `laravel-php/nginx/` 管理 Laravel 的 Web 入口和 Nginx 启动命令。
- `laravel-php/php-fpm/` 配置 PHP-FPM 的 FastCGI 监听地址。
- `laravel-php/php/` 配置组合镜像的 PHP 错误显示和日志。
- `laravel-php/node/` 在组合镜像中安装 npm、npx 和 Yarn 的命令入口。
- `laravel-php/runtime/` 管理容器内的 Nginx 和 PHP-FPM 进程。
- `laravel-php/Dockerfile` 定义组合镜像，`docker-bake.hcl` 负责关联基础镜像构建目标。
