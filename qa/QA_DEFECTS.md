# QA 缺陷历史

> 2026-08-13 P0 复验关闭：主场景解析、无头测试超时、软管延迟/容量未生效、端口合同缺失。回归命令与状态哈希见 `sessions/2026-08-13_P0_reaudit.md`。

## [P0][P0][资源守恒] 批次拆分使用浮点除法，权威资源字段可能出现小数

- 复现版本：未提交工作目录，`core/simulation.gd`，P0 复验。
- 固定种子：任意；风险与批次质量及吞吐量的非整除组合有关。
- 前置状态：一批 `mass` 不能整除当 tick `moved_mass` 的食物进入 `_split_batch()`。
- 精确步骤：审读 `core/simulation.gd` 的 `_split_batch()`：`portion := int(batch[field]) * mass / total`，随后将 `portion` 写入 `nutrient_potential`、`contamination`、`residue`。
- 预期结果：所有权威模拟与资源字段保持整数；不可整除时有明确的整数余数分配策略，且总量守恒。
- 实际结果：GDScript `/` 返回浮点数；现有测试只覆盖 8 mass 被 4 mass 拆分，无法发现非整除情况下的浮点状态。
- 首次分叉 tick 或事件：首次分割非整除批次的 `_enter_tube()` tick。
- 截图、日志或回放路径：`core/simulation.gd:100`；无覆盖该路径的固定种子回放。
- 违反的权威文档：`cosmic_stomach_design/02_SYSTEMS_SPEC.md` 的“所有规则使用整数”；`05_TECHNICAL_ARCHITECTURE.md` 的确定性与整数编码哈希合同。
- 建议修复方向：采用确定、显式的整数比例分配与余数归属规则；禁止以浮点结果进入批次、快照或状态哈希。
- 回归测试要求：使用至少一个 10/14 mass 批次分别经 4 mass 通量拆分；逐步核对 mass、营养、污染、残渣守恒且均为整数；三次回放及快照恢复哈希一致。

## [P0][P0][启动] 主场景 GDScript 解析失败，项目不可启动

- 复现版本：未提交工作目录，文件时间 2026-08-13。
- 固定种子：不适用（场景加载前失败）。
- 前置状态：Godot 4.7.stable.official.5b4e0cb0f；项目根目录。
- 精确步骤：运行 `Godot_v4.7-stable_win64_console.exe --headless --path . --quit-after 1`。
- 预期结果：主场景加载成功并可退出。
- 实际结果：`res://presentation/main.gd:31` 两处解析错误：无法推断 `source` 和 `target` 变量类型；脚本加载失败。
- 首次分叉 tick 或事件：加载阶段，tick 0 前。
- 截图、日志或回放路径：本次会话终端输出；无有效回放。
- 违反的权威文档：`cosmic_stomach_design/00_INDEX.md` 的 Godot 4.7 工程基线；`06_PRODUCTION_QA.md` 阶段 A 工程门。
- 建议修复方向：为 `presentation/main.gd` 的局部变量提供明确类型或安全的 Variant/Dictionary 类型处理；修复后以主场景和无头模式各运行一次。
- 回归测试要求：Godot 主场景可加载；退出码为 0；无解析错误。

## [P0][P0][测试] 无头测试入口无法在时限内完成，确定性结果未取得

- 复现版本：未提交工作目录，文件时间 2026-08-13。
- 固定种子：20260813（`tests/p0_scenario.gd` 默认）。
- 前置状态：Godot 4.7.stable.official.5b4e0cb0f；项目根目录。
- 精确步骤：运行 `Godot_v4.7-stable_win64_console.exe --headless --path . --script res://tests/run_all.gd`。
- 预期结果：三次 1,000 tick 回放输出哈希并以 0 退出。
- 实际结果：34 秒超时（退出码 124），没有 `FINAL_HASH` 或断言输出；以 `--verbose` 重试同样在 14 秒超时。
- 首次分叉 tick 或事件：未能进入可观察的测试输出，未知。
- 截图、日志或回放路径：本次会话终端输出；无有效回放。
- 违反的权威文档：`05_TECHNICAL_ARCHITECTURE.md` 的无头测试基线；`06_PRODUCTION_QA.md` 阶段 A 工程门。
- 建议修复方向：使测试入口在解析后可自行退出，输出每项断言与最终哈希；避免依赖已加载的展示场景或残留进程。
- 回归测试要求：同一命令连续三次均在合理时限内退出 0，并记录三个一致的哈希。

## [P1][P0][模拟] 软管声明的逻辑延迟与容量没有在运输规则中生效

- 复现版本：未提交工作目录，`core/simulation.gd`。
- 固定种子：20260813。
- 前置状态：存在连接的源/目标器官与批次。
- 精确步骤：审读 `_transport()`：批次从源队列直接移入目标队列；未写入 `tube.queue`，未扣减/检查 `tube.capacity`，`delay_ticks` 仅被记录到事件 payload。
- 预期结果：软管按逻辑长度决定延迟，容量会形成可诊断阻塞。
- 实际结果：所有合法转移同 tick 到达目标；软管容量和长度不影响权威状态。
- 首次分叉 tick 或事件：首次 `_transport()` 成功转移的 tick。
- 截图、日志或回放路径：`core/simulation.gd` 源码审计；尚无可运行回放。
- 违反的权威文档：`02_SYSTEMS_SPEC.md` 软管运输规则；`05_TECHNICAL_ARCHITECTURE.md` 固定 tick 模拟契约。
- 建议修复方向：将管内批次和预计到达 tick 纳入权威状态、哈希及阻塞事件，并测试长度与容量边界。
- 回归测试要求：固定种子下验证最短/最长管、满管、断管和延迟到达的事件与状态哈希。

## [P1][P0][内容] 器官数据缺少冻结的端口定义，连接契约无法验证

- 复现版本：未提交工作目录，`content/content_registry.gd`。
- 固定种子：不适用（内容加载期即可确认）。
- 前置状态：读取 `ContentRegistry.ORGANS` 的六个定义。
- 精确步骤：检查每个 `OrganDefinition` 所需的 `ports` 字段，以及连接实现所用的管端标识。
- 预期结果：每个器官定义提供稳定本地端口 ID、输入/输出方向、标签过滤与每 tick 通量；连接保存源/目标端口。
- 实际结果：六项定义都没有 `ports` 字段；`add_tube()` 仅保存器官实例 ID，无法表达端口方向、占用或标签规则。
- 首次分叉 tick 或事件：连接创建阶段，tick 0 前。
- 截图、日志或回放路径：`content/content_registry.gd` 与 `core/simulation.gd` 源码审计。
- 违反的权威文档：`05_TECHNICAL_ARCHITECTURE.md` 的 `OrganDefinition` 和 `TubeConnection` 合同；`02_SYSTEMS_SPEC.md` 的端口与自由拓扑规则。
- 建议修复方向：在内容定义和运行时连接中添加稳定端口 ID 与最小方向/通量约束；测试非法方向、输入占用与标签拒绝的机器可读原因。
- 回归测试要求：内容注册验证端口唯一性；连接命令覆盖合法与三类非法端口情境。
