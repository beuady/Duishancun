# 市场与动态定价

> **Status**: Approved
> **Author**: user + agents
> **Last Updated**: 2026-12-19
> **Last Verified**: 2026-12-17
> **Implements Pillar**: 同一样菜卖多了压价，想多赚得换着卖（`design/game-brief.md` Hooks & Feature 4；无 `game-pillars.md`）

## Summary

市场与动态定价系统负责大平镇菜市场的收购价：11 种作物各自独立压价、过夜回涨一档，赶集日热销作物在压价之后再乘 1.6；山货只用固定的平日 14 文 / 赶集 18 文；加工品不走这套曲线。玩家卖之前就能看到这一笔的总价，以及再卖 1 份会掉到多少。

> **Quick reference** — Layer: `Feature` · Priority: `MVP` · Key deps: `作物与物品数据表`, `背篓与库存变质`, `移动与互动`, `世界地图与场景切换`, `日程与天气`
> （Category: Economy；Layer 与 Priority 来自 `design/gdd/systems-index.md`；本档为 `minimal` 可选 GDD；Godot `scripting` 模块参考缺失，引擎可行性未对照版本文档核验。`creative-director` / `economy-designer` 镜头未单独咨询 — Solo mode。）

## Overview

市场与动态定价系统给大平镇的每一笔卖菜一个看得见的收购价。同一种作物在本回涨周期里卖得越多，下一份越便宜，最低落到基础价的 40%；过一夜向基础价回升一档（基础价的 20%），而不是第二天自动恢复原价。赶集日不会取消压价，只给当天抽中的 3 种作物再乘 1.6。没有这套价，玩家把背篓一次倒掉和换着卖没有区别，第 3 天以后的取舍就不成立。

## Detailed Design

### Core Rules

1. **谁有价、谁没有**：
   - 只给 `kind == "crop"` 的 11 种作物维护压价状态。红苔菜的销量不改变白菜的价格。
   - 山货不参与压价，也不进热销抽选。平日单价 `market.wild_goods_price`（14），赶集日单价 `market.wild_goods_market_price`（18）。这是固定价，不是 `14 × 1.6`。
   - 加工品不读取作物的压价状态，单价在产出时写死（见 `food-processing.md`）。卖出加工品不增加该作物的卖出计数。
   - 米缸里的物品不能卖。只从背篓扣。
2. **每作物状态**（存在内存，重开清空）：
   - `base`：该作物数据表的 `price`，运行中不变。
   - `ratio_milli`：当前价相对基础价的千分比，开局 `1000`（即 1.000）。下限 `400`（基础价的 40%），上限 `1000`。用整数千分比，避免 0.08 的浮点累积误差。
   - `sold_this_cycle`：自上次过夜以来卖出的份数，只用于界面和战报，不单独参与计价。
3. **卖出 1 份作物的顺序**（同一笔多份按此重复，先收款再降价）：
   - 若该作物在今日 `hot_crop_indices` 中，热销系数用 8/5（1.6）；否则用 1。
   - 新鲜单价 `quoted = max(1, round(base × ratio_milli / 1000 × 热销系数))`，四舍五入且 .5 远离 0（与 GDScript `round` 一致）。
   - 变蔫单价在新鲜单价之后再减半：`max(1, round(quoted × 0.5))`。先有当日市场价，再变蔫，与 `basket-inventory.md` 一致。
   - 入账该整数文，背篓扣 1 份，然后 `ratio_milli = max(400, ratio_milli - 80)`，`sold_this_cycle += 1`。
   - 一笔卖 N 份的收入是这 N 次单价之和，不是「第一份单价 × N」。卖完第 8 份后比率已到 400 的，继续卖仍按 400 计价，并在界面标明「已到收购下限」。
4. **赶集日**：
   - 是否赶集、哪 3 种热销，只读 `calendar-weather.md`（第 3、6、9… 天；`day % 3 == 0`）。
   - 1.6 乘在已经压价的单价上。非热销作物在赶集日只按自己的 `ratio_milli` 卖，不乘 1.6。
