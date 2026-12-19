# Systems Index: 堆山村

> **Status**: Draft
> **Created**: 2026-12-17
> **Last Updated**: 2026-12-19
> **Source Concept**: design/game-brief.md（workflow: minimal）

---

## Overview

堆山村是一款 2D 田园经营游戏，核心是「一天只有这么多力气」的取舍：种什么、留几份口粮给一家四口、卖哪筐菜，都由玩家决定。机制范围覆盖六个方面：

- **时间与空间**：日程天气（第 3 天起赶集日）、世界地图（农田家园、大平镇菜市场、山上）、移动与互动（WASD + E 键上下文操作）。
- **体力与过夜**：体力 12 是每日全部预算，T 键只能在自家过夜。过夜的最终顺序是：翻天回满 → 生长/休耕 → 晚饭/安居 → 变质 → 回涨 → 天气/赶集 → 胜负。这是全作的瓶颈系统。
- **农耕与库存**：11 种作物的种植、浇水、收获，连作减产与轮作恢复；背篓有容量上限，速生菜隔天变质；米缸与背篓分开，由玩家分配口粮与卖出的菜。
- **经济与加工**：大平镇菜市场同一作物卖多会压价、隔天回涨；余粮加工成不易腐烂的腌菜、干菜。
- **目标与反馈**：攒钱依次升级老瓦房 → 修院（200 文，大娃成婚）→ 两层红砖楼（500 文，二娃成婚）；盖成两层红砖楼且安居 ≥ 80 时达成安居乐业；安居归零则失败重开。HUD 需让压价、米缸、地力状态清晰可见。

全部 12 个系统都属于 MVP。设计时应优先保证 Foundation 与 Core 层的取舍成立（米缸、背篓、过夜结算），再叠加市场、地力与加工等深度。音效与背景音乐是 Presentation / Polish 层的小系统，不计入这 12 个 MVP：只播声音，不改体力、价格、天气概率、过夜步骤或胜负条件。

---

## Systems Enumeration

| # | System Name | Category | Priority | Status | Design Doc | Depends On |
|---|-------------|----------|----------|--------|------------|------------|
| 1 | 作物与物品数据表 (inferred) | Economy | MVP | Approved | design/gdd/crop-item-data.md | — |
| 2 | 世界地图与场景切换 (inferred) | Core | MVP | Approved | design/gdd/world-map.md | — |
| 3 | 日程与天气 (inferred) | Core | MVP | Approved | design/gdd/calendar-weather.md | — |
| 4 | 移动与互动 | Core | MVP | Approved | design/gdd/movement-interaction.md | 1, 2, 5 |
| 5 | 体力与过夜结算 | Core | MVP | Approved | design/gdd/stamina-day-cycle.md | 3 |
| 6 | 农耕与地力 | Gameplay | MVP | Approved | design/gdd/farming-soil.md | 4, 1, 2, 3, 5 |
| 7 | 背篓与库存变质 | Economy | MVP | Approved | design/gdd/basket-inventory.md | 1, 3 |
| 8 | 米缸与安居度 | Economy | MVP | Approved | design/gdd/rice-jar-wellbeing.md | 7, 5, 3, 1 |
| 9 | 市场与动态定价 | Economy | MVP | Approved | design/gdd/market-pricing.md | 7, 4, 2, 3, 1 |
| 10 | 余粮加工 | Economy | MVP | Approved | design/gdd/food-processing.md | 7, 4, 5, 1 |
| 11 | 家园升级与胜负 | Progression | MVP | Approved | design/gdd/homestead-progression.md | 8, 9 |
| 12 | HUD 与可读性反馈 (inferred) | UI | MVP | Approved | design/gdd/hud-feedback.md | 3, 5, 6, 7, 8, 9 |
| 13 | 音效与背景音乐 | Polish | 本版小系统 | Approved | design/quick-specs/audio-bgm-2026-12-19.md | 2, 3, 4, 5, 12 |

---

