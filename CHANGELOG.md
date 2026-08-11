# Changelog

All notable changes to the Forge plugin will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.0.0] - 2026-08-11

### Changed（指令瘦身：规则留下，辩护删除）

按 Claude 5 代模型的 context engineering 原则（Anthropic 实测：Claude Code system prompt 砍 80% 零性能损失）对全部流程文件做了一轮瘦身，语言按 ASD-STE100 简化风格重写（祈使句、一句一指令、术语统一）。**总量 1977 → 1147 行（-42%），46 条载重规则逐条核对全部保留**（快照 diff 验证）。

- **规则 → 判断力**：删除全部「为什么」论证段、回测案例、判定校准短文——理由归档在本 CHANGELOG，节点文件只留规则与判据。三处规则本身放权给模型判断：琐碎判定去掉「≤10 行」数字护栏（只留「运行时行为完全不变」）；N6 QA 评分表（4 维打分 ≥8 触发）换成一句判断（用户可感知/触库/影响启动 → 触发）；Solo 判据「切片 ≤8」改为参考值。
- **重复 → 单点声明**：全局红线（单写入者、PII、打勾顺序、立法权、3 轮上限等 14 条）收敛到 engine.md 声明一次，节点只引用编号。**例外**：dispatch prompt 保持自包含——subagent 看不到 engine.md，单写入者/脱敏条款在每份 prompt 里保留。
- **示例 → 接口**：线协议格式（RUN_STATE schema、AC 回写指令、门禁记录模板）压成字段清单保留；纯演示性示例（METRICS 五行样例、N5 diff 示例、逐步骤填好的输出块）删除。
- **文件内去重**：QA SKILL 浏览器映射 4 处 → 1 处、两张 E2E 表合一、常见坑表并入规则。



对 1.3.0 提速版的实测复盘（url-short 全程 17h07，含 METRICS 真实计时的后半程）暴露了范式级问题：**单任务均值只从 90min 降到 83min，因为每任务的固定仪式有下限**——两天约 75-80 次 subagent 冷启动、三层重复验证、13 轮修复乒乓。全项目代码评审同时确认：产出是手写体量的 2.4-3 倍，超出部分几乎全花在「向门禁证明自己正确」上（三份复制的限流器、regex 测自家 CSS 源码的凑数测试、1170 行 E2E 里 76% 是 harness 自防御）。本版本是范式修正，不是继续调参。**Breaking：五个工种角色废除、Router 判定体系收敛、门禁档从三档改两档。**

### Changed（Breaking）

- **实现侧收敛为一个通才角色**。删除前端/后端/数据库/平台/合约五个工种的 dispatch-prompt 与 N3 工种匹配表——任务是纵向切片（入口穿到落库），天然横跨多层；模型是通才，persona 无增益（实测 route:single 的「后端工程师」整轮在写 React，帽子只存在于 prompt 第一段）。五个 SKILL.md 保留原地**降格为按需加载的领域清单**，由唯一实现角色 `forge-implementer/dispatch-prompt.md`（新建）按切片触及的层加载。`implementer-prompt.md` 被它吸收后删除。**分工只剩「写」与「验」**——验证侧（Reviewer/安全/QA）保持独立，因为验收质量来自独立性（写的人看不见自己的盲区），不来自工种。
- **执行形态改为选道（lane），仪式数量随项目规模伸缩**。旧 Router 粗判（轻/中/重）判完照样每任务走全套，判了等于没判；细判（路径+工种+门禁档+模型档四合一）随工种废除整体取消。收敛为**两个决定**：
  - **选道**（N2，每 feature 一次）：`solo` / `standard` / `swarm`。**Solo 道**（小 feature 默认：单模块、切片 ≤8、无并行收益）= 通才 agent **两段派发连续实现全部切片**——首切片完成后 Controller inline 方向快审（tracer bullet，架构错误在第一片纠），其余切片免检到边界；中途零门禁零 QA 零文书。全 feature 派发次数 5-9（旧逐任务模式 75-80）。判不准从 solo 起步，可升不可降。
  - **开几道门**（N4，在验的时刻按实际 diff 判）：触及高风险信号 → 三门并行，否则合并门。**Fast/Standard/Full 三档废除**——Fast 在 Solo 道下无存在意义（只验一次，合并门就是下限），Standard/Full 的区分即「合并门/三门」。
  - RUN_STATE 的 `route` 字段被 `lane` 取代（旧值兼容映射），Solo 道新增 `slice` 切片 checkpoint；`task` 取值扩展 `S1`/`S2-S6`/`boundary`。