5. **过夜回涨（过夜步骤 5）**：
   - 每种作物 `ratio_milli = min(1000, ratio_milli + 200)`，然后 `sold_this_cycle = 0`。
   - 未卖过的作物停在 1000，不会超过基础价。
   - 回涨发生在晚饭和背篓变蔫之后、新一天天气与热销抽取之前。所以玩家过夜后看到的热销名单，对应的是回涨之后的价格。
6. **卖菜入口**：
   - 仅在大平镇 `SellPoint` / `market_zone` 打开 `MARKET` 面板（键位见 `movement-interaction.md`）。
   - 确认前，面板对当前行和拟卖份数调用与实扣相同的计价函数，展示：当前单价、基础价、再卖 1 份的单价、这一笔的总入账。
   - 体力不消耗。金钱只增不减。`is_game_over` 或结局已弹出时拒绝卖菜。
7. **与现行代码的差异**：`src/market/market_stall.gd` 仍按基础价（热销再乘 1.6）整笔平价结算，注释写明压价属于 Story 004。本 GDD 生效后，那次整笔平价应改为上面的逐份计价。数值以本文件和 `story-004` 为准。

### States and Transitions

| 状态 | 条件 | 玩家看见的价格 | 转移 |
|---|---|---|---|
| `FULL_PRICE` | `ratio_milli == 1000` | 单价等于基础价；若今日热销再 ×1.6 | 卖出 1 份 → `DEPRECIATED` |
| `DEPRECIATED` | `400 < ratio_milli < 1000` | 低于基础价；热销仍叠 1.6 | 再卖 → 继续下降或触及下限；过夜 +200 → 上升或回到 `FULL_PRICE` |
| `FLOOR` | `ratio_milli == 400` | 约为基础价的 40%（取整后），界面写「已到收购下限」 | 继续卖停留在本状态；过夜 +200 → `DEPRECIATED` |

山货只有 `WILD_NORMAL`（14 文）和 `WILD_MARKET`（18 文），随 `is_market_day` 切换，无第三态。

### Interactions with Other Systems

- **作物与物品数据表**：读取 `price` 作为 `base`；山货读取 14 / 18。
- **日程与天气**：读取 `is_market_day` 与 `hot_crop_indices`。本系统不抽签。
- **背篓与库存变质**：只扣背篓；变蔫行用半价。新鲜与变蔫分行卖，一笔里不混合。
- **体力与过夜结算**：订阅步骤 5。不读取体力，卖菜不耗体力。
- **移动与互动**：接收 `MARKET` 面板的卖出份数与卖光当前行。
- **世界地图**：只有人在菜市场卖点时才能打开面板。
- **余粮加工**：加工品成交不调用本系统的压价。
- **米缸与安居度**：卖菜不加安居、不吃米缸。
- **HUD**：提供当前单价、下一份单价、一笔总价、下限标记、热销标记。

## Formulas

变量：`base` 为正整数文；`ratio_milli` 为整数，始终夹在 400 与 1000；`hot` 为 0 或 1；`round` 为 .5 远离 0。

```
热销系数 = 1.6 若 hot = 1，否则 1
quoted   = max(1, round(base * ratio_milli / 1000 * 热销系数))
pay      = quoted                         若该份新鲜
         = max(1, round(quoted * 0.5))    若该份变蔫
卖出后   ratio_milli = max(400, ratio_milli - 80)
过夜     ratio_milli = min(1000, ratio_milli + 200)
一笔 N 份收入 = 按上面顺序累加 N 次 pay（每次用更新前的 ratio_milli）
```

整数实现（与上式相同，避免二进制小数）：

```
quoted = max(1, round(base * ratio_milli * (8 若 hot 否则 5) / 5000))
```

边界：

