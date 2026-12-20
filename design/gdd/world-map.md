# 世界地图与场景切换

> **Status**: Approved
> **Author**: user + agents
> **Last Updated**: 2026-12-19
> **Last Verified**: 2026-12-17
> **Implements Pillar**: 一天只有这么多力气，家到大平镇菜市场靠步行往返（`design/game-brief.md` Pitch & Look；无 `game-pillars.md`）

## Summary

世界地图与场景切换系统定义堆山村的三张 2D 俯视区域底图（农田家园、大平镇菜市场、堆山）、所有可交互功能点位（Marker）、基础碰撞与 Camera2D 视野边界，以及通过 `MapRouter` 实现的跨图出入口无缝切换。玩家步行穿越田埂、土路与山道完成种地、拨粮、卖菜与采山货，空间距离本身构成时间与决策成本。

> **Quick reference** — Layer: `Foundation` · Priority: `MVP` · Key deps: `None`
> （Category: Core；Layer 与 Priority 来自 `design/gdd/systems-index.md`；本档为 `minimal` 可选 GDD；Godot `core` 模块参考缺失，场景管理引擎可行性未对照版本文档核验）

## Overview

世界地图与场景切换系统负责管理堆山村的空间结构、三张区域场景的边界与碰撞、互动点位（Marker / Zone）坐标语义以及区域之间的步行切图契约。玩家直接通过移动穿越农田家园、东头大平镇菜市场与北面堆山；没有传送菜单，步行路径与开局第一分钟的同屏可见布局直接支撑本作的节奏感与生活感。

## Detailed Design

### Core Rules

1. **三张目标区域底图（40×25 格像素底图，单格 16×16 px，全图 640×400 px）**：
   - **农田家园（`map_farm_home.tscn`）**：玩家大本营，依据 `production/levels/农田家园/layout.md` 与 `story-007` 划分：
     - 老瓦房 `(4..8, 3..5)`，外围 `(3..9, 2..5)` 预留为修院 / 两层红砖楼升级区；
     - 院子后勤三角 `(3..7, 6..7)`，集中放置开局点、米缸与腌菜缸；`Spawn (7,7)` 是开局站位。开面板和过夜只走近 `HouseDoor` / `RiceJar` / `PickleJar`（距该点 `≤ 18.0` 世界 px），`Spawn` 不算这两条；
     - 褐色土只铺 15 个可种格，全部在左侧连成一片。西田 9 格：列 `6`、`8`、`10` × 行 `10`、`12`、`14`，锚点 `FieldWest (8,12)`。东田 6 格：列 `2`、`4` × 行 `10`、`12`、`14`，锚点 `FieldEast (3,12)`。格与格之间是草地或田埂；
     - 上山小路位于第 `15–16` 列（`0..15` 行），夹在两田之间直通北出口，玩家去堆山无需踩田；
     - 横贯土路位于第 `16–17` 行（`0..39` 列），连接西侧村口与东侧大平镇出口；
     - 水井在房子与西田之间，占位 `(7..9, 8..9)`，`Well (8,8)`。按 `E` 花 2 点体力浇全田。东侧塘 `(30..35, 19..22)`。井、树干、石头、缸、木桶、木箱、灯柱和盆栽在脚下有碰撞；土路、草地和可种格不挡。
   - **大平镇菜市场（`map_market.tscn`，依据 `story-008`）**：
     - 中央沙色集市广场，南侧与中轴为石板主街，北排摊位在第 `9` 行、南排摊位在第 `15` 行，北侧老屋沿上边缘排列；
     - 西侧 `(0..2, 16..17)` 与农田横贯土路是同一条土路，落地脚下是土，朝西不是灰墙。
     - 可以放一位不说话、无交互、不具名的摊主立绘当背景（2026-12-17 主人拍板）。它不是 Marker，不进卖菜、对话或买种子；结算仍只看价牌。
   - **堆山（`map_mountain.tscn`，依据 `story-009`）**：
     - 深色山林上有一条连续的坡（第 `12` 行，列 `2..37`）。原先的亮绿块和灰块改为同一类坡地。四个采集点周围也是这一种坡地。中部山道第 `15–16` 列向北到山顶平台（第 `0–2` 行）；南口第 `22–24` 行改成与农田北口相同的土路。中段向东有岔路，西侧有山涧水潭，山体边缘分布树木与岩石。