- **QA 按道走**：Solo 道**没有任务级 SMOKE**（同一 agent 连续实现，每切片自跑测试与真实自查，弄崩当场知道；SMOKE 防的「上个任务弄崩服务」场景不存在），边界 FULL 是唯一独立验证点。Standard/Swarm 道保留 SMOKE 触发规则。三层重复验证（逐任务 SMOKE + 收尾任务 + 边界 FULL）收敛为一层。
- **模型档表废除**，缩成一行：实现与门禁一律标准档，架构类可上最强，fast 只给 PII 扫描。

### Added

- **立法权过滤（第零步）**：每条门禁意见先问「规格里有依据吗」。有依据照常修；**规格外增强（限流、锁超时、单调时钟这类）不进修复回路**，归入「增强提议」段落盘到门禁记录、边界收口时呈给用户拍板，**不实现、不进 memory**。**唯一例外：High/Critical 安全发现必修**（生产底线——规格漏写防越权不等于可以放过越权漏洞；所有项目一律按生产标准，不设 tier 开关）。来源是实测教训：安全门发明了规格里不存在的限流 → 实现者复制三份 → 渗入 memory tags → 检索注入下轮——门禁立法在通过记忆系统复利。Reviewer 与安全门的 dispatch prompt 同步声明立法权边界（安全发现按严重度分流、Reviewer 规格外意见标 `[提议]`）。
- **实现纪律三条（写进唯一实现角色的 dispatch prompt，对着 url-short 的三个实测反模式）**：**复用先于新写**（新增机制前先搜同类实现，禁止复制粘贴已过审代码——status_limiter 是 issuance_limiter 的逐字复制）；**同型扫描**（修一个缺陷必须 grep 同型模式——Retry-After 缺陷修了 2/3 份限流器，第三份至今留着同款 bug）；**测试断言行为不断言机械**（禁止断言调用次数/DOM 节点引用/微任务时序/常量等于常量——url-short 四个 fix commit 测试增速是实现的 4 倍，全在钉修复的内部机械，实现被测试棘轮锁死）。Reviewer 检查项同步新增「重复实现」与「机械测试」两条。
- Solo 道的门禁记录为 `review/boundary.md`（覆盖全 feature，支撑边界一次性打全部 `[x]`）；门禁记录模板新增「增强提议」段；METRICS 新增 `lane`/`proposals` 字段。

### 预期

url-short 同体量项目（新切分 + Solo 道 + 全部既有优化）：**17h → 4-6h**。其中 Solo 道砍掉的是冷启动税与三层重复验证（~7h），立法权过滤砍掉的是规格外增强的实现+修复+复验（~2h），代码体量预计降约三分之一（不再生成向门举证的机械测试与复制防御）。验收强度不降：边界满配 QA + 安全全量重审 + 每个可达入口的 E2E 覆盖，一项没少。

## [1.3.0] - 2026-08-11

流水线提速专项。实测样本（一个 11 任务的 Go + React 项目）显示单任务墙钟约 90 分钟，其中实现只占三分之一，其余是门禁的固定开销与重复劳动。本轮把「门开多少次」和「每次开门里重复干什么」两处都收窄，**质量门一个没减**。

### Changed

