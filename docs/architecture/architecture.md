# 堆山村 — Master Architecture

## Document Status

- Version: 1
- Last Updated: 2026-12-17
- Engine: Godot 4.7.2（`project.yaml`；`VERSION.md` 记引擎线为 4.7）
- Workflow: minimal
- docs.density: terse
- GDDs Covered: crop-item-data, world-map, calendar-weather, movement-interaction, stamina-day-cycle, farming-soil, basket-inventory, rice-jar-wellbeing, market-pricing, food-processing, homestead-progression, hud-feedback
- ADRs Referenced: ADR-0001, ADR-0002, ADR-0003, ADR-0004, ADR-0005（均为 Proposed）
- TD-ARCHITECTURE: 2026-12-17 — skipped — solo mode
- LP-FEASIBILITY: 2026-12-17 — skipped — solo mode
- Engine validation: NOT ASSESSED — 本轮不派子代理；`docs/engine-reference/godot/modules/` 无 core、scripting 文档。涉及这两块的结论标「未核验」。

## Engine Knowledge Gap Summary

Engine: Godot 4.7.2。LLM 知识覆盖大约到 2025-05（约 4.3）。4.5 / 4.6 / 4.7 为 HIGH RISK。

已读：`VERSION.md`、`breaking-changes.md`、`deprecated-apis.md`、`current-best-practices.md`，以及 modules 里的 `input.md`、`ui.md`、`rendering.md`、`physics.md`。

已核对、本架构会用到的事实：

- 输入：用事件类型区分键鼠，禁止 `event.device == 0`（4.7 起鼠标/键盘设备号不再是 0）。
- 2D 物理：仍是 Godot Physics 2D。Jolt 只换了 3D 默认引擎，本项目不走 3D。
- 绘制：`CanvasItem` 线条不再带抗锯齿羽化，雨丝要比旧观感加粗。
- 地图原型已用 `TileMapLayer`，不要退回 `TileMap`。

未核验（无 core / scripting 模块文档，不把训练记忆写成引擎事实）：

- `FileAccess`、`JSON.parse_string`、`PackedScene.instantiate`、`Node` 子节点替换、`change_scene_to_file` 的释放范围。
- `Signal` 的调用顺序是否稳定。
- `RandomNumberGenerator.seed` / `randomize` 的签名。
- `CharacterBody2D` 与 `_physics_process` 的方法签名（physics 模块只写明 2D 引擎未换，没有逐条 API）。

因此过夜顺序不押在信号连接顺序上，切图也不押在「换根场景还会留下 Main」上。见 ADR-0001、ADR-0003。

## System Layer Map

Platform 层是 Godot 4.7.2 与操作系统，不写项目系统，也不单独立项。

```
PRESENTATION   HUD 与可读性反馈
FEATURE        农耕与地力 · 市场与动态定价 · 余粮加工 · 家园升级与胜负
CORE           体力与过夜结算 · 背篓与库存变质 · 移动与互动 · 米缸与安居度
FOUNDATION     作物与物品数据表 · 世界地图与场景切换 · 日程与天气
PLATFORM       Godot 4.7.2 / OS
```

层与 `design/gdd/systems-index.md` 的 Dependency Map 一致。Core / Foundation 里碰到 HIGH RISK 的，是输入（已有 input 模块文档）和场景、脚本、随机（core / scripting 缺失，未核验）。

| 系统 | 层 | 独占 |
|---|---|---|
| 作物与物品数据表 | Foundation | 启动后不可变的物品表 |
| 世界地图与场景切换 | Foundation | 当前地图子场景、Marker、Portal、切图锁 |
| 日程与天气 | Foundation | `day`、晴雨、赶集标记、热销索引、随机发生器 |
| 体力与过夜结算 | Core | 体力池；过夜 7 步的调用权 |
| 背篓与库存变质 | Core | 背篓份数与新鲜/变蔫 |
| 移动与互动 | Core | `PanelMode` 与按键分发 |
| 米缸与安居度 | Core | 米缸库存；安居数字的写入入口在 `Household` |
| 农耕与地力 | Feature | 15 块地的作物与肥力 |
| 市场与动态定价 | Feature | 每种作物的 `ratio_milli` 与本周期卖出计数 |
| 余粮加工 | Feature | 加工动作；加工品批次上的写死单价 |
| 家园升级与胜负 | Feature | 钱、人口、房屋阶段、失败/结局标志、安居数值 |
| HUD | Presentation | 不持有玩法数字，只读上游 |

## Module Ownership

玩法对象用 `RefCounted`，不把每块地、每种价格做成节点。`Main` 是唯一持久根，启动时创建这些对象并保存引用。不新增 Autoload。

