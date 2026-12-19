# Review Log: opening-guidance-2026-12-19.md

## Review — 2026-12-19 — Verdict: NEEDS REVISION
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 2 | Recommended: 5
Summary: 玩法规格把开局收成一条「走到褐色的地里，按 E 播种」，明确不改 Spawn 按 E/T、地块半径不到 32、院内半径 ≤ 18、米缸 4/4 与一家 4 口；也不做完整教程或 NPC 对话。与视觉规格在行动句语义、WASD 不提前关引导、近田后由地块提示接手、红砖楼目标延后出现这几条上大体同向。阻塞在两处：§1.4 写行动句「可以收起」，§4 与 AC-7 写必须消失；§5 导语要求全部 AC 在 Spawn 尚未按键时判定，但 AC-5 至 AC-10 必须按键或另拍。workflow 为 minimal，缺 8 节 GDD 章节不作为失败理由。
Prior verdict resolved: First review

### Completeness
workflow 为 `minimal`，本文件是 quick-spec，不要求 8 节 GDD。`gdd-structure-check.sh` 报 8 节均 ABSENT，按任务约定视为预期，不据此判失败。本文自有 §0–§7，含规则、验收与待确认。

### Dependency Graph
本文无 GDD 式 Dependencies 节。点名对照文件均存在：
- ✓ design/art/opening-guidance-visual-2026-12-19.md
- ✓ design/game-brief.md
- ✓ design/gdd/world-map.md
- ✓ design/gdd/hud-feedback.md
- ✓ design/gdd/movement-interaction.md
- ✓ design/gdd/rice-jar-wellbeing.md
- ✓ production/qa/evidence/play-features-full/01-spawn-empty.png（1280×720）

### Registry Values
检索了 registry 全部 `name` 及白菜/糙米/地力上限等数值键。本文写默认选种白菜、种子价 3 文、肥力数字 3、米缸 4 份，与 `entities.yaml` 的白菜 `seed: 3`、地力上限 `3`，以及 `data/config.json` 的 `start.rice_jar.baicai × 2`（口粮 4 份）、`family = 4` 一致。未发现改写注册表数值。

### 对照结论（任务指定项）
- 两份规格：行动句语义同为「走到褐色的地里，按 E 播种」，均可选带 WASD；都规定 WASD 起步不关引导；都规定近田 `< 32` 后由现行地块提示接手；都规定红砖楼不出现在第一眼，第一次过夜或第一次开院内面板后才可出现。玩法 §1.4「可以收起」与视觉 §4.1「同一帧全部消失」打架，根因在玩法正文未收口。
- 玩法数值、互动半径、Spawn 规则：§2.4、AC-5、AC-11 写明不改。与现行规则一致：Spawn 按 E 不开面板、不播种，按 T 不过夜；地块 `< 32`；院内三点 `≤ 18`。
- 完整教程 / NPC 对话：§0、§3、AC-11 明确不做。符合 brief Out of scope。
- 南排：AC-4 要求最南排整格露在底栏上沿之上。开局截图南排完整可见。
- 第 1 天米缸：开局截图底栏为「米缸（晚饭 4/4份 · 够吃）：白菜×2」，与本文 AC-3、brief 第 1 晚够吃一致。本文把第一件事定为播种而非拨缸，与此相符；但与现行 brief First minute「回院拨缸」及「三行目的、第一个动作后消失」不同。§6 已声明审核通过后再改 brief，本次不改 brief。
- 验收能否对着 1280×720 截图判定：AC-1 至 AC-4 可对开局截图判定。AC-5 至 AC-10 需要对着按键后、近田、播种后、过夜或开面板、按 R 后的截图；§5 导语却写成全部在尚未按键时判定，无法执行。

