# Claude Code 游戏工作室 —— 完整工作流指南

> **如何借助 Agent 架构，从零走到游戏上线。**
>
> 本指南将带你走完游戏开发的每个阶段，所用系统包含 49 个 agent、75 个斜杠命令和 15 个自动化 hook。前提是你已安装 Claude Code，并在项目根目录下工作。
>
> 整条流水线共 7 个阶段。在 `rigor: standard` 和 `full` 下，每个阶段都有一道正式的关卡（`/gate-check`），必须通过才能继续推进。在 `rigor: minimal`（默认值）下，没有任何环节强制过关，详见[默认路径](#默认路径rigor-minimal)。权威的阶段顺序定义在 `.claude/docs/workflow-catalog.yaml` 中，由 `/next-step` 读取。

> **阅读约定：**命令、文件路径、agent 名称、代码块和 ASCII 流程图均保持英文原样，以便直接复制使用；其余正文已全部译为中文。

---

## 目录

1. [快速开始](#快速开始)
2. [默认路径：Rigor Minimal](#默认路径rigor-minimal)
3. [阶段 1：概念（Concept）](#阶段-1概念concept)
4. [阶段 2：系统设计（Systems Design）](#阶段-2系统设计systems-design)
5. [阶段 3：技术搭建（Technical Setup）](#阶段-3技术搭建technical-setup)
6. [阶段 4：预生产（Pre-Production）](#阶段-4预生产pre-production)
7. [阶段 5：生产（Production）](#阶段-5生产production)
8. [阶段 6：打磨（Polish）](#阶段-6打磨polish)
9. [阶段 7：发布（Release）](#阶段-7发布release)
10. [跨阶段共通议题](#跨阶段共通议题)
11. [附录 A：Agent 速查](#附录-aagent-速查)
12. [附录 B：斜杠命令速查](#附录-b斜杠命令速查)
13. [附录 C：常见工作流](#附录-c常见工作流)

---

## 快速开始

### 你需要准备什么

开始之前，请确认你已经具备：

- **Claude Code**：已安装并可正常使用
- **Git**：Windows 上用 Git Bash，Mac/Linux 用标准终端
- **jq**：可选但推荐——如果没装，hook 会退回到用 `grep`
- **Python 3**：必需——每个 skill 和 hook 都要通过它读取 `project.yaml`；没有它，所有设置都会静默回落到默认值

### 第 1 步：克隆并打开项目

```bash
git clone <repo-url> my-game
cd my-game
```

### 第 2 步：运行 /start

如果这是你的第一次会话：

```
/start
```

这个引导式入门流程会先问你现在处于什么状态，然后把你导向正确的阶段：

- **路径 A** —— 帮我做个游戏（能在浏览器里玩）：导向 `/prototype`，它会问几个简短问题，然后做出一个浏览器游戏
- **路径 B** —— 有个想法，或者还没有：导向 `/brainstorm`，如果你有想法，会把它作为种子
- **路径 C** —— 概念已清晰：导向 `/prototype` 立刻做出来（此时未设置引擎）、或 `/brainstorm` 把想法写下来、或直接进 `/setup-engine`
- **路径 D** —— 已有现成作品：未设置引擎且内容不超过一个概念时导向 `/setup-engine`；否则导向 `/project-stage-detect`，再走 `/adopt` 做存量项目迁移

### 第 3 步：确认 hook 正常工作

新开一个 Claude Code 会话。你应该能看到 `session-start.sh` hook 的输出：

```
=== Claude Code Game Studios -- Session Context ===
Branch: main
Recent commits:
  abc1234 Initial commit
===================================
```

看到这段输出，说明 hook 已经在工作。如果没有，请检查 `.claude/settings.json`，确认 hook 路径符合你的操作系统。

### 第 4 步：随时求助

任何时刻都可以运行：

```
/next-step
```

它会从 `project.yaml` 里的 `project.stage` 读取你当前所处的阶段（回落到 `production/stage.txt`）——在 `rigor: minimal` 下阶段永远不会推进，因此它改走 minimal 路线——再检查哪些产物已经存在，然后准确地告诉你下一步该做什么。它会区分「必须做的下一步」和「可选的机会」。

### 第 5 步：创建目录结构

目录会按需创建。系统预期的结构如下：

```
src/                  # Game source code (Godot; Unity: Assets/, Unreal: Source/<Module>/)
  core/               # Engine/framework code
  gameplay/           # Gameplay systems
  ai/                 # AI systems
  networking/         # Multiplayer code
  ui/                 # UI code
  tools/              # Dev tools
assets/               # Game assets
  art/                # Sprites, models, textures
  audio/              # Music, SFX
  vfx/                # Particle effects
  shaders/            # Shader files
  data/               # JSON config/balance data
design/               # Design documents
  gdd/                # Game design documents
  narrative/          # Story, lore, dialogue
  levels/             # Level design documents
  balance/            # Balance spreadsheets and data
  ux/                 # UX specifications
docs/                 # Technical documentation
  architecture/       # Architecture Decision Records
  api/                # API documentation
  postmortems/        # Post-mortems
tests/                # Test suites
prototypes/           # One-shot browser games and throwaway engine prototypes
production/           # Sprint plans, milestones, releases
  sprints/
  milestones/
  releases/
  epics/              # Epic and story files (from /create-epics + /create-stories)
  playtests/          # Playtest reports
  session-state/      # Ephemeral session state (gitignored)
  session-logs/       # Session audit trail (gitignored)
```

> **提示：**第一天你不需要建齐所有目录。走到需要某个目录的阶段时再建即可。真正重要的是：一旦创建就遵循这套结构，因为**规则系统**会根据文件路径套用相应的标准。`src/gameplay/` 下的代码应用玩法规则，`src/ai/` 下的代码应用 AI 规则，依此类推——Unity 和 Unreal 的 `Gameplay/`、`AI/` 目录中的 C#、C++ 代码同理。

---

## 默认路径：Rigor Minimal

主线路径从游戏开始，而不是从引擎开始：

1. `/prototype`（或者直接说「帮我做个游戏」）——回答几个简短问题后，产出一页纸的 `design/game-brief.md`，并基于它做出一个可玩的浏览器游戏；交付前会实际玩一遍并截图
2. 玩一玩，然后用大白话提改动（「跳跃再高一点」）。每处改动都会被校验，你可以接受或撤销
3. 让它长大：喜欢这个游戏时说「长起来」，`/prototype` 会把它变成项目根目录下的一个 Web 工程
4. 一次一个功能：用你自己的话描述下一个功能，`/prototype` 会实现它、检查改动范围，并询问是否作为一个 commit 保留。只有你主动要求、或处于 studio 模式时，才用故事流程（`/create-stories`，然后 `/dev-story` 与 `/story-done`）。`/next-step` 认识这条路线

`/setup-engine` 用于 Web 之外的引擎（Godot、Unity、Unreal），或者以后再用；一旦设定了引擎，`/prototype` 就会在该引擎里造一个用完即弃的原型。`/prototype --spike` 是对单个机制做快速验证。还没想好时，`/brainstorm` 能帮上忙。

`modes.rigor` 默认为 `minimal`（`/start` 会从你的描述中推断档位，并在保存前展示；`/project-settings` 可随时修改）。在 `minimal` 下，一页纸的 brief 取代了完整概念文档、系统拆解和各系统的 GDD。

这条路径上没有任何环节运行 `/gate-check`，所以 `project.stage` 会一直停在 Concept——这是预期行为。所有 skill 在任何档位下都能运行；rigor 改变的是「什么算必需」，而不是「什么被允许」。

代价是：没有 GDD 在设计问题进入代码之前拦住它。当游戏超出一页纸 brief 的承载能力时——多个相互影响的系统、由别人来实现的设计、一个团队、或一个固定的发行日期——用 `/project-settings` 提高 rigor。已有文件原地保留，`/next-step` 会告诉你在新档位下接下来还缺什么。

本指南余下部分描述的是 `standard`/`full` 流水线。

---

## 阶段 1：概念（Concept）

### 本阶段做什么

你从「没想法」或「模糊想法」，走到一份结构化的游戏概念文档，其中定义了设计支柱（pillars）和玩家旅程。这一步要搞清楚的是：你在做**什么**，以及**为什么**做。

### 阶段 1 流水线

```
/brainstorm  -->  game-concept.md  -->  /design-review  -->  /setup-engine
     |                                        |                    |
     v                                        v                    v
  10 concepts     Concept doc with       Validation          Engine pinned in
  MDA analysis    pillars, MDA,          of concept          project.yaml
  Player motiv.   core loop, USP         document
                                                                   |
                                                                   v
                                                             /prototype
                                                  (browser game, or a 1-day engine prototype)
                                                        PROCEED ↓     PIVOT → /brainstorm
                                                                   |
                                                                   v (PROCEED)
                                                             /map-systems
                                                                   |
                                                                   v
                                                            systems-index.md
                                                            (all systems, deps,
                                                             priority tiers)
```

### 第 1.1 步：用 /brainstorm 做头脑风暴

这是你的起点。运行 brainstorm skill：

```
/brainstorm
```

或者带上类型提示：

```
/brainstorm roguelike deckbuilder
```

**会发生什么：**brainstorm skill 会用专业工作室的手法，带你走完一个协作式的 6 阶段创意流程：

1. 询问你的兴趣、主题和约束条件
2. 生成 10 个概念种子，并附 MDA（机制、动态、美学）分析
3. 你挑出 2–3 个最喜欢的做深度分析
4. 进行玩家动机映射和目标受众定位
5. 你选出最终胜出的概念
6. 将其正式化为 `design/gdd/game-concept.md`

概念文档包含：

- 电梯陈述（一句话）
- 核心幻想（玩家想象自己在做什么）
- MDA 拆解
- 目标受众（Bartle 类型、人群画像）
- 核心循环图
- 独特卖点（USP）
- 对标作品与差异化
- 游戏支柱（3–5 条不可妥协的设计价值观）
- 反支柱（游戏刻意避开的东西）

### 第 1.2 步：审阅概念（可选但推荐）

```
/design-review design/gdd/game-concept.md
```

在继续推进之前，校验结构与完整性。

### 第 1.3 步：选择引擎

```
/setup-engine
```

或者指定具体引擎：

```
/setup-engine godot 4.7
```

**/setup-engine 做了什么：**

- 把引擎、语言、专家 agent、命名约定和性能预算写入 `project.yaml`（唯一事实来源），并镜像到 `.claude/docs/technical-preferences.md`（人类可读的旧版回落）
- 检测知识缺口（引擎版本比 LLM 训练数据更新），并建议交叉查阅 `docs/engine-reference/`
- 在 `docs/engine-reference/` 中生成锁定版本的参考文档

**为什么重要：**一旦设定了引擎，系统就知道该调用哪些引擎专家 agent。如果你选 Godot，`godot-specialist`、`godot-gdscript-specialist`、`godot-shader-specialist` 这类 agent 就会成为你的首选专家。

### 第 1.4 步：把概念拆解成系统

在撰写各个 GDD 之前，先枚举你的游戏需要的所有系统：

```
/map-systems
```

这会生成 `design/gdd/systems-index.md`——一份主跟踪文档，它会：

- 列出游戏需要的每一个系统（战斗、移动、UI 等）
- 映射系统之间的依赖关系
- 分配优先级层级（MVP、垂直切片、Alpha、完整愿景）
- 决定设计顺序（地基 > 核心 > 功能 > 表现 > 打磨）

在进入阶段 2 之前，这一步是**必需的**。对 155 份游戏复盘（postmortem）的研究表明，跳过系统枚举会让生产阶段的成本增加 5–10 倍。

### 第 1.5 步：美术圣经（Art Bible）

```
/art-bible
```

撰写 `design/art/art-bible.md`，即所有资产都要遵循的视觉识别规范。概念通过审核后即可运行；`/art-bible` 建议在 `/map-systems`（第 1.4 步）之前完成它。第 1–4 节在 `/gate-check pre-production` 之前是必需的，全部 9 节在 `/gate-check production` 之前必需。在 `standard` 档下，只有当游戏包含视觉资产类故事时才必需；在 `minimal` 下为可选。

### 阶段 1 关卡

```
/gate-check systems-design
```

**通过要求：**

- `design/gdd/game-concept.md`，含正文、游戏支柱，以及「视觉识别锚点」章节（在 `minimal` 下为：含正文的 `design/game-brief.md`）
- 推荐项：一个概念原型，其 REPORT.md 结论为 PROCEED

以上是 `full` 档的完整清单。`standard` 和 `minimal` 会削减条目；关卡自身的文件 `.claude/skills/gate-check/references/gate-systems-design.md` 中列出了完整清单及各档削减了什么。

**结论：**PASS / CONCERNS / NOT ASSESSED / FAIL。PASS 会推进阶段。CONCERNS 只有在你明确接受风险时才会推进，且被接受的风险会被记录；FAIL 绝不推进。NOT ASSESSED 表示有必需项无法检查。

---

## 阶段 2：系统设计（Systems Design）

### 本阶段做什么

你要创建所有定义「游戏如何运转」的设计文档。此时还完全不写代码——这是纯粹的设计。系统索引中识别出的每个系统都有自己的 GDD，逐节撰写、逐个审阅，最后再对所有 GDD 做一致性交叉检查。

### 阶段 2 流水线

```
/map-systems next  -->  /design-system  -->  /design-review
       |                     |                     |
       v                     v                     v
  Picks next system    Section-by-section     Validates 8
  from systems-index   GDD authoring          required sections
                       (incremental writes)   APPROVED/NEEDS REVISION
       |
       |  (repeat for each MVP system)
       v
/review-all-gdds
       |
       v
  Cross-GDD consistency + design theory review
  PASS / CONCERNS / NOT ASSESSED / FAIL
```

### 第 2.1 步：撰写各系统 GDD

按依赖顺序、用引导式流程设计每个系统：

```
/map-systems next
```

它会挑出优先级最高且尚未设计的系统，然后交给 `/design-system`，由后者引导你逐节撰写它的 GDD。

你也可以直接指定某个系统来设计：

```
/design-system combat-system
```

**/design-system 做了什么：**

1. 读取你的游戏概念、系统索引，以及上下游的 GDD
2. 运行技术可行性预检（领域映射 + 可行性简报）
3. 带你逐一走过 8 个必需的 GDD 章节
4. 每节遵循：背景 > 提问 > 选项 > 决策 > 草稿 > 确认 > 写入
5. 每节在确认后立即写入文件（可扛住崩溃）
6. 标记与已批准 GDD 的冲突
7. 按类别路由到专家 agent（数值交给 `systems-designer`，经济交给 `economy-designer`，叙事系统交给 `narrative-director`）

**8 个必需的 GDD 章节：**

| # | 章节 | 这里写什么 |
|---|---------|---------------|
| 1 | **概述（Overview）** | 用一段话总结该系统 |
| 2 | **玩家幻想（Player Fantasy）** | 玩家使用该系统时的想象与感受 |
| 3 | **详细规则（Detailed Rules）** | 无歧义的机制规则 |
| 4 | **公式（Formulas）** | 每一处计算，附变量定义与取值范围 |
| 5 | **边界情况（Edge Cases）** | 奇葩情形下会怎样？必须明确解决 |
| 6 | **依赖（Dependencies）** | 连接到哪些其他系统（双向） |
| 7 | **调参旋钮（Tuning Knobs）** | 设计师可安全改动的值，附安全区间 |
| 8 | **验收标准（Acceptance Criteria）** | 如何测试它确实可用？要具体、可衡量 |

另外还有一节 **游戏手感（Game Feel）**：手感参考、输入响应（毫秒/帧）、动画手感目标（起手/持续/收招）、打击瞬间、重量感特征。

### 第 2.2 步：审阅每个 GDD

在开始下一个系统前，先校验当前这个：

```
/design-review design/gdd/combat-system.md
```

按你的 `modes.workflow` 档位检查应有章节（`full` 为全部 8 节，`standard` 为 5 节）的完整性、公式清晰度、边界情况是否解决、依赖是否双向、验收标准是否可测。

**结论：**APPROVED / NEEDS REVISION / MAJOR REVISION NEEDED / NOT ASSESSED。只有 APPROVED 的 GDD 才应继续推进。

### 第 2.3 步：不值得写完整 GDD 的小改动

用于调参、小型补充，或不需要完整 GDD 的微调：

```
/quick-design "add 10% damage bonus for flanking attacks"
```

这会在 `design/quick-specs/` 下生成一份轻量规格，而不是完整的 8 节 GDD。适用于调参、改数值和小幅补充。

### 第 2.4 步：跨 GDD 一致性评审

当所有 MVP 系统的 GDD 都单独通过后：

```
/review-all-gdds
```

它会同时读取**所有** GDD，并跑两个分析阶段：

**第 1 阶段 —— 跨 GDD 一致性：**
- 依赖双向性（A 引用了 B，B 是否引用 A？）
- 系统之间的规则矛盾
- 对已改名或已删除系统的过时引用
- 职责冲突（两个系统声称负责同一件事）
- 公式取值范围兼容性（系统 A 的输出是否能塞进系统 B 的输入？）
- 验收标准交叉核对

**第 2 阶段 —— 设计理论（游戏设计整体性）：**
- 相互竞争的成长循环（两个系统是否在争夺同一块奖励空间？）
- 认知负荷（同时活跃的系统是否超过 4 个？）
- 支配性策略（是否存在一种打法让其他打法全部失效？）
- 经济循环分析（产出与消耗是否平衡？）
- 跨系统的难度曲线一致性
- 支柱对齐与反支柱违背
- 玩家幻想的一致性

**产出：**`design/gdd/gdd-cross-review-[date].md`，附结论。

### 第 2.5 步：叙事设计（如适用）

如果你的游戏有故事、世界观或对白，就是现在来搭：

1. **世界观构建** —— 用 `world-builder` 定义阵营、历史、地理和世界的规则
2. **故事结构** —— 用 `narrative-director` 设计故事弧线、角色弧线和叙事节拍
3. **角色设定表** —— 使用 `narrative-character-sheet.md` 模板

### 阶段 2 关卡

```
/gate-check technical-setup
```

**通过要求：**

- `design/gdd/systems-index.md` 至少列出 MVP 系统，并映射了它们的依赖
- 每个 MVP 系统都有 GDD，且每个都通过 `/design-review`（无 MAJOR REVISION NEEDED）
- 一份来自 `/review-all-gdds` 的跨 GDD 评审报告，结论不是 FAIL——也不能是 NOT ASSESSED（那意味着 GDD 之间无法比较）

以上是 `full` 档的完整清单。`standard` 和 `minimal` 会削减条目；关卡自身的文件 `.claude/skills/gate-check/references/gate-technical-setup.md` 中列出了完整清单及各档削减了什么。

---

## 阶段 3：技术搭建（Technical Setup）

### 本阶段做什么

你做出关键技术决策，将其记录为架构决策记录（ADR），通过评审来验证，并产出一份控制清单（control manifest），给程序员一份扁平、可执行的规则。同时你还要奠定 UX 基础。

### 阶段 3 流水线

```
/create-architecture  -->  /architecture-decision (x N)  -->  /architecture-review
        |                          |                                   |
        v                          v                                   v
  Master architecture       Per-decision ADRs              Validates completeness,
  document covering         in docs/architecture/          dependency ordering,
  all systems               adr-*.md                       engine compatibility
                                                                      |
                                                                      v
                                                         /create-control-manifest
                                                                      |
                                                                      v
                                                         Flat programmer rules
                                                         docs/architecture/
                                                         control-manifest.md
        Also in this phase:
        -------------------
        /ux-design  -->  /ux-review
        Accessibility requirements doc  (/ux-design accessibility)
        Interaction pattern library     (/ux-design patterns)
        /test-setup  -->  test framework + CI workflow
```

### 第 3.1 步：总体架构文档

```
/create-architecture
```

在 `docs/architecture/architecture.md` 中创建总体架构文档，覆盖系统边界、数据流和集成点。

### 第 3.2 步：架构决策记录（ADR）

针对每一个重要技术决策：

```
/architecture-decision "State Machine vs Behavior Tree for NPC AI"
```

**会发生什么：**该 skill 引导你创建一份 ADR，包含：
- 背景与决策驱动因素
- 所有选项，附优劣分析与引擎兼容性
- 选定选项及理由
- 后果（正面、负面、风险）
- 依赖关系（Depends On、Enables、Blocks、Ordering Note）
- 所满足的 GDD 需求（以 TR-ID 关联）

ADR 有生命周期：Proposed > Accepted > Superseded/Deprecated。

**关卡检查前，至少需要 3 份地基层（Foundation-layer）ADR。**

**为已有 ADR 做补全：**如果你在存量项目里已经有 ADR：

```
/architecture-decision retrofit docs/architecture/adr-005.md
```

它会检测缺哪些模板章节并只补齐这些，绝不覆盖已有内容。

### 第 3.3 步：架构评审

```
/architecture-review
```

统一校验所有 ADR：
- 对 ADR 依赖做拓扑排序（检测循环依赖）
- 引擎兼容性核验
- GDD 修订标记（根据 ADR 的选择，标记需要更新的 GDD 章节）
- TR-ID 注册表维护（`docs/architecture/tr-registry.yaml`）

### 第 3.4 步：控制清单

```
/create-control-manifest
```

把所有 Accepted 的 ADR 汇总成一份扁平的程序员规则表：

```
docs/architecture/control-manifest.md
```

其中包含按代码层组织的「必需模式」「禁止模式」和「护栏」。之后创建的故事会嵌入清单版本日期，以便检测陈旧。

### 第 3.5 步：无障碍需求

用模板创建 `design/accessibility-requirements.md`。承诺一个等级（Basic / Standard / Comprehensive / Exemplary），并填满四维特性矩阵（视觉、动作、认知、听觉）。

这份文档在阶段 3 就要有，因为阶段 4 写的 UX 规格会引用这个等级——它是设计前置条件，不是 UX 交付物。由 `/ux-design accessibility` 撰写；`/ux-design patterns` 启动交互模式库（`design/ux/interaction-patterns.md`），同一道关卡会检查它。

### 第 3.6 步：测试框架

```
/test-setup
```

搭建引擎的测试根目录、`.github/workflows/tests.yml` 和一个示例测试；预生产关卡会检查它们。等有了可测的系统，再跟一个 `/test-helpers`。

### 阶段 3 关卡

```
/gate-check pre-production
```

**通过要求：**

- 引擎已配置，`project.yaml` 已填充（引擎、命名、性能），引擎参考文档已就位
- 美术圣经第 1–4 节（`design/art/art-bible.md`）
- `docs/architecture/architecture.md`、至少 3 份覆盖地基层系统的 ADR、一份 `/architecture-review` 报告，以及 `docs/architecture/requirements-traceability.md`
- 引擎测试根目录下的测试框架、`.github/workflows/tests.yml` 和一个示例测试（`/test-setup`）
- `design/accessibility-requirements.md` 与 `design/ux/interaction-patterns.md`（`/ux-design accessibility`、`/ux-design patterns`）

以上是 `full` 档的完整清单。`standard` 和 `minimal` 会削减条目；关卡自身的文件 `.claude/skills/gate-check/references/gate-pre-production.md` 中列出了完整清单及各档削减了什么。

---

## 阶段 4：预生产（Pre-Production）

### 本阶段做什么

你为关键界面编写 UX 规格，为高风险机制做原型，把设计文档变成可实现的故事，规划第一个 sprint，并做出一个垂直切片来证明核心循环确实好玩。

### 阶段 4 流水线

```
/ux-design  -->  /vertical-slice  -->  /create-epics  -->  /create-stories  -->  /sprint-plan
    |                   |                   |                   |                       |
    v                   v                   v                   v                       v
  UX specs       Production-quality   Epic files in       Story files in          First sprint with
  design/ux/     end-to-end build     production/         production/             prioritized stories
                 in prototypes/       epics/*/EPIC.md     epics/*/story-*.md      production/sprints/
                 PROCEED/PIVOT/KILL   (one per module)    (one per behaviour)     sprint-*.md
    |                                                          |
    v                                                          v
 /ux-review                                             /story-readiness
 (validates specs                                       (validates each story
  before epics)                                          before pickup)
                                                               |
                                                               v
                                                           /dev-story
                                                         (implements the story,
                                                          routes to right agent)
```

### 第 4.1 步：关键界面的 UX 规格

在写 epic 之前，先做 UX 规格，这样故事的作者才知道有哪些界面、必须支持哪些玩家交互。

**UX 规格：**

```
/ux-design main-menu
/ux-design core-gameplay-hud
```

有三种模式：界面/流程、HUD、交互模式。输出到 `design/ux/`。每份规格包含：玩家需求、布局分区、状态、交互映射、数据需求、触发事件、无障碍、本地化。

它会读取你在阶段 3 写的 `accessibility-requirements.md`，以及 `project.yaml` 中的输入方式配置（`platform.*` 块，回落到 `technical-preferences.md`），据此驱动无障碍与输入覆盖检查——不必为每个界面重复声明。

> **提示：**`/design-system` 会为每个有 UI 需求的系统打一个 📌 UX 标记。把这些标记当作「哪些界面需要规格」的清单用。

**交互模式库：**

```
/ux-design patterns
```

在阶段 3 就已启动（预生产关卡会检查它）；在这里随着关键界面的新增继续扩展。`design/ux/interaction-patterns.md` 收录 16 种标准控件，外加游戏专属模式（物品栏格子、技能图标、HUD 条、对话框等），并附动画与音效标准。

**UX 评审：**

```
/ux-review all
```

校验 UX 规格与 GDD 的一致性、以及无障碍等级的符合度。产出 APPROVED / NEEDS REVISION / MAJOR REVISION NEEDED 结论。

### 第 4.2 步：构建垂直切片

垂直切片是一份生产级质量的证明：在正式投入全量生产之前，你能够端到端地打通完整游戏循环。

```
/vertical-slice
```

**它要证明什么：**一个玩家在没有任何开发者引导的情况下，能否在几分钟内从零开始体验到核心幻想？

**它构建什么：**一个接近生产质量的可玩版本，至少覆盖一个完整的「开始 → 挑战 → 收束」循环。使用真实的架构分层、真实的命名约定、无硬编码数值——但不含最终美术和音频。与引擎概念原型不同，它不会被丢弃；它证明的是生产流水线的可行性。

**关于概念原型的说明：**如果你在阶段 1（概念）跑过 `/prototype` 且结论为 PROCEED，说明你已经玩过核心想法并判定它值得做。现在垂直切片要验证的是你能否把它做好。两者回答的是不同问题。如果你跳过了概念原型，那么在投入完整切片之前先跑一个原型，是合理的时机。

**结论：**垂直切片会产出 PROCEED / PIVOT / KILL，或在无人完整玩过时给出 NOT ASSESSED。
- **PROCEED** → 进入第 4.3 步（epic 与故事）
- **PIVOT** → 用 `/design-system [mechanic]` 修订受影响的 GDD，然后重跑 `/vertical-slice`
- **KILL** → 带着学到的东西回到 `/brainstorm`

### 第 4.3 步：从设计产物生成 Epic 与故事

```
/create-epics layer: foundation
/create-stories [epic-slug]   # repeat for each epic
/create-epics layer: core
/create-stories [epic-slug]   # repeat for each core epic
```

`/create-epics` 读取你的 GDD、ADR 和架构文档来界定 epic 范围——一个架构模块对应一个 epic。然后 `/create-stories` 把每个 epic 拆成可实现的故事文件，放在 `production/epics/[slug]/`。每个故事会嵌入：
- GDD 需求引用（用 TR-ID，而不是引用原文——这样始终保持最新）
- ADR 引用（仅限 Accepted；引用 Proposed 会让故事变成 `Status: Blocked`）
- 控制清单版本日期（用于检测陈旧）
- 引擎相关的实现说明
- 来自 GDD 的验收标准

有了故事之后，运行 `/dev-story [story-path]` 来实现其中一个——它会自动路由到正确的程序员 agent。

### 第 4.4 步：领取前先校验故事

```
/story-readiness production/epics/combat/story-combat-damage-calc.md
```

检查：设计完整性、架构覆盖度、范围清晰度、完成定义（Definition of Done）。结论：READY / NEEDS WORK / BLOCKED / NOT ASSESSED。

### 第 4.5 步：工作量估算

```
/estimate production/epics/combat/story-combat-damage-calc.md
```

给出工作量估算并附风险评估。

### 第 4.6 步：规划第一个 sprint

```
/sprint-plan new
```

**会发生什么：**`producer` agent 与你协作完成 sprint 规划：
- 询问 sprint 目标与可用时间
- 把目标拆成 Must Have / Should Have / Nice to Have 三类任务
- 识别风险与阻塞项
- 创建 `production/sprints/sprint-001.md`
- 填充 `production/sprint-status.yaml`（机器可读的故事跟踪文件）

### 第 4.7 步：垂直切片（推荐）

在进入生产之前，构建并试玩一个垂直切片：

- 一个完整的、端到端可从头玩到尾的核心循环
- 达到有代表性的质量（不是所有东西都用占位资源）
- 至少 1 场有记录的、无引导试玩（推荐 3 场以上）
- 写出试玩报告（`/playtest-report`）

`/gate-check production` 把它当作推荐项而非阻塞项：跳过切片是 CONCERNS，做出来但没人玩过是 NOT ASSESSED，做出来但坏掉或不好玩是 FAIL。在 `workflow: minimal` 下切片相关的条目会被取消：关卡改为询问当前版本的核心循环是否好玩、是否能从头跑到尾。

### 阶段 4 关卡

```
/gate-check production
```

**通过要求：**

- `production/sprints/` 中有首个 sprint 计划；`production/epics/` 下有地基层和核心层的 epic 及其故事
- 完整的美术圣经（全部 9 节），并记录了它的 AD-ART-BIBLE 签核
- 每个 MVP 的 GDD 完整、总体架构文档齐备、地基与核心层 ADR 为 `Accepted`、控制清单就绪
- 关键界面（主菜单、HUD、暂停菜单）的 UX 规格已通过 `/ux-review`
- 推荐而非阻塞：垂直切片已构建，并至少在一场有记录的会话中被玩过。跳过 → CONCERNS；做出来但损坏或不好玩 → FAIL；做出来但还没人玩 → NOT ASSESSED

以上是 `full` 档的完整清单。`standard` 和 `minimal` 会削减条目；关卡自身的文件 `.claude/skills/gate-check/references/gate-production.md` 中列出了完整清单及各档削减了什么。

---

## 阶段 5：生产（Production）

### 本阶段做什么

这是核心生产循环。你以 sprint 为单位推进（通常 1–2 周），一个故事一个故事地实现功能，跟踪进度，并通过结构化的完成评审来关闭故事。这个阶段反复迭代，直到游戏内容完备（content-complete）。

### 阶段 5 流水线（每个 sprint）

```
/sprint-plan new  -->  /story-readiness  -->  implement  -->  /story-done
       |                     |                    |                |
       v                     v                    v                v
  Sprint created       Story validated      Code written     8-phase review:
  sprint-status.yaml   READY verdict        Tests pass       verify criteria,
  populated                                                  check deviations,
                                                             update story status
       |
       |  (repeat per story until sprint complete)
       v
  /sprint-status  (quick 30-line snapshot anytime)
  /scope-check    (if scope is growing)
  /retrospective  (at sprint end)
```

### 第 5.1 步：故事生命周期

生产阶段以**故事生命周期**为核心：

```
/story-readiness  -->  implement  -->  /story-done  -->  next story
```

**1. 故事就绪校验：**领取一个故事之前，先校验它：

```
/story-readiness production/epics/combat/story-combat-damage-calc.md
```

这会检查设计完整性、架构覆盖度、ADR 状态（若 ADR 仍是 Proposed 则阻塞）、控制清单版本（陈旧会告警）和范围清晰度。结论：READY / NEEDS WORK / BLOCKED / NOT ASSESSED。

**2. 实现：**与相应的 agent 协作：

- `gameplay-programmer` 负责玩法系统
- `engine-programmer` 负责核心引擎工作
- `ai-programmer` 负责 AI 行为
- `network-programmer` 负责多人联机
- `ui-programmer` 负责 UI 代码
- `tools-programmer` 负责开发工具

所有 agent 都遵循协作协议：先读设计文档、提出澄清问题、给出架构选项、拿到你的确认，然后才实现。

**3. 故事完成：**当一个故事做完：

```
/story-done production/epics/combat/story-combat-damage-calc.md
```

它会跑一个 8 阶段的完成评审：
1. 找到并读取故事文件
2. 加载被引用的 GDD、ADR 和控制清单
3. 核验验收标准（可自动检查的、需人工的、延后的）
4. 检查与 GDD/ADR 的偏差（BLOCKING / ADVISORY / OUT OF SCOPE）
5. 提示进行代码评审
6. 生成完成报告（COMPLETE / COMPLETE WITH NOTES / BLOCKED）
7. 将故事更新为 `Status: Complete` 并写入完成备注
8. 呈现下一个就绪的故事

评审过程中发现的技术债会记录到 `docs/tech-debt-register.md`。

### 第 5.2 步：Sprint 跟踪

随时查看进度：

```
/sprint-status
```

从 `production/sprint-status.yaml` 读取，输出一份约 30 行的快速快照。

如果范围在膨胀：

```
/scope-check production/sprints/sprint-003.md
```

它把当前范围与原计划对比，标出范围增量并建议削减。

### 第 5.3 步：内容跟踪

```
/content-audit
```

把 GDD 规定的内容与已实现的内容做对比，尽早发现内容缺口。

### 第 5.4 步：设计变更传导

当故事已经建好之后 GDD 又发生变化：

```
/propagate-design-change design/gdd/combat-system.md
```

它对 GDD 做 git diff，找出受影响的 ADR，生成影响报告，并带你逐个做「Superseded / 更新 / 保留」的决策。

### 第 5.5 步：跨系统功能（团队编排）

对横跨多个领域的功能，使用 team 类 skill：

```
/team-combat "healing ability with HoT and cleanse"
/team-narrative "Act 2 story content"
/team-ui "inventory screen redesign"
/team-level "forest dungeon level"
/team-audio "combat audio pass"
```

每个 team skill 都会协调一个 6 阶段的协作流程：
1. **设计** —— game-designer 提问并给出选项
2. **架构** —— lead-programmer 提出代码结构
3. **并行实现** —— 各专家同时开工
4. **集成** —— gameplay-programmer 把一切串起来
5. **验证** —— qa-tester 按验收标准跑测试
6. **报告** —— 协调者汇总状态

编排是自动化的，但**决策点始终在你手里**。

### 第 5.6 步：Sprint 评审与下一个 sprint

sprint 结束时：

```
/retrospective
```

分析计划与实际、速度、阻塞项，并给出可执行的改进项。

然后规划下一个 sprint：

```
/sprint-plan new
```

### 第 5.7 步：里程碑评审

在里程碑检查点：

```
/milestone-review "alpha"
```

产出功能完整度、质量指标、风险评估，以及 go/no-go 建议。

### 阶段 5 关卡

```
/gate-check polish
```

**通过要求：**

- GDD 中每个核心机制都已实现，主线玩法路径可从头玩到尾
- 引擎测试根目录下的测试覆盖逻辑层与集成层故事，并且全部通过
- `production/qa/` 中有一份冒烟检查报告，结论为 PASS 或 PASS WITH WARNINGS
- 一次 `/team-qa` 签核（APPROVED 或 APPROVED WITH CONDITIONS）
- 至少 3 场有记录的试玩（新手、中期、难度曲线），且「好玩假设」已被验证或修订
- 没有未解决的 S1 致命 bug，性能在预算之内

以上是 `full` 档的完整清单。`standard` 和 `minimal` 会削减条目；关卡自身的文件 `.claude/skills/gate-check/references/gate-polish.md` 中列出了完整清单及各档削减了什么。

---

## 阶段 6：打磨（Polish）

### 本阶段做什么

你的游戏功能已经完备，现在要把它做好。这个阶段聚焦性能、平衡、无障碍、音频、视觉打磨和试玩。

### 阶段 6 流水线

```
/perf-profile  -->  /balance-check  -->  /asset-audit  -->  /playtest-report (x3)
       |                  |                    |                    |
       v                  v                    v                    v
  Profile CPU/GPU    Analyze formulas     Verify naming,      Cover: new player,
  memory, optimize   and data for         formats, sizes      mid-game, difficulty
  bottlenecks        broken progressions                      curve

  /tech-debt  -->  /team-polish
       |                |
       v                v
  Track and        Coordinated pass:
  prioritize       performance + art +
  debt items       audio + UX + QA

  /security-audit  -->  /localize qa  -->  /release-checklist  -->  /write-changelog
                        (per language)                           + /patch-notes
  Release readiness: the Polish -> Release gate checks all four.
```

### 第 6.1 步：性能分析

```
/perf-profile
```

带你做结构化的性能剖析：
- 确定目标（FPS、内存、平台）
- 按影响程度排序找出瓶颈
- 生成可执行的优化任务，附代码位置与预期收益

### 第 6.2 步：平衡性分析

```
/balance-check assets/data/combat_damage.json
```

分析平衡数据中的统计离群点、断裂的成长曲线、退化的策略和经济失衡。

### 第 6.3 步：资产审计

```
/asset-audit
```

核查所有资产的命名约定、文件格式规范和体积预算。

### 第 6.4 步：试玩测试（必需：3 场）

```
/playtest-report
```

生成结构化的试玩报告。需要 3 场，分别覆盖：
- 新手体验
- 中期系统
- 难度曲线

### 第 6.5 步：技术债评估

```
/tech-debt
```

扫描 TODO/FIXME/HACK 注释、代码重复、过度复杂的函数、缺失的测试和过时的依赖。每项都会被分类并排优先级。

### 第 6.6 步：协同打磨

```
/team-polish "combat system"
```

并行协调 4 位专家：
1. 性能优化（performance-analyst 列出优化项；由活跃集合中的程序员实施——在 `team.size: individual` 下无人活跃时，这份清单会交给 `/dev-story`）
2. 视觉打磨（technical-artist）
3. 音频打磨（sound-designer）
4. 手感/爽感（gameplay-programmer + technical-artist）

你定优先级；团队每一步执行都要经你确认。

### 第 6.7 步：本地化与无障碍

```
/localize scan
```

扫描硬编码字符串、会破坏翻译的字符串拼接、未考虑文本膨胀的文案，以及缺失的语言文件。

无障碍按阶段 3 无障碍需求文档中承诺的等级来审计。

### 第 6.8 步：安全审计

```
/security-audit
```

在 `standard` 和 `full` 下是发布关卡的必需项：最新的报告不能有未解决的 CRITICAL 或 HIGH 问题。报告建议为 NOT ASSESSED 时，关卡的安全项也会是 NOT ASSESSED。

### 第 6.9 步：本地化 QA

```
/localize qa
```

对你发行的每一种语言都要跑。在 `full` 下，发布关卡要求每种语言都为 PASS（或 PASS WITH CONDITIONS）；无人检查过的语言记为 NOT ASSESSED。

### 第 6.10 步：发布检查清单

```
/release-checklist all
```

参数是平台范围（`pc`、`console`、`mobile` 或 `all`），不是版本号。

生成一份全面的发布前清单，覆盖：
- 构建验证（所有平台均可编译并运行）
- 认证要求（平台相关）
- 商店元数据（描述、截图、预告片）
- 法律合规（EULA、隐私政策、分级）
- 存档兼容性
- 数据分析验证

### 第 6.11 步：更新日志与补丁说明

```
/patch-notes v1.0.0
```

基于 git 历史和 sprint 数据生成面向玩家的补丁说明，把开发者语言翻译成玩家语言。

```
/write-changelog v1.0.0
```

生成面向团队内部的更新日志（更技术化）。

发布关卡要求更新日志或补丁说明已起草，所以现在就写；`/team-release` 会在发布 go 之后发布它们。

### 阶段 6 关卡

```
/gate-check release
```

**通过要求：**

- 每个里程碑功能都已实现，内容完备
- QA 测试计划与 QA 签核，以及每个 Must Have 故事的测试证据（UI：留存截图；视觉/手感：截图加负责人签核）
- 发布候选版本冒烟检查 PASS，测试套件通过
- 已跑 `/balance-check`、发布检查清单已完成、更新日志或补丁说明已起草
- 没有未解决的 S1–S3 bug，最新 `/security-audit` 无未解决的 CRITICAL 或 HIGH 问题，且每种发行语言都有 `/localize qa` 通过

以上是 `full` 档的完整清单。`standard` 和 `minimal` 会削减条目；关卡自身的文件 `.claude/skills/gate-check/references/gate-release.md` 中列出了完整清单及各档削减了什么。

---

## 阶段 7：发布（Release）

### 本阶段做什么

游戏已经打磨完毕、测试通过、准备就绪。现在要把它发出去。

### 阶段 7 流水线

```
/launch-checklist  -->  /team-release
        |                      |
        v                      v
  Full cross-department    Coordinate:
  validation (Go/No-Go     build, QA sign-off,
  per department)          deployment, launch

  The release checklist, security audit and patch notes are done in Polish,
  before /gate-check release.   Also: /hotfix, /day-one-patch
```

### 第 7.1 步：发布就绪度（全量验证）

```
/launch-checklist
```

完整的跨部门验证：

| 部门 | 检查内容 |
|-----------|---------------|
| **工程** | 构建稳定性、崩溃率、内存泄漏、加载时长 |
| **设计** | 功能完整度、新手引导流程、难度曲线 |
| **美术** | 资产质量、缺失贴图、LOD 层级 |
| **音频** | 缺失音效、混音电平、空间音频 |
| **QA** | 按严重度统计的未解决 bug 数、回归套件通过率 |
| **叙事** | 对白完整度、设定一致性、错别字 |
| **本地化** | 全部字符串已翻译、无截断、语言环境测试 |
| **无障碍** | 合规清单、辅助功能测试 |
| **商店** | 元数据完整、截图已审批、定价已设置 |
| **市场** | 媒体包就绪、发布预告片、社媒排期 |
| **社区** | 补丁说明草稿、FAQ 已备、支持渠道就绪 |
| **基础设施** | 服务器已扩容、CDN 已配置、监控已开启 |
| **法务** | EULA 定稿、隐私政策、COPPA/GDPR 合规 |

有些事项是任何文件都定不了的——EULA、定价、值班表——每个小节只问一次：是、否、还没定，或不适用。回答「否」或「还没定」即为该项未通过。整体状态为 READY、CONDITIONAL（只剩有变通方案或已被接受风险的项）、NOT ASSESSED（还有事项未确认）或 NOT READY（有阻塞项未通过）。

### 第 7.2 步：协调发布

```
/team-release
```

协调 release-manager、QA 与 DevOps，依次完成：
1. 发布前验证
2. 构建管理
3. 最终 QA 签核
4. 部署准备
5. Go/No-Go 决策

### 第 7.3 步：上线

当你推送到 `main` 或 `release/*` 分支时，`validate-push` hook 会给出警告。这是有意设计的——发布推送应当是深思熟虑的动作：

```bash
git tag v1.0.0
git push origin main --tags
```

### 第 7.4 步：上线之后

**热修复流程**，用于线上严重 bug：

```
/hotfix "Players losing save data when inventory exceeds 99 items"
```

它会绕过常规 sprint 流程，但保留完整的审计痕迹：
1. 创建 hotfix 分支
2. 实现修复
3. 确保修复被回合到 `main`（主干）
4. 记录事件

**复盘**，在发布稳定后进行：

```
Ask Claude to create a post-mortem using the template at
.claude/docs/templates/post-mortem.md
```

---

## 跨阶段共通议题

以下话题适用于所有阶段。

### 导演评审模式（Director Review Modes）

导演关卡是由专家 agent 在工作流关键节点上评审你的产出。**默认情况下一个都不运行。** `modes.review_mode` 跟随 `modes.rigor`，而默认的严谨度 `rigor: minimal` 对应 `solo`。

| 模式 | 运行什么 | 其默认所处的档位 | 最适合 |
|------|-----------|-------------------|----------|
| `full` | 每一步都跑全部导演关卡 | `rigor: full` | 工作室级项目、学习本系统 |
| `lean` | 仅在阶段转换时（`/gate-check`）跑导演 | `rigor: standard` | 有经验的开发者 |
| `solo` | 不做任何导演评审 | `rigor: minimal` | 个人项目、Game Jam、原型 |

**修改方式：**用 `/project-settings modes.review_mode=lean`（写入 `project.yaml`；显式值优先于 rigor），或用 `/project-settings --local modes.review_mode=full` 只对本机生效。`/start` 不会设置它。

**单次运行临时覆盖**，不改动你的全局设置：

```
/brainstorm space horror --review full
/architecture-decision --review solo
```

`--review` 参数对所有使用关卡的 skill 都有效。以下设定按顺序取第一个存在的：命令行参数、`project.local.yaml`、`project.yaml`、遗留的 `production/review-mode.txt`，最后是 rigor 的默认值。旧版本遗留的 `review-mode.txt` 仍会覆盖 rigor——如果模式表现反常，把它删掉。

完整的关卡定义与检查模式见：`.claude/docs/director-gates.md`

---

### 协作协议

这套系统是**用户驱动的协作式**，而非全自主运行。

**模式：**提问 > 选项 > 决策 > 草稿 > 确认

每一次 agent 交互都遵循这一模式：
1. Agent 提出澄清问题
2. Agent 给出 2–4 个选项，附权衡与理由
3. 你做决策
4. Agent 基于你的决策写草稿
5. 你审阅并细化
6. 写入之前，Agent 会问「我可以把它写入 [文件路径] 吗？」

完整协议与示例见 `docs/COLLABORATIVE-DESIGN-PRINCIPLE.md`。

### AskUserQuestion 工具

Agent 用 `AskUserQuestion` 工具来做结构化的选项呈现。模式是「先讲清，再收集」：先在对话文本里给出完整分析，再用一个干净的 UI 选择器让你拍板。适用于设计选择、架构决策和策略性问题。不要用它来做开放式探索提问或简单的「是/否」确认。

### Agent 协调（三层级层次结构）

```
Tier 1 (Directors):    creative-director, technical-director, producer
                                          |
Tier 2 (Leads):        game-designer, lead-programmer, art-director,
                       audio-director, narrative-director, qa-lead,
                       release-manager, localization-lead
                                          |
Tier 3 (Specialists):  gameplay-programmer, engine-programmer,
                       ai-programmer, network-programmer, ui-programmer,
                       tools-programmer, systems-designer, level-designer,
                       economy-designer, world-builder, writer,
                       technical-artist, sound-designer, ux-designer,
                       qa-tester, performance-analyst, devops-engineer,
                       analytics-engineer, accessibility-specialist,
                       live-ops-designer, prototyper, security-engineer,
                       community-manager, godot-specialist,
                       godot-gdscript-specialist, godot-shader-specialist,
                       godot-csharp-specialist, godot-gdextension-specialist,
                       unity-specialist, unity-dots-specialist,
                       unity-shader-specialist, unity-addressables-specialist,
                       unity-ui-specialist, unreal-specialist,
                       ue-blueprint-specialist, ue-gas-specialist,
                       ue-replication-specialist, ue-umg-specialist
```

**协调规则：**
- 垂直委派：导演 > 主管 > 专家。复杂决策绝不跳级。
- 水平咨询：同层级 agent 可互相咨询，但不得在自己领域之外做有约束力的决定。
- 冲突解决：设计冲突找 `creative-director`；技术冲突找 `technical-director`；范围冲突找 `producer`。
- 不得单方面做跨领域改动。

### 自动化 Hook（安全网）

系统有 15 个自动运行的 hook：

| Hook | 触发时机 | 它做什么 |
|------|---------|-------------|
| `session-start.sh` | 会话开始 | 显示分支、最近提交，检测 active.md 以便恢复 |
| `detect-gaps.sh` | 会话开始 | 检测全新项目（无引擎、无概念）并建议 `/start` |
| `pre-compact.sh` | 压缩上下文之前 | 记录一次压缩（其输出不会进入 Claude） |
| `notify.sh` | 权限提示，或空闲约一分钟 | 通过 PowerShell 弹出 Windows 通知 |
| `validate-commit.sh` | 提交之前 | 检查设计文档章节、JSON 合法性、硬编码数值、TODO 格式 |
| `validate-push.sh` | 推送、打标签、合并或部署之前 | 对推送到 main、master、release/* 以及 `git tag`、`git merge`、`gh release`、`butler push`、`steamcmd +run_app_build` 给出警告 |
| `validate-read.sh` | 读取文件之前 | 拒绝整文件读取超过 40 KB 的设计文档，改为返回其标题列表 |
| `validate-write.sh` | 写入文件之前 | 当写入会违反 skill 中声明的规则时告警（从不阻塞） |
| `validate-registry.sh` | 写入实体或 TR-ID 注册表之前 | 当某条记录将被删除、重新编号，或状态不在表头允许列表中时告警 |
| `validate-assets.sh` | 写入文件之后 | 检查数据文件 JSON 合法性，以及 Godot `assets/` 下的资产命名 |
| `validate-skill-change.sh` | skill 文件被写入后 | 建议在 `.claude/skills/` 变更后运行 `/skill-test` |
| `log-agent.sh` | Agent 启动 | 记录 agent 调用，形成审计痕迹 |
| `log-agent-stop.sh` | Agent 停止 | 补全 agent 审计痕迹（开始 + 结束） |
| `validate-agent-artifact.sh` | Agent 停止 | 当子 agent 停止但没有写出其任务书指定的文件时告警 |
| `session-stop.sh` | **每次回复结束时** | 后台完成会话日志记录与子 agent 启动统计。尽管名字叫 session-stop，它每次回复都触发一次，而非每次会话一次。 |

### 上下文韧性

**会话状态文件：**`production/session-state/active.md` 是一个活的检查点。每完成一个重要的里程碑就更新它。遇到任何中断（上下文压缩、崩溃、`/clear`）后，先读这个文件。

**增量写入：**创建多章节文档时，每节在确认后立即写入文件。这样已完成的章节能扛过崩溃和上下文压缩，此前关于已写章节的讨论也可以安全地被压缩掉。

**自动恢复：**`session-start.sh` hook 会自动检测并预览 `active.md`，并且在每次上下文压缩后再次运行，因此当对话被摘要后，检查点会重新出现。

**Sprint 状态跟踪：**`production/sprint-status.yaml` 是机器可读的故事跟踪文件。由 `/sprint-plan`（初始化）和 `/story-done`（状态更新）写入，由 `/sprint-status`、`/next-step` 和 `/story-done`（找下一个故事）读取。这样就不再依赖脆弱的 markdown 扫描。

### 存量项目接入（Brownfield Adoption）

针对已经有一些产物的现有项目：

```
/adopt
```

或做定向处理：

```
/adopt gdds
/adopt adrs
/adopt stories
/adopt infra
```

它会审计现有产物的**格式**（而非是否存在），把缺口分为 BLOCKING/HIGH/MEDIUM/LOW，构建有顺序的迁移计划，并写出 `docs/adoption-plan-[date].md`。核心原则是迁移而非替换——它绝不重新生成已有成果，只填补缺口。

各个 skill 也支持 retrofit 模式：

```
/design-system retrofit design/gdd/combat-system.md
/architecture-decision retrofit docs/architecture/adr-005.md
```

它们会检测哪些章节已存在、哪些缺失，只补缺口。

### 关卡系统

阶段关卡是正式的检查点。运行 `/gate-check` 时传入你正要进入的阶段：

```
/gate-check systems-design       # Concept -> Systems Design
/gate-check technical-setup      # Systems Design -> Technical Setup
/gate-check pre-production       # Technical Setup -> Pre-Production
/gate-check production           # Pre-Production -> Production
/gate-check polish               # Production -> Polish
/gate-check release              # Polish -> Release
```

**结论：**
- **PASS** —— 所有要求均已满足，进入下一阶段
- **CONCERNS** —— 发现了风险；只有在你明确接受后才推进阶段，且被接受的风险会被记录
- **NOT ASSESSED** —— 有必需项无法检查；报告会点名，补齐后重跑即可
- **FAIL** —— 要求未满足，以具体的整改项阻止推进

当关卡通过——或你接受了 CONCERNS 结论中的风险——`project.yaml` 里的 `project.stage` 会被更新（仅在此情况下；FAIL 绝不推进），并镜像到 `production/stage.txt`。在 `standard` 和 `full` 下，阶段驱动状态行和 `/next-step`；在 `minimal` 下，它们改为跟随 brief 与故事。

### 反向文档化

针对存在代码但无设计文档的情况（存量项目接入后很常见）：

```
/reverse-document design src/gameplay/combat/
```

读取现有代码，并据此生成 GDD 格式的设计文档。

---

## 附录 A：Agent 速查

### 「我要做 X —— 该找哪个 agent？」

| 我要…… | Agent | 层级 |
|-------------|-------|------|
| 想出一个游戏创意 | `/brainstorm` skill | -- |
| 设计一个游戏机制 | `game-designer` | 2 |
| 设计具体公式/数值 | `systems-designer` | 3 |
| 设计一个关卡 | `level-designer` | 3 |
| 设计掉落表/经济系统 | `economy-designer` | 3 |
| 构建世界观设定 | `world-builder` | 3 |
| 写对白 | `writer` | 3 |
| 规划故事 | `narrative-director` | 2 |
| 规划 sprint | `producer` | 1 |
| 做创意决策 | `creative-director` | 1 |
| 做技术决策 | `technical-director` | 1 |
| 实现玩法代码 | `gameplay-programmer` | 3 |
| 实现核心引擎系统 | `engine-programmer` | 3 |
| 实现 AI 行为 | `ai-programmer` | 3 |
| 实现多人联机 | `network-programmer` | 3 |
| 实现 UI | `ui-programmer` | 3 |
| 构建开发工具 | `tools-programmer` | 3 |
| 评审代码架构 | `lead-programmer` | 2 |
| 制作 shader / 特效 | `technical-artist` | 3 |
| 定义视觉风格 | `art-director` | 2 |
| 定义音频风格 | `audio-director` | 2 |
| 设计音效 | `sound-designer` | 3 |
| 设计 UX 流程 | `ux-designer` | 3 |
| 编写测试用例 | `qa-tester` | 3 |
| 规划测试策略 | `qa-lead` | 2 |
| 分析性能 | `performance-analyst` | 3 |
| 搭建 CI/CD | `devops-engineer` | 3 |
| 设计数据分析 | `analytics-engineer` | 3 |
| 检查无障碍 | `accessibility-specialist` | 3 |
| 规划长线运营 | `live-ops-designer` | 3 |
| 管理发布 | `release-manager` | 2 |
| 管理本地化 | `localization-lead` | 2 |
| 快速做原型 | `prototyper` | 3 |
| 安全审计 | `security-engineer` | 3 |
| 与玩家沟通 | `community-manager` | 3 |
| Godot 相关帮助 | `godot-specialist` | 3 |
| GDScript 相关帮助 | `godot-gdscript-specialist` | 3 |
| Godot shader 帮助 | `godot-shader-specialist` | 3 |
| GDExtension 模块 | `godot-gdextension-specialist` | 3 |
| Unity 相关帮助 | `unity-specialist` | 3 |
| Unity DOTS/ECS | `unity-dots-specialist` | 3 |
| Unity shader/特效 | `unity-shader-specialist` | 3 |
| Unity Addressables | `unity-addressables-specialist` | 3 |
| Unity UI Toolkit | `unity-ui-specialist` | 3 |
| Unreal 相关帮助 | `unreal-specialist` | 3 |
| Unreal GAS | `ue-gas-specialist` | 3 |
| Unreal 蓝图 | `ue-blueprint-specialist` | 3 |
| Unreal 网络同步 | `ue-replication-specialist` | 3 |
| Unreal UMG/CommonUI | `ue-umg-specialist` | 3 |

### Agent 层级

```
                    creative-director / technical-director / producer
                                         |
          ---------------------------------------------------------------
          |            |           |           |          |        |       |
    game-designer  lead-prog  art-dir  audio-dir  narr-dir  qa-lead  release-mgr
          |            |           |           |          |        |        |
     specialists  programmers  tech-art  snd-design  writer   qa-tester  devops
     (systems,    (gameplay,             (sound)     (world-  (perf,     (analytics,
      economy,     engine,                           builder)  access.)   security)
      level)       ai, net,
                   ui, tools)
```

**升级规则：**如果两个 agent 意见不合，就往上抬。设计冲突找 `creative-director`，技术冲突找 `technical-director`，范围冲突找 `producer`。

---

## 附录 B：斜杠命令速查

### 全部 75 个命令（按类别）

#### 入门与导航（7）

| 命令 | 用途 | 阶段 |
|---------|---------|-------|
| `/start` | 引导式入门，路由到正确的工作流 | 任意（首次会话） |
| `/next-step` | 结合上下文的「我下一步该做什么？」 | 任意 |
| `/project-stage-detect` | 全项目审计以判定当前阶段 | 任意 |
| `/setup-engine` | 配置引擎、锁定版本、设定偏好 | 1 |
| `/adopt` | 存量项目审计与迁移计划 | 任意（已有项目） |
| `/project-settings` | 查看或修改项目配置（rigor、评审模式等） | 任意 |
| `/skill-improve` | 通过「测试—修复—重测」循环改进某个 skill | 任意 |

#### 游戏设计（6）

| 命令 | 用途 | 阶段 |
|---------|---------|-------|
| `/brainstorm` | 协作式创意，附 MDA 分析 | 1 |
| `/map-systems` | 把概念拆解成系统索引 | 1–2 |
| `/design-system` | 引导式逐节撰写 GDD | 2 |
| `/quick-design` | 面向小改动的轻量规格 | 2+ |
| `/review-all-gdds` | 跨 GDD 一致性与设计理论评审 | 2 |
| `/propagate-design-change` | 找出受 GDD 变更影响的 ADR/故事 | 5 |

#### UX 与界面（2）

| 命令 | 用途 | 阶段 |
|---------|---------|-------|
| `/ux-design` | 撰写 UX 规格（界面/流程、HUD、模式） | 3–4 |
| `/ux-review` | 校验 UX 规格的无障碍与 GDD 对齐 | 4 |

#### 架构（4）

| 命令 | 用途 | 阶段 |
|---------|---------|-------|
| `/create-architecture` | 总体架构文档 | 3 |
| `/architecture-decision` | 创建或补全一份 ADR | 3 |
| `/architecture-review` | 校验所有 ADR、依赖排序 | 3 |
| `/create-control-manifest` | 从 Accepted ADR 生成扁平的程序员规则 | 3 |

#### 故事与 Sprint（8）

| 命令 | 用途 | 阶段 |
|---------|---------|-------|
| `/create-epics` | 把 GDD + ADR 转成 epic（一个模块一个） | 4 |
| `/create-stories` | 把单个 epic 拆成故事文件 | 4 |
| `/dev-story` | 实现一个故事——路由到正确的程序员 agent | 5 |
| `/sprint-plan` | 创建或管理 sprint 计划 | 4–5 |
| `/sprint-status` | 约 30 行的 sprint 快速快照 | 5 |
| `/story-readiness` | 校验故事是否可进入实现 | 4–5 |
| `/story-done` | 8 阶段的故事完成评审 | 5 |
| `/estimate` | 工作量估算与风险评估 | 4–5 |

#### 评审与分析（13）

| 命令 | 用途 | 阶段 |
|---------|---------|-------|
| `/design-review` | 按 8 节标准校验 GDD | 1–2 |
| `/code-review` | 架构层面的代码评审 | 5+ |
| `/balance-check` | 游戏平衡公式分析 | 5–6 |
| `/asset-audit` | 资产命名、格式、体积核验 | 6 |
| `/asset-spec` | 单资产视觉规格与 AI 生成提示词 | 5–6 |
| `/content-audit` | GDD 规定内容 vs 已实现内容 | 5 |
| `/consistency-check` | 跨 GDD 的实体与公式不一致扫描 | 2+ |
| `/scope-check` | 范围蔓延检测 | 5 |
| `/perf-profile` | 性能剖析工作流 | 6 |
| `/tech-debt` | 技术债扫描与优先级排序 | 6 |
| `/gate-check` | 正式阶段关卡，结论为 PASS/CONCERNS/NOT ASSESSED/FAIL | 所有阶段转换 |
| `/reverse-document` | 从现有代码生成设计文档 | 任意 |
| `/security-audit` | 安全漏洞审计（存档、网络、输入） | 6 |

#### QA 与测试（9）

| 命令 | 用途 | 阶段 |
|---------|---------|-------|
| `/qa-plan` | 为某个 sprint 或功能生成 QA 测试计划 | 5 |
| `/smoke-check` | 交给 QA 之前的关键路径冒烟测试关卡 | 5–6 |
| `/soak-test` | 长时间连续游玩的浸泡测试方案 | 6 |
| `/regression-suite` | 梳理测试覆盖，找出缺少回归测试的已修 bug | 5–6 |
| `/test-setup` | 搭建测试框架与 CI/CD 流水线 | 3 |
| `/test-helpers` | 生成引擎相关的测试辅助库 | 3–5 |
| `/test-evidence-review` | 对测试文件与人工证据做质量评审 | 5 |
| `/test-flakiness` | 从 CI 日志中找出不稳定的测试 | 5–6 |
| `/skill-test` | 校验 skill 文件的结构与行为正确性 | 任意 |

#### 生产管理（7）

| 命令 | 用途 | 阶段 |
|---------|---------|-------|
| `/milestone-review` | 里程碑进度与 go/no-go | 5 |
| `/retrospective` | sprint 回顾分析 | 5 |
| `/bug-report` | 创建结构化 bug 报告 | 5+ |
| `/bug-triage` | 重新评估未解决 bug 的优先级、严重度与负责人 | 5+ |
| `/playtest-report` | 结构化试玩会话报告 | 4–6 |
| `/cut` | 为做完游戏做削减并列出打磨清单；为卖游戏定冻结日期 | 5–6 |
| `/onboard` | 让新团队成员上手 | 任意 |

#### 发布（6）

| 命令 | 用途 | 阶段 |
|---------|---------|-------|
| `/release-checklist` | 发布前验证 | 6 |
| `/launch-checklist` | 完整的跨部门发布就绪检查 | 7 |
| `/write-changelog` | 自动生成内部更新日志 | 6 |
| `/patch-notes` | 面向玩家的补丁说明 | 6 |
| `/hotfix` | 紧急修复流程 | 7+ |
| `/day-one-patch` | 针对母盘（gold master）之后发现问题的定向补丁 | 7+ |

#### 创意类（4）

| 命令 | 用途 | 阶段 |
|---------|---------|-------|
| `/prototype` | 一个可玩的浏览器游戏，或一个用完即弃的引擎原型 | 1 |
| `/art-bible` | 引导式撰写美术圣经——视觉识别规范 | 1–4 |
| `/vertical-slice` | 生产前做出生产质量的端到端版本 | 4 |
| `/localize` | 字符串抽取与校验 | 6–7 |

#### 团队编排（9）

| 命令 | 用途 | 阶段 |
|---------|---------|-------|
| `/team-combat` | 战斗功能：从设计到实现 | 5 |
| `/team-narrative` | 叙事内容：从结构到对白 | 5 |
| `/team-ui` | UI 功能：从 UX 规格到打磨后的实现 | 5 |
| `/team-level` | 关卡：从布局到布景完成的遭遇战 | 5 |
| `/team-audio` | 音频：从方向到落地的音频事件 | 5–6 |
| `/team-polish` | 协同打磨：性能 + 美术 + 音频 + QA | 6 |
| `/team-release` | 发布协调：构建 + QA + 部署 | 7 |
| `/team-live-ops` | 长线运营规划：赛季活动、战斗通行证、留存 | 7+ |
| `/team-qa` | 完整 QA 周期：策略、执行、覆盖、签核 | 6–7 |

---

## 附录 C：常见工作流

### 工作流 1：「我刚上手，还没有游戏想法」

```
1. /start (routes you based on where you are)
2. /brainstorm (collaborative ideation, pick a concept)
3. /setup-engine (pin engine and version)
4. /design-review on concept doc (optional, recommended)
5. /map-systems (decompose concept into systems with deps and priorities)
6. /gate-check systems-design (verify you're ready for Systems Design)
7. /design-system per system (guided GDD authoring)
```

> 步骤说明：1）`/start` 根据你的现状做路由；2）`/brainstorm` 协作创意并选定概念；3）`/setup-engine` 锁定引擎与版本；4）对概念文档跑 `/design-review`（可选但推荐）；5）`/map-systems` 把概念拆成带依赖和优先级的系统；6）`/gate-check systems-design` 确认你可以进入系统设计；7）逐个系统跑 `/design-system` 撰写 GDD。

### 工作流 2：「我有设计稿，想开始写代码」

```
1. /design-review on each GDD (make sure they're solid)
2. /review-all-gdds (cross-GDD consistency)
3. /gate-check technical-setup
4. /create-architecture + /architecture-decision (per major decision)
5. /architecture-review
6. /create-control-manifest
7. /art-bible (sections 1–4 now) + /test-setup + /ux-design accessibility + /ux-design patterns
8. /gate-check pre-production
9. /ux-design per key screen + /ux-review
10. /vertical-slice (recommended before committing to epics)
11. /create-epics layer: foundation + /create-stories [slug] (define epics, break into stories)
12. /sprint-plan new
13. /gate-check production
14. /story-readiness -> implement -> /story-done (story lifecycle)
```

> 步骤说明：先逐一校验 GDD 并做跨 GDD 一致性检查，过关卡后做架构与 ADR，再出控制清单；补齐美术圣经前 4 节、测试框架、无障碍与交互模式库并过预生产关卡；然后做关键界面 UX 规格和垂直切片，拆 epic 与故事、排首个 sprint、过生产关卡，最后进入「就绪校验 → 实现 → 完成评审」的故事循环。

### 工作流 3：「我需要在生产中期加一个复杂功能」

```
1. /design-system or /quick-design (depending on scope)
2. /design-review to validate
3. /propagate-design-change if modifying existing GDDs
4. /estimate for effort and risk
5. /team-combat, /team-narrative, /team-ui, etc. (appropriate team skill)
6. /story-done when complete
7. /balance-check if it affects game balance
```

> 步骤说明：按范围选 `/design-system` 或 `/quick-design`，用 `/design-review` 校验；若改动了既有 GDD 就跑 `/propagate-design-change`；用 `/estimate` 估工作量与风险；调用对应的 team skill 并行推进；完成后走 `/story-done`；如果影响平衡再跑 `/balance-check`。

### 工作流 4：「生产环境出问题了」

```
1. /hotfix "description of the issue"
2. Fix is implemented on hotfix branch
3. /code-review the fix
4. Run tests
5. /release-checklist for hotfix build
6. Deploy and backport
```

> 步骤说明：用 `/hotfix` 描述问题，修复在 hotfix 分支完成，跑 `/code-review` 与测试，用 `/release-checklist` 检查热修复构建，然后部署并回合主干。

### 工作流 5：「我有一个现有项目，想接入这套系统」

```
1. /start (choose Path D -- existing work)
2. /project-stage-detect (determines current phase)
3. /adopt (audits existing artifacts, builds migration plan)
4. /design-system retrofit [path] (fill GDD gaps)
5. /architecture-decision retrofit [path] (fill ADR gaps)
6. /gate-check at appropriate transition
```

> 步骤说明：`/start` 选路径 D，`/project-stage-detect` 判定当前阶段，`/adopt` 审计现有产物并给迁移计划，然后用 retrofit 模式补 GDD 与 ADR 的缺口，最后在对应的阶段转换处跑 `/gate-check`。

### 工作流 6：「开始一个新 sprint」

```
1. /retrospective (review last sprint)
2. /sprint-plan new (create next sprint)
3. /scope-check (ensure scope is manageable)
4. /story-readiness per story before pickup
5. Implement stories
6. /story-done per completed story
7. /sprint-status for quick progress checks
```

> 步骤说明：先回顾上个 sprint，再建新 sprint，检查范围是否可控，逐故事做就绪校验后实现，每个故事完成后跑 `/story-done`，随时用 `/sprint-status` 看进度。

### 工作流 7：「把游戏发出去」

```
1. /tech-debt (decide what's acceptable at launch)
2. /security-audit (the release gate reads the newest report)
3. /localize qa for every language you ship
4. /release-checklist all
5. /write-changelog and /patch-notes (drafts; /team-release finalizes them)
6. /gate-check release (verify Polish is complete and the game is ready to release)
7. /launch-checklist (full cross-department validation)
8. /team-release (coordinate the release)
9. Ship!
10. /hotfix if anything breaks post-launch
11. Post-mortem after launch stabilizes
```

> 步骤说明：先判断哪些技术债可带上线，跑安全审计，对每种发行语言做本地化 QA，跑发布检查清单，起草更新日志与补丁说明，过发布关卡后做跨部门发布就绪检查，再由 `/team-release` 协调发布；上线后如有问题走 `/hotfix`，稳定后做复盘。

### 工作流 8：「我迷路了 / 不知道下一步做什么」

```
1. /next-step (reads your phase, checks artifacts, tells you what's next)
2. If /next-step doesn't help: /project-stage-detect (full audit)
3. If stage seems wrong: /gate-check at the transition you think you're at
```

> 步骤说明：先跑 `/next-step`；如果它没能帮到你，用 `/project-stage-detect` 做全项目审计；如果判定出的阶段明显不对，就在你认为所处的那次转换上跑 `/gate-check`。

---

## 用好这套系统的建议

1. **永远先设计，再实现。**这套 agent 系统的前提是：代码之前先有设计文档。agent 会不断引用 GDD。

2. **横跨多领域的功能交给 team skill。**不要自己去协调 4 个 agent——让 `/team-combat`、`/team-narrative` 等去处理编排。

3. **信任规则系统。**当规则标出了你代码里的问题，就去修。规则里凝结的是来之不易的踩坑经验（数据驱动取值、delta time、无障碍等）。

4. **主动压缩上下文。**上下文用到约 65–70% 时就压缩或 `/clear`。你在 `active.md` 里的检查点会存活下来，`session-start.sh` 之后会再次展示它。不要等到撞上限。

5. **用对层级的 agent。**不要让 `creative-director` 去写 shader，也不要让 `qa-tester` 做设计决策。层级的存在是有原因的。

6. **不确定时跑 /next-step。**它读取你真实的项目状态，告诉你唯一最重要的下一步。

7. **把设计交给程序员之前先跑 `/design-review`。**这能在早期发现规格不完整的部分，省下返工。

8. **每完成一个重要功能就跑 `/code-review`。**在架构问题扩散之前抓住它。

9. **先原型验证高风险机制。**对一个根本行不通的机制，一天的原型可以省下一周的生产。

10. **让 sprint 计划保持诚实。**经常用 `/scope-check`。范围蔓延是独立游戏的头号杀手。

11. **用 ADR 记录决策。**未来的你会感谢现在的你记录了「为什么这么做」。

12. **严格使用故事生命周期。**领取前 `/story-readiness`，完成后 `/story-done`。这能尽早发现偏差，让流水线保持诚实。

13. **尽早且频繁地写入文件。**增量地逐节写入，意味着你的设计决策能扛过崩溃和上下文压缩。记忆在文件里，不在对话里。

> （注：部分内容由豆包 AI 生成）