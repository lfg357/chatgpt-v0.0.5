# 《宇宙胃袋》UX、美术与音频规范

## 体验目标

主画面必须先解释系统，才负责营造怪诞可爱。玩家在不打开详细数值面板时，应能指出：食物往哪走、哪里堵、哪里热、毒从哪来、哪个器官正在处理、下一步为何失败。

## 显示与布局

- 基准 1920×1080；可用范围 1280×720～2560×1440。
- 中央身体画布占基准宽度 68%；左侧为器官托盘/蓝图；右侧为检查器与事件因果；顶部显示四个全局概览；底部为时间控制、食物队列和命令状态。
- 画布可平移、缩放 50%～200%；缩放不改变模拟或吸附半径的逻辑值。
- 1280×720 时左右栏改为互斥抽屉，画布不得小于屏幕面积 60%。
- 2560×1440 只增加留白和画布，不放更多强制信息。

## 鼠标键盘合同

| 动作 | 鼠标 | 默认键盘 |
|---|---|---|
| 选择/检查 | 左键 | — |
| 拖放器官 | 左键拖动 | — |
| 连管 | 从输出端口拖到输入端口 | `C` 进入连接模式，方向键/鼠标确认 |
| 断管/拆除 | 选中后工具按钮 | `Delete`，二次确认有负载对象 |
| 挤压 | 在器官上向输出方向拖动 | — |
| 暂停/继续 | 时间按钮 | `Space` |
| 单步 1 tick | 时间按钮 | `.` |
| 速度 | 时间按钮 | `1`/`2`/`3` 对应 1×/2×/4× |
| 撤销/重做 | 编辑按钮 | `Ctrl+Z` / `Ctrl+Y` |
| 流量/热/毒视图 | 顶部视图按钮 | `F1`/`F2`/`F3` |
| 聚焦失败原因 | 事件卡 | `F` |
| 暂停菜单 | — | `Esc` |

不在首发承诺手柄。所有按键文本必须来自本地化键，不把字符画进图片。

## 自由管线编辑反馈

- 合法连接：端口亮起、显示方向箭头、运输 tick 和容量预览。
- 非法连接：显示具体原因，如“输入端已占用”或“该端口拒绝 living 标签”，禁止只有红色闪烁。
- 连接确认前显示 0～2 个自动控制点；玩家可拖动，双击重置为自动路径。
- 软管交叉用不同相位的蠕动纹理区分，不使用桥梁/碰撞规则。
- 有负载软管断开时显示将返回的批次数和反流落点。
- 运行中拖动结构时自动暂停并显示“结构编辑已暂停身体”。

## 状态的三重编码

| 状态 | 颜色 | 形状/纹理 | 动态 |
|---|---|---|---|
| 负载 | 器官内部填充加深 | 轮廓膨胀、管径占用段 | 搏动变慢，堵塞时停顿回弹 |
| 热量 | 琥珀→橙红 | 器官边缘短辐线 | 热浪频率增加 |
| 毒素 | 青绿→紫青 | 斑点/分枝纹 | 纹理缓慢逆向游动 |
| 营养 | 暖金 | 吸收膜上的点状亮片 | 沿供养路径向外扩散 |
| 瘢痕 | 灰紫 | 折痕或硬结轮廓 | 不搏动；钙化后出现固定节拍 |

颜色不得同时承担食物种类与危险状态。色觉模式保留纹理、轮廓与运动编码。

## 诊断界面

- 点击器官显示最近三次输入、处理、输出或拒绝事件。
- 每条事件用“对象 → 规则 → 后果”格式，如“硬壳核 → 下游容量已满 → 留在磨碎囊，负载 +4”。
- `F` 聚焦最近失败并暂停；画布高亮完整直接因果链，不追溯无关历史。
- 时间带显示最近 100 tick 的食物到达、处理、堵塞、热毒峰和瘢痕。
- 数字面板是精确诊断工具，不可成为理解主画面的前提。

## 辅助功能

- 单一模拟难度，不提供资源倍率难度。
- 可选：自动暂停首次堵塞、首次过热和新标签到达；默认开启。
- 可选：软管方向持续箭头、状态高对比纹理、减少搏动、减少闪光、界面缩放 80%～140%。
- 速度可锁为 1×；单步始终可用。
- 所有提示可重看；教程不以倒计时惩罚。
- 不使用只有颜色、声音或快速反应才能完成的目标。

## 视觉风格

