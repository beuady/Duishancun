# Story 023: 按 R 先出确认弹窗，Enter 重开，Esc 取消

> **Epic**: 堆山村
> **Status**: Complete
> **Layer**: Core
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief Goal & fail state`（失败后可重开；非 Features 条目）
**Design source**: 短规格 `design/quick-specs/ux-feel-2026-12-19.md`（复审 APPROVED，记录 `6ea63b5`，规格提交 `0b1d0df`）§3 New Rules 打开/确认/取消、补充规则第 2、5–9 条，以及 AC「自由行走 / Enter / Esc / 切图中 / 失败 / 结局 / No regression」；互动 `design/gdd/movement-interaction.md` Core Rules 第 5 条、States 表 `CONFIRM_RESTART`；HUD `design/gdd/hud-feedback.md` Core Rules 第 7、8 条；体力 `design/gdd/stamina-day-cycle.md` `GAME_OVER`；家园 `design/gdd/homestead-progression.md` 失败/结局离开条件（GDD 同步 `55920f0`，GDD 同步复审 APPROVED，记录 `3ea2b38`）。
**Estimate source**: `production/estimates/ux-feel-2026-12-19.md`（`06af400`，推荐 3 天；本故事约占确认状态、弹窗、失败/胜利/切图先确认）

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**:
- N/A (minimal — no control manifest)

---

## Acceptance Criteria

*对着短规格 §3。验收窗口固定 1280×720。确认键写死 `Enter`，取消键写死 `Esc`。弹窗打开期间的 `Q`、拨菜、滚轮、卖菜 `Enter` 冻结由 story-024 收口；本故事须先让确认状态存在，且自由行走时 `E`、`T`、`WASD` 不生效。跑游戏用 `godot-nofocus --path . --windowed --resolution 1280x720`。*

- [x] **自由行走先确认。** 自由行走时按 `R`，先出现确认弹窗，天数和位置不变。弹窗正文必须能读出两件事：确认会重开本局；取消则继续当前局。必须同时写出 `Enter` 和 `Esc`。建议句：「要重开本局吗？Enter 确认，Esc 取消。」
- [x] **Enter 确认重开。** 弹窗打开时按 `Enter`，回到第 1 天家园 `Spawn`。确认后的重开结果与现行 `_reset()` 相同。开局引导按现行再出现。
- [x] **Esc 取消。** 弹窗打开时按 `Esc`，弹窗关闭，天数、体力、位置、面板与打开前相同。
- [x] **自由行走时玩法键不生效。** 弹窗打开时按 `E`、`T`、`WASD`，不播种、不过夜、不走路、不重开。
- [x] **再按 R 不重开。** 弹窗打开时再按 `R`，弹窗保持打开，不重开。
- [x] **切图中先确认。** 切图过程中按 `R`，先出确认弹窗，不立刻重开；天数、体力、背篓与按 `R` 前相同。确认后才重开；取消后不重开，本局进度不变。
- [x] **失败画面先确认。** 失败画面按 `R` 先出确认；`Esc` 后仍是失败画面；`Enter` 后才重开。
- [x] **结局画面先确认。** 结局「安居乐业」画面同样：`R` 打开确认，`Enter` 重开，`Esc` 回到结局画面。
- [x] **No regression。** 确认重开后的第 1 天规则、开局引导、晴雨与现行重开一致。`E` 仍是互动键。第一次按 `R` 只出确认，开局行动句不因此再出现。

---

## Implementation Notes

*无 ADR。实现以已通过短规格与已写死先确认的互动文档为准：*

- 任意时刻按 `R`（含 `GAME_OVER`、`ENDING`、`TRANSITIONING`）先打开确认弹窗，不立刻 `_reset()`。打开时本局天数、体力、田、背篓、米缸、金钱、安居、所在地图、面板都不改。
- 确认键、取消键写死 `Enter`、`Esc`。不得改用别的键，也不得写成「确认或取消」这种含糊说法。
- `Enter` 只确认重开，执行现行 `_reset()`：回到第 1 天，人回家园 `Spawn`。
- `Esc` 关掉弹窗，回到打开前的模式：自由行走回 `NONE`；打开前是失败或结局，回到失败或结局；打开前是切图中，取消后不重开。确认须记住打开前模式。取消后若切图已结束，按切图完成规则收口，不得卡在确认或误回 `NONE` 时重开。
- 弹窗打开期间 `can_walk()` 为假。`src/world/player.gd` 已用该门停步，预期不改该文件。
- 失败面板、胜利面板须能读出确认与取消。现行「按 R 重开新局」「按 R 重开」实现时改成先确认，避免和确认规则打架。底栏「R重开」规格未单列改写，实现时顺手核对。
- 确认弹窗可画在 `draw_overlay()` 这一层。`src/main/screen_overlay.gd` 预期不改脚本。
- 主改 `src/main/main.gd` 的 `KEY_R`、确认状态、`Enter`/`Esc`、失败/胜利/切图入口。
- 弹窗打开期间 `Q`、`D`、`A`、`X`、`Backspace`、滚轮、卖菜 `Enter` 的冻结由 story-024 实现并验收。本故事不得把这些键写成可以关面板或卖菜。

**风险 / 备注（复审建议，本次不改 GDD）：**
- `rice-jar-wellbeing.md`、`calendar-weather.md`、`basket-inventory.md`、`market-pricing.md` 仍把按 `R` 写成重开结果。输入以已写死先确认的 `movement-interaction.md` 为准。
- 音效触发应跟确认后的重开，不跟第一次按 `R`。本次不改音效文档。

---

## Out of Scope

*由相邻 story 或本轮明确不做：*

- Story 024：确认弹窗打开期间冻结 `Q`、拨菜键、滚轮、卖菜 `Enter`，以及取消后原面板仍在
- Story 021：没体力按键前可见
- Story 022：北上堆山只切一次
- 不改开局行动句原文和时机、雨丝画法、市场长按调份数、`Spawn` 规则
- 不改规格正文，不改 GDD，不改音效文档

---

## Files

- `src/main/main.gd`
- `production/qa/evidence/ux-feel/023-evidence.md`
- `production/qa/evidence/ux-feel/023-probe-log.txt`
- `production/qa/evidence/ux-feel/023-01-walk-r-confirm.png`
- `production/qa/evidence/ux-feel/023-02-walk-esc-cancel.png`
- `production/qa/evidence/ux-feel/023-03-enter-reset-spawn.png`
- `production/qa/evidence/ux-feel/023-04-transition-r-confirm.png`
- `production/qa/evidence/ux-feel/023-05-gameover-r-confirm.png`
- `production/qa/evidence/ux-feel/023-06-gameover-esc.png`
- `production/qa/evidence/ux-feel/023-08-ending-r-confirm.png`
- `production/qa/evidence/ux-feel/023-09-ending-esc.png`

（`qa.level: minimal` — 不写测试文件）

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- `qa.level: minimal`：单元测试豁免。UI 故事仍须保留 1280×720 截图。
- 实现后证据放到 `production/qa/evidence/ux-feel/`。
- 至少覆盖：自由行走按 `R` 后的确认弹窗（能读出 `Enter` 与 `Esc`）；`Enter` 后第 1 天家园 `Spawn`；`Esc` 后本局不变；切图中按 `R` 先确认；失败画面 `R` / `Esc` / `Enter`；结局画面同样三步。
- 跑游戏：`godot-nofocus --path . --windowed --resolution 1280x720`。不要改 `/Applications/Godot.app`。

**Status**: [x] Verified — `production/qa/evidence/ux-feel/`（实机 1280×720；`023-evidence.md`、`023-probe-log.txt`、`023-01` 至 `023-06`、`023-08`、`023-09`）。

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/duishancun/story-024-restart-confirm-freeze.md`

