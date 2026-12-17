# 作物与物品数据表

> **Status**: Approved
> **Author**: user + agents
> **Last Updated**: 2026-12-17
> **Last Verified**: 2026-12-17
> **Implements Pillar**: 算对了，老瓦房才盖得成两层红砖楼（`design/game-brief.md` Pitch；无 `game-pillars.md`）

## Summary

作物与物品数据表是堆山村所有 11 种本土作物、山货与余粮加工品（腌菜/干菜）静态属性的唯一数据来源，统一提供生长天数、种子价、基础卖价、口粮值、保鲜变蔫标记与显示色。玩家不直接编辑此表，但每一次种地、拨米缸、去大平镇卖菜或腌菜的取舍都依赖这些统一数值。

> **Quick reference** — Layer: `Foundation` · Priority: `MVP` · Key deps: `None`
> （Category: Economy；Layer 与 Priority 来自 `design/gdd/systems-index.md`；本档为 `minimal` 可选 GDD；Godot `scripting` 模块参考缺失，引擎可行性未对照版本文档核验）

## Overview

作物与物品数据表是堆山村全部可种植、可食用、可出售物品（11 种本土作物、山货及余粮加工品）的唯一静态数据来源：每条记录声明物品类型（`kind`）、基础卖价（`price`）、口粮值（`food`）、品类标签（`tier`）、变蔫标记（`wilts`）与显示色（`color`），作物类额外声明生长天数（`days`）与种子价（`seed`）。玩家以被动方式接触本系统——通过选种栏、米缸面板与菜市场价牌读取这些数值并算账；没有统一的单一数据源，农耕、背篓、米缸与菜市场之间的取舍就无法对齐。

## Detailed Design

### Core Rules

1. **统一物品 Schema**：每条记录包含以下字段：
   - `id`（String，唯一标识，snake_case）
   - `name`（String，非空中文显示名）
   - `kind`（String，枚举：`crop` | `wild_goods` | `processed`）
   - `tier`（String，品类标签，必须属于已声明集合：`["速生", "口粮", "均衡", "主粮", "高价", "山货", "加工"]`）
   - `days`（int，生长天数：`kind == "crop"` 时必须 `≥ 1`；`wild_goods` 与 `processed` 固定为 `0` 且不可播种）
   - `seed`（int，种子价，文：`kind == "crop"` 时必须 `≥ 1`；`wild_goods` 与 `processed` 固定为 `0`）
   - `price`（int，基础卖价，文：所有类型必须 `≥ 1`）
   - `market_price`（int，可选，仅用于山货赶集日固定价，默认 `0` 表示按市场倍率计算；山货现行 `18` 文）
   - `food`（int，每份可抵晚饭口粮份数：所有类型必须 `≥ 1`）
   - `wilts`（bool，是否在背篓内隔天变蔫：红苔菜、蒜苗为 `true`，其余作物、山货与加工品均为 `false`）
   - `color`（String，合法 `#RRGGBB` 十六进制色值，供地块与 UI 标识使用）
2. **数据存储与迁移约定**：
   - 运行时只读，从 `data/config.json` 启动时一次性加载进 `GameConfig`；运行期间任何系统不得修改条目数值。
   - 现行 `data/config.json` 已在 `crops` 数组中定义 11 种作物，而山货散落在 `food.wild_goods_food`（2）、`market.wild_goods_price`（14）与 `market.wild_goods_market_price`（18）下，且尚未补写 `wilts` 字段。后续实现 Story 003 / 006 时应为 `crops` 补齐 `wilts` 并将山货与加工品统一收敛到本表（或由 `GameConfig` 启动时合并为统一只读查询接口）。
