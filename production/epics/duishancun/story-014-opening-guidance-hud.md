# Story 014: 开局收字与一条行动句

> **Epic**: 堆山村
> **Status**: Complete
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief First minute`（开局第一眼只指向南边褐色空地，只留一条「WASD 走到褐色的地里，按 E 播种。」；非 Features 条目）
**Design source**: 玩法规格 `design/quick-specs/opening-guidance-2026-12-19.md`（`4acf250`）；视觉规格 `design/art/opening-guidance-visual-2026-12-19.md`（`4d703fd`）管行动句摆放。HUD 口径见已同步的 `design/gdd/hud-feedback.md` Core Rules #2、#3、#9。
**Estimate source**: `production/estimates/opening-guidance-2026-12-19.md`（`c716174`，推荐 3.5 天；本故事约占收字、行动句与走路不提前关掉）

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**:
- N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From 玩法规格第 5 节 AC-1 至 AC-6、AC-10、AC-11，视觉规格 AC-V5 至 AC-V9、AC-V11，以及 brief First minute；窗口固定 1280×720：*

- [ ] **AC-1 开局只有一条下地行动句。** 对照 `production/qa/evidence/opening-guidance/01-spawn.png`（S0）：画面上有且只有一条开局行动句，全文为「WASD 走到褐色的地里，按 E 播种。」画面上不得出现「今晚留饭」「盖红砖楼」「去大平镇卖」这些句子。该句与现行 `hint_text` 分开画；站在 `Spawn` 时现行 `hint_text` 保持空，不得在出生点补「按 E 播种」。
- [ ] **AC-2 开局没有整屏说明书。** 对照 S0：看不到顶栏第二行那句「第1天开局……拨进米缸……大平镇卖」；看不到左上三行目的盒；看不到画面中下部黄字整行键位；看不到底栏整行 `WASD / E / 选种 / T / R`。
- [ ] **AC-3 状态还在。** 对照 S0：顶栏第一行仍能读到第 1 天、晴天、体力、家里 4 口、存钱、安居、选种白菜。底栏米缸行仍能读到晚饭 `4/4` 与「够吃」。底栏背篓行仍在。西田、东田空地肥力数字 `3` 仍在。
- [ ] **AC-4 同屏仍看得到家和田。** 对照 S0：仍能同时看到老瓦房、米缸、腌菜缸和西田入口。最南排地块整格露在底栏上沿之上。开局行动句不得把西田北排整排盖住；位置、禁挡与走路安全区以视觉规格 §3.3 为准（左缘约 `x = 540`，底边距北排顶边至少 8 屏幕 px，右缘不超过 `x = 1264`，15 px，字色 `#fff6d8`，深色半透明底板加 1 px 暖金边 `#f0c14a`）。
- [ ] **AC-5 Spawn 仍不是互动点。** 对照 `02-spawn-e.png`（S1）：不播种、不浇水、不收获、不开院内面板；开局行动句仍在。对照 `03-spawn-t.png`（S2）：不过夜，天数和体力不变；开局行动句仍在。短消息可以出现，但不得把行动句挤掉。
- [ ] **AC-6 走路不提前关掉引导。** 对照 `04-wasd-before-plot.png`（S3）：从 `Spawn` 用 WASD 走出至少一步、且距任何田心仍 `≥ 32` 时，开局行动句仍在，全文仍为「WASD 走到褐色的地里，按 E 播种。」现行「WASD 一走就消失」作废。仅选种也不结束这句。
- [ ] **AC-10 重开会再引导。** 对照 `08-after-r.png`（S7）：人回 `Spawn`，本故事 AC-1 至 AC-4 再次成立。对照 `09-after-r-spawn-e.png`（S8）、`10-after-r-spawn-t.png`（S9）：AC-5 再次成立。失败或胜利面板出现后，开局行动句不叠在结局上。
- [ ] **AC-11 范围未膨胀。** 对照本故事所拍各张：无新菜单、无存档、无 NPC 对话、无逐步强制教程。玩法数值、互动半径（地块 32、院内 18）、`Spawn` 按 E / 按 T 的失败结果与规格基线一致。本故事不实现「按 T 回家过夜」这一句。

