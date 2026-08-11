---
name: forge-implementer
description: 唯一实现角色（通才实现者）+ Spec Reviewer / Bugfix prompt 模板，供 forge-run 在 N3/N4/N6 节点派发 subagent 时使用
---

# forge-implementer — 实现角色与验证模板

实现侧只有**一个通才角色**（`dispatch-prompt.md`），没有前端/后端/数据库工种——分工只剩「写」与「验」。本目录同时存放两个验证类 prompt 模板，由 forge-run 的 Controller 在 N4、N6 调用。

## 文件

- `dispatch-prompt.md` — **唯一实现角色**的派发指令（N3 所有道的实现派发都用它）。实现 agent 按触及的层加载各领域 SKILL.md 作为清单——没有前端/后端工种，只有一个通才实现者
- `spec-reviewer-prompt.md` — N4：三门档独立 Spec 门的 prompt；同时是合并门做 spec 核对时照着走的清单
- `bugfix-prompt.md` — N6 QA FAIL 后：派发修复缺陷的 Subagent（先建红色复现回路的诊断纪律，产物落 `bugfix/BUG-{id}.md`）

## 使用原则

**Controller 负责：**
- 在 N3 装配一次「任务上下文包」（task 全文 + 关联 AC/BR/TC 原文 + 场景 + design 摘要 + Memory 命中），**N4 各门、N6 QA、bugfix 全程复用**，不重复提取
- 处理 subagent 返回的状态（DONE / DONE_WITH_CONCERNS / BLOCKED / NEEDS_CONTEXT）
- 汇总各门意见后**一次**派发修复，修复后走 scoped 复验（只验提过的意见，不整轮重审）

**Subagent 负责：**
- 在隔离上下文中完成派发单元（Solo 道的切片段 / Standard 道的 task / Swarm 道的分支）
- 遵循 `.claude/rules/` 规范与 dispatch-prompt 的实现纪律（复用先于新写、同型扫描、行为测试、不预防性加规格外防御）
- 完成后报告状态和发现

## 模型选择

一行规则（与 N3 一致）：实现与验证一律标准档；架构设计类单元可上最强档；只有 PII 出站扫描用 fast。
