# Review Log: opening-guidance-visual-2026-12-19.md

## Review — 2026-12-19 — Verdict: NEEDS REVISION
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 2 | Recommended: 5
Summary: 视觉规格把开局焦点收到西田北排，规定减字、一条行动句、暖金描边与向下箭头，并写了南排、屋门、米缸、腌菜缸、水井的禁挡；不改 Spawn 规则与半径 32/18，也不做教程对话。镜头换算与南排底边 `y = 621`、底栏上沿 `y = 624` 能对上 `play-south-camera` 证据。阻塞在两处：§1.1 把 `(8, 10)` 与 `(10, 10)` 都写成距 Spawn `50.596` 且称为最近可种格，实测 `(10, 10)` 为 `67.882`，与 Spawn 等距最近的是 `(6, 10)` 与 `(8, 10)`；玩法 §1.4「可以收起」与本文 §4.1 必须消失未对齐。workflow 为 minimal，缺 8 节 GDD 章节不作为失败理由。
Prior verdict resolved: First review

### Completeness
workflow 为 `minimal`，本文件是视觉规格，不要求 8 节 GDD。`gdd-structure-check.sh` 报 8 节均 ABSENT，按任务约定视为预期，不据此判失败。本文自有 §0–§6，含焦点、文字层、指示、收起、验收与待确认。

### Dependency Graph
本文无 GDD 式 Dependencies 节。点名对照文件均存在：
- ✓ design/quick-specs/opening-guidance-2026-12-19.md（提交 `ed783a6`）
- ✓ design/game-brief.md
- ✓ design/gdd/world-map.md
- ✓ design/gdd/hud-feedback.md
- ✓ design/gdd/movement-interaction.md
- ✓ production/qa/evidence/play-features-full/01-spawn-empty.png（1280×720）
- ✓ production/qa/evidence/play-south-camera/results.md

### Registry Values
检索了 registry 全部 `name` 及数值键。本文出现「白菜」「糙米」「肥力 3」「米缸 4/4」，与注册表白菜、地力上限 `3` 及开局配置一致。未改作物价、天数、口粮值。

### 对照结论（任务指定项）
- 两份规格：行动句语义、WASD 不提前关引导、近田后地块黄框与播种提示接手、红砖楼第一眼不出现，与玩法规格同向。行动句是否带 WASD，本文交给玩法规格拍板，并按较长句预留宽度。收起时机：本文 §3 / §4.1 写近田后行动句、描边、箭头必须消失；玩法 §1.4 仍写「可以收起」。
- 玩法数值、互动半径、Spawn 规则：文首与 §4.4 写明不改。开局距 `(8, 10)` / `(10, 10)` 均 `≥ 32`，不得画近身黄框，与「Spawn 按 E 不播种」一致。
- 完整教程 / NPC 对话：§2.2 不做对话框、全屏说明、头顶气泡。符合 brief Out of scope。
- 引导层是否挡南排、屋门、米缸、腌菜缸、水井：按本文给出的开局坐标，箭头落在西田北排东侧草地约 `(552, 405)`，行动句在北排顶边 `y = 381` 之上、左缘约 `x = 540`。水井开局屏幕约占 `x ∈ [336, 480)`、`y ∈ [285, 381)`；屋门、米缸、腌菜缸在院子更上方；南排底边 `y = 621`。规格坐标本身不压这些点。AC-V12 至 AC-V14 可在实现后的 1280×720 截图上核对。当前开局截图尚无引导层，南排已整格露在底栏上方。
- 第 1 天米缸：开局截图底栏为「米缸（晚饭 4/4份 · 够吃）：白菜×2」。本文要求保留够吃行，与截图和 hud-feedback 一致。
- 验收能否对着 1280×720 截图判定：AC-V2 至 AC-V14 大多可对开局截图判定。AC-V1「第一眼焦点是西田北排」偏主观。AC-V15「慢呼吸时位置不跳」单张静帧不够。AC-V16 至 AC-V20 需要迈步、近田、播种、Spawn 按 E/T、按 R 后的截图；§5 已要求重拍开局、近田、播下第一块之后的图，但未把 V16/V19/V20 的机位写全。

