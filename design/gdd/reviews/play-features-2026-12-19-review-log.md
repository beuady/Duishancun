# Review Log: play-features-2026-12-19.md

## Review — 2026-12-19 — Verdict: NEEDS REVISION
Review mode: solo · Workflow: minimal
Scope signal: L
Specialists: none (solo mode)
Blocking items: 1 | Recommended: 3
Summary: 功能 2 已与独立测算对齐：地块提示、高亮、按 E 农活共用距田心 `< 32.0`；院内面板仍只开 `HouseDoor` / `RiceJar` / `PickleJar` 且半径 `18.0`；站在 `Spawn` 按 E 不播种、不开面板。AC-6.4 仍要求走到含 `Spawn` 在内的四点并完成「院内按 E 开面板、T 过夜」，与功能 2 / AC-2.2 的出生点规则冲突。workflow 为 minimal，缺 8 节 GDD 章节不作为失败理由。
Prior verdict resolved: First review
Findings:
- [BLOCKING] 功能 6 / AC-6.4: 仍要求角色走到 `HouseDoor`、`RiceJar`、`PickleJar`、`Spawn` 并完成「院内按 E 开面板、T 过夜」；功能 2 与 AC-2.2 规定站在 `Spawn (7,7)` 按 E 不开院内面板。
- [RECOMMENDED] 文首基线: 仍写 HEAD `2482c3a`，当前分支已前进。
- [RECOMMENDED] 功能 1 / AC-1.2–AC-1.3: 「明显可区分」偏软，宜改成视觉规格 §1 的像素尺寸与成熟标记。
- [RECOMMENDED] 修复 2: 光标按「背篓数量 > 0」落点，与 `movement-interaction.md` 院内列表「背篓或米缸任一数量 > 0」未写清先后关系。
Reviewed-Content-Hash: design/quick-specs/play-features-2026-12-19.md 089a3059cf2156307d9d5218a0626d602da6b6e4
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/art/play-features-visual-2026-12-19.md 430c4c4f9c8511e2ed1fa1f7c07462dd6a161d31
Reviewed-Content-Hash: design/gdd/movement-interaction.md 982333b0ed10213473c4b58800a8328e715b9639
Reviewed-Content-Hash: design/gdd/world-map.md dcc21c33739e1df5e8de8a7f71d29489b66c24ab
Reviewed-Content-Hash: design/gdd/farming-soil.md 64f3247c6a7c271115c98adcf41d399068c0c878
Reviewed-Content-Hash: design/gdd/rice-jar-wellbeing.md da5049c2b545f045108275db35cf5732a20ff578
Reviewed-Content-Hash: design/gdd/homestead-progression.md bcdbfa43fc029085d791734b335ff3ffe6702f79
Reviewed-Content-Hash: design/gdd/hud-feedback.md e875d354250c04b626c3065d30288088dead96e8
Reviewed-Content-Hash: design/gdd/stamina-day-cycle.md 2ae4f1580485a27c147d08ab0955ded1c86d9adc
Reviewed-Content-Hash: design/gdd/market-pricing.md 008d051eda9ae81596923a2e2a73053e13ee09a7
Reviewed-Content-Hash: design/gdd/food-processing.md facecd9f5de5fa3e7444ba94bfd2b89f078e7e12
Reviewed-Content-Hash: design/gdd/crop-item-data.md f3ba66184d4e93e3abf4674d3368a0b2295853e6
Reviewed-Content-Hash: design/gdd/basket-inventory.md 730c0804ff96255baea8d4de79390203da8c6e3d
Reviewed-Content-Hash: design/game-brief.md 7e0945b6a5e6c8782f7b8cfc5e445b1a43afa5c5
Reviewed-Content-Hash: design/narrative/world-rules.md e86cf08ba2da217e5764a6c64e90b2e6e35d167d
Reviewed-Content-Hash: design/narrative/narrative-brief.md 94780edceb8fab03172f0fe46738e4878f6791ff
Reviewed-Content-Hash: data/config.json 4c2fc4a90e333362147c959dae82a5f9634597ee
Reviewed-Content-Hash: src/world/maps/map_farm_home.tscn fa27a3003982e9459a87bd622329c25848044b4c

