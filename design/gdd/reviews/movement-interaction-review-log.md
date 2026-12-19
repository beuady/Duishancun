# Review Log: movement-interaction.md

## Review — 2026-12-17 — Verdict: APPROVED
Review mode: solo · Workflow: minimal
Scope signal: S
Specialists: none (solo mode)
Blocking items: 0 | Recommended: 0
Summary: 结构完整，准确覆盖 WASD/方向键归一化移动、11 种作物选种、确定性区域分发优先级、`YARD`/`MARKET` 模态面板全部键位、防 `echo` 连发与失败态锁定；同时精准识别并记录了 `farm_world.gd` 中 `hint_text` 与 `interact` 优先级不一致及修房/加工键位待确认项。
Prior verdict resolved: First review
Findings:
- none
Reviewed-Content-Hash: design/gdd/movement-interaction.md abb3a63db2eb0208d2e321030b65fe7a6500a749
Reviewed-Content-Hash: design/registry/entities.yaml 969284ada920d26bcbfcdb38cdb8af73c38ed6fe
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/game-brief.md ab4443b3ce0e5ff0673f5c14fb8f05a9a9a20ec0

## Review — 2026-12-19 — Verdict: NEEDS REVISION
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 1 | Recommended: 3
Summary: 2026-12-19 修订后，Core Rules 与 Spawn / 32 半径 / 水井 AC 已写明：地块提示、高亮、按 E 农活共用 `< 32.0`，院内面板仍走近 `HouseDoor` / `RiceJar` / `PickleJar` 且 `≤ 18.0`，`Spawn` 不计入院内开面板。Acceptance Criteria 第 131 行仍写「角色站在自家院内按 E 打开 YARD」，而 `world-map.md` 院子后勤三角含 `Spawn (7,7)`，与第 132 行 Spawn 不开面板冲突。minimal 档下 Player Fantasy / Formulas / Tuning Knobs 缺失不阻塞。
Prior verdict resolved: No
Findings:
- [BLOCKING] Acceptance Criteria: 「角色站在自家院内，WHEN 按下 E，THEN 打开 YARD 面板」未限定三点 18 px，与同节 Spawn 按 E 不开 YARD、以及 Core Rules「Spawn 不计入院内」冲突。
- [RECOMMENDED] Acceptance Criteria: 开面板 AC 只写走近 `HouseDoor` 或 `RiceJar`，未覆盖 Core Rules 已列入的 `PickleJar`。
- [RECOMMENDED] Core Rules #5: `T` 仍写「仅院内有效」，未写明过夜院内是否包含 `Spawn`；E 规则里的「Spawn 不计入院内」不宜被读成禁止在出生点过夜。
- [RECOMMENDED] Dependencies: `farming-soil.md` 仍把地块 E 写成走近田块，未回写 32 半径；本 GDD 已改，对向文档尚未同步。
Reviewed-Content-Hash: design/gdd/movement-interaction.md 982333b0ed10213473c4b58800a8328e715b9639
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/quick-specs/play-features-2026-12-19.md 089a3059cf2156307d9d5218a0626d602da6b6e4
Reviewed-Content-Hash: design/art/play-features-visual-2026-12-19.md 430c4c4f9c8511e2ed1fa1f7c07462dd6a161d31
Reviewed-Content-Hash: design/gdd/world-map.md dcc21c33739e1df5e8de8a7f71d29489b66c24ab
Reviewed-Content-Hash: design/gdd/crop-item-data.md f3ba66184d4e93e3abf4674d3368a0b2295853e6
Reviewed-Content-Hash: design/gdd/stamina-day-cycle.md 2ae4f1580485a27c147d08ab0955ded1c86d9adc
Reviewed-Content-Hash: design/gdd/farming-soil.md 64f3247c6a7c271115c98adcf41d399068c0c878
Reviewed-Content-Hash: design/gdd/market-pricing.md 008d051eda9ae81596923a2e2a73053e13ee09a7
Reviewed-Content-Hash: design/gdd/food-processing.md facecd9f5de5fa3e7444ba94bfd2b89f078e7e12
Reviewed-Content-Hash: design/gdd/rice-jar-wellbeing.md da5049c2b545f045108275db35cf5732a20ff578
Reviewed-Content-Hash: design/gdd/homestead-progression.md bcdbfa43fc029085d791734b335ff3ffe6702f79
Reviewed-Content-Hash: design/gdd/hud-feedback.md e875d354250c04b626c3065d30288088dead96e8
Reviewed-Content-Hash: design/game-brief.md 7e0945b6a5e6c8782f7b8cfc5e445b1a43afa5c5
Reviewed-Content-Hash: design/narrative/world-rules.md e86cf08ba2da217e5764a6c64e90b2e6e35d167d
Reviewed-Content-Hash: design/narrative/narrative-brief.md 94780edceb8fab03172f0fe46738e4878f6791ff
Reviewed-Content-Hash: data/config.json 4c2fc4a90e333362147c959dae82a5f9634597ee
Reviewed-Content-Hash: src/world/maps/map_farm_home.tscn fa27a3003982e9459a87bd622329c25848044b4c

