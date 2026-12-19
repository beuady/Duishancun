# Review Log: hud-feedback.md

## Review — 2026-12-17 — Verdict: APPROVED
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 0 | Recommended: 0
Summary: HUD 只显示上游已经算好的数。底栏 96 像素、米缸「够吃 / 差几份」配色与文字、顶栏天数和赶集，都接上现行画面。补上的是背篓当前/24、变蔫和腌菜标记、地力数字，以及卖菜确认前的逐份总价。不另算价格，结局面板不再提示继续种地。与米缸、背篓、农耕、市场、家园的句子一致。
Prior verdict resolved: First review
Findings:
- none
Reviewed-Content-Hash: design/gdd/hud-feedback.md e875d354250c04b626c3065d30288088dead96e8
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/game-brief.md ab4443b3ce0e5ff0673f5c14fb8f05a9a9a20ec0
Reviewed-Content-Hash: data/config.json 219025e3c3ade62e044664586fd4cfb41f86bbe7
Reviewed-Content-Hash: design/gdd/calendar-weather.md 44ad8bfeeadb802694dd715b0a4b1dcf12837506
Reviewed-Content-Hash: design/gdd/stamina-day-cycle.md fc23c730994955e7d4a06fd156dca23154641cbb
Reviewed-Content-Hash: design/gdd/farming-soil.md c3a42b020395d91a3724a1cc21aba49f4f1533bd
Reviewed-Content-Hash: design/gdd/basket-inventory.md 0c30d0bc2aea75468febf3f3109a111e5ceea122
Reviewed-Content-Hash: design/gdd/rice-jar-wellbeing.md e60f95a92c646123b6f51a3d410ed8bc22d05876
Reviewed-Content-Hash: design/gdd/market-pricing.md 3d4584dc80b961d3cb971b8736f9c0375580000e
Reviewed-Content-Hash: design/gdd/food-processing.md 25c94328bc086ae5de98c8fa2d0033e9a04a0ca2
Reviewed-Content-Hash: design/gdd/homestead-progression.md 14ea35dcd53aa51d89c84779b2061075adec082d
Reviewed-Content-Hash: design/gdd/movement-interaction.md abb3a63db2eb0208d2e321030b65fe7a6500a749