### Required Before Implementation
1. [BLOCKING] §1.4 / §2.3 / §4 / AC-7：近田后行动句是「可以收起」还是「必须消失」未写死。§1.4 用「可以收起」，§2.3 步 1、§4 结束条件与 AC-7 用「收起 / 消失」。视觉规格 §4.1 按必须消失写。实现前须改成同一条硬规则。
2. [BLOCKING] §5 导语：写「下列各条均在……尚未按键时判定」。AC-5 要按 E/T，AC-6 要 WASD 迈步，AC-7 要走近田心 `< 32`，AC-8 要播下第一块，AC-9 要过夜或开院内面板，AC-10 要按 R。这些条不能只靠开局那一张 1280×720 截图判定。须改导语，并写明每条对应哪一张截图。

### Recommended Revisions
1. [RECOMMENDED] 文首基线仍写 HEAD `6982726`，当前分支已到 `0ef593e`。
2. [RECOMMENDED] §2.3：播种前打开院内面板再关掉后，行动句要回到「去地里播种」。视觉规格未写描边和箭头在面板期间是否仍在、关面板后是否恢复。两份宜补同一句。
3. [RECOMMENDED] §2.3 步 3 允许出现「按 T 回家过夜」。视觉规格未规定这句的位置与禁挡。若保留，应交给视觉规格写摆放，避免变成第二条抢焦点的字。
4. [RECOMMENDED] AC-1「第一眼能看出下一步是下地」、AC-9「可以再看到」偏软。可判定部分已有「有且只有一条行动句」「看不到红砖楼」，建议把软措辞改成截图上能勾的句子有无。
5. [RECOMMENDED] 本文有意改写 brief First minute（三行目的、第一个动作后消失、开局拨缸）。实现前须先完成 §6 的 brief 同步，否则验收会同时对照两套开局文案。

### 待主人拍板（审核不代选）
- 是否采用本文推荐的「轻引导」档（§0）。
- 开局行动句是否带 `WASD`，还是只写「走到褐色的地里，按 E 播种」。
- 长线目标「盖成红砖楼」是第一次过夜后出现、第一次打开院内面板时出现，还是维持正文已写的「二者以先发生的为准」（§7 仍列为待确认，§2.3 / AC-9 已写先发生者）。

### Specialist Disagreements
solo 模式，未召专项代理。

### Scope Signal
Rough scope signal: M（producer should verify before sprint planning）

### Verdict: NEEDS REVISION（需要修改）

Findings:
- [BLOCKING] §1.4 / §4 / AC-7: 近田后行动句「可以收起」与「必须消失」并存。
- [BLOCKING] §5 导语: 全部 AC 须在 Spawn 尚未按键时判定，与 AC-5 至 AC-10 冲突。
- [RECOMMENDED] 文首基线: 仍写 `6982726`。
- [RECOMMENDED] §2.3: 院内面板开关后引导层是否恢复，视觉规格未对齐。
- [RECOMMENDED] §2.3 步 3: 「按 T 回家过夜」未交给视觉规格写摆放。
- [RECOMMENDED] AC-1 / AC-9: 「能看出」「可以再看到」偏软。
- [RECOMMENDED] §6: 与现行 brief First minute 仍不一致，须审核通过后同步。
- [OWNER] §0 / §1.3 / §7: 轻引导档、行动句是否带 WASD、红砖楼出现时机，待主人拍板。
Reviewed-Content-Hash: design/quick-specs/opening-guidance-2026-12-19.md 405ebb609a6a25572e6fabd104eb843743dfe587
Reviewed-Content-Hash: design/art/opening-guidance-visual-2026-12-19.md dfa5f5468fd80038b2f408266c7b0bbe5cff6bf4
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

## Review — 2026-12-19 — Verdict: APPROVED
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 0 | Recommended: 1
Summary: 复审提交 `59d25af` 的玩法规格。上一轮两处阻塞已消除：§1.4、§2.1、§2.3、§4、AC-7 都写近田后开局行动句必须消失，全文不再出现「可以收起」；§5 改为按 S0–S9 分机位验收，AC-5 至 AC-10 不再要求在尚未按键时判定。workflow 为 minimal，缺 8 节 GDD 章节不作为失败理由。轻引导档、行动句是否带 WASD、红砖楼何时出现仍标待确认，审核不代选，也不据此判失败。
Prior verdict resolved: Yes

