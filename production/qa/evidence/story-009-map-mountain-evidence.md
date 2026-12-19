# Story 009 验收签收：山上底图

> **Story**: `production/epics/duishancun/story-009-map-mountain.md`
> **Type**: Visual/Feel
> **Evidence folder**: `production/qa/evidence/story-009-map-mountain/`（合拢后主工程实机证据见 `production/qa/evidence/world-map-merge/`）
> **Stamp**: `production/qa/evidence/story-009-map-mountain/stamp.txt`

## 截图

| 文件 | 内容 | 对应 AC |
|---|---|---|
| `story-009-map-mountain/opening-view.png` | 开局视口（zoom 3）：南侧小道入口与深色山林草地，无黑边 | AC-1、AC-5 |
| `story-009-map-mountain/full-map.png` | 全图视图：深色山林草地、第 15–16 列石板小道、东向岔路、北侧山顶平台、西侧山涧水潭与岩石树木 | AC-1、AC-2、AC-3、AC-4 |
| `world-map-merge/07-mountain-entrance.png` | 主工程合拢后 1280×720 实机从农田北口进入堆山落点 `(248,368)` 与镜头校验 | AC-4、AC-5 |
| `world-map-merge/08-forage.png` | 主工程合拢后堆山采集点实机互动画面 | AC-3 |

## AC 结论（合拢主工程核对）

| AC | 结论 | 依据 |
|---|---|---|
| AC-1 山势与小道 | 通过 | 40×25 深色山林草地底图；中部第 15–16 列石板小道自下而上通往山顶平台，中段有岔路向东 |
| AC-2 山顶与山涧 | 通过 | 北侧（第 0–2 行）为山顶平台，标记 `Summit (20,1)`（`328,24`）；西侧有山涧水潭及对应碰撞 |
| AC-3 摆件与采集点 | 通过 | 岩石与树木沿山体边缘分布不压小道；`Forage_Bamboo_01`、`Forage_Bamboo_02`、`Forage_DryWood_01`、`Forage_DryWood_02` 均在可互动位置，`world-map-merge/probe-log.txt` 实测 `drift=0.0` |
| AC-4 跨图对齐 | 通过 | `ExitToFarm (15,24)`（`248,392`）与农田家园北出口 `ExitToMountain (15,0)`（`248,8`）列号一致；双向传送实测 `dist 0.0` |
| AC-5 镜头与碰撞 | 通过 | `Player` 复用 `src/world/player.gd`；`Camera2D` 限制 `640×400`、zoom `(3,3)`，`inside=true` 无黑边；岩石、树木、水潭与四边外沿有碰撞，全部 Marker 可达 |

## 实机走动

- [x] 在 Godot 4.7.2（1280×720）实机验证 `src/world/maps/map_mountain.tscn`（见 `world-map-merge/probe-log.txt` 与 `results.md`）
- [x] 确认无法穿过岩石、树木、水潭与地图外沿，且全部采集点与山顶可达

## 签收

- [x] 产品/策划签收：Visual/Feel 的整体观感与布局

签收人：Solo / Coordinator　日期：2026-12-19
