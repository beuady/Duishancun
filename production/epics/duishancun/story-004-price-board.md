# Story 004: 市场会压价：卖多了跌价、隔天回涨

> **Epic**: 堆山村
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/game-brief.md`

**Requirement**: `Brief MVP feature 4`（市场会压价：同一作物卖多下滑、隔天回涨；赶集日 1.6x 保留）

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

- [x] 每种作物有基础价；同一周期内每卖出 1 份，该作物收购价按固定比例下滑（默认每份 −8%，下限为基础价的 40%）。
- [x] 压价按作物独立计算：卖红苔菜不影响白菜的收购价。
- [x] 每过一次夜，各作物收购价向基础价回涨一档（默认 +20% 基础价），直到恢复。
- [x] 赶集日（每 3 天）的 1.6x 热销价叠加在当日压价后的价格上，但不会取消压价。
- [x] 卖菜界面显示每种作物的当前收购价，玩家在卖之前看得见压价。
- [x] 压价生效后，「一次全卖同一种作物」的净入明显低于「分批或换样卖」，玩家能自己发现。

---

## Implementation Notes

*无 ADR；要点是价格必须可视，否则玩家只感到被惩罚：*

- 价格状态按作物独立存：`base`、`current`、`sold_this_cycle`。过夜时 `current` 回涨，`sold_this_cycle` 清零。
- 卖菜界面每次显示「当前价 / 基础价」与「再卖 1 份会掉到多少」，让决定在按 E 之前就能做出。
- 赶集日的 1.6x 是乘数，叠在压价后的价格上；原型里 `get_crop_price()` 的写法可以直接沿用思路。
- 初始数值（−8%、40% 下限、+20% 回涨）集中在一处可调。

---

## Out of Scope

*由相邻 story 处理，不要在这里实现：*

- Story 002：卖菜按作物挑选（本 story 假设挑选已在）
- Story 003：变蔫导致的卖价减半（与压价叠加，但由 003 实现）
- Story 006：加工品不受当日压价直接影响

---

## Files

- `data/config.json`
- `src/config/game_config.gd`
- `src/market/price_board.gd`
- `src/market/market_stall.gd`
- `src/world/farm_world.gd`
- `src/main/main.gd`

---

## QA Test Cases

来源：`production/qa/qa-plan-sprint-001-2026-12-17.md`。`qa.level: minimal`，不要求自动化测试。−8% 按基础价（千分比每份 −80，下限 400，过夜 +200）。手测：

- [x] 每种作物有基础价。同一周期内每卖出 1 份，该作物收购价下降基础价的 8%，不低于基础价的 40%。
- [x] 压价按作物分开。卖红苔菜之后，白菜的收购价不变。
- [x] 每过一夜，各作物收购价向基础价回升一档，幅度为基础价的 20%，直到回到基础价。没有过夜时价格不回升。
- [x] 赶集日（每 3 天）的 1.6x 乘在当天已经压过的价格上，不会把价格拉回未压价的基础价。
- [x] 卖菜界面在确认卖出之前显示该作物的当前收购价。压价之后，这个数字低于基础价。
- [x] 一次卖掉多份同一种的实收，低于按卖出前单价乘以份数。基础价 7 的白菜、未压价、非赶集：第一份 7 文、第二份 6 文，合计 13 文，不是 14 文。换一种卖时，另一种仍按自己的基础价。

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `qa.level: minimal` — 测试豁免（advisory）。

**Status**: [x] `production/qa/evidence/story-004-price-board/`（01–05 截图、evidence.md、stamp.txt）

---

## Dependencies

- Depends on: `production/epics/duishancun/story-002-rice-jar.md`
- Unlocks: None

---

## Completion Notes
**Completed**: 2026-12-19
**Criteria**: 6/6 passing
**Deviations**: None
**Test Evidence**: waived at qa.level minimal; 1280×720 实机验收证据见 `production/qa/evidence/story-004-price-board/`
**Reviewed by**: self, no independent review

## Calls beyond the design
- none beyond the design