### Completeness
workflow 为 `minimal`，本文件是 quick-spec，不要求 8 节 GDD。`gdd-structure-check.sh` 报 8 节均 ABSENT，按任务约定视为预期，不据此判失败。本文自有 §0–§7，含规则、分机位验收与待确认。

### Dependency Graph
本文无 GDD 式 Dependencies 节。点名对照文件均存在：
- ✓ design/art/opening-guidance-visual-2026-12-19.md（提交 `3916fc8`）
- ✓ design/game-brief.md
- ✓ design/gdd/world-map.md
- ✓ design/gdd/hud-feedback.md
- ✓ design/gdd/movement-interaction.md
- ✓ design/gdd/rice-jar-wellbeing.md
- ✓ production/qa/evidence/play-features-full/01-spawn-empty.png

### Registry Values
检索了 registry 全部 `name` 及数值键。本文写默认选种白菜、种子价 3 文、肥力数字 3、米缸 4 份，与 `entities.yaml` 的白菜 `seed: 3`、地力上限 `3`，以及 `data/config.json` 的 `start.rice_jar.baicai × 2`（口粮 4 份）、`family = 4` 一致。未发现改写注册表数值。

### 对照结论（本轮只核上一轮阻塞项）
- 近田后行动句：§1.4 写「同一帧起，开局行动句必须消失」，并声明与视觉规格 §4.1 是同一条硬规则。§2.1 第 5 条、§2.3 步 1、§4 结束条件、AC-7、§7 已确认项同此。全文检索无「可以收起」。
- §5 导语：已改为固定 1280×720，并列出 S0 至 S9 的拍法。AC-1 至 AC-4、AC-9 对照 S0；AC-5 对照 S1/S2；AC-6 对照 S3；AC-7 对照 S4；AC-8 对照 S5；AC-10 对照 S7/S8/S9。不再要求全部 AC 在 Spawn 尚未按键时判定。
- 与视觉规格：视觉 §3、§4.1、AC-V17 写近田后行动句、描边、箭头必须同一帧收起，与本文「必须消失」同向。
- 玩法数值、互动半径、Spawn 规则：§2.4、AC-5、AC-11 仍写不改。与 `movement-interaction.md` 的 Spawn 按 E/T、地块 `< 32`、院内 `≤ 18` 一致。
- 完整教程 / NPC 对话：§0、§3、AC-11 仍明确不做。

### Required Before Implementation
无。上一轮两处阻塞已消除。

### Recommended Revisions
1. [RECOMMENDED] §6：本文有意改写 brief First minute（三行目的、第一个动作后消失、开局拨缸）。实现前须先完成 brief 同步，否则验收会同时对照两套开局文案。本文已写审核通过后再改，本次不改 brief。

### 待主人拍板（审核不代选，不据此判失败）
- 是否采用本文推荐的「轻引导」档（§0、§7）。
- 开局行动句是否带 `WASD`，还是只写「走到褐色的地里，按 E 播种」（§1.3、§7）。
- 长线目标「盖成红砖楼」何时再出现（§2.2、§7）。开局第一眼不得出现，这一条已写死。
- 视觉侧仍待拍板、本文不代选：描边框哪两块地、方向 A、暖金与慢呼吸。

### Specialist Disagreements
solo 模式，未召专项代理。

### Scope Signal
Rough scope signal: M（producer should verify before sprint planning）

### Verdict: APPROVED（通过）

