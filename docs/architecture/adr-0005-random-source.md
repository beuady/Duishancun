# ADR-0005: 天气与热销共用日程上的一枚随机发生器

## Status

Accepted

## Date

2026-12-17

## Last Verified

2026-12-17

## Decision Makers

主人（授权按轻量补执行）、助理9527（推荐独立随机流、种子可注入、对局默认不锁死）、本轮按已批准 GDD 记录

## Summary

下雨和赶集热销只由 `Calendar` 上的一个 `RandomNumberGenerator` 抽取。市场系统不掷骰。对局默认在开局和 `R` 时 `randomize` 一次，所以每局不同。测试或配置可以传入非负种子，使同一局的雨和热销可复现。不使用全局 `randf`。

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Core |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH |
| **References Consulted** | `VERSION.md`、`breaking-changes.md`、`deprecated-apis.md`、`current-best-practices.md`。无 core / scripting 模块文档 |
| **Post-Cutoff APIs Used** | None |
| **Verification Required** | `RandomNumberGenerator` 的 `seed`、`randomize`、`randf`、`randi_range` 签名：未核验 |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0002 |
| **Enables** | ADR-0001 |
| **Blocks** | None（现有 story 未引用本 ADR） |
| **Ordering Note** | `Calendar` 这个主人来自 ADR-0002；过夜第 6 步来自 ADR-0001，实现第 6 步时要已经按本决策掷骰 |

## Context

### Problem Statement

`calendar-weather.md` 要求下雨和热销使用独立的 `RandomNumberGenerator`，不依赖全局随机状态，并且参数来自配置。它没有规定每局种子是否固定。固定种子会让每局的雨天和热销名单相同；完全不设种子则无头测试无法复现某一夜。

### Current State

`FarmWorld` 有一枚 `_rng`，在 `_init` 里 `randomize()`，`_roll_day_conditions` 先 `randf` 再无放回 `randi_range`。市场文件不自己抽热销，只读取传入的索引。发生器还挂在地块主人身上，和 ADR-0002 的拆分不一致。

### Constraints

- 第 1 天在 `rain_from_day` 之前强制晴天，赶集由 `day % period_days == 0` 决定，这两条不是随机的。
- 热销只从 `kind == crop` 里无放回抽取，山货不进池。
- 抽取发生在过夜回涨之后。玩家过夜后看到的热销，对应回涨后的价格。
- 随机 API 未核验，决策只规定谁持有发生器、何时播种、调用顺序，不发明未记载的参数。

### Requirements

- 同一夜里先决定雨，再抽热销，顺序固定，这样一枚种子能复现两者。
- 市场 GDD 写明本系统不抽签。

## Decision

`Calendar` 拥有唯一的 `RandomNumberGenerator`。全项目的下雨与热销只读这枚发生器。

- 新局和 `R`：若调用方传入 `seed >= 0`，用该种子初始化；若 `data/config.json` 有非负整数 `random.seed`，用配置；两者都没有则 `randomize()` 一次。默认配置文件不写 `random.seed`，所以玩家每局不同。
- `roll_new_day` 在第 1 天（以及任何 `day < rain_from_day`）不消耗随机数，直接晴天。赶集日判断不消耗随机数。
- 需要下雨判定时先取一个 `[0, 1)` 的数，小于 `rain_chance` 则下雨。
- 赶集日再无放回抽取 `min(hot_crop_count, 作物数)` 个作物索引。非赶集日热销列表为空。
- `MarketStall` 只读 `is_market_day` 和 `hot_crop_indices`。

测试构造 `Calendar` 时传入种子，不依赖墙钟。

### Architecture Diagram

```
新局 / R → Calendar 播种（配置种子、参数种子，或 randomize 一次）
过夜步骤 6 → roll_new_day
    雨：一次 randf（受 rain_from_day 保护）
    热销：仅赶集日，无放回
MarketStall 只读结果
```

### Key Interfaces

```gdscript
# seed < 0 表示「没有外部种子」，再看配置，再 randomize。
Calendar.reset(seed: int) -> void
Calendar.roll_new_day() -> DayRoll
```

### Implementation Guidelines

