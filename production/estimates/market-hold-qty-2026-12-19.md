# Task Estimate: 市场长按调份数实现
Generated: 2026-12-19

## Summary

推荐工期 **1.5 天**（乐观 1 / 预期 1.5 / 悲观 2.5）。把握 **Medium**。最大风险是为了让 `MARKET` 调份数能按住连调，拆掉或绕过全局 `not event.echo`，使按住 `E` / `T` / `U` 连卖、连跳过夜或连修房；或卖出、卖空、换行、关面板后，尚未松开的调份数键继续改份数。

## Task Description

在不改院内拨菜、不改计价公式、不改雨丝的前提下，按已通过短规格与已同步并复审通过的互动文档，给 `MARKET` 卖菜面板的拟卖份数加上长按连调：点一下立刻 ±1，按住先停 0.40 秒，等待结束后第一次连调立刻发生，之后每隔 0.08 秒再连调 1 份，松手即停，钳在 `[1, available]`。本次只估实现工期，不改代码、不改规格、不改 GDD。

## Complexity Assessment

| Factor | Assessment | Notes |
|--------|-----------|-------|
| Systems affected | `MARKET` 面板输入、拟卖份数状态、卖菜预览刷新 | 计价、背篓、院内拨菜、走路保持只读；全局忽略 echo 仍保留 |
| Files likely modified | 1 | 主改 `src/main/main.gd`。`farm_world.gd`、`player.gd`、`market_stall.gd` 预期不改 |
| Size of affected files | 见下表 | Grep 非空行；分支行近似复杂度，注释和字符串也会计入 |
| New code vs modification | 约 30% 改现行点按与换行/卖出/关面板路径，70% 新增按住计时与停调 | 现行市场 `A`/`D`/`←`/`→` 一次只 ±1；`_unhandled_input` 只处理 `pressed and not echo`，松手事件目前进不来 |
| Integration points | 6 | 全局按键门、市场点按、`_process` 计时、换行/滚轮、卖出与卖空同步、卖菜面板预览 |
| Test coverage needed | High（手测） | 仓库无 `tests/`；`qa.level` 为 minimal。验收靠规格实机条，含方向键分测、院内与过夜回归、白菜 2 份 13 文 |
| Existing patterns available | Partial | 点按钳位、换行复位、`_sync_market_sell_count`、`quote_basket_sale` 预览已有。按住计时、松手、同向双键、后按下方向生效是新做法。走路已用 `Input.is_key_pressed`，可作按住判定参照，但不得拿 echo 当调份数输入 |

**Affected file measurements (Grep):**

| File | Non-blank lines | Branch lines | Role in this task |
|------|-----------------|--------------|-------------------|
| `src/main/main.gd` | 1399 | 241 | `_unhandled_input`、`_handle_market_input`、`_sync_market_sell_count`、`_process`、卖菜面板绘制与底栏「A/D调份数」 |
| `src/world/farm_world.gd` | 921 | 187 | `quote_basket_sale` / `sell_crop` 等卖出与预览；本次不改公式 |
| `src/world/player.gd` | 111 | 21 | `can_walk()` 仅 `NONE` 为真；`MARKET` 打开时按住 `A`/`D` 不会带动角色。预期不改 |
| `src/market/market_stall.gd` | 103 | 8 | 卖出柜台；本次不改 |
| `src/main/screen_overlay.gd` | 8 | 未单列分支（文件过短，实现预期不改） | HUD 层转发绘制 |

Grep 未能计数的路径：仓库没有 `tests/` 目录；本工作区没有 `.claude/`，估算技能正文从主仓 `/Users/lespark/项目/Duishancun/.claude/skills/estimate/SKILL.md` 只读取得，未改主仓。`src/main/screen_overlay.gd` 的分支行未计入上表合计，因其预期不改。

现行代码对照（实现前）：

- `_unhandled_input` 第 316 行：`event is InputEventKey and event.pressed and not event.echo`。按住不会连发，松手也不会进入处理。
- `_handle_market_input`：`A`/`←` 减 1 且不低于 1；`D`/`→` 加 1 且不超过 `available`；`W`/`S` 换行后把 `_market_sell_count` 置 1 再 `_sync_market_sell_count`。
- 滚轮在 `MARKET` 只调用 `_move_panel_cursor`，不复位拟卖份数。规格 New Rules §4 与互动文档 Core Rules 第 4 条写明滚轮换行也复位为 `1`。
- 打开面板时 `_market_sell_count = 1` 再同步。空列表时同步把份数置 `0`，调份数键因 `rows.size() > 0` 无操作。
- `_process` 目前只推进消息倒计时，没有市场按住计时。
- 卖菜面板已按 `_market_sell_count` 画「拟卖:N份（+X文）」；作物走 `quote_basket_sale`，山货与加工品走单价乘份数。底栏仍写「A/D调份数」。