## Review — 2026-12-19 — Verdict: NEEDS REVISION
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 3 | Recommended: 5
Summary: 独立复审提交 `2998fc9` 对 `hud-feedback.md` 的开局引导同步。顶栏第二行开局长句、底栏整行键位开局隐藏、左上三行目的盒作废、行动句全文、近田后必须消失、开局米缸 `4/4` 够吃，都已写入 Core Rules 与新增 AC。玩法数值、底栏 96、顶栏 54 未改。workflow 为 minimal，缺 Player Fantasy 不阻塞。仍有三处阻塞：Core Rules #5 把行动句画进底栏上方 `hint_text` 位置，与已通过视觉规格「Spawn 时 hint_text 保持空、行动句贴田旁」冲突；#5 用「尚未近田且尚未播种」决定是否显示行动句，近田后再走开仍会把已结束的引导唤回；全文未写「盖成红砖楼」开局第一眼不出现、第一次过夜与第一次打开院内面板先到先出现。对向文档尚未与已通过开局规格完全对齐。
Prior verdict resolved: Yes
Findings:
- [BLOCKING] Core Rules #5: 开局行动句改画在底栏上方 `hint_text` 位置；视觉规格 §2.1、§3.3 要求 Spawn 时 `hint_text` 保持空，行动句贴西田旁。
- [BLOCKING] Core Rules #5: 「尚未近田、也尚未播种」会在近田收起后再走开时把行动句唤回；玩法规格 §4 规定本局引导结束后不再唤回。
- [BLOCKING] Core Rules / Acceptance Criteria: 未写「盖成红砖楼」开局第一眼不得出现，以及第一次过夜与第一次打开院内面板先到先出现。
- [RECOMMENDED] Core Rules / AC: 未写 WASD 迈步不关行动句、按 R 后行动句再出现、播种前关院内面板后行动句回到全文。
- [RECOMMENDED] States and Transitions: `NONE` / `YARD` 仍只写「提示行」，未区分开局行动句与现行 `hint_text`，也未写面板打开期间行动句先藏起。
- [RECOMMENDED] Acceptance Criteria: 新增两条可测，但未覆盖走路、近田后走开、红砖楼先到、关面板恢复。
- [RECOMMENDED] 跨文档: `stamina-day-cycle.md` 仍写顶栏次行显示最新 `daily_report` 全文，未排除第 1 天开局长句。
- [RECOMMENDED] 正文未出现「轻引导」档名；行为已按轻引导写收字与一条行动句。
Reviewed-Content-Hash: design/gdd/hud-feedback.md 13970b1b690ce96ae0d6312cf74fb8195eaec3d7
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/game-brief.md 95fbab021634367bc469ee2ecd70464dc333cc82
Reviewed-Content-Hash: data/config.json 4c2fc4a90e333362147c959dae82a5f9634597ee
Reviewed-Content-Hash: design/gdd/calendar-weather.md 591a43aae0fcf94d1608b325e5145e2099a28688
Reviewed-Content-Hash: design/gdd/stamina-day-cycle.md 3925fc37d1aaa831db0c558afc011fa8f8f54048
Reviewed-Content-Hash: design/gdd/farming-soil.md e8f39f8df865c8cf1aea0cc6fc7d63a822e28147
Reviewed-Content-Hash: design/gdd/basket-inventory.md 730c0804ff96255baea8d4de79390203da8c6e3d
Reviewed-Content-Hash: design/gdd/rice-jar-wellbeing.md 666d3248355acd70bf922cf5977a23df33af667e
Reviewed-Content-Hash: design/gdd/market-pricing.md 008d051eda9ae81596923a2e2a73053e13ee09a7
Reviewed-Content-Hash: design/gdd/food-processing.md facecd9f5de5fa3e7444ba94bfd2b89f078e7e12
Reviewed-Content-Hash: design/gdd/homestead-progression.md bcdbfa43fc029085d791734b335ff3ffe6702f79
Reviewed-Content-Hash: design/gdd/movement-interaction.md 9a7c1a97a0eb52fa0b0b0b704ccb756e28121aad
Reviewed-Content-Hash: design/gdd/world-map.md 96e8e9a927d9e8d67c06c2237edc51ae60f1a9ba
Reviewed-Content-Hash: design/gdd/crop-item-data.md f3ba66184d4e93e3abf4674d3368a0b2295853e6
Reviewed-Content-Hash: design/quick-specs/opening-guidance-2026-12-19.md 2206b22d3633cd0503008afbf15071719f6c3494
Reviewed-Content-Hash: design/art/opening-guidance-visual-2026-12-19.md 1eb553ab183261bc502ea9eb64a809dcdcd80a4e
Reviewed-Content-Hash: design/narrative/world-rules.md b57fb4429c4cb7b297a4021f8ff0a49fc2fb2ebc
Reviewed-Content-Hash: design/narrative/narrative-brief.md 94780edceb8fab03172f0fe46738e4878f6791ff
Reviewed-Content-Hash: production/qa/evidence/opening-hints/evidence.md 1f5f7882310b6882af540501ee621ee25a4973d2

