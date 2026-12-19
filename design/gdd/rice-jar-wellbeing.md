# 米缸与安居度

> **Status**: Approved
> **Author**: user + agents
> **Last Updated**: 2026-12-19
> **Last Verified**: 2026-12-17
> **Implements Pillar**: 一家四口每天固定要吃，吃完才轮到你卖钱——口粮是支出，不是库存（`design/game-brief.md` Hooks & Feature 2；无 `game-pillars.md`）

## Summary

米缸与安居度系统将家庭存粮（米缸）与随身卖货（背篓）彻底分开：玩家需先走近 `HouseDoor` / `RiceJar` / `PickleJar`（距该点 `≤ 18.0` 世界 px）打开 `YARD` 面板，再在面板里把作物、山货或加工品拨入米缸；站在 `Spawn (7,7)` 不开面板，因此不能在 `Spawn` 拨菜。每晚过夜仅从米缸扣除全家晚饭所需口粮；吃饱则安居度上升（+4），缺粮则按缺少份数重罚安居度（-7/份），安居归零即触发「一家挨饿散伙」失败结局。

> **Quick reference** — Layer: `Core` · Priority: `MVP` · Key deps: `作物与物品数据表`, `日程与天气`, `体力与过夜结算`, `背篓与库存变质`
> （Category: Economy；Layer 与 Priority 来自 `design/gdd/systems-index.md`；本档为 `minimal` 可选 GDD；Godot `scripting` 模块参考缺失，引擎可行性未对照版本文档核验）

## Overview

米缸与安居度系统维护家中独立存粮容器（`RiceJar`）与家庭生活指数（`安居` / `welfare`），将「一家人今晚能不能吃饱」变成玩家每天必须主动计算的决策点。玩家先走近 `HouseDoor` / `RiceJar` / `PickleJar`（距该点 `≤ 18.0`）打开 `YARD` 面板，再在面板里拨菜进出米缸（支持单份、成组与一键凑够今晚晚饭）；`Spawn` 不开面板，因此不能在 `Spawn` 拨菜。过夜结算时承担口粮盈亏对安居度的直接后果；没有米缸与背篓的分离，卖菜与吃饭就会混为一谈，失去本作最核心的生活取舍感。

## Detailed Design

### Core Rules

1. **米缸容器规则（独立、不腐、不可直卖）**：
   - 米缸（`rice_jar`）与背篓（`basket`）完全独立：大平镇菜市场绝不读取或出售米缸内的物品，晚饭结算绝不自动吃掉背篓里的物品。
   - 米缸无容量上限，内部存粮永不腐坏。
   - 开局初始存粮读取 `data/config.json` 的 `start.rice_jar`（默认 `baicai × 2`，折合 `4` 份口粮，恰好覆盖第 1 晚四口人晚饭，避免开局即暴毙）。
   - 米缸总口粮值：`total_food_value = Σ(米缸作物份数 × 对应口粮值) + 山货捆数 × wild_goods_food(2) + 加工品份数 × processed_food(2)`（若包含变蔫作物，其单份口粮按 `max(1, food - 1)` 计）。
2. **院内拨菜操作（零体力消耗，满足 Kill condition 防烦要求）**：
   - 先走近 `HouseDoor` / `RiceJar` / `PickleJar`（距该点 `≤ 18.0` 世界 px）打开 `YARD` 面板，再在面板里拨菜，不消耗体力。`Spawn` 不开面板，因此不能在 `Spawn` 拨菜。
   - 支持三种粒度，确保 4 口之家凑齐晚饭无需连续点 4–6 下：
     - **单份拨动**：背篓 → 米缸（`+1`）、米缸 → 背篓（`-1`，受背篓容量上限限制）。
     - **成组拨动**：一次拨动 `food.transfer_batch_size`（默认 `4`）份，不足时按实际余量拨出。
     - **一键凑晚饭（`fill_jar_for_dinner` / `F` 键）**：计算今晚缺口 `deficit = max(0, dinner_need - rice_jar_food_value)`；若已有足够口粮则提示「已够今晚吃饱」；否则按下面的顺序每次拨 1 份，直到 `deficit <= 0` 或背篓为空，并返回拨入数量与是否仍缺口粮。排序在每次拨出前重算，只看背篓里还在的份：
       1. 已变蔫的作物先于新鲜作物、山货和加工品。
       2. 同一档内按口粮性价比从高到低：`食物值 / 计价`。作物用数据表 `price`；变蔫作物的食物值用 `max(1, food - 1)`；山货用平日价 14；加工品用该批写死的单价，食物值 2。
       3. 比值相同则计价更低的优先；仍相同则作物索引小的优先，然后山货，然后加工品。
       大蒜（`1/23`）和南瓜（`3/26`）因此排在白菜、萝卜后面，不会被自动拨进米缸，除非前面的菜已经不够今晚的缺口。
