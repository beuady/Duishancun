# Story 017: 市场拟卖份数点按与长按连调

> **Epic**: 堆山村
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief Core loop`（分：拨多少进米缸、卖哪几样；`MARKET` 拟卖份数点一下立刻 ±1，按住后延迟连调；非 Features 条目）
**Design source**: 短规格 `design/quick-specs/market-hold-qty-2026-12-19.md`（审核通过，记录 `adfe02a`）§1–§3、§5–§7、边界、Acceptance Criteria「点一下 / 按住连加 / 按住连减 / 到头停住 / 松手停住」；互动文档 `design/gdd/movement-interaction.md` 已同步（`660a719`），复审 APPROVED（`519ed08`）Core Rules 第 4、5 条与对应 Edge Case。
**Estimate source**: `production/estimates/market-hold-qty-2026-12-19.md`（`d123717`，推荐 1.5 天；本故事约占按住状态、点按、延迟连调、钳位与松手）

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**:
- N/A (minimal — no control manifest)

---

## Acceptance Criteria

*对着短规格 Acceptance Criteria 与已定实现口径；窗口固定 1280×720。先走到大平镇菜市场，背篓准备至少一行 `available ≥ 8` 的可卖物。打开 `MARKET` 面板，选中该行。下列各条都能当场看见拟卖份数和「+X文」预览。0.08 秒间隔按「能看到 3、4、5 依次出现」判定，不要求秒表卡间隔。*

- [x] **打开面板拟卖为 1。** 打开 `MARKET` 后，选中行拟卖显示 `1`。
- [x] **点一下。** 拟卖为 `1` 时点一下 `D`（或 `→`）立刻变成 `2`，预览跟着变。再点一下 `A`（或 `←`）立刻回到 `1`。短按期间金钱、背篓份数、该作物压价状态都不变。
- [x] **按住连加。** 拟卖为 `1`、`available ≥ 8` 时按住 `D` 不放：按下瞬间先变成 `2`；随后有一段短暂停顿，份数停在 `2`；停顿结束后份数连续上升，能看到 `3`、`4`、`5` 依次出现，预览跟着变。全程不卖出。左右方向键 `→` 须单独再做一遍，结果相同。
- [x] **按住连减。** 先把拟卖调到 `6` 或以上，再按住 `A` 不放：按下瞬间先减 1；短暂停顿后连续下降，能看到份数依次减少，预览跟着变。全程不卖出。`←` 须单独再做一遍，结果相同。
- [x] **到头停住。** 拟卖已是 `available` 时继续按住 `D` 至少 1 秒：份数一直显示 `available`，不回到 `1`，不卖出。拟卖已是 `1` 时继续按住 `A` 至少 1 秒：份数一直显示 `1`。
- [x] **松手停住。** 按住 `D` 让份数连续上升，在尚未到达 `available` 时松开：松开后的 1 秒内份数不再增加。按住 `A` 连减后松开，同样不再继续减少。
- [x] **同向与后按下。** `A` 与 `←` 同时按住：视为同一减方向，不双倍连减。`D` 与 `→` 同理。同时按下加和减：后按下的方向生效；先按下的方向停止连调。后按下的那一次仍立刻 ±1，再按它自己的长按计时。
- [x] **空列表无操作。** 背篓无可卖物、市场列表为空时，按 `A`/`D`/`←`/`→` 无操作，不改金钱、不崩溃。

---

## Implementation Notes

*无 ADR。实现以已通过短规格与已定口径为准，不退回改规格或 GDD：*

- 只改 `MARKET` 卖菜面板的拟卖份数 `_market_sell_count`。调份数键：`A`、`D`、`←`、`→`。`A` 与 `←` 同为减 1；`D` 与 `→` 同为加 1。
- 点一下：该键按下的那一次，若尚未到对应边界，立刻 ±1 并立刻刷新预览。短按后马上松开，结果就是这一次 ±1。
- 按住：同一方向键保持按下时，从按下时刻起先等待 `MARKET_QTY_HOLD_DELAY = 0.40` 秒。这 0.40 秒内不再加减。等待结束后，只要该键仍按住，第一次连调立刻发生，之后每隔 `MARKET_QTY_HOLD_INTERVAL = 0.08` 秒再连调 1 份。松手即停；已经写下的拟卖份数保持不变。
- 连续加减由面板自己的按住计时驱动。全局仍忽略 `event.echo`。不得把 `event.echo` 当调份数输入，也不得为了长按调份数拿掉全局 `not event.echo`。现行 `_unhandled_input` 只处理 `pressed and not echo`，松手事件目前进不来，实现时要能看到松开。
- 拟卖份数始终钳在 `[1, available]`。`available` 取当前选中行可卖份数，与现行 `_market_available_for` 相同。到边界后继续按住，停在边界，不回到另一端，也不卖出。
- 长按 `A`/`D`/`←`/`→` 只改拟卖份数和选中行预览。不调用 `sell_crop`、`sell_wild_goods`、`sell_processed`，不扣背篓，不改金钱，不改 `ratio_milli`。
- 拟卖份数每变一次，选中行的「拟卖:N份（+X文）」和「再卖 1 份是 Y 文」或「已到收购下限」必须跟着变。作物预览仍走 `quote_basket_sale`，不得改成「单价 × 份数」。山货和加工品仍按该行单价乘拟卖份数。只改份数、尚未确认时：不扣菜、不压价。
- 两个常数写在输入脚本常量里即可，不必进 `data/config.json`。允许实现时微调，但必须同时满足：点一下仍立刻 ±1；按住后有一段明显短于连加的停顿；停顿结束后能看出份数在连续变；松手后份数不再自己走。
- `GAME_OVER` / `ENDING` / 切图中：不响应市场调份数。
- 市场底栏文案保持「A/D调份数」。本次不改提示句。
- 主改 `src/main/main.gd` 的 `_unhandled_input`、`_handle_market_input`、`_process`。`farm_world.gd`、`player.gd`、`market_stall.gd` 预期不改。

---

## Out of Scope

*由相邻 story 或本轮明确不做：*

- Story 018：卖出、卖空、换行、滚轮换行、关面板时停调；滚轮换行复位为 `1`；按住 `E`/`Space`/`Enter`/`F` 不连卖；院内按住仍只拨 1 份；过夜、修房、重开回归
- 院内面板 `A`/`D`/`←`/`→` 仍一次拨 1 份
- 不改压价公式、背篓容量 `24`、赶集倍率、山货单价
- 不改雨丝
- 不改规格正文，不改 GDD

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
- `qa.level: minimal`：单元测试豁免。本故事有玩家可见画面，仍须保留 1280×720 实机截图。
- 实现后证据放到 `production/qa/evidence/market-hold-qty/`。至少覆盖：打开面板拟卖为 `1`、点一下、按住连加（含 `→` 单测）、按住连减（含 `←` 单测）、到头、松手。
- 手测同时对照短规格 Acceptance Criteria 对应各条。

**Status**: [x] Verified — `production/qa/evidence/market-hold-qty/`（独立实机 1280×720；复用既有截图；独立核对日志 `independent-verify-log.txt`）

---

## Dependencies

- Depends on: None（story-002、story-004 已 Complete，仅作现行市场面板与计价上下文）
- Unlocks: `production/epics/duishancun/story-018-market-hold-qty-stop.md`

## Completion Notes
**Completed**: 2026-12-19
**Criteria**: 8/8 passing
**Deviations**: None
**Test Evidence**: `production/qa/evidence/market-hold-qty/`。`qa.level: minimal` 豁免 Integration 测试；画面截图仍保留。独立实机核对复用既有 01–20 图：面板拟卖份数、预览、存钱、背篓与 AC 状态一致。同份数截图字节相同，是同一画面（面板不显示按的是哪一个键），不是漏拍成另一份数。长按停顿、连加连减、松手、同向与后按下由独立实机过程判定。
**Reviewed by**: self, no independent review
**Run result**: OBSERVED — 独立实机 1280×720。打开面板山货拟卖 1；点 D/→ 到 2、点 A/← 回 1；按住 D 与 → 均先到 2、停顿后依次出现 3、4、5；按住 A 与 ← 从 6 先到 5 再连续下降；到头停在 8 与 1；松手后 1 秒份数不变；D+→、A+← 不双倍；后按 A 立刻减 1 并改连减；空列表按调份数键金钱仍 195 文。

## Calls beyond the design
- none beyond the design
