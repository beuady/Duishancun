# 体力与过夜结算

> **Status**: Approved
> **Author**: user + agents
> **Last Updated**: 2026-12-19
> **Last Verified**: 2026-12-17
> **Implements Pillar**: 一天只有这么多力气，种什么、留多少饭、卖哪筐菜都得算（`design/game-brief.md` Pitch & Feature 1；无 `game-pillars.md`）

## Summary

体力与过夜结算系统是堆山村核心循环的资源地基：每天赋予玩家固定的 12 点体力作为当天全部预算，约束所有农活、上山与加工行为；玩家必须走近 `HouseDoor` / `RiceJar` / `PickleJar`（距该点 `≤ 18.0` 世界 px）再按 `T` 才能过夜，站在 `Spawn (7,7)` 按 `T` 不过夜；过夜时按固定顺序结算生长/休耕、晚饭/安居、背篓变质、市场回涨、新一天天气/赶集与胜负检查，并将体力回满。

> **Quick reference** — Layer: `Core` · Priority: `MVP` · Key deps: `日程与天气`
> （Category: Core；Layer 与 Priority 来自 `design/gdd/systems-index.md`；本档为 `minimal` 可选 GDD；Godot `core` 模块参考缺失，引擎可行性未对照版本文档核验）

## Overview

体力与过夜结算系统管理每日体力池（`DayBudget`）的校验、扣除与过夜回满，并编排 `T` 键过夜的地点守卫和固定结算流水线。玩家在每一次播种、浇水、上山与加工时直接感受到预算收紧，必须在「全田打理」「上山采货」「院内腌菜」之间做出取舍；没有这道硬预算与回家过夜限制，游戏会退化为无成本原地按 `T` 刷天数。

## Detailed Design

### Core Rules

1. **每日体力预算（数据驱动）**：
   - 每天开始时体力回满至 `day.stamina_max`（默认 `12`，来自 `data/config.json`），不支持跨天结余或超出上限。
   - 各动作体力消耗集中配置在 `day.action_costs`：
     - 播种单块地（`plant`）：`-1`
     - 浇单块地（`water_plot`）：`-1`
     - 挑井水浇透全田（`water_field`）：`-2`。村口水井保留这个动作，合拢像素底图后也不改成纯装饰。
     - 上堆山采山货（`forage`）：`-3`。山上 4 个采集点共用这一次采集，不是每点各采一次。
     - 院内余粮加工腌/晒（`process`，`story-006`）：`-2`
   - **零体力消耗动作**：收获成熟作物、米缸与背篓间拨菜、大平镇卖菜、修房升级、步行移动（步行消耗玩家实时移动时间而非体力）。
   - **预算张力验证**：15 块田全种满需 `15` 点体力，高于每日 `12` 点预算，确保玩家无法在一天内无脑铺满所有行为。
2. **原子化扣减与拒绝契约**：
   - 任何耗体力的动作在改变游戏状态前，必须先通过 `can_afford(action)` / `try_spend(action)` 校验。
   - 体力不足时立即拒绝，**不扣体力、不扣金钱、不扣物品、不改地块**，并向玩家返回具体原因提示（例如「上堆山砍柴挖笋要 3 点体力，今天只剩 2 点。回家按 T 过夜。」），禁止静默失败。
   - 拒绝提示不仅在动作发生后返回。玩家已经站在对应互动位置、尚未按下动作键时，对应提示位置也要提前显示同一口径的没体力原因。覆盖播种、浇一块地、挑井水浇全田、上堆山砍柴挖笋、加工腌菜。体力上限 `12` 与各动作消耗不改。细则见 `design/quick-specs/ux-feel-2026-12-19.md` 与 `hud-feedback.md`。
3. **只在走近院内三点过夜守卫（`T` 键）**：
   - 按 `T` 仅在玩家走近 `HouseDoor` / `RiceJar` / `PickleJar`（距该点 `≤ 18.0` 世界 px，与 `movement-interaction.md` 开面板同一判定）且本局未结束（`is_game_over == false`）时允许触发过夜。`Spawn` 不算过夜点。
   - 在田间、水井、堆山、大平镇菜市场按 `T` 时拒绝过夜；站在 `Spawn (7,7)` 按 `T` 也不过夜。给出提示（「只有走近屋门、米缸或腌菜缸才能按 T 过夜；田间、堆山、集市都过不了夜。」），天数不推进、体力不恢复。