| 模块 | 文件（目标） | Owns | Exposes | Consumes |
|---|---|---|---|---|
| 配置 | `src/config/game_config.gd`、`src/world/crop_type.gd` | 启动后只读的配置与物品表 | `load_default()`、按 `id` / 索引查询 | `data/config.json` |
| 体力 | `src/day/day_budget.gd` | `stamina` | `can_afford` / `try_spend` / `start_new_day` | 配置里的上限与 `action_costs` |
| 日程 | `src/day/calendar.gd`（新） | `day`、晴雨、赶集、热销、RNG | `advance_day`、`roll_new_day` | 配置里的天气与赶集参数；ADR-0005 |
| 过夜 | `src/day/day_cycle.gd`（新） | 7 步顺序、`daily_report`、结算中的重入锁 | `settle_overnight()` | 下面各模块的步骤方法 |
| 农耕 | `src/world/farm_field.gd`（从 `farm_world.gd` 拆出） | 长度 15 的地块数组 | 播种 / 浇水 / 收获 / 步骤 2 / 雨天打湿 | 物品表、体力、背篓剩余空位、`is_rainy` |
| 背篓 | `src/food/basket.gd`（新） | 背篓堆叠 | 放入、取出、步骤 4 变蔫、剩余空位 | 物品表的 `wilts` |
| 米缸 | `src/food/rice_jar.gd` | 缸内物品 | `consume_dinner` 返回缺口，不写安居 | 物品 `food` |
| 家庭 | `src/home/household.gd`（新） | 金钱、人口、安居、房屋阶段、`is_game_over`、`ending_shown` | `apply_dinner`、`try_upgrade`、`add_money` | 米缸的晚饭结果、配置里的房价与安居阈值 |
| 市场 | `src/market/market_stall.gd` | `ratio_milli`、`sold_this_cycle` | 逐份报价与卖出；步骤 5 回涨 | 物品基础价、日程的热销列表、背篓 |
| 加工 | `src/food/processing.gd`（新） | 无跨天状态；批次单价写在产物上 | `process(crop_id)` | 背篓、体力、物品基础价 |
| 地图 | `src/world/map_router.gd`（新，移植原型表） | 当前地图子节点、切换锁、落点缓存 | `transition_to` | 三张地图场景、玩家坐标 |
| 输入与 HUD | `src/main/main.gd`、`src/main/main.tscn` | `PanelMode`、短消息计时 | `_unhandled_input`、绘制 | 上面所有只读查询与动作入口 |

`src/world/farm_world.gd` 今天同时握着地块、背篓、金钱、安居、天数、随机和过夜。目标是把它拆成上表，而不是再包一层单例。`src/main/main.gd` 今天用 `_draw` 画一屏色块，并自己读 WASD。合拢像素底图之后，色块绘制退出玩法路径；行走改到地图里的 `CharacterBody2D._physics_process`，并且先问 `Main` 的 `PanelMode`。

引擎 API（风险）：

- 已对照 input / rendering / physics 文档：`_unhandled_input`、`InputEventKey`、`TileMapLayer`、`CanvasItem` 画线、Godot Physics 2D。
- 未核验：`FileAccess`、`JSON.parse_string`、`instantiate`、子节点替换、`RandomNumberGenerator`、`CharacterBody2D` 方法签名。

```
Main
 ├─ GameConfig（只读）
 ├─ DayBudget
 ├─ Calendar
 ├─ DayCycle ──调用── FarmField / Basket / RiceJar / Household / MarketStall / Processing
 ├─ MapRouter
 │    └─ 当前地图（farm | market | mountain）
 │         └─ Player（CharacterBody2D）
 └─ HUD 绘制（只读）
```

依赖方向保持 systems-index 的单向：日程不读农耕内部；过夜调度不读各系统私有字段，只调用该步的公开方法。

## Data Flow

数据入口、过夜、输入、切图都是同步调用，没有线程边界。本版不存档（Brief 的 Out of scope）。`R` 重开调用各模块的 `reset`，不重新读盘。

### 启动

1. `GameConfig.load_default()` 读 `res://data/config.json`。文件缺失、JSON 不是对象、或校验失败：报错并中止，不回退默认数值。
2. 按下面的 schema 收成一张物品表，再校验。
3. 用这一份配置构造各 `RefCounted`。`R` 之后复用同一份配置。
4. `reset` 到第 1 天（必晴、非赶集、体力满、15 块空地、肥力 3）。
5. 实例化农田家园地图，把玩家放到 `Spawn`。

现行文件还没有统一的 `kind` / `wilts`，山货散落在 `food` 与 `market` 下。GDD 允许启动时合并成统一只读表。合并规则：