### Required Before Implementation
1. [BLOCKING] §1.1：写「Spawn `(7,7)` 世界 `(120, 120)` 到这两块中心都是 `50.596` 世界 px，是开局里最近的可种格」，并据此框 `(8, 10)` 与 `(10, 10)`。按 16 px 格心计算：`(6, 10)` 与 `(8, 10)` 距 Spawn 均为 `50.596`；`(10, 10)` 为 `67.882`。焦点地块、描边对象、箭头指向与 AC-V2 都建立在这组坐标上。实现前须改正距离，并由主人确认到底框哪两块（审核不代选）。
2. [BLOCKING] §4.1 与玩法规格 §1.4：近田后行动句、描边、箭头是否必须同一帧收起。本文写必须消失；玩法 §1.4 写「可以收起」。两份须改成同一条硬规则后才能实现。

### Recommended Revisions
1. [RECOMMENDED] §3.1 把现行近身高亮写成「线宽 1、外扩 1 世界 px」，与现行 `main.gd` 一致；`movement-interaction.md` 仍写黄色边框 3 px。本文未改近身规则，但对照文档不一致，宜注明以何者为准。
2. [RECOMMENDED] AC-V1 改为可勾选项：开局截图须同时见到两块指定空地的暖金描边、田旁箭头和唯一一条行动句，且顶栏长句、三行目的框、底栏键位、田上黄字均不出现。
3. [RECOMMENDED] AC-V15 补两帧或短记录，才能判定 1.2 秒慢呼吸时位置不跳、不扫过南排。
4. [RECOMMENDED] §5 补拍清单：WASD 迈出第一步但未近田、Spawn 按 E/T 之后、按 R 重开。否则 AC-V16、AC-V19、AC-V20 无法只靠开局截图判定。
5. [RECOMMENDED] 玩法 §2.3 要求关上院内面板后若尚未播种则行动句回来；本文未写面板打开期间引导层是否隐藏、关闭后描边与箭头是否恢复。

### 待主人拍板（审核不代选）
- 是否采用推荐方向 A（减字 + 一条行动句 + 近田描边 + 小箭头）。
- 暖金 `#f0c14a`、1.2 秒慢呼吸，是否改成静止或其他颜色。
- 行动句是否带 `WASD`（玩法规格列为待拍板；本文已按较长句预留宽度）。
- 在改正距离之后，开局描边到底框哪两块空地：正文写死的 `(8, 10)` 与 `(10, 10)`，还是与 Spawn 等距最近的 `(6, 10)` 与 `(8, 10)`。

### Specialist Disagreements
solo 模式，未召专项代理。

### Scope Signal
Rough scope signal: M（producer should verify before sprint planning）

### Verdict: NEEDS REVISION（需要修改）