Findings:
- [RECOMMENDED] §6: 与现行 brief First minute 仍不一致，须审核通过后同步。
- [OWNER] §0 / §1.3 / §7: 轻引导档、行动句是否带 WASD、红砖楼出现时机，待主人拍板。
Reviewed-Content-Hash: design/quick-specs/opening-guidance-2026-12-19.md 3b138c2e98d6303ac592e2d053dcbdd9bf840343
Reviewed-Content-Hash: design/art/opening-guidance-visual-2026-12-19.md ae181b90ea23ea1597d47e3a4bf2b08b91855b0e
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

## Review — 2026-12-19 — Verdict: APPROVED
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 0 | Recommended: 3
Summary: 独立复审提交 `4acf250` 的玩法规格。已定口径均已写入正文与验收：轻引导、行动句「WASD 走到褐色的地里，按 E 播种。」、「盖成红砖楼」开局第一眼不得出现且第一次过夜与第一次打开院内面板先到先出现。上一轮阻塞未回潮：近田后行动句必须消失，§5 按 S0–S11 分机位验收。workflow 为 minimal，缺 8 节 GDD 章节不作为失败理由。本文自身可实现；视觉规格 `22b5eef` 仍把红砖楼时机写成待拍板，并把关面板后的行动句缩成「去地里播种」，实现前须先改视觉规格，不据此把本文判失败。
Prior verdict resolved: Yes

### Completeness
workflow 为 `minimal`，本文件是 quick-spec，不要求 8 节 GDD。`gdd-structure-check.sh` 报 8 节均 ABSENT，按任务约定视为预期，不据此判失败。本文自有 §0–§7，含规则、分机位验收与已确认项。

### Dependency Graph
本文无 GDD 式 Dependencies 节。点名对照文件均存在：
- ✓ design/art/opening-guidance-visual-2026-12-19.md（提交 `22b5eef`）
- ✓ design/game-brief.md
- ✓ design/gdd/world-map.md
- ✓ design/gdd/hud-feedback.md
- ✓ design/gdd/movement-interaction.md
- ✓ design/gdd/rice-jar-wellbeing.md
- ✓ production/qa/evidence/play-features-full/01-spawn-empty.png

### Registry Values
检索了 registry 全部 `name` 及数值键。本文写默认选种白菜、种子价 3 文、肥力数字 3、米缸 4 份、背篓糙米，与 `entities.yaml` 的白菜 `seed: 3`、地力上限 `3`，以及 `data/config.json` 的 `start.rice_jar.baicai × 2`（口粮 4 份）、`family = 4`、`start.basket.caomi × 2` 一致。未发现改写注册表数值。

### 对照结论（任务指定项）
- 已定口径：§0、§7 写采用轻引导。§1.3、§2.2、AC-1、AC-6、AC-13 写行动句全文「WASD 走到褐色的地里，按 E 播种。」§2.2、§2.3、AC-1、AC-9、S10、S11 写「盖成红砖楼」开局第一眼不得出现，第一次过夜与第一次打开院内面板先到先出现。§7 待确认为「无」。
- 上一轮阻塞未回潮：§1.4、§2.1、§2.3 步 1、§4、AC-7 都写近田后开局行动句必须消失。全文无「可以收起」。§5 导语固定 1280×720，并列出 S0 至 S11；AC-1 至 AC-13 均点名对照机位。
- 与视觉规格：行动句全文在视觉 §0、§1.2、§3.3、AC-V1、AC-V5 已对齐。描边地块由视觉规格写 `(6, 10)` 与 `(8, 10)`，本文只要求第一眼看西田北排，不打架。近田收起：本文写行动句必须消失，视觉写行动句、描边、箭头同一帧收起，同向。仍打架两处，根因在视觉正文：视觉 §4.3、§6 仍写红砖楼时机待主人拍板；视觉 §4.4 把关面板后应恢复的句子写成「去地里播种」。
- 玩法数值、互动半径、Spawn 规则：§2.4、AC-5、AC-11 写明不改。与 `movement-interaction.md` 的 Spawn 按 E 不开面板不播种、按 T 不过夜、地块 `< 32`、院内 `≤ 18` 一致。
- 验收能否对着 1280×720 截图判定：AC-1 至 AC-13 都能对上表机位勾字句有无、面板有无、天数体力是否变化。改前对照图不能当改后验收图，§5 已要求重拍。
- 文首基线仍写 HEAD `571e42c`，当前玩法提交是 `4acf250`。正文已按已定口径写完，过期基线号未造成正文冲突。
- brief First minute 与 `hud-feedback.md` 顶栏第二行仍是现行开局文案。§6 已声明审核通过后再同步，本次不改 brief 或 GDD。

