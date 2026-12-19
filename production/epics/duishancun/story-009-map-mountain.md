# Story 009: 底图：山上

> **Epic**: 堆山村 (duishancun)
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Visual/Feel
> **Estimate**: S
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief MVP feature — 底图（EPIC 009，非 brief Features 条目，由 EPIC.md 追加）

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: NOT ASSESSED (no VERSION.md risk rating)
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**:
- N/A (minimal — no control manifest)

**Design source**: 本故事没有单独的布局文档。场景构建脚本中的山上区域与标记为准（`prototypes/duishancun-concept/Scenes/map_mountain.tscn`）。

---

## Acceptance Criteria

- [x] AC-1（山势与小道）：40×25 格底图，整体为深色山林草地；中部有一条自下而上的石板小道（第 15–16 列，与农田北出口对齐），通往山顶平台；中段有一条岔路向东。
- [x] AC-2（山顶与山涧）：山顶平台位于北侧（第 0–2 行），标记 `Summit`；西侧有一小片山涧水潭。
- [x] AC-3（摆件与采集点）：岩石、树木沿山体边缘分布，不压住小道；4 个采集点 `Forage_Bamboo_01`、`Forage_Bamboo_02`、`Forage_DryWood_01`、`Forage_DryWood_02` 位于可互动位置。
- [x] AC-4（跨图对齐）：`ExitToFarm` 位于南侧小道底端（`(15,24)`，第 15 列），与农田家园北出口 `ExitToMountain (15,0)` 列号一致。
- [x] AC-5（镜头与碰撞）：Camera2D 限制在 640×400 内无黑边；岩石、树木、水潭与地图外沿有基础碰撞，角色可沿小道走到山顶与全部采集点。

---

## Implementation Notes

- 场景：`prototypes/duishancun-concept/Scenes/map_mountain.tscn`，由 `/tmp` 构建脚本生成（不入库）；后续手改以场景文件为准。
- 碰撞与角色：沿用农田家园的 `player.gd` 与碰撞写法，角色挂在 `Props` 下（如需要，本故事再加）。
- 采集逻辑（竹笋、干柴的拾取与数量）不在本故事范围内。

---

## Out of Scope

*Handled by neighbouring stories — do not implement here:*

- 采集与拾取逻辑（竹笋、干柴）：本版未排入 Story，留待后续
- Story 007: 农田家园底图（北出口对齐的另一端）
- Story 008: 菜市场底图

---

## Files

- `src/world/maps/map_mountain.tscn`（合拢自原型 `prototypes/duishancun-concept/Scenes/map_mountain.tscn`）
- `src/world/player.gd`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above.*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**:
- Visual/Feel: a retained screenshot in `production/qa/evidence/story-009-map-mountain/` + sign-off in `production/qa/evidence/story-009-map-mountain-evidence.md`

**Status**: [x] Verified — `production/qa/evidence/story-009-map-mountain-evidence.md`（附 `world-map-merge/` 合拢后 1280×720 实机探针证据与 `stamp.txt`）

---

## Dependencies

- Depends on: `production/epics/duishancun/story-007-map-farm-home.md`（北出口对齐需要农田家园的出口位置）
- Unlocks: None

---

## Completion Notes
**Completed**: 2026-12-19
**Criteria**: 5/5 passing
**Deviations**: `Zones` 下保留 `Spawn` 节点作为缺 Marker 回落点（见 `world-map-merge/results.md`）
**Test Evidence**: `production/qa/evidence/story-009-map-mountain-evidence.md`、`production/qa/evidence/world-map-merge/results.md`（`stamp.txt` 已更新为主工程 `src/world/maps/map_mountain.tscn` 与 `src/world/player.gd`）
**Reviewed by**: self, no independent review（Solo mode）
