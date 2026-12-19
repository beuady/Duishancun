# Story 016: 引导收起、分步露出与红砖楼短句

> **Epic**: 堆山村
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-17
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief First minute`（走近田后行动句消失，改由地块提示接手；「盖成红砖楼」第一次过夜与第一次打开院内面板先到先出现；非 Features 条目）
**Design source**: 玩法规格 `design/quick-specs/opening-guidance-2026-12-19.md`（`4acf250`）§1.4、§2.3、§4、AC-7 至 AC-9、AC-12、AC-13；视觉规格 `design/art/opening-guidance-visual-2026-12-19.md`（`4d703fd`）§4、AC-V17、AC-V18、AC-V21、AC-V22。HUD 见 `design/gdd/hud-feedback.md` Core Rules #9；互动提示何时出现/消失见 `design/gdd/movement-interaction.md`（不改 E/T 判定）。
**Estimate source**: `production/estimates/opening-guidance-2026-12-19.md`（`c716174`，推荐 3.5 天；本故事约占结束条件、键位晚露、院内面板与红砖楼短句）

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**:
- N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From 玩法规格第 5 节与视觉规格第 5.4 节；窗口固定 1280×720：*

- [x] **AC-7 近田后改由地块提示接手。** 对照 `production/qa/evidence/opening-guidance/05-near-plot.png`（S4）：走近一块空地、距该田心 `< 32`、尚未播种时，该块高亮，出现现行播种提示；开局行动句不在画面上。此时按 E 能种下当前选种（默认白菜）。
- [x] **AC-V17 近田同一帧收起三层。** 对照 S4：走到一块空地、距该田心不到 32 时，行动句、暖金描边、箭头在同一帧消失；该块出现现行黄框和播种提示。不得只收其中一层。顶栏第二行仍暂隐；底栏整行键位仍暂隐；左上三行框仍不出现。顶栏状态、底栏背篓、底栏米缸够吃行继续在。近田后再走开，行动句、描边、箭头都不得唤回。
- [x] **AC-8 第一步之后键位回来。** 对照 `06-after-plant.png`（S5）：本局成功播下第一块地之后，底栏恢复现行键位说明行（含移动、互动、选种、过夜、重开）。画面上没有开局行动句。未浇水的地走近后出现现行浇水提示。不新做浇水教程步骤。
- [x] **AC-V18 播种后引导层不再出现。** 对照 S5：本局成功播下第一块地之后，底栏恢复现行键位说明行；开局行动句、暖金描边、箭头不再出现。顶栏第二行开局长句仍不恢复。
- [x] **AC-13 播种前关上院内面板后行动句回来。** 对照 `07-yard-panel-closed.png`（S6）：播种前打开院内面板再关掉，人尚未近田时，开局行动句仍在，全文为「WASD 走到褐色的地里，按 E 播种。」画面上不得把拨缸写成当前第一步。若 S6 之前已第一次打开院内面板，允许同时看到已出现的「盖成红砖楼」。打开又关闭院内面板本身不结束开局引导。
- [x] **AC-V21 面板打开期间藏起、关闭后按条件恢复。** 对照 `07-yard-panel-open.png`（V-yard-open）：播种前打开院内面板期间，行动句、暖金描边、箭头都不出现。对照 S6：关掉面板后，若本局尚未播种且距任何田心仍 `≥ 32`，三者同一帧恢复，行动句全文是「WASD 走到褐色的地里，按 E 播种。」若已播种或已近田，三者都不恢复。恢复后仍不得挡南排、屋门、米缸、腌菜缸、水井。
- [x] **AC-9 红砖楼句按先到时机出现。** 对照 S0：画面上不得出现「盖成红砖楼」。对照 `11-first-yard-panel.png`（S10）：本局尚未过夜时，第一次打开院内面板后须能读到「盖成红砖楼」。对照 `12-first-night.png`（S11）：本局尚未打开过院内面板时，第一次成功过夜后须能读到「盖成红砖楼」。两条路径都只出现一行短句，不得恢复左上三行目的框。院内面板里的房屋行仍按现行规则，不在本条判定。已出现的短句不因关掉院内面板而收回。
- [x] **AC-V22 红砖楼短句摆放与禁挡。** 对照 S0，画面上不得出现「盖成红砖楼」。对照 S10：短句不被院内面板盖住，也没有恢复左上三行目的框。对照 S11：须能读到同一行短句，且没有恢复左上三行目的框。短句 13 px、现行 HUD 白字，贴在顶栏下沿之下、画面右侧（顶边 `y ≥ 58`，右缘不超过 `x = 1264`）；不得回到左上三行目的框原来的位置。短句不挡西田北排、南排、屋门、米缸、腌菜缸、水井。过夜后若因第一次过夜才出现，顶栏第二行仍按现行规则写过夜结算战报；红砖楼短句另起一行，不写进战报里。可用「攒钱把老瓦房盖成红砖楼」，须能读到「盖成红砖楼」。
- [x] **AC-12 视觉规格对齐。** 对照 S0、S3、S4、S5：焦点、层次、高亮、字是否挡田，按视觉规格验收。本故事判定收起与露出后的画面；开局焦点细节由 story-015 判定。
- [x] **本轮不做「按 T 回家过夜」。** 玩法规格 §2.3 步 3 写的是「可以出现……若保留」；视觉规格尚未给摆放。实现后画面上不得新做这一句。可过夜仍走近屋门、米缸或腌菜缸后按 T，沿用现行判定。

---

## Implementation Notes

*无 ADR。只读玩法状态，不改判定：*

- 结束条件：玩家走近任一块田（距田心 `< 32`），或本局成功播下第一块地，二者先到的那一帧，开局行动句、暖金描边、向下箭头必须同一帧全部收起。不得用「尚未近田、也尚未播种」决定是否显示。
- 首次播种可用「本局是否已有地块已种下」只读判断，不必改播种扣费与拒绝。
- 第一次成功播种之后，恢复现行底栏键位行。选种键说明随这一行出现。
- 院内面板打开期间：行动句、描边、箭头都先藏起。若这是本局第一次打开院内面板，且「盖成红砖楼」尚未出现，则出现这一行短句。
- 面板关闭之后：若本局尚未播种且距任何田心仍 `≥ 32`，三者同一帧一起恢复。已出现的红砖楼短句继续在。
- 同一局里引导结束后，走路、切图、过夜都不再把开局行动句唤回。按 `R` 重开后，开局引导再出现一次。
- 失败或胜利面板出现后，只保留现行「按 R 重开」；开局行动句不叠在结局上。
- 第 1 天未播种就走到大平镇时：引导未结束且不在结局上，则行动句仍按未结束规则处理。不改卖菜判定。
- 近田 / 关面板「同一帧」若单张静帧不够判定，可补近田瞬间与关面板瞬间的连拍，仍放到 `production/qa/evidence/opening-guidance/`。
- 旧 `production/qa/evidence/opening-hints/` 不能沿用。

---

## Out of Scope

*由相邻 story 处理，不要在这里实现：*

- Story 014：开局收字与行动句本身的第一眼、走路、Spawn 按键、R 重开
- Story 015：描边、箭头、慢呼吸的开局画法与禁挡
- Story 011–013：先补地
- 「按 T 回家过夜」这一句（视觉规格尚未给摆放）
- 完整教程系统、教程关、逐步强制、跳过按钮、教程存档字段
- 改玩法数值、互动半径、Spawn 规则

---

## Files

- `src/main/main.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- `qa.level: minimal`：单元测试豁免。本故事有玩家可见画面，仍须保留 1280×720 截图。
- 重拍到 `production/qa/evidence/opening-guidance/`：至少 `05-near-plot.png`、`06-after-plant.png`、`07-yard-panel-open.png`、`07-yard-panel-closed.png`、`11-first-yard-panel.png`、`12-first-night.png`。S0 用于判定开局无「盖成红砖楼」。
- 不得沿用 `production/qa/evidence/opening-hints/`。

**Status**: [x] Verified — `production/qa/evidence/opening-guidance/`（独立实机 1280×720 / zoom 3）

---

## Dependencies

- Depends on: `production/epics/duishancun/story-014-opening-guidance-hud.md`, `production/epics/duishancun/story-015-opening-guidance-focus.md`
- Unlocks: None

## Completion Notes
**Completed**: 2026-12-19
**Criteria**: 10/10 passing
**Deviations**: None
**Test Evidence**: production/qa/evidence/opening-guidance/ ；独立核对日志 production/qa/evidence/opening-guidance/story-016-independent-verify-log.txt。`qa.level: minimal` 豁免 Integration 测试；画面截图仍保留。`07-yard-panel-open.png` 与 `11-first-yard-panel.png` 为同一状态（本局尚未过夜、第一次打开院内面板），MD5 相同。
**Reviewed by**: self, no independent review
**Run result**: OBSERVED — 独立实机 1280×720 / zoom 3。近田后行动句、描边、箭头收起并由播种提示接手；走开后不唤回；播种后底栏键位恢复；院内面板打开时引导藏起、关闭后行动句回来；红砖楼短句在第一次打开院内面板与第一次过夜两条路径出现。

## Calls beyond the design
- none beyond the design