- `crops` 里现有 11 条视为 `kind = crop`。
- `wilts` 缺省时，只有 `hong_taicai` 与 `suanmiao` 为 `true`，其余作物为 `false`。未知 `id` 又没有 `wilts`：校验失败。
- 若表内还没有 `id = wild_goods`，用 `market.wild_goods_price`（14）、`market.wild_goods_market_price`（18）、`food.wild_goods_food`（2）、`tier = 山货`、`days = 0`、`seed = 0`、`wilts = false`、`color = #6b8e4e` 合成一条。已有同 `id` 则不再合成。
- 加工品行可以缺席。缺席不自动生成。`crop-item-data.md` 的存储方式仍是 Open Question，留给 story-006。
- `day.action_costs.process` 与 `basket.capacity` 是目标 schema 的键。缺了就失败，加载器不得偷偷填 2 或 24。合拢数据时把这两键写进 `config.json`。

### 物品 schema 与校验

每条记录：

| 字段 | 规则 |
|---|---|
| `id` | 非空、全局唯一、snake_case |
| `name` | 非空 |
| `kind` | `crop`、`wild_goods`、`processed` 之一 |
| `tier` | `速生` `口粮` `均衡` `主粮` `高价` `山货` `加工` 之一 |
| `days` / `seed` | `crop` 时都 `≥ 1`；另外两种都为 `0` |
| `price` | `≥ 1` |
| `market_price` | 可选。山货赶集固定价；`0` 表示不使用。现行山货为 `18` |
| `food` | `≥ 1` |
| `wilts` | 布尔。变蔫只看它，不看 `tier` |
| `color` | `#RRGGBB` |

另外拒绝：`market.period_days ≤ 0`，`weather.rain_chance` 不在 `[0, 1]`，`world.plot.cols * rows ≠ 15`。查询未知 `id` 返回空并在开发态 `assert`，不退回第 0 条作物。运行中改磁盘上的 JSON 不热加载。

### 帧

`_unhandled_input` 按 `PanelMode` 分发按键。`NONE` 时玩家在 `_physics_process` 里用归一化方向移动。动作函数同步改自己的状态。HUD 在绘制时读取，不另存一份数字。

### 过夜

只有院内 `T`（`YARD` 面板会先关掉再进入）调用 `try_end_day(position)`。地点不对就拒绝。地点对才进入 `DayCycle.settle_overnight()`。同一帧内按 ADR-0001 的 7 步顺序调用。步骤 3 若安居归零，函数返回，步骤 4–7 不跑。`daily_report` 由这一函数拼好，HUD 只显示。

### 切图

玩家走进出口半径且没有切换锁时，`MapRouter` 把 `PanelMode` 设为 `TRANSITIONING`，下一空闲帧换掉 `Main` 下的地图子节点，按 GDD 的落点偏移摆放玩家，然后回到 `NONE`，并开始 `0.35 s` 冷却。天数、体力、背包、地块、金钱留在 `Main` 持有的对象里。

### 重开

任意 `PanelMode` 下 `R` 都 `reset`。配置对象不重建。

## API Boundaries

调用方只使用这些入口。步骤方法返回结构体或字符串，不改调用方的私有字段。

```gdscript
# 配置。失败即中止启动。
GameConfig.load_default() -> GameConfig
GameConfig.item(id: String) -> CropType   # 未知 id：空 + assert

# 体力。不够则 false，且不得已改动别的状态。
DayBudget.try_spend(action: StringName) -> bool

# 日程。热销与下雨只在这里掷。
Calendar.advance_day() -> int             # 返回关闭的那一天
Calendar.roll_new_day() -> DayRoll        # is_rainy, is_market_day, hot_crop_indices

# 过夜。try_end_day 做院内守卫；settle_overnight 重入时直接返回。
try_end_day(position: Vector2) -> String
DayCycle.settle_overnight() -> String     # daily_report

# 地块。15 块，索引 0..14。
FarmField.settle_growth() -> int          # 步骤 2，返回成熟块数
FarmField.apply_rain() -> void            # 只打湿未成熟的已种地
FarmField.plant_at(index, crop_index) -> String

# 背篓与米缸。
Basket.advance_spoilage() -> void         # 步骤 4
RiceJar.consume_dinner(need) -> Dictionary  # needed, fed, shortfall, remaining_food

# 安居与钱只有 Household 写。
Household.apply_dinner(closed_day, result) -> String  # 可能把 is_game_over 置上
Household.try_upgrade() -> String
Household.add_money(amount: int) -> void

# 市场不抽签。卖出逐份计价并改 ratio_milli。
MarketStall.quote_sale(item, count) -> Dictionary
MarketStall.recover_prices() -> void      # 步骤 5

# 加工。唯一入口是院内面板的 P。
Processing.process(crop_id: String) -> String

# 地图。
MapRouter.transition_to(target_scene, marker, offset) -> void
```