3. **每日晚饭消耗规则（过夜步骤 3）**：
   - 今晚所需口粮份数：`dinner_need = family × food.portions_per_person`（默认 `portions_per_person = 1`；开局 `family = 4` → 需 `4` 份；修院大娃成婚后 `family = 3` → 需 `3` 份；盖红砖楼二娃成婚后 `family = 2` → 需 `2` 份）。
   - **消耗顺序**：仅从米缸按确定顺序整份消耗（作物索引 `0..10` → 山货 → 加工品；同种存在变蔫时优先消耗变蔫批次），每消耗 1 份即从 `remaining` 扣除该物品的口粮值，直至 `remaining == 0` 或米缸耗尽。
   - **整份消耗不结转**：若 `remaining = 1` 而米缸下一件物品是 `food = 3` 的糙米，仍消耗整 1 份糙米使 `remaining` 归 `0`，多出的 `2` 份饱腹值不结转到次日。
   - 返回精确结果：`{ needed, fed, shortfall, remaining_food }`。
4. **安居度（`welfare`）升降与失败条件**：
   - 开局 `welfare = welfare.start`（默认 `65.0`），数值区间钳位在 `[0, 100]`（`welfare.fail_threshold = 0`、`welfare.max = 100`）。
   - **吃饱（`shortfall == 0`）**：`welfare = min(100, welfare + 4)`（`food.welfare_gain_full = 4`）。
   - **挨饿（`shortfall > 0`）**：`welfare = max(0, welfare - 7 × shortfall)`（`food.welfare_loss_per_portion = 7`），结算文案必须明确写清「第 N 天晚饭缺 X 份口粮（家里 Y 口只凑出 Z 份，安居 -W）」。
   - **失败判定**：若结算后 `welfare <= 0`，立即置 `is_game_over = true`，记录里程碑「第 N 天：安居归零，一家挨饿散伙」，触发失败结局面板，仅可按 `R` 重开。
   - **房屋升级加成（来自 `homestead-progression.md`）**：修院 `+15`、盖红砖楼 `+20`（上限仍为 `100`）；达成「安居乐业」结局需同时满足红砖楼建成且 `welfare >= 80`（`welfare.ending_threshold = 80`）。

### States and Transitions

| 状态 | 判定条件 | 表现与提示 | 转移 |
|---|---|---|---|
| `FED_SAFE` | `rice_jar_food_value >= dinner_need` 且 `welfare >= 80` | HUD 米缸行绿色「够吃」，已满足结局安居门槛 | 拨出导致不够 → `STARVATION_RISK` |
| `FED_NORMAL` | `rice_jar_food_value >= dinner_need` 且 `0 < welfare < 80` | HUD 米缸行绿色「够吃」，过夜后安居 `+4` | 安居达 80 → `FED_SAFE`；存粮不足 → `STARVATION_RISK` |
| `STARVATION_RISK` | `rice_jar_food_value < dinner_need` 且 `welfare > 0` | HUD 米缸行橙红告警「差 X 份！」，过夜将按 `-7/份` 扣安居 | 补足米缸 → `FED_NORMAL`；过夜扣至 `0` → `STARVED_GAME_OVER` |
| `STARVED_GAME_OVER` | `welfare <= 0` | 弹出「一家挨饿散伙」失败面板，锁定所有非重开操作 | 按 `R` 重开 → `FED_NORMAL`（第 1 天，安居 65） |

