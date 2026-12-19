# Story 018: 市场长按停调、换行复位与卖出键回归

> **Epic**: 堆山村
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief Core loop`（分：拨多少进米缸、卖哪几样；`MARKET` 长按只改拟卖份数，卖出键与院内拨菜仍忽略连发；非 Features 条目）
**Design source**: 短规格 `design/quick-specs/market-hold-qty-2026-12-19.md`（审核通过，记录 `adfe02a`）§4–§6、§8、Acceptance Criteria「按住 E 不会连卖 / 换行复位 / No regression」；互动文档 `design/gdd/movement-interaction.md` 已同步（`660a719`），复审 APPROVED（`519ed08`）Core Rules 第 4、5 条与对应 Edge Case。
**Estimate source**: `production/estimates/market-hold-qty-2026-12-19.md`（`d123717`，推荐 1.5 天；本故事约占停调、滚轮换行复位、卖出键与院内回归手测）

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**:
- N/A (minimal — no control manifest)

---

## Acceptance Criteria

*对着短规格 Acceptance Criteria 与已定实现口径；窗口固定 1280×720。先完成 story-017 的点按与长按连调。手测同时对照短规格 Acceptance Criteria，含换行按住、按住 F、院内按住仍只拨 1 份、方向键单独再测。*

- [x] **按住 E 不会连卖。** 拟卖为 `2`、该行 `available ≥ 4` 时按住 `E` 至少 1 秒再松开：只卖出这一笔 2 份，金钱只加这一笔的预览额，该行仍剩原来的 `available - 2`。不得出现第二笔卖出。`Space`、`Enter` 同样按住不连卖。按住 `F` 只卖光当前行一次。
- [x] **卖出与卖空停调。** 按住调份数键尚未松开时卖出或卖空：尚未松开的调份数键立刻停止连调。要再连调，须松开后重新按下。卖出后若该行仍在，拟卖份数仍按现行 `_sync_market_sell_count` 重新钳位。该行卖空后光标与份数的现行同步规则不变。
- [x] **换行复位。** 把拟卖调到大于 `1` 后按 `S` 或 `W` 换到另一行：新行拟卖显示 `1`。若换行时仍按住 `D`，松手前不得从 `1` 继续连加。`↑`/`↓` 同样复位。`W`/`S`/`↑`/`↓` 本身继续忽略连发：按住换行键不会连续跳行。
- [x] **滚轮换行复位并停调。** 滚轮换行键位不改。把拟卖调到大于 `1` 后用滚轮换到另一行：新行拟卖显示 `1`。若滚轮换行时仍按住调份数键，松手前不得从 `1` 继续连加。现行滚轮换行不复位，实现时按规格 §4 与互动文档补上。
- [x] **关面板停调。** 关闭面板（`Esc` / `Q`）立刻停止长按连调。再次打开面板时拟卖为 `1`。
- [x] **No regression:** 院内面板点 `D` 仍只拨 1 份，按住 `D` 仍只拨 1 份。走路、`T` 过夜、院内 `U` 修房、`R` 重开，按住都不会连跳。作物预览仍是逐份累加，例如未压价新鲜白菜拟卖 2 份时总价仍是 13 文，不是 14 文。压价步长、背篓容量 24、赶集 1.6 与本规格基线一致。

---

## Implementation Notes

*无 ADR。实现以已通过短规格与已定口径为准，不退回改规格或 GDD：*

- 卖出、卖空、换行、关面板时，尚未松开的调份数键立刻停止连调。复位或同步后的份数不得被尚未松开的旧长按继续改掉。要再连调，须松开后重新按下。
- `W`/`S`/`↑`/`↓` 或滚轮换行时，拟卖份数仍立刻复位为 `1`，再按新行的 `available` 钳位。滚轮换行键位不改。现行 `MARKET` 滚轮只调用 `_move_panel_cursor`，不复位拟卖份数，实现时补上复位并停止尚未松开的长按。
- 确认卖出仍须另按 `E` / `Space` / `Enter`。一键卖光当前行仍须另按 `F`。这四个键仍要求非连发：按住只卖一次（或只卖光一次），不会连卖下一批。
- 下列输入继续忽略 `event.echo`，按住不会连发：`T` 过夜、`E` / `Space` 互动与卖出、`U` 修房、`R` 重开、院内面板拨菜、`NONE` 状态下的走路、市场面板里除调份数以外的键。实现时只给 `MARKET` 下调份数这一条例外。不得拿掉全局 `not event.echo`。
- `R` 重开时清掉按住状态。`GAME_OVER` / `ENDING` / 切图中不响应市场调份数。
- 不改院内拨菜。不改计价公式。不改雨丝。不改卖出、卖光、换行、关面板的键位。市场底栏「A/D调份数」不改。
- 主改 `src/main/main.gd` 的换行、滚轮、卖出、卖空同步、关面板与 `_reset` 路径。`farm_world.gd` 只读 `quote_basket_sale` 与可卖份数。

---

## Out of Scope

*由相邻 story 或本轮明确不做：*

- Story 017：点一下立刻 ±1、按住 0.40 秒后连调、0.08 秒间隔、松手即停、钳位、同向双键、后按下方向、空列表
- 院内面板拨菜规则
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
- 实现后证据放到 `production/qa/evidence/market-hold-qty/`。至少覆盖：按住 `E` 不连卖、按住 `F` 只卖光一次、键盘换行复位、换行时仍按住 `D`、滚轮换行复位、关面板后再打开拟卖为 `1`、院内按住 `D` 仍只拨 1 份、未压价新鲜白菜拟卖 2 份总价 13 文。
- 手测同时对照短规格 Acceptance Criteria 全文，含连减、到头、松手、换行按住、按住 F、院内按住仍只拨 1 份、方向键单独再测。

**Status**: [x] Verified — `production/qa/evidence/market-hold-qty/`（独立实机 1280×720；复用既有截图；独立核对日志 `independent-verify-018-log.txt`）

---

## Dependencies

- Depends on: `production/epics/duishancun/story-017-market-hold-qty.md`
- Unlocks: None

## Completion Notes
**Completed**: 2026-12-19
**Criteria**: 6/6 passing
**Deviations**: None
**Test Evidence**: `production/qa/evidence/market-hold-qty/`。`qa.level: minimal` 豁免 Integration 测试；画面截图仍保留。独立实机核对复用既有 21–33 图。`24`–`27` 字节完全相同，打开后确认是同一张换行后白菜行拟卖 1 的画面；按住不连加由独立实机 1.05 秒采样判定。017 点按与长按连调画面未变，继续复用 01–20。
**Reviewed by**: self, no independent review
**Run result**: OBSERVED — 独立实机 1280×720。按住 E/Space/Enter 超过 1 秒只卖 2 份；按住 F 只卖光山货一行；卖出与卖空时仍按住 D，份数停住；S/W/↑/↓ 与滚轮换行后拟卖为 1，换行时仍按住 D 不连加；Esc/Q 关闭后再打开拟卖为 1；院内按住 D 只拨 1 份；走路按住持续移动；按住 T 只过夜一天；存钱 725 文时按住 U 只升到大院；按住 R 只重开一次；未压价新鲜白菜拟卖 2 份仍是 13 文。

## Calls beyond the design
- none beyond the design
