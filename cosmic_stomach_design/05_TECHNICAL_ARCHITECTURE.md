# 《宇宙胃袋》技术架构契约

本文件定义 Godot 4.7 工程、数据、确定性、存档、回放和平台边界。它不授权在本次设计落盘中创建代码。

## 工程原则

- 模拟层是无场景依赖的纯 GDScript 数据模型，可由 headless 测试直接驱动。
- 表现层读取只读快照和事件，不持有权威资源、不触发结算。
- 输入层只创建 `PlayerCommand`；不得直接改动器官节点。
- 内容层使用 Godot `Resource` 或 JSON 导入后的只读定义；显示名与规则 ID 分离。
- 服务层负责存档、回放、本地化、设置和成就；Steam 只通过适配接口出现。

## 建议工程分层

```text
res://
  core/          # 模拟、命令、事件、哈希、确定性随机
  content/       # 器官、食物、侧级、阶段与实验定义
  presentation/  # 场景、软管绘制、动画、音频、相机
  ui/            # HUD、检查器、时间带、菜单、辅助功能
  services/      # 存档、回放、本地化、设置、成就适配
  tests/         # headless 单元、情境、回放、存档兼容测试
```

原型只需要上述目录的最小子集；不得提前添加完整剧情、平台 SDK 或后期阶段场景。

## 数据定义

字段名为稳定合同；可新增向后兼容字段，不可重命名已存档字段。

### `OrganDefinition`

| 字段 | 类型 | 说明 |
|---|---|---|
| `id` | StringName | 注册表稳定 ID |
| `loc_name_key`, `loc_desc_key` | StringName | 本地化键 |
| `stage_id` | StringName | 最早可用阶段 |
| `footprint` | Vector2i | 逻辑尺寸 |
| `build_cost` | int | 营养成本 |
| `capacity` | int | mass 容量 |
| `ports` | Array[PortDefinition] | 稳定本地端口 ID、方向、标签过滤、通量 |
| `process_rule_id` | StringName | 核心规则处理器 ID |
| `process_period_ticks` | int | 处理周期 |
| `allowed_sidegrade_ids` | Array[StringName] | 可安装侧级 |
| `content_version` | int | 定义版本 |

### `FoodDefinition`

`id`、本地化键、`mass`、`nutrient_potential`、`contamination`、`residue`、排序后的 `tags`、`candidate_sidegrade_id`、`content_version`。

### `SidegradeDefinition`

`id`、本地化键、`host_organ_id`、`replacement_rule_id`、`mutual_exclusion_group`、`source_experiment_id`、`stage_id`、`content_version`。侧级必须替换或增加明确规则，不接受裸百分比字段。

### 运行时实例

- `OrganInstance`：实例 ID、定义 ID、量化位置、模式、负载队列、热、毒、耐久、侧级 ID、创建 tick。
- `TubeConnection`：实例 ID、源实例/端口、目标实例/端口、量化控制点、逻辑长度、运输延迟、容量、批次队列。
- `FoodBatch`：实例 ID、定义 ID、当前 mass/营养/污染/残渣、排序标签、循环次数、已处理记录、创建 tick。
- `ScarInstance`：实例 ID、量化位置、来源事件 ID、形成 tick、普通/钙化状态、固定管容量奖励。

容器序列化前必须按稳定实例 ID 排序，禁止依赖 Dictionary 迭代顺序。

## `SimulationState`

至少包含：

- `schema_version`、`content_version`、`run_seed`、`tick`、阶段 ID。
- 全局营养、结构芽和阶段进度。
- 排序后的器官、软管、批次、瘢痕集合。
- 公开食物队列、候选/已验证侧级。
- 自动进食、暂停前速度等游戏状态；表现设置不进入模拟。
- 成就事实计数器只记录客观事件，不直接存“已解锁平台状态”。

## 命令接口

`PlayerCommand` 共有头：`command_id`、`issued_tick`、`type`、`payload`。命令只在 tick 边界按 `issued_tick, command_id` 排序应用。

冻结命令类型：

- `place_organ`、`move_organ`、`remove_organ`
- `connect_ports`、`update_tube_path`、`disconnect_tube`
- `squeeze_organ`、`set_organ_mode`、`set_intake_policy`
- `install_sidegrade`、`remove_sidegrade`
- `calcify_scar`、`excise_scar`
- `start_experiment`、`reset_experiment`
- `commit_stage_transition`、`commit_ending`

命令验证失败也产生事件，包含机器可读原因；失败命令保留在回放日志中，以复现用户经历。

## 事件接口

`SimulationEvent` 共有头：`event_id`、`tick`、`type`、`subject_id`、`cause_ids`、`payload`。

冻结事件类型：

