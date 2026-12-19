# Story 015: 开局视觉焦点：西田北排描边与向下箭头

> **Epic**: 堆山村
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: 2026-12-17
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief First minute`（开局第一眼只指向南边褐色空地，尤其是离院子最近的西田北排；非 Features 条目）
**Design source**: 视觉规格 `design/art/opening-guidance-visual-2026-12-19.md`（`4d703fd`）§1–§3、AC-V1 至 AC-V4、AC-V10、AC-V12 至 AC-V16、AC-V19、AC-V20；玩法规格 `design/quick-specs/opening-guidance-2026-12-19.md`（`4acf250`）§1.2 第一眼焦点。
**Estimate source**: `production/estimates/opening-guidance-2026-12-19.md`（`c716174`，推荐 3.5 天；本故事约占描边、箭头、慢呼吸与禁挡）

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**:
- N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From 视觉规格第 5 节与玩法规格 AC-4、AC-12；窗口固定 1280×720，zoom 3：*

- [x] **AC-V1 开局第一眼焦点齐全。** 对照 `production/qa/evidence/opening-guidance/01-spawn.png`（S0）：须同时见到西田北排 `(6, 10)` 与 `(8, 10)` 的暖金描边、草地格 `(5, 10)` 上的箭头，以及唯一一条行动句「WASD 走到褐色的地里，按 E 播种。」顶栏长句、左上三行目的框、底栏整行键位、田上黄字均不出现。
- [x] **AC-V2 描边只框两块。** 西田北排 `(6, 10)` 与 `(8, 10)` 外有暖金 `#f0c14a` + 深褐 `#1f1812` 描边；沿地块外沿向外扩 2 屏幕 px，线宽 2 屏幕 px，不填色，不改土色。其余 13 块地没有这套开局描边。`(10, 10)` 不描边。禁止复用近身黄框（`Color.YELLOW`、线宽 1）。
- [x] **AC-V3 箭头落点与朝向。** 草地格 `(5, 10)` 上有一枚屏幕约 48×48 的向下箭头，尖端朝下略偏右，指向 `(6, 10)` 与 `(8, 10)`，不指向未描边的 `(10, 10)` 或其他地块。箭头不在 `(11, 10)`。箭身暖金，1 px 深褐轮廓，不用纯黄。
- [x] **AC-V4 开局没有近身黄框。** 开局站在 `Spawn` 时，15 块地上都没有近身黄框，也没有地块绿字「按 E 播种」。西田北排三块距 Spawn 都 `≥ 32`。
- [x] **AC-V10 肥力数字仍在。** 15 块地上的肥力数字 `3` 都还在，开局描边没有盖住数字。
- [x] **AC-V12 南排整格可见。** 开局截图里，南排五块地（西田列 `6/8/10`、东田列 `2/4`，行 `14`）整格 `48×48` 都在底栏上沿 `y = 624` 之上，引导层没有切到南排。
- [x] **AC-V13 家与角色完整可见。** 屋门、米缸、腌菜缸、出生点角色都完整可见，没有被箭头、描边、行动句或目的框盖住。
- [x] **AC-V14 水井完整可见。** 水井井口完整可见，箭头和行动句没有画进井所在格 `(7..9, 8..9)`。箭头不进入任何可种格的 48×48 屏幕格内部，不盖住 `HouseDoor`、`RiceJar`、`PickleJar`、`Spawn` 各自整格，不进入顶栏 `y < 54`，不进入底栏 `y ≥ 624`。
- [x] **AC-V15 慢呼吸可读。** 箭头与描边在草地和褐土上都能看清轮廓。对照 **V-breath**：`01-spawn-breath-a.png` 与 `01-spawn-breath-b.png`（开局机位间隔约 0.6 秒），或 `01-spawn-breath.webm`（不少于 1.2 秒）。慢呼吸周期 1.2 秒，不透明度在 `0.70` 与 `1.00` 之间，位置不跳、线宽不变、不扫过南排。单张静帧不够判定本条。若系统或游戏提供减弱动效，则两帧或短记录里位置与不透明度都不变；工程若无减弱动效开关，先做 1.2 秒慢呼吸，不挡主路径。
- [x] **AC-V16 走路时焦点仍在。** 对照 `04-wasd-before-plot.png`（S3）：从 `Spawn` 走出第一步、且距任何田心仍 `≥ 32` 时，行动句、暖金描边、箭头仍在。