## Completion Notes
**Completed**: 2026-12-19
**Criteria**: 9/9 passing
**Deviations**: None
**Test Evidence**: `production/qa/evidence/ux-feel/` ；探针日志 `production/qa/evidence/ux-feel/023-probe-log.txt`。`qa.level: minimal` 豁免测试文件；1280×720 截图仍保留。8 张 PNG 均为 1280×720。无 stamp，证据是否旧于代码无法从收据判断。失败与结局按 Enter 后的重开画面与 `023-03` 同态，探针已记录，未重复截图。
**Reviewed by**: self, no independent review
**Run result**: OBSERVED — 实机 1280×720。自由行走按 `R` 出现确认弹窗，正文「要重开本局吗？Enter 确认，Esc 取消。」`Esc` 后弹窗关闭，人仍在原处，天数体力不变，`E` 仍能写出播种提示。`Enter` 后回到第 1 天家园 `Spawn`，开局行动句再出现。切图后确认仍开着，人在堆山，没有重开。失败和结局画面按 `R` 先出确认，`Esc` 后仍停在原画面。失败与结局按 `Enter` 后回到第 1 天家园 `Spawn`。

## Calls beyond the design
- 确认弹窗用独立开关记住打开前模式（`src/main/main.gd` `_confirm_restart` / `_confirm_return_mode`） · kept 2026-12-19
- 失败/胜利面板底句改成「按 R 先确认。Enter 重开本局，Esc 取消。」（`src/main/main.gd`） · kept 2026-12-19
- 底栏「R重开」改成「R先确认」（`src/main/main.gd` `CONTROLS_HINT`） · kept 2026-12-19
- 确认弹窗画成屏幕中央深色底、金色描边（`src/main/main.gd` `_draw_restart_confirm`） · kept 2026-12-19
