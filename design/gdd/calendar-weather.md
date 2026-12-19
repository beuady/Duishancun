# 日程与天气

> **Status**: Approved
> **Author**: user + agents
> **Last Updated**: 2026-12-19
> **Last Verified**: 2026-12-17
> **Implements Pillar**: 每天看天气与赶集日再决定怎么花这 12 点体力（`design/game-brief.md` Core loop；无 `game-pillars.md`）

## Summary

日程与天气系统维护游戏的天数推进、晴雨天气生成以及大平镇每 3 天一次的赶集日与热销作物抽选。玩家每天清晨通过顶栏和画面（斜雨丝、赶集横幅）读到当日条件：下雨省下浇水体力，赶集日则决定今天值不值得专门跑一趟大平镇卖菜。

> **Quick reference** — Layer: `Foundation` · Priority: `MVP` · Key deps: `None`
> （Category: Core；Layer 与 Priority 来自 `design/gdd/systems-index.md`；本档为 `minimal` 可选 GDD；Godot `core` 模块参考缺失，引擎可行性未对照版本文档核验）

## Overview

日程与天气系统负责记录当前天数（从第 1 天起）、在每个新一天生成当日天气（晴天或雨天）以及判定是否为大平镇赶集日并抽取热销作物。玩家被动接收这些每日环境变化，并据此调整当天的种地、挑水与卖菜计划；没有日程与天气节奏，每一天都会完全同质化，失去「等赶集日卖高价」和「趁雨天省体力多播种」的策略波动。

## Detailed Design

### Core Rules

1. **天数模型（无日内时钟）**：
   - 新局开局固定为 `day = start.day`（默认 `1`），由 `data/config.json` 配置。
   - 不设日内小时或分钟计时；只有过夜结算（`stamina-day-cycle.md`）会推进 `day += 1`。
   - 没有季节循环与总天数上限（季节属 `design/game-brief.md` Out of scope）。
2. **天气状态与生成规则**：
   - 仅两种离散状态：晴天（`is_rainy = false`）与雨天（`is_rainy = true`）。
   - **开局保护**：当 `day < weather.rain_from_day`（默认 `2`，即第 1 天）时，强制 `is_rainy = false`，保证第一天必晴，让玩家在第一分钟亲手体验浇水扣体力的规则。
   - **随机降雨**：当 `day >= weather.rain_from_day` 时，新一天掷独立随机数 `r ∈ [0, 1)`，若 `r < weather.rain_chance`（默认 `0.28`），则当日 `is_rainy = true`。
   - **雨天玩法效果**：
     - 新一天开始时，所有已播种且未成熟的田块自动置 `watered = true`（免浇水，省去单块 -1 或全田 -2 体力）；
     - 雨天当天新播下的作物，播种瞬间自动置 `watered = true`；
     - 雨天不产生病虫害、烂地或体力惩罚（天气灾害属 Out of scope）。
3. **赶集日周期与热销抽取**：
   - **周期判定**：当 `day % market.period_days == 0`（默认 `period_days = 3`，即第 3、6、9、12… 天）时，`is_market_day = true`；否则 `false`。
   - **热销抽取**：赶集日当天清空并重新无放回抽取 `min(market.hot_crop_count, crops.size())`（默认 `3`）种作物索引写入 `hot_crop_indices`，这些作物当日享受 `market.hot_multiplier`（默认 `1.6`）倍收购价（与市场压价叠加规则见 `market-pricing.md`）。
   - **非赶集日**：`hot_crop_indices` 为空数组。
   - **山货特例**：山货不进入 `hot_crop_indices` 抽选池，但在赶集日统一执行 `wild_goods_market_price`（18 文，平日 14 文）。
4. **独立随机流与参数外置**：
   - 天气和热销抽取使用独立的 `RandomNumberGenerator` 实例，不依赖全局随机状态。
   - 所有参数（`start.day`、`weather.rain_from_day`、`weather.rain_chance`、`market.period_days`、`market.hot_crop_count`、`market.hot_multiplier`）全部来自 `data/config.json`，不得硬编码。

### States and Transitions

