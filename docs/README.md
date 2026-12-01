# Deploy 文档

## 标准文档入口（2026-12-01）

职责：批准制品的安装、升级、环境验证与回滚。

| 目录 | 内容 | 入口 |
| --- | --- | --- |
| `prd/` | 目标、用户场景、范围、验收口径 | [PRD索引](prd/README.md) |
| `arch/` | 架构、契约、边界、ADR及技术设计 | [架构索引](arch/README.md) |
| `sprints/` | 按日期/主题组织的计划、task、依赖、结果引用 | [Sprint索引](sprints/README.md) |

新需求/架构/task默认进入上述对应目录；既有design、requirements、specs、runbook、checkpoint等保持原路径和原事实源，通过索引承接，不批量改写历史或工具固定路径。mds-mcp只保留历史资料/明确尚未退出的兼容来源，不再承接新工程的开发任务。

每份PRD/架构文档记录ID、状态、Owner、来源/版本与关联task；task记录唯一ID、主责工程、状态、优先级、估算、依赖、范围、验收、实际执行/证据。Sprint使用`YYYY-MM-DD-topic/README.md`加独立`task-ID-topic.md`；同一ID只有一份可编辑正文，协作方引用其版本和交付清单，不重复状态或工时。历史已完成文档保留真实日期，迁移不重置失败或验收状态。

本仓只消费批准版本和RepoDigest，不包含产品源码、镜像构建上下文或厂商内部细节；现有RELEASE_STATUS与正式安装/升级流程保持。

本次只建立分类与迁移当前7项任务，未执行产品测试、提交推送、构建或部署。
