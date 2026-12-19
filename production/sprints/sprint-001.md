# Sprint 001 — 2026-12-17 to 2026-12-23

> PR-SPRINT skipped — Solo mode.
> 无 milestone defined — planning against the story backlog alone.
> 无 risk register — risks assessed from the sprint contents only.
> QA Plan: `production/qa/qa-plan-sprint-001-2026-12-17.md`（本轮已按 [A] 生成，实现开始前阅读）

## Sprint Goal

把 brief Build order 第 2 步做进可玩的一局：背篓里的速生菜隔天变蔫，同一种菜卖多了跌价、隔夜向基础价回涨。

## Goal Prerequisites

| Needed to show the goal | Status |
|-------------------------|--------|
| 主场景可启动：`project.godot` 的 `run/main_scene` 指向 `src/main/main.tscn` | exists |
| 米缸与背篓拆分、按作物卖菜（`src/food/rice_jar.gd`、`src/world/farm_world.gd` 的背篓、`src/main/main.gd` 的卖菜面板） | exists |
| 背篓上限、速生菜隔天变蔫、卖价减半与 HUD 可辨认 | built by 003 |
| 分作物压价、过夜回涨、卖之前看得见当前价 | built by 004 |

没有缺失的前置。变蔫和压价本身由本冲刺的两则 story 实现。story 002 的运行时代码已经在工程里，它的 story 文件仍是 In Progress，见 Risks。

## Capacity

- Total days: 5（一人。窗口是 2026-12-17 周四至 2026-12-23 周三，计入周四、周五、周一、周二、周三）
- Buffer (20%): 1 day
- Available: 4 days
- 承诺：2 days。003 与 004 的 Estimate 都是 M（约 1 天）。可用容量里剩下的 2 天不另排 story。`story_granularity` 为 coarse（2–4 则），主人指定只排这两则。

## Tasks

### Must Have (Critical Path)

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| 003 | 库存会变：背篓上限与速生菜变蔫 | gameplay-programmer | 1 | story 002（In Progress，不在本表） | 背篓默认上限 24，满则拒绝收获并提示先卖、先吃或先加工；速生菜（红苔菜、蒜苗）隔一天变蔫且卖价减半；变蔫仍可吃，食物值 −1、最低 1；米缸不腐坏也不可卖；蔫在背篓与 HUD 上可辨认；保鲜只在过夜推进，重开清零 |
| 004 | 市场会压价：卖多了跌价、隔天回涨 | gameplay-programmer | 1 | story 002（In Progress，不在本表）。变蔫半价由 003 实现，本 story 不重做 | 每种作物有基础价；同一周期每卖 1 份，该作物收购价按基础价 −8%，下限为基础价的 40%；作物之间互不影响；过夜向基础价回涨一档（+20% 基础价）直到恢复；赶集日 1.6x 叠在压价之后，不取消压价；卖菜界面在卖之前显示当前价；一次卖光同一种的净入低于换样或分天卖 |

未排入、仍为 Ready 的 story：005 地会累、006 余粮加工、010 家园进阶。它们属于 Build order 第 3 步及之后。

### Should Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| — | 无 | — | — | — | — |

### Nice to Have

| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| — | 无 | — | — | — | — |

## Carryover from Previous Sprint

| Task | Reason | New Estimate |
|------|--------|-------------|
| 无 | 没有上一份 sprint | — |

## Risks

| Risk | Probability | Impact | Mitigation |
|------|------------|--------|------------|
| story 002、007、008、009 仍是 In Progress，不在本冲刺任务表内 | 高 | 中 | 不把它们的剩余工作算进这 2 天承诺。003 与 004 都依赖 002；002 未 Complete 时，`/dev-story` 会先问是否继续。007–009 在改地图，和本表的库存、价格改动分开看 |
| 003 的变蔫半价和 004 的压价叠在同一卖价上 | 中 | 中 | 先做 003。004 只改市场价；半价乘在当日市场价之后，不在 004 里重做 |
| `qa.level` 为 minimal，本冲刺不要求自动化测试 | 高 | 中 | QA 计划改用手测清单。数字（24、−8%、40%、+20%、1.6x）靠手测对 |
| 无 milestone、无 risk register | — | 低 | 计划只对着 Ready story 与 brief 的 Build order |

## Dependencies on External Factors

- 无外部依赖。Godot 4.7.2 已在 `project.yaml` 钉住。
- 内部前置是 story 002 的米缸/背篓拆分与按作物卖菜。代码已在主场景里，story 状态仍是 In Progress。

## Definition of Done for this Sprint

> `qa.level` 为 minimal：QA 计划豁免自动化测试文件和 `/smoke-check` 门禁。下面两条因此改为建议，不挡住故事关闭：「Logic/Integration 有通过的单元或集成测试」「Smoke check passed」。其余条目仍有效。

- [ ] All Must Have tasks completed
- [ ] All tasks pass acceptance criteria
- [ ] QA plan exists (`production/qa/qa-plan-sprint-001-2026-12-17.md`)
- [ ] All Logic/Integration stories have passing unit/integration tests（本冲刺为建议项）
- [ ] Smoke check passed (`/smoke-check sprint`)（本冲刺为建议项）
- [ ] QA sign-off report: APPROVED or APPROVED WITH CONDITIONS (`/team-qa sprint`)
- [ ] No S1 or S2 bugs in delivered features
- [ ] Design documents updated for any deviations
- [ ] Code reviewed and merged
