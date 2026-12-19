# Story 007: 底图：农田家园

> **Epic**: 堆山村 (duishancun)
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Visual/Feel
> **Estimate**: S
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief MVP feature — 底图（EPIC 007，非 brief Features 条目，由 EPIC.md 追加）

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: NOT ASSESSED (no VERSION.md risk rating)
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**:
- N/A (minimal — no control manifest)

**Design source**: `production/levels/农田家园/layout.md`（布局与 AC 草案）

---

## Acceptance Criteria

*From `production/levels/农田家园/layout.md`, scoped to this story:*

- [x] AC-1（第一分钟视野）：`Spawn` 距 `HouseDoor` 与 `RiceJar` ≤3 格；zoom 3 开局视口同时可见老瓦房、米缸、腌菜缸位与西田入口。
- [x] AC-2（Marker 完整）：场景包含全部约定 Marker（`Spawn`、`HouseDoor`、`RiceJar`、`PickleJar`、`HouseUpgradeOrigin`、`FieldWest`、`FieldEast`、`Pond`、`VillageGate`、`Well`、`ExitToMarket`、`ExitToMountain`），均不被碰撞体阻挡。
- [x] AC-3（道路与防踩田）：院子、西田、东田、土路、东出口与北出口均有道路连通；去北出口（第 15 列）无需穿过田块。
- [x] AC-4（预留与跨图对齐）：老瓦房周围预留升级区 (3..9, 2..5) 不与互动点重叠；`ExitToMarket (39,16)` 已与菜市场西出口 `ExitToFarm (0,16)` 行号对齐并实机验证通过。
- [x] AC-5（镜头与碰撞）：Camera2D 限制在 640×400 内无黑边；建筑、塘与地图外沿有基础碰撞，角色可走到全部互动点与出口。

---

## Implementation Notes

- 场景：`prototypes/duishancun-concept/Scenes/map_farm_home.tscn`，由 `/tmp` 构建脚本生成（不入库）；后续手改以场景文件为准。
- 角色：`Scenes/player.gd`（CharacterBody2D，WASD / 方向键），挂在 `Props` 下，`Camera2D` 为其子节点。
- 碰撞：`Collision`（StaticBody2D）覆盖老瓦房、塘与地图四边外沿。
- 水井为木桶占位（素材包无井），首版仅作视觉地标，不做打水机制。
- 塘为纯视觉地标，不做钓鱼或灌溉。

---

## Out of Scope

*Handled by neighbouring stories — do not implement here:*

- Story 002–006: 米缸、背篓、市场压价、地力、腌菜等玩法逻辑
- 水井打水与池塘钓鱼（brief 范围外）
- 水井与红砖楼的最终美术替换

---

## Files

- `src/world/maps/map_farm_home.tscn`（合拢自原型 `prototypes/duishancun-concept/Scenes/map_farm_home.tscn`）
- `src/world/player.gd`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above.*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**:
- Visual/Feel: a retained screenshot in `production/qa/evidence/story-007-map-farm-home/` + sign-off in `production/qa/evidence/story-007-map-farm-home-evidence.md`

**Status**: [x] Verified — `production/qa/evidence/story-007-map-farm-home-evidence.md`（附 `world-map-merge/` 合拢后 1280×720 实机探针证据与 `stamp.txt`）

---

## Dependencies

- Depends on: `production/epics/duishancun/story-001-day-budget.md`（已 Complete，仅作上下文）
- Unlocks: None

---

## Completion Notes
**Completed**: 2026-12-19
**Criteria**: 5/5 passing（AC-4 已随 `story-008` 对齐 `ExitToFarm (0,16)` 及主工程合拢复核通过）
**Deviations**: None
**Test Evidence**: `production/qa/evidence/story-007-map-farm-home-evidence.md`、`production/qa/evidence/world-map-merge/results.md`（`stamp.txt` 已更新为主工程 `src/world/maps/map_farm_home.tscn` 与 `src/world/player.gd`）
**Reviewed by**: self, no independent review（Solo mode）
