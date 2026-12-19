# Review Log: audio-gdd-sync-2026-12-19

## Review — 2026-12-19 — Verdict: NEEDS REVISION
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 1 | Recommended: 2
Summary: 独立复审同步提交 `d9126aa` 后的范围正文，对照源是已通过的短规格 `design/quick-specs/audio-bgm-2026-12-19.md`、声音圣经 `design/audio/sound-bible.md`、事件清单 `design/audio/audio-duishancun.md`（规格所在提交 `32ca014`，复审 `b2d61a5`）。简报 Out of scope 已拿掉音效；菜单、存档、NPC 对话、天气病虫害仍不做。系统索引把音效写成 Presentation / Polish 小系统，依赖世界地图、日程天气、移动互动、体力过夜和 HUD，并写明不改体力、价格、天气概率、过夜和胜负。点名的九份 GDD 已去掉音效 Cut、不加雨声、Cut 雨声与集市环境音，改成 6 条全新分地图晴雨 BGM、共用雨声、三张地图底噪、必做短音、关键玩法仍靠画面；`git show d9126aa` 未改玩法数值。重开音只在重开真正生效时播；BGM 不用 `morning_loop`。story-019、story-020、代码和音频文件未被这次同步改动。阻塞在已通过的雨丝规格：`design/quick-specs/rain-anim-2026-12-19.md` 仍写不加雨声，并写「`calendar-weather.md` 首版 Cut 雨声保持不变」，与已改的天气 GDD 和 HUD GDD 打架。实现雨声时无法同时满足雨丝规格验收「没有雨声」和天气 GDD「播共用雨声」。本轮不改雨丝规格正文。workflow 为 minimal，缺 8 节 GDD 章节不作为失败理由。本次不改 GDD、规格正文和代码。
Prior verdict resolved: First review

### Completeness
workflow 为 `minimal`，不因缺 8 节判失败。`gdd-structure-check.sh` 对 `calendar-weather.md` 报 PRESENT: Overview, Detailed Rules, Edge Cases, Dependencies, Acceptance Criteria；ABSENT: Player Fantasy, Formulas, Tuning Knobs。对 `hud-feedback.md` 报 PRESENT: Overview, Detailed Rules, Formulas, Edge Cases, Dependencies, Tuning Knobs, Acceptance Criteria；ABSENT: Player Fantasy。对短规格报 PRESENT: Overview, Tuning Knobs, Acceptance Criteria；ABSENT: Player Fantasy, Detailed Rules, Formulas, Edge Cases, Dependencies。按任务约定视为预期。

当前分支 `dev/1.0.0`，HEAD 为 `d9126aa`。新鲜度：`design/gdd/reviews/audio-gdd-sync-2026-12-19-review-log.md` 为 RECEIPT: NONE，故做全文复审。工作区干净。

### Dependency Graph
点名对照文件均存在：
- ✓ design/game-brief.md
- ✓ design/gdd/systems-index.md
- ✓ design/gdd/calendar-weather.md
- ✓ design/gdd/hud-feedback.md
- ✓ design/gdd/world-map.md
- ✓ design/gdd/farming-soil.md
- ✓ design/gdd/stamina-day-cycle.md
- ✓ design/gdd/market-pricing.md
- ✓ design/gdd/food-processing.md
- ✓ design/gdd/homestead-progression.md
- ✓ design/gdd/movement-interaction.md
- ✓ design/quick-specs/audio-bgm-2026-12-19.md
- ✓ design/audio/sound-bible.md
- ✓ design/audio/audio-duishancun.md
- ✓ design/quick-specs/rain-anim-2026-12-19.md
- ✓ design/narrative/world-rules.md
- ✓ production/epics/duishancun/story-019-rain-fall-wrap.md
- ✓ production/epics/duishancun/story-020-rain-layers-maps.md
- ✓ data/config.json（`stamina_max` `12`，`rain_chance` `0.28`，`rain_from_day` `2`）

系统索引第 13 项依赖 2、3、4、5、12，对应 GDD 都在。