- **N4 门禁重构：合并门 + 并行三门**。Fast/Standard 由「Spec → Reviewer 两段串行」改为**一个合并门**（质量 + 规格核对 + OWASP 顺带）；Full 档的 Spec / Reviewer / 安全三门改为**读同一份 diff 快照并行派发**（它们都是只读的，无数据依赖，串行等待是纯浪费）。Full 档下 Reviewer 不再重复 OWASP 专查，安全面由安全门独占。
- **修复回路改为汇总一次 + scoped 复验**。各门意见合并去重后**一次**派发 implementer（不逐条、不逐门）；`[琐碎]` 意见（≤10 行机械修改）由 Controller inline 直接改。修复后只把「修复 diff + 该门自己的意见清单」发回**提出意见的那道门**复验，不整轮重审——除非修复触及共享模块/数据模型/认证链路/启动配置。
- **N6 QA 分两档**：任务级 `SMOKE`（服务探活 + 单测集成 + 本 task 关联的 TC 子集 + 1 条真实链路冒烟，~10-15min）与 feature 边界 `FULL`（全量 TC + 旅程 + 可视化回归 + 验收产物落盘，~30-45min，**无条件必跑**）。此前每个 task 都付一次满配代价，而同一批流程会被 feature 收尾时完整重跑一遍。
- **QA skill 内部合并为一遍过**。原「补测试 → 跑测试 → 可视化回归 → 端到端冒烟 → 逐条 TC」五步在浏览器里反复走同一批流程，现以 **TC 执行为唯一主线**：冒烟退化为「至少一条 `[冒烟]` 标注的无 mock 真实链路 TC」，可视化回归只在 FULL 轮跑。**截图从「每 TC 三连拍」收窄为「失败现场 + 每条旅程 1 张」**。
- **QA 不再补写业务测试**。发现覆盖缺口写进回报的「测试缺口」段，由实现工种补——QA 代写既慢，又让写的人和验的人合一。QA 仍可修测试自身的缺陷（选择器过期、缺 await、flaky 延时）。
- **服务现场跨 task 常驻**。compose 栈与 dev server 不在 QA 结束时拆，下轮先探活复用；migration 只跑增量；前端未改动则跳过 build。FULL 轮仍在干净库上全量重放一次验证可重放性。
- **风险信号重新校准**。高风险从「对外暴露接口 / 认证」收窄为「认证**机制本身**的变更」「新增**攻击面类别**（上传、反序列化、模板渲染、webhook、原始 SQL、命令执行）」「**首次**数据库接入」——常规 CRUD 端点与常规迁移降为中风险。此前 Web 项目里几乎每个 task 都命中 Full，分档形同虚设。
- **安全门复审豁免**：同一安全区域已有本 feature 内的 PASS 报告、且本次 diff 不含任何新增攻击面时，省略重复审查（feature 边界仍全量重审一次）。
- **Swarm 成为 frontier 宽度 ≥2 时的默认路径**，不再是例外。worktree 由 Controller 现场创建，不需要项目预配置；降级为 serial 时必须写明是三条硬原因中的哪一条。配套补上 **RUN_STATE 的 `parallel` 字段与并行现场恢复协议**——此前 RUN_STATE 只能记一个活动 task，并行中断会让恢复无从判断哪个分支做到哪；现在逐分支记 worktree 与各自 stage，恢复时逐分支独立校验续跑，worktree 丢失则该 task 退回重做。
- **stage 生命周期简化**：`VERIFYING` 与 `REVIEWING` 合并为单一 `REVIEWING`（N4 各门都是只读的，中断后重派无副作用）。旧现场的 `VERIFYING` 按 `REVIEWING` 处理，`--stage verify` 保留为 `review` 的别名。
- **任务粒度改为纵向切片，单 feature 5-8 个任务**（原 10-15）。质量门按 task 收固定成本，切得越碎总开销越高。tasks.md 模板不再生成「联调测试 / E2E 测试」这类收尾任务——feature 边界的 FULL QA 已无条件覆盖，写成 task 等于同一件事付两遍门禁。