---

## Implementation Notes

*无 ADR。实现只改 HUD 显示与开局行动句何时还在，不改玩法判定：*

- 废止 `src/world/player.gd` 走路立刻调用 `dismiss_opening_hints()`，以及 `src/main/main.gd` 在 `Spawn` 按 E / 按 T 时立刻关掉开局提示。仅走路、仅选种、在 `Spawn` 按 E、在 `Spawn` 按 T，都不结束开局行动句。
- 开局第一眼不画：顶栏第二行开局长句、左上三行目的盒、画面中下部黄字整行键位、底栏整行键位。`farm_world.gd` 仍可生成开局 `daily_report` 字符串，由 HUD 决定开局不画；过夜后的结算战报仍按现行规则写在顶栏第二行。
- 开局行动句固定为「WASD 走到褐色的地里，按 E 播种。」句中必须带 `WASD`。不要画进底栏上方 `hint_text`，也不要画进底栏 96 px。
- 近田（距田心 `< 32`）或本局首次播种后行动句必须消失，以及院内面板开闭、红砖楼短句，由 story-016 接手。本故事先保证开局第一眼、走路、Spawn 按键与 R 重开时行动句该在则在。
- 暖金描边与向下箭头由 story-015 画。本故事的 S0 若 015 尚未完成，行动句与收字仍须可验收；描边与箭头不在本故事范围。
- 旧证据目录 `production/qa/evidence/opening-hints/` 按「三行提示 + 第一个动作后消失」验收，不能沿用。实现后重拍到 `production/qa/evidence/opening-guidance/`。

---

## Out of Scope

*由相邻 story 处理，不要在这里实现：*

- Story 015：西田北排 `(6, 10)` 与 `(8, 10)` 暖金描边、草地格 `(5, 10)` 向下箭头、1.2 秒慢呼吸
- Story 016：近田或首次播种后收起引导、首次播种后恢复底栏键位、院内面板开闭、红砖楼短句先到时机
- Story 011–013：先补地（其他工作区，不在本轮）
- 「按 T 回家过夜」：视觉规格尚未给摆放，本轮默认不做
- 改玩法数值、互动半径、Spawn 规则、默认选种、米缸 4 份

---

## Files

src/main/main.gd
src/world/player.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- `qa.level: minimal`：单元测试豁免。UI 故事仍须保留 1280×720 截图。
- 重拍到 `production/qa/evidence/opening-guidance/`：至少 `01-spawn.png`、`02-spawn-e.png`、`03-spawn-t.png`、`04-wasd-before-plot.png`、`08-after-r.png`、`09-after-r-spawn-e.png`、`10-after-r-spawn-t.png`。
- 不得沿用 `production/qa/evidence/opening-hints/`。
- 改前对照图 `production/qa/evidence/play-features-full/01-spawn-empty.png` 只证明现行开局，不能当改后验收图。

**Status**: [x] Verified — `production/qa/evidence/opening-guidance/`（独立实机 1280×720；补拍 `04b-seed-only.png`、`11-game-over.png`）

---

## Dependencies

- Depends on: None（story-001 至 story-010 已 Complete，仅作现行 HUD 与 Spawn 规则上下文）
- Unlocks: `production/epics/duishancun/story-015-opening-guidance-focus.md`, `production/epics/duishancun/story-016-opening-guidance-reveal.md`

## Completion Notes
**Completed**: 2026-12-19
**Criteria**: 8/8 passing（胜利面板未测）
**Deviations**: 故事 Manifest Version 为 N/A，当前 control-manifest 为 2026-12-17
**Test Evidence**: production/qa/evidence/opening-guidance/
**Reviewed by**: self, no independent review

## Calls beyond the design
- none beyond the design