### Registry Values
检索了 registry 全部 `name`，以及体力、下雨概率、修院花费、红砖楼花费、赶集 1.6 等键。`d9126aa` 对各 GDD 的 diff 只改音效句和部分 Last Updated，没有改 `rain_chance` `0.28`、`rain_from_day` `2`、体力上限 `12`、过夜 7 步、卖价公式、加工 1.5 倍或胜负条件。与 `data/config.json` 及 registry 一致。未发现改写注册表数值。

### 对照结论（任务指定项）
1. **简报 Out of scope。** `design/game-brief.md` Out of scope 现为「菜单、存档、美术、NPC 对话、天气病虫害」。音效已不在不做列表。Features 新增「音效和 BGM：6 条全新分地图晴雨 BGM，雨声共用一条，三张地图底噪，必做短音。关键玩法仍靠画面。」菜单、存档、NPC 对话、天气病虫害仍不做。
2. **系统索引。** 第 13 项「音效与背景音乐」Category 为 Polish，Priority 为「本版小系统」，Design Doc 指向短规格，Depends On 为 `2, 3, 4, 5, 12`。Overview 与 Polish Layer 写明只播声音，不改体力、价格、天气概率、过夜步骤或胜负条件。Full Vision 列表已去掉音效。原 12 个 MVP 系统的 Depends On 未改。
3. **九份 GDD。** `calendar-weather.md` Visual/Audio 已改为共用雨声循环、地图底噪、晴雨仍靠画面。`hud-feedback.md` Core Rules 第 7 条不再写「不加雨声」，改为雨天可播共用雨声但晴雨仍靠画面；Visual/Audio 不再写「音效属 Cut」。`world-map.md`、`farming-soil.md`、`stamina-day-cycle.md`、`market-pricing.md`、`food-processing.md`、`homestead-progression.md` 的音效 Cut 句已改成对应短音或 BGM，并写关键玩法仍靠画面、不改数值。`movement-interaction.md` 补了开面板、关面板、切图短音，走路不播脚步，R 重开只在真正生效时播。点名 GDD 正文已无「音效属 Cut」「不加雨声」「Cut 雨声与集市环境音」。
4. **重开音与 BGM。** 短规格 Core Rules 第 6 条、事件清单事件 11、圣经 Adaptive Music、以及 `movement-interaction.md` 新句，都写只有重开真正生效才播重开音。三份声音稿仍写 BGM 全部新作，`morning_loop.wav` 不得作为任何一条或候选。仓库无 wav / ogg / mp3。
5. **已收口故事与雨丝规格。** `git diff b2d61a5 d9126aa` 未触及 story-019、story-020。story-019 仍写「不加雨声」；story-020 验收仍写「没有雨声」「不加雨声」。这是已收口雨丝画面故事的原文，按任务保持不改。`rain-anim-2026-12-19.md` 仍写「不加雨声」、§7.4「不加雨声，不加集市环境音。`calendar-weather.md` 首版 Cut 雨声保持不变」、Affected Systems「音效 | 仍不做雨声」、No regression「没有雨声」。该规格复审结论仍是 APPROVED。这些句子现在与已改的 `calendar-weather.md`、`hud-feedback.md` 冲突，见阻塞项。
6. **代码与音频文件。** `d9126aa` 只改 15 份文档。`src/`、`assets/`、`project.godot` 相对 `b2d61a5` 无 diff。`src/` 无 `AudioStream`。仓库无拷入音频文件。

### Required Before Implementation
1. [BLOCKING] `design/quick-specs/rain-anim-2026-12-19.md` Design Delta、「明确不改」第 4 条、Affected Systems「音效」、Acceptance Criteria No regression：仍写不加雨声、没有雨声，并写 `calendar-weather.md` 首版 Cut 雨声保持不变。同步后的 `calendar-weather.md` 第 90 行要求雨天播共用雨声循环 `amb_weather_rain_loop`；`hud-feedback.md` 第 52 行写雨天可播共用雨声。雨丝规格仍被这两份 GDD 引为雨丝画法细则。实现雨声时，无法同时交出雨丝规格的「没有雨声」和天气 GDD 的共用雨声。这会挡住声音实现。本轮按任务不改雨丝规格正文，须另开修订后再复审。已收口 story-019、story-020 的「没有雨声 / 不加雨声」按任务保持原文，不单列为这次同步的阻塞。