- 开局卖 1 份白菜（base 7，非赶集）：`quoted = round(7) = 7`，之后 `ratio_milli = 920`。
- 紧接着再卖 1 份：`round(7 × 920 / 1000) = round(6.44) = 6`。两份分开卖的合计是 13，不是 14。
- 一次卖 2 份的预览必须显示 +13 文，不能显示 2 × 7。
- 从 1000 连续卖 8 份：千分比为 920、840、760、680、600、520、440，第 8 份按 440 收款后夹到 400。第 9 份仍按 400 收款。
- 白菜在下限且赶集热销：`round(7 × 400 / 1000 × 1.6) = round(4.48) = 4`。压价仍在，1.6 仍在。
- 白菜变蔫、未压价、非赶集：`quoted = 7`，实付 `round(3.5) = 4`。
- 山货赶集日是 18，不是 `round(14 × 1.6) = 22`。
- `ratio_milli` 不会低于 400、不会高于 1000，单价不会因取整变成 0（现行最小 base 为 5；即使 base 被改成 1，下限非热销 `round(0.4) = 0` 也会被夹成 1）。

## Edge Cases

- **If** 拟卖份数大于背篓该行存量：按存量卖，不多扣、不改未卖出份数的价格。份数为 0 或该行为空：拒绝，`ratio_milli` 不变。
- **If** 同一天把一种菜卖到下限再卖：价格停在下限，金钱继续增加，不出现负价格。
- **If** 赶集日卖的是没被抽中的作物：不乘 1.6，压价照常。
- **If** 过夜时 11 种作物都没卖过：11 个比率都保持 1000，计数清零。
- **If** 从 920 过夜：`min(1000, 1120) = 1000`，不会涨到基础价以上。
- **If** 从 400 连过三夜且中间不卖：400 → 600 → 800 → 1000。
- **If** 步骤 3 已经判定散伙：步骤 5 不执行，价格停在失败前的比率；按 R 重开后全部回到 1000。
- **If** 玩家在面板上改份数但没确认：只刷新预览，不扣菜、不压价。
- **If** 卖的是变蔫行：压价步长仍是每份 −80 千分点，不因为半价就少跌。

## Dependencies

**上游**：

- `design/gdd/crop-item-data.md`（1）— 硬依赖：`price` 与山货 14/18。
- `design/gdd/calendar-weather.md`（3）— 硬依赖：赶集日与 3 种热销。
- `design/gdd/world-map.md`（2）— 硬依赖：菜市场卖点。
- `design/gdd/movement-interaction.md`（4）— 硬依赖：`MARKET` 面板键位。
- `design/gdd/basket-inventory.md`（7）— 硬依赖：背篓存量与变蔫半价。
- `design/gdd/stamina-day-cycle.md`（5）— 硬依赖：过夜步骤 5 的调度。卖菜本身不耗体力。

**下游**：

- `design/gdd/homestead-progression.md`（11）— 只读卖菜后的金钱。
- `design/gdd/hud-feedback.md`（12）— 展示单价、下一份价、一笔总价和热销标记。
- `design/gdd/food-processing.md`（10）— 不调用压价；加工品另计价。

## Tuning Knobs

全部进 `data/config.json` 的 `market` 对象，缺省用下列默认值（现行文件还没有后三项，实现 Story 004 时补上）：

| 键 | 默认 | 作用 |
|---|---:|---|
| `hot_multiplier` | 1.6 | 热销系数，已有 |
| `period_days` | 3 | 赶集周期，已有，归日程系统校验 |
| `hot_crop_count` | 3 | 热销种数，已有 |
| `wild_goods_price` | 14 | 山货平日价，已有 |
| `wild_goods_market_price` | 18 | 山货赶集价，已有 |
| `drop_milli` | 80 | 每卖 1 份，千分比 −80（即基础价的 8%） |
| `floor_milli` | 400 | 千分比下限（基础价的 40%） |
| `recover_milli` | 200 | 每过一夜，千分比 +200（即基础价的 20%） |

`drop_milli`、`floor_milli`、`recover_milli` 必须是整数，且 `0 < floor_milli < 1000`、`drop_milli > 0`、`recover_milli > 0`。非法则启动失败，不用静默默认值顶替。

## Visual/Audio Requirements