## Review — 2026-12-19 — Verdict: APPROVED
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 0 | Recommended: 4
Summary: 开面板验收已限定走近 `HouseDoor` / `RiceJar` / `PickleJar` 且 `≤ 18.0`，并写明 `Spawn` 不算这条；另增站在 `Spawn` 按 T 不过夜。Core Rules 过夜判定与开面板同一三点，与玩法规格功能 2 / AC-6.4 对齐。上一轮「站在自家院内按 E 开面板」未限定三点的阻塞已消除。minimal 档下 Player Fantasy / Formulas / Tuning Knobs 缺失不阻塞。
Prior verdict resolved: Yes
Findings:
- [RECOMMENDED] States and Transitions: 仍写「院内按 E → YARD」，未复述三点 `≤ 18.0`；实现时应以 Core Rules 与 Acceptance Criteria 为准。
- [RECOMMENDED] Open Questions: 2026-12-19 确认句写了开面板三点，未写过夜也收窄到同一三点、`Spawn` 按 T 不过夜。
- [RECOMMENDED] Dependencies: `stamina-day-cycle.md` 仍把 T 写成「自家院内 / house_zone」；`farming-soil.md` 仍把地块 E 写成走近田块，未回写 32 半径。本 GDD 已改，对向文档尚未同步。
- [RECOMMENDED] Game Feel: 仍写「喂饱一家四口只需 1 次按键」，修院 / 红砖楼后人口会变成 3 / 2。
Reviewed-Content-Hash: design/gdd/movement-interaction.md 43501246534100ea7e56c7ab8e77e0954e53d905
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/quick-specs/play-features-2026-12-19.md 88e88bd1397db2d93ba946668f26f23d2bab82c4
Reviewed-Content-Hash: design/art/play-features-visual-2026-12-19.md 430c4c4f9c8511e2ed1fa1f7c07462dd6a161d31
Reviewed-Content-Hash: design/gdd/world-map.md dcc21c33739e1df5e8de8a7f71d29489b66c24ab
Reviewed-Content-Hash: design/gdd/crop-item-data.md f3ba66184d4e93e3abf4674d3368a0b2295853e6
Reviewed-Content-Hash: design/gdd/stamina-day-cycle.md 2ae4f1580485a27c147d08ab0955ded1c86d9adc
Reviewed-Content-Hash: design/gdd/farming-soil.md 64f3247c6a7c271115c98adcf41d399068c0c878
Reviewed-Content-Hash: design/gdd/market-pricing.md 008d051eda9ae81596923a2e2a73053e13ee09a7
Reviewed-Content-Hash: design/gdd/food-processing.md facecd9f5de5fa3e7444ba94bfd2b89f078e7e12
Reviewed-Content-Hash: design/gdd/rice-jar-wellbeing.md da5049c2b545f045108275db35cf5732a20ff578
Reviewed-Content-Hash: design/gdd/homestead-progression.md bcdbfa43fc029085d791734b335ff3ffe6702f79
Reviewed-Content-Hash: design/gdd/hud-feedback.md e875d354250c04b626c3065d30288088dead96e8
Reviewed-Content-Hash: design/game-brief.md 7e0945b6a5e6c8782f7b8cfc5e445b1a43afa5c5
Reviewed-Content-Hash: design/narrative/world-rules.md e86cf08ba2da217e5764a6c64e90b2e6e35d167d
Reviewed-Content-Hash: design/narrative/narrative-brief.md 94780edceb8fab03172f0fe46738e4878f6791ff
Reviewed-Content-Hash: data/config.json 4c2fc4a90e333362147c959dae82a5f9634597ee
Reviewed-Content-Hash: src/world/maps/map_farm_home.tscn fa27a3003982e9459a87bd622329c25848044b4c