> **说明**：本项目为 `minimal` 档位，GDD 不是必需产物，`design/game-brief.md` 是设计记录。
> 系统的实际推进进度（Story 状态、执行顺序）以 `production/epics/duishancun/EPIC.md` 为准。
> 3 日程天气与 12 HUD 没有独立 story：3 的过夜与天气结算并入 001、赶集日并入 004；12 HUD 作为 EPIC Build order 第 4 步的跨 story 收尾。

## Categories

| Category | Description | Systems in this game |
|----------|-------------|----------------------|
| **Core** | Foundation systems everything depends on | 2 世界地图、3 日程天气、4 移动互动、5 体力过夜 |
| **Gameplay** | The systems that make the game fun | 6 农耕地力 |
| **Economy** | Resource creation and consumption | 1 作物数据、7 背篓库存、8 米缸安居、9 市场定价、10 余粮加工 |
| **Progression** | How the player grows over time | 11 家园升级与胜负 |
| **UI** | Player-facing information displays | 12 HUD 与反馈 |
| **Polish** | Companion presentation that does not change rules | 13 音效与背景音乐 |

---

## Priority Tiers

| Tier | Definition | Target Milestone | Design Urgency |
|------|------------|------------------|----------------|
| **MVP** | Required for the core loop to function. Without these, you can't test "is this fun?" | First playable prototype | Design FIRST |
| **Vertical Slice** | Required for one complete, polished area. Demonstrates the full experience. | Vertical slice / demo | Design SECOND |
| **Alpha** | All features present in rough form. Complete mechanical scope, placeholder content OK. | Alpha milestone | Design THIRD |
| **Full Vision** | Polish, edge cases, nice-to-haves, and content-complete features. | Beta / Release | Design as needed |

**MVP（12 项）**：上表第 1–12 项，加上 `design/game-brief.md` 的目标与失败条件、HUD。Features 列表另含音效和 BGM；音效是第 13 项本版小系统，不是这 12 项 MVP 之一。Vertical Slice、Alpha 为空。

**Full Vision（不纳入本索引）**：留种、季节、更多作物、天气病虫害、菜单、存档、美术、NPC 对话、成就、多人。这些在 Brief 的 Out of scope 中明确排除。音效与背景音乐本版要做，见上表第 13 项，不放在 Full Vision。

---

## Dependency Map

依赖方向为「A ← B 表示 A 依赖 B」。设计与开发从上往下进行。

### Foundation Layer (no dependencies)

1. 作物与物品数据表 — 农耕、背篓、市场、加工都读取同一份物品属性，抽成数据表避免数值散落。
2. 世界地图与场景切换 — 农田家园、大平镇菜市场、山上等区域的空间与可交互点位。
3. 日程与天气 — 推进天数、标记赶集日（第 3 天起，1.6x）、生成当日天气。

### Core Layer (depends on foundation)

1. 体力与过夜结算 — depends on: 3。过夜时发出「过夜」事件，由 6、7、8、9 订阅，本系统不反向读取它们。
2. 背篓与库存变质 — depends on: 1, 3
3. 移动与互动 — depends on: 1, 2, 5。作为输入层，其他系统通过注册 E 键动作接入。
4. 米缸与安居度 — depends on: 7, 5, 3, 1

### Feature Layer (depends on core)

1. 农耕与地力 — depends on: 4, 1, 2, 3, 5
2. 市场与动态定价 — depends on: 7, 4, 2, 3, 1
3. 余粮加工 — depends on: 7, 4, 5, 1
4. 家园升级与胜负 — depends on: 8, 9

### Presentation Layer (depends on features)

1. HUD 与可读性反馈 — depends on: 3, 5, 6, 7, 8, 9

### Polish Layer (depends on everything)

1. 音效与背景音乐 — depends on: 2, 3, 4, 5, 12。Presentation / Polish 层小系统。只播 6 条全新分地图晴雨 BGM、共用雨声、三张地图底噪和必做短音，不改玩法判定。关键玩法仍靠画面。

---

## Recommended Design Order

按依赖分层与优先级合并后的 GDD 编写顺序。同层无依赖的系统可以并行设计。