## Review — 2026-12-19 — Verdict: APPROVED
Review mode: solo · Workflow: minimal
Scope signal: L
Specialists: none (solo mode)
Blocking items: 0 | Recommended: 4
Summary: 独立复测院子四点距离后，功能 2 仍成立：提示、高亮、按 E 农活共用距田心 `< 32.0`；院内面板仍只开 `HouseDoor` / `RiceJar` / `PickleJar` 且 `≤ 18.0`；站在 `Spawn` 按 E 不播种、不开面板。AC-6.4 已改为四点只要求能走到，开面板与过夜只在走近上述三点时成立，站在 `Spawn` 按 E 不开面板、按 T 不过夜，与功能 2 / AC-2.2 不再冲突。workflow 为 minimal，缺 8 节 GDD 章节不作为失败理由。
Prior verdict resolved: Yes
Findings:
- [RECOMMENDED] 文首基线: 仍写 HEAD `2482c3a`，当前分支已前进。
- [RECOMMENDED] 功能 1 / AC-1.2–AC-1.3: 「明显可区分」偏软，宜改成视觉规格 §1 的像素尺寸与成熟标记。
- [RECOMMENDED] 修复 2: 光标按「背篓数量 > 0」落点，与 `movement-interaction.md` 院内列表「背篓或米缸任一数量 > 0」未写清先后关系。
- [RECOMMENDED] 跨文档: `stamina-day-cycle.md` / `rice-jar-wellbeing.md` 仍写「站在自家院内按 T」；`world-map.md` 院子后勤三角含 `Spawn (7,7)`。本规格已把过夜收窄到三点，对向文档尚未同步。
Reviewed-Content-Hash: design/quick-specs/play-features-2026-12-19.md 88e88bd1397db2d93ba946668f26f23d2bab82c4
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/art/play-features-visual-2026-12-19.md 430c4c4f9c8511e2ed1fa1f7c07462dd6a161d31
Reviewed-Content-Hash: design/gdd/movement-interaction.md 43501246534100ea7e56c7ab8e77e0954e53d905
Reviewed-Content-Hash: design/gdd/world-map.md dcc21c33739e1df5e8de8a7f71d29489b66c24ab
Reviewed-Content-Hash: design/gdd/farming-soil.md 64f3247c6a7c271115c98adcf41d399068c0c878
Reviewed-Content-Hash: design/gdd/rice-jar-wellbeing.md da5049c2b545f045108275db35cf5732a20ff578
Reviewed-Content-Hash: design/gdd/homestead-progression.md bcdbfa43fc029085d791734b335ff3ffe6702f79
Reviewed-Content-Hash: design/gdd/hud-feedback.md e875d354250c04b626c3065d30288088dead96e8
Reviewed-Content-Hash: design/gdd/stamina-day-cycle.md 2ae4f1580485a27c147d08ab0955ded1c86d9adc
Reviewed-Content-Hash: design/gdd/market-pricing.md 008d051eda9ae81596923a2e2a73053e13ee09a7
Reviewed-Content-Hash: design/gdd/food-processing.md facecd9f5de5fa3e7444ba94bfd2b89f078e7e12
Reviewed-Content-Hash: design/gdd/crop-item-data.md f3ba66184d4e93e3abf4674d3368a0b2295853e6
Reviewed-Content-Hash: design/gdd/basket-inventory.md 730c0804ff96255baea8d4de79390203da8c6e3d
Reviewed-Content-Hash: design/game-brief.md 7e0945b6a5e6c8782f7b8cfc5e445b1a43afa5c5
Reviewed-Content-Hash: design/narrative/world-rules.md e86cf08ba2da217e5764a6c64e90b2e6e35d167d
Reviewed-Content-Hash: design/narrative/narrative-brief.md 94780edceb8fab03172f0fe46738e4878f6791ff
Reviewed-Content-Hash: data/config.json 4c2fc4a90e333362147c959dae82a5f9634597ee
Reviewed-Content-Hash: src/world/maps/map_farm_home.tscn fa27a3003982e9459a87bd622329c25848044b4c