## Review — 2026-12-19 — Verdict: APPROVED
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 0 | Recommended: 3
Summary: 本轮只补了 States 开面板三点 `≤ 18.0`，以及 Open Questions 写明过夜与开面板同一三点、`Spawn` 按 `T` 不过夜。Core Rules 仍规定地块提示、高亮、按 `E` 农活共用 `< 32.0`，院内仍走近三点且 `≤ 18.0`。对向 GDD 已同步三点与 32 半径。上一轮关于 States / Open Questions / 对向文档未同步的建议项已消除。minimal 档下缺 Player Fantasy / Formulas / Tuning Knobs 不阻塞。
Prior verdict resolved: Yes
Findings:
- [RECOMMENDED] Core Rules #4: `YARD` 面板 `T` 仍写「关闭面板并立即在院内过夜」，未复述三点 `≤ 18.0`。
- [RECOMMENDED] Game Feel: 仍写「喂饱一家四口只需 1 次按键」，修院 / 红砖楼后人口会变成 3 / 2。
- [RECOMMENDED] 跨文档: `food-processing.md` / `homestead-progression.md` / `hud-feedback.md` 仍写「院内面板」或「院内按 U」，未把 `Spawn` 写成开面板或过夜点。
Reviewed-Content-Hash: design/gdd/movement-interaction.md 71269f0dcead3324927876d67f4a85ceae81d1a7
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/quick-specs/play-features-2026-12-19.md 4564a50f98c7f6b0bb3cb94a628f2fc88da45162
Reviewed-Content-Hash: design/art/play-features-visual-2026-12-19.md 430c4c4f9c8511e2ed1fa1f7c07462dd6a161d31
Reviewed-Content-Hash: design/gdd/world-map.md 96e8e9a927d9e8d67c06c2237edc51ae60f1a9ba
Reviewed-Content-Hash: design/gdd/crop-item-data.md f3ba66184d4e93e3abf4674d3368a0b2295853e6
Reviewed-Content-Hash: design/gdd/stamina-day-cycle.md 3925fc37d1aaa831db0c558afc011fa8f8f54048
Reviewed-Content-Hash: design/gdd/farming-soil.md ea15385debcb017e5a6b7ad7f7b77d837c5cada7
Reviewed-Content-Hash: design/gdd/market-pricing.md 008d051eda9ae81596923a2e2a73053e13ee09a7
Reviewed-Content-Hash: design/gdd/food-processing.md facecd9f5de5fa3e7444ba94bfd2b89f078e7e12
Reviewed-Content-Hash: design/gdd/rice-jar-wellbeing.md 666d3248355acd70bf922cf5977a23df33af667e
Reviewed-Content-Hash: design/gdd/homestead-progression.md bcdbfa43fc029085d791734b335ff3ffe6702f79
Reviewed-Content-Hash: design/gdd/hud-feedback.md e875d354250c04b626c3065d30288088dead96e8
Reviewed-Content-Hash: design/game-brief.md 7e0945b6a5e6c8782f7b8cfc5e445b1a43afa5c5
Reviewed-Content-Hash: design/narrative/world-rules.md b57fb4429c4cb7b297a4021f8ff0a49fc2fb2ebc
Reviewed-Content-Hash: design/narrative/narrative-brief.md 94780edceb8fab03172f0fe46738e4878f6791ff
Reviewed-Content-Hash: data/config.json 4c2fc4a90e333362147c959dae82a5f9634597ee
Reviewed-Content-Hash: src/world/maps/map_farm_home.tscn fa27a3003982e9459a87bd622329c25848044b4c