| 状态组合 | 触发条件 | 持续时间 | 对玩法的直接影响 |
|---|---|---|---|
| `CLEAR_NORMAL` | `is_rainy == false` 且 `is_market_day == false` | 当日全天 | 正常浇水；常规市场价 |
| `RAIN_NORMAL` | `is_rainy == true` 且 `is_market_day == false` | 当日全天 | 全田与新播作物自动湿润；常规市场价 |
| `CLEAR_MARKET` | `is_rainy == false` 且 `is_market_day == true` | 当日全天 | 正常浇水；3 种热销作物 `1.6x`、山货 `18` 文 |
| `RAIN_MARKET` | `is_rainy == true` 且 `is_market_day == true` | 当日全天 | 雨天自动浇水与赶集日高价同时生效，互不互斥 |

状态仅在开局 `reset()` 与过夜结算 `_roll_day_conditions()` 两个节点跃迁，日内不可变。

### Interactions with Other Systems

- **体力与过夜结算（`stamina-day-cycle.md`）**：过夜流程推进 `day += 1` 后调用本系统刷新新一天的天气、赶集日与热销作物列表，并把文字摘要拼入 `daily_report`。
- **农耕与地力（`farming-soil.md`）**：读取 `is_rainy`——新一天雨天自动湿润全部未熟已种田块；雨天内执行 `plant_at()` 时新地块直接标记 `watered = true`。
- **市场与动态定价（`market-pricing.md`）**：读取 `is_market_day` 与 `hot_crop_indices`，对命中作物叠加 `hot_multiplier`（1.6x），对山货切换赶集价。
- **背篓与库存变质（`basket-inventory.md`）**：以 `day` 推进为保鲜计时刻度（每过一夜推进 1 天）。
- **HUD 与可读性反馈（`hud-feedback.md`）**：读取 `day`、`is_rainy`、`is_market_day`、`hot_crop_indices`，渲染顶栏状态、斜雨丝天空色与大平镇赶集热销名单。

## Edge Cases

- **If** `day == 1`（含重开新局 `R`）：无论 `rain_chance` 配得多高（即使为 `1.0`），只要 `rain_from_day == 2`，第 1 天必为晴天且 `is_market_day == false`。
- **If** `rain_chance` 配置为 `0.0` 或 `1.0`：`0.0` 时永不下雨，`1.0` 时自 `rain_from_day` 起天天降雨，系统不报错。
- **If** `market.hot_crop_count` 大于当前作物总数：抽取数量自动钳位至 `crops.size()`，且无放回抽选不产生重复索引或越界。
- **If** `market.period_days <= 0`：启动配置校验应拒绝该非法值，避免模零错误。
- **If** 雨天与赶集日落在同一天（例如第 3 天下雨）：两者完全叠加生效，既全田自动浇水又开启赶集热销，互不覆盖。
- **If** 雨天当天田里全部地块为空或均已成熟：雨天不报错，空田不标记湿润，已熟田块保持可收获状态。
- **If** 玩家按 `R` 重开新局：`day` 复位为 `start.day`（1），`is_rainy`、`is_market_day`、`hot_crop_indices` 全部重新初始化，不残留上一局状态。

## Dependencies

**上游依赖**：无（Foundation 层）。

**下游依赖方**：
- `design/gdd/stamina-day-cycle.md`（5 体力与过夜结算）— 硬依赖：过夜时推进 `day` 并触发当日条件刷新。
- `design/gdd/farming-soil.md`（6 农耕与地力）— 硬依赖：雨天自动浇水与新播种湿润状态。
- `design/gdd/basket-inventory.md`（7 背篓与库存变质）— 软依赖：按天推进保鲜周期。
- `design/gdd/rice-jar-wellbeing.md`（8 米缸与安居度）— 软依赖：晚饭结算报告引用当前天数。
- `design/gdd/market-pricing.md`（9 市场与动态定价）— 硬依赖：赶集日判定与热销作物列表。
- `design/gdd/hud-feedback.md`（12 HUD 与可读性反馈）— 硬依赖：展示天数、晴雨、赶集标签与热销作物。

## Visual/Audio Requirements

