# Story 003: 库存会变：背篓上限与速生菜变蔫

> **Epic**: 堆山村
> **Status**: In Progress
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-17
> **Last Updated**: 2026-12-18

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

- [ ] 背篓有容量上限（默认 24 份）；已满时收获被拒绝并提示先卖、先吃或先加工。
- [ ] 每种作物有保鲜期；速生菜（红苔菜、蒜苗）收获后隔一天变蔫，卖价减半。
- [ ] 变蔫的菜仍可食用，但食物值按 −1 计（最低 1）。
- [ ] 米缸里的存粮不腐坏，但也不能卖——这是「留着吃」要付的代价。
- [ ] `wilts == true` 的作物（红苔菜、蒜苗）拨入米缸时保留到期标记。留在米缸里的那一份不过夜也不腐坏、不能卖。无论是否过了夜，拨回背篓的那一份立即记为 `WILTED`，卖价按变蔫半价。已经是蔫的，拨回仍是蔫。`wilts == false` 的作物、山货和加工品拨回时不变蔫。
- [ ] 变蔫状态在背篓与 HUD 上可辨认（名称或颜色变化）。
- [ ] 保鲜计时只在过夜时推进；重开新局时全部清零。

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

- [ ] 背篓默认上限 24 份。已有 24 份时再收获，动作被拒绝，并提示先卖、先吃或先加工；背篓份数不变。
- [ ] 速生菜是红苔菜和蒜苗。当天收获后仍是新鲜；过一夜后变蔫，卖价为变蔫前价格的一半。
- [ ] 保鲜计时挂在这一份库存上，只在过夜时推进。同一天里干等，不变蔫。
- [ ] 变蔫的菜仍可以吃。食物值按 −1 计，最低为 1。红苔菜和蒜苗基础食物值是 1，变蔫后仍是 1。
- [ ] 米缸里的存粮过夜后不变蔫，也不能在大平镇卖掉。
- [ ] 把新鲜红苔菜拨进米缸，当天再拨回背篓：拨回的那一份立即是蔫的，卖价按变蔫半价；还留在米缸里的不过夜也不变坏，也不能卖。已经蔫的拨回仍是蔫。白菜（`wilts == false`）、山货和加工品拨回时不变蔫。
- [ ] 变蔫状态在背篓和 HUD 上认得出，名称或颜色至少有一处和新鲜菜不同。
- [ ] 按重开新局后，变蔫状态和保鲜计时全部清零。

其他作物的保鲜天数不要另编。验收标准只规定了速生菜隔一天。

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `qa.level: minimal` — 测试豁免（advisory）。

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/duishancun/story-002-rice-jar.md`
- Unlocks: `production/epics/duishancun/story-006-preserves.md`