Findings:
- [BLOCKING] §1.1: `(10, 10)` 距 Spawn 不是 `50.596`，也不是最近可种格；最近的是 `(6, 10)` 与 `(8, 10)`。
- [BLOCKING] §4.1: 近田后引导层必须消失，玩法 §1.4 仍写可以收起。
- [RECOMMENDED] §3.1: 近身黄框线宽与 `movement-interaction.md` 的 3 px 不一致。
- [RECOMMENDED] AC-V1: 「第一眼焦点」偏主观。
- [RECOMMENDED] AC-V15: 慢呼吸无法用单张截图判定。
- [RECOMMENDED] §5: AC-V16 / AC-V19 / AC-V20 缺对应截图机位。
- [RECOMMENDED] §4: 院内面板开关后描边与箭头是否恢复未写。
- [OWNER] §0 / §3 / §6: 方向 A、暖金与慢呼吸、行动句是否带 WASD、描边框哪两块，待主人拍板。
Reviewed-Content-Hash: design/art/opening-guidance-visual-2026-12-19.md dfa5f5468fd80038b2f408266c7b0bbe5cff6bf4
Reviewed-Content-Hash: design/quick-specs/opening-guidance-2026-12-19.md 405ebb609a6a25572e6fabd104eb843743dfe587
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/game-brief.md 7e0945b6a5e6c8782f7b8cfc5e445b1a43afa5c5
Reviewed-Content-Hash: design/gdd/world-map.md 96e8e9a927d9e8d67c06c2237edc51ae60f1a9ba
Reviewed-Content-Hash: design/gdd/hud-feedback.md e875d354250c04b626c3065d30288088dead96e8
Reviewed-Content-Hash: design/gdd/movement-interaction.md 71269f0dcead3324927876d67f4a85ceae81d1a7
Reviewed-Content-Hash: design/gdd/rice-jar-wellbeing.md 666d3248355acd70bf922cf5977a23df33af667e
Reviewed-Content-Hash: design/narrative/world-rules.md b57fb4429c4cb7b297a4021f8ff0a49fc2fb2ebc
Reviewed-Content-Hash: design/narrative/narrative-brief.md 94780edceb8fab03172f0fe46738e4878f6791ff
Reviewed-Content-Hash: data/config.json 4c2fc4a90e333362147c959dae82a5f9634597ee
Reviewed-Content-Hash: production/qa/evidence/play-south-camera/results.md f3c08cc6151aaeeb1cb705d3a978b0c91476cfee

## Review — 2026-12-19 — Verdict: APPROVED
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 0 | Recommended: 1
Summary: 复审提交 `3916fc8` 的视觉规格。上一轮两处阻塞已消除：§1.1 按 16 px 格心写明 `(6, 10)` 与 `(8, 10)` 距 Spawn 都是 `50.596`，`(10, 10)` 是 `67.882`，并不再把错误距离当成最近可种格；§3、§4.1、AC-V17 写近田后行动句、描边、箭头必须同一帧收起。玩法规格 `59d25af` 已把行动句改成必须消失，两份不再打架。描边框哪两块、方向 A、暖金与慢呼吸、行动句是否带 WASD 仍标待确认，审核不代选，也不据此判失败。workflow 为 minimal，缺 8 节 GDD 章节不作为失败理由。
Prior verdict resolved: Yes

### Completeness
workflow 为 `minimal`，本文件是视觉规格，不要求 8 节 GDD。`gdd-structure-check.sh` 报 8 节均 ABSENT，按任务约定视为预期，不据此判失败。本文自有 §0–§6，含焦点、文字层、指示、收起、验收与待确认。

### Dependency Graph
本文无 GDD 式 Dependencies 节。点名对照文件均存在：
- ✓ design/quick-specs/opening-guidance-2026-12-19.md（提交 `59d25af`）
- ✓ design/game-brief.md
- ✓ design/gdd/world-map.md
- ✓ design/gdd/hud-feedback.md
- ✓ design/gdd/movement-interaction.md
- ✓ production/qa/evidence/play-features-full/01-spawn-empty.png
- ✓ production/qa/evidence/play-south-camera/results.md

### Registry Values
检索了 registry 全部 `name` 及数值键。本文出现「糙米」，与开局背篓配置一致。未改作物价、天数、口粮值。玩法规格中的白菜种子价 3 文、肥力 `3`、米缸 4/4 仍与注册表及 `data/config.json` 一致。

### 对照结论（本轮只核上一轮阻塞项）
- 距离：按格心公式复核，Spawn `(7,7)` 世界 `(120, 120)` 到 `(6, 10)`、`(8, 10)` 均为 `50.596443`，到 `(10, 10)` 为 `67.882251`。§1.1 表、等距最近说明、§3.1、§6 已确认项与此一致。候选甲写明 `(10, 10)` 为 `67.882` 且这一对不是等距最近；候选乙写明两块都是 `50.596`。未再把 `(8, 10)` 与 `(10, 10)` 都写成 `50.596`。
- 描边对象：正文改为两个候选，拍板前不得把其中一对写成已定稿。符合「主人未拍板则标待确认、审核不代选」。
- 近田收起：§3 近田硬规则、§3.1 至 §3.3、§4 导语、§4.1、AC-V17、§6 已确认项都写行动句、暖金描边、向下箭头必须同一帧全部收起，并禁止写成「可以收起」。玩法 §1.4 现为必须消失，上一轮跨文档冲突已消除。
- 玩法数值、互动半径、Spawn 规则：文首与 §4.5 仍写不改。三块西田北排距 Spawn 都 `≥ 32`，开局不得画近身黄框。
- 完整教程 / NPC 对话：§2.2 仍不做对话框、全屏说明、头顶气泡。

