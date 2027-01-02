# Laravel 使用示例

## Compose 示例

两种方案都用 `senkorl/laravel-install:<PHP 版本>` 初始化应用，使用 `senkorl/laravel-nginx-php-fpm:<PHP 版本>-dev` 运行 Web 和队列。

| 示例 | 本机启动的服务 | 中间件来源 |
| --- | --- | --- |
| [app-only](app-only/README.md) | init（初始化）、app（Web）、worker（队列） | 通过 Compose 传入的连接变量访问测试环境的中间件 |
| [local-stack](local-stack/README.md) | app、init、worker、MySQL、Redis、Elasticsearch | 使用 Compose 在本机启动的 MySQL、Redis 和 Elasticsearch |

选择一个示例，将该目录里的 `docker-compose.yaml` 复制到 Laravel 项目根目录。

## `docker run` 示例

[查看 `docker run` 示例](docker-run.md)