| Order | System | Priority | Layer | Agent(s) | Est. Effort |
|-------|--------|----------|-------|----------|-------------|
| 1 | 作物与物品数据表 | MVP | Foundation | game-designer | M |
| 2 | 世界地图与场景切换 | MVP | Foundation | level-designer | M |
| 3 | 日程与天气 | MVP | Foundation | game-designer | S |
| 4 | 体力与过夜结算 | MVP | Core | systems-designer | M |
| 5 | 背篓与库存变质 | MVP | Core | game-designer | M |
| 6 | 移动与互动 | MVP | Core | game-designer | S |
| 7 | 米缸与安居度 | MVP | Core | game-designer | M |
| 8 | 市场与动态定价 | MVP | Feature | systems-designer | L |
| 9 | 农耕与地力 | MVP | Feature | systems-designer | L |
| 10 | 余粮加工 | MVP | Feature | game-designer | M |
| 11 | 家园升级与胜负 | MVP | Feature | game-designer | S |
| 12 | HUD 与可读性反馈 | MVP | Presentation | ux-designer | M |
| 13 | 音效与背景音乐 | 本版小系统 | Polish | sound-designer | M |

Effort 估计：S = 1 次设计会话，M = 2–3 次，L = 4 次及以上。

---

## Circular Dependencies

- **体力与过夜结算 ↔ 农耕与地力 / 米缸与安居度 / 市场与动态定价 / 余粮加工**：过夜结算需要触发这些系统的结算，而这些系统又依赖体力池。
  - **解法**：5 只拥有体力池并发出「过夜」事件，6、7、8、9、11 订阅该事件，依赖方向保持单向。
  - **已确认契约（2026-12-17）**：顺序为翻天回满 → 生长与休耕（6）→ 晚饭与安居（8）→ 背篓变质（7）→ 市场回涨（9）→ 天气与赶集（3）→ 胜负检查（11）。这是最终顺序，不再回退到旧稿的「吃饭 → 变质 → 回涨 → 地力」。

---

## High-Risk Systems

| System | Risk Type | Risk Description | Mitigation |
|--------|-----------|-----------------|------------|
| 5 体力与过夜结算 | Design / Technical | 瓶颈系统，被 6 个系统依赖；结算顺序错误会导致玩家感知混乱 | 7 步顺序已于 2026-12-17 确认；实现时按该契约验证过夜流程 |
| 8 米缸与安居度 | Design | 拨粮操作过繁（例如每顿饭要点六下）会触发 Brief 的 Kill condition | 设计成组拨粮与一键凑够晚饭的快捷方式；原型测手感 |
| 9 市场与动态定价 | Design | 压价数值与回涨节奏决定「算计得有意思」还是「烦」 | 早期用无头脚本与试玩验证；保留赶集日 1.6x 作为爽点 |
| 6 农耕与地力 | Design | 连作减产的强度可能让玩家被迫频繁轮作，失去选择感 | 数值分段调参；用地力可视化降低理解成本 |

---

## Progress Tracker

| Metric | Count |
|--------|-------|
| Total systems identified | 13 |
| Design docs started | 12 |
| Design docs reviewed | 12 |
| Design docs approved | 12 |
| Audio short spec started | 1 |
| Audio short spec reviewed | 1 |
| Audio short spec approved | 1 |
| MVP systems designed | 12/12 |
| Vertical Slice systems designed | 0/0 |

Design docs 计数只含上表 12 份 GDD。第 13 项音效与背景音乐没有独立 GDD，设计记录是短规格 `design/quick-specs/audio-bgm-2026-12-19.md`，不计入 GDD 份数。

---

## Next Steps

- [x] 审阅并确认本系统清单
- [x] 12 个 MVP 系统的 GDD 均已写完并通过 solo / minimal 设计审查（2026-12-17）
- [ ] 按 `production/epics/duishancun/EPIC.md` 的顺序推进尚未实现的 story
- [x] 主人确认过夜 7 步为最终顺序（2026-12-17，见 `stamina-day-cycle.md`）
- [x] 主人确认加工品保持基础价 1.5 倍，赶集日不要求高于当日原料价（2026-12-17，见 `food-processing.md`）
- [ ] 验证高风险系统（5、8、9、6）的数值与手感，再进入后续阶段
