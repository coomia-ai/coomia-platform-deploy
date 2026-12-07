# 本地平台资格：2026-12-07

这是技能安装验证，不是产品安全审计或产品验收。

## 已观察环境与结果

- Windows，Node v25.6.1。
- `fs.constants.O_NOFOLLOW` 和 `fs.constants.O_NONBLOCK` 均不可用。
- 原 `validate-coverage-ledger.test.cjs` 与 `validate-findings.test.cjs` 一起实际执行：65 tests，46 pass，7 fail，12 skipped，exit 1。
- 七项失败均位于 findings CLI 路径：一个合法输入接受案例，以及字节上限、无效 UTF-8、Unicode scalar、Unicode 路径、深度上限和数组规模的错误分类案例。CLI 在这些案例中先返回安全输入能力缺失，未达到案例期待的解析阶段。
- 部分原测试按平台条件跳过，另有测试在内部略过 CLI 分支；不能将通过数解释为 CLI 可用。

原命令：

```powershell
node --test --test-reporter=tap .agents/skills/coomia-security-audit/validate-coverage-ledger.test.cjs .agents/skills/coomia-security-audit/validate-findings.test.cjs
```

该次运行的临时目录设置在本工作区 `.tmp/skill-adoption-20261207-01/validator-scratch`。原输出保存在该批证据目录的 `cloudflare-tests.log`。上游脚本和原测试保持固定版本的原字节，没有增设 skip 或删除安全检查。

## 可用范围与限制

源码阅读、信任边界分析和审计规划可按本地入口进行。原校验器的内存结构检查虽有通过案例，但不替代安全文件读取、完整 CLI 资格、独立复核或目标动态验证。

本机两个 CLI 校验器当前不可用于签署完整审计完成。后续仅在已有、获授权且满足安全能力的执行环境中复验原完整测试及真实报告；该条件不自动授权建设环境、转移源码或运行产品。目标代码的 OS 沙箱能力仍需另行证明，CLI 测试通过也不能代签。
