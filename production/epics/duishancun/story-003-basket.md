# Story 003: 库存会变：背篓上限与速生菜变蔫

> **Epic**: 堆山村
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: [set by /dev-story when implementation begins]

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

*计划中的文件；`/dev-story` 会用实际改动的文件替换本表。*

- `src/inventory/basket.gd`

（`qa.level: minimal` — 不写测试文件）

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `qa.level: minimal` — 测试豁免（advisory）。

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/duishancun/story-002-rice-jar.md`
- Unlocks: `production/epics/duishancun/story-006-preserves.md`
