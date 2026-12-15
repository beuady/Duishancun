# Story 006: 余粮加工：腌菜 / 干菜

> **Epic**: 堆山村
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: [set by /dev-story when implementation begins]

## Context

**GDD**: `design/game-brief.md`

**Requirement**: `Brief MVP feature 6`（余粮加工：腌菜/干菜，用体力把吃不完的菜做成不烂的高价货）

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

- [ ] 在自家院内新增「腌/晒」互动：消耗 2 体力 + 2 份同一种作物，产出 1 份加工品。
- [ ] 加工品不再变蔫，永久保存，可放背篓也可放米缸。
- [ ] 加工品可作口粮（食物值默认 2），进米缸后同样不腐坏。
- [ ] 加工品的卖价高于同量原料的当日卖价（默认 1.5 倍），且不受该作物当日压价的直接影响。
- [ ] 加工要花 2 体力，与种地、上山争夺同一天的预算；体力不足时动作被拒绝并提示。
- [ ] 加工品不会自动进入任何流程——进米缸、去卖，都得玩家主动选。

---

## Implementation Notes

*无 ADR；这一条是「第二个十天比第一个十天赚得多」的兑现方式：*

- 加工品在数据结构上是新物品（有别于作物），需要自己的卖价、食物值、腐坏标记（恒为假）。
- 「不受当日压价直接影响」的意思：加工品有自己的价格曲线，别把作物的 `sold_this_cycle` 套上去。
- 2 体力对 12 的预算很重，等于「今天只做三件事就没了」——这正是要的取舍，别为了顺滑把体力降到 1。
- 与 Story 003 的交互点：变蔫的菜也能加工，但产出按联动的原料价值算（不然玩家会先把菜糟蹋再加工）。

---

## Out of Scope

*由相邻 story 处理，不要在这里实现：*

- Story 002：米缸/背篓的拨菜界面
- Story 003：作物本身的变蔫与上限
- Story 004：作物市场的压价曲线
- 留种（brief 的 Out of scope 已排除）

---

## Files

*计划中的文件；`/dev-story` 会用实际改动的文件替换本表。*

- `src/craft/preserves.gd`

（`qa.level: minimal` — 不写测试文件）

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `qa.level: minimal` — 测试豁免（advisory）；若要留证据，一份「卖原料 vs 加工后卖」的结算对照笔记即可。

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/duishancun/story-001-day-budget.md`, `production/epics/duishancun/story-002-rice-jar.md`, `production/epics/duishancun/story-003-basket.md`
- Unlocks: None