4. **解耦与固定过夜结算顺序（打破循环依赖）**：
   - 为避免与农耕、背篓、米缸、市场产生双向循环依赖，本系统只持有体力池与过夜生命周期调度权，通过有序过夜钩子/事件（`overnight_settled` 阶段回调）通知订阅方，不反向读取它们的内部细节。
   - **统一过夜结算流水线**（2026-12-17 主人确认，此 7 步为最终契约，替代 systems-index 旧稿的「吃饭 → 变质 → 回涨 → 地力」）：
     1. **翻天与回满**：记录 `closed_day = day`，`day += 1`，`budget.start_new_day()`（体力回满至 `12`）。
     2. **农田生长与休耕恢复（`farming-soil.md`）**：已种未熟地块按 `已浇水 +2 / 未浇水 +1` 推进生长并清除 `watered`；空置整夜的地块休耕地力 `+1`（上限 `3`）。
     3. **晚饭与安居结算（`rice-jar-wellbeing.md`）**：仅消耗米缸口粮并增减安居度。若安居 `≤ 0`，立即置 `is_game_over = true`、写入失败战报并**提前终止**后续过夜步骤。
     4. **背篓保鲜推进（`basket-inventory.md`）**：背篓内 `wilts == true` 且达到保鲜期的作物变蔫（米缸与加工品不腐坏；因晚饭仅吃米缸，步骤 3 与步骤 4 互不影响）。
     5. **市场收购价回涨（`market-pricing.md`）**：各作物收购价向基础价回涨一档（`+20%` 基础价，不超过基础价），清空当日卖出计数 `sold_this_cycle`。
     6. **新一天天气与赶集日（`calendar-weather.md`）**：掷晴雨与赶集热销作物；若今日下雨，所有已种未熟地块自动标记 `watered = true`。
     7. **生成战报与胜负检查（`homestead-progression.md`）**：拼装 `daily_report`，检查「两层红砖楼 + 安居 ≥ 80」是否达成「安居乐业」。

### States and Transitions

| 状态 | 含义 | 允许操作 | 转移条件 |
|---|---|---|---|
| `DAY_ACTIVE` | 当日进行中，`0 ≤ stamina ≤ 12` | 消耗体力动作（满足余额时）、零体力动作、走近 `HouseDoor` / `RiceJar` / `PickleJar` 且 `≤ 18.0` 后按 `T` | 走近三点且 `≤ 18.0` 后按 `T` → `SETTLING_OVERNIGHT` |
| `SETTLING_OVERNIGHT` | 过夜原子结算中（单帧同步完成） | 无外部输入 | 结算中安居归零 → `GAME_OVER`；否则 → `DAY_ACTIVE`（次日，体力回满） |
| `GAME_OVER` | 一家挨饿散伙，本局结束 | `R` 先确认；`Enter` 才重开；`Esc` 取消后仍停在失败 | `Enter` 确认 → `DAY_ACTIVE`（第 1 天，体力 `12`） |

### Interactions with Other Systems

- **日程与天气（`calendar-weather.md`，上游）**：过夜第 1 步推进 `day`，第 6 步调用其刷新新一天晴雨、赶集日与热销作物。
- **移动与互动（`movement-interaction.md`，下游）**：将 `T` 键转发至 `try_end_day(player_pos)`，并检查体力动作拒绝消息展示。
- **农耕与地力（`farming-soil.md`，下游）**：播种/浇水/挑水消费体力；订阅过夜步骤 2（生长与休耕）。
- **背篓与库存变质（`basket-inventory.md`，下游）**：订阅过夜步骤 4（背篓变质推进）。
- **米缸与安居度（`rice-jar-wellbeing.md`，下游）**：订阅过夜步骤 3（晚饭扣除与安居/失败判定）。
- **市场与动态定价（`market-pricing.md`，下游）**：订阅过夜步骤 5（价格回涨与周期计数清零）。
- **余粮加工（`food-processing.md`，下游）**：加工动作消费 `process` 体力（`-2`）。
- **家园升级与胜负（`homestead-progression.md`，下游）**：订阅过夜步骤 7（安居乐业里程碑检查）。
- **HUD 与可读性反馈（`hud-feedback.md`，下游）**：读取 `stamina / maximum` 与 `daily_report` 实时展示。