## Review — 2026-12-19 — Verdict: APPROVED
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 0 | Recommended: 6
Summary: 独立复审提交 `e647d42` 对 `hud-feedback.md` 的开局引导修订。上一轮三处阻塞已消除：行动句不再画进底栏上方 `hint_text`，站在 Spawn 时现行 `hint_text` 保持空，行动句贴西田旁；结束条件改为近田或本局首次播种先到，禁止用「尚未近田、也尚未播种」决定显示，同一局里走路、切图、过夜不再唤回，按 R 后才再出现；「盖成红砖楼」开局第一眼不得出现，第一次过夜与第一次打开院内面板先到先出现。与已通过玩法规格 `4acf250`、视觉规格 `4d703fd`、brief First minute 及已通过的 `movement-interaction.md` 对齐。玩法数值、底栏 96、顶栏 54、互动半径、Spawn 规则未改。新增开局 AC 可对着 1280×720 截图判定有没有那句、该不该在。workflow 为 minimal，缺 Player Fantasy 不阻塞。
Prior verdict resolved: Yes
Findings:
- [RECOMMENDED] Acceptance Criteria: 开局第一眼 AC 已核行动句不在 `hint_text` 且 Spawn 时 `hint_text` 为空，但未写「贴西田旁、不挡西田北排」；位置仍以视觉规格 §3.3 为准。
- [RECOMMENDED] Acceptance Criteria: 未单列站在 Spawn 按 E / 按 T 后行动句仍在，也未单列第一次成功播种后底栏键位行恢复且行动句不在。
- [RECOMMENDED] Acceptance Criteria: 关面板恢复未写：若此前已第一次打开院内面板，允许同时看到已出现的「盖成红砖楼」短句。
- [RECOMMENDED] Acceptance Criteria: 按 R 重开只核行动句再出现，未重核 Spawn 时 `hint_text` 为空、开局第一眼不得出现「盖成红砖楼」。
- [RECOMMENDED] States and Transitions: `MARKET` 仍只写「同上，加卖菜面板」，未写开局引导未结束时行动句是否仍画。
- [RECOMMENDED] 跨文档: `stamina-day-cycle.md` 仍写顶栏次行显示最新 `daily_report` 全文，未排除第 1 天开局长句。本条为上一轮未写入建议，不阻塞本次通过。
Reviewed-Content-Hash: design/gdd/hud-feedback.md 79b8511ba059141a362e90ab608129a9cf1a96f3
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/game-brief.md 95fbab021634367bc469ee2ecd70464dc333cc82
Reviewed-Content-Hash: design/quick-specs/opening-guidance-2026-12-19.md 2206b22d3633cd0503008afbf15071719f6c3494
Reviewed-Content-Hash: design/art/opening-guidance-visual-2026-12-19.md 1eb553ab183261bc502ea9eb64a809dcdcd80a4e
Reviewed-Content-Hash: design/gdd/movement-interaction.md 9a7c1a97a0eb52fa0b0b0b704ccb756e28121aad
Reviewed-Content-Hash: design/gdd/stamina-day-cycle.md 3925fc37d1aaa831db0c558afc011fa8f8f54048
Reviewed-Content-Hash: design/gdd/calendar-weather.md 591a43aae0fcf94d1608b325e5145e2099a28688
Reviewed-Content-Hash: design/gdd/farming-soil.md e8f39f8df865c8cf1aea0cc6fc7d63a822e28147
Reviewed-Content-Hash: design/gdd/basket-inventory.md 730c0804ff96255baea8d4de79390203da8c6e3d
Reviewed-Content-Hash: design/gdd/rice-jar-wellbeing.md 666d3248355acd70bf922cf5977a23df33af667e
Reviewed-Content-Hash: design/gdd/market-pricing.md 008d051eda9ae81596923a2e2a73053e13ee09a7
Reviewed-Content-Hash: design/gdd/food-processing.md facecd9f5de5fa3e7444ba94bfd2b89f078e7e12
Reviewed-Content-Hash: design/gdd/homestead-progression.md bcdbfa43fc029085d791734b335ff3ffe6702f79
Reviewed-Content-Hash: design/gdd/crop-item-data.md f3ba66184d4e93e3abf4674d3368a0b2295853e6
Reviewed-Content-Hash: design/gdd/world-map.md 96e8e9a927d9e8d67c06c2237edc51ae60f1a9ba
Reviewed-Content-Hash: design/narrative/world-rules.md b57fb4429c4cb7b297a4021f8ff0a49fc2fb2ebc
Reviewed-Content-Hash: design/narrative/narrative-brief.md 94780edceb8fab03172f0fe46738e4878f6791ff
Reviewed-Content-Hash: data/config.json 4c2fc4a90e333362147c959dae82a5f9634597ee
Reviewed-Content-Hash: production/qa/evidence/opening-hints/evidence.md 1f5f7882310b6882af540501ee621ee25a4973d2