2. **功能点位（Marker）完整契约**：所有 Marker 挂在各场景 `Zones` 节点下，均不得与碰撞体重叠或被碰撞体阻挡：
   - **农田家园（12 个）**：`Spawn (7,7)`、`HouseDoor (6,6)`、`HouseUpgradeOrigin (3,2)`、`RiceJar (4,7)`、`PickleJar (5,7)`、`FieldWest (8,12)`、`FieldEast (3,12)`、`Pond (33,21)`、`VillageGate (0,16)`、`Well (8,8)`、`ExitToMarket (39,16)`、`ExitToMountain (15,0)`。
   - **菜市场（5 个）**：`Spawn (19,22)`、`SellPoint (21,12)`、`StallNorth (10,10)`、`StallSouth (10,14)`、`ExitToFarm (0,16)`。
   - **堆山（6 个）**：`Summit`（北侧第 0–2 行）、`Forage_Bamboo_01`、`Forage_Bamboo_02`、`Forage_DryWood_01`、`Forage_DryWood_02`、`ExitToFarm (15,24)`。
3. **开局第一分钟视野（AC-1）**：`Spawn (7,7)` 距 `HouseDoor (6,6)` 与 `RiceJar (4,7)` 均 `≤ 3` 格；在 `Camera2D zoom = 3` 下，玩家开局无需移动即可同屏看到老瓦房、米缸、腌菜缸位与西田入口。
4. **跨图切换（Portal）拓扑与对齐规则（对齐 `map_router.gd` 与 `player.gd`）**：
   - 拓扑为星型，以农田家园为中心，不支持一键传送，也不支持菜市场与堆山直连：

| 来源场景 | 来源 Marker | 目标场景 | 目标 Marker | 落地偏移（px） | 行/列对齐契约 |
|---|---|---|---|---|---|
| `map_farm_home.tscn` | `ExitToMarket (39,16)` | `map_market.tscn` | `ExitToFarm (0,16)` | `(+24, 0)` | 同第 `16` 行 |
| `map_market.tscn` | `ExitToFarm (0,16)` | `map_farm_home.tscn` | `ExitToMarket (39,16)` | `(-24, 0)` | 同第 `16` 行 |
| `map_farm_home.tscn` | `ExitToMountain (15,0)` | `map_mountain.tscn` | `ExitToFarm (15,24)` | `(0, -24)` | 同第 `15` 列 |
| `map_mountain.tscn` | `ExitToFarm (15,24)` | `map_farm_home.tscn` | `ExitToMountain (15,0)` | `(0, +24)` | 同第 `15` 列 |

   - 角色距来源 Marker `≤ portal_trigger_radius`（默认 `18.0 px`）且冷却结束时，调用 `MapRouter.transition_to()` 延迟切图；落地时先读取 `pending_marker + pending_offset` 定位，并启动 `portal_cooldown`（默认 `0.35 s`）防止立即反弹回原图。
   - 从家园北口去堆山，只允许这一次切图，落地必须是堆山地图。禁止中间再进入 `map_farm_home.tscn`，也禁止进入任何看起来像家园、实际却不是堆山的图。北上不得落到家园 `Spawn` 或其他家园 Marker。落地在堆山 `ExitToFarm (15,24)` 加偏移 `(0, -24)`，世界坐标 `(248, 368)`。从堆山回家园仍走 `ExitToFarm`，落回家园 `ExitToMountain` 南侧 `(0, +24)`，世界坐标 `(248, 32)`。2026-12-19 本工作区实机：北上切图 1 次，稳定画面是堆山；回程切图 1 次。本次实机未复现中间家园转场，不等于可以把中间家园转场写成允许。不改菜市场东西口，不改冷却 `0.35 s`，不改触发半径 `18`，不改 `Spawn`。
5. **相机与碰撞规则**：
   - 三张像素底图统一使用角色子节点 `Camera2D`，`zoom = 3`，滚动边界严格限定在 `[0, 0] ~ [640, 400]`，任何角色位置均不露出黑边。
   - 基础碰撞体（`StaticBody2D`）：农田家园（老瓦房、塘、四边外沿，以及井、树干、石头、缸、木桶、木箱、灯柱、盆栽的脚下）、菜市场（北侧老屋、南北两排摊位、四边外沿）、堆山（岩石、树木、山涧水潭、四边外沿）。
6. **主工程一屏原型与像素底图双轨兼容说明**：
   - 三张像素底图在 `src/world/maps/`，由主场景经 `MapRouter` 换上。可种地仍是 15 块。
   - **合拢口径（2026-12-17 已确认，2026-12-19 改井的位置）**：可种地块维持 15 块（5×3）。西田和东田只是这 15 块的分区，不按底图格数加地。房子与田之间的水井保留按 `E` 花 2 点体力浇全田。堆山 4 个采集点（`Forage_Bamboo_01/02`、`Forage_DryWood_01/02`）任一处按 `E` 都是同一次 `forage`（-3 体力，1 捆山货），不改成每点独立。`PickleJar` 仍是院子地标，加工不在这里按 `E`。

