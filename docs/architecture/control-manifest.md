# Control Manifest

> **Engine**: Godot 4.7.2
> **Last Updated**: 2026-12-17
> **Manifest Version**: 2026-12-17
> **ADRs Covered**: ADR-0001, ADR-0002, ADR-0003, ADR-0004, ADR-0005
> **Status**: Active — regenerate with `/create-control-manifest update` when ADRs change

这五份 ADR 仍是 Proposed。本清单按主人授权从 Proposed 提取，接受前实现可以照着做，但还不是已锁定的 Accepted 规则。TD-MANIFEST skipped — Solo mode。

原因见各 ADR。这里只写要做什么、不要做什么。

---

## Foundation Layer Rules

*Applies to: scene management, event architecture, save/load, engine start-up*

### Required Patterns

- **启动时加载并校验 `data/config.json`，失败即中止。成功后配置只读，`R` 不重新读盘。** — source: ADR-0002
- **玩法对象用 `RefCounted`，由 `Main` 持有引用。每个可变数字只有一个写入类。** — source: ADR-0002
- **只替换 `Main` 下的地图子节点。`MapRouter` 放在 `Main` 下面。** — source: ADR-0003
- **可种地锚点长度与 `cols * rows` 都必须是 15，否则启动失败。** — source: ADR-0003
- **地图瓦片用 `TileMapLayer`。** — source: ADR-0003
- **下雨和热销只用 `Calendar` 上的一枚 `RandomNumberGenerator`。先抽雨，再抽热销。** — source: ADR-0005
- **默认配置不写 `random.seed`。测试要复现时传入非负种子。** — source: ADR-0005

### Forbidden Approaches

- **Never 增加玩法 Autoload（含 `GameState`、`/root/MapRouter`）** — 状态会失去写入者，或切图必须把全部数字塞进单例 — source: ADR-0002, ADR-0003
- **Never 对主场景调用 `change_scene_to_file`** — 会卸掉 `Main` 上的玩法对象 — source: ADR-0003
- **Never 用全局 `randf` / `randi` 决定雨或热销** — 日程 GDD 要求独立发生器 — source: ADR-0005
- **Never 把默认对局锁成同一个种子** — 复现只留给显式种子 — source: ADR-0005
- **Never 按西田、东田的格子数增加可种地** — 底图只摆放固定的 15 块 — source: ADR-0003
- **Never 把带 `TileMap` 的示例场景带进主工程** — `TileMap` 自 4.3 起由 `TileMapLayer` 替代 — source: ADR-0003, `deprecated-apis.md`

### Performance Guardrails

- **启动读配置一次。** 不在每帧解析 JSON — source: ADR-0002
- **切图不在每帧加载场景。** 同时只挂一张地图 — source: ADR-0003

---

## Core Layer Rules

*Applies to: core gameplay loop, main player systems, physics, collision*

### Required Patterns

- **`try_end_day(position)` 先做院内守卫，通过后才调用 `settle_overnight()`。** — source: ADR-0001
- **`settle_overnight()` 按 7 步调用：翻天回满、生长休耕、晚饭安居、变质、回涨、天气赶集、胜负。步骤 3 失败则 return。** — source: ADR-0001
- **耗体力动作在 `try_spend` 之前确认钱、容量和原料。任一不足则体力、钱、物品、地块都不变。** — source: ADR-0002
- **输入只从 `Main._unhandled_input` 进入。`PanelMode` 为 `NONE`、`YARD`、`MARKET`、`TRANSITIONING`、`GAME_OVER`、`ENDING`。** — source: ADR-0004
- **只有 `NONE` 在 `_physics_process` 里写 `CharacterBody2D` 速度。对角线先归一化。** — source: ADR-0004
- **用 `event is InputEventKey` 识别键盘，并丢掉 `echo`。** — source: ADR-0004
- **`hint_text` 和 `E` 使用同一个优先级：市场、堆山、院子、水井、最近地块。** — source: ADR-0004

### Forbidden Approaches

- **Never 用信号连接顺序实现过夜 7 步** — 顺序和提前终止无法靠未核验的 `connect` 次序保证 — source: ADR-0001
- **Never 在 `settle_overnight` 里 `await`** — 结算必须在当帧结束 — source: ADR-0001
- **Never 在付清房价时调用结局检查** — 胜利只在过夜步骤 7 — source: ADR-0001
- **Never 让各地图或面板各自处理 `E` / `T` / `R`** — 会做出两套优先级 — source: ADR-0004
- **Never 每帧改 `RigidBody` 的位置来走路** — 行走用 `CharacterBody2D` 的物理帧 — source: ADR-0004
- **Never 用 `event.device == 0` 判断键盘或鼠标** — 4.7 起该设备号不再表示键鼠 — source: ADR-0004, `modules/input.md`

### Performance Guardrails

- **过夜结算**: 必须在调用它的那一帧返回 — source: ADR-0001
- **帧预算**: 16.6 ms（60 fps）— source: `technical-preferences.md` `performance` 段（`project.yaml` 无 `performance.*`）

---

## Feature Layer Rules

*Applies to: secondary mechanics, AI systems, secondary features*