## Edge Cases

- **If** 玩家剩余体力为 `1` 并尝试执行消耗 `2`（浇全田/加工）或 `3`（上山）的动作：校验返回 `false`，体力保持 `1`，不扣钱、不扣原料、不产出物品，显示具体差额提示。
- **If** 玩家体力恰好降至 `0`：仍可步行回院子、收获成熟作物、拨米缸、去大平镇卖菜、修房，并可走近 `HouseDoor` / `RiceJar` / `PickleJar`（距该点 `≤ 18.0`）后按 `T` 过夜（不会死锁）。
- **If** 玩家在 `YARD` 面板打开状态下按 `T`：自动关闭院内面板并过夜，前提是当时已满足走近 `HouseDoor` / `RiceJar` / `PickleJar` 且距该点 `≤ 18.0` 的判定（对齐 `main.gd` 现行行为）。
- **If** 玩家在大平镇 `MARKET` 面板、田间、水井、堆山，或站在 `Spawn (7,7)` 按 `T`：被地点守卫拒绝，天数与体力均不变。
- **If** 过夜步骤 3 触发 `is_game_over`（安居归零）：立即中断步骤 4–7，不再播报新一天晴雨或触发胜利结局，直接弹出「一家挨饿散伙」失败面板。
- **If** 玩家按 `R`：先打开确认弹窗，体力、天数与 `is_game_over` 都不变。**If** 确认弹窗打开后按 `Enter`：体力重置为 `stamina_max`（12），`day` 复位为 `1`，`is_game_over` 清除。**If** 按 `Esc`：弹窗关闭，本局不变。
- **If** 某动作同时检查体力与金钱/库存（如播种缺钱、加工缺 2 份原料）：必须先校验所有前置条件全部满足再扣体力，绝不能出现「扣了体力但因缺钱/背篓满而失败」。

## Dependencies

**上游依赖**：
- `design/gdd/calendar-weather.md`（3 日程与天气）— 硬依赖：天数推进与新一天天气/赶集生成。

**下游依赖方**：
- `design/gdd/movement-interaction.md`（4 移动与互动）— 硬依赖：路由 `T` 键与耗体力动作反馈。
- `design/gdd/farming-soil.md`（6 农耕与地力）— 硬依赖：扣除种植/浇水体力，订阅过夜生长与休耕。
- `design/gdd/basket-inventory.md`（7 背篓与库存变质）— 软依赖：订阅过夜保鲜推进。
- `design/gdd/rice-jar-wellbeing.md`（8 米缸与安居度）— 硬依赖：订阅过夜晚饭与安居结算。
- `design/gdd/market-pricing.md`（9 市场与动态定价）— 软依赖：订阅过夜价格回涨。
- `design/gdd/food-processing.md`（10 余粮加工）— 硬依赖：扣除加工体力（`-2`）。
- `design/gdd/homestead-progression.md`（11 家园升级与胜负）— 软依赖：订阅过夜里程碑判定。
- `design/gdd/hud-feedback.md`（12 HUD 与可读性反馈）— 硬依赖：展示当前体力与 `daily_report`。

## Visual/Audio Requirements

- 无复杂过场动画（首版同步翻天并刷新 `daily_report` 消息条）；过夜后若天气变化则立即刷新天空与雨丝。
- 没体力拒绝时有拒绝音，同时顶栏体力数字和拒绝提示仍写出所需与剩余。过夜成功时有过夜音，同时天数、体力回满和战报仍更新。过夜地点不对不另做拒绝音，只保留现行短消息。不改体力上限和过夜 7 步。细则见 `design/quick-specs/audio-bgm-2026-12-19.md`。

## Game Feel

- 体力数字的每一次递减都应伴随清晰的结果消息（如「播下红苔菜（-2文，-1体力）」），让玩家直观感到「每点力气都花在刀刃上」；体力耗尽时仍可收获、拨粮、卖菜并走回家过夜，避免卡死挫败。