### Required Before Implementation
无。上一轮两处阻塞已消除。

### Recommended Revisions
1. [RECOMMENDED] §3.1 把现行近身高亮写成「线宽 1、外扩 1 世界 px」，与现行 `main.gd` 一致；`movement-interaction.md` 仍写黄色边框 3 px。本文未改近身规则，但对照文档不一致，宜注明以何者为准。

### 待主人拍板（审核不代选，不据此判失败）
- 是否采用推荐方向 A（§0、§6）。
- 暖金 `#f0c14a`、1.2 秒慢呼吸，是否改成静止或其他颜色（§3、§6）。
- 行动句是否带 `WASD`（§3.3、§6；玩法规格亦列为待拍板）。
- 开局描边到底框哪两块：候选甲 `(8, 10)` 与 `(10, 10)`，还是候选乙 `(6, 10)` 与 `(8, 10)`（§1.1、§6）。
- 玩法侧仍待拍板、本文不代选：轻引导档、红砖楼何时出现。

### Specialist Disagreements
solo 模式，未召专项代理。

### Scope Signal
Rough scope signal: M（producer should verify before sprint planning）

### Verdict: APPROVED（通过）

Findings:
- [RECOMMENDED] §3.1: 近身黄框线宽与 `movement-interaction.md` 的 3 px 不一致。
- [OWNER] §0 / §1.1 / §3 / §6: 方向 A、暖金与慢呼吸、行动句是否带 WASD、描边框哪两块，待主人拍板。
Reviewed-Content-Hash: design/art/opening-guidance-visual-2026-12-19.md ae181b90ea23ea1597d47e3a4bf2b08b91855b0e
Reviewed-Content-Hash: design/quick-specs/opening-guidance-2026-12-19.md 3b138c2e98d6303ac592e2d053dcbdd9bf840343
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/game-brief.md 7e0945b6a5e6c8782f7b8cfc5e445b1a43afa5c5
Reviewed-Content-Hash: design/gdd/world-map.md 96e8e9a927d9e8d67c06c2237edc51ae60f1a9ba
Reviewed-Content-Hash: design/gdd/hud-feedback.md e875d354250c04b626c3065d30288088dead96e8
Reviewed-Content-Hash: design/gdd/movement-interaction.md 71269f0dcead3324927876d67f4a85ceae81d1a7
Reviewed-Content-Hash: design/gdd/rice-jar-wellbeing.md 666d3248355acd70bf922cf5977a23df33af667e
Reviewed-Content-Hash: design/narrative/world-rules.md b57fb4429c4cb7b297a4021f8ff0a49fc2fb2ebc
Reviewed-Content-Hash: design/narrative/narrative-brief.md 94780edceb8fab03172f0fe46738e4878f6791ff
Reviewed-Content-Hash: data/config.json 4c2fc4a90e333362147c959dae82a5f9634597ee
Reviewed-Content-Hash: production/qa/evidence/play-south-camera/results.md f3c08cc6151aaeeb1cb705d3a978b0c91476cfee

## Review — 2026-12-19 — Verdict: NEEDS REVISION
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 2 | Recommended: 4
Summary: 独立复审提交 `22b5eef` 的视觉规格。方向 A、描边 `(6, 10)` 与 `(8, 10)`、箭头 `(5, 10)`、暖金 `#f0c14a` 与 1.2 秒慢呼吸、行动句全文，已写入正文与 AC-V1 至 AC-V5。上一轮阻塞未回潮：距离仍是 `50.596` / `50.596` / `67.882`；近田后行动句、描边、箭头必须同一帧收起。阻塞在两处：§4.3 与 §6 仍把已定的红砖楼出现时机写成待主人拍板；§4.4 把关面板后应恢复的行动句写成「去地里播种」，与玩法规格及已定全文打架。文首仍写玩法基线 `59d25af`，正文因此仍按上一轮待确认状态引用玩法 §7，已造成跨文档冲突。workflow 为 minimal，缺 8 节 GDD 章节不作为失败理由。
Prior verdict resolved: No