### Required Patterns

- **地块数组长度固定 15。肥力、休耕、收获原子拒绝都在农耕模块内完成。** — source: ADR-0002, ADR-0003
- **市场只读热销列表。回涨在抽新一天天气之前。失败之夜不回涨。** — source: ADR-0001, ADR-0005
- **加工品单价写在批次上。卖出不加作物的 `ratio_milli`。** — source: ADR-0002
- **加工只绑定院内面板的 `P`。修房只绑定院内面板的 `U`。** — source: ADR-0004
- **晚饭只扣米缸。卖菜只扣背篓。安居、金钱、房屋只由 `Household` 写入。** — source: ADR-0002

### Forbidden Approaches

- **Never 晚饭自动吃背篓** — 米缸与背篓是两个容器 — source: ADR-0002
- **Never 出售米缸里的物品** — 卖菜只读背篓 — source: ADR-0002
- **Never 在腌菜缸上按 `E` 加工** — 缸是地标 — source: ADR-0004
- **Never 让市场自己抽取热销** — 抽签只在 `Calendar.roll_new_day` — source: ADR-0005

### Performance Guardrails

- 无单独预算。15 块地与 11 种价格的一次结算沿用 Core 的当帧返回 — source: ADR-0001

---

## Presentation Layer Rules

*Applies to: rendering, audio, UI, VFX, shaders, animations*

### Required Patterns

- **HUD 只读。作物一笔总价调用 `quote_sale`，不用单价乘份数。** — source: ADR-0002
- **HUD 跟随 `PanelMode`。失败画「一家挨饿散伙」，胜利画「安居乐业」，都只提示 `R`。** — source: ADR-0004
- **雨丝加粗。** `CanvasItem` 线条不再带抗锯齿羽化 — source: `docs/engine-reference/godot/modules/rendering.md`

### Forbidden Approaches

- **Never 在 HUD 里写第二套价格或安居公式** — 显示与实扣会分叉 — source: ADR-0002
- **Never 由 HUD 修改 `PanelMode`** — 模式只由输入分发器写 — source: ADR-0004

### Performance Guardrails

- **Draw calls**: ≤ 300 — source: `technical-preferences.md`
- **Memory ceiling**: ≤ 512 MB — source: `technical-preferences.md`

---

## Global Rules (All Layers)

### Naming Conventions

| Element | Convention | Example | Source |
|---|---|---|---|
| Classes | PascalCase | `DayCycle` | `naming.classes` in project.yaml |
| Variables | snake_case | `plot_count` | `naming.variables` in project.yaml |
| Signals/Events | past tense | `day_ended` | `naming.signals` in project.yaml |
| Files | snake_case | `day_cycle.gd` | `naming.files` in project.yaml |
| Constants | SCREAMING_SNAKE | `ACTION_PLANT` | `naming.constants` in project.yaml |

信号命名沿用项目约定。过夜顺序本身不使用信号（ADR-0001）。

### Performance Budgets

| Target | Value | Source |
|---|---|---|
| Framerate | 60 fps | `technical-preferences.md`（`project.yaml` 无此键） |
| Frame budget | 16.6 ms | `technical-preferences.md` |
| Draw calls | ≤ 300 | `technical-preferences.md` |
| Memory ceiling | ≤ 512 MB | `technical-preferences.md` |

### Approved Libraries / Addons

- 无。`technical-preferences.md` 的 Allowed Libraries 仍是空的。

### Forbidden APIs (Godot 4.7.2)

这些条目适用于本 2D 项目：

- `yield()` — 改用 `await`；过夜路径连 `await` 也不用 — source: `deprecated-apis.md`，ADR-0001
- 字符串 `connect("signal", obj, "method")` — 改用 Callable — source: `deprecated-apis.md`
- `instance()` / `PackedScene.instance()` — 改用 `instantiate()` — source: `deprecated-apis.md`
- `TileMap` — 改用 `TileMapLayer` — source: `deprecated-apis.md`
- `event.device == 0` 识别键鼠 — 改用事件类型，或 `DEVICE_ID_MOUSE` / `DEVICE_ID_KEYBOARD` — source: `deprecated-apis.md`，`modules/input.md`
- 在 `_process` 里用 `$NodePath` — 改用 `@onready` 缓存 — source: `deprecated-apis.md`
- 从编辑器 Asset Library 页装插件 — 4.7 起该页改为 Asset Store；本项目当前无已批准插件 — source: `deprecated-apis.md`

未写入本清单：`GodotPhysics3D → Jolt` 只针对 3D。本项目物理是 Godot Physics 2D。

### Cross-Cutting Constraints

- **已批准 GDD 与现行 `farm_world.gd` 不一致时，以实现 GDD 的 7 步、逐份压价、肥力和变质为准。** — source: ADR-0001 Migration Plan
- **core / scripting 没有模块文档的 API（JSON 解析、RNG 签名、场景释放、信号顺序）标未核验，实现前对照引擎，不要凭记忆加参数。** — source: ADR-0001、ADR-0003、ADR-0005 的 Verification Required

---

Verdict: COMPLETE — control manifest written