- 语气：怪诞可爱逐步走向生态与宇宙壮丽，避免血腥写实。
- 画面：低分辨率像素主体配程序化软管、遮罩与粒子；深梅色轮廓、珊瑚肉色、琥珀营养、青紫毒素。
- 视角：统一 3/4 侧剖面；器官接口必须在固定锚点。
- 身体有柔软重量，但不用逐像素物理或布娃娃。
- 背景比可交互对象低 30% 以上明度/饱和对比，禁止抢占状态颜色。

## 资产职责与数量级

### AIGC 位图

- 六基础器官，每种基础外壳 + 侧级覆盖件：约 12～15 张。
- 六尺度器官候选：通过阶段门后各 1～2 张，共 6～12 张。
- 约 24 个食物显示对象：以 12 个基础轮廓 + 调色/覆盖件组合，避免 24 张完全独立风格。
- 五阶段身体轮廓/背景：每阶段 1 主景 + 1 过渡层，共约 10 张。
- 瘢痕、结构芽、观察日志插图和两张结局图：约 12～18 张。
- 首发总量目标：45～70 个独立位图或模块，不含 UI 图标。

### 程序化表现

软管曲线、方向箭头、食物沿线移动、器官膨胀、蠕动、热毒遮罩、营养光点、状态粒子、镜头缩放与流量聚合全部程序化。禁止让 AIGC 图片烘焙发光、文字、软管或状态颜色。

### UI

使用 Godot 原生控件与 9-slice 面板；图标优先几何 SVG/代码绘制。UI 字体、状态数字和本地化文本不得进入生成图片。

## AIGC 一致性 Prompt

### 器官表

```text
Create one pixel-art sprite sheet for a 2D Godot strategy game named Cosmic Stomach.
Six fictional digestive-machine organs: intake valve, grinder sac, flora sac, absorption membrane, rumination valve, waste bud.
Whimsical cosmic biology, playful and non-gory. Dark plum 2-pixel outlines, warm coral flesh, amber nutrient details. Cyan and magenta are forbidden except in separate runtime status effects.
Use one consistent 3/4 side cutaway view and one top-left light source.
Grid 3 columns by 2 rows; each cell exactly 64x64 pixels with 8-pixel internal padding; transparent background.
Every organ has connection ports centered on the exact left and right cell edges at y=32; the rumination valve additionally has a second output at the exact bottom edge at x=32. Ports have identical 8-pixel diameter.
No text, labels, tubes, glow, gradients, antialiasing, cast shadows or extra objects. Keep scale, outline, palette and anatomy consistent across all cells. Readable at native size.
```

### 食物模块表

```text
Create one pixel-art modular sprite sheet for strange edible and inedible objects in the same Cosmic Stomach style bible.
Twelve base silhouettes arranged in a 4x3 grid, each 32x32 pixels: soft fruit mass, hard seed, button, fabric bundle, metal fragment, toy block, living spore clump, machine fragment, masonry chunk, river silt clump, asteroid fragment, radiant relic.
Dark plum 1-pixel outline, neutral material colors only. State colors and toxic effects will be added by game code.
Transparent background, exact centered anchors, no text, no glow, no gradients, no tubes, no organs, no scene and no antialiasing.
```

### 背景阶段表

```text
Create five coordinated pixel-art background plates showing the same fictional organism across scale: tiny stomach chamber, whole body cutaway, body as habitat, geographic organism, celestial organism.
16:9 composition, no UI, no text, no interactive organs or food objects, no baked status colors. Muted plum, dusty rose and deep navy palette with low contrast in the central play area. Whimsical-to-majestic progression, never realistic gore.
Maintain the same visual motifs and light direction across all five panels. These are backgrounds; reserve clarity and contrast for runtime gameplay sprites.
```

## 生成测试门

- 同一 Prompt 连续三次生成，端口位置、像素密度和主体比例都能落入模板误差 ±1 像素。
- 实际 64×64 尺寸只看轮廓能区分六器官。
- 去饱和后状态仍靠纹理和运动可分。
- 若资产必须手绘重做接口或逐帧动画才可用，则生成测试失败：先改为模块拆件或程序化表现，不扩大人工美术范围。

## 音频方案

- 原型：仅使用简短占位声音，食物进入、处理、堵塞、吸收、形成瘢痕各一类；可完全关闭。
- 正式：6～10 个器官短音色、8 个材质撞击、4 个危险层、5 个阶段环境层；使用原创/明确授权来源。
- 音频由 `SimulationEvent` 单向驱动；声音播放完成不能触发结算。
- 音高与滤波可随负载、热毒变化，但同类事件保持可识别轮廓。
- 禁止外部歌曲、节奏判定、生成模型来源不明的样本和用音量差异作为唯一警告。