- **web E2E 统一走宿主浏览器驱动，不再使用传统 E2E 框架**。此前 QA 在「项目已有框架 / 宿主驱动 / 新装框架」之间按优先级挑，现在收敛为一条：**有 web UI → 宿主驱动**（Claude Code 用 `agent-browser` CLI，Codex 用原生 `browser_use`）；纯 API 走 curl/脚本，CLI 走真实命令。forge 不再选择、安装或生成 Playwright / Cypress 之类的框架与 spec 文件——项目本来就有的测试命令照常在「跑既有测试」里执行，那不算选 E2E 手段。
  - 取舍写在明处：证据是**本轮的动作记录与截图**，不是仓库里可重跑的用例；项目不会积累 E2E 套件，省掉框架安装与长期维护，代价是回归靠每轮重跑。
  - 连带清理：`forge-frontend-engineer` 的路由自查、`forge-test-runner` 的 E2E 段、Codex README 的 MCP 说明（原写「Playwright 按需配 MCP」，实际用原生 `browser_use`，无需任何浏览器 MCP）均已对齐；路线图里的「自动化 E2E 测试生成」与该policy 冲突，已移除。
  - 「没有 E2E 框架所以跳过 E2E」这条借口彻底失效——宿主驱动是自带能力，不存在装不上；真跑不了只有「宿主驱动不可用」一种情况，且此时**不得退回去装框架**，按无法验证处理并写明。

### Added

- **⏱️ 阶段计时 `docs/specs/METRICS.jsonl`**：Controller 每次切换 stage 追加一行 JSON（只追加、不读回、不参与恢复判定）。`/forge:retro` 据此报告耗时结构——实现/门禁/QA 三段占比、档位分布、修复循环占比、并行度。**此前流程快慢只能靠 commit 间隔倒推，误差极大**；`/forge:status` 也会显示近期节奏。
- **模型分层覆盖全部角色**（原表只管 implementer 兜底）：PII 扫描等纯模式匹配走 fast 档，Spec / Reviewer / 安全 / QA / bugfix 各门一律标准档，架构类实现走最强档。附**降档红线**——门禁角色不得为省时间降到 fast，弱模型漏报的成本远高于省下的时间；模型收益应来自 implementer（派发量的大头）。
- **任务上下文包**：N3 装配一次（task 全文 + 关联 AC/BR/TC 原文 + 场景 + design 摘要 + Memory 命中），N4 各门、N6 QA、bugfix 全程复用，各节点只追加自己那份增量。此前同一份内容在一个 task 里被重复提取五次。
- **Reviewer 复验模式**与意见的 `[琐碎]` / `[实质]` 标注。

### Fixed

以下问题由本轮改动的两轮独立审计发现——多数是提速改动自身引入的回归，一并修掉后才是最终形态：

