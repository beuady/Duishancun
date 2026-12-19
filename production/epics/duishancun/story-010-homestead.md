# Story 010: 家园升级与胜负：攒钱盖房、安居乐业或一家散伙

> **Epic**: 堆山村
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/game-brief.md`

**Requirement**: `Systems Index 11`（家园升级与胜负，见 `design/gdd/systems-index.md`；对应 brief 的 Goal & fail state，非 Features 条目）

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**:
- N/A (minimal — no control manifest)

---

## Acceptance Criteria

*From `design/game-brief.md`（Goal & fail state）与 `story-002` 的安居乐业条件：*

- [x] 升级顺序固定：老瓦房（起始）→ 修院（200 文，大娃成婚）→ 两层红砖楼（500 文，二娃成婚）。价格与成婚条件集中在一处可调（data-driven）。
- [x] 修房入口沿用 story-002 的院内 U 键；钱不够时给出还差多少文的提示，且不扣钱。
- [x] 达成「安居乐业」：两层红砖楼已建成，且安居 ≥ 80。两项同时满足时结局触发（与 story-002 AC 一致）。
- [x] 安居降到 0：出现「一家挨饿散伙」，本局结束，可按 R 重开（沿用 story-002 的 R 重开）。
- [x] 结局或失败后停止结算并显示结局文案，除重开外不再接受操作。
- [x] 胜负判定放在过夜结算的最后一步，与 story-001 的「里程碑检查」顺序一致。

---

## Implementation Notes

*无 ADR；要点是让玩家在结局前就知道离目标还差什么：*

- 修房或盖楼的提示写清楚差多少文、或差多少安居，不要只显示「不够」。
- 结局判定读取 `story-002` 的安居值与 `story-001` 的过夜结算结果，不另起一套计数。
- 升级价格与成婚门槛放在 `data/config.json`，便于后续调参。

---

## Out of Scope

*由相邻 story 处理，不要在这里实现：*

- Story 002：米缸、口粮与安居值的增减（本 story 只读取安居值）
- Story 004：卖菜收入的计算（本 story 只读取现金）
- Story 007–009：底图与红砖楼的最终美术替换

---

## Files

*实际新增与改动的文件：*

- `src/home/homestead.gd`（新增：三档房屋升级、差额/安居差距提示与步骤 7 胜负判定规则）
- `src/config/game_config.gd`（补充 `house` 配置项校验断言）
- `src/world/farm_world.gd`（接入 `Homestead`，移除升级时提前触发结局，补齐结局后全动作锁定）
- `src/main/main.gd`（院内房屋状态行接入 `yard_house_line()`、三档地图标签与颜色、结局面板不叠加短消息）
- `data/config.json`（只读复用已有 `house.*` / `welfare.*` / `start.*` 配置，未改动）

（`qa.level: minimal` — 不写测试文件）

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `qa.level: minimal` — 实机 1280×720 窗口验证 + 截图 + 哈希戳。

**Status**: [x] Verified (`production/qa/evidence/story-010-homestead/evidence.md`, `stamp.txt`, 6 张截图)

---

## Dependencies

- Depends on: `production/epics/duishancun/story-001-day-budget.md`, `production/epics/duishancun/story-002-rice-jar.md`, `production/epics/duishancun/story-004-price-board.md`
- Unlocks: None