- 赶集日沿用日程系统：菜市场标题黄色，并写出「赶集」和 1.6 倍。热销行带「热销」标记。
- 变蔫行在菜名后带「蔫」。
- 压价不靠红闪吓唬人。低于基础价时，当前价旁边写出基础价，让落差可读。
- 卖出成功时有卖出音，同时存钱、背篓和短消息仍更新。不因压价播放警报声。赶集日不在菜市场晴雨曲上加市井节奏层。不改卖价。细则见 `design/quick-specs/audio-bgm-2026-12-19.md`。

## Game Feel

卖多了变便宜应该像算账，而不是被偷钱。玩家在按确认之前就看见「这一笔一共多少、下一份还剩多少」。换一种菜或留到回涨之后再卖，收入会高于把同一种一次倒光。这是第 3 天以后还愿意算的原因。

## UI Requirements

`MARKET` 面板每一行至少包含：菜名、新鲜或蔫、是否热销、背篓份数、当前单价、基础价、拟卖份数、这一笔总入账。选中行额外一行：「再卖 1 份是 X 文」；若已在下限，改为「已到收购下限」。底部保留当前金钱。键位提示保持 `movement-interaction.md` 的 W/S、A/D、E、F、Esc。具体字号和底栏位置见 `hud-feedback.md`。

## Cross-References

| 本文位置 | 引用系统 | 引用规则 | 来源 |
|---|---|---|---|
| Core Rules #3/#5 | 背篓（7） | 变蔫在当日市场价上再 ×0.5，最低 1 文 | `basket-inventory.md` / `story-003` |
| Core Rules #4 | 日程（3） | 第 3 天起每 3 天赶集，3 种热销 ×1.6 | `calendar-weather.md` |
| Core Rules #5 | 体力过夜（5） | 回涨是过夜第 5 步 | `stamina-day-cycle.md` |
| Core Rules #1 | 作物数据（1） | 基础价与山货 14/18 | `crop-item-data.md` / `data/config.json` |
| Core Rules #1 | 余粮加工（10） | 加工品不继承 `ratio_milli` | `story-006` |
| Formulas | Story 004 | 每份 −8%、下限 40%、过夜 +20% 基础价 | `story-004-price-board.md` |

## Acceptance Criteria

- **GIVEN** 白菜 `ratio_milli = 1000`、非赶集、背篓有新鲜白菜 ×2，**WHEN** 一次卖出 2 份，**THEN** 收入为 7+6=13 文，卖完 `ratio_milli = 840`，且确认前预览已经显示 13 文而不是 14 文。
- **GIVEN** 只卖了红苔菜，**WHEN** 查看白菜，**THEN** 白菜 `ratio_milli` 仍为 1000。
- **GIVEN** 白菜已到 `ratio_milli = 400` 且今天白菜是热销，**WHEN** 卖 1 份新鲜白菜，**THEN** 单价为 4 文，卖完比率仍为 400。
- **GIVEN** 白菜 `ratio_milli = 400`，**WHEN** 连续过 3 夜且不卖白菜，**THEN** 比率依次为 600、800、1000。
- **GIVEN** 赶集日、白菜不在热销名单、`ratio_milli = 1000`，**WHEN** 卖 1 份新鲜白菜，**THEN** 单价为 7 文，不是 11 文。
- **GIVEN** 赶集日，**WHEN** 卖 1 捆山货，**THEN** 收入 18 文，且任一作物的 `ratio_milli` 不变。
- **GIVEN** 新鲜白菜基础价 7、未压价，**WHEN** 改卖变蔫白菜 1 份，**THEN** 实付 4 文，且 `ratio_milli` 变为 920。
- **GIVEN** 米缸有白菜、背篓没有，**WHEN** 在菜市场打开面板，**THEN** 列表里没有这批米缸白菜。
- **GIVEN** 拟卖 0 份或该行已空，**WHEN** 确认卖出，**THEN** 金钱与 `ratio_milli` 都不变。

## Open Questions

无未决问题。2026-12-17 已确认：易蔫菜从米缸拨回背篓立即变蔫，本系统按背篓里该行的当前状态计价。回涨固定在过夜第 5 步，7 步顺序已是最终契约。