### Interactions with Other Systems

- **作物与物品数据表（`crop-item-data.md`，上游）**：按物品 `id`/索引读取 `food` 口粮值。
- **日程与天气（`calendar-weather.md`，上游）**：晚饭战报引用当日天数 `closed_day`。
- **体力与过夜结算（`stamina-day-cycle.md`，上游）**：订阅过夜步骤 3 执行 `consume_dinner` 与安居/失败更新；若触发失败则通知过夜流水线提前终止。
- **背篓与库存变质（`basket-inventory.md`，上游）**：双向拨菜的另一端；从米缸拨回背篓前须经背篓容量校验，变蔫物品按 `max(1, food - 1)` 计口粮。
- **移动与互动（`movement-interaction.md`，下游）**：院内面板快捷键驱动所有拨菜方法。
- **家园升级与胜负（`homestead-progression.md`，下游）**：读取 `welfare` 判定是否满足 `≥ 80` 结局门槛；房屋升级时写入 `family` 人数变化与安居奖励。
- **HUD 与可读性反馈（`hud-feedback.md`，下游）**：底部 HUD 常驻展示 `米缸（晚饭 现有/需份 · 够吃/差X份）` 与具体存粮明细。

## Edge Cases

- **If** 背篓里有 20 份糙米但米缸为 0，玩家直接按 `T` 过夜：晚饭**绝不**自动吃背篓里的糙米，按缺 `4` 份口粮结算（安居 `-28`），明确提示记得往米缸拨菜。
- **If** 玩家按 `F` 一键凑晚饭，但背篓全部物品加起来仍不够今晚所需：将背篓全部可食物品拨入米缸，并明确报告「已全拨进米缸（现有 X 份），今晚晚饭仍差 Y 份！」。
- **If** 玩家从米缸拨菜回背篓时背篓剩余空间 `free = capacity - total_units` 小于请求数量：若 `free == 0` 则拒绝并提示背篓已满；若 `0 < free < requested` 则仅拨出 `min(requested, jar_count, free)` 份，超出部分留在米缸内，绝不丢失物品（与 `basket-inventory.md` 一致）。
- **If** 玩家当前 `welfare = 10`，今晚缺 `2` 份口粮（应扣 `14`）：安居钳位在 `0`（不出现负数），立即触发 `is_game_over = true`。
- **If** 玩家当前 `welfare = 98`，今晚吃饱（应加 `4`）：安居钳位在 `100`（不超过 `welfare.max`）。
- **If** 米缸内仅有 `1` 份糙米（`food = 3`）而今晚只需 `1` 份缺口（或 `family = 2` 需 2 份）：消耗该整份糙米，吃饱无缺口，米缸归 `0`，多出的口粮值不结转。
- **If** 玩家刚完成修院（`family` 从 `4` 变为 `3`），同一天晚上过夜：按新人口 `3` 计算晚饭需求 `3` 份，不再按 `4` 份扣。

## Dependencies

**上游依赖**：
- `design/gdd/crop-item-data.md`（1 作物与物品数据表）— 硬依赖：读取物品 `food` 值。
- `design/gdd/calendar-weather.md`（3 日程与天气）— 软依赖：战报天数标记。
- `design/gdd/stamina-day-cycle.md`（5 体力与过夜结算）— 硬依赖：过夜步骤 3 调度。
- `design/gdd/basket-inventory.md`（7 背篓与库存变质）— 硬依赖：双向拨菜与容量/变蔫口粮契约。

**下游依赖方**：
- `design/gdd/homestead-progression.md`（11 家园升级与胜负）— 硬依赖：提供 `welfare` 供结局判定，接收升级后人口与安居增量。
- `design/gdd/hud-feedback.md`（12 HUD 与可读性反馈）— 硬依赖：展示米缸份数、预警色与安居数值。

## Visual/Audio Requirements

- HUD 与院内面板中，米缸存粮足够时用柔和绿色（`JAR_OK_TEXT`），不足时用醒目橙红色（`JAR_SHORT_TEXT`）提示缺几份。
- 失败时弹出暗红底红框的「一家挨饿散伙 · 本局结束」面板并列出最近里程碑。

