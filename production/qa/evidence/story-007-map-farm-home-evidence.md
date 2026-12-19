# Story 007 验收签收：农田家园底图

> **Story**: `production/epics/duishancun/story-007-map-farm-home.md`
> **Type**: Visual/Feel
> **Evidence folder**: `production/qa/evidence/story-007-map-farm-home/`（合拢后主工程实机证据见 `production/qa/evidence/world-map-merge/`）
> **Stamp**: `production/qa/evidence/story-007-map-farm-home/stamp.txt`

## 截图

| 文件 | 内容 | 对应 AC |
|---|---|---|
| `story-007-map-farm-home/opening-view.png` | 开局视口（zoom 3）：老瓦房、米缸、腌菜缸、角色出生在院口 | AC-1 |
| `story-007-map-farm-home/full-map.png` | 全图视图：土路、两田、上山小路、塘、东/北出口 | AC-3、AC-5 |
| `world-map-merge/01-spawn.png` | 主工程合拢后 1280×720 实机开局视口（zoom 3，`[0, 0, 426.7, 240]`） | AC-1、AC-5 |
| `world-map-merge/02-collision.png` | 主工程合拢后房屋与左边界碰撞阻挡验证 | AC-5 |

> 注：`full-map.png` 为全图预览，未包含角色标记；角色位置以 `opening-view.png` 及 `world-map-merge/01-spawn.png` 为准。

## AC 结论（合拢主工程核对）

| AC | 结论 | 依据 |
|---|---|---|
| AC-1 开局视野 | 通过 | `Spawn (7,7)`（`120,120`）距 `HouseDoor (6,6)` 约 1.4 格，距 `RiceJar (4,7)` 3 格；`world-map-merge/01-spawn.png` 同屏可见老瓦房、米缸、腌菜缸与西田入口 |
| AC-2 Marker 完整 | 通过 | `src/world/maps/map_farm_home.tscn` 的 `Zones` 下 12 个 Marker 齐全；`world-map-merge/probe-log.txt` 实测全部 12 个 Marker 放下角色后物理帧位移 `drift=0.0`，无碰撞体阻挡 |
| AC-3 道路与防踩田 | 通过 | 院子、屋前竖路、横贯土路 `(0..39, 16..17)`、上山小路 `(15..16, 0..15)` 连通；去北出口（第 15 列）不穿田 |
| AC-4 预留与跨图对齐 | 通过 | `HouseUpgradeOrigin (3,2)` 预留区 `(3..9, 2..5)` 无互动点重叠；`ExitToMarket (39,16)`（`632,264`）已与 `src/world/maps/map_market.tscn` 的 `ExitToFarm (0,16)`（`8,264`）行号对齐，`world-map-merge/probe-log.txt` 实测双向传送落点误差 `dist 0.0` |
| AC-5 镜头与碰撞 | 通过 | `Camera2D` 限制 `640×400`、zoom `(3,3)`，`inside=true` 无黑边；房屋（`y=100`）、塘、四边外沿（`x=5`）有碰撞，全部互动点与出口可达 |

## 实机走动

- [x] 在 Godot 4.7.2（1280×720）实机验证 `src/world/maps/map_farm_home.tscn`（见 `world-map-merge/probe-log.txt` 与 `results.md`）
- [x] 确认无法穿过老瓦房、塘和地图外沿，且全部 12 个 Marker 可达

## 签收

- [x] 产品/策划签收：Visual/Feel 的整体观感与布局符合 `production/levels/农田家园/layout.md`
- [x] AC-4 已随 `story-008` 与主工程合拢复核通过

签收人：Solo / Coordinator　日期：2026-12-19