## Review — 2026-12-19 — Verdict: APPROVED
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 0 | Recommended: 5
Summary: 独立复审提交 `2998fc9` 对 `movement-interaction.md` 的开局引导同步。本轮只改 UI Requirements 与 Spawn 按 E / 按 T 两条 AC：补上行动句全文、走路与 Spawn 按键不结束引导、关面板后回到同一句、近田或首次播种先到则必须消失。Core Rules 的地块 `< 32.0`、院内 `≤ 18.0`、`Spawn` 按 E 不开面板不播种、按 T 不过夜均未改。与已通过玩法规格的提示出现/消失口径对齐。workflow 为 minimal，缺 Player Fantasy / Formulas / Tuning Knobs 不阻塞。红砖楼出现时机按规格 §6 不属本文必写范围。
Prior verdict resolved: Yes
Findings:
- [RECOMMENDED] Acceptance Criteria: 已补 Spawn 按 E / 按 T 后行动句仍在，但未单列 WASD 迈步仍在、近田后行动句消失、按 R 后再出现、关面板后回到全文。
- [RECOMMENDED] UI Requirements: 关面板后写「回到同一句」，未复述全文「WASD 走到褐色的地里，按 E 播种。」；实现时应以该全文为准。
- [RECOMMENDED] UI Requirements: 仍写屏幕下方实时显示 `hint_text`，未写明开局行动句不是 `hint_text`，也未写 Spawn 时现行 `hint_text` 为空。
- [RECOMMENDED] Core Rules #4: `YARD` 面板 `T` 仍写「关闭面板并立即在院内过夜」，未复述三点 `≤ 18.0`。
- [RECOMMENDED] Game Feel: 仍写「喂饱一家四口只需 1 次按键」，修院 / 红砖楼后人口会变成 3 / 2。
Reviewed-Content-Hash: design/gdd/movement-interaction.md 9a7c1a97a0eb52fa0b0b0b704ccb756e28121aad
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/quick-specs/play-features-2026-12-19.md b38295aebd1d35366c84edaaf3ea25fbabe41c22
Reviewed-Content-Hash: design/art/play-features-visual-2026-12-19.md da67a6280c965d4bb7f732d605a21bfbfc837867
Reviewed-Content-Hash: design/gdd/world-map.md 96e8e9a927d9e8d67c06c2237edc51ae60f1a9ba
Reviewed-Content-Hash: design/gdd/crop-item-data.md f3ba66184d4e93e3abf4674d3368a0b2295853e6
Reviewed-Content-Hash: design/gdd/stamina-day-cycle.md 3925fc37d1aaa831db0c558afc011fa8f8f54048
Reviewed-Content-Hash: design/gdd/farming-soil.md e8f39f8df865c8cf1aea0cc6fc7d63a822e28147
Reviewed-Content-Hash: design/gdd/market-pricing.md 008d051eda9ae81596923a2e2a73053e13ee09a7
Reviewed-Content-Hash: design/gdd/food-processing.md facecd9f5de5fa3e7444ba94bfd2b89f078e7e12
Reviewed-Content-Hash: design/gdd/rice-jar-wellbeing.md 666d3248355acd70bf922cf5977a23df33af667e
Reviewed-Content-Hash: design/gdd/homestead-progression.md bcdbfa43fc029085d791734b335ff3ffe6702f79
Reviewed-Content-Hash: design/gdd/hud-feedback.md 13970b1b690ce96ae0d6312cf74fb8195eaec3d7
Reviewed-Content-Hash: design/game-brief.md 95fbab021634367bc469ee2ecd70464dc333cc82
Reviewed-Content-Hash: design/narrative/world-rules.md b57fb4429c4cb7b297a4021f8ff0a49fc2fb2ebc
Reviewed-Content-Hash: design/narrative/narrative-brief.md 94780edceb8fab03172f0fe46738e4878f6791ff
Reviewed-Content-Hash: data/config.json 4c2fc4a90e333362147c959dae82a5f9634597ee
Reviewed-Content-Hash: src/world/maps/map_farm_home.tscn fa27a3003982e9459a87bd622329c25848044b4c
Reviewed-Content-Hash: design/quick-specs/opening-guidance-2026-12-19.md 2206b22d3633cd0503008afbf15071719f6c3494
Reviewed-Content-Hash: design/art/opening-guidance-visual-2026-12-19.md 1eb553ab183261bc502ea9eb64a809dcdcd80a4e
Reviewed-Content-Hash: production/qa/evidence/opening-hints/evidence.md 1f5f7882310b6882af540501ee621ee25a4973d2

