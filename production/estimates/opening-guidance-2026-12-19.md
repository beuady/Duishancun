# Task Estimate: 开局引导实现
Generated: 2026-12-19

### Task Description
在 `dev/1.0.0` 上实现开局轻引导：收起开局抢焦点的字，留下一条行动句「WASD 走到褐色的地里，按 E 播种。」，并按已通过的玩法规格与视觉规格画出西田北排描边、向下箭头和分步露出。不改玩法数值、互动半径、Spawn 规则，也不做先补地。

### Complexity Assessment

| Factor | Assessment | Notes |
|--------|-----------|-------|
| Systems affected | HUD 显示、开局提示状态、地块世界层绘制、步行输入回调 | 玩法判定保持只读；农耕、体力、米缸、市场数值不改 |
| Files likely modified | 3–5 | 见下方关键文件；`farm_world.gd` 以只读查询为主 |
| Size of affected files | 1068 non-blank lines; 192 branch lines | Grep 计数：`main.gd` 947/169，`player.gd` 113/22，`plot_overlay.gd` 8/1。branch lines 只近似复杂度 |
| New code vs modification | 约 40% 新绘制与状态 / 60% 改现行 HUD 与消失条件 | 现行三行目的、黄字键位、走路即消失都要换成新规则 |
| Integration points | 8 | HUD、步行、地块层、院内面板、首次播种、过夜战报、R 重开、结局面板 |
| Test coverage needed | High | `qa.level` 为 minimal，不强制单元测试；玩家可见改动必须按规格重拍 1280×720 证据 |
| Existing patterns available | Partial | 即时模式 HUD、`nearest_plot_index`、院内面板开闭已有；镜头跟随下的屏幕安全区摆放、慢呼吸、同帧收起三层引导是新做法 |

**Key files likely affected:**
- `src/main/main.gd` -- 开局行动句、顶栏第二行暂隐、底栏键位晚露、三行目的盒作废、黄字整行键位不再当引导、院内面板期间藏引导、红砖楼短句、R 重开后重新引导、结局上不叠行动句
- `src/world/player.gd` -- 现行 WASD 一走就调用 `dismiss_opening_hints()`，必须改成走路不结束开局引导
- `src/world/plot_overlay.gd` -- 若把暖金描边和 `(5, 10)` 箭头画在世界层，由此转发；也可仍由 `main.gd` 的 `draw_plots` 画
- `src/world/farm_world.gd` -- 预计不改判定。实现可读 `daily_report`、`nearest_plot_index`、地块是否已播种；开局长句仍由 `reset()` 写入，HUD 负责开局不画
- 可选新文件 `src/main/opening_guidance.gd` -- 若把引导状态从 `main.gd` 拆出
- 可选资产 `ui_guide_chevron_down_16.png` -- 视觉规格允许先用画布画 16×16 箭头，不强制立刻进最终 PNG

对照现行代码（实现前）：
- 开局 `_reset()` 仍弹出黄字「WASD移动 | E互动……」，并设 `_show_opening_hints = true`
- `_draw_opening_hints()` 仍画左上三行目的；`player.gd` 走路、`main.gd` 按 E / 按 T 都会立刻关掉
- `_draw_hud()` 仍始终画 `daily_report` 与底栏 `CONTROLS_HINT`
- 西田北排 `(6, 10)`、`(8, 10)` 对应 `FieldWest` 的 Plot00 / Plot01，世界中心分别是 `(104, 168)`、`(136, 168)`，与视觉规格一致

### Effort Estimate

| Scenario | Days | Assumption |
|----------|------|------------|
| Optimistic | 2.5 | 行动句、描边、箭头一次落在规格坐标上；截图一轮通过；不补「按 T 回家过夜」 |
| Expected | 3.5 | 正常节奏，摆放与禁挡改一轮，截图补拍一轮，含一次实现复审 |
| Pessimistic | 5 | 走路安全区反复挡田或挡南排；HUD 建议项在验收时被当成缺口；「同一帧」收起需要连拍 |

**Recommended budget: 3.5 days**

### Confidence: Medium

玩法规格 `4acf250`、视觉规格 `4d703fd` 已复审通过，brief / HUD / 互动文档已同步，HUD 复审记录提交为 `5e81ea9`。做法已定为轻引导，核心句子、结束条件和视觉落点都已写死，所以不是 Low。把握停在 Medium，是因为：走路时行动句要自己找安全区；视觉 AC 要 1280×720 多机位截图加慢呼吸连拍；HUD 复审仍有未写入 AC 的建议项；仓库没有 `tests/`，也没有一份按实际人日回填的 HUD 类 story 速度。