### Required Before Implementation
无。本文阻塞项为零。两份规格要一起实现时，须先消除视觉规格的阻塞项。

### Recommended Revisions
1. [RECOMMENDED] 视觉规格 §4.3、§6 仍把「盖成红砖楼」出现时机写成待主人拍板；§4.4 把关面板后行动句写成「去地里播种」。本文已写死已定口径，实现前须先改视觉规格，否则两份会各写一套。
2. [RECOMMENDED] §6：本文有意改写 brief First minute（三行目的、第一个动作后消失、开局拨缸）。实现前须先完成 brief 同步，否则验收会同时对照两套开局文案。本文已写审核通过后再改，本次不改 brief。
3. [RECOMMENDED] 文首基线仍写 HEAD `571e42c`，与当前提交 `4acf250` 不一致。宜改成现行提交号，避免后人按旧基线核对。

### Specialist Disagreements
solo 模式，未召专项代理。

### Scope Signal
Rough scope signal: M（producer should verify before sprint planning）

### Verdict: APPROVED（通过）

Findings:
- [RECOMMENDED] 跨文档: 视觉规格仍把红砖楼时机写成待拍板，关面板后行动句缩成「去地里播种」。
- [RECOMMENDED] §6: 与现行 brief First minute 仍不一致，须审核通过后同步。
- [RECOMMENDED] 文首基线: 仍写 `571e42c`。
Reviewed-Content-Hash: design/quick-specs/opening-guidance-2026-12-19.md 2206b22d3633cd0503008afbf15071719f6c3494
Reviewed-Content-Hash: design/art/opening-guidance-visual-2026-12-19.md 344f050ebbf57b3c442d8172d6a2ebe42a2dd2f3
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

## Review — 2026-12-19 — Verdict: APPROVED
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 0 | Recommended: 3
Summary: 独立复审提交 `4acf250` 的玩法规格，并对照修订后的视觉规格 `4d703fd`。玩法正文未改；已定口径仍在正文与验收：轻引导、行动句「WASD 走到褐色的地里，按 E 播种。」、「盖成红砖楼」开局第一眼不得出现且第一次过夜与第一次打开院内面板先到先出现。上一轮阻塞未回潮：近田后行动句必须消失，§5 按 S0–S11 分机位验收。视觉 `4d703fd` 已把红砖楼时机与关面板后行动句全文写成与本文同一条，上一轮跨文档打架已消除。workflow 为 minimal，缺 8 节 GDD 章节不作为失败理由。
Prior verdict resolved: Yes

### Completeness
workflow 为 `minimal`，本文件是 quick-spec，不要求 8 节 GDD。`gdd-structure-check.sh` 报 8 节均 ABSENT，按任务约定视为预期，不据此判失败。本文自有 §0–§7，含规则、分机位验收与已确认项。

### Dependency Graph
本文无 GDD 式 Dependencies 节。点名对照文件均存在：
- ✓ design/art/opening-guidance-visual-2026-12-19.md（提交 `4d703fd`）
- ✓ design/game-brief.md
- ✓ design/gdd/world-map.md
- ✓ design/gdd/hud-feedback.md
- ✓ design/gdd/movement-interaction.md
- ✓ design/gdd/rice-jar-wellbeing.md
- ✓ production/qa/evidence/play-features-full/01-spawn-empty.png

