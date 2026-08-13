# 《宇宙胃袋》设计包入口

## 当前状态

- 产品方向：已选择并冻结。
- 当前生产阶段：10 分钟几何核心乐趣原型之前。
- 本设计包：可直接指导原型、垂直切片与完整版生产。
- 尚未授权：正式美术生产、后期内容实现、Steamworks 接入。
- 引擎基线：Godot 4.7 stable，Windows PC，Steam 优先。

## 一句话产品定义

在一只会被食物永久改变的宇宙生物体内自由连接器官，让堵塞、热、毒与残渣从事故变成新的身体结构；最终亲手决定它继续吞噬，还是停止进食并成为共生世界。

## 文档权威顺序

发生冲突时按下列顺序处理；低序号覆盖高序号：

1. 本文件的冻结合同与稳定 ID 注册表。
2. [`02_SYSTEMS_SPEC.md`](02_SYSTEMS_SPEC.md)：模拟与系统规则唯一权威。
3. [`05_TECHNICAL_ARCHITECTURE.md`](05_TECHNICAL_ARCHITECTURE.md)：数据、存档与工程接口唯一权威。
4. [`01_GAME_DESIGN.md`](01_GAME_DESIGN.md)：产品体验、主循环、结局和原创性。
5. [`03_CONTENT_CAMPAIGN.md`](03_CONTENT_CAMPAIGN.md)：阶段、候选内容和节奏。
6. [`04_UX_ART_AUDIO.md`](04_UX_ART_AUDIO.md)：输入、UI、反馈和资产规范。
7. [`06_PRODUCTION_QA.md`](06_PRODUCTION_QA.md)：生产顺序、测试和验收门。
8. 根目录 [`RESEARCH_REPORT.md`](../RESEARCH_REPORT.md)：参考证据，不定义本游戏规则。
9. 根目录 [`CONCEPT_PROPOSALS.md`](../CONCEPT_PROPOSALS.md)：已归档，不再定义规则。

只允许在权威文档修改对应规则。其他文档用相对链接引用，不复制一份可独立演化的版本。

## 冻结合同

- 受众是策略型增量玩家；主线 6～8 小时，有明确结局。
- PC 单机买断、Steam 优先、简体中文首发、鼠标键盘优先。
- 同一具身体连续经历五阶段，无传统 Game Over。
- 自由摆放器官、固定接口吸附、可编辑软管；曲线不参与物理碰撞。
- 模拟是固定 10 Hz、整数 tick、确定性命令驱动。
- 核心状态只有营养、负载、热量、毒素；食物性质使用标签。
- 六个基础器官贯穿全局；长期只增加六个尺度器官。
- 拆改返还大部分营养但留下瘢痕；坏状态必须可转化为构筑方向。
- 最初用挤压教学，随后自动蠕动接管重复劳动。
- 新性状由食物发现并在“异物试吃”中验证，不使用普通科技树。
- 两种终局是继续吞噬，或完成停食工程并成为共生世界。

## 待验证而非待决定

这些项目已有默认方案，执行者不得自行扩大内容；测试失败时按 [`06_PRODUCTION_QA.md`](06_PRODUCTION_QA.md) 迭代：

- 自由管线能否保持一眼可读。
- 食物流动本身是否值得连续观看。
- 第 3、6 分钟输入变化能否自然迫使拆改。
- 三条构筑能否避免固定最优解。
- 瘢痕是否真能改变拓扑，而不是另一条惩罚数值。
- 首轮初始数值能否产生 8～12 分钟完整循环。
- 长期六个尺度器官是否都能改变玩家职责；未过阶段门的内容不得实现。

## 稳定 ID 注册表

### 阶段

`stage_gut`、`stage_body`、`stage_habitat`、`stage_geographic`、`stage_celestial`

### 基础器官

`organ_intake`、`organ_grinder`、`organ_flora`、`organ_absorber`、`organ_rumination`、`organ_waste_bud`

### 首轮侧级

`sidegrade_grinder_flywheel`、`sidegrade_flora_cold_culture`、`sidegrade_flora_toxic_symbiont`

### 首轮食物与实验

`food_soft_clean`、`food_hard_clean`、`food_soft_toxic`、`food_hard_toxic`

`experiment_grinder_flywheel`、`experiment_flora_cold_culture`、`experiment_flora_toxic_symbiont`

### 尺度器官候选

`organ_distributor_heart`、`organ_selective_liver`、`organ_foraging_limb`、`organ_ecology_cradle`、`organ_landform_gizzard`、`organ_orbital_maw`

### 核心状态与食物标签

`resource_nutrient`、`state_load`、`state_heat`、`state_toxin`

`tag_soft`、`tag_hard`、`tag_fermentable`、`tag_inert`、`tag_clean`、`tag_toxic`、`tag_metallic`、`tag_living`、`tag_radiant`

### 结局与构筑

`ending_devour`、`ending_symbiosis`

`build_throughput`、`build_rumination`、`build_toxic_symbiosis`

### 首发成就

`ach_first_squeeze`、`ach_body_remembers`、`ach_rebuild_not_expand`、`ach_throughput_stable`、`ach_rumination_stable`、`ach_toxic_stable`、`ach_change_of_diet`、`ach_scar_architecture`、`ach_first_experiment`、`ach_failed_well`、`ach_living_outside`、`ach_landform_from_blockage`、`ach_oldest_scar`、`ach_ending_devour`、`ach_ending_symbiosis`

## 变更纪律

- 设计变更必须写明：被反证的假设、固定种子、观察证据、变更内容、回归测试。
- 不以新增资源、器官、剧情或 UI 面板解决核心循环问题。
- 不把显示名当存档 ID；稳定 ID 一经进入存档不可重命名。
- 不从参考项目复制名称、数值、布局、素材、代码或机制组合。
- 每一生产轮只验证一个可观察假设，并按 [`06_PRODUCTION_QA.md`](06_PRODUCTION_QA.md) 交付证据。
