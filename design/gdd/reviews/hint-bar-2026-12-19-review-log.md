# Review Log: hint-bar-2026-12-19.md

## Review — 2026-12-19 — Verdict: APPROVED
Review mode: solo · Workflow: minimal
Scope signal: S
Specialists: none (solo mode)
Blocking items: 0 | Recommended: 5
Summary: 独立看图并走 Godot AI MCP 实机后，主人说的「引导条在草原上看不清」成立：开局行动句已有深色底板和暖金边，能读；近田绿字 `hint_text`、Spawn 按 E 的黄字短消息、播种后的绿字与黄字、菜市场橙土和堆山草地/土路上的绿字都没有底板，对比大约 1.3–2.6:1。规格把这三处收成同一套 `HUD_BACKDROP`、1 px 暖金边、浅暖白/`hint_text` 与可保留的黄字短消息，并写明不改句子全文、出现时机、近田半径 `< 32`、Spawn 不播种、Spawn 按 T 不过夜。锁定项都还在。workflow 为 minimal，缺 8 节 GDD 章节不作为失败理由。本次不改规格正文、GDD 和代码。
Prior verdict resolved: First review

### Completeness
workflow 为 `minimal`，本文件是 quick-spec，不要求 8 节 GDD。`gdd-structure-check.sh` 报 PRESENT: Acceptance Criteria；ABSENT: Overview, Player Fantasy, Detailed Rules, Formulas, Edge Cases, Dependencies, Tuning Knobs。按任务约定视为预期，不据此判失败。本文自有 Change Summary、Motivation、Design Delta、New Rules / Values §1–§8、Affected Systems、Acceptance Criteria。

本工作区分支 `dev/1.0.0`。规格提交为 `4e739a0`，审核时 HEAD 为 `93c8034`。审核状态仍是待审。未改 `feat/ux-feel` 三项体验规格，也未改 `/Users/lespark/orca/workspaces/Duishancun/turbot` 与 `/Users/lespark/项目/Duishancun-ux-feel`。

新鲜度：`RECEIPT: NONE`，目标规格为 NEW，故做全文审核。

### Dependency Graph
本文无 GDD 式 Dependencies 节。点名对照文件均存在：
- ✓ design/gdd/hud-feedback.md
- ✓ design/art/opening-guidance-visual-2026-12-19.md
- ✓ design/quick-specs/opening-guidance-2026-12-19.md
- ✓ design/quick-specs/rain-anim-2026-12-19.md
- ✓ design/quick-specs/plot-feel-2026-12-19.md
- ✓ design/quick-specs/audio-bgm-2026-12-19.md
- ✓ design/game-brief.md
- ✓ design/gdd/crop-item-data.md
- ✓ design/gdd/movement-interaction.md
- ✓ design/narrative/world-rules.md
- ✓ design/narrative/narrative-brief.md
- ✓ src/main/main.gd（`_draw_hud()`、`HUD_BACKDROP`、`HINT_TEXT`、开局行动句底板）
- ✓ src/world/farm_world.gd（`hint_text()`）
- ✓ production/qa/evidence/opening-guidance/01-spawn.png
- ✓ production/qa/evidence/opening-guidance/05-near-plot.png
- ✓ production/qa/evidence/playthrough-2026-12-19/02-near-plot.png

### Registry Values
检索了 registry 全部 `name` 及作物名、地力、肥力等键。本文点到「白菜」「3文」「3天熟」「肥力3」，与 `design/registry/entities.yaml` 的白菜 `seed: 3`、`days: 3`，以及 `design/gdd/crop-item-data.md`、`data/config.json` 一致。近田半径 `< 32`、短消息约 3.5 秒与已通过的开局规格和 `MESSAGE_SECONDS` 一致。未发现改写注册表数值。

### 独立看图与实机
对照图均为 1280×720。Godot AI MCP 连着已打开的堆山村编辑器；观察后已 `project_manage stop`，编辑器仍开着。MCP 窗口抓帧是 2890×1626，构图仍按 1280×720 视口。

1. **开局行动句。** `01-spawn.png` 与 MCP 新开一局：人在 Spawn，只有一条「WASD 走到褐色的地里，按 E 播种。」浅暖白字在深色底板上，有暖金边。抽到字色约 `(248, 238, 209)`、底板约 `(43, 64, 19)`，对比约 9.8:1。Spawn 时底栏上方没有 `hint_text`。
2. **近田播种提示。** `05-near-plot.png`、`02-near-plot.png`、`/tmp/hint-bar-look/03-near-plot.png` 与 MCP 站到西田 Plot01（距田心 8）：开局句已消失。绿字「按 E 播种 白菜（3文，-1体力，3天熟｜肥力3）」没有底板，压在南排和草地上。字色约 `(130, 207, 101)`，草地约 `(113, 170, 52)`，对比约 1.5:1。
3. **Spawn 按 E 的短消息。** `/tmp/hint-bar-look/02-spawn-e.png` 与 MCP：黄字「走近农田、堆山、水井、我家或大平镇菜市场再按 E。」没有底板，压在南排上。开局行动句仍在。
4. **播种后两条同时在。** `/tmp/hint-bar-look/04-after-plant.png` 与 MCP：绿字浇水提示和黄字「播下白菜（-3文，-1体力）。」都没有底板，压在南排一带。
5. **菜市场与堆山。** `/tmp/hint-bar-look/05-market-sell.png`、MCP 站在 `SellPoint`：绿字贴在橙色土地上。`07-mountain-forage.png`、MCP 站在竹采集点：绿字同时贴着深绿草地和浅色土路，土路上对比约 1.3:1。
6. **代码对得上。** `_draw_hud()` 在 `NONE` 下用 `HINT_TEXT = Color(0.60, 1.0, 0.65)` 画 `hint_text`，短消息用 `Color.YELLOW`，两处都没有底板。开局行动句已用 `HUD_BACKDROP`、`#fff6d8`、`#f0c14a`、左右 8、上下 4。雨丝先画、HUD 后画。