---

## Implementation Notes

*无 ADR。画法以视觉规格为准：*

- 描边只框西田北排 Plot 对应格 `(6, 10)` 与 `(8, 10)`，世界中心分别是 `(104, 168)`、`(136, 168)`。箭头落在 `(5, 10)`，世界中心 `(88, 168)`。
- 优先用现有画布画 16×16 像素箭头，不强制立刻进工程最终 PNG。若改用贴图，只需一张 `ui_guide_chevron_down_16.png`：16×16、透明底、最近邻放大到屏幕 48×48、无文字、无抗锯齿。
- 可由 `src/world/plot_overlay.gd` 转发世界层绘制，或仍由 `src/main/main.gd` 的地块绘制画出。开局引导层不得画成近身黄框。
- 近田后描边、箭头与行动句必须同一帧全部收起，由 story-016 验收。本故事保证开局与走路未近田时三层都在。
- 站在 `Spawn` 按 E 或按 T 之后，描边与箭头仍在（视觉 AC-V19）；玩法上仍不开面板、不播种、不过夜。可与 story-014 的 S1、S2 同批截图核对。
- 按 `R` 重开后，人回 `Spawn`，本故事开局焦点再次成立（视觉 AC-V20）；可与 story-014 的 S7 同批截图核对。
- 旧 `production/qa/evidence/opening-hints/` 不能沿用。实现后重拍到 `production/qa/evidence/opening-guidance/`。

---

## Out of Scope

*由相邻 story 处理，不要在这里实现：*

- Story 014：收起开局长句、三行目的、黄字键位、底栏键位；画出并保住一条行动句
- Story 016：近田同帧收起、院内面板期间藏起、首次播种后不再出现、红砖楼短句
- Story 011–013：先补地
- 「按 T 回家过夜」摆放
- 15 块地同时描边、压暗院子、南排第 14 行当焦点

---

## Files

- `src/main/main.gd`
- `src/world/plot_overlay.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**:
- 保留 1280×720 截图于 `production/qa/evidence/opening-guidance/`：至少 `01-spawn.png`、`04-wasd-before-plot.png`，以及 V-breath 两帧或短记录。
- 签核写在 `production/qa/evidence/story-015-opening-guidance-focus-evidence.md`。
- 不得沿用 `production/qa/evidence/opening-hints/`。
- 慢呼吸与位置不跳：单张静帧不够；feel 半边（呼吸节奏是否「慢」）可 DEFERRED 到后续手感验收，但连拍或短记录必须留下。

**Status**: [x] Verified — `production/qa/evidence/opening-guidance/`（独立实机 1280×720 / zoom 3；签核 `production/qa/evidence/story-015-opening-guidance-focus-evidence.md`）

---

## Dependencies

- Depends on: `production/epics/duishancun/story-014-opening-guidance-hud.md`（行动句与开局收字先在，本故事才能对照 AC-V1 的「唯一一条行动句」）
- Unlocks: `production/epics/duishancun/story-016-opening-guidance-reveal.md`

## Completion Notes
**Completed**: 2026-12-19
**Criteria**: 10/10 passing
**Deviations**: None
**Test Evidence**: production/qa/evidence/opening-guidance/ ；签核 production/qa/evidence/story-015-opening-guidance-focus-evidence.md
**Reviewed by**: self, no independent review

## Calls beyond the design
- none beyond the design