- **越权（IDOR）与匿名端点整类漏网**（提速改动引入的最严重回归）。把「对外暴露接口」降为中风险时，连带把 OWASP A01 Broken Access Control 踢出了高风险：`GET /orders/:id` 走了既有 JWT 中间件但不校验 `order.owner`、或新增一个压根不挂认证的 `/api/public/*`，按新规则都只判 Standard、也不触发安全门。高风险信号补两条并明确**与是否复用既有中间件无关**：新增/变更对象级或角色级授权判定、新增无需认证即可达的端点。判档校准话术同步改为「降档的前提是授权判定与可达性都没变」。
- **档位倒挂：Full 档的安全覆盖可能弱于 Standard**。Full 档剥夺了 Reviewer 的 OWASP 专查（因为安全门并行跑），但安全门本身可能因复审豁免、或因未命中 N6 触发清单而根本不派——此时三门退化为两门且都不看安全，而同样的改动判 Standard 反倒有合并门顺带查。新增红线「安全覆盖不可为零」：安全门一旦省略，Reviewer 门必须恢复 OWASP。同时把 N6 的安全触发清单与 N4 的高风险信号**逐条对齐**（此前「首次 DB 接入」判 Full 却不在安全触发清单里）。
- **复审豁免的兜底承诺此前不存在**。豁免条款写着「feature 边界的满配 QA 会重跑安全全量审查」，但 FULL 轮跑的是 `forge-qa-engineer`，它只做 TC 与验收产物、不含任何安全审计——12 个 task 豁免 11 个，那 11 个的安全变更从未被审。现在 feature 退出边界**额外并行派发一次安全门**（范围=feature 全量 diff，重点覆盖「待边界重审」清单），并作为 N6 FULL 硬条件与 N8 收尾校验项。
- **破坏性迁移无档位归属**：高风险只写「首次 DB 接入」、中风险只写「加表/加列无回填」，含数据回填、改列类型、删列、加唯一约束的迁移落在两者之间会被判中。已并入高风险。
- **边界 FULL 轮在 swarm 下会整轮踩空**。FULL 原本绑定「本 task 是最后一个未完成 task」，读的是 tasks.md 瞬时状态；而 swarm 成为默认后，收尾的两个并行 task 各自跑 N6 时对方都还没打 `[x]`，双双判 SMOKE——全量 TC、旅程、可视化回归、验收产物、全量 AC 回写全部丢失。FULL 轮已从「某个 task 的 N6」解绑，改挂 **feature 退出边界**（N7 clear 前 / N2 判定 feature 完成前），与 swarm、断点恢复、后补 task 都不冲突。
- **FULL 轮 FAIL 后已通过的 AC 会永久丢失**。FAIL 时 AC 不回写，scoped 复验只跑失败项，而 QA 的纪律是「本轮没验到 = NOT_VERIFIED」——20 条 AC 里首轮通过的 18 条既没在 FAIL 轮写、也不在复验轮的指令里。新增**跨轮次结算规则**：复验通过后由 Controller 合并两份报告（首轮 PASS 沿用、失败项以复验为准），FULL 硬条件的核对时点明确为合并之后。
- **bugfix 代码从不过 N4 任何门**。QA FAIL 后的 bugfix subagent 会写生产代码，而各门看到的永远是修复之前的 diff；scoped 复验又把验证缩到失败 TC——修金额精度时顺手加个绕过校验的分支，那条 TC 照样绿。现在 bugfix diff 必须先回一次门（默认合并门；触及高风险区域强制重派安全门）再做 QA 复验。
- **门禁意见没有落盘载体，红线在 `/compact` 后失效**。各门意见与处置只存在于 Controller 上下文，而 N7 要求丢弃细节、80% 触发 `/compact`，恢复又只会「重派门」——「每条意见都有处置」无从兑现，`fix_rounds` 还会归零让「最多 3 轮」被无限重置。新增 `docs/specs/{N}.{feature}/review/{T}.md`（每个走过 N4 的 task 都写，含零意见的情况），记录各门结论、每条意见的分类与处置、fix_rounds。N2 的 REVIEWING 续跑改为先读它、只复验 pending。
- **`--stage qa` / `--stage security` 可让从未过 N4 的 task 被打 `[x]`**。定点重入在无活动任务时会「取第一个未完成 task」，入口又在 N4 之后，一路跑到 N5 就打勾了——而 `[x]` 的语义是「门禁 + QA 全过」，N2 之后会永久跳过它。两处收紧：N4 之后的档位重入需先校验存在门禁记录（否则自动下调到 `review`），N5 打 `[x]` 前加同一条前置断言。
- **E2E 硬条件被稀释**：从「每个含可达入口的 task 至少 1 条」变成了「整个 feature 至少 1 条」——6 条路由只跑 1 条登录 E2E 即可通过。改为「本 feature 每个用户可达入口都至少被 1 条 E2E 或旅程 TC 覆盖」。
- **琐碎修复的边界与红线自相矛盾**：允许 Controller inline 改琐碎项，红线又要求每条意见回门复验。改为四类处置（误报/冲突/琐碎/实质），并把「琐碎」收紧为**运行时行为完全不变**——「加个判空」这类改控制流的一律算实质。判定与动手是同一个 Controller，没有第三方制衡，所以标准必须可机械判定。
- **N8 新增「每个 feature 必须有一轮 FULL QA」兜底校验**，并扩展为同时校验 feature 级安全报告与无遗留 pending 意见。
- **旧现场的恢复兼容**。RUN_STATE 的恢复基线字段在 engine.md 里原本写作 `dirty_files`，而 N1/N2/N5 三个节点一直读写 `git_dirty_files`——本轮统一为后者，但**用旧版跑过的项目，其 RUN_STATE 里存的仍是旧字段名**。N2 现在读不到新名时回退读旧名，且明确「字段名没读到 ≠ 基线为空」（后者会让整棵恢复树误判，把正常的 task 产出当成外部插手，进而错误地标 `[CHANGED]` 重做或直接 BLOCKED）。
- **状态文件不再被误判为「规格被改」**。恢复校验的差集此前只按目录判断，`RUN_STATE.md` / `STATUS.md` / `METRICS.jsonl` / `review/*.md` 都在 `docs/specs/` 下，而它们正是 Controller 自己在推进过程中写的——一个正常推进到一半的现场，会因为自己写过 RUN_STATE 而命中「规格被改 → 从 N3 重做」。现在这四类从差集中剔除，「规格被改」只认 requirements / design / tasks / test-plan。
- **复盘的产出不再是死胡同**。N1 停止加载 `LESSONS.md` 全文后（它只追加不整理，整份注入会挤占上下文），`/forge:retro` 沉淀的经验就没有任何读端了——而 retro 记的恰恰是跨任务、跨 feature 的规律（哪类需求拆解总是返工、哪个环节反复踩同一个坑），是任何单个 task 的 N5 都写不出来的。现在复盘**双落点**：结构化条目进 `memory/`（新增 `type: process`，N2 单独取 top-2 注入，专门喂 Router 判难度与拆解方式），人读叙事仍进 `LESSONS.md`。Memory 由此有了两个写端（N5 写单 task 经验、retro 写跨任务规律）和一个统一读端（N2）。QA 分层后完整取证全压在 feature 边界那一轮，而边界判定在「最后几个 task 在某个 task 完成之后才被标 `[DROPPED]`」时会踩空，导致整个 feature 一次完整取证都没有。N8 拦下并补跑，不允许以「所有 task 都 [x] 了」为由跳过。
- N5 每次 Edit 后强制重读全文核验改为**写入即校验**（`old_string` 必须含 AC/task 编号，写错行会匹配失败报错）。
- N1 不再加载 `LESSONS.md` 全文——可检索的经验以 `memory/` 为准，由 N2 按 feature 关键词注入 top-K。
- `implementer-prompt.md` 的上下文槽位从 LESSONS 更新为 Memory 命中 + 关联 AC/BR/TC。
- 各 dispatch prompt 的状态文件禁写清单补上 `METRICS.jsonl`。
- README（中英）的审查流程、stage 生命周期与执行流程图同步为重构后的实际行为；英文 README 残留的 "Codex" 表述一并更新为 Reviewer。