- `batch_spawned`、`batch_moved`、`batch_processed`、`batch_absorbed`、`batch_expelled`
- `transfer_blocked`、`organ_overheated`、`organ_poisoned`、`organ_disabled`
- `tube_refluxed`、`scar_formed`、`scar_calcified`、`organ_detached`
- `sidegrade_discovered`、`experiment_completed`、`stage_transitioned`、`ending_completed`
- `command_rejected`

所有危险事件必须带直接规则参数和前后值，使 UI 不需要重新推断原因。

## 固定 tick 顺序

每个 tick 严格执行：

1. 验证并应用本 tick 命令。
2. 根据公开队列与入口政策生成批次。
3. 推进软管队列和器官间运输。
4. 按器官实例 ID 排序执行处理规则。
5. 传播热、结算毒素/耐久、形成瘢痕或脱落。
6. 结算营养、结构芽、目标与成就事实。
7. 发布排序事件并生成只读表现快照。

同一阶段不得通过信号回调插入额外模拟步骤。

## 随机与哈希

- 随机值由 `run_seed`、tick、子系统稳定 ID、调用索引确定；不得使用全局 `randf()`。
- 原型食物序列优先使用固定脚本序列；随机只用于后续受控变化。
- 状态哈希覆盖全部权威字段，先进行稳定排序和整数编码。
- 渲染抖动、粒子、音色变化使用独立非权威随机源，不写存档。

## 快照、回放与存档

### 回放

- 最小回放包：schema/content 版本、种子、初始状态哈希、命令日志、可选检查点哈希。
- 每 100 tick 记录检查点哈希；不一致时报告第一个分叉 tick。
- 事件日志是诊断输出，不作为重新模拟输入。

### 存档

- 三个身体槽：`slot_1`～`slot_3`。
- 每槽保存当前文件与最近三份轮换备份；写入临时文件、校验后原子替换。
- 自动保存：每 300 秒真实游玩时间、阶段跃迁前后、完成实验和结局前。
- 不在危险结算的同 tick 中途保存；只保存完整 tick 后状态。
- 玩家可手动保存，但不能恢复无限历史；载入界面只提供当前与三份备份。
- 存档损坏时逐份验证备份并说明恢复来源，不静默新建空档。

### `SaveEnvelope`

`schema_version`、`content_version`、`build_version`、`slot_id`、UTC 保存时间、校验和、压缩前大小、快照、快照 tick 后命令、已验证本地成就 ID、设置引用版本。

版本策略：

- 同 schema 新增可选字段：读取默认值并在下次保存升级。
- schema 语义变更：提供显式迁移函数与夹具测试。
- 内容 ID 缺失：拒绝载入并列出缺失 ID，不替换成别的器官。
- 原型存档不承诺迁移到正式版；UI 和发布说明必须明确。

## 本地化

- 默认 `zh_CN`；所有玩家文本用 `LOC_DOMAIN_ENTITY_FIELD` 风格稳定键。
- 内容定义只存键，不存中文作为规则 ID。
- 数字、键位、器官名通过格式化参数注入，禁止拼接中文语序。
- 首版不要求英文翻译，但 CI/测试应能检测缺失键和图片中的文字。

## 成就与 Steam 适配

定义接口 `AchievementBackend`：

- `initialize()`
- `is_available()`
- `unlock(local_id)`
- `query_unlocked()`
- `flush_pending()`

实现至少有 `LocalAchievementBackend`；Steamworks 适配只在垂直切片完成后加入。游戏规则只发布客观事实，由 `AchievementService` 对照 [`03_CONTENT_CAMPAIGN.md`](03_CONTENT_CAMPAIGN.md) 的 15 项定义解锁。

- 离线时本地解锁并加入待同步集合。
- 平台返回失败不影响游戏或存档。
- Steam ID 映射保存在独立平台配置，不进入核心内容定义。
- 测试与开发构建可重置本地成就；发布构建不提供删除平台成就按钮。

## 性能与聚合

- 胃袋/身体阶段最多显示 64 个独立食物块；同一位置、定义、处理状态相同的超额块合并为批次计数。
- 远尺度只模拟区域批次与流量桶，不创建成千实体。
- 表现层可把一个聚合批次画成多个非权威粒子，但点击和事件都指向同一批次 ID。
- 目标：1080p 常规硬件 60 FPS；模拟 4× 时每帧预算仍不丢 tick，只降低表现采样。

## 无头测试基线

- 纯模拟运行 1,000、6,000、36,000 tick，无场景树依赖。
- 同种子/命令三次运行状态哈希一致。
- 30/60/144 FPS、音频开关、粒子开关不改变哈希。
- 从中途快照继续与 tick 0 全回放一致。
- 存档当前文件损坏时能恢复最近有效备份。
- 所有稳定 ID 在内容注册表中唯一，所有本地化键存在。
