# Story 012: 先补地：刚收完、还没歇成与休耕留在地上

> **Epic**: 堆山村
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: 2026-12-17
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief MVP feature 5`（地会累：连作减产，轮作或休耕恢复；刚收完、地累、歇过要能从 15 块田上读出）
**Design source**: `design/quick-specs/plot-feel-2026-12-19.md`（`16cf786`，复审 APPROVED）；画法 `design/art/plot-feel-visual-2026-12-19.md`（`f0d6312`，复审 APPROVED）
**Estimate source**: `production/estimates/plot-feel-2026-12-19.md`（推荐 3 天；本故事约占其中地力日子）

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**:
- HUD 只读。作物一笔总价调用 `quote_sale`，不用单价乘份数。本故事不改 HUD 计价。
- HUD 跟随 `PanelMode`。失败画「一家挨饿散伙」，胜利画「安居乐业」，都只提示 `R`。本故事不改胜负 HUD。
- 雨丝加粗。`CanvasItem` 线条不再带抗锯齿羽化。本故事不改雨丝。
- Never 在 HUD 里写第二套价格或安居公式。
- Never 由 HUD 修改 `PanelMode`。
- Draw calls ≤ 300；Memory ceiling ≤ 512 MB。

---

## Acceptance Criteria

*读法对着玩法规格第 4 节；画法对着视觉规格第 4 节。验收分辨率 1280×720，zoom 3。刚收完只要求看出今天刚收过，不要求认出全部 11 种。*

- [x] 玩法 AC-5 / 视觉 AC-P4 / AC-P10 / AC-P20：收掉一块白菜后立刻截图：该地无活作物，能看出今天刚收过，并且和旁边从未种过的空地不是同一副样子。同一张图上能勾出「刚收完」，并且和「空着、还没歇成」、和「休耕」不是同一副样子。不得再出现 `11-harvested.png` 那种收完立刻变回普通空土。
- [x] 玩法 AC-6 / 视觉 AC-P5：同一天、黄字已消失后再截一张，刚收完的地上结果仍在。切到菜市场或堆山再回家，回家第一帧该地仍是刚收完。
- [x] 玩法 AC-7 / 视觉 AC-P6 / AC-P11：收获后当晚过夜。第二天早上该地已不是「今天刚收完」，也还不是休耕；仍能看出这块地收过、还没歇成。肥力数字与收获当天结束时相同。刚收完、还没歇成、休耕空地三副样子能分开。
- [x] 玩法 AC-10：肥力因连作下降后，让该地空过一个完整可休耕的夜。第二天地上能看出歇过；肥力数字按规则回升；与「刚收完」和「空着还没歇成」都分得开。肥力已是 3 仍空过一夜时，数字保持 3，地上仍能看出歇过。
- [x] 视觉 AC-P8（空地休耕）：休耕空地土沿有草绿 `#6aa84a` 矮草芽。肥力已是 3 仍空过一夜时，数字保持 `3`，保持 3 簇草芽。
- [x] 若这次连作让肥力下降，或肥力已到 1：刚收完、还没歇成、休耕空地上，地累土色和裂纹仍同时能读到。

---

## Implementation Notes

*无 ADR。实现以先补地视觉规格为准；读法以玩法规格为准。*

- 空地判定：`crop_index < 0`。已种地先画作物阶段；播种后 `harvested_today` 当天仍可能为 true，绘制不得先看该字段把已种地画成残茬。
- 刚收完：`crop_index < 0` 且 `harvested_today == true`。翻乱土约局部 `x ∈ [3, 10]`、`y ∈ [4, 9]`，比当前土色深约 18%；4 根短残茬高 2 世界 px、宽 1，用 `last_crop` 作物色压暗约 15%；再留 2 粒同色残叶。浅色作物（白菜、萝卜、大蒜）在肥力 2 / 1 浅土上，残茬和残叶外缘加 1 px 深色描边 `#1f1812`。残茬和乱土停在 `y ≤ 10`。不画空地浅垄，不画休耕草芽。地上不写份数。
- 还没歇成：收获次日早上，`crop_index < 0`，`harvested_today == false`，`rested == false`，且 `last_crop >= 0`。土面留 3 根淡茬，高 1 世界 px，作物色再压暗约 35%。无当天深乱土，无休耕草芽。
- 空地休耕：`rested == true` 且空地。土沿内侧 3 簇矮草芽，靠近上沿中、左边中、右边中，每簇 2×2，草绿 `#6aa84a`。肥力 3 空夜保持 3 簇，不再加大。
- 刚收完保持到当天过夜清掉 `harvested_today` 为止。切图回家、黄字消失、走到别的田，都不能提前变回开局空地。
- 实现后新拍证据到 `production/qa/evidence/plot-feel/`。

---

## Out of Scope

*由相邻 story 处理，不要在这里实现：*

- Story 011：空地浅垄、地累裂纹、数字与浇水（本故事叠在其上）
- Story 013：再种后的作物叠层、当天再种不留茬、休耕后再种到可收、禁挡与范围
- Story 005：休耕与肥力结算规则（本故事不改）
- 院子摆设；晚饭、米缸、安居表现；开局引导；玩法数值；互动半径；Spawn 规则

---

## Files

- `src/main/main.gd`
- `src/world/farm_world.gd`（只读 `harvested_today` / `last_crop` / `rested` / `fertility`，预期不改规则）
- `production/qa/evidence/plot-feel/`（实现后新拍，不在本故事创建时提交）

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

- Depends on: `production/epics/duishancun/story-011-plot-soil.md`
- Unlocks: `production/epics/duishancun/story-013-plot-overlay.md`

---

## Completion Notes
**Completed**: 2026-12-19
**Criteria**: 6/6 passing
**Deviations**: None
**Test Evidence**: `production/qa/evidence/plot-feel/` + `production/qa/evidence/plot-feel-evidence.md`（独立实机核对 Godot 4.7.2，1280×720，zoom 3）
**Reviewed by**: 独立实机核对

## Calls beyond the design
- none beyond the design
