# Laravel Docker

基于 Docker 官方 PHP CLI 镜像构建 Laravel 本地开发环境。镜像提供 PHP、Composer 2.9、Git 和常用扩展，项目代码在运行容器时通过卷挂载。

| 镜像 | 官方 PHP 基础镜像 | 用途 |
| --- | --- | --- |
| `laravel-docker/php:7.4` | `php:7.4.33-cli-bullseye` | 使用 PHP 7.4 的旧项目 |
| `laravel-docker/php:8.3` | `php:8.3-cli-bookworm` | CatchAdmin V5 及其他支持 PHP 8.3 的项目 |

## 构建

在仓库根目录运行。Buildx Bake 会把构建结果加载到本机 Docker。

```sh
docker buildx bake --load            # 构建两个版本
docker buildx bake --load php83      # 单独构建 8.3
docker buildx bake --load php74      # 单独构建 7.4
```

也可以直接使用版本目录中的 Dockerfile。两个 Dockerfile 的构建上下文都是 `php/`，以便访问共享脚本和配置。

```sh
docker build -f php/7.4/Dockerfile -t laravel-docker/php:7.4 php
docker build -f php/8.3/Dockerfile -t laravel-docker/php:8.3 php
```

## 在 Laravel 项目中使用

在 Laravel 项目根目录运行。以下示例把容器的开发服务器映射到本机的 `8080` 端口。

```sh
docker run --rm -v "$PWD:/app" laravel-docker/php:8.3 composer install

docker run --rm -it -p 127.0.0.1:8080:8000 -v "$PWD:/app" \
  laravel-docker/php:8.3 php artisan serve --host=0.0.0.0 --port=8000
```

两版镜像的 Xdebug 默认关闭。调试时可传入 `-e XDEBUG_MODE=debug`。从 Docker Desktop 容器连接宿主机 IDE 时可同时传入 `-e XDEBUG_CONFIG=client_host=host.docker.internal`。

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
docker run --rm laravel-docker/php:7.4 php -m
docker run --rm laravel-docker/php:8.3 php -m
```

## 维护

- `php/7.4/Dockerfile` 和 `php/8.3/Dockerfile` 分别指定基础镜像、该版本需补装的内置扩展和 Xdebug 版本。7.4 的 Debian 软件源配置放在同目录。
- `php/common/scripts/` 按系统依赖、PHP 内置扩展、第三方扩展三个构建步骤分开。修改共享扩展时，同时更新 `php/verify.php` 检查项。
- `php/common/conf.d/` 保存开发参数和 Xdebug 配置。调整这里的配置会应用到两个版本。
- `docker-bake.hcl` 定义构建目标、构建上下文和镜像标签。