- **晴天 vs 雨天**：天空色从晴朗浅蓝切换为阴雨灰蓝，并绘制沿斜向下落的斜雨丝循环（参考 `main.gd` `_draw_rain()`，需注意 Godot 4.7 CanvasItem 线条无默认抗锯齿，保持清晰线宽）。雨丝分成远近两层；晴天仍不画。雨丝只画在顶栏下沿到底栏上沿之间。现行 `1280×720` 下可玩带是 `y = 54` 到 `y = 624`。下端到达 `y = 624` 后从 `y = 54` 接回。雨丝只从画面上方进入可玩区，不从左右侧面飞进来。向左走出左缘后，下次纵向接回时横向位置加画面宽度，从右上方再进入。右侧外预留的雨丝也只从画面上方进入，不从右缘中段滑入。农田家园、菜市场、堆山三张地图同一套雨。不改下雨概率、自动浇水、雨天播种即湿。细则见 `design/quick-specs/rain-anim-2026-12-19.md`。
- **赶集日视觉**：大平镇菜市场标题高亮为黄色并显示「【赶集！】」及当日 3 种热销作物名称。
- **音效**：雨天换到对应地图的雨天 BGM，并播一条三张地图共用的雨声循环 `amb_weather_rain_loop`。三张地图各有底噪。晴雨仍先看顶栏、天空色和雨丝；关掉声音后仍须能判断天气。赶集日不在菜市场曲上加市井节奏层。不改下雨概率、自动浇水、雨天播种即湿。细则见 `design/quick-specs/audio-bgm-2026-12-19.md`。

## Game Feel

- 下雨天给玩家带来明确的「今天省下浇水力气」的正反馈；赶集日每 3 天形成固定期待节奏，驱动玩家提前 1–2 天规划收获与留货。

## UI Requirements

- 顶栏常驻显示 `第N天(晴天/雨天｜赶集日！)`（`hud-feedback.md`）。
- 过夜结算 `daily_report` 明确播报当日晴雨（若下雨注明「全田自动浇水」）与赶集日热销作物名单。

## Cross-References

| 本文位置 | 引用系统 | 引用规则 | 来源文档 |
|---|---|---|---|
| Core Rules #2 | 农耕与地力（6） | 雨天全田自动湿润，生长按已浇水 `+2` 结算 | `design/gdd/farming-soil.md` / `story-001` |
| Core Rules #3 | 市场与动态定价（9） | 赶集日 `1.6x` 叠在压价后价格上，不取消压价 | `design/gdd/market-pricing.md` / `story-004` |
| Core Rules #1 | 体力与过夜结算（5） | 过夜结算中刷新天气与赶集条件 | `design/gdd/stamina-day-cycle.md` / `story-001` |
| Visual/Audio Requirements | HUD 与可读性反馈（12） | 雨天斜雨丝下落循环，晴天不画；雨声只陪伴，晴雨仍靠画面 | `design/gdd/hud-feedback.md` / `rain-anim-2026-12-19.md` / `audio-bgm-2026-12-19.md` |

## Acceptance Criteria

- **GIVEN** 游戏新开局或按 `R` 重开且 `start.day = 1`、`rain_from_day = 2`、`period_days = 3`，**WHEN** 第 1 天初始化完成，**THEN** `day == 1`、`is_rainy == false`、`is_market_day == false` 且 `hot_crop_indices` 为空。
- **GIVEN** 当前处于第 2 天夜晚，**WHEN** 玩家走近 `HouseDoor`、`RiceJar` 或 `PickleJar`（距该点 `≤ 18.0`）后按 `T` 过夜进入第 3 天，**THEN** `day == 3`、`is_market_day == true`，且 `hot_crop_indices` 包含恰好 3 个互不重复的有效作物索引。
- **GIVEN** 当前处于第 3 天夜晚，**WHEN** 过夜进入第 4 天，**THEN** `is_market_day == false` 且 `hot_crop_indices` 为空。
- **GIVEN** 新一天掷出 `is_rainy == true` 且田里有 3 块未熟已种作物、2 块空田、1 块已熟作物，**WHEN** 新一天开始，**THEN** 3 块未熟田块的 `watered` 均变为 `true`，空田保持未种且未湿润，已熟田块仍可直接收获。
- **GIVEN** 当日 `is_rainy == true`，**WHEN** 玩家在空田播下一份白菜，**THEN** 该地块立即为 `watered == true`，玩家无需再消耗浇水体力。
- **GIVEN** 当日同时满足 `day == 3` 且掷出 `is_rainy == true`，**WHEN** 检查系统状态，**THEN** `is_rainy == true` 与 `is_market_day == true` 同时成立，全田湿润与赶集热销价同时生效。
- **GIVEN** `data/config.json` 中 `weather.rain_chance`、`market.period_days`、`market.hot_multiplier` 被调整，**WHEN** 重启游戏，**THEN** 系统按新配置值运行，无硬编码残留。

## Open Questions

- 无阻塞项。长期（Full Vision）若引入季节系统，本系统需扩展季节状态机并调整作物生长与天气概率，当前按 Brief Out of scope 明确排除。