## Review — 2026-12-19 — Verdict: APPROVED
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 0 | Recommended: 6
Summary: 独立复审提交 `660a719` 对 `movement-interaction.md` 的市场长按调份数同步。Core Rules 第 4 条已写明 `MARKET` 的 `A/D`、`←/→` 仍钳在 `[1, available]`，点一下立刻 ±1，按住先停 `0.40` 秒，等待结束后第一次连调立刻发生，之后每隔 `0.08` 秒连调，松手即停，换行仍复位为 `1`；卖出、卖空、换行、关面板时尚未松开的调份数键立刻停止连调。第 5 条保留全局忽略 `event.echo`，唯一例外由面板按住计时驱动，不把 echo 当调份数输入，也不走 echo 连卖。院内 `A/D` 仍一次拨 1 份。`market-pricing.md` 与 `hud-feedback.md` 未被这次同步改掉，计价和预览仍走原条款。规格「GDD Update Required」要求补的点一下、按住连加、按住 `E` 不连卖三条验收可实机判定。workflow 为 minimal，缺 Player Fantasy / Formulas / Tuning Knobs 不阻塞。互动文档已与已通过规格及本轮两条已定口径对齐。
Prior verdict resolved: Yes
Findings:
- [RECOMMENDED] States and Transitions: `MARKET` 允许输入仍只写 `A/D` 调份数，未写 `←/→` 与按住连调。
- [RECOMMENDED] Acceptance Criteria: 按住连加写「`D`（或 `→`）」，未要求方向键单独再测；未单列按住连减、到头停住、松手停住、换行时仍按住不得连加、按住 `F` 不连卖、院内按住 `D` 仍只拨 1 份。
- [RECOMMENDED] Acceptance Criteria: 按住连加要求核对每隔 `0.08` 秒，实机肉眼难判；规格验收用「能看到 `3`、`4`、`5` 依次出现」。
- [RECOMMENDED] Core Rules #4 MARKET: 未写入规格边界（同时按加减、`A` 与 `←` 同向、空列表无操作、打开面板拟卖为 `1`）。
- [RECOMMENDED] Core Rules #4: `YARD` 面板 `T` 仍写「关闭面板并立即在院内过夜」，未复述三点 `≤ 18.0`。
- [RECOMMENDED] Game Feel: 仍写「喂饱一家四口只需 1 次按键」，修院 / 红砖楼后人口会变成 3 / 2。
Reviewed-Content-Hash: design/gdd/movement-interaction.md 38b97a15d8c6dbfffa64788fcbf91541123cc052
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: /Users/lespark/项目/Duishancun/.claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/quick-specs/market-hold-qty-2026-12-19.md f9d56e09a884e35f0a75a22f8004758e0bd06f48
Reviewed-Content-Hash: design/gdd/reviews/market-hold-qty-2026-12-19-review-log.md 42e17079a30db3a04c10f071658f74814fd2e773
Reviewed-Content-Hash: design/gdd/market-pricing.md 008d051eda9ae81596923a2e2a73053e13ee09a7
Reviewed-Content-Hash: design/gdd/hud-feedback.md 79b8511ba059141a362e90ab608129a9cf1a96f3
Reviewed-Content-Hash: design/gdd/rice-jar-wellbeing.md 666d3248355acd70bf922cf5977a23df33af667e
Reviewed-Content-Hash: design/gdd/farming-soil.md e8f39f8df865c8cf1aea0cc6fc7d63a822e28147
Reviewed-Content-Hash: design/gdd/world-map.md 96e8e9a927d9e8d67c06c2237edc51ae60f1a9ba
Reviewed-Content-Hash: design/gdd/crop-item-data.md f3ba66184d4e93e3abf4674d3368a0b2295853e6
Reviewed-Content-Hash: design/gdd/stamina-day-cycle.md 3925fc37d1aaa831db0c558afc011fa8f8f54048
Reviewed-Content-Hash: design/gdd/food-processing.md facecd9f5de5fa3e7444ba94bfd2b89f078e7e12
Reviewed-Content-Hash: design/gdd/homestead-progression.md bcdbfa43fc029085d791734b335ff3ffe6702f79
Reviewed-Content-Hash: design/game-brief.md 95fbab021634367bc469ee2ecd70464dc333cc82
Reviewed-Content-Hash: design/narrative/world-rules.md b57fb4429c4cb7b297a4021f8ff0a49fc2fb2ebc
Reviewed-Content-Hash: design/narrative/narrative-brief.md 94780edceb8fab03172f0fe46738e4878f6791ff
Reviewed-Content-Hash: design/gdd/basket-inventory.md 730c0804ff96255baea8d4de79390203da8c6e3d
