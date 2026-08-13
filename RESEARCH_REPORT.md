# 《宇宙胃袋》专项研究报告

> 状态：设计证据档案。本文只提炼抽象原则，不定义《宇宙胃袋》的实现规则。权威规格入口为 [`cosmic_stomach_design/00_INDEX.md`](cosmic_stomach_design/00_INDEX.md)。检索与核验截至 2026-08-13。

## 研究问题

去掉正式美术、剧情和长期解锁后，一个有限、会受伤且可重构的消化拓扑，能否持续提出没有固定答案的自动化决策？

研究关注：持续选择、自动化后的参与、增长可视性、固定最优解、后期疲劳、玩家/开发者反馈，以及哪些内容必须避免复刻。

## 参考矩阵

| 参考 | 有效的抽象原则 | 主要反证/疲劳 | 本项目使用边界 |
|---|---|---|---|
| [Universal Paperclips 开发者访谈](https://www.ycombinator.com/blog/frank-lantz-director-of-nyus-game-center-and-creator-of-universal-paperclips/) | 自动化后改变玩家负责的尺度；同一目标可被新语境重新解释 | 纯数字阶段可能变成等待 | 只借职责跃迁，不借纸夹、价格、投资或末日叙事 |
| [A Dark Room 开发访谈](https://www.gamedeveloper.com/design/-i-a-dark-room-i-s-unique-journey-from-the-web-to-ios) | 每次只暴露少量新操作，界面展开本身成为奖励 | 重复采集会磨损惊喜 | 只借渐进暴露，不借文本生存流程和叙事节点 |
| [The Gnorp Apologue 官方站](https://gnorp.dev/) | 产出、堆积、回收和瓶颈直接存在于画面中 | 只追倍率时会趋向算表 | 只借可见闭环，不借砸石、单位和升级树 |
| [Opus Magnum 商店页](https://store.steampowered.com/app/558990/Opus_Magnum/) | 先让粗解运行，再以多个冲突指标诱发自愿优化；运行过程本身可观看 | 长周期查错和后期重复易疲劳 | 只借多指标和机器舞蹈，不借机械臂、六角网格、配方和直方图组合 |
| [SpaceChem 开发复盘](https://www.gamedeveloper.com/design/spacechem-s-zach-barth-on-educational-games-tutorial-design) / [Demo](https://store.steampowered.com/app/92800/SpaceChem/) | 自动运行暴露冲突，玩家重写流程；透明因果支持开放解 | 开发者承认教程不足和难度陡峭会让大量玩家卡住 | 只借运行—诊断—重写，不借原子、反应器、指令轨道或数值 |
| [shapez.io 官方 GitHub](https://github.com/tobspr-games/shapez.io) | 实体物料可同时承担资源和 UI；物流变化可直接观看 | 后期容易变成更长输送带 | 只借物料即反馈；禁止无限地图、采矿、形状订单、传送带语法和代码复用 |
| [Freshly Frosted](https://store.steampowered.com/app/1070790/Freshly_Frosted/) | 可撤销、可运行观察、错误能在流动中显现 | 固定关卡答案不支撑长存档 | 只借安全试错；禁止甜点、固定谜题和同类输送带布局 |
| [Wobbledogs](https://store.steampowered.com/app/1424330/Wobbledogs/) | 摄入能以可见方式改变身体并产生可描述经历 | 复杂繁育、布娃娃和个体行为超出范围 | 只借摄入改变身体；禁止宠物繁育、性状遗传和具体解剖 |
| [Thrive 商店页](https://store.steampowered.com/app/1779200/Thrive/) / [GitHub](https://github.com/Revolutionary-Games/Thrive) | 部件同时有收益和代谢代价 | 科学模拟、生态 AI 和物种编辑范围巨大 | 只借部件有代价；禁止细胞编辑、进化树、其代码和资产 |
| [Wilmot's Warehouse 开发访谈](https://www.gamedeveloper.com/business/road-to-the-igf-richards-hogg-haggett-s-i-wilmot-s-warehouse-i-) | 玩家当前的组织方式会塑造未来问题，形成自发谜题 | 对象数量过高会把策略变成劳动 | 只借“当前组织留下未来后果”；禁止仓库、订单和记忆测验 |
| [Mini Metro 官方页](https://dinopoloclub.com/games/mini-metro/) / [开发访谈](https://www.gamedeveloper.com/audio/road-to-the-igf-dinosaur-polo-club-s-i-mini-metro-i-) | 需求增长使旧布局失效；关键问题一眼可读，少依赖子菜单 | 长局可能滑向精细救火和重复 | 只借可见拥堵与有限升级；禁止地铁线路、站点形状、城市地图和 UI |
| [Mini Motorways 设计复盘](https://www.gamedeveloper.com/design/turning-road-noise-into-music-mini-motorways) | 受控生成负责出题；确定性回放帮助诊断；随机与设计需共同调度 | 实体过多会让视听和模拟耦合失控 | 只借受控输入和回放；禁止道路、配色配送结构和音色 |

## GitHub 与许可证结论

### `tobspr-games/shapez.io`

- 用途：设计研究，观察物料可视化与数据驱动内容。
- 许可证：截至 2026-08-13，仓库声明为 [GPL-3.0](https://github.com/tobspr-games/shapez.io)。该强 copyleft 代码不进入本项目；资产授权需逐项另查，本项目也不复制资产、关卡、界面或数据。
- 结论：不引入。

### `Revolutionary-Games/Thrive`

- 用途：设计研究，观察代谢部件与科学模拟范围风险。
- 许可证：截至 2026-08-13，仓库主许可证为 [GPLv3 或更高版本，并带独立动态模组例外](https://raw.githubusercontent.com/Revolutionary-Games/Thrive/master/LICENSE.txt)；仓库还列出多种第三方依赖许可。其代码、接口、数据和资产均不进入本项目。
- 结论：不引入。

首轮原型不需要第三方游戏框架或设计代码。Godot 4.7 自身足以实现确定性图模拟、曲线显示和无头测试。只有出现明确通用技术缺口时，才依照根目录 [`03_GITHUB_RESEARCH.md`](03_GITHUB_RESEARCH.md) 重新检索，最多引入一个隔离组件。

## 已验证的抽象结论

- 自动化后必须把注意力推向新尺度的问题，而非结束玩法。
- 可见流动和过程动画能让优化结果本身成为奖励。
- 开放解需要互相冲突的指标和低成本诊断；只有单产量就会产生固定最优。
- 当前布局塑造未来问题，比不断随机惩罚更容易产生可描述经历。
- 大量个体应聚合计算；视觉代理不应反向要求逐个模拟。
- 确定性回放既支持设计比较，也降低跨 Codex 对话的回归风险。

## 仍待原型验证

- 自由软管在单屏内是否比规则网格更有身体感，同时仍能一眼定位瓶颈。
- 挤压是否感觉像推动一具身体，而不是拖动物流物件。
- 瘢痕的隔热、锚定和钙化用途是否足以让失败产生新构筑。
- 四种标签食物能否让两种以上结构成立，而不需要添加更多资源。
- 输入变化能否自然触发拆改，而不是靠任务文本命令玩家重构。

验证方法与停止条件见 [`cosmic_stomach_design/06_PRODUCTION_QA.md`](cosmic_stomach_design/06_PRODUCTION_QA.md)。

## 必须避免的具体内容

- 任何参考作品的专有名称、角色、世界观、数值、关卡、界面布局、视觉风格、声库和代码结构。
- 无限资源点、传送带总线、固定配方订单、机械臂时序、形状加工、地铁式站点需求。
- 宠物育种、基因组合、细胞编辑、科学代谢树、逐个生态 AI、布娃娃或逐像素流体。
- 用多款参考作品的标志性组件直接拼装后换成器官题材。

本项目的原创核心必须保持为：有限、会受伤且保留历史的身体拓扑；食物与副作用永久改变结构；结局由玩家用同一系统完成停止或继续。
