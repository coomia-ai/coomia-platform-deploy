---
name: coomia-security-audit
description: 针对 Coomia 认证、多租户隔离、LLM/MCP 工具授权或数据生命周期开展源码安全分析及有证据的专项审计。聚焦安全问题时按需使用；仅在用户明确要求完整审计或审计产物时运行完整工作流，不替代普通代码评审或自动扫描生产。
---

# Coomia 源码安全审计

以真实信任边界和可观察结果为依据，与现有 cso 分工：cso 继续承担日常广域检查，本技能补充覆盖台账、结构化发现及专项源追踪。既有 cso 也有独立验证，不重复宣称新增该能力。

## 模式与来源

- 安全问答、单项分析或聚焦代码评审使用 guidance 模式，只读取相关材料；加载技能不自动创建审计目录或启动完整审计。
- 用户明确要求代码库完整审计、渗透测试或审计报告产物时，按 [UPSTREAM-SKILL.md](UPSTREAM-SKILL.md) 的六阶段执行；若范围不清且影响输出或成本，补问一个必要问题，复用已明确的授权。
- 若祖先目录有 `DOCS-MAP.md`、`SOURCE-AUTHORITY.json`，用其定位聚合导航和 owner；独立 checkout 从当前仓 Git 根、`AGENTS.md`、`docs/README.md` 及显式依赖来源开始，不要求聚合文件或假定兄弟目录。source_ref 记录各实际仓 commit、dirty 状态及相关文件/装配哈希，不能用单一旧 commit 代表跨仓当前树。
- 范围以用户指定链路为准。未纳入的产品或子系统明确 out_of_scope；ElasticLake/Connector 等既有分工不自动扩展。

## 必须保持的执行边界

静态源码读取可以先开展。任何目标控制的构建、测试、解析夹具、浏览器、fuzzer 或进程，必须先满足上游全部 OS 强制隔离条件：外网禁用；最小白名单环境；目标与工具链只读；写入仅限分配的 scratch；明确 CPU/内存/进程/磁盘/墙钟限制。普通 Codex workspace-write 沙箱不能自动视为满足这些条件。

缺少隔离能力时不执行目标代码，不放宽条件、不新建基础设施；记录确切 blocker 和安全验证方案。不要连接生产、共享服务、真实账号或付费模型 API；不自动安装依赖。审计工具校验器自身的离线测试不构成产品目标验证。

完整审计产物默认在目标仓之外的新目录。沿用用户已选且可写的具体路径；放在目标仓内时须有用户明确选择并确认该目录整体被忽略。不自动使用受保护历史 `.tmp` 或既有输出作为 scratch，不修改原审计证据。

## 按链路选择材料

- 通用边界：[ATTACK-CLASSES.md](ATTACK-CLASSES.md)。
- 认证/HTTP：[WEB-PROTOCOL-AND-AUTH.md](WEB-PROTOCOL-AND-AUTH.md)。
- tenant/project/world、派生缓存/索引、导出、撤销及删除：[DATA-ISOLATION-AND-LIFECYCLE.md](DATA-ISOLATION-AND-LIFECYCLE.md)。
- RAG、记忆、LLM/MCP、工具分派/重试/恢复/动作确认：[AI-AND-LLM.md](AI-AND-LLM.md)。
- 只有命中实际范围时才加载其他上游领域文件，不默认扫描整个工作区。

提示注入文本、缺少最佳实践或 schema 校验不足本身不等于已确认漏洞。追踪不可信输入如何获得权限、选择资源并到达副作用，明确攻击者、受影响主体、控制点及最小可观察结果。

## 完整审计与证据

完整模式先读取上游入口及 [RECONNAISSANCE.md](RECONNAISSANCE.md)、[HUNTING.md](HUNTING.md)、[VALIDATION-AND-REPORTING.md](VALIDATION-AND-REPORTING.md)，遵守原六阶段、独立复核、写隔离、成本预留和终态要求。只在该完整模式实际需要时使用独立子代理；父代理只写共享台账，各代理使用独立 scratch。代理槽位不足时分批调度，不以自审冒充独立复核。

- `confirmed` 必须有当前源码追踪和符合上游标准的有界证据；仅它可获 severity。
- `needs_validation` 保留明确缺失事实，不写严重度；被推翻项为 `rejected`。预算耗尽且未验证的候选按上游要求保持 incomplete，不改标为已完成发现。
- 旧证据先核对相关当前源码与条件。源码、装配、SDK 或控制变化即重新验证，历史“无发现”不覆盖未审部分。
- 使用 [validate-coverage-ledger.cjs](validate-coverage-ledger.cjs) 校验 `coverage-ledger.json`，使用 [validate-findings.cjs](validate-findings.cjs) 校验 `findings.json`；schema 为 [report-schema.json](report-schema.json)。校验器失败或不支持当前平台时保留 blocker，不把进程启动或空报告当作验证成功。

Windows 平台须确认校验器需要的安全文件打开能力；禁止删去 no-follow/nonblocking 检查以获得通过。当前本机已知限制和原测试结果见 [PLATFORM-QUALIFICATION.md](PLATFORM-QUALIFICATION.md)，本机 CLI 尚不具备使用资格。schema/结构验证不能替代文件读取安全、独立复核或目标行为证据。

最后只根据验证后的记录生成报告，声明 profile、范围、实际覆盖、未覆盖及 incomplete 原因。安全组件结果不关闭原权限、安装、UI覆盖率、业务验收或发布门禁；不提交、推送、部署或自动修复产品。

来源、原文及全部配套文件的固定版本见 [SOURCE.json](SOURCE.json) 和 [LICENSE](LICENSE)。
