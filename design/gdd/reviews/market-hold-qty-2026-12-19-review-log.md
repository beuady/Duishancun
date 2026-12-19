# Review Log: market-hold-qty-2026-12-19.md

## Review — 2026-12-19 — Verdict: APPROVED
Review mode: solo · Workflow: minimal
Scope signal: S
Specialists: none (solo mode)
Blocking items: 0 | Recommended: 4
Summary: 对照提交 `d7e9e1a` 的 Tweak 短规格。审核状态仍为待审。规格只改 `MARKET` 拟卖份数：点一下立刻 ±1，按住后延迟再连调，松手即停，钳在 `[1, available]`；长按不卖出，`E`/`Space`/`Enter`/`F` 仍忽略连发；不得拆掉全局 `not event.echo`；预览仍走同一计价函数。院内拨菜不改。验收标准可按 1280×720 实机勾选。workflow 为 minimal，缺 8 节 GDD 章节不作为失败理由。本步不改规格正文、GDD 和代码。
Prior verdict resolved: First review

### Completeness
workflow 为 `minimal`，本文件是 quick-spec，不要求 8 节 GDD。`gdd-structure-check.sh` 报 PRESENT: Acceptance Criteria；ABSENT: Overview, Player Fantasy, Detailed Rules, Formulas, Edge Cases, Dependencies, Tuning Knobs。按任务约定视为预期，不据此判失败。本文自有 Change Summary、Motivation、Design Delta、New Rules / Values、Affected Systems、Acceptance Criteria、GDD Update Required。

### Dependency Graph
本文无 GDD 式 Dependencies 节。点名对照文件均存在：
- ✓ design/gdd/movement-interaction.md
- ✓ design/gdd/market-pricing.md
- ✓ design/gdd/hud-feedback.md
- ✓ design/gdd/rice-jar-wellbeing.md
- ✓ design/gdd/basket-inventory.md
- ✓ design/gdd/systems-index.md
- ✓ design/game-brief.md
- ✓ src/main/main.gd（`_unhandled_input`、`_handle_market_input`、`_sync_market_sell_count`、卖菜面板绘制）

### Registry Values
检索了 registry 全部 `name` 及白菜、山货、压价千分点、收购价下限、隔夜回涨、赶集倍率等键。本文写白菜拟卖 2 份总价 13 文、压价步长 80、下限 400、过夜 +200、热销 1.6、山货 14 / 18、背篓容量 24，与 `entities.yaml` 的白菜 `price: 7`、山货 `price: 14` / `market_price: 18`、压价千分点 `80`、收购价下限千分点 `400`、隔夜回涨千分点 `200`，以及 `market-pricing.md` / `hud-feedback.md` 的 7+6=13 一致。未发现改写注册表数值。

### 对照结论（任务指定项）
1. **只改 MARKET 拟卖份数。院内拨菜不改。** New Rules §1、§6、§8 写明只改 `_market_sell_count`；`YARD` 的 `A`/`D`/`←`/`→` 仍一次拨 1 份。对照 `movement-interaction.md` Core Rules 第 4 条院内键位、`rice-jar-wellbeing.md` 单份拨动、现行 `_handle_yard_input` 每次 `_transfer_yard_item(..., 1)`，范围一致。
2. **点一下立刻 ±1；按住后延迟再连调；松手即停。** New Rules §2 写点按立刻 ±1；按住先等 `0.40` 秒，再每 `0.08` 秒连调；松手立刻停止。与主人原话「长按自增或者自减少」相符。
3. **钳在 [1, available]。** New Rules §3 与现行 `_handle_market_input` / `_sync_market_sell_count` / `_market_available_for` 一致；到边界后继续按住停在边界。
4. **长按不卖出。E/Space/Enter/F 仍忽略连发。** New Rules §5 写长按只改份数和预览，不调用 `sell_crop` / `sell_wild_goods` / `sell_processed`；确认卖出仍须另按卖出键；这些键仍要求非连发。
5. **不得拆掉全局 not event.echo。** New Rules §2.4、§6 写连续加减由面板按住计时驱动，不得把 `event.echo` 当调份数输入，也不得拿掉全局 `not event.echo`。对照现行 `_unhandled_input` 第 316 行 `event.pressed and not event.echo`，规格要求保留这道门，只给 MARKET 调份数开计时例外。
6. **预览仍走同一计价函数。** New Rules §7 写作物预览仍调用 `quote_basket_sale` / 与实扣相同的逐份计价，不得改用「单价 × 份数」；山货和加工品仍按单价乘份数。对照 `market-pricing.md` Core Rules 第 6 条与「改份数但没确认」、`hud-feedback.md` Core Rules 第 1、6 条、现行面板 `quote_basket_sale`，一致。
7. **验收标准能实机判定。** 导语指定 1280×720、菜市场、`available ≥ 8`、开局拟卖 `1`。点一下、按住连加/连减、到头停住、松手停住、按住 E 不连卖、换行复位、院内与白菜 13 文回归，都能当场看见拟卖份数、「+X文」、金钱和背篓份数。

