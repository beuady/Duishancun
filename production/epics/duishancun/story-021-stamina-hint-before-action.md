# Story 021: 没体力时按动作键前就能看见拒绝原因

> **Epic**: 堆山村
> **Status**: Complete
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief Build order 第 4 步`（反馈可读性：下手之前就看得见；非 Features 条目）
**Design source**: 短规格 `design/quick-specs/ux-feel-2026-12-19.md`（复审 APPROVED，记录 `6ea63b5`，规格提交 `0b1d0df`）§1 全文与 Acceptance Criteria；HUD `design/gdd/hud-feedback.md` Core Rules 第 5、6 条与对应验收；体力 `design/gdd/stamina-day-cycle.md` Core Rules 第 2 条；加工 `design/gdd/food-processing.md` 院内按 `P` 前可见（GDD 同步 `55920f0`，GDD 同步复审 APPROVED，记录 `3ea2b38`）。
**Estimate source**: `production/estimates/ux-feel-2026-12-19.md`（`06af400`，推荐 3 天；本故事约占没体力提示 1 天）

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**:
- N/A (minimal — no control manifest)

---

## Acceptance Criteria

*对着短规格 §1 Acceptance Criteria。验收窗口固定 1280×720，实机画面判定。跑游戏用 `godot-nofocus --path . --windowed --resolution 1280x720`。手测覆盖播种、浇一块地、挑井水浇全田、上堆山砍柴挖笋、加工腌菜五种，不只跑 `stamina-day-cycle.md` 里只写采山货的那一条。腌菜句必须含所需点数、今日剩余点数和「回家按 T 过夜。」，即使 `hud-feedback.md` 腌菜 AC 未复述这两项。*

- [x] **按键前可见（田、井、山）。** 体力 `0` 或不够该动作时，站在空地、未浇的已种地、水井、堆山采集点，不按 `E` 就能读到没体力原因。句子含对应动作名（播种、浇一块地、挑井水浇全田、上堆山砍柴挖笋）、所需点数、今日剩余点数，以及「回家按 T 过夜。」
- [x] **按键前可见（腌菜）。** 同上条件下打开院内面板并选中可加工作物，不按 `P` 就能在面板内提示位读到「加工腌菜」的没体力原因。句子含动作名「加工腌菜」、所需点数、今日剩余点数，以及「回家按 T 过夜。」底栏「P腌菜」即使仍在，也不能代替面板内这一句。
- [x] **拒绝色。** 上述没体力句使用拒绝色（现行黄字拒绝句同一色 `Color.YELLOW`），句子本身是拒绝原因。
- [x] **覆盖动作。** 覆盖动作只有：播种、浇一块地、挑井水、采山货、腌菜。
- [x] **刚好够仍写可执行句。** 体力刚好够时，上述提示仍写现行可执行句和消耗。
- [x] **按下后仍拒绝且不改数。** 没体力时按下动作键，体力、金钱、地块、背篓都不变。
- [x] **数值不改。** 不改体力上限 `12`，不改 `plant/water_plot/water_field/forage/process` 消耗。
- [x] **井边无待浇地例外。** 井边若当前没有需要浇的地，仍用现行「水井：地里暂时不需要浇水。」，不改成没体力句。
- [x] **No regression。** 收获提示、市场提示、院子开门提示、开局行动句、互动半径保持现行。

---

## Implementation Notes

*无 ADR。实现以已通过短规格与已同步 GDD 为准，不退回改规格或 GDD：*

- 判定：当前剩余体力 `<` 该动作消耗，即视为没体力。刚好够则仍显示现行可执行提示。消耗保持：播种 `1`、浇一块地 `1`、挑井水 `2`、采山货 `3`、腌菜 `2`。
- 人已经站在对应互动位置时，提示位置必须在按下动作键之前写出没体力原因。句子沿用现行 `_short_of_stamina` 口径：「{动作名}要 {所需} 点体力，今天只剩 {剩余} 点。回家按 T 过夜。」
- 空地播种：走近田心 `< 32`，提示不再写「按 E 播种 … -1体力」。动作名用「播种」。
- 浇一块地：已种、未浇、未成熟，提示不再写「按 E 浇水（-1体力 …）」。动作名用「浇一块地」。
- 挑井水：站在 `Well`，提示不再写「按 E 挑井水浇透全田（-2体力）」。动作名用「挑井水浇全田」。`hint_text` 先看有无待浇地，再看体力。
- 采山货：站在任一采集点，提示不再写「按 E 上堆山采山货（-3体力 …）」。动作名用「上堆山砍柴挖笋」。背篓已满且没体力时，优先保证没体力时能读到体力拒绝句；满篓且体力够时提示不在本次改句范围。
- 腌菜：院内面板已打开，且当前选中行是可加工作物时，主位置只定这一处：面板框内、底栏键位行之上的提示位。底栏「P腌菜(-2体力,2换1)」可以保留，但不能成为唯一信息。
- 没体力句画在现行提示位置，颜色定为 `Color.YELLOW`。绿提示不得再写成「现在按下去就能做成」。可另给 HUD 一个只读判定，避免靠句子猜颜色。
- 再按 `E`（腌菜按 `P`）仍拒绝，黄字可以再报同一句。不得因为提示已经改过就改扣体力。动作函数里的拒绝与扣费不改。
- 收获、拨菜、卖菜、修房、过夜这些零体力动作的提示不改。钱不够播种仍按现行，先看体力；体力够但钱不够时，提示仍可写播种，按 `E` 后报钱不够。不改互动半径，不改开局引导，不改先补地。
- 主改 `src/world/farm_world.gd` 的 `hint_text`，以及 `src/main/main.gd` 的提示色与院内面板提示位。`src/day/day_budget.gd`、`src/home/homestead.gd` 预期不改。
- 旧证据 `production/qa/evidence/playthrough-2026-12-19/06-well-short-stamina.png`、`07-well-refused.png` 只能对照现行，不能当新验收。

**风险 / 备注（复审建议，本次不改 GDD）：**
- `hud-feedback.md` 腌菜没体力 AC 未复述点数和「回家按 T 过夜。」手测以短规格与 `food-processing.md` AC 为准。
- `stamina-day-cycle.md` 按键前可见 AC 只覆盖采山货。手测必须跑五种动作。

---

## Out of Scope

*由相邻 story 或本轮明确不做：*

- Story 022：家园北口去堆山只切一次、落地必须是堆山
- Story 023 / 024：按 `R` 先出确认弹窗与弹窗期间冻结
- 不改体力上限 `12` 和各动作消耗
- 不改互动半径、`Spawn`、开局行动句原文和时机
- 不改雨丝画法、市场长按调份数
- 不改规格正文，不改 GDD，不改游戏代码以外的文档（本故事实现时才改代码；本轮拆故事不改代码）

---

## Files

- `src/world/farm_world.gd`
- `src/main/main.gd`
- `production/qa/evidence/ux-feel/`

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
- 至少覆盖：体力不够时站在空地、未浇已种地、水井（有待浇地）、堆山采集点，不按 `E` 的黄字拒绝句；院内面板选中可加工作物、不按 `P` 的面板内提示位；井边无待浇地仍写「水井：地里暂时不需要浇水。」；体力刚好够时仍写现行可执行句；没体力后再按动作键，体力、金钱、地块、背篓不变。
- 跑游戏：`godot-nofocus --path . --windowed --resolution 1280x720`。不要改 `/Applications/Godot.app`。

**Status**: [x] Verified — `production/qa/evidence/ux-feel/`（实机 1280×720；`story-021-evidence.md`、`story-021-probe-log.txt`）

---

## Dependencies

- Depends on: None
- Unlocks: None

## Completion Notes
**Completed**: 2026-12-19
**Criteria**: 9/9 passing
**Deviations**: None
**Test Evidence**: `production/qa/evidence/ux-feel/` ；探针日志 `production/qa/evidence/ux-feel/story-021-probe-log.txt`。`qa.level: minimal` 豁免测试文件；1280×720 截图仍保留。18 张 PNG 均为 1280×720，SHA-256 互不相同。无 stamp，证据是否旧于代码无法从收据判断。
**Reviewed by**: self, no independent review
**Run result**: OBSERVED — 实机 1280×720。体力不够时，空地、未浇已种地、有待浇地的水井、堆山采集点在按 `E` 前已写出黄字拒绝句；院内面板选中糙米、未按 `P` 时面板内提示位可读「加工腌菜」拒绝句。刚好够仍写现行可执行句。井边无待浇地仍写「水井：地里暂时不需要浇水。」按下后数值不变。收获与院子开门提示保持现行。`data/config.json` 体力上限仍为 `12`，五项消耗未改。黄字在草地上难读不改本故事锁定的 `Color.YELLOW`。

## Calls beyond the design
- none beyond the design