## [1.2.0] - 2026-06-21

### Added
- **🧠 自学习闭环（Learning Loop / Memory）**：新增结构化记忆 `docs/specs/memory/`（INDEX + 每条一文件，带 tags/type/scope frontmatter）。N2 是**读端**（按关键词检索注入 top-K 命中经验），N5 是**写端**（踩坑/决策/可复用封装写回 + 更新 INDEX）。闭环：本轮写的，下个 feature 在 N2 读到；命中高危经验抬高 Router 难度。单写入者 + PII 门同样管 memory；`LESSONS.md` 退为人读摘要。
- **🧭 Router 执行路由（与门禁档合一）**：N2 粗判 feature 难度、N3 细判每个 task，一次出「执行路径 + 工种 + 门禁档」并写入 RUN_STATE `route`。路径 `inline`（主 Claude 直接做，省冷启动，仅微小低风险）/ `single` / `serial` / `swarm`（独立 worktree 并行 ≤3–4）。高风险禁 inline、禁降级；始终回 Queen 收口。收敛了原先分散在 N2/N3/N4 的路由逻辑。
- **🛡️ PII 出站门（egress）**：N4 调 Codex 前、以及任何外发（外部 API / Telegram / Memory 写入）前强制脱敏（密钥/PII/内网址 → 占位，无法脱敏则暂停）；本地 subagent 互传不拦。
- **Codex 冲突仲裁（收窄版）**：reviewer 意见相左时以 Codex 为该次冲突裁判（不投票）；但仅收窄到「审查冲突」，不把 Spec/QA/安全放行权全收敛给 Codex。
- **3 入口收敛**：用户面只留 `/forge:start`（需求→规格，自动判断 init/新建/变更/大需求拆分）、`/forge:run`（自动续跑 N1–N8）、`/forge:status`（**新增**，只读汇报进度与下一步）。`init/prd/ai/retro` 降为内部/高级命令，仍可单独调用（向后兼容别名）；`/forge:ai` 仍是 `/forge:run` 调用的 N1–N8 引擎。
- **运行态文件 `RUN_STATE.md`**（落在被开发项目的 `docs/specs/`）：记录活动任务与阶段生命周期（`IMPLEMENTING / VERIFYING / REVIEWING / QA / BLOCKED / DONE / IDLE`），支持**中段恢复**——断在审查/QA 时不再从头重做整个 task
- **恢复基线与现场校验**：N1 记录 `git_commit` / `git_worktree` / `git_dirty_files` 快照；N2 恢复前比对「相对基线是否新增改动」——落在 specs 则标 `[CHANGED]` 重做，落在本 task 产出范围内则中段续跑，超出范围即 BLOCKED 并给精确恢复指令，不盲目续跑（跨会话恢复不依赖聊天历史）
- **单写入者纪律**：明确只有主流程（Controller / N5）可写 `RUN_STATE.md` / `tasks.md` / `requirements.md` / `LESSONS.md`；所有 subagent 禁止写状态文件，结论仅通过回报返回