3. **标签无隐式规则**：`tier` 仅用于 HUD 选种与分组展示，不参与任何数值或变蔫计算；变蔫严格由 `wilts` 布尔字段控制。
4. **加工品默认生成规则（对齐 `story-006`）**：每种作物对应的腌菜/干菜条目可由数据表显式声明或按统一配方派生：`kind = "processed"`、`tier = "加工"`、`days = 0`、`seed = 0`、`wilts = false`、`food = 2`（默认）、`price = round(原料基础价 × 2 × 1.5)`（即原料 2 份的 1.5 倍，具体是否显式配置由 `food-processing.md` 最终细化）。
5. **启动严格校验（Fail-Fast）**：启动解析 `data/config.json` 时逐条校验：
   - `id` 全局唯一且非空；`name` 非空；
   - `kind` ∈ `{"crop", "wild_goods", "processed"}`；
   - `tier` ∈ `{"速生", "口粮", "均衡", "主粮", "高价", "山货", "加工"}`；
   - `wilts` 为布尔类型；`color` 为合法 `#RRGGBB`；
   - `price ≥ 1` 且 `food ≥ 1`；
   - 若 `kind == "crop"`，则 `days ≥ 1` 且 `seed ≥ 1`；否则 `days == 0` 且 `seed == 0`。
   - 任一条校验失败立即报错并中止启动，不允许静默跳过或回退默认值。
6. **基准物品数据表（与 `data/config.json` 及 `design/registry/entities.yaml` 同步）**：

| id | name | kind | tier | days | seed | price | food | wilts | color |
|---|---|---|---|---:|---:|---:|---:|:---:|---|
| `hong_taicai` | 红苔菜 | crop | 速生 | 2 | 2 | 5 | 1 | true | `#d14059` |
| `suanmiao` | 蒜苗 | crop | 速生 | 2 | 2 | 5 | 1 | true | `#73d173` |
| `baicai` | 白菜 | crop | 口粮 | 3 | 3 | 7 | 2 | false | `#ccf0b8` |
| `luobo` | 萝卜 | crop | 口粮 | 3 | 3 | 7 | 2 | false | `#f2e6e6` |
| `dabiandou` | 大扁豆 | crop | 均衡 | 4 | 4 | 11 | 2 | false | `#947542` |
| `xihulu` | 西葫芦 | crop | 均衡 | 4 | 4 | 11 | 2 | false | `#4db852` |
| `sijidou` | 四季豆 | crop | 均衡 | 4 | 5 | 13 | 2 | false | `#5cc770` |
| `piaogua` | 瓢瓜 | crop | 均衡 | 5 | 6 | 16 | 2 | false | `#9edb6b` |
| `caomi` | 糙米 | crop | 主粮 | 5 | 6 | 17 | 3 | false | `#e0c257` |
| `dasuan` | 大蒜 | crop | 高价 | 6 | 8 | 23 | 1 | false | `#f5f0d1` |
| `nangua` | 南瓜 | crop | 高价 | 6 | 9 | 26 | 3 | false | `#f58a24` |
| `wild_goods` | 山货 | wild_goods | 山货 | 0 | 0 | 14（赶集 18） | 2 | false | `#6b8e4e` |

### States and Transitions

无运行时状态机。数据表在游戏启动时加载并校验一次，随后全程处于不可变（Read-Only）状态；重开新局（`R` 键）复用已加载的只读配置实例，不重新读盘。

### Interactions with Other Systems

- **移动与互动（`movement-interaction.md`）**：按索引遍历 `kind == "crop"` 列表用于 `[ ]`/滚轮/数字键选种，读取 `name`、`tier`、`days`、`seed`、`price`、`food`。
- **农耕与地力（`farming-soil.md`）**：按 `id`/索引读取作物的 `days`、`seed`、`color`；禁止对 `kind != "crop"` 的物品执行播种。
- **背篓与库存变质（`basket-inventory.md`）**：按 `id` 读取 `name`、`wilts`、`food`、`price`，仅对 `wilts == true` 的背篓条目推进变蔫计时。
- **米缸与安居度（`rice-jar-wellbeing.md`）**：按 `id` 读取 `food`，按物品口粮值扣除晚饭需求。
- **市场与动态定价（`market-pricing.md`）**：按 `id` 读取 `price`（及山货 `market_price`）作为压价与赶集倍率的计算基数。
- **余粮加工（`food-processing.md`）**：读取原料作物的 `id`、`price`、`food`，并查询/注册对应 `kind == "processed"` 加工品条目。
- **HUD 与可读性反馈（`hud-feedback.md`）**：读取 `name`、`tier`、`price`、`food`、`color` 用于顶栏、底栏与面板绘制。