## Review — 2026-12-19 — Verdict: APPROVED
Review mode: solo · Workflow: minimal
Scope signal: L
Specialists: none (solo mode)
Blocking items: 0 | Recommended: 4
Summary: 本轮玩法规格只改了文首基线，功能正文未改。独立复测后，功能 2 / AC-6.4 仍与已同步 GDD 一致：地块提示、高亮、按 `E` 农活共用距田心 `< 32.0`；开面板和过夜只走近 `HouseDoor` / `RiceJar` / `PickleJar` 且 `≤ 18.0`；`Spawn` 只要求能走到，按 `E` 不开面板、不播种，按 `T` 不过夜。上一轮「对向文档尚未同步」的建议项已消除。workflow 为 minimal，缺 8 节 GDD 章节不作为失败理由。
Prior verdict resolved: Yes
Findings:
- [RECOMMENDED] 文首基线: 现写 HEAD `61d613f`，当前分支 HEAD 已是 `e1c62d7`。
- [RECOMMENDED] 功能 1 / AC-1.2–AC-1.3: 「明显可区分」偏软，宜改成视觉规格 §1 的像素尺寸与成熟标记。
- [RECOMMENDED] 修复 2: 光标按「背篓数量 > 0」落点，与 `movement-interaction.md` 院内列表「背篓或米缸任一数量 > 0」未写清先后关系。
- [RECOMMENDED] 跨文档: `world-rules.md`「什么可能」仍写「在院子里过夜」，「什么不可能」已改成三点判定且 `Spawn` 不能过夜；`food-processing.md` / `homestead-progression.md` / `hud-feedback.md` 仍写「院内面板」，未把 `Spawn` 写成开面板或过夜点。
Reviewed-Content-Hash: design/quick-specs/play-features-2026-12-19.md 4564a50f98c7f6b0bb3cb94a628f2fc88da45162
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/art/play-features-visual-2026-12-19.md 430c4c4f9c8511e2ed1fa1f7c07462dd6a161d31
Reviewed-Content-Hash: design/gdd/movement-interaction.md 71269f0dcead3324927876d67f4a85ceae81d1a7
Reviewed-Content-Hash: design/gdd/world-map.md 96e8e9a927d9e8d67c06c2237edc51ae60f1a9ba
Reviewed-Content-Hash: design/gdd/farming-soil.md ea15385debcb017e5a6b7ad7f7b77d837c5cada7
Reviewed-Content-Hash: design/gdd/rice-jar-wellbeing.md 666d3248355acd70bf922cf5977a23df33af667e
Reviewed-Content-Hash: design/gdd/homestead-progression.md bcdbfa43fc029085d791734b335ff3ffe6702f79
Reviewed-Content-Hash: design/gdd/hud-feedback.md e875d354250c04b626c3065d30288088dead96e8
Reviewed-Content-Hash: design/gdd/stamina-day-cycle.md 3925fc37d1aaa831db0c558afc011fa8f8f54048
Reviewed-Content-Hash: design/gdd/market-pricing.md 008d051eda9ae81596923a2e2a73053e13ee09a7
Reviewed-Content-Hash: design/gdd/food-processing.md facecd9f5de5fa3e7444ba94bfd2b89f078e7e12
Reviewed-Content-Hash: design/gdd/crop-item-data.md f3ba66184d4e93e3abf4674d3368a0b2295853e6
Reviewed-Content-Hash: design/gdd/basket-inventory.md 730c0804ff96255baea8d4de79390203da8c6e3d
Reviewed-Content-Hash: design/game-brief.md 7e0945b6a5e6c8782f7b8cfc5e445b1a43afa5c5
Reviewed-Content-Hash: design/narrative/world-rules.md b57fb4429c4cb7b297a4021f8ff0a49fc2fb2ebc
Reviewed-Content-Hash: design/narrative/narrative-brief.md 94780edceb8fab03172f0fe46738e4878f6791ff
Reviewed-Content-Hash: data/config.json 4c2fc4a90e333362147c959dae82a5f9634597ee
Reviewed-Content-Hash: src/world/maps/map_farm_home.tscn fa27a3003982e9459a87bd622329c25848044b4c