### Risk Factors

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|------------|
| 行动句在走路时找不到「不挡北排、不挡南排、不进底栏」的安全区 | 中 | 高 | 实现时按视觉规格 §3.3 先保住北排和南排；开局机位先对 S0，再拍 S3 |
| HUD 开局 AC 未写「贴西田旁、不挡西田北排」 | 高 | 中 | 位置与禁挡以视觉规格 §3.3 和 AC-V5、AC-V12 为准，本次估算不改文档 |
| HUD AC 未单列 Spawn 按 E / 按 T 后行动句仍在，也未单列首次播种后底栏键位恢复 | 高 | 中 | 实现与验收同时对照玩法规格 AC-5、AC-8 和视觉规格 AC-V18、AC-V19 |
| 关面板与按 R 的 HUD AC 覆盖不全 | 中 | 中 | 关面板对照玩法 AC-13、视觉 AC-V21；按 R 对照玩法 AC-10、视觉 AC-V20，并重核开局第一眼 |
| `MARKET` 状态未写开局引导未结束时行动句是否仍画 | 低 | 中 | 第 1 天未播种就走到大平镇的路径少见；实现时按「引导未结束且不在结局上」处理，并记入风险，不改文档 |
| `stamina-day-cycle.md` 仍写顶栏次行显示 `daily_report` 全文 | 高 | 低 | 实现以已同步的 `hud-feedback.md` 与玩法规格为准：开局不画第 1 天开局长句，过夜后仍画结算战报 |
| 视觉规格仍未写「按 T 回家过夜」若保留时的摆放 | 中 | 中 | 本预算按不做这句估算。若实现时要留，须先补视觉摆放，否则另加约 0.5 天且容易另起一套 |
| 近田 / 关面板「同一帧」收起或恢复，单张静帧不够判定 | 中 | 中 | 按视觉复审建议，必要时补近田瞬间与关面板瞬间的连拍；预算已含一轮补拍 |
| 工程没有减弱动效开关 | 高 | 低 | 先做 1.2 秒慢呼吸；规格里的减弱动效分支可留空实现，不挡主路径 |
| 无自动化测试，旧 `opening-hints` 证据不能沿用 | 高 | 中 | 按玩法 S0–S11 与视觉 V-breath、V-yard-open 重拍到 `production/qa/evidence/opening-guidance/` |

### Dependencies

| Dependency | Status | Impact if Delayed |
|-----------|--------|-------------------|
| 玩法规格 `design/quick-specs/opening-guidance-2026-12-19.md`（`4acf250`，复审 APPROVED） | 已通过 | 无规格则不能开工 |
| 视觉规格 `design/art/opening-guidance-visual-2026-12-19.md`（`4d703fd`，复审 APPROVED） | 已通过 | 焦点、描边、箭头、行动句摆放无验收依据 |
| brief / HUD / 互动文档同步；HUD 复审 APPROVED（`5e81ea9`） | 已完成 | 实现时若仍对照旧 First minute，会同时出现两套开局文案 |
| 现行 `src/main/main.gd` 开局 HUD、行动句、三行目的、底栏键位 | 已对照 | 不改这些入口就无法收起旧引导 |
| 先补地工作（其他工作区） | 不在本次范围 | 本次估算与实现都不做先补地，也不改那些工作区 |

### Suggested Breakdown

| # | Sub-task | Estimate | Notes |
|---|----------|----------|-------|
| 1 | 改引导状态：走路 / Spawn 按 E 或 T / 选种 / 开关院内面板都不结束；近田或首次播种先到则结束；R 重开再出现 | 0.5 days | 先废止 `player.gd` 与 E/T 上的立刻 `dismiss_opening_hints()` |
| 2 | 收起开局长句、三行目的、黄字整行键位、开局底栏键位；首次播种后恢复底栏键位 | 0.5 days | 顶栏第一行、背篓行、米缸 `4/4` 够吃必须留下 |
| 3 | 画行动句、西田北排暖金描边、`(5, 10)` 向下箭头和 1.2 秒慢呼吸；走路时守安全区 | 1 day | 描边只框 Plot00 / Plot01；禁止复用近身黄框 |
| 4 | 红砖楼短句按先到时机出现；院内面板打开时藏引导、关闭后按条件恢复 | 0.5 days | 短句不得恢复左上三行盒，也不得被院内面板盖住 |
| 5 | 按 S0–S11、V-breath、V-yard-open 实机截图并修摆放 | 1 day | 旧 `production/qa/evidence/opening-hints/` 不能沿用 |
| | **Total** | **3.5 days** | 与 Expected 一致 |

### Notes and Assumptions
- 范围只估开局引导实现。不改玩法数值、互动半径、Spawn 规则。不做先补地。不改代码、规格、brief 或 GDD；本文只记录估算。
- HUD 复审建议项列入风险，本次估算不改文档：开局 AC 未写贴西田旁；未单列 Spawn 按 E/T 与首次播种后键位恢复；关面板与按 R 的 AC 覆盖不全；`MARKET` 状态未写行动句；`stamina-day-cycle` 仍写顶栏次行 `daily_report` 全文；视觉规格仍未写「按 T 回家过夜」若保留时的摆放。
- 实现默认不做「按 T 回家过夜」这一句。玩法规格写的是「若保留」；视觉规格尚未给摆放。
- 箭头优先用画布绘制，不把最终 PNG 算进必做范围。
- `farm_world.gd` 的开局 `daily_report` 字符串可以继续生成，由 HUD 决定开局不画。这样不必为引导去改过夜结算。
- 首次播种可用「本局是否已有地块 `crop_index >= 0`」只读判断，不必改 `plant_at` 的扣费与拒绝。
- 仓库有 `production/sprints/sprint-001.md`：003、004 的 Estimate 为 M，冲刺表按约 1 天计。那两则是库存与卖价逻辑，不是 HUD 视觉与多机位截图。本估算只把它们当作「一人日能量级」的弱参照，没有按实际完成人日校准。
- 仓库没有 `tests/` 目录。`project.yaml` 未写 `qa.level`，冲刺记录写明 `qa.level` 为 minimal。截图证据仍按 coding standards 要求保留。
- Grep 未能计数的文件：无。本次没有把二进制截图算进规模。
- 本任务小于 10 天，不必先拆 story 才能开工；若排进冲刺，仍建议按上面 5 步验收。
- 下一步若要排期：在已有 sprint 计划上执行 `/sprint-plan update`；当前默认最小流程也可以把本项补进 brief 的 build order。本次不改那些文档。
