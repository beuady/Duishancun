# Story 022: 家园北口去堆山只切一次且落地必须是堆山

> **Epic**: 堆山村
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief Look`（北面堆山；非 Features 条目）
**Design source**: 短规格 `design/quick-specs/ux-feel-2026-12-19.md`（复审 APPROVED，记录 `6ea63b5`，规格提交 `0b1d0df`）§2 全文与 Acceptance Criteria；世界地图 `design/gdd/world-map.md` Core Rules 第 4 条与北上验收（GDD 同步 `55920f0`，GDD 同步复审 APPROVED，记录 `3ea2b38`）。点名旧规格 `design/quick-specs/map-layout-2026-12-19.md` 写农田北口进堆山、堆山原出口回家园，与本项同向。
**Estimate source**: `production/estimates/ux-feel-2026-12-19.md`（`06af400`，推荐 3 天；本故事约占北上复测与必要时改路由 0.5 天）

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**:
- N/A (minimal — no control manifest)

---

## Acceptance Criteria

*对着短规格 §2 Acceptance Criteria。验收窗口固定 1280×720。以切图完成后的稳定画面为准；落地当帧若仍拿到上一张图的旧画面，不算中间转场。现行 `PORTALS` 已指向堆山；若实机仍只切一次，本故事仍要锁死这条验收。跑游戏用 `godot-nofocus --path . --windowed --resolution 1280x720`。*

- [x] **北上只切一次，稳定画面是堆山。** 从家园北口向北走，稳定画面是堆山，不是家园。切图次数为 1。禁止中间再进 `map_farm_home.tscn`，也禁止进入任何看起来像家园、实际却不是堆山的图。
- [x] **落地在堆山南口土路。** 落地在堆山南口土路，坐标约为 `(248, 368)`，能看见堆山采集点与山路，看不见家园房子和水井。不得落到家园 `Spawn` 或其他家园 Marker。
- [x] **回程仍走原出口。** 从堆山南口向南走，回到家园北口内侧约 `(248, 32)`，切图次数为 1。回程走堆山 `ExitToFarm`，落回家园 `ExitToMountain` 南侧 `(0, +24)`。
- [x] **No regression。** 东口去菜市场、西口回家园、采集仍是同一次 `forage`、切图不重置天数体力背篓米缸。不改冷却 `0.35 s`，不改触发半径 `18`，不改 `Spawn`。

---

## Implementation Notes

*无 ADR。实现以已通过短规格与已同步 GDD 为准：*

- 现行 `PORTALS`：家园 `ExitToMountain (15,0)` 世界 `(248, 8)` → `map_mountain.tscn` 的 `ExitToFarm (15,24)` 世界 `(248, 392)`，偏移 `(0, -24)`，落点 `(248, 368)`。回程：堆山 `ExitToFarm` → 家园 `ExitToMountain`，偏移 `(0, +24)`，落点 `(248, 32)`。
- 短规格 2026-12-19 本工作区实机未复现「先转到一张新的家园地图，再进山」。未复现不等于可以把中间家园转场写成允许。
- 先复测：新开一局，人在家园 `Spawn (120, 120)`。路线可先向南走到横路，再向东走到北路，再向北走进北口。落地后再向南走回。记下切图次数、稳定画面、落点。
- 若稳定画面再次出现「北上先到一张家园图」，必须去掉那一次中间转场，让北口直接进堆山。此时才改 `src/world/map_router.gd`。
- 若复测已满足 AC，不要为改而改路由。不改菜市场东西口、冷却、半径、`Spawn`。
- `_place_player` 找不到目标 Marker 时会落到该图 `Spawn`。堆山 `Spawn` 在 `(264, 360)`，家园 `Spawn` 在院子。北上不得落到家园 `Spawn`。
- `src/world/player.gd` 预期不改。

**风险 / 备注：**
- 落地当帧抓视口可能仍是上一张图。验收以切图完成后的稳定画面为准。
- 现行表已直达堆山时，本故事可以只核、不改代码，但仍须留下 1280×720 实机证据。

---

## Out of Scope

*由相邻 story 或本轮明确不做：*

- Story 021：没体力按键前可见拒绝原因
- Story 023 / 024：按 `R` 先确认
- 不改采集规则、不新增地图
- 不改菜市场东西口、冷却 `0.35 s`、触发半径 `18`
- 不改互动半径、`Spawn`
- 不改规格正文，不改 GDD

---

## Files

- 复测通过，未改 `src/world/map_router.gd`
- `production/qa/evidence/ux-feel/`（`022-` 前缀截图、`022-evidence.md`、`022-probe-log.txt`）

（`qa.level: minimal` — 不写测试文件）

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- `qa.level: minimal`：单元测试豁免。本故事有玩家可见画面，仍须保留 1280×720 实机截图。
- 实现后证据放到 `production/qa/evidence/ux-feel/`。
- 至少覆盖：家园北上切图完成后的堆山稳定画面（能看见采集点与山路，看不见房子和水井）；落地约 `(248, 368)` 的记录；堆山南口回程后家园北口内侧约 `(248, 32)`；切图次数为 1 的手测记录。
- 跑游戏：`godot-nofocus --path . --windowed --resolution 1280x720`。不要改 `/Applications/Godot.app`。

**Status**: [x] Verified — `production/qa/evidence/ux-feel/`（实机 1280×720；`022-evidence.md`、`022-probe-log.txt`、`022-01` 至 `022-06`）。

---

## Dependencies

- Depends on: None
- Unlocks: None

## Completion Notes
**Completed**: 2026-12-19
**Criteria**: 4/4 passing
**Deviations**: None
**Test Evidence**: `production/qa/evidence/ux-feel/` ；探针日志 `production/qa/evidence/ux-feel/022-probe-log.txt`。`qa.level: minimal` 豁免 Integration 测试文件；1280×720 截图仍保留。6 张 PNG 均为 1280×720。无 stamp，证据是否旧于代码无法从收据判断。
**Reviewed by**: self, no independent review
**Run result**: OBSERVED — 实机 1280×720。家园北上只切一次，稳定画面是堆山南口土路，落点 `(248, 368)`，能看见采集点与山路，看不见房子和水井。回程只切一次，落点 `(248, 32)`，房子和水井仍在。东口去菜市场、西口回家园仍可用。采集仍是同一次 `forage`。切图不重置天数、体力、背篓、米缸。冷却仍为 `0.35 s`，触发半径仍为 `18`，`Spawn` 仍为 `(120, 120)`。本轮未改 `src/world/map_router.gd`。

## Calls beyond the design
- none beyond the design