### Completeness
workflow 为 `minimal`，本文件是视觉规格，不要求 8 节 GDD。`gdd-structure-check.sh` 报 8 节均 ABSENT，按任务约定视为预期，不据此判失败。本文自有 §0–§6，含焦点、文字层、指示、收起、验收与已确认项。

### Dependency Graph
本文无 GDD 式 Dependencies 节。点名对照文件均存在：
- ✓ design/quick-specs/opening-guidance-2026-12-19.md（提交 `4acf250`）
- ✓ design/game-brief.md
- ✓ design/gdd/world-map.md
- ✓ design/gdd/hud-feedback.md
- ✓ design/gdd/movement-interaction.md
- ✓ production/qa/evidence/play-features-full/01-spawn-empty.png
- ✓ production/qa/evidence/play-south-camera/results.md

### Registry Values
检索了 registry 全部 `name` 及数值键。本文出现「糙米」，与开局背篓配置一致。未改作物价、天数、口粮值。玩法规格中的白菜种子价 3 文、肥力 `3`、米缸 4/4 仍与注册表及 `data/config.json` 一致。

### 对照结论（任务指定项）
- 已定口径：§0 采用方向 A。§1.1、§3.1、AC-V2 描边只框 `(6, 10)` 与 `(8, 10)`。§1.1、§3.2、AC-V3 箭头落在草地格 `(5, 10)`。§3.1、§3.2 写暖金 `#f0c14a` 与 1.2 秒慢呼吸。§0、§1.2、§3.3、AC-V1、AC-V5 写行动句「WASD 走到褐色的地里，按 E 播种。」AC-V11 写开局第一眼看不到「盖成红砖楼」。未再把方向、描边地块、颜色闪动写成候选。
- 上一轮阻塞未回潮：按 16 px 格心复核，Spawn `(7,7)` 世界 `(120, 120)` 到 `(6, 10)`、`(8, 10)` 均为 `50.596443`，到 `(10, 10)` 为 `67.882251`。§1.1 表、§3.1、§6 与此一致。§3 近田硬规则、§3.1 至 §3.3、§4.1、AC-V17 都写行动句、暖金描边、向下箭头必须同一帧全部收起。
- 与玩法规格：开局行动句全文、近田同一帧收起、描边地块与玩法「西田北排」同向。仍打架两处：玩法 `4acf250` 已写红砖楼第一次过夜与第一次打开院内面板先到先出现，本文 §4.3、§6 仍写待主人拍板；玩法 §2.3、§4、AC-13 要求关面板后行动句回到全文，本文 §4.4 写成「去地里播种」。
- 玩法数值、互动半径、Spawn 规则：文首与 §4.5 写明不改。三块西田北排距 Spawn 都 `≥ 32`，开局不得画近身黄框。
- 验收能否对着 1280×720 截图判定：AC-V1 至 AC-V14、AC-V16 至 AC-V21 都能对上表机位勾描边、箭头、句子、禁挡与收起。AC-V15 已要求两帧或不少于 1.2 秒短记录。AC-V17 的「同一帧」用单张 S4 只能看到三者都已消失。
- 文首仍写玩法规格基线 `6982726`、审核修订提交 `59d25af`。玩法现已是 `4acf250`。这不只是过期标签：§4.3、§6 仍按 `59d25af` 时期的玩法 §7「待确认」来写，正文已与现行玩法规格冲突。§6 假设仍写 `59d25af` 已把近田收起写成硬规则，这一条本身仍成立，但红砖楼时机已过期。本次不改规格。

