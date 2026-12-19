# Story 008 验收签收：菜市场底图

> **Story**: `production/epics/duishancun/story-008-map-market.md`
> **Type**: Visual/Feel
> **Evidence folder**: `production/qa/evidence/story-008-map-market/`（合拢后主工程实机证据见 `production/qa/evidence/world-map-merge/`）
> **Stamp**: `production/qa/evidence/story-008-map-market/stamp.txt`

## 截图

| 文件 | 内容 | 对应 AC |
|---|---|---|
| `story-008-map-market/opening-view.png` | 开局视口（zoom 3）：角色位于 `Spawn (19,22)`，南侧石板主街与广场入口，无黑边 | AC-1、AC-5 |
| `story-008-map-market/full-map.png` | 全图视图：沙色广场、石板主街、西侧石板出口路、两排摊位、四角灯与北侧四栋老屋 | AC-1、AC-2、AC-4 |
| `world-map-merge/04-market-entrance.png` | 主工程合拢后 1280×720 实机从农田东口进入菜市场落点 `(32,264)` 与镜头校验 | AC-4、AC-5 |
| `world-map-merge/06-market-sell.png` | 主工程合拢后 `SellPoint` 实机互动画面 | AC-3 |

## AC 结论（合拢主工程核对）

| AC | 结论 | 依据 |
|---|---|---|
| AC-1 广场与主街 | 通过 | 40×25 底图，中央 `(3..36, 3..20)` 为沙色广场，南侧 `(0..39, 21..22)` 与中轴 `(18..19, 3..20)` 为石板主街，其余为草地 |
| AC-2 摊位与摆件 | 通过 | 北排第 9 行（`y=160`）、南排第 15 行（`y=256`）各 5 组摊位；四角有灯；北侧上边缘排列 `house_02/03/06/07` |
| AC-3 标记完整 | 通过 | `src/world/maps/map_market.tscn` 包含 `Spawn (19,22)`、`SellPoint (21,12)`、`StallNorth (10,10)`、`StallSouth (10,14)`、`ExitToFarm (0,16)`；`world-map-merge/probe-log.txt` 实测全部 5 个 Marker `drift=0.0`，无碰撞体阻挡 |
| AC-4 跨图对齐 | 通过 | `ExitToFarm (0,16)`（`8,264`）与农田家园 `ExitToMarket (39,16)`（`632,264`）行号一致，并铺设 `(0..2, 16..17)` 石板路连通广场；双向传送实测 `dist 0.0` |
| AC-5 镜头与碰撞 | 通过 | `Player` 复用 `src/world/player.gd`；`Camera2D` 限制 `640×400`、zoom `(3,3)`，`inside=true` 无黑边；4 栋老屋、10 组摊位与四边外沿有碰撞 |

## 实机走动

- [x] 在 Godot 4.7.2（1280×720）实机验证 `src/world/maps/map_market.tscn`（见 `world-map-merge/probe-log.txt` 与 `results.md`）
- [x] 确认无法穿过老屋、摊位与地图外沿，且全部 5 个 Marker 可达

## 签收

- [x] 产品/策划签收：Visual/Feel 的整体观感与布局

签收人：Solo / Coordinator　日期：2026-12-19