- **新增平台/基建工种** `forge-platform-engineer`（subagent + skill）：语言无关，专管项目初始化、多模块/workspace、依赖与构建系统、Docker、CI/CD、env 脚手架——先探测语言生态（Node/Java/Python/Go/Rust/.NET 等）再用对应工具链。N3 将「脚手架/初始化」类 task 直接映射到它，不再落 `forge-implementer` 兜底；并澄清兜底应填 `subagent_type: general-purpose`（`forge-implementer` 是模板名非 agent）
- **安全工种升为一等关卡**：新增 `forge-security-engineer` subagent（代码级安全审计，复用 `forge-code-reviewer`；有部署目标时追加 `forge-security`/METATRON 动态扫描）。N6 在命中高风险（认证/授权/支付/合约/对外接口/敏感数据）时与 QA 并列触发，报告落 `docs/specs/security/{N}.{feature}.md`，High/Critical 未修复禁止收尾
- **`--stage` 定点重入**：`/forge:ai --stage {implement|verify|review|qa}` 配合 RUN_STATE 直接跳到对应节点重跑某阶段，无需从头跑整个 task
- **`STATUS.md` 全局看板**：整体 phase（PLANNING/READY_TO_RUN/IN_PROGRESS/READY_TO_RELEASE）、各 feature 进度、物料清单
- **发布闭环**：N8 增收尾前校验 + Release Candidate 摘要 + `READY_TO_RELEASE` 态；新增 `/forge:retro` 迭代复盘命令
- **PROJECT_DIR 默认 cwd**：所有命令（ai/prd/init/retro）在未提供路径参数时，`PROJECT_DIR` 默认取当前工作目录——`/forge:ai` 裸跑等价于 `/forge:ai .`，配合 `dev.sh` 已 cd 到项目即可直接用
- **命令防呆**：每个命令文件顶部声明「这是 command 不是 skill，注入即指令、直接执行」，避免模型把 `/forge:ai` 误当成需要 invoke 的 skill（修复无参裸跑时去找不存在的 `forge-ai` skill 的问题）

