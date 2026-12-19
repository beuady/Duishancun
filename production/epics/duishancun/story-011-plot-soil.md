# Story 011: 先补地：空地浅垄与地累留在地上

> **Epic**: 堆山村
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief MVP feature 5`（地会累：连作减产，轮作或休耕恢复；刚收完、地累、歇过要能从 15 块田上读出）
**Design source**: `design/quick-specs/plot-feel-2026-12-19.md`（`16cf786`，复审 APPROVED）；画法 `design/art/plot-feel-visual-2026-12-19.md`（`f0d6312`，复审 APPROVED）
**Estimate source**: `production/estimates/plot-feel-2026-12-19.md`（推荐 3 天；本故事约占其中土相与地累）

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**:
- N/A (minimal — no control manifest)

---

## Acceptance Criteria

*读法对着玩法规格第 4 节；画法对着视觉规格第 4 节。验收分辨率 1280×720，zoom 3。旧图只作对照，不能当通过证据。*

- [x] 玩法 AC-1：新开一局、能看见西田时，15 块都无作物，地角肥力 `3`，没有刚收完痕迹，也没有「空着、还没歇成」痕迹。
- [x] 视觉 AC-P1：开局 15 块空地都是深褐土 + 3 条浅垄 + 左下 `3`，没有嫩芽、残茬、淡茬、草芽、蓝点、黄标。
- [x] 玩法 AC-8：同一块地连作白菜，第二次收获后肥力变为 2。黄字消失后截图：不读地角数字也能看出该地累了，并与肥力 3 的地分得开；地角数字为 `2`。再连作到肥力 1 后，地角为 `1` 且有「休」。精确是 2 还是 1 仍读数字。
- [x] 视觉 AC-P7 / AC-P12：肥力 2 或 1 的地比肥力 3 更浅，并有裂纹；不读数字也能看出比肥力 3 累。肥力 2 数字为 `2`；肥力 1 数字为 `1休`。肥力 1 可以画得更重，但不替代数字和「休」。
- [x] 玩法 AC-12：肥力 2 时改收另一种并成功收获：肥力回到 3，地上地累样子撤掉，地角回到 `3`。
- [x] 玩法 AC-13 / 视觉 AC-P14 / AC-P16：每块可见地左下肥力数字完整；`1休` 不被盖住。已浇水的未成熟地仍有蓝点；湿土不得被判成地累或休耕。
- [x] 视觉 AC-P21：新的地累截图不得再像 `story-005-soil/02`、`03` 那样，收完后的地主要只靠地角数字区分累不累。

---

## Implementation Notes

*无 ADR。实现以先补地视觉规格为准；读法以玩法规格为准。*

- 只改 15 块田的绘制。主改 `src/main/main.gd` 的 `_draw_plot()`。`farm_world.gd` / `soil.gd` 只读已有 `fertility`、`watered` 等字段，不改公式。
- 绘制从下到上：土色（肥力档）→ 土面纹理（垄 / 裂纹 / 湿暗）→ 作物或残茬或淡茬或草芽 → 浇水蓝点 → 肥力数字 → 土块深褐边。本故事先落地空地浅垄、肥力土色、裂纹、干土点、数字与蓝点。
- 空地浅垄：局部 `y = 3、6、9`，每条从 `x = 2` 到 `x = 11`，颜色比当前土色深约 12%。生长中的土面不再画这 3 条浅垄。
- 肥力 2：`SOIL_FERTILITY_2` + 2 道浅裂纹。肥力 1：`SOIL_FERTILITY_1` + 4 道裂纹 + 2–3 粒干土点 `#8a7358`。裂纹画在土块中下部偏右，避开左下数字禁画区 `(0, 10)`–`(3, 13)` 和左上蓝点。
- 浇过水时土可再暗一档，但裂纹和肥力数字仍要在。禁止用「更黑」同时表示又湿又肥。
- 换种把肥力养回 3 之后，裂纹和浅土撤掉。
- 实现后新拍证据到 `production/qa/evidence/plot-feel/`。

---

## Out of Scope

*由相邻 story 处理，不要在这里实现：*

- Story 012：刚收完残茬、还没歇成淡茬、休耕草芽
- Story 013：刚种 / 生长 / 可收叠地累与休耕、可收标上沿两角、禁挡与范围回归
- Story 005：肥力公式、产量 2/1/1、连作与休耕规则（本故事不改）
- 院子摆设；晚饭、米缸、安居表现；开局引导；玩法数值；互动半径；Spawn 规则

---

## Files

- `src/main/main.gd`
- `production/qa/evidence/plot-feel/`
- `production/qa/evidence/plot-feel-evidence.md`

（`qa.level: minimal` — 不写测试文件）

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**:
- Visual/Feel: a retained screenshot in `production/qa/evidence/plot-feel/` + sign-off in `production/qa/evidence/plot-feel-evidence.md`
- `qa.level: minimal` 测试豁免；1280×720 截图不豁免

**Status**: [x] Verified — `production/qa/evidence/plot-feel/` + `production/qa/evidence/plot-feel-evidence.md`

---

## Dependencies

- Depends on: `production/epics/duishancun/story-005-soil.md`, `production/epics/duishancun/story-007-map-farm-home.md`
- Unlocks: `production/epics/duishancun/story-012-plot-days.md`, `production/epics/duishancun/story-013-plot-overlay.md`

---

## Completion Notes
**Completed**: 2026-12-19
**Criteria**: 7/7 passing
**Deviations**: None
**Test Evidence**: `production/qa/evidence/plot-feel/` + `production/qa/evidence/plot-feel-evidence.md`（独立实机核对 Godot 4.7.2，1280×720，zoom 3）
**Reviewed by**: 独立实机核对

## Calls beyond the design
- none beyond the design
