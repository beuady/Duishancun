# ADR-0001: 过夜结算由单一调度函数按序调用

## Status

Accepted

## Date

2026-12-17

## Last Verified

2026-12-17

## Decision Makers

主人（授权按轻量补执行）、助理9527（推荐单一调度、有序钩子）、本轮按已批准 GDD 记录

## Summary

过夜必须按体力 GDD 的 7 步执行，并且步骤 3 失败时停掉后面四步。调度权放在 `DayCycle.settle_overnight()` 一个函数里，由它按序调用各模块的步骤方法。不使用 Godot 信号来决定顺序，因为 core 模块文档缺失，信号调用次序未核验。

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Core |
| **Layer** | Core |
| **Knowledge Risk** | HIGH |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`、`breaking-changes.md`、`deprecated-apis.md`、`current-best-practices.md`。无 `modules/core.md`、`modules/scripting.md` |
| **Post-Cutoff APIs Used** | None |
| **Verification Required** | 信号连接顺序、同一帧内同步调用是否会让出主循环：未核验 |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0002, ADR-0005 |
| **Enables** | ADR-0004 |
| **Blocks** | None（现有 story 未引用本 ADR） |
| **Ordering Note** | 先有各模块的写入者（ADR-0002）和日程随机源（ADR-0005），再实现这 7 步 |

## Context

### Problem Statement

`stamina-day-cycle.md` 把过夜定成最终契约：翻天回满、生长与休耕、晚饭与安居、背篓变质、市场回涨、天气与赶集、胜负。步骤 3 若安居归零，步骤 4–7 必须停。systems-index 同时要求体力系统不要反向读取农耕、米缸、市场的内部数据。

### Current State

`FarmWorld._advance_day()` 已经是一个函数，但顺序与契约不一致：生长之后直接晚饭，然后掷天气，没有休耕、背篓变质和价格回涨，下雨时连成熟地也标湿，盖楼当时就会检查结局。

### Constraints

- 结算在一帧内同步做完，没有过场。
- 调度器只持有体力池的调用权和顺序，不持有地块、背包、价格的字段。
- 信号顺序没有模块文档，不能当成契约。

### Requirements

- 必须支持提前终止。
- 必须让 HUD 读到一份 `daily_report`。
- 必须与 `T` 只在自家院内生效的守卫共存。

## Decision

新增 `src/day/day_cycle.gd`（`RefCounted`）。玩家侧的入口仍用 GDD 的名字 `try_end_day(position)`：不在自家院内就拒绝并返回提示，不改天数。通过之后才调用 `settle_overnight()`。后者在一次调用里按下面的顺序执行，不 `await`，不发信号。

1. 记下 `closed_day`，`Calendar.advance_day()`，`DayBudget.start_new_day()`。
2. `FarmField.settle_growth()`：未熟地浇过 +2、未浇 +1，然后清 `watered`；空地且当晚不是刚收的，肥力 +1（上限 3）并记下歇过；最后把 `harvested_today` 清掉。
3. `RiceJar.consume_dinner` 再 `Household.apply_dinner`。安居 `≤ 0` 时置 `is_game_over`，拼失败战报并 return。
4. `Basket.advance_spoilage()`。米缸和加工品不变蔫。
5. `MarketStall.recover_prices()`：每种作物 `ratio_milli` 加 200，上限 1000，卖出计数归零。
6. `Calendar.roll_new_day()`（ADR-0005），若下雨再 `FarmField.apply_rain()`，只打湿未成熟的已种地。
7. 拼 `daily_report`。`Household.check_ending()`：红砖楼且安居 `≥ 80` 才置 `ending_shown`。

函数入口若发现自己已在结算中，立即返回，避免重入。`YARD` 开着时按 `T`：输入层先关面板，再调用本函数。

### Architecture Diagram

```
T（院内） → DayCycle.settle_overnight
  1 Calendar.advance + DayBudget.start_new_day
  2 FarmField.settle_growth
  3 RiceJar.consume_dinner → Household.apply_dinner
       └─ 失败则 return
  4 Basket.advance_spoilage
  5 MarketStall.recover_prices
  6 Calendar.roll_new_day → 雨则 FarmField.apply_rain
  7 Household.check_ending + daily_report
