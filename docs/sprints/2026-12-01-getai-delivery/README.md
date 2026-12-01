# Deploy Sprint：getai交付收尾

> 日期：2026-12-01
> 状态：Planning；仅任务归档，未恢复实现或验收。

## 本仓主责任务

本仓参与GTD-06，不新增独立估算或第二份task状态。见[部署协作清单](GTD-06-deployment-coordination.md)。

## 协作与关闭标准

全部7项ID只在主责工程有一份可编辑task正文，协作方只维护交付清单/版本引用，不新增同ID平行状态。任务号、30～50人天、Pending/Conditional状态和原断言/门禁均保持。

跨仓总览的唯一维护位置：`coomia-enterprise:docs/sprints/2026-12-01-getai-delivery/README.md`。以下跨仓相对链接供本地多仓导航；独立checkout按工程名和仓内路径定位，不是构建依赖。

[跨仓协调索引](../../../../coomia-enterprise/docs/sprints/2026-12-01-getai-delivery/README.md)。

发布必须保留“先修完门禁再部署”：完整类型/lint、Core/EE分别四项≥80%、原Legacy175/Node19/完整权限及业务链通过后，review并推送主干，再保护构建/扫描/隔离运行/不可变digest及getai部署回滚。DIP、现有用户和License不擅自变更。