**Key files likely affected:**
- `src/main/main.gd` -- 保留全局 `not event.echo`。`MARKET` 下 `A`/`D`/`←`/`→` 点按立刻 ±1 并开始按住计时；`_process` 在 0.40 秒后立刻做第一次连调，再每 0.08 秒连调 1 份；松手、卖出、卖空、换行、滚轮换行、关面板、`R` 重开时停调。`E`/`Space`/`Enter`/`F` 与院内拨菜继续忽略连发。预览仍读现行计价，不改底栏文案。
- `src/world/farm_world.gd` -- 预期不改。实现只读 `quote_basket_sale` 与可卖份数。
- `src/world/player.gd` -- 预期不改。
- `src/market/market_stall.gd` -- 预期不改。
- `production/qa/evidence/` 下市场长按证据 -- 实现后新拍手测记录，不在本次估算提交范围内。

## Effort Estimate

| Scenario | Days | Assumption |
|----------|------|------------|
| Optimistic | 1 | 按住计时一次接上；全局 echo 门不动；换行/卖出/关面板停调一次做对；规格验收一轮通过 |
| Expected | 1.5 | 正常节奏；松手与停调补一轮；方向键、到头、院内与按住 `E` 回归手测一轮；含一次实现复审 |
| Pessimistic | 2.5 | 误用 echo 或漏停旧长按，导致连卖或换行后继续加份；滚轮换行复位与同向双键要再收一轮并重测 |

**Recommended budget: 1.5 days**

对照：`production/sprints/sprint-001.md` 把 M 档 story 记为约 1 天，003/004 已按 1 天完成。那些是库存与卖价逻辑。短规格审核 Scope signal 为 S，互动文档复审 Scope signal 为 M。本次改动面小于开局引导与先补地，但输入门、停调条件和实机手测多于普通点按修补，故预期取 1.5 天，不按 1 天 M 直接套，也不按 3 天视觉叠层套。

## Confidence: Medium

短规格已审核通过（记录提交 `adfe02a`），互动文档已同步（`660a719`）并复审 APPROVED（`519ed08`）。点按、延迟、间隔、钳位、不走 echo、长按不卖出都已写死，所以不是 TBD 需求，把握不到 Low。把握停在 Medium，是因为：互动文档复审仍有未写入 States / Acceptance / Core Rules 的建议项；0.08 秒间隔肉眼难判；现行 `_unhandled_input` 看不到松手，滚轮换行也不复位拟卖份数；仓库没有 `tests/`，冲刺历史也没有同类「面板按住计时」完成样本可校准。

## Risk Factors

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|------------|
| 为长按调份数拿掉或绕过全局 `not event.echo`，按住 `E`/`T`/`U` 连卖、连跳、连修 | 中 | 高 | 实现只给 `MARKET` 调份数开按住计时例外；卖出键与院内、过夜、修房继续走现行 echo 门。验收按住 `E`/`Space`/`Enter`/`F` 至少 1 秒 |
| 卖出、卖空、换行、关面板后，尚未松开的调份数键继续连调 | 中 | 高 | 这些路径立刻清按住状态；要再连调须松开后重新按下。已定口径写明卖出、卖空也要停 |
| 现行滚轮换行只移动光标，不把拟卖复位为 `1`；若停调只挂钩键盘换行，滚轮后旧长按可能继续加 | 高 | 中 | 实现按规格 §4 与互动文档 Core Rules：滚轮换行同样复位为 `1` 并停止连调。本次估算不改文档 |
| 互动文档 States 仍只写 `A/D` 调份数，未写方向键与连调 | 高 | 低 | 实现以规格与 Core Rules 第 4 条为准：`A`/`D`/`←`/`→` 都算调份数。本次不改文档 |
| 互动文档验收未单列连减、到头、松手、换行按住、按住 `F`、院内按住 | 高 | 中 | 手测同时对照短规格 Acceptance Criteria 对应各条，不只跑互动文档已写入的三条 |
| 0.08 秒间隔肉眼难判 | 高 | 低 | 实机按「能看到 3、4、5 依次出现」判定，不要求秒表卡间隔 |
| 规格边界（同时按加减、`A` 与 `←` 同向、空列表、打开面板拟卖为 `1`）未写入 Core Rules | 高 | 中 | 实现仍以规格边界为准：后按下方向生效；同向不双倍；空列表无操作；开面板拟卖为 `1` |
| 院内 `T` 未复述三点、Game Feel 仍写一家四口 | 高 | 低 | 与本次市场长按无关，不纳入实现范围 |
| 无自动化测试，旧市场截图不能证明长按手感 | 高 | 中 | 按规格在 1280×720、菜市场、`available ≥ 8` 条件下实机勾选；实现后另存证据 |

## Dependencies

