# Laravel 镜像

生产版和开发版共用 PHP-FPM 运行镜像和 Nginx 配置，支持 PHP 7.2、7.3、7.4 和 8.3。开发阶段安装并验证 Composer、Node.js 和 Xdebug。独立的 PHP CLI 镜像可用于运行 Artisan 命令和队列进程。

| 镜像 | 用途 |
| --- | --- |
| `senkorl/laravel-nginx-php-fpm:<PHP 版本>` | 线上运行 |
| `senkorl/laravel-nginx-php-fpm:<PHP 版本>-dev` | 本地开发和构建应用 |

[Docker Run 和 Compose 使用示例](example/README.md)

## 构建

在仓库根目录运行。

```sh
docker buildx bake --load laravel-nginx-php-fpm83      # PHP 8.3 生产版
docker buildx bake --load laravel-nginx-php-fpm-dev83  # PHP 8.3 开发版
```

PHP 7.2、7.3 和 7.4 使用相应的 `72`、`73` 和 `74` 后缀。

组合镜像的默认目标是生产版，开发版选择 `development`。所需基础镜像已构建并加载到本机 Docker 时，可在仓库根目录直接构建。 [Dockerfile](nginx-php-fpm/Dockerfile)

```sh
docker build -t senkorl/laravel-nginx-php-fpm:8.3 laravel/nginx-php-fpm
docker build --build-arg PHP_IMAGE=senkorl/php-fpm:7.4 -t senkorl/laravel-nginx-php-fpm:7.4 laravel/nginx-php-fpm
docker build --build-arg PHP_IMAGE=senkorl/php-fpm:7.3 -t senkorl/laravel-nginx-php-fpm:7.3 laravel/nginx-php-fpm
docker build --build-arg PHP_IMAGE=senkorl/php-fpm:7.2 -t senkorl/laravel-nginx-php-fpm:7.2 laravel/nginx-php-fpm
docker build --target development -t senkorl/laravel-nginx-php-fpm:8.3-dev laravel/nginx-php-fpm
```

## 线上部署

用开发版镜像作为应用 Dockerfile 的构建阶段，安装 Composer 生产依赖并构建前端资源。最终阶段以生产版为基础，把应用代码、`vendor/` 和前端产物放入 `/app` 下各自的目录。

部署时给 PHP-FPM 运行用户 `storage/` 和 `bootstrap/cache/` 的写权限，注入 `APP_ENV=production`、`APP_DEBUG=false` 和应用需要的环境变量。容器默认执行 `start`，通过 `8080` 端口提供 HTTP 服务。

## 维护

- `nginx-php-fpm/nginx/` 管理 Laravel 的 Web 入口和 Nginx 启动命令。
- `nginx-php-fpm/php-fpm/` 配置 PHP-FPM 的 FastCGI 监听地址。
- `nginx-php-fpm/install-xdebug.sh` 和 `nginx-php-fpm/link-node-tools.sh` 在最终开发版分别安装 Xdebug 和创建 Node.js 命令入口。
- `nginx-php-fpm/runtime/` 管理容器内的 Nginx 和 PHP-FPM 进程。
- `nginx-php-fpm/Dockerfile` 定义共用的 Web 层和两个镜像目标，仓库根目录的 `docker-bake.hcl` 为两版关联同版本的 PHP-FPM 基础镜像。