### Required Before Implementation
1. [BLOCKING] §4.3 / §6：已定口径是「盖成红砖楼」开局第一眼不得出现，第一次过夜与第一次打开院内面板先到的那一次出现。玩法规格 `4acf250` §2.2、§2.3、AC-9、S10、S11 已按此写死。本文 §4.3 写「何时再出现，跟玩法规格 §7，待主人拍板；本文不代选」；§6 假设写「何时再出现，跟玩法规格 §7，待主人拍板」。已定项不得再写成待确认。实现前须改成与玩法规格同一条时机，并删掉待拍板措辞。
2. [BLOCKING] §4.4：关上院内面板后，行动句必须回到已定全文「WASD 走到褐色的地里，按 E 播种。」玩法规格 §2.3、§4、AC-13 已写这一全文。本文 §4.4 两处写成「去地里播种」。实现前须改成同一全文，否则关面板后的截图无法按同一句验收。

### Recommended Revisions
1. [RECOMMENDED] 文首与 §4.5、§6 仍引用玩法基线 `6982726` / `59d25af`。玩法现提交是 `4acf250`。改正文冲突后，宜把引用改到现行提交，避免继续按旧 §7 待确认来读。
2. [RECOMMENDED] §3.1 把现行近身高亮写成「线宽 1、外扩 1 世界 px」，与现行 `main.gd` 一致；`movement-interaction.md` 仍写黄色边框 3 px。本文未改近身规则，但对照文档不一致，宜注明以何者为准。
3. [RECOMMENDED] 玩法 AC-9 要求 S10、S11 能读到「盖成红砖楼」一行短句。本文 §4.3 未写这行短句的摆放与禁挡，§5 也未列入 S10、S11。补上后，红砖楼出现时机才能对着 1280×720 截图看位置。
4. [RECOMMENDED] AC-V17 写「同一帧消失」。单张 S4 只能证明三者都已不在画面上。若要判定同一帧，宜补近田瞬间的连拍或短记录。

### Specialist Disagreements
solo 模式，未召专项代理。

### Scope Signal
Rough scope signal: M（producer should verify before sprint planning）

### Verdict: NEEDS REVISION（需要修改）

Findings:
- [BLOCKING] §4.3 / §6: 「盖成红砖楼」出现时机仍写成待主人拍板，与已定口径及玩法规格冲突。
- [BLOCKING] §4.4: 关面板后行动句写成「去地里播种」，不是已定全文。
- [RECOMMENDED] 文首基线: 仍写玩法 `59d25af`，并连带把红砖楼时机留在旧待确认状态。
- [RECOMMENDED] §3.1: 近身黄框线宽与 `movement-interaction.md` 的 3 px 不一致。
- [RECOMMENDED] §4.3 / §5: 红砖楼短句未写摆放，也未列入 S10、S11。
- [RECOMMENDED] AC-V17: 「同一帧」无法只用单张 S4 判定。
Reviewed-Content-Hash: design/art/opening-guidance-visual-2026-12-19.md 344f050ebbf57b3c442d8172d6a2ebe42a2dd2f3
Reviewed-Content-Hash: design/quick-specs/opening-guidance-2026-12-19.md 2206b22d3633cd0503008afbf15071719f6c3494
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/game-brief.md ab1e8ef850fc70dbf5c8578f7e5a99bfd4b96bde
Reviewed-Content-Hash: design/gdd/world-map.md 96e8e9a927d9e8d67c06c2237edc51ae60f1a9ba
Reviewed-Content-Hash: design/gdd/hud-feedback.md d275079eb68a2499c28ddcca74b99ea69da7ffd2
Reviewed-Content-Hash: design/gdd/movement-interaction.md 71269f0dcead3324927876d67f4a85ceae81d1a7
Reviewed-Content-Hash: design/gdd/rice-jar-wellbeing.md 666d3248355acd70bf922cf5977a23df33af667e
Reviewed-Content-Hash: design/narrative/world-rules.md b57fb4429c4cb7b297a4021f8ff0a49fc2fb2ebc
Reviewed-Content-Hash: design/narrative/narrative-brief.md 94780edceb8fab03172f0fe46738e4878f6791ff
Reviewed-Content-Hash: data/config.json 4c2fc4a90e333362147c959dae82a5f9634597ee
Reviewed-Content-Hash: production/qa/evidence/play-south-camera/results.md f3c08cc6151aaeeb1cb705d3a978b0c91476cfee

