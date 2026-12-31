# Laravel 使用示例

## Compose 示例

两种方案都在本机 Docker 运行 Laravel 应用。

| 示例 | 本机启动的服务 | 中间件来源 |
| --- | --- | --- |
| [app-only](app-only/README.md) | app（Web）、worker（队列） | 通过项目的 `.env` 连接测试环境的数据库、Redis、Elasticsearch 等服务 |
| [local-stack](local-stack/README.md) | app、init、worker、MySQL、Redis、Elasticsearch | 使用 Compose 在本机启动的 MySQL、Redis 和 Elasticsearch |

选择一个示例，将该目录里的 `docker-compose.yaml` 复制到 Laravel 项目根目录。

## 单独运行镜像

[查看 Docker Run 示例](standalone.md)