### States and Transitions

| 状态 | 进入条件 | 行为 | 离开条件 |
|---|---|---|---|
| `ACTIVE_FARM` | 游戏开局或从菜市场/堆山切回 | 角色在农田家园移动，监听 `ExitToMarket` / `ExitToMountain` | 触发出口 Portal → `TRANSITIONING` |
| `ACTIVE_MARKET` | 从农田家园东出口切入 | 角色在菜市场移动，监听 `ExitToFarm` | 触发出口 Portal → `TRANSITIONING` |
| `ACTIVE_MOUNTAIN` | 从农田家园北出口切入 | 角色在堆山移动，监听 `ExitToFarm` | 触发出口 Portal → `TRANSITIONING` |
| `TRANSITIONING` | 角色进入出口触发半径且 `_is_switching == false` | 置 `_is_switching = true`，缓存 `pending_marker` 与 `pending_offset`，延迟调用 `change_scene_to_file` | 目标场景 `_ready()` 消费落点、置 `_is_switching = false` 并开启 `0.35 s` 冷却 |

### Interactions with Other Systems

- **移动与互动（`movement-interaction.md`）**：提供当前区域语义（所在场景、可互动 Marker / Zone、碰撞阻挡）与 Portal 切换触发；切图时不重置全局业务状态（天数、体力、背篓、米缸、田块、金钱）。
- **农耕与地力（`farming-soil.md`）**：提供 15 块田的位置。合拢后西田、东田仍只承载这 15 块，并在过夜或重绘时承载地块可视化。水井继续提供浇全田。
- **市场与动态定价（`market-pricing.md`）**：提供大平镇菜市场的 `SellPoint` / `market_zone`，仅当玩家位于该区域时允许打开卖菜面板。
- **家园升级与胜负（`homestead-progression.md`）**：提供 `HouseDoor` 与 `HouseUpgradeOrigin (3,2)` 及 `(3..9, 2..5)` 升级预留区，确保升级建筑不遮挡院内互动点。

## Edge Cases

- **If** 角色落地在目标出口 Marker 附近且按住反方向键：落点已按 `offset`（`24 px`）移出 `18 px` 触发半径，且有 `0.35 s` 的 `portal_cooldown`，不会发生两张图之间无限乒乓切换。
- **If** 同一帧内两次触发 `transition_to()`：`_is_switching` 互斥锁直接丢弃第二次调用，避免并发 `change_scene_to_file` 报错。
- **If** 目标场景缺少 `Zones` 节点或 `pending_marker` 不存在：`consume_pending_spawn` 返回 `null` 并清空缓存，角色保留在场景默认 `Spawn` 点，不崩溃。
- **If** `change_scene_to_file` 返回非 `OK` 错误：释放 `_is_switching = false` 并通过 `push_error` 记录目标路径与错误码，不锁死后续切换。
- **If** 玩家在菜市场或堆山按 `T` 尝试过夜：本系统报告当前未走近 `HouseDoor` / `RiceJar` / `PickleJar`（距该点 `≤ 18.0`），由体力与过夜系统（`stamina-day-cycle.md`）拒绝并提示回家过夜。站在 `Spawn (7,7)` 按 `T` 同样不过夜。
- **If** 玩家走到地图边缘或角落：四边外沿碰撞体（像素底图）或 `clamp_position`（一屏原型）阻止角色越界，Camera2D 限制在地图尺寸内无黑边。
- **If** 房屋升级为两层红砖楼：建筑占用范围严格落在预留区 `(3..9, 2..5)` 内，不得挡住 `HouseDoor (6,6)`、`RiceJar (4,7)`、`PickleJar (5,7)` 与 `Spawn (7,7)`，这四点仍须可走。

## Dependencies

**上游依赖**：无（Foundation 层）。

**下游依赖方**：
- `design/gdd/movement-interaction.md`（4 移动与互动）— 硬依赖：碰撞阻挡、区域判定与 Portal 切图。
- `design/gdd/farming-soil.md`（6 农耕与地力）— 硬依赖：田块空间分布与定位。
- `design/gdd/market-pricing.md`（9 市场与动态定价）— 硬依赖：大平镇菜市场卖菜点定位。
- `design/gdd/homestead-progression.md`（11 家园升级与胜负）— 软依赖：房屋升级预留区与外观替换位置。

## Visual/Audio Requirements