不变量：耗体力的动作先检查体力和别的前置条件，再 `try_spend`，再改世界。卖菜不加安居，不读米缸。晚饭不读背篓。HUD 展示作物一笔总价时调用 `quote_sale`，不在界面里用单价乘份数。

`PanelMode` 的取值与谁可以写它见 ADR-0004。`Node`、`PackedScene` 这些引擎类型在 4.7 的 core 文档里未核验；上面的签名只用项目自己的类型和 `String` / `int` / `Dictionary`。

## ADR Audit

本轮开始时 `docs/architecture/` 没有 `adr-*.md`。下表是本轮写下的决策，状态都是 Proposed，所以还不算已接受的覆盖。

| ADR | 主题 | Engine Compat | Version | GDD Linkage | 与本蓝图 | Valid |
|---|---|---|---|---|---|---|
| ADR-0001 | 过夜单一调度函数 | 有 | Godot 4.7.2 | 有 | 一致 | 未核验 core 信号顺序，故不采用信号 |
| ADR-0002 | 状态归模块，无 GameState Autoload | 有 | Godot 4.7.2 | 有 | 一致 | Autoload 行为未核验 |
| ADR-0003 | 持久根下替换地图子场景，15 块地 | 有 | Godot 4.7.2 | 有 | 一致 | `change_scene_to_file` 释放范围未核验 |
| ADR-0004 | 六态输入分发 | 有 | Godot 4.7.2 | 有 | 一致 | 键鼠设备号已对照 input.md |
| ADR-0005 | 日程独占 RNG，种子可注入 | 有 | Godot 4.7.2 | 有 | 一致 | `RandomNumberGenerator` 未核验 |

无交叉冲突：ADR-0001 的有序调用使用 ADR-0002 的主人；ADR-0003 把可变状态留在根上，避免 ADR-0002 被迫改成 Autoload；ADR-0004 在 `TRANSITIONING` 把移动关掉；ADR-0005 的掷骰只发生在步骤 6，市场不另掷。

## Required ADRs

本轮已写完轻量补所需要的五份，都还是 Proposed。接受之前，story 不应改成依赖它们已经生效。

Must have（Foundation / Core，文件已在）：

- ADR-0002 状态归属 — 配置、体力、背包、钱、安居各有一个写入者
- ADR-0005 随机源 — 天气与热销共用日程上的一枚发生器
- ADR-0001 过夜编排 — 7 步顺序与步骤 3 之后的提前结束
- ADR-0003 地图合拢与 15 块地
- ADR-0004 输入与面板状态机

Should have（相关系统开工前，本轮不单独立 ADR）：

- 加工品是写入 JSON 还是加载时派生。GDD 仍是 Open Question。两种都必须通过同一套校验。
- 触控如何落到同一 `PanelMode`。`technical-preferences.md` 写了 Full touch，GDD 只定了键盘。

Can defer：

- 存档格式。本版不做存档。
- 雨丝的具体线宽、摊主立绘。立绘不进系统。

## Architecture Principles

- 已批准 GDD 是玩法契约。现行 `farm_world.gd` 若少了变质、肥力或逐份压价，以实现 GDD 为准，并在迁移说明里记下差异。
- 每个可变数字只有一个写入者。别人要结果就调用它的方法。
- 过夜的顺序写在一个函数里。步骤通过返回值告诉调度器要不要停，不靠信号连接次序。
- 换地图只换子场景。玩法对象留在 `Main`。
- 输入只有 `Main` 上的一个分发器。HUD 不改数。

## Open Questions

| ID | 事项 | 优先级 | 去向 |
|---|---|---|---|
| QQ-01 | 加工品条目显式写入 JSON，还是按原料派生 | Medium | story-006 开工前；两种都要过同一校验 |
| QQ-02 | 触控如何对应 WASD / E / 面板键 | Medium | iOS 操作规格；不另做一套状态机 |
| QQ-03 | core / scripting 的 API 与信号顺序、场景释放、RNG 签名 | High | 补上模块文档后复核 ADR-0001、0003、0005 |
| QQ-04 | 三张像素场景从独立原型工程迁入主工程的排期 | Medium | 实现地图 story 时做；GDD 不排期 |
| QQ-05 | 五份 ADR 仍是 Proposed | High | `/architecture-decision accept` 之后覆盖才算接受 |