半透明 `Color(0, 0, 0, 0.62)` 叠在草地、菜市场橙土、堆山草地上后，浅暖白或黄字对合成底板的对比都高于 9:1，规格第 4 条 4.5:1 做得到。

### 锁定项
- 不改任何句子全文：§8 与 No regression 写明。
- 不改出现时机、近田半径 `< 32`、Spawn 不播种、Spawn 按 T 不过夜：§8 写明。
- 开局行动句仍是「WASD 走到褐色的地里，按 E 播种。」
- 未并进 feat/ux-feel 三项体验规格。
- 审核通过前不改 GDD、不改代码：文首与 GDD Update Required 写明本次待审不动那些文件。本次审核也未改。

### Required Before Implementation
无。

### Recommended Revisions
1. [RECOMMENDED] §6 / §7：南排贴底栏时，开局镜头下南排底边距底栏上沿只剩约 3 px，近田后约 25 px。一块带内边距的底板勉强能塞进近田后的缝，两块叠放塞不进。§7 要求两条同时出现且底板不重叠、不进禁挡，但没有写两块怎么分槽。实现时按禁挡找空位即可；若再改规格，宜写明一块停在田块外侧、另一块错开。
2. [RECOMMENDED] §4：对比写「字色和它底下那块底板」，没有写按截图像素取样，还是按不透明色值。半透明底板会透出草地。宜写明在 1280×720 截图上取字心和底板像素。
3. [RECOMMENDED] Acceptance Criteria「No regression」写了 Spawn 不播种，没有写 Spawn 按 T 不过夜。§8 已锁定，验收宜补上。
4. [RECOMMENDED] 已通过的雨丝规格要求雨天仍能读 `hint_text`、短消息、开局行动句。本文补底板后应仍满足；宜补一条雨天静帧，三处都在底板上且能读完。
5. [RECOMMENDED] 菜市场现行 `hint_text` 比播种句更长。宜写明单行画完、右缘不裁切；画不下时只许加宽底板，不许改句子。

### Specialist Disagreements
solo 模式，未召专项代理。

### Scope Signal
Rough scope signal: S（producer should verify before sprint planning）

### Verdict: APPROVED（通过）

Findings:
- [RECOMMENDED] §6 / §7: 南排贴底栏时两块底板的分槽未写死。
- [RECOMMENDED] §4: 对比取样是截图像素还是色值未写明。
- [RECOMMENDED] Acceptance Criteria: No regression 未写 Spawn 按 T 不过夜。
- [RECOMMENDED] Acceptance Criteria: 未补雨天静帧可读。
- [RECOMMENDED] §5: 菜市场长句是否单行画完未写明。
Reviewed-Content-Hash: design/quick-specs/hint-bar-2026-12-19.md f8ab17ef266d352ebe7fd28ca23a2d0647a23095
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/hud-feedback.md b3ac8944feb6a59ebe9c0405c2369f84f18938ce
Reviewed-Content-Hash: design/game-brief.md 85b2429063975f82a7d96035604e27bdf812aefb
Reviewed-Content-Hash: design/art/opening-guidance-visual-2026-12-19.md 1eb553ab183261bc502ea9eb64a809dcdcd80a4e
Reviewed-Content-Hash: design/quick-specs/opening-guidance-2026-12-19.md 2206b22d3633cd0503008afbf15071719f6c3494
Reviewed-Content-Hash: design/quick-specs/rain-anim-2026-12-19.md 9c8d3f9ddc0240c897bb3bf684483461a7f0791c
Reviewed-Content-Hash: design/quick-specs/plot-feel-2026-12-19.md e1627a0b8b39ea58fd811547b3071168ceeee507
Reviewed-Content-Hash: design/quick-specs/audio-bgm-2026-12-19.md 84f01f4a5012b11166464405c666c27a25dcdd42
Reviewed-Content-Hash: design/narrative/world-rules.md 39a121c5390eace5b795ea231ad2fe901af41bde
Reviewed-Content-Hash: design/narrative/narrative-brief.md 94780edceb8fab03172f0fe46738e4878f6791ff
Reviewed-Content-Hash: design/gdd/crop-item-data.md f3ba66184d4e93e3abf4674d3368a0b2295853e6
Reviewed-Content-Hash: design/gdd/movement-interaction.md fe590ba7a0a4ac37542ec6b36d6998056bca6432
