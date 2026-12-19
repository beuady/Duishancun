# Story 024: 确认弹窗打开期间冻结面板键、拨菜、滚轮与卖菜 Enter

> **Epic**: 堆山村
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief Core loop`（分：拨多少进米缸、卖哪几样；确认打开时这些操作不得改本局；非 Features 条目）
**Design source**: 短规格 `design/quick-specs/ux-feel-2026-12-19.md`（复审 APPROVED，记录 `6ea63b5`，规格提交 `0b1d0df`）§3 补充规则第 1、3、4 条，以及 AC「院内或卖菜面板按 R / Q / 拨菜 / 滚轮 / 卖菜 Enter / Esc 后原面板仍在」；互动 `design/gdd/movement-interaction.md` Core Rules 第 5 条、`CONFIRM_RESTART`、对应 Edge Case 与验收（GDD 同步 `55920f0`，GDD 同步复审 APPROVED，记录 `3ea2b38`）。
**Estimate source**: `production/estimates/ux-feel-2026-12-19.md`（`06af400`，推荐 3 天；本故事约占确认冻结矩阵。估算把漏拦滚轮、`Q`、拨菜键或卖菜 `Enter` 列为最大风险）

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**:
- N/A (minimal — no control manifest)

---

## Acceptance Criteria

*对着短规格 §3 冻结相关 Acceptance Criteria。先完成 story-023 的确认弹窗、`Enter` 重开、`Esc` 取消。验收窗口固定 1280×720。跑游戏用 `godot-nofocus --path . --windowed --resolution 1280x720`。*

- [x] **面板上按 R 先确认，Q 不关底下的面板。** 院内面板或卖菜面板打开时按 `R`，先出确认；弹窗仍开着时按 `Q`，底下的院内或卖菜面板仍开着，选中行与打开前相同。`Q` 不取消确认。取消只认 `Esc`。
- [x] **院内拨菜键不生效。** 院内面板打开且确认弹窗打开时，按 `D`、`A`、`X`、`Backspace`，米缸和背篓数量与打开前相同，不拨菜。
- [x] **滚轮不改选中行或份数。** 院内面板或卖菜面板打开且确认弹窗打开时，滚轮不改选中行；卖菜面板的拟卖份数也与打开前相同。自由行走时弹窗打开，滚轮不改选种。
- [x] **卖菜确认 Enter 不先卖出。** 卖菜面板打开后按 `R` 出确认，再按 `Enter`，只重开，不先卖出当前选中行。金钱、背篓、拟卖份数不得先变再重开。
- [x] **Esc 后原面板仍在。** 院内面板或卖菜面板打开时按 `R`，先出确认；`Esc` 后原面板仍在，样子与打开前相同：面板仍开着，选中行、米缸、背篓、拟卖份数都与打开前相同。
- [x] **其余玩法键同样冻结。** 弹窗打开期间除 `Enter` 确认、`Esc` 取消外，其余玩法键都不生效：不重开，不互动，不走路，不过夜，不拨菜，不卖菜，不改选中行，不改拟卖份数，不改选种，不关原来的面板。至少包括 `E`、`Space`、`T`、`P`、`U`、`F`、`WASD`、方向键、选种键、市场调份数键。打开确认时停市场长按计时。

---

## Implementation Notes

*无 ADR。实现以已通过短规格为准：*

- 弹窗打开期间本局状态冻结。除 `Enter`、`Esc` 外，其余玩法键和滚轮都不生效。
- `_unhandled_input` 现行先处理滚轮，再处理按键。滚轮处理须先看确认状态。
- 确认模式只放行 `Enter` / `Esc`。`Q` 不得关掉底下的院内或卖菜面板。`D`、`A`、`X`、`Backspace` 不得拨菜。
- 确认打开时 `Enter` 只 `_reset()`，不调用卖出。手测卖菜面板按 `R` 再 `Enter`，金钱与背篓不得先变。
- 打开确认时停市场长按。市场长按现行在 `_process` 推进，确认期间不得继续连调。不改市场长按调份数本身的规则。
- `can_walk()` 在确认期间为假，避免角色继续走并再次触发 Portal。
- 原来的院内面板或卖菜面板保持打开前的样子。
- 主改 `src/main/main.gd`。`src/world/player.gd` 预期不改。

**风险 / 备注：**
- 确认打开后滚轮仍走 `_unhandled_input` 前半段，会改选种、改院内/卖菜选中行或拟卖份数。手测自由行走、院内、卖菜三种打开前状态。
- `rice-jar-wellbeing.md`、`calendar-weather.md`、`basket-inventory.md`、`market-pricing.md` 仍把按 `R` 写成重开结果。本次不改这些文档。输入以 `movement-interaction.md` 为准。

---

## Out of Scope

*由相邻 story 或本轮明确不做：*

- Story 023：确认弹窗出现、`Enter` 重开、`Esc` 取消、切图中/失败/胜利先确认
- Story 021、022：没体力提示、北上堆山
- 不改市场长按调份数的点按、连调、换行复位规则
- 不改雨丝、开局行动句、互动半径、`Spawn`
- 不改规格正文，不改 GDD

---

## Files

- `production/qa/evidence/ux-feel/024-evidence.md`
- `production/qa/evidence/ux-feel/024-probe-log.txt`
- `production/qa/evidence/ux-feel/024-01-walk-confirm-wheel-seed.png`
- `production/qa/evidence/ux-feel/024-02-yard-r-q-panel-stays.png`
- `production/qa/evidence/ux-feel/024-04-yard-esc-panel-restored.png`
- `production/qa/evidence/ux-feel/024-05-market-confirm-wheel-qty-frozen.png`
- `production/qa/evidence/ux-feel/024-06-market-esc-panel-restored.png`
- `production/qa/evidence/ux-feel/024-07-market-enter-reset-spawn.png`

（`qa.level: minimal` — 不写测试文件。确认冻结门已由 story 023 写入 `src/main/main.gd`，本故事实机核对后未再改玩法代码。）


---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- `qa.level: minimal`：单元测试豁免。本故事有玩家可见画面，仍须保留 1280×720 实机截图。
- 实现后证据放到 `production/qa/evidence/ux-feel/`。
- 至少覆盖：院内面板按 `R` 出确认后按 `Q`，面板仍开着；确认打开时按 `D`/`A`/`X`/`Backspace` 不拨菜；院内与卖菜滚轮不改选中行，卖菜拟卖份数不变；自由行走确认打开时滚轮不改选种；卖菜面板按 `R` 再 `Enter` 只重开不先卖出；`Esc` 后原面板仍在且选中行、米缸、背篓、拟卖份数与打开前相同。
- 跑游戏：`godot-nofocus --path . --windowed --resolution 1280x720`。不要改 `/Applications/Godot.app`。

**Status**: [x] Verified — `production/qa/evidence/ux-feel/`（实机 1280×720；`024-evidence.md`、`024-probe-log.txt`、`024-01`、`024-02`、`024-04` 至 `024-07`）。

---

## Dependencies

- Depends on: `production/epics/duishancun/story-023-restart-confirm-dialog.md`
- Unlocks: None

## Completion Notes
**Completed**: 2026-12-19
**Criteria**: 6/6 passing
**Deviations**: None
**Test Evidence**: `production/qa/evidence/ux-feel/` ；探针日志 `production/qa/evidence/ux-feel/024-probe-log.txt`。`qa.level: minimal` 豁免 Integration 测试文件；1280×720 截图仍保留。6 张 PNG 均为 1280×720。无 stamp，证据是否旧于代码无法从收据判断。院内确认打开后按 `D`/`A`/`X`/`Backspace` 与滚轮，画面与 `024-02` 同态，探针已记录，未重复截图。
**Reviewed by**: self, no independent review
**Run result**: OBSERVED — 实机 1280×720。自由行走确认打开时滚轮后顶栏仍是选种:萝卜。院内按 `R` 出确认后按 `Q`，确认仍开、院内面板仍在、选中糙米，背篓白菜 3、糙米 2，米缸白菜 1。院内 `Esc` 后原面板仍在，选中行、米缸、背篓与打开前相同。卖菜确认打开时滚轮和调份数键后仍选白菜、拟卖 2、存钱 44 文。卖菜 `Esc` 后原面板仍在，选中白菜、拟卖 2、存钱 44 文。卖菜确认后按 `Enter` 只重开到第 1 天家园 `Spawn`，存钱 50 文；探针卖出函数调用记录为空。

## Calls beyond the design
- none beyond the design
