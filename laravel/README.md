# Laravel 镜像

安装镜像以 PHP CLI 为基础，提供 Composer、Node.js、npm 和 Yarn。两个 Web 镜像共用 Nginx、PHP-FPM 和启动配置，由部署环境传入 Laravel 配置。开发版额外提供 Xdebug。三种镜像都支持 PHP 7.2、7.3、7.4 和 8.3。

| 镜像 | 用途 |
| --- | --- |
| `senkorl/laravel-install:<PHP 版本>` | 安装依赖、初始化应用和构建前端资源 |
| `senkorl/laravel-nginx-php-fpm:<PHP 版本>-prod` | 线上运行 |
| `senkorl/laravel-nginx-php-fpm:<PHP 版本>-dev` | 本地运行应用并调试 |

[Docker Run 和 Compose 使用示例](example/README.md)

## 构建

### Bake

在仓库根目录运行。Bake 目标会选择 Dockerfile 阶段和镜像标签。

```sh
docker buildx bake --load laravel-install83          # PHP 8.3 安装镜像
docker buildx bake --load laravel-nginx-php-fpm-dev83  # PHP 8.3 开发版

# PHP 8.3 生产版，显式指定 production 阶段
docker buildx bake --load \
  --set 'laravel-nginx-php-fpm83.target=production' \
  laravel-nginx-php-fpm83
```

`laravel-nginx-php-fpm83` 已配置 `target = "production"`，也可以直接运行 `docker buildx bake --load laravel-nginx-php-fpm83`。

PHP 7.2、7.3 和 7.4 使用相应的 `72`、`73` 和 `74` 后缀。

### 直接使用 Dockerfile

直接构建组合镜像时默认生成开发版，生产版使用 `--target production`。所需基础镜像已构建并加载到本机 Docker 时，可在仓库根目录运行以下命令。 [Dockerfile](nginx-php-fpm/Dockerfile)

```sh
docker build -t senkorl/laravel-install:8.3 laravel/install
docker build -t senkorl/laravel-nginx-php-fpm:8.3-dev laravel/nginx-php-fpm
docker build --target production -t senkorl/laravel-nginx-php-fpm:8.3-prod laravel/nginx-php-fpm
docker build --target production --build-arg PHP_IMAGE=senkorl/php-fpm:7.4 -t senkorl/laravel-nginx-php-fpm:7.4-prod laravel/nginx-php-fpm
docker build --target production --build-arg PHP_IMAGE=senkorl/php-fpm:7.3 -t senkorl/laravel-nginx-php-fpm:7.3-prod laravel/nginx-php-fpm
docker build --target production --build-arg PHP_IMAGE=senkorl/php-fpm:7.2 -t senkorl/laravel-nginx-php-fpm:7.2-prod laravel/nginx-php-fpm
```

## 线上部署

用 `laravel-install` 镜像作为应用 Dockerfile 的构建阶段，安装 Composer 生产依赖并构建前端资源。最终阶段以生产版 Web 镜像为基础，把应用代码、`vendor/` 和前端产物放入 `/app` 下各自的目录。

部署时给 PHP-FPM 运行用户 `storage/` 和 `bootstrap/cache/` 的写权限，注入 `APP_ENV=production`、`APP_DEBUG=false` 和应用需要的环境变量。容器默认执行 `start`，通过 `8080` 端口提供 HTTP 服务。

## 维护

- `install/` 定义安装镜像和 Node.js 命令入口。
- `nginx-php-fpm/nginx/` 管理 Laravel 的 Web 入口和 Nginx 启动命令。
- `nginx-php-fpm/php-fpm/` 配置 PHP-FPM 的 FastCGI 监听地址。
- `nginx-php-fpm/build-xdebug.sh` 编译调试扩展。开发版只复制编译好的 Xdebug 扩展。
- `nginx-php-fpm/runtime/` 管理容器内的 Nginx 和 PHP-FPM 进程。
- `nginx-php-fpm/Dockerfile` 定义共用的 Web 层和两个镜像目标，仓库根目录的 `docker-bake.hcl` 为两版关联同版本的 PHP-FPM 基础镜像。
