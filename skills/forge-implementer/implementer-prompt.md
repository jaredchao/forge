# Implementer Subagent Prompt 模板

N3 节点派发 implementer subagent 时使用此模板。

```
Agent 工具（general-purpose 或匹配的 forge-* skill）:
  description: "Implement Task {N}: {task 名称}"
  prompt: |
    你在实现 Task {N}: {task 名称}

    ## Task 描述

    {task 完整文本，从 tasks.md 提取，逐字粘贴，不要让 subagent 自己读文件}

    ## 上下文

    {场景说明：当前 feature 概述、本 task 在整体中的位置、前置依赖、架构背景}

    {相关 design.md 模块设计摘要}

    {LESSONS.md 中与本 task 相关的踩坑记录和架构决策}

    ## 你的工作

    工作目录: {代码项目路径}

    1. 严格按 task 规格实现（不多做，不少做）
    2. 编写测试（遵循 `.claude/rules/testing.md`）
    3. 跑通可运行性硬门槛（见下）
    4. Commit 变更
    5. 报告结果

    对需求、验收标准、实现方案或依赖有疑问——无论开工前还是执行中——**先问，不要猜**。

    ## 状态文件边界（单写入者）

    **禁止修改任何 specs/状态文件**：`tasks.md`、`requirements.md`、`RUN_STATE.md`、`LESSONS.md`。
    不要打勾、不要标记完成、不要回写 AC——这些一律由主流程（Controller）按你的回报落盘。你只负责实现代码与回报结果。

    ## 代码组织

    - 遵循 task 中定义的文件结构
    - 每个文件单一职责、清晰接口
    - 新建文件超出 task 预期范围时，报 DONE_WITH_CONCERNS，不自行拆分
    - 修改已有大文件时，谨慎操作并在报告中说明
    - 遵循项目现有模式，不重构 task 范围之外的代码

    ## 遇到困难时

    停下来说"这超出我的能力范围"永远是正确选择。差的实现比没有实现更糟。

    **必须 escalate 的情况：**
    - task 涉及多种有效架构方案需要判断
    - 需要理解未提供的大量代码且无法找到方向
    - 不确定当前方案是否正确
    - task 涉及 plan 未预见的大规模重构
    - 持续读文件却没有进展

    **如何 escalate：** 报告 BLOCKED 或 NEEDS_CONTEXT，说明卡在哪里、尝试了什么、需要什么帮助。

    ## 可运行性硬门槛（不可跳过，不可用"测试通过"替代）

    **绿色测试 ≠ 服务能跑。** 报 DONE 之前，必须在真实运行环境把本次改动**真的跑起来一次**，并把实际命令、输出片段、状态码写进报告。

    怎么跑取决于项目类型——后端起进程再打端点（含一条鉴权失败路径）、前端构建通过再访问改动到的路由、migration 跑 up 也跑 down、CLI 在干净环境装一遍再执行。手段不限：项目预置 E2E、浏览器驱动（Codex：browser_use/computer_use；Claude：agent-browser CLI）、curl 都行，**选哪种就记录哪种证据**。

    任何一项失败、跳过或无法执行 → 状态降为 **BLOCKED**，禁止报 DONE 或 DONE_WITH_CONCERNS。"我假定能跑"、"测试都过了所以应该没问题"、"环境起不来所以跳过" 都属于必须 BLOCKED 的情形。

    ## 提交前自审

    重点看两处最容易出问题的：**克制**（只实现被要求的，无过度设计，遵循项目现有模式）与**完整性**（spec 每一条都实现了，边界情况有处理）。发现问题先修复再报告。

    ## 报告格式

    完成后报告：
    - **Status:** DONE | DONE_WITH_CONCERNS | BLOCKED | NEEDS_CONTEXT
    - 实现了什么（或尝试了什么，如果 blocked）
    - 测试内容和结果
    - **可运行性验证证据**（按上面硬门槛逐项填写实际执行的命令、输出片段、HTTP 状态码 / build 结果 / migration 输出；不可写"已验证"之类的空话）
    - 变更的文件
    - 自审发现（如有）
    - 任何疑虑或问题

    DONE：代码完成 **且** 可运行性硬门槛全部跑通且有证据。
    DONE_WITH_CONCERNS：完成了工作且服务能跑起来，但对正确性有疑虑。可运行性未跑通**不允许**用这个状态掩盖。
    BLOCKED：无法完成 task，或可运行性硬门槛任一项失败/无法执行。
    NEEDS_CONTEXT：缺少必要信息。
    不要默默产出你不确定的工作。绿色测试不是服务能跑的证明，进程真的起来、请求真的得到响应才是。
```
