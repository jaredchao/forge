---
name: forge-doc-syncer
description: 文档同步 Skill，开发完成后更新 README 与 specs CHANGELOG，并对项目门面（CLAUDE.md/rules）做只读漂移检测——门面文件是人维护的稳定配置，本 skill 只报告建议，永不写入
---

# forge-doc-syncer — 文档同步器

在所有开发任务完成后同步项目文档。**写入范围只有两类：README（对外文档）与 specs CHANGELOG（本轮事实记录）。** 项目门面（`.claude/CLAUDE.md`、`.claude/rules/`、根目录 `AGENTS.md` 指针）是由 init 生成、人负责维护的稳定配置——本 skill 对它们只做只读漂移检测并给出建议，**一个字都不改**。

## 触发条件

由 forge-run（Controller）在所有 feature 开发完成后自动调用。

## 输入

- specs 文件夹路径
- 代码项目路径（可多个）
- LESSONS.md 中积累的架构决策

## 执行步骤

### 1. 扫描变更

对每个代码项目，分析本次开发引入的变更：

- `git diff` 获取所有变更文件
- 识别新增的目录、模块、API、数据模型
- 从 specs 的 requirements.md 获取功能描述
- 从 LESSONS.md 获取架构决策和踩坑记录

### 2. 更新 README.md

对每个代码项目的 README 进行精炼更新：

**必须覆盖：**

- **项目简介** — 一句话说清楚是什么
- **架构概览** — 技术栈、目录结构、核心模块关系
- **快速开始** — 安装、配置环境变量、运行的最少步骤
- **功能模块** — 各模块简述，本次新增的功能标注
- **API/接口** — 关键接口说明（如有后端）
- **合约地址** — 部署的合约信息（如有合约）
- **部署** — 构建命令、部署方式、环境要求

**原则：**

- 精炼，开发者能在 2 分钟内理解项目全貌
- 已有的 README 合理内容保留，只更新/补充变更涉及的部分
- 如项目没有 README → 新建完整版
- 不写废话，不放过时信息

### 3. 门面漂移检测（只读，永不写入）

对照本轮变更的现实，检查门面文件是否失真——**只检测、只建议，不改任何门面文件**：

- 新增/删除了顶层目录 → CLAUDE.md「目录结构」是否已失真
- 新增了常用命令 / 换了工具链 → 「常用命令」「技术栈」是否已失真
- 出现了新模块（API 层 / 数据库层 / 合约）但无对应 rules → 是否值得新增 rule
- 已有 rules 的 globs 与实际目录不匹配 → 哪条过时
- 本轮 subagent 回报中提议的**新术语**未入根目录 `CONTEXT.md` → 建议词条（含定义与 `_Avoid_` 候选）
- 本轮出现的**命中三条件的决策**（难逆转 + 无上下文会惊讶 + 真实取舍）未立 ADR → 建议 `docs/adr/` 条目（1-3 句草稿）

每条命中生成一行建议：`{门面文件}: {失真点} → 建议 {具体改法}`。建议汇总写入第 5 步 CHANGELOG 的「门面漂移建议」段，**采纳与否由人决定**（人工修改，或显式重跑 forge-init）。

> 为什么不自动写：门面是每个 session 注入的行为配置，写错一次影响所有后续工作；一轮开发产生的"事实"归 CHANGELOG，"经验"归 LESSONS/memory，"约束"的变更必须人拍板。

### 4. 内容路由表（判断写到哪的依据）

| 信息性质 | 判据 | 归宿 | 谁写 |
| --- | --- | --- | --- |
| 约束（怎么干活） | 写错影响以后所有工作 | CLAUDE.md / rules/ / CONTEXT.md / docs/adr/ | 人拍板（forge-start 有人在环可写；本 skill 只给建议） |
| 意图（要干什么） | 随需求演进、有版本 | requirements / design / tasks | forge-start 流程 |
| 事实（干了什么） | 只增不改的流水 | README / CHANGELOG / acceptance / bugfix / security | 流程自动写 |
| 经验（学到什么） | 可检索、反哺后续 | LESSONS / memory | Controller 收口写 |

拿不准时问一句：这条信息写错了，是"以后的行为都会错"（约束 → 只建议），还是"只是记录失真"（事实 → 可写）。

### 5. 生成 specs CHANGELOG

在 specs 文件夹下按日期命名创建 CHANGELOG 文件，如 `CHANGELOG-2026-04-12.md`：

```markdown
# 变更日志 — 2026-04-12

## Feature 1: {feature名}

### 新增
- {功能描述}

### 关键文件
- `{path}` — {说明}

### 架构决策
- {从 LESSONS.md 中提取的相关决策}

## Feature 2: {feature名}

...

## 门面漂移建议（未应用，待人确认）

- {门面文件}: {失真点} → 建议 {具体改法}
- 无漂移时写「无」
```

多次开发产生多个日期文件，形成完整的变更历史。CHANGELOG 只增不改，永不回头编辑历史文件。

### 6. 验证文档一致性

最后检查。**修复范围仅限本 skill 自己写的文件（README / CHANGELOG）**，门面文件的问题一律并入漂移建议：

- README 中的命令与 package.json / Makefile 一致 → 不一致直接修 README
- 环境变量文档与 `.env.example` 一致 → 不一致直接修 README
- CLAUDE.md 中引用的 rules 文件都存在 → 缺失记入漂移建议
- rules 中的 globs 与实际目录匹配 → 过时记入漂移建议

## 输出

```text
📝 文档同步完成

README: {更新/新建} {N} 个项目
CHANGELOG: {N} 个 feature
门面漂移: {无 / N 条建议，见 CHANGELOG-{日期}.md「门面漂移建议」段}
一致性: {PASSED / README 已修 N 处 / 门面问题 N 条已入建议}
```
