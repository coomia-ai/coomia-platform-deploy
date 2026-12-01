# Coomia AI Data Platform 私有部署

> 2026-12-01 文档入口：[docs/README.md](docs/README.md)。新需求、架构和Sprint分别归`docs/prd`、`docs/arch`、`docs/sprints`；以下旧MDS进度引用保留为历史，当前新任务以本仓文档索引为准。

[English](README.en.md) | 简体中文

本仓库用于在客户自有 Linux 环境中部署和运维 Coomia AI Data Platform。交付包只包含部署清单、配置模板和运维脚本，不包含应用源码、Dockerfile、镜像构建上下文、License 私钥或客户凭据。

## 当前发布状态

当前状态为 `PREPARED`。当前候选版本和不可变 RepoDigest 以生成包根目录的 `release-manifest.md` 及
对应 `releases/<version>/` 目录为准。`trial.22` 已在厂商隔离 K8s 环境通过 License、项目凭据生命周期、
Flink savepoint 升级、对象写入、checkpoint、精确 Iceberg 快照读取、Action dry-run，以及 PostgreSQL、
Nessie、对象存储、Doris、TuGraph、Kafka、Redis 和 License 状态的应用级恢复验收。Kubernetes 因完整
自助安装器、全产品回归和人工批准尚未完成而继续保持 `REFERENCE_ONLY`。Docker Compose 不在当前 K8s
候选范围内，`trial.6` 已作废。

| 部署方式 | 定位 | 状态 |
|---|---|---|
| Docker Compose | 单机生产、PoC 和中小规模私有部署 | 验证暂停；不得交付 |
| Kubernetes | 已有集群中的 API 与 Flink 隔离参考 | 核心链路与应用级恢复通过；完整自助安装器、全产品回归和人工批准待完成 |

## 快速开始

在全新的 Linux amd64 主机上执行：

```bash
bash scripts/init-config.sh
vi compose/.env
bash install.sh compose
```

`scripts/init-config.sh` 会从 [`CURRENT_RELEASE`](CURRENT_RELEASE) 指向的目录自动写入共享镜像 RepoDigest。
普通试用用户不需要复制镜像地址；只有交付方明确提供客户专有镜像时才覆盖默认值。镜像格式为：

```text
<镜像仓库>/<镜像名称>@sha256:<64 位十六进制摘要>
```

安装完成后：

1. 打开 `http://<服务器地址>:3000` 并注册第一个账号。
2. 执行 `bash compose/manage.sh restart-api`。
3. 使用第一个账号登录；系统会在没有管理员时将最早注册账号提升为平台管理员。
4. 在授权管理页面导入或激活 License。
5. 执行 `bash compose/manage.sh health` 验证 UI 和 API。

## 文档

- [安装指南](docs/getting-started.md)
- [部署架构](docs/architecture.md)
- [AI 辅助运维](docs/ai-operations.md)
- [配置参考](docs/configuration.md)
- [License 操作](docs/license.md)
- [日常运维](docs/operations.md)
- [升级、备份与回滚](docs/upgrade-and-backup.md)
- [故障排查](docs/troubleshooting.md)
- [安全说明](docs/security.md)
- [发布完整性](docs/release-readiness.md)

## 常用命令

```bash
bash compose/manage.sh status
bash compose/manage.sh logs platform-api
bash compose/manage.sh restart-api
bash compose/manage.sh health
bash scripts/collect-diagnostics.sh
bash compose/manage.sh stop
bash compose/manage.sh start
```

`stop` 和 `down` 默认保留数据卷。任何删除数据卷的操作都必须在完成备份并获得客户明确批准后单独执行。

使用 AI 操作本仓库时，应先让 AI 阅读根目录的 [`AGENTS.md`](AGENTS.md)。`llms.txt` 提供适合模型快速读取的文档索引。

## 支持边界

客户应保存当前版本的 `VERSION`、`RELEASE_STATUS`、镜像 RepoDigest、`compose/.env` 的安全备份以及 License 状态卷备份。修改 Compose 网络、容器权限、授权门禁或 Flink Docker 网关安全策略后，部署将不再属于本版本的标准支持范围。

部署资料和产品镜像受 [Coomia Proprietary Software License](LICENSE) 约束。第三方组件继续适用各自许可证。
