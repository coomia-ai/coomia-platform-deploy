# GTD-06：部署协作清单

> 类型：协作清单，不是第8个task
> 状态：Pending
> 主责：Release；部署协作：Deploy
> 估算：包含在GTD-06的2～3人天内，不重复统计

正式任务：`coomia-platform-release:docs/sprints/2026-12-01-getai-delivery/task-GTD-06-review-release-deploy.md`。

- [ ] 接收批准的版本、不可变RepoDigest、兼容矩阵、保护/漏洞扫描和隔离运行证据；不在Deploy构建产品镜像或携带私有构建上下文。
- [ ] 核对RELEASE_STATUS及部署目标状态、当前getai UID/revision、环境前置、授权范围和备份/回滚条件，按本仓正式流程执行。
- [ ] 仅更新授权的getai目标，检查HTTPS、登录/核心业务及发布后错误，记录实际命令和影响。
- [ ] 完成回滚/恢复验证和清理，回传版本、digest、环境结果及证据引用给Release关闭task。

本次只迁移文档，不改变部署状态或批准上线。不得使用DIP专用脚本，不变更DIP、用户角色、License或数据。客户仓文档不能包含厂商内部地址、私有源码、密钥或保护构建细节。