```

### Key Interfaces

```gdscript
func try_end_day(position: Vector2) -> String  # 地点守卫，通过后才结算
func settle_overnight() -> String
func settle_growth() -> int
func apply_dinner(closed_day: int, result: Dictionary) -> String
func advance_spoilage() -> void
func recover_prices() -> void
func roll_new_day() -> DayRoll
func apply_rain() -> void
func check_ending() -> void
```

步骤 3 的失败用 `Household.is_game_over` 表达。调度器读这个标志决定要不要 return，不读米缸库存。

### Implementation Guidelines

- 必须把 7 步按上表写在 `settle_overnight` 里，顺序不得由各模块自己的 `_process` 触发。
- 必须在步骤 3 失败后跳过步骤 4–7，失败之夜不掷新天气、不回涨价格、不判胜利。
- 必须在改地块、扣粮、变蔫、改价格之前完成对应步骤的前置条件；本函数不直接改那些字段。
- 必须在一帧内返回。禁止 `await` 过夜动画。
- 必须永不把 `overnight_settled` 做成 `signal` 再靠 `connect` 的先后保证顺序。
- 盖楼的 `upgrade` 必须永不调用 `check_ending`。胜利只在步骤 7。

## Alternatives Considered

### Alternative 1: 无序信号订阅

- **Description**: 体力系统发出 `overnight_settled`，农耕、米缸、背篓、市场、家园各自 `connect`。
- **Pros**: 和 systems-index 里「订阅」一词表面一致，模块之间没有函数引用。
- **Cons**: 连接顺序没有 core 文档；后连接的系统可以插队；步骤 3 要取消尚未调用的订阅者，得再发明一套中止协议。
- **Rejection Reason**: 7 步顺序和提前终止是契约。在信号次序未核验时，不能把顺序交给 `connect`。

### Alternative 2: 保持 FarmWorld 一个函数里写完全部字段

- **Description**: 继续在 `_advance_day` 里直接改地块、米缸、价格和安居。
- **Pros**: 和今天的代码一样少文件。
- **Cons**: 调度器读得到每个系统的内部，循环依赖会回到一个类里。现行顺序已经和 GDD 分叉。
- **Rejection Reason**: GDD 要求调度器不反向读取内部细节。字段主人按 ADR-0002 拆开，这个函数只负责叫人。

## Consequences

### Positive

- 顺序和提前终止可以在一个函数里对照 GDD 检查。
- 各系统仍只在自己的步骤里改自己的数。

### Negative

- `DayCycle` 要持有各模块的引用。加一步就要改这个函数，不能热插拔。
- 现有 `_advance_day` 必须迁走，调用点会从 `FarmWorld` 挪到 `Main`。

### Neutral

- systems-index 写的「订阅」在这里实现为启动时交到调度器手里的步骤方法，不是信号。

## Risks

- 有人以后为了 UI 动画把某一步改成 `await`，后面的步骤会拖出这一帧，玩家能在半结算状态按键。缓解：本 ADR 禁止 `await`；输入层在调用期间保持结算锁。
- 步骤 6 若由日程直接改 `plot.watered`，农耕不再是地块的主人。缓解：下雨只返回标志，打湿由 `FarmField.apply_rain` 做。

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|---|---|---|
| stamina-day-cycle.md | TR-stamina-day-cycle-002 只在院内过夜 | 入口由输入层守卫；本函数假定调用前已经通过地点检查 |
| stamina-day-cycle.md | TR-stamina-day-cycle-003 七步与步骤 3 后终止，单帧完成 | `settle_overnight` 的顺序与提前 return |
| farming-soil.md | TR-farming-soil-002 过夜步骤 2 的生长与休耕 | 第 2 步只调用 `settle_growth` |
| basket-inventory.md | TR-basket-inventory-002 步骤 4 变蔫 | 第 4 步只调用 `advance_spoilage` |
| rice-jar-wellbeing.md | TR-rice-jar-wellbeing-001 晚饭只吃米缸，归零则停 | 第 3 步吃米缸并在失败时 return |
| market-pricing.md | TR-market-pricing-002 回涨在新天气之前 | 第 5 步回涨，第 6 步才掷 |
| calendar-weather.md | TR-calendar-weather-001 只有过夜能推进天数 | 第 1 步是唯一 `advance_day` |
| calendar-weather.md | TR-calendar-weather-002 雨天只打湿未熟已种地 | 第 6 步 `apply_rain` |
| homestead-progression.md | TR-homestead-progression-001 胜利只在步骤 7 | `check_ending` 只出现在第 7 步 |

## Performance Implications

- **CPU**: 15 块地和 11 种价格，一次函数调用，相对 16.6 ms 帧预算可忽略。必须在当帧返回。
- **Memory**: 不分配按天增长的订阅者列表。
- **Load Time**: 无。
- **Network**: 无。

## Migration Plan

把 `FarmWorld._advance_day` 的调用改到 `DayCycle.settle_overnight`。生长、晚饭、掷天气、结局检查从 `FarmWorld` 挪到上表的主人。补上现行代码缺少的休耕、变质和回涨。`upgrade_house` 里对 `_check_ending` 的调用删掉。

**Rollback plan**: 调度函数可以暂时再写回 `FarmWorld`，只要 7 步顺序和提前 return 还在。不要回退成信号。

## Validation Criteria

- 院内按 `T` 后，天数 +1、体力回到上限，且战报顺序含生长、晚饭、变质、回涨、天气。
- 晚饭把安居扣到 0 时，价格比率不变，热销列表不重掷，不出现胜利。
- 田间、集市、山上按 `T` 不进入本函数。
- 头文件或测试里对 `settle_overnight` 的调用栈在返回前没有 `await`。

## Related

- ADR-0002 规定每一步改谁的字段。
- ADR-0005 规定第 6 步的随机源。
- ADR-0004 规定谁可以调用本函数。
- `design/gdd/stamina-day-cycle.md` 是顺序契约。`design/gdd/systems-index.md` 的循环依赖解法由「有序方法」落实。