- **像素底图风格**：采用 SuperRetroWorld 像素瓦片与道具，三张场景保持统一 16×16 px 格网与 `Camera2D zoom = 3`。
- **地标可辨认**：老瓦房、米缸、腌菜缸、15 格可种地、房子与田之间的石井、东塘、大平镇南北摊位与四角灯、堆山的坡或山脊、山顶与山涧水潭均需在俯视镜头下清晰可辨。四个采集点周围是同一类坡地。菜市场若放摊主立绘，只作背景，不占互动点。
- **音效**：切图成功后换到目标地图、当天天气的全新 BGM，并换该图底噪。雨天共用雨声不断。切图有短音。关键玩法仍靠画面。细则见 `design/quick-specs/audio-bgm-2026-12-19.md`。

## Game Feel

- 跨图过渡应无明显卡顿；落点偏移 `24 px` 与 `0.35 s` 冷却保证切图后可立刻顺畅继续走动，不误触折返。

## UI Requirements

本系统无独立常驻面板；切图后顶/底栏 HUD（`hud-feedback.md`）需保持可见且不随场景销毁而丢失数据。

## Cross-References

| 本文位置 | 引用系统 | 引用规则 | 来源文档 |
|---|---|---|---|
| Core Rules #1/#2 | 农田家园布局 | 40×25 格、12 个 Marker、升级预留区 `(3..9, 2..5)` | `production/levels/农田家园/layout.md` / `story-007` |
| Core Rules #1/#4 | 菜市场布局 | 5 个 Marker、`ExitToFarm (0,16)` 与农田对齐 | `story-008-map-market.md` |
| Core Rules #1/#4 | 山上布局 | 4 个采集点、`ExitToFarm (15,24)` 与农田对齐 | `story-009-map-mountain.md` |
| Core Rules #4 | 体力与过夜结算（5） | 无一键传送；`T` 仅在走近 `HouseDoor` / `RiceJar` / `PickleJar` 且 `≤ 18.0` 时有效，`Spawn` 不算过夜点 | `design/gdd/stamina-day-cycle.md` / `story-001` |

## Acceptance Criteria

- **GIVEN** 启动农田家园场景（`map_farm_home.tscn`），**WHEN** 角色位于 `Spawn (7,7)` 且 `Camera2D zoom = 3`，**THEN** `Spawn` 距 `HouseDoor` 与 `RiceJar` 均 `≤ 3` 格，且开局视口同时可见老瓦房、米缸、腌菜缸位与西田入口，四周无黑边。
- **GIVEN** 三张场景加载完成，**WHEN** 检查各场景 `Zones` 节点与碰撞体，**THEN** 农田家园 12 个、菜市场 5 个、堆山 6 个约定 Marker 全部存在且均不被碰撞体阻挡，角色可步行到达每一个点位。
- **GIVEN** 角色位于农田家园院子，**WHEN** 角色沿上山小路步行至 `ExitToMountain (15,0)`，**THEN** 路径不穿过西田或东田；进入 `18 px` 触发半径后切换到 `map_mountain.tscn`，角色落在 `ExitToFarm (15,24)` 偏移 `(0, -24)` 处且 `0.35 s` 内不会反弹回农田。
- **GIVEN** 角色从家园北口向北走，**WHEN** 切图完成、画面稳定，**THEN** 稳定画面是堆山，不是家园；切图次数为 1；落地约 `(248, 368)`，能看见堆山采集点与山路，看不见家园房子和水井。**WHEN** 再从堆山南口向南走，**THEN** 回到家园北口内侧约 `(248, 32)`，切图次数为 1。
- **GIVEN** 角色位于农田家园横贯土路，**WHEN** 角色步行至 `ExitToMarket (39,16)`，**THEN** 切换到 `map_market.tscn` 并落在 `ExitToFarm (0,16)` 偏移 `(+24, 0)` 处；再次走向 `ExitToFarm (0,16)` 可切回农田家园 `ExitToMarket` 偏移 `(-24, 0)` 处。
- **GIVEN** 角色沿任意地图四边外沿或老瓦房/塘/摊位/岩石移动，**WHEN** 持续按住方向键撞击障碍，**THEN** 角色被碰撞体阻挡不穿透，且 Camera2D 不露出地图外黑边。
- **GIVEN** 切图请求正在进行中（`_is_switching == true`），**WHEN** 同一帧再次调用 `transition_to()`，**THEN** 第二次调用被忽略，仅执行一次场景切换。

## Open Questions

无未决问题。2026-12-17 已确认：合拢后仍是 15 块可种地；水井保留浇全田；山上 4 个采集点共用一次 `forage`。合拢的具体工程排期不在本 GDD 里另定。