- 必须只在 `Calendar` 里创建这枚发生器。
- 必须永不调用全局 `randf` / `randi` 来决定雨或热销。
- 必须先抽雨、再抽热销。禁止市场在卖出时改热销名单。
- 必须让缺省的 `config.json` 不包含 `random.seed`，避免每局相同。
- 测试必须传入非负种子，禁止靠「多跑几次撞上雨天」作为唯一断言。
- 第 1 天必须仍是晴天且非赶集，即使种子和 `rain_chance` 怎么配。

## Alternatives Considered

### Alternative 1: 写死一个全局种子

- **Description**: 每次开局都 `seed(1)`，雨和热销在所有玩家那里同一序列。
- **Pros**: 最好复现，录像和测试天然稳定。
- **Cons**: 赶集热销不再是每局的变数，和「掷」的玩法相反。调 `rain_chance` 仍有效，但序列公开后可以背板。
- **Rejection Reason**: GDD 没有要求对局确定性。复现交给显式种子，不交给所有玩家。

### Alternative 2: 天气一枚发生器，热销另一枚

- **Description**: 两个 `RandomNumberGenerator`，各 `randomize`。
- **Pros**: 改热销抽取不会带动下雨序列。
- **Cons**: 要两份种子才复现一夜；GDD 写的是独立于全局状态，没有要求彼此再拆开。
- **Rejection Reason**: 一枚发生器、固定调用顺序，已经独立于全局 `randf`，测试也只记一个种子。

## Consequences

### Positive

- 无头测试可以用一个种子重放第 3 天的雨和三样热销。
- 市场文件保持纯函数式的读热销列表，和现行 `get_crop_price` 的参数方向一致。

### Negative

- 默认对局不能靠种子向别人复述「我那天为什么下雨」。这是玩法选择，不是缺陷。
- 谁若在抽热销之前多调用一次 `randf`，旧种子的序列就会变。调用点只能留在 `roll_new_day`。

### Neutral

- 现行 `_rng.randomize()` 的时机从 `FarmWorld._init` 挪到 `Calendar.reset`。

## Risks

- `randomize` / `seed` 的真实签名未核验，写错会在运行期才失败。缓解：实现时对照引擎文档或一次最小无头脚本，不在本 ADR 里写下未经模块文档确认的参数列表。
- 有人把 `random.seed` 写进默认配置并提交，所有试玩变成同一序列。缓解：默认 JSON 不包含该键；校验允许缺席。

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|---|---|---|
| calendar-weather.md | TR-calendar-weather-002 第 1 天不下雨，其后按 rain_chance | `roll_new_day` 的保护与一次 `randf` |
| calendar-weather.md | TR-calendar-weather-003 赶集日无放回抽作物，山货不进池 | 同一函数里的第二段抽取 |
| calendar-weather.md | TR-calendar-weather-004 独立发生器，不靠全局随机 | `Calendar` 独占一枚 `RandomNumberGenerator` |
| market-pricing.md | TR-market-pricing-002 市场不抽签，回涨之后才有新热销 | 抽取只在过夜第 6 步 |

## Performance Implications

- **CPU**: 每夜最多 1 次浮点抽取加 3 次整数抽取。
- **Memory**: 一个发生器对象。
- **Load Time**: 无。
- **Network**: 无。

## Migration Plan

把 `FarmWorld._rng` 移入 `Calendar`。`_roll_day_conditions` 改名为 `roll_new_day`，去掉其中对地块 `watered` 的写入（那一步归 `FarmField.apply_rain`，ADR-0001）。默认 `config.json` 不增加 `random.seed`。

**Rollback plan**: 发生器可以暂时留在旧类，但全项目仍只能有一处 `randomize`，市场仍不能自己抽。

## Validation Criteria

- 不传种子、不写配置时，两次新局的热销名单允许不同（允许小概率相同，测试用种子断言，不用这个当唯一证据）。
- 传入同一非负种子，两次从第 1 天过夜到第 3 天，下雨布尔和三个热销索引一致。
- `day == 1` 时不论种子，`is_rainy == false` 且热销为空。
- `MarketStall` 源文件里没有 `RandomNumberGenerator`。

## Related

- ADR-0002 把日程状态交给 `Calendar`。
- ADR-0001 在第 6 步调用 `roll_new_day`。
- `design/gdd/calendar-weather.md`、`design/gdd/market-pricing.md`。
