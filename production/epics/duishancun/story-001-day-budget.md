# Story 001: 一天有预算：体力 12 与只在家过夜

> **Epic**: 堆山村
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/game-brief.md`

**Requirement**: `Brief MVP feature 1`（一天有预算：体力 12 是当天全部家当，T 只在自家过夜）

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**:
- N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From `design/game-brief.md`（Goal & fail state 与本条 Features 项）：*

- [ ] 每天开始时体力为 12；播种 -1、浇单块 -1、挑井水浇全田 -2、上山 -3，各按既有值扣体力。
- [ ] 体力不足以支付某次动作时，动作被拒绝并给出提示，且不扣钱、不扣物品、不扣体力。
- [ ] 按 T 只有在自家院内（`HOUSE_ZONE`）才过夜；在田间、堆山、集市按 T 只给出提示，天数不推进、体力不恢复。
- [ ] 过一次夜：天数 +1、体力回满 12、作物按「已浇水 +2 / 未浇水 +1」生长、家庭口粮结算照常执行。
- [ ] 一天 12 体力不足以同时完成「种满 15 块地 + 来回走一趟大平镇卖菜 + 上山一次」——当天总需求高于预算。
- [ ] 家到大平镇菜市场没有传送；来回走要花实际移动时间，玩家能判断「这一趟值不值得跑」。
- [ ] 体力上限、各动作消耗、每日回满值不写死在逻辑里，集中在一处可调（data-driven）。

---

## Implementation Notes

*无 ADR；以下是让 AC 可测的初始数值，作为调参起点，不是设计定论：*

- 预算 12 对 15 块地：单块种子要 1 体力，全种满就 15 点 —— 所以「种满」本身就是做不到的，这正是 A 方向要的取舍。
- T 的判定放在 `interact` 的同类判定旁（`HOUSE_ZONE.has_point(player_pos)`），不要另起一套坐标。
- 拒绝动作时给具体原因（「体力不够，回家按 T 过夜」），不要静默失败。
- 过夜的结算顺序固定：生长 → 吃饭 → 心情 → 天气/赶集 → 里程碑检查。

---

## Out of Scope

*由相邻 story 处理，不要在这里实现：*

- Story 002：米缸与背篓分开、卖菜挑选、晚饭扣口粮与失败条件
- Story 003：背篓上限与作物变蔫
- Story 004：市场压价与回涨
- Story 005：地力与连作减产
- Story 006：腌菜/干菜加工

---

## Files

- `src/main/main.tscn`
- `src/main/main.gd`
- `src/day/day_budget.gd`
- `src/world/farm_world.gd`
- `src/world/crop_type.gd`
- `src/config/game_config.gd`
- `data/config.json`
- `data/config-notes.md`
- `project.godot`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `qa.level: minimal` — 测试豁免（advisory）。日后补测时按 `/test-setup` 的 gdUnit4 结构放进 `tests/unit/day/`。

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/duishancun/story-002-rice-jar.md`, `production/epics/duishancun/story-005-soil.md`, `production/epics/duishancun/story-006-preserves.md`

---

## Completion Notes

**Completed**: 2026-12-14
**Criteria**: 7/7 passing (0 deferred)
**Deviations**: 2 advisory — `day_budget.gd:27` 的 `_init(maximum)` 参数名可能与 `maximum()` 方法遮蔽（headless 日志未出现该警告）；Godot 4.7 起 CanvasItem 线条不再抗锯齿，雨丝与描边可能偏细。1 out of scope — `src/**/*.gd.uid` 为 Godot 生成物，未列入 Files。
**Test Evidence**: waived at qa.level minimal
**Reviewed by**: self, no independent review

## Calls beyond the design

- 玩家出生点 `[250, 440]`，仍在自家院内并避开老瓦房题字（`data/config.json`）· kept 2026-12-14
- 开场提示行/消息行基线 156/130、字号 15/16（`src/main/main.gd`）· kept 2026-12-14
- 「第 2 天起才可能下雨」编码为数据 `rain_from_day: 2`（`data/config.json`）· kept 2026-12-14
- 配置文件的键名与嵌套结构 `day`/`start`/`welfare`/`house`/`food`/`weather`/`market`/`player`/`world`（`data/config.json`）· kept 2026-12-14
- 赶集日热销作物用独立 `RandomNumberGenerator` 随机流抽取（`farm_world.gd: _roll_day_conditions`）· kept 2026-12-14
- 晚饭按作物索引顺序消耗，山货每份抵 2 口粮（`farm_world.gd: _settle_food`）· kept 2026-12-14
- 全部提示/拒绝/结算文案，消息停留 3.5 秒（`main.gd` / `farm_world.gd`）· kept 2026-12-14
- 1280×720 内容缩放用代码 `content_scale_*`，未改 `project.godot` 显示段（`main.gd: _ready`）· kept 2026-12-14
- 保留原型的 `R` 重开（brief 的 Features 未列）（`main.gd`）· kept 2026-12-14
- 同格多区域优先级：集市 > 堆山 > 自家 > 水井 > 最近田块（`farm_world.gd: interact`）· kept 2026-12-14