| Dependency | Status | Impact if Delayed |
|-----------|--------|-------------------|
| 短规格 `design/quick-specs/market-hold-qty-2026-12-19.md`（审核通过，记录提交 `adfe02a`） | Ready | 无规格则不能开工 |
| 互动文档 `design/gdd/movement-interaction.md` 已同步（`660a719`） | Ready | 实现时若仍对照旧「只钳位、忽略 echo」，会漏连调口径 |
| 互动文档复审 APPROVED（记录提交 `519ed08`） | Ready | 无复审结论则实现验收口径不稳 |
| 现行 `src/main/main.gd` 的 `_unhandled_input`、`_handle_market_input`、`_sync_market_sell_count`、卖菜面板绘制 | 已对照 | 不改这些入口就无法接上按住计时 |
| `quote_basket_sale` 与现行卖出接口 | Ready | 预览与卖出保持只读调用；本次不改计价公式 |
| 院内拨菜、雨丝、主目录实机局 | 不在本次范围 | 本次估算与实现都不改那些路径或工作区 |

## Suggested Breakdown

| # | Sub-task | Estimate | Notes |
|---|----------|----------|-------|
| 1 | 对照现行输入门与规格，定按住状态：方向、按下时刻、是否已过 0.40 秒、停调条件 | 0.5 天 | 确认全局仍忽略 echo；`MARKET` 调份数不把 `event.echo` 当输入；现行处理看不到松手 |
| 2 | 点按立刻 ±1；0.40 秒后第一次连调立刻发生；其后每 0.08 秒 1 份；松手即停；钳在 `[1, available]` | 0.5 天 | 同向双键不双倍；后按下方向生效；空列表无操作；长按不调用卖出 |
| 3 | 换行、滚轮换行、卖出、卖空、关面板、`R` 时立刻停调；预览随份数刷新 | 0.25 天 | 滚轮换行按规格复位为 `1`。底栏「A/D调份数」不改。计价公式不改 |
| 4 | 按规格实机手测：点按、连加、连减、到头、松手、按住卖出键、换行按住、院内与过夜回归、白菜 2 份 13 文 | 0.25 天 | 方向键单独再测。0.08 秒按「能看到 3、4、5 依次出现」判定 |
| | **Total** | **1.5 天** | 与推荐工期一致；第 4 项若一次不过，走悲观档 |

## Notes and Assumptions

- 范围只估市场长按调份数实现。院内拨菜不改。不改计价公式。不改雨丝。不改代码、不改规格、不改 GDD；本文只记录估算。
- 已定实现口径：点一下立刻 ±1；按住先停 0.40 秒；等待结束后第一次连调立刻发生，之后每隔 0.08 秒再连调 1 份；松手即停。钳在 `[1, available]`。长按不卖出。`E`/`Space`/`Enter`/`F` 仍忽略连发。全局仍忽略 echo；`MARKET` 调份数由按住计时驱动，不把 `event.echo` 当调份数输入。卖出、卖空、换行、关面板时，尚未松开的调份数键立刻停止连调。
- 两个常数写在输入脚本里即可，不必进 `data/config.json`。允许实现时微调，但必须同时满足：点一下仍立刻 ±1；按住后有一段明显短于连加的停顿；停顿结束后能看出份数在连续变；松手后份数不再自己走。
- 互动文档复审建议项列入风险，本次估算不改文档：States 未写方向键与连调；验收未单列连减、到头、松手、换行按住、按住 `F`、院内按住；0.08 秒间隔肉眼难判，实机按「能看到 3、4、5 依次出现」判定；规格边界未写入 Core Rules，实现仍以规格为准；院内 `T` 未复述三点、Game Feel 仍写一家四口，与本次无关。
- 短规格审核另有建议：滚轮换行、关面板、同时按加减、空列表未单列验收。实现与手测仍按规格 New Rules 覆盖这些边界。
- 冲刺历史有 sprint-001 的 M≈1 天样本，但没有同类面板按住计时完成记录；本估算部分参照该速度，并因输入门与手测矩阵上调到 1.5 天，已在 Confidence 里写明。没有按实际完成人日回填校准。
- 仓库没有 `tests/` 目录。`project.yaml` 未写 `qa.level`，冲刺记录写明 `qa.level` 为 minimal。
- 本工作区 HEAD 为 `519ed08`，分支 `feat/market-hold`，估算开始时工作区干净。
- 本任务小于 10 天，不必先拆 story 才能开工。
- 下一步若要排期：在已有 sprint 计划上执行 `/sprint-plan update`；当前默认最小流程也可以把本项补进 brief 的 build order。本次不改那些文档。
- 本工作区没有 `.claude/skills/estimate/SKILL.md`，技能按任务约定从主仓只读，未改 `/Users/lespark/项目/Duishancun`，也未改 `/Users/lespark/项目/Duishancun-rain-anim`。