## Review — 2026-12-19 — Verdict: APPROVED
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 0 | Recommended: 4
Summary: 独立复审提交 `4d703fd` 的视觉规格。上一轮两处阻塞已消除：§4.3 与 §6 已写死「盖成红砖楼」开局第一眼不得出现、第一次过夜与第一次打开院内面板先到先出现；§4.4 与 AC-V21 已把关面板后行动句写成全文「WASD 走到褐色的地里，按 E 播种。」方向 A、描边 `(6, 10)` 与 `(8, 10)`、箭头 `(5, 10)`、暖金 `#f0c14a` 与 1.2 秒慢呼吸仍在正文与验收。上一轮阻塞未回潮：距离仍是 `50.596` / `50.596` / `67.882`；近田后行动句、描边、箭头必须同一帧收起。与玩法规格 `4acf250` 不再打架。workflow 为 minimal，缺 8 节 GDD 章节不作为失败理由。
Prior verdict resolved: Yes

### Completeness
workflow 为 `minimal`，本文件是视觉规格，不要求 8 节 GDD。`gdd-structure-check.sh` 报 8 节均 ABSENT，按任务约定视为预期，不据此判失败。本文自有 §0–§6，含焦点、文字层、指示、收起、验收与已确认项。

### Dependency Graph
本文无 GDD 式 Dependencies 节。点名对照文件均存在：
- ✓ design/quick-specs/opening-guidance-2026-12-19.md（提交 `4acf250`）
- ✓ design/game-brief.md
- ✓ design/gdd/world-map.md
- ✓ design/gdd/hud-feedback.md
- ✓ design/gdd/movement-interaction.md
- ✓ production/qa/evidence/play-features-full/01-spawn-empty.png
- ✓ production/qa/evidence/play-south-camera/results.md

### Registry Values
检索了 registry 全部 `name` 及数值键。本文出现「糙米」，与开局背篓配置一致。未改作物价、天数、口粮值。玩法规格中的白菜种子价 3 文、肥力 `3`、米缸 4/4 仍与注册表及 `data/config.json` 一致。

### 对照结论（任务指定项）
- 上一轮阻塞已消除：§4.3 开篇与 §6 已确认项写「盖成红砖楼」开局第一眼不得出现，第一次过夜与第一次打开院内面板先到的那一次出现。全文无「待主人拍板」「不代选」。§4.4 两处与 AC-V21 都写关面板后行动句回到全文「WASD 走到褐色的地里，按 E 播种。」全文无「去地里播种」。
- 已定口径：§0 采用方向 A。§1.1、§3.1、AC-V2 描边只框 `(6, 10)` 与 `(8, 10)`。§1.1、§3.2、AC-V3 箭头落在草地格 `(5, 10)`。§3.1、§3.2 写暖金 `#f0c14a` 与 1.2 秒慢呼吸。§0、§1.2、§3.3、AC-V1、AC-V5 写行动句「WASD 走到褐色的地里，按 E 播种。」未再把方向、描边地块、颜色闪动写成候选。
- 上一轮阻塞未回潮：按 16 px 格心复核，Spawn `(7,7)` 世界 `(120, 120)` 到 `(6, 10)`、`(8, 10)` 均为 `50.596443`，到 `(10, 10)` 为 `67.882251`。§1.1 表、§3.1、§6 与此一致。§3 近田硬规则、§3.1 至 §3.3、§4.1、AC-V17 都写行动句、暖金描边、向下箭头必须同一帧全部收起。
- 与玩法规格：开局行动句全文、近田同一帧收起、红砖楼先到时机、关面板后行动句全文均同向。玩法按 S0–S11 分机位验收；本文沿用同一套文件名，并补 V-breath、V-yard-open、S10、S11。
- 玩法数值、互动半径、Spawn 规则：文首与 §4.5 写明不改。三块西田北排距 Spawn 都 `≥ 32`，开局不得画近身黄框。
- 验收能否对着 1280×720 截图判定：AC-V1 至 AC-V14、AC-V16、AC-V18 至 AC-V22 都能对上表机位勾描边、箭头、句子、禁挡、红砖楼短句与收起。AC-V15 已要求两帧或不少于 1.2 秒短记录。AC-V17、AC-V21 的「同一帧」用单张静帧只能看到三者都已消失或都已恢复。
- 文首已改玩法基线为 `4acf250`。规格里已定项不再写成待确认或候选。brief 与 GDD 仍保持原文，本文声明不改那些文件。

