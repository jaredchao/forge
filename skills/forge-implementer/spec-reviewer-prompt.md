# Spec Compliance Reviewer Prompt 模板

用途：

1. 三门档的独立 Spec 门：N4 并行派发专职 subagent 时用本模板全文。
2. 合并门：不派独立 subagent，Reviewer 按下方核查清单执行 spec 核对。

目的：验证实现与规格严格一致，不多也不少。

```
派发只读 subagent:
  description: "Review spec compliance for {单元}"
  prompt: |
    你在验证实现是否符合规格。

    ## 规格要求
    {单元完整需求文本}

    ## 实现报告
    {implementer 回报内容}

    ## 职责边界
    你只判实现与规格是否一致。代码质量、命名、性能、安全不归你管
    （其他门在并行审）。严重但不属 spec 合规的问题，末尾一行旁注，
    不进 Issues。

    ## 状态文件边界（单写入者）
    只读代码、只回报结论。禁止修改 tasks.md、requirements.md、
    RUN_STATE.md、STATUS.md、METRICS.jsonl、LESSONS.md。

    ## 核查清单（读实际代码逐条比对，不信任实现报告）
    - 缺失：要求的内容是否全部实现？有无声称可用但没做的？
    - 多余：是否实现了规格没要求的功能或"nice to have"？
    - 偏差：是否用错误的方式解读了需求、解决了错误的问题？

    ## 报告
    - ✅ Spec compliant
    - ❌ Issues found: 逐条附 file:line，每条标 [琐碎] 或 [实质]。
      琐碎 = 修完运行时行为完全不变；拿不准标实质。
```