## UI Requirements

- 顶栏常驻 `体力 当前/上限`（如 `体力 12/12`），顶栏次行显示最新 `daily_report` 结算全文（`hud-feedback.md`）。
- 体力不足或异地按 `T` 时在屏幕下方消息行显示持续 `3.5 s` 的黄色提示。

## Cross-References

| 本文位置 | 引用系统 | 引用规则 | 来源文档 |
|---|---|---|---|
| Core Rules #1/#3 | 体力预算与走近三点过夜 | 体力 12、动作耗点、走近 `HouseDoor` / `RiceJar` / `PickleJar` 且 `≤ 18.0` 才允许 `T` 过夜 | `story-001-day-budget.md` / `src/day/day_budget.gd` / `movement-interaction.md` |
| Core Rules #1 | 余粮加工（10） | 腌/晒消耗 2 点体力 | `design/gdd/food-processing.md` / `story-006` |
| Core Rules #4 | 日程与天气（3） | 过夜刷新晴雨与赶集热销 | `design/gdd/calendar-weather.md` |
| Core Rules #4 | 农耕/米缸/背篓/市场 | 过夜 7 步固定结算契约 | `story-001`, `story-002`, `story-003`, `story-004`, `story-005` |

## Acceptance Criteria

- **GIVEN** 新一天开始且 `stamina_max = 12`，**WHEN** 玩家依次执行播种（-1）、浇单块（-1）、挑井水（-2）、上山（-3）、加工（-2），**THEN** 体力依次降为 `11 → 10 → 8 → 5 → 3`。
- **GIVEN** 玩家剩余体力为 `2`，**WHEN** 尝试上山采货（需 `3` 体力），**THEN** 动作被拒绝，体力仍为 `2`，山货数量不变，返回包含所需体力与剩余体力的明确提示。
- **GIVEN** 玩家剩余体力不够采山货，且已站在采集点，**WHEN** 尚未按 `E`，**THEN** 提示位置已能读到没体力原因，句子含动作名「上堆山砍柴挖笋」、所需点数、今日剩余点数，以及「回家按 T 过夜。」
- **GIVEN** 玩家位于田间、水井、堆山或大平镇菜市场，**WHEN** 按下 `T`，**THEN** 过夜被拒绝，`day` 与 `stamina` 均不变，提示必须走近 `HouseDoor` / `RiceJar` / `PickleJar` 才能过夜。
- **GIVEN** 玩家走近 `HouseDoor`、`RiceJar` 或 `PickleJar`（距该点 `≤ 18.0`）且米缸存粮足够，**WHEN** 按下 `T`，**THEN** `day` 加 1、体力恢复至 `12`，并依次完成作物生长/休耕、晚饭结算、背篓变质、市场回涨、新一天天气/赶集刷新与结局检查。
- **GIVEN** 玩家走近 `HouseDoor`、`RiceJar` 或 `PickleJar`（距该点 `≤ 18.0`）且米缸缺粮导致本次晚饭后安居归零，**WHEN** 按下 `T`，**THEN** `is_game_over` 立即置为 `true`，不再触发胜利结局。此后按 `R` 先出确认，`Esc` 后仍停在失败，`Enter` 后才重开；确认弹窗未打开时，其他操作均被拒绝。
- **GIVEN** 玩家站在开局点 `Spawn (7,7)`，**WHEN** 按下 `T`，**THEN** 不过夜，天数和体力不变。
- **GIVEN** 玩家剩余体力为 `1` 但金钱为 `0`（不足以买 2 文红苔菜种子），**WHEN** 尝试播种红苔菜，**THEN** 播种因缺钱被拒绝，剩余体力仍为 `1`（不发生误扣体力）。
- **GIVEN** 修改 `data/config.json` 中 `day.stamina_max` 或 `day.action_costs`，**WHEN** 重启游戏，**THEN** 体力上限与对应动作扣点按配置文件生效。

## Open Questions

无未决问题。2026-12-17 已确认：过夜顺序就是上面的 7 步（翻天回满 → 生长/休耕 → 晚饭/安居 → 变质 → 回涨 → 天气/赶集 → 胜负）。水井浇全田与山上四点共用一次采集也已确认，见体力消耗表。