### Required Before Implementation
无。本文阻塞项为零。

### Recommended Revisions
1. [RECOMMENDED] §3.1 把现行近身高亮写成「线宽 1、外扩 1 世界 px」，与现行 `main.gd` 一致；`movement-interaction.md` 仍写黄色边框 3 px。本文未改近身规则，但对照文档不一致，宜注明以何者为准。
2. [RECOMMENDED] AC-V17、AC-V21 写「同一帧」消失或恢复。单张 S4、S6 只能证明三者都已不在或都已回到画面上。若要判定同一帧，宜补近田瞬间与关面板瞬间的连拍或短记录。
3. [RECOMMENDED] 玩法 §2.3 步 3 写「按 T 回家过夜」若保留，摆放交给本文。本文仍未写这一句的位置与禁挡。若不做这句，宜写明不做；若做，宜补摆放，避免实现时另起一套。
4. [RECOMMENDED] brief First minute 仍是三行目的与第一个动作后消失。两份规格都已通过，实现前须同步 brief，否则验收会同时对照两套开局文案。本次不改 brief。

### Specialist Disagreements
solo 模式，未召专项代理。

### Scope Signal
Rough scope signal: M（producer should verify before sprint planning）

### Verdict: APPROVED（通过）

Findings:
- [RECOMMENDED] §3.1: 近身黄框线宽与 `movement-interaction.md` 的 3 px 不一致。
- [RECOMMENDED] AC-V17 / AC-V21: 「同一帧」无法只用单张静帧判定。
- [RECOMMENDED] §2.3 对照: 「按 T 回家过夜」若保留，本文未写摆放。
- [RECOMMENDED] 跨文档: brief First minute 仍是旧开局文案，实现前须同步。
Reviewed-Content-Hash: design/art/opening-guidance-visual-2026-12-19.md 1eb553ab183261bc502ea9eb64a809dcdcd80a4e
Reviewed-Content-Hash: design/quick-specs/opening-guidance-2026-12-19.md 2206b22d3633cd0503008afbf15071719f6c3494
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/game-brief.md ab1e8ef850fc70dbf5c8578f7e5a99bfd4b96bde
Reviewed-Content-Hash: design/gdd/world-map.md 96e8e9a927d9e8d67c06c2237edc51ae60f1a9ba
Reviewed-Content-Hash: design/gdd/hud-feedback.md d275079eb68a2499c28ddcca74b99ea69da7ffd2
Reviewed-Content-Hash: design/gdd/movement-interaction.md 71269f0dcead3324927876d67f4a85ceae81d1a7
Reviewed-Content-Hash: design/gdd/rice-jar-wellbeing.md 666d3248355acd70bf922cf5977a23df33af667e
Reviewed-Content-Hash: design/narrative/world-rules.md b57fb4429c4cb7b297a4021f8ff0a49fc2fb2ebc
Reviewed-Content-Hash: design/narrative/narrative-brief.md 94780edceb8fab03172f0fe46738e4878f6791ff
Reviewed-Content-Hash: data/config.json 4c2fc4a90e333362147c959dae82a5f9634597ee
Reviewed-Content-Hash: production/qa/evidence/play-south-camera/results.md f3c08cc6151aaeeb1cb705d3a978b0c91476cfee
