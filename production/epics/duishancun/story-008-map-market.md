# Story 008: 底图：菜市场

> **Epic**: 堆山村 (duishancun)
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Visual/Feel
> **Estimate**: S
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Brief MVP feature — 底图（EPIC 008，非 brief Features 条目，由 EPIC.md 追加）

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: NOT ASSESSED (no VERSION.md risk rating)
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**:
- N/A (minimal — no control manifest)

**Design source**: 本故事没有单独的布局文档。场景构建脚本中的菜市场区域与标记为准（`prototypes/duishancun-concept/Scenes/map_market.tscn`）。

---

## Acceptance Criteria

- [x] AC-1（广场与主街）：40×25 格底图，中央为集市广场（沙色地面），南侧与中轴为石板主街，草地铺满其余区域。
- [x] AC-2（摊位与摆件）：广场内两排摊位（木箱、木桶、盆栽、陶罐）按行排布，北排在第 9 行，南排在第 15 行；四角有灯，北侧有老屋（`house_02/03/06/07`）沿上边缘排列。
- [x] AC-3（标记完整）：场景包含 `Spawn (19,22)`、`SellPoint (21,12)`、`StallNorth (10,10)`、`StallSouth (10,14)`、`ExitToFarm (0,16)`，均位于可互动位置，不被碰撞体阻挡（`StallNorth`/`StallSouth` 贴近第 9/15 行摊位内侧通道）。`SellPoint` 位于广场中部，便于卖菜。
- [x] AC-4（跨图对齐）：`ExitToFarm` 已对齐至 `(0,16)`，与农田家园 `ExitToMarket (39,16)` 行号一致，并铺设 `(0..2, 16..17)` 石板路连通广场。
- [x] AC-5（镜头与碰撞）：Camera2D 限制在 640×400 内无黑边；老屋、摊位与地图外沿有基础碰撞，角色可走到全部标记与出口。

---

## Implementation Notes

- 场景：`prototypes/duishancun-concept/Scenes/map_market.tscn`，由 `/tmp` 构建脚本生成（不入库）；后续手改以场景文件为准。
- 碰撞与角色：沿用农田家园的 `player.gd` 与碰撞写法，角色挂在 `Props` 下（如需要，本故事再加）。
- 菜市场不做交易逻辑，卖菜归 Story 003 / 004。

---

## Out of Scope

*Handled by neighbouring stories — do not implement here:*

- Story 004: 市场压价与卖菜逻辑
- Story 007: 农田家园底图（东出口对齐的另一端）
- Story 009: 山上底图

---

## Files

- `src/world/maps/map_market.tscn`（合拢自原型 `prototypes/duishancun-concept/Scenes/map_market.tscn`）
- `src/world/player.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above.*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**:
- Visual/Feel: a retained screenshot in `production/qa/evidence/story-008-map-market/` + sign-off in `production/qa/evidence/story-008-map-market-evidence.md`

**Status**: [x] Verified — `production/qa/evidence/story-008-map-market-evidence.md`（附 `world-map-merge/` 合拢后 1280×720 实机探针证据与 `stamp.txt`）

---

## Deviations

- **依赖状态**：开始本故事时 `story-007-map-farm-home.md` 仍为 `In Progress`（因 AC-4 等本故事对齐西出口），经用户确认先行完成 008 再回头收尾 007。
- **摊位标记位置**：`StallNorth`/`StallSouth` 从第 9/15 行移至 `(10,10)`/`(10,14)` 以避开摊位碰撞体，已按用户确认同步至 AC-3。

---

## Dependencies

- Depends on: `production/epics/duishancun/story-007-map-farm-home.md`（东出口对齐需要农田家园的出口位置）
- Unlocks: None

---

## Completion Notes
**Completed**: 2026-12-19
**Criteria**: 5/5 passing
**Deviations**: 见上文 Deviations（依赖顺序与摊位标记位置调整）
**Test Evidence**: `production/qa/evidence/story-008-map-market-evidence.md`、`production/qa/evidence/world-map-merge/results.md`（`stamp.txt` 已更新为主工程 `src/world/maps/map_market.tscn` 与 `src/world/player.gd`）
**Reviewed by**: self, no independent review（Solo mode）
