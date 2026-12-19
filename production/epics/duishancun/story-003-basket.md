# Story 003: 库存会变：背篓上限与速生菜变蔫

> **Epic**: 堆山村
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-17
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/game-brief.md`

**Requirement**: `Brief MVP feature 3`（库存会变：背篓有上限，速生菜隔天蔫、价值减半）

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**:
- N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From `design/game-brief.md`（Goal & fail state 与本条 Features 项）：*

- [x] 背篓有容量上限（默认 24 份）；已满时收获被拒绝并提示先卖、先吃或先加工。
- [x] 每种作物有保鲜期；速生菜（红苔菜、蒜苗）收获后隔一天变蔫，卖价减半。
- [x] 变蔫的菜仍可食用，但食物值按 −1 计（最低 1）。
- [x] 米缸里的存粮不腐坏，但也不能卖——这是「留着吃」要付的代价。
- [x] `wilts == true` 的作物（红苔菜、蒜苗）拨入米缸时保留到期标记。留在米缸里的那一份不过夜也不腐坏、不能卖。无论是否过了夜，拨回背篓的那一份立即记为 `WILTED`，卖价按变蔫半价。已经是蔫的，拨回仍是蔫。`wilts == false` 的作物、山货和加工品拨回时不变蔫。
- [x] 变蔫状态在背篓与 HUD 上可辨认（名称或颜色变化）。
- [x] 保鲜计时只在过夜时推进；重开新局时全部清零。

---

## Implementation Notes

*无 ADR；要点是让「现在卖还是留着」变成真问题：*

- 保鲜计时挂在每份库存上（作物 × 收获天数），不要只记「第几天的库存」。
- 米缸不腐坏是刻意的：玩家可以把吃不完的全塞米缸，但那就卖不掉了——取舍由玩家承担。
- 上限 24 与「速生菜 1 天变蔫」都只是初始值，集中在一处可调。
- HUD 要能一眼看出「这筐里哪些快蔫了」，否则玩家只能靠背记忆。

---

## Out of Scope

*由相邻 story 处理，不要在这里实现：*

- Story 002：米缸与背篓的拆分和拨菜操作
- Story 004：市场压价与回涨（与「卖价减半」叠加）
- Story 006：加工品永久保存、不再变蔫

---

## Files

- `src/inventory/basket.gd`
- `src/inventory/basket.gd.uid`
- `src/world/crop_type.gd`
- `src/config/game_config.gd`
- `src/food/rice_jar.gd`
- `src/market/market_stall.gd`
- `src/world/farm_world.gd`
- `src/main/main.gd`
- `data/config.json`
- `data/config-notes.md`

## QA Test Cases

来源：`production/qa/qa-plan-sprint-001-2026-12-17.md`。`qa.level: minimal`，不要求自动化测试。手测：

- [x] 背篓默认上限 24 份。已有 24 份时再收获，动作被拒绝，并提示先卖、先吃或先加工；背篓份数不变。
- [x] 速生菜是红苔菜和蒜苗。当天收获后仍是新鲜；过一夜后变蔫，卖价为变蔫前价格的一半。
- [x] 保鲜计时挂在这一份库存上，只在过夜时推进。同一天里干等，不变蔫。
- [x] 变蔫的菜仍可以吃。食物值按 −1 计，最低为 1。红苔菜和蒜苗基础食物值是 1，变蔫后仍是 1。
- [x] 米缸里的存粮过夜后不变蔫，也不能在大平镇卖掉。
- [x] 把新鲜红苔菜拨进米缸，当天再拨回背篓：拨回的那一份立即是蔫的，卖价按变蔫半价；还留在米缸里的不过夜也不变坏，也不能卖。已经蔫的拨回仍是蔫。白菜（`wilts == false`）、山货和加工品拨回时不变蔫。
- [x] 变蔫状态在背篓和 HUD 上认得出，名称或颜色至少有一处和新鲜菜不同。
- [x] 按重开新局后，变蔫状态和保鲜计时全部清零。

其他作物的保鲜天数不要另编。验收标准只规定了速生菜隔一天。

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `qa.level: minimal` — 测试豁免（advisory）。

**Status**: [x] Verified — `production/qa/evidence/story-003-basket/evidence.md`（01~07 截图，`stamp.txt` 全部 UNCHANGED）

---

## Dependencies

- Depends on: `production/epics/duishancun/story-002-rice-jar.md`
- Unlocks: `production/epics/duishancun/story-006-preserves.md`

---

## Completion Notes
**Completed**: 2026-12-19
**Criteria**: 7/7 passing（8/8 手测清单通过；加工品拨回不变蔫属 Story 006 Out of Scope）
**Deviations**: None
**Test Evidence**: `production/qa/evidence/story-003-basket/evidence.md`（waived at qa.level minimal，另附 01~07 实机窗口截图与 stamp.txt 校验通过）
**Reviewed by**: self, no independent review（QL-TEST-COVERAGE skipped — Solo mode; LP-CODE-REVIEW skipped — Solo mode）

## Calls beyond the design
- HUD 新鲜速生菜标「（明蔫）」、变蔫标「(蔫)」；院内拨菜与大平镇卖菜面板中变蔫行使用暗黄棕色文字与白色新鲜菜区分（`src/main/main.gd`、`src/market/market_stall.gd`） · kept 2026-12-19
- 满篓拒收提示文案为「背篓空间不足（24/24，本次需要 N 格），请先卖、先吃或先加工。」（`src/world/farm_world.gd`） · kept 2026-12-19
- 变蔫半价按 `roundi(price * 0.5)` 四舍五入计算，如蒜苗 5 文变蔫为 3 文（`src/market/market_stall.gd`） · kept 2026-12-19
- 卖菜与拨菜按批次分别列出新鲜与变蔫行，便于玩家区分并决定先卖或先吃（`src/inventory/basket.gd`、`src/market/market_stall.gd`） · kept 2026-12-19
