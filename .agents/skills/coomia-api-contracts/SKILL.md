---
name: coomia-api-contracts
description: 设计或审查 Coomia Core、Enterprise、Python HTTP SDK 与前端之间的公共接口变更，核对 OpenAPI、权限、错误语义、兼容性及幂等。仅用于实际接口或契约工作，不接管通用编码、数据库迁移或 ElasticLake/Connector 开发。
---

# Coomia API 契约

先明确调用方可观察的合同，再修改唯一权威实现和受影响的契约测试。

## 找到权威来源

- 若祖先目录有 `DOCS-MAP.md`、`SOURCE-AUTHORITY.json`，用其定位聚合工程并读取工作区规则；独立 checkout 则从当前仓 Git 根、`AGENTS.md`、`docs/README.md` 和当前 task 开始，不要求存在聚合目录。
- 根据来源映射或独立仓显式声明的包/制品合同确认 Core、Enterprise、legacy、Python HTTP SDK 及前端的实际 owner。来源映射不是发布 allowlist；文档路径或同名文件不证明实现归属。缺少外部来源时记录未验证依赖，不猜测本机兄弟目录。
- 使用实际锁文件、已安装元数据和正式装配收据确认版本；框架相关决策查对应版本的官方文档。不能以依赖范围声明冒充实际安装版本。
- 不将两棵残缺普通 `app` 通过 PYTHONPATH 拼成 API；源码或映射变化后，按正式工具生成新宿主并绑定新收据。

## 写出接口变化

在既有 task 或契约文档中记录新增/变更操作的：

1. 输入、输出、可选/可空字段、默认值和序列化形式。
2. 认证主体、tenant/project/world 等资源选择、字段/查询隔离、Capability/License 准入，以及控制发生的位置。
3. 稳定的错误码/错误结构、分页/排序和流式生命周期；只列本次操作实际具备的能力。
4. 所有已知消费者及兼容性影响，包括前端生成类型、公共 HTTP SDK 和私有扩展。

优先兼容地增加能力。上游 One-Version 原则用于减少维护分叉，不能推翻项目已发布版本合同或擅自删除兼容路径。不要新增未经授权的产品需求。

## 有副作用的请求

对需要重试的写操作核对：稳定意图键、主体/租户/资源绑定、同键异参冲突、原子去重和结果保存。超时可能是 unknown，不能默认失败并重放；确有外部副作用时才设计对账或补偿。读取请求无需凭空引入幂等基础设施。

工具调用的 schema 只验证形状，不授予权限。参数规范化之后、每次副作用之前仍需执行资源级授权和必要的动作绑定；覆盖重试、恢复及后台路径。

## 实现与验证

- 只修改实际 owner。通过正式生成器检查 OpenAPI、DTO、前端类型和 SDK 的受影响合同；不手改生成物掩盖源合同错误。
- 保留原测试体和断言。新增有意义的失败复现，经过同源 RED/GREEN；同时完成原任务要求的相关完整范围，组件 PASS 不关闭完整产品门禁。
- 检查正常响应、未授权/跨租户/越界资源、错误语义及适用的重试/流式断开行为。原 SDK 身份与源保护继续承接。
- 交付说明接口前后行为、消费者影响、实际验证与未完成项。不要因契约通过而宣称安装、部署或业务端到端通过。

ElasticLake/Connector 及相关摄取/Sink/SDK/recovery 任务沿用当前分工；没有相应授权时只记录接口依赖，不接管实现。技能调用不授予 commit、push、release 或部署权限。

## 按需参考

[UPSTREAM-SKILL.md](UPSTREAM-SKILL.md) 提供契约优先、错误语义、边界校验及幂等示例。选择适用部分，不机械新增 REST 模式、TypeScript branded type 或版本策略。数据库 schema/backfill 交由现有 `database-migrations` 技能处理，安全专项审计使用 `coomia-security-audit`，普通评审沿用现有 review。

来源与原文见 [SOURCE.json](SOURCE.json) 和 [LICENSE](LICENSE)。