### Recommended Revisions
1. [RECOMMENDED] `design/gdd/systems-index.md` Progress Tracker 把 Design docs started / reviewed / approved 写成 13。音效没有独立 GDD，设计记录是短规格。宜改计数口径，避免被读成第 13 份 GDD 已审完。
2. [RECOMMENDED] 同文件「MVP（12 项）：本版范围即 Features 列表加上目标与失败条件、HUD」。Features 现已包含音效和 BGM，而音效不是 MVP。宜改成不把 Features 全文等同于 12 项 MVP。

### Specialist Disagreements
solo 模式，未召专项代理。

### Nice-to-Have
1. `movement-interaction.md` Core Rules 第 5 条仍写按 `R` 立即重开，与现行代码一致。声音句已写重开音跟真正生效走。若以后落地确认框，玩法句宜与声音句一起改。
2. `design/narrative/world-rules.md` 已改成音效和 BGM 本版要做。叙事基线与简报同向。

### Scope Signal
Rough scope signal: M（producer should verify before sprint planning）

同步本身是文档范围句。挡住实现的是雨丝规格与天气 GDD 的雨声口径冲突。

### Verdict: NEEDS REVISION（需要修改）

Findings:
- [BLOCKING] rain-anim: 仍写不加雨声，并声称 calendar-weather 继续 Cut 雨声，与已改天气 GDD 冲突，挡住雨声实现。
- [RECOMMENDED] systems-index Progress Tracker: 13 份设计文档计数把短规格算成 GDD。
- [RECOMMENDED] systems-index MVP 句: 「本版范围即 Features 列表」与音效非 MVP 不一致。
Reviewed-Content-Hash: design/game-brief.md 85b2429063975f82a7d96035604e27bdf812aefb
Reviewed-Content-Hash: design/gdd/systems-index.md 36c244e41f906a360ff2dcebd11e282ec3a82863
Reviewed-Content-Hash: design/gdd/calendar-weather.md 4c20f97af8d9d02c547c870924454301b9a87b4b
Reviewed-Content-Hash: design/gdd/hud-feedback.md b3ac8944feb6a59ebe9c0405c2369f84f18938ce
Reviewed-Content-Hash: design/gdd/world-map.md 87137256159fc3a5ab5fa7445299af237af4474d
Reviewed-Content-Hash: design/gdd/farming-soil.md 57ea5687976b2e53ff2720ee8f4e1dd92db266f3
Reviewed-Content-Hash: design/gdd/stamina-day-cycle.md 1244d0ae2357dfda5b0a8c2c5daf97b287ecc23a
Reviewed-Content-Hash: design/gdd/market-pricing.md 6b3454ef300bb7be4043c22b63c91eaa8211eb4a
Reviewed-Content-Hash: design/gdd/food-processing.md 9b7160054ac210d9c896219cfb7e308722d945d0
Reviewed-Content-Hash: design/gdd/homestead-progression.md 7bf8a418054f2489995cab2d5bff8e3f64d114c9
Reviewed-Content-Hash: design/gdd/movement-interaction.md fe590ba7a0a4ac37542ec6b36d6998056bca6432
Reviewed-Content-Hash: design/quick-specs/audio-bgm-2026-12-19.md 84f01f4a5012b11166464405c666c27a25dcdd42
Reviewed-Content-Hash: design/audio/sound-bible.md 57ca667f6228a26a7482da229d3c5387a64f3262
Reviewed-Content-Hash: design/audio/audio-duishancun.md 0dce77f13e07a91feaf7e99aec3b28e9ce3f5b4a
Reviewed-Content-Hash: design/quick-specs/rain-anim-2026-12-19.md 30693b2ed8468687fd67cca3a965ccee9d4e67d2
Reviewed-Content-Hash: design/narrative/world-rules.md 39a121c5390eace5b795ea231ad2fe901af41bde
Reviewed-Content-Hash: production/epics/duishancun/story-019-rain-fall-wrap.md 364a0e9e4ccc28aa8041f93f677bdea07e5f9819
Reviewed-Content-Hash: production/epics/duishancun/story-020-rain-layers-maps.md c178aa203c6b859b855e6d185d83f2be8c0aaeb1
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: data/config.json 4c2fc4a90e333362147c959dae82a5f9634597ee