## Edge Cases

- **If** `data/config.json` 缺失或 JSON 格式损坏：启动时 `assert`/报错中止，明确输出配置文件路径与解析失败原因。
- **If** 两条物品记录具有相同的 `id`：启动校验失败并中止，错误信息包含重复的 `id`。
- **If** `kind == "crop"` 的记录缺少 `days` 或 `seed`，或其值 `≤ 0`：启动校验失败并中止，指出条目 `id` 与非法字段名。
- **If** `kind != "crop"`（山货或加工品）的记录填写了 `days > 0` 或 `seed > 0`：启动校验失败并中止，防止非种植品混入选种栏。
- **If** 任意条目的 `price ≤ 0`、`food ≤ 0`、`name` 为空、`tier` 不在已声明的 7 项集合内、`wilts` 非布尔或 `color` 非合法 `#RRGGBB`：启动校验失败并中止，指出条目 `id` 与字段名。
- **If** 下游系统用不存在的 `id` 查询数据表：返回明确错误/空结果并在开发态 `assert`，不返回伪造的默认作物。
- **If** 游戏运行期间外部修改了 `data/config.json`：运行中不热加载，当前局数值保持不变，直到重启游戏重新加载。
- **If** 玩家金钱不足以支付某作物的 `seed`：本表仅提供 `seed` 值，不做扣款或拦截，由农耕与地力（`farming-soil.md`）判断拒绝。

## Dependencies

**上游依赖**：无（Foundation 层根系统）。

**下游依赖方**（全部为单向只读查询，按 `id` 或作物索引访问）：
- `design/gdd/movement-interaction.md`（4 移动与互动）— 软依赖：选种列表显示与循环切换。
- `design/gdd/farming-soil.md`（6 农耕与地力）— 硬依赖：读取 `kind == "crop"` 的 `days`、`seed`、`color`。
- `design/gdd/basket-inventory.md`（7 背篓与库存变质）— 硬依赖：读取 `id`、`name`、`wilts`。
- `design/gdd/rice-jar-wellbeing.md`（8 米缸与安居度）— 硬依赖：读取 `food`。
- `design/gdd/market-pricing.md`（9 市场与动态定价）— 硬依赖：读取 `price`、`market_price`。
- `design/gdd/food-processing.md`（10 余粮加工）— 硬依赖：读取原料 `price`、`food` 及加工品属性。
- `design/gdd/hud-feedback.md`（12 HUD 与可读性反馈）— 软依赖：展示 `name`、`tier`、`price`、`food`、`color`。

## Visual/Audio Requirements

本系统为纯静态数据层，本身不直接产生动画或音效。每条物品携带 `#RRGGBB` 格式的 `color` 字段，在占位色块模式下由农田（`farming-soil.md`）与 HUD（`hud-feedback.md`）渲染；在像素底图模式下对应的精灵/图标映射留待后续美术替换阶段扩展。

## Game Feel

不适用。本系统属于 Foundation 层数据配置，不直接响应玩家操作。

## UI Requirements

本系统不拥有独立界面，仅为以下界面提供只读字段：
- 选种栏 / 顶栏 HUD（`hud-feedback.md`）：`name`、`tier`、`days`、`seed`、`price`、`food`
- 院内米缸面板（`rice-jar-wellbeing.md`）：`name`、`food`
- 大平镇卖菜面板（`market-pricing.md`）：`name`、`price`（作为当前价对照基准）
- 背篓列表（`basket-inventory.md`）：`name`、`wilts`

