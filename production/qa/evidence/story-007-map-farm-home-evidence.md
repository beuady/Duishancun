# Story 007 验收签收：农田家园底图

> **Story**: `production/epics/duishancun/story-007-map-farm-home.md`
> **Type**: Visual/Feel
> **Evidence folder**: `production/qa/evidence/story-007-map-farm-home/`
> **Stamp**: `production/qa/evidence/story-007-map-farm-home/stamp.txt`

## 截图

| 文件 | 内容 | 对应 AC |
|---|---|---|
| `opening-view.png` | 开局视口（zoom 3）：老瓦房、米缸、腌菜缸、角色出生在院口 | AC-1 |
| `full-map.png` | 全图视图：土路、两田、上山小路、塘、东/北出口 | AC-3、AC-5 |

> 注：`full-map.png` 为全图预览，未包含角色标记；角色位置以 `opening-view.png` 为准。

## AC 结论（实现核对，待签收）

| AC | 结论 | 依据 |
|---|---|---|
| AC-1 开局视野 | 通过（截图） | `Spawn (7,7)` 距 `HouseDoor (6,6)` 约 1.4 格，距 `RiceJar (4,7)` 3 格；`opening-view.png` 同屏可见老瓦房、米缸、腌菜缸与西田入口 |
| AC-2 Marker 完整 | 通过（场景核对） | 12 个 Marker 齐全；`Zones/Pond` 已从塘内移至塘北岸 `(33,18)`，避开 `Collision/Pond` |
| AC-3 道路与防踩田 | 通过（场景与截图） | 院子、屋前竖路、横贯土路 `(0..39, 16..17)`、上山小路 `(15..16, 0..15)` 连通；去北出口不穿田 |
| AC-4 预留与跨图对齐 | **未通过（挂起）** | 预留区 `(3..9, 2..5)` 无互动点重叠（通过）；`ExitToMarket (39,16)` 与菜市场西出口 `(0,12)` 行号不一致，待 story-008 修正 |
| AC-5 镜头与碰撞 | 通过（场景核对） | Camera2D 限制 `640×400`，zoom 3 可见区 `426.67×240` 不露黑边；房屋、塘、四边外沿有碰撞；角色碰撞盒 `10×8` |

## 实机走动（待人工）

- [x] 在 Godot 中按 F6 运行 `prototypes/duishancun-concept/Scenes/map_farm_home.tscn`，用 WASD 走到全部 Marker 与出口
- [x] 确认无法穿过老瓦房、塘和地图外沿

## 签收

- [x] 产品/策划签收：Visual/Feel 的整体观感与布局（是否符合 `production/levels/农田家园/layout.md`）
- [x] AC-4 待 story-008 完成后复核

签收人：________　日期：________