## Review — 2026-12-19 — Verdict: APPROVED
Review mode: solo · Workflow: minimal
Scope signal: S
Specialists: none (solo mode)
Blocking items: 0 | Recommended: 3
Summary: 对向复审提交 `12226b9` 对雨丝规格和系统索引的修订。对照源是上一轮需要修改的记录（本文件，提交 `c77e336`）、已通过声音设计三份、已同步的 `calendar-weather.md` 与 `hud-feedback.md`，以及已收口的 story-019、story-020。雨丝规格已去掉不加雨声、没有雨声、仍不做雨声，也不再声称天气 GDD 继续 Cut 雨声；本规格只管雨丝画面，雨天可以播共用雨声循环 `amb_weather_rain_loop`，雨声不是唯一天气信号，关掉声音后仍须能从画面判断晴雨。雨丝怎么画、远近两层、接回、不挡顶栏底栏、三张地图同一套雨、不改下雨概率和雨天浇水，正文未被改坏。系统索引不再把音效短规格算成第 13 份已审完的 GDD，也不再把 Features 全文等同于 12 项 MVP。story-019、story-020 验收原文、三份已通过声音设计、代码和音频文件均未被这次修订改动。workflow 为 minimal，缺 8 节 GDD 章节不作为失败理由。本次不改 GDD、规格正文和代码。
Prior verdict resolved: Yes

### Completeness
workflow 为 `minimal`，不因缺 8 节判失败。`gdd-structure-check.sh` 对雨丝短规格报 PRESENT: Acceptance Criteria；ABSENT: Overview, Player Fantasy, Detailed Rules, Formulas, Edge Cases, Dependencies, Tuning Knobs。对 `calendar-weather.md` 报 PRESENT: Overview, Detailed Rules, Edge Cases, Dependencies, Acceptance Criteria；ABSENT: Player Fantasy, Formulas, Tuning Knobs。对 `hud-feedback.md` 报 PRESENT: Overview, Detailed Rules, Formulas, Edge Cases, Dependencies, Tuning Knobs, Acceptance Criteria；ABSENT: Player Fantasy。对 `systems-index.md` 报 PRESENT: Overview；其余 8 节标题 ABSENT。按任务约定视为预期。

当前分支 `dev/1.0.0`，HEAD 为 `12226b9`。新鲜度：雨丝规格与系统索引相对上次 stamp 为 CHANGED，故做全文复审。registry、技能文件、三份声音设计、天气 GDD、HUD GDD、简报、story-019、story-020、`data/config.json` 为 UNCHANGED。工作区干净。

### Dependency Graph
点名对照文件均存在：
- ✓ design/quick-specs/rain-anim-2026-12-19.md
- ✓ design/gdd/systems-index.md
- ✓ design/gdd/calendar-weather.md
- ✓ design/gdd/hud-feedback.md
- ✓ design/quick-specs/audio-bgm-2026-12-19.md
- ✓ design/audio/sound-bible.md
- ✓ design/audio/audio-duishancun.md
- ✓ design/game-brief.md
- ✓ design/gdd/world-map.md
- ✓ design/gdd/farming-soil.md
- ✓ design/gdd/stamina-day-cycle.md
- ✓ design/gdd/movement-interaction.md
- ✓ design/narrative/world-rules.md
- ✓ production/epics/duishancun/story-019-rain-fall-wrap.md
- ✓ production/epics/duishancun/story-020-rain-layers-maps.md
- ✓ data/config.json（`stamina_max` `12`，`rain_chance` `0.28`，`rain_from_day` `2`）

系统索引第 13 项依赖 2、3、4、5、12，对应 GDD 都在。雨丝规格点名的 HUD、天气、简报与声音短规格都在。

