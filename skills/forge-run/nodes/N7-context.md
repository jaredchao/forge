# N7: 上下文管理

## 单元之间

Subagent 上下文天然隔离，单元间不 `/clear`。Controller 只保留：任务清单与依赖图、各单元门禁结论摘要、Memory 命中、RUN_STATE 现场。subagent 回报的实现细节压成一两句后丢弃。

Controller 上下文达 80% → `/compact` 后继续。

## feature 完成后

执行 `/clear`，重新加载：下一 feature 的四件套（requirements / design / tasks / test-plan）、RUN_STATE 与 STATUS、项目门面 + `.claude/rules/`。Memory 由 N2 按新 feature 检索注入，此处不加载。

## Controller inline 修改

Controller 唯一亲手改代码的场景是 N4 琐碎修复。该修改推高上下文时说明它不琐碎，按实质派实现 agent。