### Changed
- **分级门禁（提速）**：N4 按「风险×体量」判档——`Fast`（低风险/≤2文件/不跨模块）只跑 Codex 单段、不单独派 Spec Reviewer；`Standard` 跑两段；`Full`（高风险）两段 + N6 完整门。**高风险禁止降级**，「至少一道正确性审查」不可为零。
- **N6 条件化（提速）**：E2E 仅当 task 含**用户可达入口**才作 PASS 硬条件（纯内部后端改动不被 E2E 拖慢）；QA/安全深度跟随 N4 档位；**METATRON 动态扫描默认关**（常规只代码级审计，仅显式给部署目标时才追加）。
- N1：加载 STATUS.md 与 RUN_STATE.md 并记录恢复基线
- N2：新增「恢复校验 + 中段续跑」分支；并行新增 **git worktree 隔离硬前置**，不满足则降级串行（消除并行 subagent 互相踩工作树的隐患）
- N3：派发前写 `IMPLEMENTING`、BLOCKED 时写 RUN_STATE，派发 prompt 强制声明状态文件禁写
- N4：阶段1/2 分别写 `VERIFYING` / `REVIEWING`
- N5：合并为**单节点统一落盘**，位置移到 N6 之后（流程 N4 → N6 → N5）。顺序为 回写 AC → `DONE` → 打 `[x]` → 清 `IDLE` 并刷新基线 → 刷新 STATUS.md 进度 → Memory 写端。`[x]` 的语义收紧为「审查 + QA + AC 全部完成」，N2 的「`[x]` 已完成 → 跳过」因此才成立
- N6：扩为「QA 与安全评估」，触发 QA 时写 `QA` 阶段，新增安全专项触发与落盘；两者都不触发时直落 N5
- N8：增收尾前校验、Release Candidate 摘要与 `READY_TO_RELEASE`
- 5 个工种 subagent 与 implementer / spec-reviewer prompt 模板：补「禁止写状态文件」边界

## [1.1.0] - 2026-06-14

### Added
- 工种 subagent 层（`agents/`）：`forge-frontend-engineer`、`forge-backend-engineer`、`forge-database-engineer`、`forge-contract-engineer`、`forge-qa-engineer`，各自带工具沙箱与 `model: sonnet`，第一步强制 `Skill` 加载同名 skill
- 补齐 `forge-database-engineer` skill（此前 N3 已引用但缺失）
- 新增 `forge-contract-engineer` skill（解除 N3 对合约工种的悬空引用）
- 新增辅助 skill：`forge-spec-writer`、`forge-code-reviewer`、`forge-test-runner`、`forge-security`

### Changed
- N2：并行任务改为派发对应工种的具名 subagent（`subagent_type` = `forge-{工种}-engineer`），而非 general-purpose
- N3：工种匹配直接映射到具名 subagent（含合约 → `forge-contract-engineer`）；仅无匹配工种退回 `forge-implementer` 兜底；模型选择表改为仅用于 implementer 兜底（具名 subagent 自带模型）

## [1.0.0] - 2026-04-17

### Added
- Initial release of Forge plugin
- `/forge:prd` command for PRD-to-specs generation
- `/forge:ai` command for automated development execution
- `/forge:init` command for project structure initialization
- Support for requirement change management (`--change` flag)
- Multi-stage review system (Spec Compliance + Codex Quality)
- Specialized skills: forge-implementer, forge-frontend-engineer, forge-qa-engineer, forge-doc-syncer
- Automatic lessons learned documentation (LESSONS.md)
- Single repository mode with unified docs/ structure
- Version tracking for requirements and design changes
- Task dependency management and parallel execution
- Context management with subagent isolation

### Features
- PRD document parsing (supports .md, .txt, .pdf)
- Automatic project architecture detection
- Tech stack analysis from .claude/CLAUDE.md
- Coding rules integration from .claude/rules/
- Task breakdown with time estimation
- Spec compliance verification
- OWASP Top 10 security checks
- Automatic task marking and progress tracking

### Documentation
- Comprehensive README with quick start guide
- Command reference and usage examples
- Architecture overview and workflow diagrams
- Troubleshooting guide
- MIT License

## [Unreleased]

### Planned
- Support for multi-repository projects
- Additional specialized skills (mobile, DevOps, ML)
- Integration with project management tools (Jira, Linear)
- Visual progress dashboard
- Multi-language PRD support
- Automated E2E test generation
- Plugin marketplace publication
- Example projects and templates

---

[1.2.0]: https://github.com/jaredchao/forge/releases/tag/v1.2.0
[1.1.0]: https://github.com/jaredchao/forge/releases/tag/v1.1.0
[1.0.0]: https://github.com/jaredchao/forge/releases/tag/v1.0.0