## Game Feel

- `F` 键一键凑晚饭消除重复点击烦恼，同时保留 `D/E/A/X` 精细调配，让玩家既可以省心保底，也可以刻意把高价菜留在背篓、只把便宜口粮菜拨进米缸。

## UI Requirements

- 底部 HUD 第二行常驻米缸状态：`米缸（晚饭 现有/需份 · 够吃/差X份）：物品明细`。
- 院内面板顶部高亮今晚所需口粮与当前缺口，并标明「缺 1 份安居 -7」。

## Cross-References

| 本文位置 | 引用系统 | 引用规则 | 来源文档 |
|---|---|---|---|
| Core Rules #1–#4 | 米缸与背篓分开 | 独立容器、晚饭只吃米缸、吃饱 +4、缺粮 -7/份、归零失败 | `story-002-rice-jar.md` / `src/food/rice_jar.gd` |
| Core Rules #1/#3 | 背篓与库存变质（7） | 米缸不腐坏；变蔫菜口粮 `max(1, food - 1)` | `design/gdd/basket-inventory.md` / `story-003` |
| Core Rules #3/#4 | 家园升级与胜负（11） | 修院/红砖楼调整 `family`（4→3→2）并加安居（+15/+20），结局需安居 ≥ 80 | `design/gdd/homestead-progression.md` / `story-010` |

## Acceptance Criteria

- **GIVEN** 第 1 天开局（`family = 4`、`welfare = 65`），**WHEN** 检查米缸与背篓，**THEN** 米缸内有白菜 `×2`（`4` 份口粮），背篓内有糙米 `×2`，两者互不混叠。
- **GIVEN** 背篓有糙米 `×2` 且米缸为空，**WHEN** 玩家走近 `HouseDoor`、`RiceJar` 或 `PickleJar`（距该点 `≤ 18.0`）后按 `T` 过夜，**THEN** 晚饭结算缺 `4` 份口粮，安居从 `65` 降至 `37`（`-28`），背篓内的糙米 `×2` 保持 untouched，且战报明确写出缺 4 份。站在 `Spawn (7,7)` 按 `T` 不过夜。
- **GIVEN** 米缸为空、背篓有白菜 `×2`（每份顶 2 口粮），**WHEN** 玩家在院内面板按一次 `F` 键，**THEN** 一次性将白菜 `×2` 拨进米缸使米缸达到 `4/4` 份口粮，无需连续按键 4 次。
- **GIVEN** 米缸存粮为 `4` 份且 `family = 4`、`welfare = 65`，**WHEN** 过夜结算晚饭，**THEN** 米缸口粮消耗归 `0`，安居由 `65` 升至 `69`（`+4`）。
- **GIVEN** 当前 `welfare = 10` 且米缸为空（`family = 4`），**WHEN** 过夜结算晚饭，**THEN** 安居钳位到 `0`，`is_game_over` 变为 `true`，显示「一家挨饿散伙」并支持按 `R` 重开。
- **GIVEN** 米缸存有白菜 `×2`，**WHEN** 玩家前往大平镇菜市场打开卖菜面板，**THEN** 卖菜面板不显示米缸里的白菜，也无法将米缸存粮卖出。
- **GIVEN** 今晚还差 1 份口粮，背篓同时有变蔫红苔菜 ×1 和新鲜南瓜 ×1，**WHEN** 按 `F`，**THEN** 只把变蔫红苔菜拨进米缸，南瓜留在背篓。
- **GIVEN** 今晚还差 1 份口粮，背篓只有新鲜大蒜 ×1 和新鲜白菜 ×1，**WHEN** 按 `F`，**THEN** 拨入白菜（`2/7` 高于大蒜的 `1/23`），大蒜留在背篓。

## Open Questions

无未决问题。2026-12-17 已确认：成婚后人口按 4 → 3 → 2 减少，说明已写入 `design/game-brief.md`。`F` 键按「已变蔫，然后高 food/price」拨菜，不按作物索引从头扫。