### Registry Values
检索了 registry 全部 `name` 及数值键。本文写默认选种白菜、种子价 3 文、肥力数字 3、米缸 4 份、背篓糙米，与 `entities.yaml` 的白菜 `seed: 3`、地力上限 `3`，以及 `data/config.json` 的 `start.rice_jar.baicai × 2`（口粮 4 份）、`family = 4`、`start.basket.caomi × 2` 一致。未发现改写注册表数值。

### 对照结论（任务指定项）
- 已定口径：§0、§7 写采用轻引导。§1.3、§2.2、AC-1、AC-6、AC-13 写行动句全文「WASD 走到褐色的地里，按 E 播种。」§2.2、§2.3、AC-1、AC-9、S10、S11 写「盖成红砖楼」开局第一眼不得出现，第一次过夜与第一次打开院内面板先到先出现。§7 待确认为「无」。
- 上一轮阻塞未回潮：§1.4、§2.1、§2.3 步 1、§4、AC-7 都写近田后开局行动句必须消失。全文无「可以收起」。§5 导语固定 1280×720，并列出 S0 至 S11；AC-1 至 AC-13 均点名对照机位。
- 与视觉规格：行动句全文、红砖楼先到时机、关面板后行动句全文，现已与视觉 §4.3、§4.4、AC-V21、AC-V22 对齐。描边地块由视觉规格写 `(6, 10)` 与 `(8, 10)`，本文只要求第一眼看西田北排，不打架。近田收起：本文写行动句必须消失，视觉写行动句、描边、箭头同一帧收起，同向。
- 玩法数值、互动半径、Spawn 规则：§2.4、AC-5、AC-11 写明不改。与 `movement-interaction.md` 的 Spawn 按 E 不开面板不播种、按 T 不过夜、地块 `< 32`、院内 `≤ 18` 一致。
- 验收能否对着 1280×720 截图判定：AC-1 至 AC-13 都能对上表机位勾字句有无、面板有无、天数体力是否变化。改前对照图不能当改后验收图，§5 已要求重拍。
- 文首基线仍写 HEAD `571e42c`，当前玩法提交是 `4acf250`。正文已按已定口径写完，过期基线号未造成正文冲突。
- brief First minute 与 `hud-feedback.md` 顶栏第二行仍是现行开局文案。§6 已声明审核通过后再同步，本次不改 brief 或 GDD。

### Required Before Implementation
无。本文阻塞项为零。

### Recommended Revisions
1. [RECOMMENDED] §6：本文有意改写 brief First minute（三行目的、第一个动作后消失、开局拨缸）。实现前须先完成 brief 同步，否则验收会同时对照两套开局文案。本文已写审核通过后再改，本次不改 brief。
2. [RECOMMENDED] 文首基线仍写 HEAD `571e42c`，与当前提交 `4acf250` 不一致。宜改成现行提交号，避免后人按旧基线核对。
3. [RECOMMENDED] §6 第 5 条仍写视觉规格宜补「关面板后引导层是否恢复」。视觉 `4d703fd` §4.4 与 AC-V21 已写同一全文，宜删掉这句过期同步说明。

### Specialist Disagreements
solo 模式，未召专项代理。

### Scope Signal
Rough scope signal: M（producer should verify before sprint planning）

### Verdict: APPROVED（通过）

Findings:
- [RECOMMENDED] §6: 与现行 brief First minute 仍不一致，须审核通过后同步。
- [RECOMMENDED] 文首基线: 仍写 `571e42c`。
- [RECOMMENDED] §6: 仍写视觉宜补关面板后恢复句，视觉正文已补。
Reviewed-Content-Hash: design/quick-specs/opening-guidance-2026-12-19.md 2206b22d3633cd0503008afbf15071719f6c3494
Reviewed-Content-Hash: design/art/opening-guidance-visual-2026-12-19.md 1eb553ab183261bc502ea9eb64a809dcdcd80a4e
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