### Registry Values
检索了 registry 全部 `name`，以及 `rain_chance`、`rain_from_day`、`0.28`、`stamina_max`。雨丝规格只重申 `weather.rain_from_day` 默认 `2`、`weather.rain_chance` 默认 `0.28`，与 `data/config.json` 及 `calendar-weather.md` 一致。远层颜色透明度 `0.28` 是画面常量，不是下雨概率。系统索引未改玩法数值。未发现改写注册表数值。

### 上次阻塞是否收口
1. **雨丝规格雨声口径。已解决。** 上次阻塞是雨丝规格仍写不加雨声、没有雨声、仍不做雨声，并写 `calendar-weather.md` 首版 Cut 雨声保持不变。本次全文检索这四类句子，雨丝规格内为零命中。Design Delta、§7.4、Affected Systems「音效」、No regression、GDD Update Required 都改成：本规格只管雨丝画面；雨天可以播共用雨声循环 `amb_weather_rain_loop`；细则见声音短规格；雨声不是唯一天气信号；关掉声音后仍须能从顶栏、天空色和雨丝判断晴雨。
2. **系统索引计数与 MVP 句。已解决。** 上次建议把 Design docs 计数从 13 改开，并把「本版范围即 Features 列表」改掉。本次 Progress Tracker 改为 Design docs 12、Audio short spec 1，并写明第 13 项没有独立 GDD。MVP 句改为上表第 1–12 项，Features 另含音效和 BGM，音效不是这 12 项 MVP 之一。

### 对照结论（任务指定项）
1. **雨丝规格不再禁止雨声，也不再声称天气 GDD 继续 Cut 雨声。** 见上一节。文首审核状态改为待复审，并写明本次只改雨声口径。
2. **雨丝画面规则没有被改坏。** `git show 12226b9` 未改 New Rules §1–§6、§7.1–§7.3、§7.5–§7.7，也未改除 No regression 以外的验收条。斜向下落、可玩带 `y = 54` 到 `y = 624` 接回、不从侧面飞入、远近两层默认值、打散格子、不挡顶栏底栏、三张地图同一套雨、不改 `rain_chance` `0.28` / `rain_from_day` `2`、雨天自动浇水与播种即湿，原文仍在。Design Delta 里画面规则句只把末尾「不加雨声」换成雨声口径，画面部分未改。
3. **雨声口径与已通过声音设计、已改天气 GDD 和 HUD GDD 一致。** 声音短规格 Core Rules 第 3、8 条、圣经「画面先于声音」、事件清单事件 15 与 §2.4，都写共用 `amb_weather_rain_loop`、雨声不是唯一天气信号、关掉声音后仍能从画面判断晴雨。`calendar-weather.md` 第 90 行与雨丝规格 Design Delta 所引天气音效句一致。`hud-feedback.md` Core Rules 第 7 条写雨天可播共用雨声，晴雨仍先看顶栏、天空色和雨丝。雨丝规格声明自己只管画面、不规定雨声怎么播，把播放细则交给声音短规格，因此「可以播」与天气 GDD、声音短规格的「并播」不打架。
4. **已收口 story-019、story-020 验收原文没被改。** 两份故事相对 `c77e336` 无 diff，哈希与上次 stamp 相同。story-019 实现说明仍写「不加雨声」；story-020 No regression 仍写「没有雨声」。这是已收口雨丝画面故事的原文，按任务保持不改，不单列为这次修订的阻塞。
5. **系统索引计数与 MVP 口径。** Design docs started / reviewed / approved 为 12；Audio short spec 三项为 1。MVP 句不再把 Features 全文等同于 12 项 MVP。第 13 项仍指向短规格，Status 仍为 Approved。
6. **代码、音频文件与已通过声音设计。** `12226b9` 只改雨丝规格和系统索引。`src/`、`assets/`、`project.godot` 相对 `c77e336` 无 diff。`src/` 无 `AudioStream`。仓库无 wav / ogg / mp3。三份声音设计哈希与上次 stamp 相同：`audio-bgm-2026-12-19.md` `84f01f4a`，`sound-bible.md` `57ca667f`，`audio-duishancun.md` `0dce77f1`。

### Required Before Implementation
无。