## Cross-References

| 本文位置 | 引用系统 | 引用规则 | 来源文档 |
|---|---|---|---|
| Core Rules #1/#6 | 背篓与库存变质（7） | `wilts == true` 的作物（红苔菜、蒜苗）隔天变蔫 | `design/gdd/basket-inventory.md` / `story-003` |
| Core Rules #1/#6 | 米缸与安居度（8） | 晚饭按 `food` 值结算，山货 `food = 2` | `design/gdd/rice-jar-wellbeing.md` / `story-002` |
| Core Rules #1/#6 | 市场与动态定价（9） | `price` 作为基础卖价，山货常规 14 文 / 赶集 18 文 | `design/gdd/market-pricing.md` / `story-004` |
| Core Rules #4 | 余粮加工（10） | 加工品不腐坏（`wilts=false`）、默认 `food=2`、1.5x 原料价 | `design/gdd/food-processing.md` / `story-006` |
| Core Rules #1/#6 | 农耕与地力（6） | 作物按 `days` 生长、按 `seed` 扣种子钱 | `design/gdd/farming-soil.md` / `story-001`, `story-005` |

## Acceptance Criteria

*Section D（Formulas）在 `minimal` 档不编写，验收条件覆盖全部 Core Rules 与 Edge Cases。*

- **GIVEN** `data/config.json` 包含全部 11 种作物与山货且字段合法，**WHEN** 游戏启动加载配置，**THEN** 加载成功，按任意已声明 `id` 查询均返回与基准表一致的只读记录，且选种列表仅返回 `kind == "crop"` 的 11 条。
- **GIVEN** 配置文件中存在两条相同 `id`（如重复 `baicai`），**WHEN** 游戏启动，**THEN** 启动中止并输出包含重复 `id` 的明确错误信息。
- **GIVEN** 一条 `kind == "crop"` 记录的 `days` 为 `0` 或 `seed` 为 `-1`，**WHEN** 游戏启动，**THEN** 启动中止并输出该条目 `id` 与非法字段名。
- **GIVEN** 一条 `kind == "wild_goods"` 或 `processed` 记录设置了 `days = 2`，**WHEN** 游戏启动，**THEN** 启动中止，拒绝非作物带种植天数入表。
- **GIVEN** 某条记录的 `tier` 不在 7 项已声明集合中，或 `wilts` 不是布尔值，或 `color` 不是合法 `#RRGGBB`，**WHEN** 游戏启动，**THEN** 启动中止并指出条目 `id` 与具体字段。
- **GIVEN** 游戏已启动运行，**WHEN** 在磁盘上修改 `data/config.json` 中 `baicai` 的 `price`，**THEN** 当前运行局查询到的 `baicai.price` 仍为原值 `7`；重启游戏后查询到修改后的新值。
- **GIVEN** 下游系统传入未注册的 `id`（如 `"unknown_crop"`），**WHEN** 调用查询接口，**THEN** 返回明确错误/空值（开发态触发 `assert`），不会回退到第 0 条作物。
- **GIVEN** 基准表已加载，**WHEN** 背篓与米缸分别读取 `hong_taicai` 与 `baicai`，**THEN** `hong_taicai.wilts == true` 且 `food == 1`，`baicai.wilts == false` 且 `food == 2`，与 `design/registry/entities.yaml` 完全一致。

## Open Questions

- **加工品条目存储方式**：腌菜/干菜是在 `data/config.json` 中逐一显式列出（每种作物对应一条 `processed` 记录）还是由规则按原料动态派生？Owner：余粮加工设计（`story-006`），目标在 `story-006` 开工前定稿。
- **后期高价作物性价比**：南瓜（`seed=9, days=6, price=26, food=3`）与糙米（`seed=6, days=5, price=17, food=3`）在引入压价（`story-004`）和连作减产（`story-005`）后的收益率是否拉开合理梯度？Owner：经济平衡测试，目标在 `story-004` / `story-005` 实现后验证。
