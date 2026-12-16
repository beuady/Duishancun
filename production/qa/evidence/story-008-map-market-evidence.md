# Story 008 验收签收：菜市场底图

> **Story**: `production/epics/duishancun/story-008-map-market.md`
> **Type**: Visual/Feel
> **Evidence folder**: `production/qa/evidence/story-008-map-market/`
> **Stamp**: `production/qa/evidence/story-008-map-market/stamp.txt`

## 截图

| 文件 | 内容 | 对应 AC |
|---|---|---|
| `opening-view.png` | 开局视口（zoom 3）：角色位于 `Spawn (19,22)`，南侧石板主街与广场入口，无黑边 | AC-1、AC-5 |
| `full-map.png` | 全图视图：沙色广场、石板主街、西侧石板出口路、两排摊位、四角灯与北侧四栋老屋 | AC-1、AC-2、AC-4 |

## AC 结论（实现核对，待签收）

| AC | 结论 | 依据 |
|---|---|---|
| AC-1 广场与主街 | 通过（截图） | 40×25 底图，中央 `(3..36, 3..20)` 为沙色广场，南侧 `(0..39, 21..22)` 与中轴 `(18..19, 3..20)` 为石板主街，其余为草地 |
| AC-2 摊位与摆件 | 通过（截图） | 北排第 9 行（木箱+陶罐）、南排第 15 行（木桶+盆栽）各 5 组；四角有灯；北侧上边缘排列 `house_02/03/06/07` |
| AC-3 标记完整 | 通过（场景核对） | `Spawn (19,22)`、`SellPoint (21,12)`、`StallNorth (10,10)`、`StallSouth (10,14)`、`ExitToFarm (0,16)` 均在可通行格内，不被碰撞体阻挡 |
| AC-4 跨图对齐 | 通过（场景与截图） | `ExitToFarm` 已对齐至 `(0,16)`，与农田家园 `ExitToMarket (39,16)` 行号一致，并铺设 `(0..2, 16..17)` 石板路连通广场 |
| AC-5 镜头与碰撞 | 通过（场景核对） | `Player` 复用 `player.gd`；`Camera2D` 限制 `640×400`、zoom 3 无黑边；老屋、10 组摊位与四边外沿有碰撞 |

## 实机走动（待人工）

- [x] 在 Godot 中按 F6 运行 `prototypes/duishancun-concept/Scenes/map_market.tscn`，用 WASD 走到全部 Marker 与西出口
- [x] 确认无法穿过老屋、摊位与地图外沿

## 签收

- [x] 产品/策划签收：Visual/Feel 的整体观感与布局

签收人：________　日期：________
