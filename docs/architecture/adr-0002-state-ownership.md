# ADR-0002: 玩法状态归各模块，不设 GameState 单例

## Status

Accepted

## Date

2026-12-17

## Last Verified

2026-12-17

## Decision Makers

主人（授权按轻量补执行）、助理9527（推荐沿用现有类、不新增 Autoload）、本轮按已批准 GDD 记录

## Summary

可变玩法数字继续放在各自的 `RefCounted` 里，由 `Main` 持有引用。不增加 Autoload `GameState`。配置在启动校验后只读。安居、金钱、房屋和结局标志只由 `Household` 写入。

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Core |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH |
| **References Consulted** | `VERSION.md`、`breaking-changes.md`、`deprecated-apis.md`、`current-best-practices.md`、`modules/physics.md`。无 core / scripting 模块文档 |
| **Post-Cutoff APIs Used** | None |
| **Verification Required** | Autoload 生命周期、`FileAccess.get_file_as_string`、`JSON.parse_string`：未核验 |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | None |
| **Enables** | ADR-0001, ADR-0003, ADR-0005 |
| **Blocks** | None（现有 story 未引用本 ADR） |
| **Ordering Note** | 其他 ADR 的写入者都先以本决策为准 |

## Context

### Problem Statement

地块、背篓、米缸、价格、体力和安居会被多个系统读。若合成一个全局 `GameState`，每个系统都会直接改同一袋字段，GDD 里拆开的依赖又粘回去。若每个地图节点各存一份，切图时要么丢数，要么两份不一致。

### Current State

`GameConfig`、`DayBudget`、`RiceJar`、`MarketStall`、`CropType` 已经是 `RefCounted`。`FarmWorld` 仍同时拥有地块、背篓数量、金钱、安居、天数和随机发生器。项目没有 Autoload。`project.godot` 的主场景是 `src/main/main.tscn`。

### Constraints

- 本版不存档。状态只活在一次进程里，`R` 重置。
- 镜头上的地图会换，玩法数字不能跟着场景销毁。
- 引擎镜头把「多个 Autoload 分存游戏状态」视为反模式。本决策连一个玩法 Autoload 都不加。

### Requirements

- 物品表必须能按 `kind` 校验，运行中不可改。
- 体力不足时必须整次拒绝，不能先扣体力再发现钱不够。
- 米缸与背篓必须分开。卖菜只减背篓。晚饭只减米缸。

## Decision

`Main` 在 `_ready` 里创建下列对象并一直持有。其他代码要改数字，就调用主人的方法，不写它的字段。

| 状态 | 主人 | 别人可以做的 |
|---|---|---|
| 物品表、体力消耗、房价、阈值 | `GameConfig` | 只读。`R` 不重新读盘 |
| 体力 | `DayBudget` | `try_spend` / `start_new_day` |
| 天数、晴雨、赶集、热销、RNG | `Calendar` | 读标志；推进只走 ADR-0001 |
| 15 块地 | `FarmField` | 播种、浇水、收获、步骤 2、雨天打湿 |
| 背篓份数与蔫 | `Basket` | 收、采、卖、拨、加工、步骤 4 |
| 米缸物品 | `RiceJar` | 拨入拨出、晚饭消耗。不写安居 |
| 金钱、人口、安居、房屋阶段、失败与结局 | `Household` | `add_money`、`try_upgrade`、`apply_dinner`、`check_ending` |
| 压价比率 | `MarketStall` | 逐份卖出与步骤 5。不持有金钱 |
| 加工品单价 | 写在该批次上，加工函数计算 | 之后市场按批次价成交，不加 `ratio_milli` |
| `daily_report` | `DayCycle` | HUD 只读 |
| `PanelMode` | `Main` | 见 ADR-0004 |

安居公式仍按米缸 GDD：吃饱 +4，每缺 1 份 −7，夹在 0 到 100。公式放在 `Household.apply_dinner`。修院 +15、盖楼 +20 也只在 `Household.try_upgrade` 里加。这是同一个写入者，不是两个系统各改一次字段。

物品加载：`GameConfig` 把 `data/config.json` 收成统一表后做失败即停的校验（`kind`、`tier`、`days`/`seed` 与种类匹配、`wilts`、`color`、唯一 `id`）。现行文件缺 `wilts` 和山货行时，只允许按 `crop-item-data.md` 基准表做一次性合并，规则写在 `docs/architecture/architecture.md`。未知作物缺少 `wilts` 不得猜。`process` 消耗和 `basket.capacity` 缺键则启动失败。

查询未知 `id` 返回空并在开发态 `assert`。

### Architecture Diagram

```
Main 持有引用
  GameConfig  DayBudget  Calendar  DayCycle
  FarmField   Basket     RiceJar   Household  MarketStall
地图子节点和 HUD 不复制这些字段
```

### Key Interfaces

```gdscript
DayBudget.try_spend(action: StringName) -> bool
Basket.free_slots() -> int
RiceJar.consume_dinner(need: int) -> Dictionary
Household.apply_dinner(closed_day: int, result: Dictionary) -> String
Household.add_money(amount: int) -> void
MarketStall.quote_sale(item_id: String, count: int, wilted: bool) -> Dictionary
```

### Implementation Guidelines

