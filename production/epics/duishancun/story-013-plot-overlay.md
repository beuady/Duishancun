# Story 013: 先补地：作物叠层、可收标与禁挡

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
**Estimate source**: `production/estimates/plot-feel-2026-12-19.md`（推荐 3 天；本故事约占其中叠层、禁挡与截图收口）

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

*读法对着玩法规格第 4 节；画法对着视觉规格第 4 节。验收分辨率 1280×720，zoom 3。实现以先补地视觉规格为准：可收标停在上沿两角，不进左下数字区；生长中草芽仍可见。*

- [x] 玩法 AC-2 / 视觉 AC-P2：空地播下白菜后立刻截图：该地是刚种，与旁边空地分得开；地角肥力仍在。浇水后同一块能看出已浇。当天收完又立刻种下去：刚种地上不留淡茬，也不留当天残茬；若同时地累，地累记号仍在。昨天收过、经过「还没歇成」再播种：刚种地上不必继续留收获残茬或淡茬；若同时地累，地累记号仍在。
- [x] 玩法 AC-3 / AC-4 / 视觉 AC-P3 / AC-P13：过夜后未成熟时该地是生长，与刚种、与可收都分得开。成熟当天不看提示行也能从田里认出可收。可收与生长中并排时，不读提示句也能指出哪几块能收。
- [x] 玩法 AC-9 / 视觉 AC-P9：肥力 2 或 1 的地上再种、长到可收：可收仍能认出来，同时地累仍能认出来。株型周围仍能看出地累。换种把肥力养回 3 后，裂纹和浅土撤掉。
- [x] 玩法 AC-11 / 视觉 AC-P8（再种）：休耕后再种同一种：刚种、生长、可收期间，地上仍能看出这块歇过。长到可收时，右上内侧草芽与上沿右角明黄标同时可见，二者错开。收获成功后 `rested` 清除，该记号消失。生长中草芽仍可见。
- [x] 可收标停在上沿两角：左角 `(0, 0)`–`(1, 1)`，右角 `(12, 0)`–`(13, 1)`。不跟跑图视觉规格「四角或顶部」，也不沿用现行右标 `(11, 1)`–`(12, 1)`。两角标都不进左下数字禁画区 `(0, 10)`–`(3, 13)`。
- [x] 玩法 AC-14 / 视觉 AC-P15 / AC-P17 / AC-P18 / AC-P19：院子无新摆设。晚饭、米缸、安居表现与补地前一致。无新教程、无 NPC 对话。玩法数值、Spawn 规则、地块半径不到 32、院内三点 `≤ 18` 与基线一致。开局及站在南排时，第 14 行五块地的完整土块都在底栏上沿 `y = 624` 之上。开局站在 `Spawn` 时，15 块地都没有近身黄框，也没有地块绿字。
- [x] 玩法 AC-15：残茬、土相、记号的具体画法按视觉规格验收；「地上能不能读出该读的结果」以玩法规格 AC-1 至 AC-14 为准。

---

## Implementation Notes

*无 ADR。实现以先补地视觉规格为准；读法以玩法规格为准。*

- 刚种 / 生长 / 可收株型继续沿用现行 `_draw_crop_sprout()` / `_draw_crop_growing()` / `_draw_crop_ripe()`，但必须给地累裂纹、休耕草芽和可收标让位。
- 休耕后再种：草芽收成右上内侧 `(10, 2)`–`(11, 3)`，不占右角明黄标，与右角标之间空出 `y = 1`。不得盖住浇水蓝点。
- 生长中叶丛约 10×9，现行叶到 `x = 10`，描边会扩到邻格。实现时按 AC-P8 让出草芽 2×2，保证生长中草芽仍可见。视觉规格 §1.3 未写这一让位，复审建议已列入估算风险；本故事按 AC-P8 落地，不改规格正文。
- 可收株型约 12×12，上探最多 2 世界 px，禁止向下探出南沿。可收时不再画浇水蓝点。肥力 2 或 1 的可收地，株型周围仍须露出至少 1 道裂纹或一截浅土边。背篓放不下时地上仍是可收。
- 当天再种、还没歇成后再种：按玩法 AC-2 与视觉 §1.2。收获成功会清 `rested`；还没歇成后再种时真正还可能留下的是地累记号。
- 近身黄框仍只在距田心不到 32 时出现。本故事不改互动半径、Spawn、晚饭、米缸、院子。
- 按视觉规格 §4 的 17 个机位新拍 `production/qa/evidence/plot-feel/`，含过夜、连作、换种、切图回家。

---

## Out of Scope

*由相邻 story 处理，不要在这里实现：*

- Story 011：空地浅垄与地累土相本身
- Story 012：空地上的刚收完、还没歇成、休耕草芽
- Story 005：肥力与产量规则
- 院子摆设；晚饭、米缸、安居表现；开局引导；玩法数值；互动半径；Spawn 规则
- 改 brief、GDD、两份先补地规格正文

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

- Depends on: `production/epics/duishancun/story-011-plot-soil.md`, `production/epics/duishancun/story-012-plot-days.md`
- Unlocks: None

---

## Completion Notes
**Completed**: 2026-12-19
**Criteria**: 7/7 passing
**Deviations**: None
**Test Evidence**: `production/qa/evidence/plot-feel/` + `production/qa/evidence/plot-feel-evidence.md`（独立实机核对 Godot 4.7.2，1280×720，zoom 3）
**Reviewed by**: 独立实机核对

## Calls beyond the design
- none beyond the design