### Recommended Revisions
1. [RECOMMENDED] `design/quick-specs/rain-anim-2026-12-19.md` Design Delta 仍把 HUD 引成「雨天天空用 `SKY_RAIN`，并画斜雨丝」和「雨丝只在 `is_rainy` 时画，不遮住顶栏文字」，把天气 GDD 引成「并在全屏绘制斜雨丝」。现行 `hud-feedback.md` 第 49、152 行和 `calendar-weather.md` 第 88 行已写成下落循环、远近两层、不挡底栏。画面细则仍以本规格 New Rules 为准，不挡住雨声实现；若再改规格，宜把「Current GDD says」换成现行句子。
2. [RECOMMENDED] 同文件 GDD Update Required 仍写审核通过并实现后再改 HUD 第 7 条、HUD Visual/Audio 和天气 GDD 的雨丝句。这三处现行正文已经写了下落循环。本步按任务不改规格正文。
3. [RECOMMENDED] 已通过声音短规格 Core Rules 第 9 条仍写「已收口雨丝故事和雨丝规格正文仍保持原样」。雨丝规格现已按上次复审改了雨声口径。按任务不改三份声音设计；实现雨声时以天气 GDD、HUD GDD 和声音短规格的播放规则为准，不以这句历史范围说明为准。

### Specialist Disagreements
solo 模式，未召专项代理。

### Nice-to-Have
1. 雨丝规格 No regression 写「雨声若在播，也不得挡住从画面判断晴雨」，能在实机上判定画面仍可读。雨声是否必须播，仍由声音短规格验收，不由本规格单独收口。
2. `design/narrative/world-rules.md` 仍写音效和 BGM 本版要做、关键玩法仍靠画面，与本次口径同向。

### Scope Signal
Rough scope signal: S（producer should verify before sprint planning）

本次只核雨丝规格雨声口径和系统索引计数。画面规则已在先前复审通过。

### Verdict: APPROVED（通过）

Findings:
- [RECOMMENDED] rain-anim Design Delta: 「Current GDD says」仍引同步前的雨丝画面句。
- [RECOMMENDED] rain-anim GDD Update Required: 仍把已写入 GDD 的雨丝画面句写成待改。
- [RECOMMENDED] audio-bgm Core Rules 第 9 条: 仍写雨丝规格正文保持原样；按任务不改声音设计。
Reviewed-Content-Hash: design/quick-specs/rain-anim-2026-12-19.md 9c8d3f9ddc0240c897bb3bf684483461a7f0791c
Reviewed-Content-Hash: design/gdd/systems-index.md 1e80c5619b63724bd67e66d922058875cf9ae301
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/quick-specs/audio-bgm-2026-12-19.md 84f01f4a5012b11166464405c666c27a25dcdd42
Reviewed-Content-Hash: design/audio/sound-bible.md 57ca667f6228a26a7482da229d3c5387a64f3262
Reviewed-Content-Hash: design/audio/audio-duishancun.md 0dce77f13e07a91feaf7e99aec3b28e9ce3f5b4a
Reviewed-Content-Hash: design/gdd/calendar-weather.md 4c20f97af8d9d02c547c870924454301b9a87b4b
Reviewed-Content-Hash: design/gdd/hud-feedback.md b3ac8944feb6a59ebe9c0405c2369f84f18938ce
Reviewed-Content-Hash: design/game-brief.md 85b2429063975f82a7d96035604e27bdf812aefb
Reviewed-Content-Hash: design/narrative/world-rules.md 39a121c5390eace5b795ea231ad2fe901af41bde
Reviewed-Content-Hash: production/epics/duishancun/story-019-rain-fall-wrap.md 364a0e9e4ccc28aa8041f93f677bdea07e5f9819
Reviewed-Content-Hash: production/epics/duishancun/story-020-rain-layers-maps.md c178aa203c6b859b855e6d185d83f2be8c0aaeb1
Reviewed-Content-Hash: data/config.json 4c2fc4a90e333362147c959dae82a5f9634597ee
Reviewed-Content-Hash: design/gdd/world-map.md 87137256159fc3a5ab5fa7445299af237af4474d
Reviewed-Content-Hash: design/gdd/farming-soil.md 57ea5687976b2e53ff2720ee8f4e1dd92db266f3
