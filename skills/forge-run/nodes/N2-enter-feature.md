# N2: 进入 Feature（选道）

1. 读取该 feature 的 requirements.md、design.md、tasks.md、test-plan.md。test-plan 缺失（旧格式项目）→ 不阻塞，QA 按「无 test-plan 回退」逐 AC 执行。
2. 断点恢复：`[x]` 跳过，`[DROPPED]` 跳过，`[CHANGED]` 按更新后描述执行。
3. 该 feature 全部任务已完成 → 确认边界满配已跑（见 N6），再进入下一 feature。

## 恢复校验（RUN_STATE 有活动单元时强制）

校验 Git 现场，禁止盲目续跑或盲目重做：

1. **Commit**：当前 `git rev-parse --short HEAD` 与基线 `git_commit` 是否一致。Solo 道逐切片 commit，基线由 Controller 在每个切片 commit 后刷新（见下方 Solo 道第 6 步）——恢复时比对的是**最近一次已接受切片**的基线，不是 feature 起点。
2. **改动差集**：当前 porcelain 清单减基线 `git_dirty_files` = 新增改动集。判据是「相对基线有无新增」，不是「worktree 是否 clean」。基线读不到 `git_dirty_files` 时回退读旧字段 `dirty_files`；两者都没有才视为空。
3. **状态文件剔除**：`RUN_STATE.md`、`STATUS.md`、`METRICS.jsonl`、`review/*.md` 是 Controller 自写的，从差集剔除。「规格被改」只认 requirements / design / tasks / test-plan。
4. **活动单元有效**：按道判——`standard`：`task` 在 tasks.md 中存在且未完成；`solo`：`task` 取值为 `S*` 或 `boundary`，校验 `slice` 字段与 tasks.md 切片总数自洽（已完成切片数 ≤ 总数），不要求 `S*` 出现在 tasks.md；`swarm`：改判 `parallel` 列表内每个 task，走「并行现场的恢复」。

分支（自上而下取首个命中）：

| 校验结果 | 动作 |
| ---- | ---- |
| commit 一致 + 差集为空 + stage 有效 | 中段续跑（见下表） |
| 新增改动只落在本单元的产出文件内 | 视为自身产出，中段续跑 |
| 新增改动落在规格文件 | 标 `[CHANGED]`，清旧结论与 stage，重新派发 |
| commit 变了 / 改动超出产出范围 | `BLOCKED`，输出 diff 摘要 + 恢复指令，升级用户 |
| 活动单元不唯一 / 无法判定 | `BLOCKED`，输出诊断，升级用户 |
| stage=BLOCKED | 按 reason/recovery 先尝试自动恢复，无果升级用户 |

### 中段续跑入口

| stage | 入口 |
| ----- | ---- |
| IMPLEMENTING | 重新派发实现 agent。Solo 道带「已完成切片清单 + 剩余切片」，已 commit 的切片不重做 |
| REVIEWING | 进 N4。先读 `review/` 记录：有 pending → 只复验 pending；无记录 → 重派全部门 |
| QA | 进 N6 重新触发该轮 QA |
| DONE | 进 N5 补完落盘 |

旧值兼容：`VERIFYING` = `REVIEWING`；`route` 按 single/serial→standard、swarm→swarm 映射到 `lane`。

### 并行现场的恢复（lane: swarm）

1. 对 `parallel` 每个条目，在它自己的 worktree 里做上述 Git 校验。
2. 按各分支自己的 `stage` 续跑。
3. 全部 DONE → 依次合并回主工作树（一次一个，每合一个跑一次构建冒烟，冲突即停升级），清空 `parallel`。
4. worktree 不存在 → 该 task 退回 `[ ]` 重做。不假设已完成。
5. 单分支 BLOCKED → 只阻塞该分支，其余照常。全部无法推进才整体升级。

## Memory 读端

1. 读 `memory/INDEX.md`。
2. 用本 feature 关键词（模块/技术栈/API/已知风险）匹配 tags 与钩子。
3. 命中条目注入全文，取 top-K（≤5）。
4. `type: process` 条目另取 top-2，不占 top-K 名额。
5. 无 memory 或无命中 → 跳过。

输出：`Memory 命中 {n} 条：{标题列表}`。命中的高危经验参与选道与开门判定（只升不降）。

## 选道（每 feature 判一次）

写入 RUN_STATE `lane`。道决定仪式数量。

| 道 | 判据（取首个命中） | 执行形态 |
| -- | ---- | ---- |
| **Swarm** | frontier ≥2 个互不依赖、不改同一文件、各 ≥30min 的任务 | 并行 worktree（≤3-4），节奏同 Standard |
| **Standard** | 多模块 / 强依赖 / 单任务体量大 | 逐任务：实现 → N4 → N6 → N5 |
| **Solo**（默认起点） | 单模块 · 切片约 ≤8 · 无并行收益 | 两段派发连续实现，验证集中在边界 |

判不准从 Solo 起步。首切片检查点暴露误判时升级 Standard，已完成切片不重做。只升不降。

输出：`选道：{solo|standard|swarm} — {一句判据}`

### Solo 道

1. 派实现 agent，范围 = 第一个切片 S1。
2. S1 完成 → Controller inline 快审方向（模块划分、依赖选择、是否符合 design.md）。不派 subagent。
3. 方向错 → 带意见重派 S1。误判过大 → 升级 Standard 道。
4. 方向对 → 派实现 agent，范围 = 剩余全部切片，一次派发连续做完。每切片 commit 并回报。
5. 实现 agent 自跑测试与真实自查（见其 dispatch prompt）。中途不派门禁、不派 QA。
6. Controller 每收到切片 commit：更新 RUN_STATE `slice` 字段，**并刷新恢复基线**（`git_commit` = 该切片 commit、`git_dirty_files` = 当前 porcelain 清单）。切片 commit 是已接受的产出，不刷新基线会让恢复校验把它误判为「commit 变了 → BLOCKED」。
7. 全部切片完成 → 进 feature 退出边界：N4 门禁（全量 diff）→ N6 满配 QA + 安全全量审查 → N5 统一落盘。

### Swarm 前置：worktree 隔离

1. 每个并行分支一个独立 `git worktree`，Controller 现场创建，完成后按归属合并回主工作树。
2. 降级为串行的条件只有三条：不是 git 仓库、磁盘不足、宿主不支持并发派发。降级时写明是哪条。
3. 依赖以 `Blocked-by` 为准；阻塞者全 `[x]` 的任务构成 frontier。改同一文件或共享 schema 的任务串行。

## 执行计划输出

```text
Feature {N}/{总数} — {feature名}
道：{solo|standard|swarm} — {判据}
计划：{切片/任务序列} → 边界（门禁 + FULL QA + 安全）
```
