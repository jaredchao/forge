# /run-tickets — ticket 驱动的无人值守循环

`$ARGUMENTS`：`[auto|step] [tickets 目录]`。目录缺省取 `.scratch/*/issues/` 下最近的一个。

档位：

- 缺省：ticket #1 完成后停一次方向确认，之后连续跑完。
- `auto`：不停。方向确认由你自审（对照 spec 与 CONTEXT.md）。
- `step`：每张 ticket 之间停。

## 循环

1. 读目录全部 ticket。跳过已关闭的（这就是断点恢复：会话挂了重跑本命令即续上）。
2. 按 blocking edges 拓扑排序。
3. 逐张执行：
   - 派一个 subagent。prompt = 该 ticket 全文 + 指令：「对本 ticket 执行 /implement：tdd 红绿逐片实现，收尾跑 /code-review（Standards + Spec 双轴），通过后 commit（conventional commits）」。
   - ticket 触及认证 / 授权 / 支付 / 文件上传 / 反序列化时，追加：「code-review 重点查越权、注入、密钥硬编码」。
   - subagent 完成 → 关闭 ticket（移入 `done/` 或改 frontmatter status）。
   - 追加一行 `timings.log`：`{ticket-id} {start} {end}`。
4. 按档位决定停不停。
5. 必停条件（任何档位）：业务逻辑歧义、不确定的安全问题、破坏性变更、环境阻塞。停下问用户。纯技术选型不停，选最优解。
6. 全部关闭 → 边界验收：
   - 跑全量测试。
   - 用宿主浏览器驱动（agent-browser CLI）把每个用户可达入口真点一遍。不安装 E2E 框架。
   - 失败 → 按 /diagnosing-bugs 纪律修（先建红色回路），修完复验失败项。
7. 汇报：ticket 数、总耗时（timings.log 汇总）、review 拦下的问题、验收结果、增强建议清单。

## 规则

- 每张 ticket 一个 subagent。主会话只调度，不保留实现细节。
- 规格外的增强（限流、额外防御层、锁超时）不实现，记入回报「增强建议」，用户拍板。
- 测试断言行为与对外契约。禁止断言调用次数、DOM 节点引用、微任务时序。
- 新增机制前先搜同类实现，有就复用。修缺陷时 grep 同型模式，同款一并处理或列出。
