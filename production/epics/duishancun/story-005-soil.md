# Story 005: 地会累：连作减产、轮作休耕恢复

> **Epic**: 堆山村
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/game-brief.md`

**Requirement**: `Brief MVP feature 5`（地会累：连作减产，轮作或休耕恢复）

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

- [ ] 每块地有肥力值（初始 3，上限 3）。
- [ ] 连续种同一种作物、收获后该地肥力 −1；换一种作物收获后肥力 +1（至多回到 3）。
- [ ] 肥力决定产量：3 → 2 份，2 → 1 份，1 → 1 份且提示这块地该休耕了。
- [ ] 地空着过一个夜晚（休耕）恢复 1 点肥力。
- [ ] 地块当前肥力在地图上可辨认（土色深浅或数字）。
- [ ] 15 块地不能一直全种同一种作物还拿满产——想拿 2 份就得换着种。

---

## Implementation Notes

*无 ADR；要点是让「换着种」和「留种不种」都成为可行做法：*

- 肥力挂在每块地（plot）上，和作物索引一起存；收获时按「本次作物 == 上次作物」判断连作。
- 休耕恢复发生在过夜结算里：地是空的 → +1 肥力。别额外加一个操作。
- 产量三档（2/1/1）只是初始曲线；`HARVEST_YIELD` 常量要拆成按地力取值。
- 视觉可读性：土色或地块角落的数字，让玩家不用点开就知道哪块地该歇了。

---

## Out of Scope

*由相邻 story 处理，不要在这里实现：*

- Story 001：体力预算（休耕不消耗体力）
- Story 006：加工品没有地与肥力概念
- 留种（brief 的 Out of scope 已排除）

---

## Files

- `src/farm/soil.gd`
- `src/config/game_config.gd`
- `src/world/farm_world.gd`
- `src/main/main.gd`
- `data/config.json`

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

- Depends on: `production/epics/duishancun/story-001-day-budget.md`
- Unlocks: None

---

## Completion Notes
**Completed**: 2026-12-19
**Criteria**: 6/6 passing
**Deviations**: None
**Test Evidence**: waived at qa.level minimal（实机 1280×720 截图与验收记录见 `production/qa/evidence/story-005-soil/evidence.md`）
**Reviewed by**: self, no independent review

## Calls beyond the design
- none beyond the design