## Review — 2026-12-19 — Verdict: APPROVED
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 0 | Recommended: 4
Summary: 独立复审提交 `41cc749` 对 `hud-feedback.md` 的雨丝下落同步。Core Rules 第 7 条已改为雨天斜向下落、远近两层，并写明可玩带 `y = 54` 到 `y = 624`、下端到 `y = 624` 后从 `y = 54` 接回、只从上方进入、左缘走出后下次纵向接回时横向加画面宽度、右侧外预留也只从上方进入、三张地图同一套雨，以及不改下雨概率、自动浇水、雨天播种即湿、不加雨声。Visual/Audio 已写雨丝在动、不挡顶栏字、也不挡底栏。新增两条雨天/晴天验收可在 1280×720 实机判定。与已通过规格 `design/quick-specs/rain-anim-2026-12-19.md`（复审 APPROVED，提交 `25bcf44`）及本轮已定口径对齐。玩法数值、顶栏 54、底栏 96、开局引导条款未改。`design/game-brief.md` 未被这次同步改掉。workflow 为 minimal，缺 Player Fantasy 不阻塞。本次不改 GDD、规格正文和代码。
Prior verdict resolved: Yes
Findings:
- [RECOMMENDED] Acceptance Criteria: 新增雨天条已核雨丝在动、斜向下落、远近两层、可玩带、顶栏字和底栏可读，但未单列下端到 `y = 624` 后从 `y = 54` 接回、不从侧面飞入、三张地图同一套雨。这些口径已写在 Core Rules 第 7 条，细则指向已通过规格。
- [RECOMMENDED] States and Transitions: `NONE` 仍只写「雨」，未写下落循环与远近两层。
- [RECOMMENDED] Acceptance Criteria: 上一轮开局引导建议项仍在，本轮同步未改那些句子，不阻塞本次通过。
- [RECOMMENDED] 跨文档: `stamina-day-cycle.md` 仍写顶栏次行显示最新 `daily_report` 全文，未排除第 1 天开局长句。本条为更早未写入建议，不阻塞本次通过。
Reviewed-Content-Hash: design/gdd/hud-feedback.md b9100e94e0c1d34bb1f25c4f85787e9e1fd644a0
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: /Users/lespark/项目/Duishancun/.claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/game-brief.md 95fbab021634367bc469ee2ecd70464dc333cc82
Reviewed-Content-Hash: design/quick-specs/rain-anim-2026-12-19.md 30693b2ed8468687fd67cca3a965ccee9d4e67d2
Reviewed-Content-Hash: design/gdd/reviews/rain-anim-2026-12-19-review-log.md 4b3b27d8e9c97e11b89313f5ee4261c50120e161
Reviewed-Content-Hash: design/gdd/calendar-weather.md 3cdd3d0126e58e8d3516f01d3d019cd14e552367
Reviewed-Content-Hash: design/gdd/stamina-day-cycle.md 3925fc37d1aaa831db0c558afc011fa8f8f54048
Reviewed-Content-Hash: design/gdd/farming-soil.md e8f39f8df865c8cf1aea0cc6fc7d63a822e28147
Reviewed-Content-Hash: design/gdd/basket-inventory.md 730c0804ff96255baea8d4de79390203da8c6e3d
Reviewed-Content-Hash: design/gdd/rice-jar-wellbeing.md 666d3248355acd70bf922cf5977a23df33af667e
Reviewed-Content-Hash: design/gdd/market-pricing.md 008d051eda9ae81596923a2e2a73053e13ee09a7
Reviewed-Content-Hash: design/gdd/movement-interaction.md 9a7c1a97a0eb52fa0b0b0b704ccb756e28121aad
Reviewed-Content-Hash: design/gdd/food-processing.md facecd9f5de5fa3e7444ba94bfd2b89f078e7e12
Reviewed-Content-Hash: design/gdd/homestead-progression.md bcdbfa43fc029085d791734b335ff3ffe6702f79
Reviewed-Content-Hash: design/gdd/crop-item-data.md f3ba66184d4e93e3abf4674d3368a0b2295853e6
Reviewed-Content-Hash: design/gdd/world-map.md 96e8e9a927d9e8d67c06c2237edc51ae60f1a9ba
Reviewed-Content-Hash: design/narrative/world-rules.md b57fb4429c4cb7b297a4021f8ff0a49fc2fb2ebc
Reviewed-Content-Hash: design/narrative/narrative-brief.md 94780edceb8fab03172f0fe46738e4878f6791ff
Reviewed-Content-Hash: data/config.json 4c2fc4a90e333362147c959dae82a5f9634597ee
Reviewed-Content-Hash: src/main/main.gd fcaf3f80fd93aed0e13d752ba6f187dbb8e4a8fe
Reviewed-Content-Hash: src/main/screen_overlay.gd 597133b1ef37c4b8c0a5a1f7eead508b1c063a1b

