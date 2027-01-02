# laravel-docker-image-build

构建 Laravel 的生产和开发镜像。`senkorl/laravel-php:<PHP 版本>` 提供 Nginx、PHP-FPM 和应用运行所需的扩展。`senkorl/laravel-php:<PHP 版本>-dev` 在相同 Web 环境中加入 Composer、Node.js 和 Xdebug。仓库也提供独立的 PHP CLI 和中间件镜像。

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
| `senkorl/php-fpm:<PHP 版本>-dev` | 同版本的 PHP-FPM 运行环境 | 开发用 PHP-FPM、Composer 和 Xdebug |
| `senkorl/nginx:stable` | `nginx:1.30.9-alpine` | 提供独立的 Nginx 镜像和供组合镜像复制的运行时 |
| `senkorl/node:22` | `node:22.24.0-bookworm-slim` | Node.js 22、npm、npx 和 Yarn Classic |
| `senkorl/mysql:8.4` | `mysql:8.4.13` | MySQL 8.4 LTS 数据库 |
| `senkorl/redis:7.4` | `redis:7.4.12-alpine` | Redis 缓存、会话和队列 |
| `senkorl/elasticsearch:8.19` | `docker.elastic.co/elasticsearch/elasticsearch:8.19.27` | Elasticsearch 搜索服务 |
| `senkorl/laravel-php:<PHP 版本>` | Nginx + PHP-FPM | 线上运行，支持 PHP 7.2、7.3、7.4 和 8.3 |
| `senkorl/laravel-php:<PHP 版本>-dev` | Nginx + 开发版 PHP-FPM + Node.js 22 | 本地开发和构建应用，支持相同 PHP 版本 |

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
docker buildx bake --load laravel-php83      # PHP 8.3 生产版
docker buildx bake --load laravel-php-dev83  # PHP 8.3 开发版
```

PHP 7.2、7.3 和 7.4 使用相应的 `72`、`73` 和 `74` 后缀。构建独立的开发版 PHP-FPM 可用 `fpm-dev83` 等目标。

也可以直接使用版本目录中的 Dockerfile。PHP 基础镜像 Dockerfile 的构建上下文都是 `base/php/`，以便访问共享脚本和配置。

```sh
docker build -f base/php/7.2/Dockerfile -t senkorl/php:7.2 base/php
docker build -f base/php/7.3/Dockerfile -t senkorl/php:7.3 base/php
docker build -f base/php/7.4/Dockerfile -t senkorl/php:7.4 base/php
docker build -f base/php/8.3/Dockerfile -t senkorl/php:8.3 base/php
```

`laravel-php/Dockerfile` 的默认目标是生产版。开发版使用 `development` 目标和带 `-dev` 后缀的 PHP-FPM 基础镜像。所需基础镜像已构建并加载到本机 Docker 时，可直接构建。

```sh
docker build -t senkorl/laravel-php:8.3 laravel-php
docker build --build-arg PHP_IMAGE=senkorl/php-fpm:7.4 -t senkorl/laravel-php:7.4 laravel-php
docker build --build-arg PHP_IMAGE=senkorl/php-fpm:7.3 -t senkorl/laravel-php:7.3 laravel-php
docker build --build-arg PHP_IMAGE=senkorl/php-fpm:7.2 -t senkorl/laravel-php:7.2 laravel-php
docker build --target development --build-arg PHP_IMAGE=senkorl/php-fpm:8.3-dev \
  -t senkorl/laravel-php:8.3-dev laravel-php
```

## PHP 扩展

| 用途 | 扩展 |
| --- | --- |
| Laravel 基础 | Ctype、cURL、DOM、Fileinfo、Filter、Hash、Mbstring、OpenSSL、PCRE、PDO、Session、Tokenizer、XML |
| 数据库 | PDO MySQL、MySQLi、PDO PostgreSQL、PgSQL、PDO SQLite、SQLite3 |
| 缓存和队列 | Redis、Memcached、PCNTL、POSIX |
| 图片和文档 | GD（JPEG、PNG、WebP、FreeType）、Imagick、Exif、ZIP、SimpleXML、XMLReader、XMLWriter |
| 其他 | BCMath、GMP、Intl、Gettext、FTP、SOAP、Sockets、Sodium、OPcache |
| 开发调试 | Xdebug |

构建会检查 PHP 扩展和数据库驱动，并执行 SQLite 查询、GD 能力检查、Imagick 图片创建和 ZIP 读写。开发版还会检查 Composer 和 Xdebug，组合镜像会分别验证生产版和开发版的工具配置。构建完成后可查看模块列表。

```sh
docker run --rm senkorl/php:7.2 php -m
docker run --rm senkorl/php:7.3 php -m
docker run --rm senkorl/php:7.4 php -m
docker run --rm senkorl/php:8.3 php -m
```

## 维护

外部基础镜像和 Dockerfile 构建前端使用明确的版本标签，PHP 扩展源码按版本下载。PHP 8.3 的 Debian 软件包来自 `base/php/8.3/debian.sources` 中的日期快照。更新依赖版本后，重新构建对应的 Bake 目标。

- `base/php/` 下的各版本目录指定对应的基础镜像和扩展版本。PHP 7.2 和 7.3 共用 `base/php/common/apt/buster.list` 中的 Debian Buster 归档软件源。
- `base/php/common/scripts/runtime/` 安装运行扩展，保留所需的系统库。`base/php/common/scripts/development/` 安装 Xdebug 和开发用系统软件包。修改共享扩展时，同时更新 `base/php/verify.php` 检查项。
- `base/php/common/conf.d/` 保存共享的 PHP 参数和开发版专用的 Xdebug 配置。
- `base/node/Dockerfile` 定义独立的 Node.js 环境。
- `base/mysql/`、`base/redis/` 和 `base/elasticsearch/` 分别定义数据库、缓存和搜索服务镜像。
- `base/nginx/Dockerfile` 提供独立的 Nginx 镜像和供组合镜像复制的运行时。
- `laravel-php/nginx/` 管理 Laravel 的 Web 入口和 Nginx 启动命令。
- `laravel-php/php-fpm/` 配置 PHP-FPM 的 FastCGI 监听地址。
- `laravel-php/node/` 在开发版组合镜像中安装 npm、npx 和 Yarn 的命令入口。
- `laravel-php/runtime/` 管理容器内的 Nginx 和 PHP-FPM 进程。
- `laravel-php/Dockerfile` 定义共用的 Web 层和两个镜像目标，`docker-bake.hcl` 为各版本关联对应的 PHP-FPM 基础镜像。