- 必须让每个上表字段只有一个写入类。
- 必须把新的玩法对象做成 `RefCounted`（或纯数据），禁止为了「好找」把它们注册成 Autoload。
- 必须在 `try_spend` 之前确认金钱、容量、原料都够；任一不够则体力、钱、物品、地块都不变。
- 必须保持配置在 `load_default` 成功之后不可写。
- 必须永不把金钱加在 `MarketStall` 里，必须永不让晚饭读取背篓。
- HUD 必须调用 `quote_sale` 显示作物一笔总价，禁止在 UI 里用单价乘份数代替逐份压价。

## Alternatives Considered

### Alternative 1: Autoload GameState

- **Description**: 一个 Autoload 节点保存天数、体力、背包、地块、金钱和面板，各地图场景去读它。
- **Pros**: `change_scene_to_file` 换根场景后数据还在。任何脚本都能 `GameState.money += n`。
- **Cons**: 写入者消失；和「不要用 Autoload 堆游戏状态」的引擎实践相反；面板和地块会缠在同一个全局对象上。
- **Rejection Reason**: 轻量补要守住已经拆开的 `DayBudget`、`RiceJar`、`MarketStall`。换场景不丢数据改由 ADR-0003 的持久根解决，不靠单例。

### Alternative 2: 各地图节点自治

- **Description**: 农田场景保存地块，市场场景保存价格，玩家节点保存背包。
- **Pros**: 和场景树看起来一致。
- **Cons**: 换子场景会丢掉地块；价格和背包若分在两个场景，过夜第 5 步和第 4 步要跨场景找节点。
- **Rejection Reason**: 地块和价格活过切图，不能放在会被卸掉的地图节点上。

## Consequences

### Positive

- 读代码时能从类名知道谁能改安居、谁能改价格。
- 无头测试可以 new 这些对象，不必启动场景树。

### Negative

- `Main._ready` 要负责组装。漏传一个引用会在第一次过夜才暴露。
- `FarmWorld` 的字段要迁走，短期内会有一层转发。

### Neutral

- 米缸 GDD 的安居公式留在家庭模块的方法里，米缸类只剩库存。数值规则不变。

## Risks

- 组装期有人把 `Household.money` 设成公有并在 UI 里 `+=`。缓解：金钱只通过 `add_money` 和 `try_upgrade` 变化；代码评审看赋值点。
- JSON 解析 API 未核验，校验写错会把合法配置拒掉。缓解：用现行 `config.json` 加一条山货合并做启动样例，失败信息带上 `id` 和字段名。

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|---|---|---|
| crop-item-data.md | TR-crop-item-data-001 统一 schema 与 kind | `GameConfig` 合并后按表校验 |
| crop-item-data.md | TR-crop-item-data-002 启动加载一次，运行中只读 | 一份配置，`R` 不读盘 |
| crop-item-data.md | TR-crop-item-data-003 失败即停，未知 id 不回退 | `load_default` 中止；查询断言 |
| stamina-day-cycle.md | TR-stamina-day-cycle-001 先校验再扣体力 | `try_spend` 是唯一体力写入点之一，且在其他扣减之前 |
| farming-soil.md | TR-farming-soil-001 15 块地的字段归农耕 | `FarmField` 拥有地块数组 |
| farming-soil.md | TR-farming-soil-003 播种浇水收获的原子拒绝 | 前置条件失败则不调用 `try_spend` |
| basket-inventory.md | TR-basket-inventory-001 背篓与米缸分开，有容量 | `Basket` 与 `RiceJar` 两个对象 |
| market-pricing.md | TR-market-pricing-001 逐份压价，下限 400 | 比率只在 `MarketStall` |
| market-pricing.md | TR-market-pricing-003 只卖背篓 | 卖出接口不接收米缸 |
| food-processing.md | TR-food-processing-001 单价在产出时写死 | 批次上的价格，不进压价表 |
| homestead-progression.md | TR-homestead-progression-001 升级改人口与安居 | 只在 `Household.try_upgrade` |
| hud-feedback.md | TR-hud-feedback-001 只显示，作物总价走市场函数 | HUD 无自己的价格公式 |

## Performance Implications

- **CPU**: 对象数量是个位数，无每帧查找。
- **Memory**: 15 块地加背包堆叠，远低于 512 MB。
- **Load Time**: 启动读一次 JSON。API 未核验，不承诺解析耗时。
- **Network**: 无。

## Migration Plan

从 `FarmWorld` 抽出 `FarmField`、`Basket`、`Calendar`、`Household`。`Main` 创建它们并把现在对 `_world` 的调用改到对应对象。过渡期 `FarmWorld` 可以转发，转发方法不得再写已经迁走的字段。

**Rollback plan**: 转发层可以留着。不要改成 Autoload 作为回退。

## Validation Criteria

- 全仓库对 `welfare`、`money`、`ratio_milli`、`stamina` 的赋值只出现在主人类里。
- 背篓有粮、米缸为空时过夜，晚饭按缺粮结算。
- 重复 `id`、非法 `kind`、作物 `days < 1` 时进程在进入主场景逻辑前失败。
- 项目 Autoload 列表里没有玩法单例。

## Related

- ADR-0001 使用这些主人，不另存一份过夜用的影子状态。
- ADR-0003 依赖「状态不在地图节点上」。
- ADR-0005 把 RNG 放进 `Calendar`。
- `design/gdd/crop-item-data.md`、`design/gdd/rice-jar-wellbeing.md`。