现行实现对照：市场 `A`/`D`/`←`/`→` 一次只 ±1；全局 echo 过滤使按住不连发；打开面板拟卖为 `1`；换行复位为 `1`；底栏仍写「A/D调份数」。规格对现状的描述成立。走路在 `player.gd` 用 `Input.is_key_pressed`，且 `can_walk()` 仅在 `NONE` 为真，MARKET 打开时按住 A/D 不会带动角色。

与现行 GDD 的差异是本 Tweak 的预期 delta：`movement-interaction.md` 仍写调份数钳位、按键均忽略 echo。本文已标明审核通过后再改该 GDD，本步不改。`market-pricing.md` 与 `hud-feedback.md` 的计价和预览条款不必改，判断成立。

### Required Before Implementation
无阻塞项。

### Recommended Revisions
1. [RECOMMENDED] New Rules §2.2：等待 `0.40` 秒结束后，第一次连调是立刻发生，还是再等一个 `0.08` 秒间隔，正文未写死。实现前宜补一句，避免两种计时都能自称符合。
2. [RECOMMENDED] New Rules §2.5 与 Acceptance Criteria「按住连加 / 按住连减」：「短暂停顿」「能看到 3、4、5 依次出现」可实机看，但没有给出停顿时长的可接受范围。常数允许微调时，宜补一条实机仍能分开「点一下」和「按住连调」的判定。
3. [RECOMMENDED] New Rules §3.4 / §4 / §5：换行、关面板已写停止长按；按 `E` 卖出后该行仍在、或 `F` 卖空导致该行消失时，未写尚未松开的调份数键要不要立刻停。宜补一条，避免卖完后旧长按继续改下一行份数。
4. [RECOMMENDED] Acceptance Criteria：滚轮换行、`Esc`/`Q` 关面板、同时按加和减、空列表，规则已写，验收未单列。宜各补一条实机条，或写明并入现有条。

### Nice-to-Have
- 窗口失焦或切图时是否视为松手，可补一句。
- 审核通过后按本文「GDD Update Required」改 `movement-interaction.md`；本次不改。

### Specialist Disagreements
solo 模式，未召专项代理。

### Scope Signal
Rough scope signal: S（producer should verify before sprint planning）

### Verdict: APPROVED（通过）

Findings:
- [RECOMMENDED] New Rules §2.2: 延迟结束后第一次连调的时刻未写死。
- [RECOMMENDED] New Rules §2.5 / Acceptance Criteria: 「短暂停顿」可实机看，但无时长范围。
- [RECOMMENDED] New Rules §3.4 / §5: 卖出或卖空时未写是否停止尚未松开的长按。
- [RECOMMENDED] Acceptance Criteria: 滚轮换行、关面板、同时按加减、空列表未单列验收。
Reviewed-Content-Hash: design/quick-specs/market-hold-qty-2026-12-19.md b5dc983d8364b29c4b88f4cc37fe22ca63e1b266
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/movement-interaction.md 9a7c1a97a0eb52fa0b0b0b704ccb756e28121aad
Reviewed-Content-Hash: design/gdd/market-pricing.md 008d051eda9ae81596923a2e2a73053e13ee09a7
Reviewed-Content-Hash: design/gdd/hud-feedback.md 79b8511ba059141a362e90ab608129a9cf1a96f3
Reviewed-Content-Hash: design/gdd/rice-jar-wellbeing.md 666d3248355acd70bf922cf5977a23df33af667e
Reviewed-Content-Hash: design/gdd/basket-inventory.md 730c0804ff96255baea8d4de79390203da8c6e3d
Reviewed-Content-Hash: design/game-brief.md 95fbab021634367bc469ee2ecd70464dc333cc82
Reviewed-Content-Hash: design/narrative/world-rules.md b57fb4429c4cb7b297a4021f8ff0a49fc2fb2ebc
Reviewed-Content-Hash: design/narrative/narrative-brief.md 94780edceb8fab03172f0fe46738e4878f6791ff
Reviewed-Content-Hash: data/config.json 4c2fc4a90e333362147c959dae82a5f9634597ee
Reviewed-Content-Hash: src/main/main.gd fcaf3f80fd93aed0e13d752ba6f187dbb8e4a8fe
