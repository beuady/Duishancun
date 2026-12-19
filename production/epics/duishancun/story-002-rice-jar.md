# Story 002: 米缸与背篓分开：晚饭吃你留的、卖菜卖你挑的

> **Epic**: 堆山村
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-18

## Context

**GDD**: `design/game-brief.md`

**Requirement**: `Brief MVP feature 2`（米缸与背篓分开：晚饭吃你留的、卖菜卖你挑的，取代自动吃菜 + 一次全卖）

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

- [ ] 背篓与米缸是两个独立容器，各有存量；收获的作物先进背篓。
- [ ] 在自家院内按 E 能在两者之间拨菜：拨进米缸，或把米缸的菜拨回背篓。
- [ ] 晚饭只消耗米缸里的存粮；背篓里的作物不参与晚饭结算。
- [ ] 在大平镇卖菜只卖背篓里的作物；米缸里的口粮不会被卖掉。
- [ ] 卖菜不再「一次全卖」：玩家逐样选择要卖的作物与份数。
- [ ] 晚饭按家里人口数扣米缸食物值（作物 food 值 1–3）；吃饱时安居 +4。
- [ ] 米缸不够时按缺少份数安居 −7/份，并明确提示还差几份。
- [ ] 安居降到 0：出现「一家挨饿散伙」，本局结束并可重开。
- [ ] 达成安居乐业的条件不变：两层红砖楼（500 文）+ 安居 ≥ 80。

---

## Implementation Notes

*无 ADR；要点是「系统不再替玩家做决定」：*

- 口粮结算是本作的核心决定点，提示必须写清差几份、差哪顿，不要只说「没吃饱」。
- 拨菜是最频繁的操作，做成一次 E 拨一份或成组拨，别让玩家为了 4 份口粮按 4 次以上（brief 的 kill condition 就是「烦」）。
- 卖菜从「全卖」改为按作物挑选：保留一次「卖出该作物全部」的快捷键，但价格会因压价下滑（Story 004）。
- 米缸与背篓分开后，`inventory` 单数组要拆成两组；原型里的 `sell_all()` 和 `next_day()` 的吃饭段都要重写。

---

## Out of Scope

*由相邻 story 处理，不要在这里实现：*

- Story 001：体力预算与 T 的过夜限制
- Story 003：背篓上限、变蔫与米缸不腐坏
- Story 004：压价与回涨
- Story 006：加工品也能进米缸

---

## Files

- `src/food/rice_jar.gd`
- `src/market/market_stall.gd`
- `src/config/game_config.gd`
- `src/world/farm_world.gd`
- `src/main/main.gd`
- `data/config.json`
- `data/config-notes.md`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `qa.level: minimal` — 测试豁免（advisory）；若要留证据，一份记录「留 N 份 vs 全卖」两次结算的 playtest 笔记即可。

**Status**: [x] `production/qa/evidence/story-002-rice-jar/`（01–10 截图、evidence.md、stamp.txt）

---

## Dependencies

- Depends on: `production/epics/duishancun/story-001-day-budget.md`
- Unlocks: `production/epics/duishancun/story-003-basket.md`, `production/epics/duishancun/story-004-price-board.md`, `production/epics/duishancun/story-006-preserves.md`

## Completion Notes
**Completed**: 2026-12-18
**Criteria**: 9/9 passing
**Deviations**: 故事头写 Manifest Version N/A，现行 control manifest 是 2026-12-17
**Test Evidence**: `production/qa/evidence/story-002-rice-jar/`（Integration 测试在 qa.level minimal 豁免；验收用实机截图）
**Reviewed by**: self, no independent review
**Same-seed run**: 无 grow 回放记录

## Calls beyond the design
- 成组拨菜一次 4 份（`data/config.json` 的 `food.transfer_batch_size`） · kept 2026-12-18
- 院内面板用 D/E 拨进、A/X 拨回、F 一键凑够晚饭（`src/main/main.gd`） · kept 2026-12-18
- 晚饭按作物表顺序扣米缸（`src/food/rice_jar.gd`） · kept 2026-12-18
- 山货可以拨进米缸顶口粮（`src/world/farm_world.gd`） · kept 2026-12-18
