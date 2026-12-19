# Review Log: audio-bgm-2026-12-19.md

## Review — 2026-12-19 — Verdict: NEEDS REVISION
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 3 | Recommended: 6
Summary: 三份声音设计按同一套待审稿审核：短规格 `design/quick-specs/audio-bgm-2026-12-19.md`、声音圣经 `design/audio/sound-bible.md`、事件清单 `design/audio/audio-duishancun.md`。规格分类是 New Small System，三份审核状态仍是待审；主人要求按指南做音效和 BGM，不等于本次审核通过。对照简报、系统索引、相关 GDD、已收口雨丝故事和 `src/main/main.gd` 现行路径后，声音只陪伴、不改体力价格天气过夜胜负，6 条分地图晴雨 BGM 的起停与切图接法，以及任务点名的必做音效和画面兜底，大体已经写上。本步提交 `c7c3463` 也没有改简报 Out of scope、各 GDD 音效 Cut、代码或音频文件。阻塞有三处：事件清单把「按 R 立刻重开」写成定案，会和即将到来的 R 重开二次确认抢同一条触发；§8 开放问题把雨声条数、其他拒绝用哪一声、赶集日要不要加层留给程序员猜，而资产表和命名已经暗示另一套答案；胜负后 BGM「收到很轻或停」仍是二选一。workflow 为 minimal，缺 8 节 GDD 章节不作为失败理由。本次不改规格正文、GDD 和代码。
Prior verdict resolved: First review

### Completeness
workflow 为 `minimal`，本套文件不是 GDD，不要求 8 节。`gdd-structure-check.sh` 对短规格报 PRESENT: Overview, Tuning Knobs, Acceptance Criteria；ABSENT: Player Fantasy, Detailed Rules, Formulas, Edge Cases, Dependencies。对 `sound-bible.md` 与 `audio-duishancun.md` 报 8 节均 ABSENT，因为这两份用的是声音圣经和事件清单标题，不是 GDD 标题。按任务约定视为预期，不据此判失败。短规格自有 Overview、Core Rules、Tuning Knobs、Acceptance Criteria；事件清单自有范围、BGM、音效事件、画面兜底、混音、资产估计、开放问题；圣经自有 Audio Vision、Music Direction、Sound Effects、Mixing、Technical Specifications、Accessibility。

当前分支 `dev/1.0.0`，HEAD 为 `c7c3463`。新鲜度为 RECEIPT: NONE，三份目标文件均为 NEW，故做全文审核。

### Dependency Graph
本文无 GDD 式 Dependencies 节。点名对照文件均存在：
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
- ✓ design/narrative/world-rules.md
- ✓ design/narrative/narrative-brief.md
- ✓ production/epics/duishancun/story-019-rain-fall-wrap.md（任务写的 `duishancun-mvp/story-019-rain-streaks.md` 不存在，按仓库里已收口的 story-019 对照）
- ✓ production/epics/duishancun/story-020-rain-layers-maps.md（任务写的 `story-020-rain-layers.md` 不存在，按仓库里已收口的 story-020 对照）
- ✓ src/main/main.gd（按 R `_reset()`、按 E 农活与开面板、切图、过夜、没体力拒绝）
- ✓ src/world/farm_world.gd
- ✓ src/world/map_router.gd（`PORTAL_COOLDOWN` `0.35`）
- ✓ data/config.json（`stamina_max` `12`，`rain_chance` `0.28`，修院 `200`，红砖楼 `500`）

短规格 Affected Systems 点名的世界地图、日程天气、移动互动、体力过夜、农耕、市场、加工、家园、HUD，对应 GDD 都在。

### Registry Values
检索了 registry 全部 `name`，以及体力、修院花费、红砖楼花费、下雨概率等键。三份声音稿没有改写作物、地力、产量或房屋数值。事件清单写到的播种扣 1 点体力、单块浇水 1 点、挑井水 2 点、采山货 3 点、腌菜 2 点体力和 2 份原料，与 `farming-soil.md`、`food-processing.md`、`stamina-day-cycle.md` 及 `data/config.json` 的 `action_costs` 一致。画面兜底表写 `体力 当前/12`，与 `stamina_max` `12` 一致。未发现改写注册表数值。

### 对照结论（任务指定项）
1. **声音只陪伴，不改体力、价格、天气概率、过夜和胜负。** 短规格 Scope 与 Core Rules 第 1 条写明只播声音，成功才播成功音，拒绝时状态保持原样。No regression 条要求不改下雨概率、自动浇水、雨天播种即湿、体力上限、卖价、过夜 7 步、胜负条件。圣经 Audio Pillars 第 3 条和事件清单第 4 节同样要求关键玩法仍能从画面读出。与现行 GDD 的判定契约不冲突。
2. **BGM 是否写清三张地图、晴雨、何时起、何时换、切图怎么接。** 事件清单第 2 节列出 6 条：农田家园、大平镇菜市场、堆山，各分晴雨。开局与 R 重开后第 1 天必晴，起 `bgm_farm_clear`。切图换到目标地图、当天天气那一条，交叉淡入约 0.8 秒；`0.35 s` 切图冷却期间不反复切曲，与 `map_router.gd` 的 `PORTAL_COOLDOWN` 一致。过夜后按家园与新一天天气起曲。面板打开不换曲，只压低 BGM。拓扑仍是家园东口去菜市场、北口去堆山，与现行 `world-map.md` 和 `PORTALS` 一致。圣经 Adaptive Music 表与此同口径。
3. **必做音效是否覆盖任务清单。** 事件清单 §3.1 第 1–14 条覆盖播种、浇水、收获、挑井水、采山货、卖菜、腌菜、修院、过夜、没体力拒绝、R 重开、开面板、关面板、切图。走路写明本版省略。触发时机与现行代码大体对齐：院内按 E 开 `YARD`，菜市场按 E 开 `MARKET`，腌菜按 P，修院按 U，过夜须走近屋门、米缸或腌菜缸后按 T，没体力拒绝覆盖播种、浇水、挑井水、采山货、腌菜。收获现行不耗体力，未列入没体力拒绝，正确。
4. **关键玩法信息是否仍有画面兜底，关掉声音仍能玩。** 事件清单第 4 节和圣经 Accessibility 要求没体力看顶栏体力和黄字，卖出看存钱、背篓和短消息，过夜看天数、体力回满和战报，晴雨看顶栏、天空色和雨丝，胜负看面板。短规格 AC 对没体力、卖出、过夜写了「关掉声音后仍能知道」。现行 `_short_of_stamina()` 黄字含所需与剩余，顶栏有 `体力 当前/上限`。
5. **雨声可以写进设计，但不得成为唯一天气信号；已收口雨丝故事本步不改。** 短规格 Core Rules 第 3、8 条和事件清单 §2.4、事件 15 都写雨声只是陪伴，顶栏、天空色和雨丝仍在。story-019、story-020 验收仍写没有雨声 / 不加雨声。提交 `c7c3463` 未改这两份故事。
6. **本步是否确实没改简报 Out of scope、各 GDD 音效 Cut、代码和音频文件。** `git show --name-only c7c3463` 只有三份声音设计和 `production/audio/duishancun/` 四份工作底稿。`design/game-brief.md` Out of scope 仍写「音效」。`systems-index.md` 仍把音效放在 Full Vision。`calendar-weather.md` 仍写「首版 Cut 雨声与集市环境音。不加雨声。」`hud-feedback.md`、`world-map.md`、`farming-soil.md`、`stamina-day-cycle.md`、`market-pricing.md`、`food-processing.md`、`homestead-progression.md` 的音效 Cut 句仍在。`src/` 无 `AudioStream`。仓库无 wav / ogg / mp3，也无 `assets/audio/`。
7. **验收标准能否实机听辨和看画面判定。** 短规格多数 AC 能在开声音时听 BGM 和短音，同时看顶栏、面板、地图和短消息。雨天可用临时调高 `rain_chance` 后过夜得到。第 11 条核对本步不改范围正文，属文档核对，不靠听辨。胜负收束音、过夜后换次日曲、雨天是否出雨声，短规格 AC 没有对应听辨条，见建议项。
8. **R 重开与即将到来的二次确认。** 现行 `main.gd` 在 `KEY_R` 按下后立刻 `_reset()`，没有第二步确认框。短规格 Core Rules 第 6 条、事件 11、AC「按 R 重开」、圣经「R 重开」、工作底稿 `sfx-spec.md` 与 `integration-notes.md` 都把「按 R 立刻重开」写成现行触发。另一项体验优化正在写 R 重开二次确认。若声音实现按「按下 R 就播确认音并当作已经重开」，会和确认框抢同一条键，挡住两边落地。见阻塞项 1。
9. **开放问题若会挡住实现，也要给出结论。** 事件清单 §8 三条都还开着。雨声条数会挡住资产制作；其他拒绝用哪一声会挡住 §3.3 若被一并实现；赶集日加层写明不加也不妨碍赶集可读，但仍应写死。见阻塞项 2。本审核给出的收口结论写在阻塞项里，供改稿采用，本次不改规格正文。

任务还提到另外两项正在写的体验优化：没体力提示、向北直接进堆山。声音稿把没体力画面兜底写成顶栏体力和黄字差额，没有把某一句提示文案写成不可改的定案；切图换曲跟切图成功走，不依赖北口文案。这两项目前不构成声音稿阻塞。若向北入口改到不再经过家园北口，改稿时 BGM「从家园北口切入」那一句要跟着改。

### Required Before Implementation
1. [BLOCKING] 短规格 Core Rules 第 6 条、事件清单 §3.1 事件 11、短规格 AC「按 R 重开」、圣经 Adaptive Music「R 重开」、`production/audio/duishancun/sfx-spec.md` 与 `integration-notes.md`：把「任意时刻按 R，本局立刻重开」和「这一声就是重开确认」写成定案。现行代码确实如此，但另一项体验优化正在写 R 重开二次确认。若声音按按下 R 立刻播重开音、并假定本局已经回到第 1 天，确认框出现后第一次按 R 只会打开确认，不会重开，声音触发和画面会对不上，也会挡住确认框落地。须改成：只有重开真正生效时才播重开音、才停本局曲子并起第 1 天家园晴曲；若先出现确认框，打开确认框时不播重开音，取消确认也不播、也不重开。不得再写「本规格不新增确认面板」来否定即将到来的二次确认。事件名「R 重开确认」容易被读成这一声代替确认框，宜改成「R 重开」。
2. [BLOCKING] 事件清单 §8 开放问题未收口，程序员仍要猜。本审核结论如下，改稿时应写进正文，不要留在开放问题：
   - 雨声用一条共用循环 `amb_weather_rain_loop`，三张地图不各做一条。事件清单 §6 循环环境已写 4 条（雨声 + 三张地图底噪），圣经命名也是这一条。分地图雨声与资产表打架。共用仍不得让雨声成为唯一天气信号。
   - 缺钱、背篓满、过夜地点不对：本版不另做拒绝音，只保留现行短消息。必做拒绝音只保留「没体力」一声。§3.3「可共用一声更轻的拒绝」与 §8「共用还是各做」互相留给实现猜。
   - 赶集日不在菜市场晴雨曲上加市井节奏层。赶集仍看顶栏「赶集日」和菜市场标题。
3. [BLOCKING] 圣经 Adaptive Music「胜负面板」和事件清单 §2.2「胜负」：BGM「收到很轻或停」是二选一。实现胜负后面板时无法判断该留很轻的底还是停掉。须写死一种。本审核结论：胜负面板出现后 BGM 停掉，只留面板与按 R 提示；不要突然巨响，也不要另起战斗式终曲。

### Recommended Revisions
1. [RECOMMENDED] 短规格文首仍写对照 HEAD `bc3efef`。声音设计提交是 `c7c3463`，其父提交才是 `bc3efef`。宜把「规格所在提交」和「对照代码提交」分开写。
2. [RECOMMENDED] 短规格 AC 未覆盖：同一雨天能听到与晴天不同的曲子；过夜后能听到家园次日天气对应的曲子；关掉声音后仍能从画面判断晴雨。事件清单虽写了这些规则，验收宜补上可听可看的句子。
3. [RECOMMENDED] 事件清单 §3.2 把雨声、底噪、胜负收束列入事件表，短规格 Core Rules 第 8 条又写实现雨声须另开故事。宜在短规格写明：本小系统实现是否包含雨声和三张地图底噪；若不包含，AC 只核「开局无雨声」，不核雨天必须出雨声。
4. [RECOMMENDED] 圣经 Mixing 写音乐约 -16 dBFS 峰值、Dynamic Range 又写综合响度约 -16 LUFS。两套单位宜分开，避免实现时把峰值和综合响度当成同一个数。
5. [RECOMMENDED] 没体力提示正在另做体验优化。声音稿画面兜底宜写成「顶栏体力数字和拒绝提示仍写出所需与剩余」，不要把「黄字」四个字锁成唯一控件形态。
6. [RECOMMENDED] 圣经 SFX 优先级把「R 重开」放在第 3 档，把「本局结束」放在第 1 档。胜负面板上按 R 重开时，宜写明重开音仍要能听见，不要被已停的 BGM 规则吃掉。

### Specialist Disagreements
solo 模式，未召专项代理。

### Nice-to-Have
1. 工作底稿 `production/audio/duishancun/` 与三份正式稿目前同口径；改正式稿时底稿宜一起改，避免实现时两套触发。
2. 短规格 Systems Index 建议通过后把本系统列入 Presentation / Polish。通过前不改索引，这一句可以保留。

### Scope Signal
Rough scope signal: M（producer should verify before sprint planning）

依赖世界地图、日程天气、移动互动、体力过夜和 HUD，公式少，但 6 条 BGM 加十余条音效，且要通过后才改范围正文。

### Verdict: NEEDS REVISION（需要修改）

Findings:
- [BLOCKING] R 重开: 把「按 R 立刻重开」写成定案，会和即将到来的二次确认冲突并挡住实现。
- [BLOCKING] §8 开放问题: 雨声条数、其他拒绝用哪一声、赶集日加层未收口；审核结论为共用一条雨声、其他拒绝本版不另做声、赶集日不加层。
- [BLOCKING] 胜负 BGM: 「很轻或停」二选一；审核结论为面板出现后停掉 BGM。
- [RECOMMENDED] 文首基线: 仍写 `bc3efef`，声音稿提交已是 `c7c3463`。
- [RECOMMENDED] AC: 缺雨天换曲、过夜后换次日曲、关声音仍能判断晴雨。
- [RECOMMENDED] 雨声范围: 事件表写入雨声，短规格又说实现雨声另开故事。
- [RECOMMENDED] 混音单位: -16 dBFS 峰值与 -16 LUFS 综合响度并列。
- [RECOMMENDED] 没体力画面: 「黄字」宜改成不锁死控件形态的说法。
- [RECOMMENDED] 优先级: 胜负面板上的 R 重开音要仍能听见。
Reviewed-Content-Hash: design/quick-specs/audio-bgm-2026-12-19.md 4877edb628618b2cac0b714c0e763c9361d28015
Reviewed-Content-Hash: design/audio/sound-bible.md 81d0ddbe0abcaa55fce3f468c030c3e6718d8419
Reviewed-Content-Hash: design/audio/audio-duishancun.md 3a7f80fab2c4c3771e016074ba03b567d7369592
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/game-brief.md 95fbab021634367bc469ee2ecd70464dc333cc82
Reviewed-Content-Hash: design/gdd/systems-index.md 2d59273ceea59032ff7bed01569bc10e2785e970
Reviewed-Content-Hash: design/gdd/calendar-weather.md 3cdd3d0126e58e8d3516f01d3d019cd14e552367
Reviewed-Content-Hash: design/gdd/hud-feedback.md b9100e94e0c1d34bb1f25c4f85787e9e1fd644a0
Reviewed-Content-Hash: design/gdd/world-map.md 96e8e9a927d9e8d67c06c2237edc51ae60f1a9ba
Reviewed-Content-Hash: design/gdd/farming-soil.md e8f39f8df865c8cf1aea0cc6fc7d63a822e28147
Reviewed-Content-Hash: design/gdd/stamina-day-cycle.md 3925fc37d1aaa831db0c558afc011fa8f8f54048
Reviewed-Content-Hash: design/gdd/market-pricing.md 008d051eda9ae81596923a2e2a73053e13ee09a7
Reviewed-Content-Hash: design/gdd/food-processing.md facecd9f5de5fa3e7444ba94bfd2b89f078e7e12
Reviewed-Content-Hash: design/gdd/homestead-progression.md bcdbfa43fc029085d791734b335ff3ffe6702f79
Reviewed-Content-Hash: design/gdd/movement-interaction.md 38b97a15d8c6dbfffa64788fcbf91541123cc052
Reviewed-Content-Hash: design/narrative/world-rules.md b57fb4429c4cb7b297a4021f8ff0a49fc2fb2ebc
Reviewed-Content-Hash: design/narrative/narrative-brief.md 94780edceb8fab03172f0fe46738e4878f6791ff
Reviewed-Content-Hash: production/epics/duishancun/story-019-rain-fall-wrap.md 364a0e9e4ccc28aa8041f93f677bdea07e5f9819
Reviewed-Content-Hash: production/epics/duishancun/story-020-rain-layers-maps.md c178aa203c6b859b855e6d185d83f2be8c0aaeb1
Reviewed-Content-Hash: src/main/main.gd b3142790810c6b5b97ef522f00b85427c7d9041e
Reviewed-Content-Hash: src/world/farm_world.gd 7b218fe5f81f316ea8a2c0382eab73514b0b81dc
Reviewed-Content-Hash: src/world/map_router.gd c0a46683470fe2216105868e9dce3095006c715d
Reviewed-Content-Hash: data/config.json 4c2fc4a90e333362147c959dae82a5f9634597ee
Reviewed-Content-Hash: production/audio/duishancun/direction.md 2d27086b1de7e4e3f5781b988f9301fd47e5c206
Reviewed-Content-Hash: production/audio/duishancun/sfx-spec.md f48ac9bbc0be7cfdfec6cfbd91077ecef75ead2d
Reviewed-Content-Hash: production/audio/duishancun/integration-notes.md 18e9d07a63d34b439a2ecccdec6e81a0628259ab
Reviewed-Content-Hash: production/audio/duishancun/accessibility.md c3ca92139433ef7268708dac5616234f59d0bf2d

## Review — 2026-12-19 — Verdict: APPROVED
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 0 | Recommended: 2
Summary: 复审提交 `32ca014` 上按上一轮意见改过的同一套声音设计：短规格 `design/quick-specs/audio-bgm-2026-12-19.md`、声音圣经 `design/audio/sound-bible.md`、事件清单 `design/audio/audio-duishancun.md`，并对照 `production/audio/duishancun/` 四份工作底稿。三份审核状态仍是待审；主人要求做音效和 BGM，不等于本次复审通过，本次是按正文核对后给出结论。上一轮三条阻塞均已收口：R 重开只在真正生效时播重开音、停本局曲子并起第 1 天家园晴曲，确认框打开或取消都不播也不重开；雨声共用 `amb_weather_rain_loop`、缺钱/背篓满/过夜地点不对不另做拒绝音、赶集日不加市井层，都已写进正文；胜负面板出现后 BGM 停掉，面板上真正重开时重开音仍能听见。主人新口径也已写上：6 条 BGM 全部新作，`morning_loop.wav` 不得作为任何一条或候选；短音可复用清单写清了复用、不复用和原因，仓库仍无拷入音频。workflow 为 minimal，缺 8 节 GDD 章节不作为失败理由。本次不改规格正文、GDD 和代码。
Prior verdict resolved: Yes

### Completeness
workflow 为 `minimal`，本套文件不是 GDD，不要求 8 节。`gdd-structure-check.sh` 对短规格报 PRESENT: Overview, Tuning Knobs, Acceptance Criteria；ABSENT: Player Fantasy, Detailed Rules, Formulas, Edge Cases, Dependencies。对 `sound-bible.md` 与 `audio-duishancun.md` 报 8 节均 ABSENT，因为这两份用的是声音圣经和事件清单标题，不是 GDD 标题。按任务约定视为预期，不据此判失败。短规格自有 Overview、Core Rules、Tuning Knobs、Acceptance Criteria；事件清单自有范围、BGM、音效事件、画面兜底、混音、资产估计、已收口结论、可复用资产；圣经自有 Audio Vision、Music Direction、Sound Effects、Mixing、Technical Specifications、Accessibility。

当前分支 `dev/1.0.0`，HEAD 为 `32ca014`。新鲜度：三份目标文件与四份工作底稿均为 CHANGED，registry、本技能、简报、相关 GDD、叙事、雨丝故事、代码与配置均为 UNCHANGED，故做全文复审。上一轮结论 NEEDS REVISION（`b58aed6`）。

### Dependency Graph
本文无 GDD 式 Dependencies 节。点名对照文件均存在：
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
- ✓ design/narrative/world-rules.md
- ✓ design/narrative/narrative-brief.md
- ✓ production/epics/duishancun/story-019-rain-fall-wrap.md
- ✓ production/epics/duishancun/story-020-rain-layers-maps.md
- ✓ src/main/main.gd（现行仍是按 R 立刻 `_reset()`）
- ✓ src/world/farm_world.gd
- ✓ src/world/map_router.gd（`PORTAL_COOLDOWN` `0.35`）
- ✓ data/config.json（`stamina_max` `12`，`rain_chance` `0.28`，修院 `200`，红砖楼 `500`）
- ✓ production/audio/duishancun/ 四份工作底稿

短规格 Affected Systems 点名的世界地图、日程天气、移动互动、体力过夜、农耕、市场、加工、家园、HUD，对应 GDD 都在。

### Registry Values
检索了 registry 全部 `name`，以及体力、修院花费、红砖楼花费、下雨概率等键。三份声音稿没有改写作物、地力、产量或房屋数值。事件清单写到的播种扣 1 点体力、单块浇水 1 点、挑井水 2 点、采山货 3 点、腌菜 2 点体力和 2 份原料，与 `farming-soil.md`、`food-processing.md`、`stamina-day-cycle.md`、registry 的加工体力/原料份数及 `data/config.json` 的 `action_costs` 一致。画面兜底表写 `体力 当前/12`，与 `stamina_max` `12` 一致。未发现改写注册表数值。

### 对照结论（任务指定项）
1. **R 重开。** 短规格 Core Rules 第 6 条、AC、事件清单事件 11 与 §2.2、圣经 Adaptive Music 与 SFX Rules、工作底稿 `sfx-spec.md` 与 `integration-notes.md` 都写成：只有重开真正生效才播重开音、才停本局曲子并起第 1 天家园晴曲。确认框打开或取消都不播、也不重开。事件名是「R 重开」。正文写明现行代码仍是按 R 立刻 `_reset()`，这是对照现行实现，声音触发跟重开真正生效，不跟第一次按 R。未再写「本规格不新增确认面板」。与体验优化规格「按 R 先出确认，Enter 确认，Esc 取消」同向。本条已收口。
2. **开放问题。** 事件清单 §8 已改为「已收口结论」。雨声共用一条 `amb_weather_rain_loop`、缺钱/背篓满/过夜地点不对这版本不另做拒绝音、赶集日不加市井层，分别写进短规格 Core Rules 第 3、4、10 条、事件清单范围/§2.2/§3.2/§3.3、圣经 Music/SFX，以及工作底稿。程序员不必再猜。本条已收口。
3. **胜负后 BGM。** 圣经 Adaptive Music「胜负面板」、Music Rules、Mixing Rules，事件清单 §2.2 与事件 19/20，短规格 Core Rules 第 2 条与 AC，工作底稿，都写胜负面板出现后 BGM 停掉，不再写「很轻或停」。面板上真正重开时，重开音仍要能听见，圣经优先级把这一声放在第 1 档。本条已收口。
4. **BGM 全部新作。** 短规格、圣经、事件清单和工作底稿都写 6 条全新；`morning_loop.wav` 只出现在「不得作为任何一条，也不得写成候选」和「明确不复用」。未把它写成任何一条堆山村 BGM 或候选。
5. **短音复用清单。** 事件清单第 9 节列出早点现有 8 个文件、可复用 5 条（卖菜 `coin.wav`、开面板 `open.wav`、过夜 `settle.wav`、胜利收束 `goal.wav`、关面板 `tick.wav`）及理由，明确不复用 `morning_loop.wav`、`leave.wav`、`protect.wav` 及原因，并写明其余必做事件全部新做。对照 `/Users/lespark/项目/simulated-experience-game/assets/audio/`，时长与格式与表内一致。本步仓库无 wav/ogg/mp3，无 `assets/audio/`，`32ca014` 未拷入这些文件。
6. **建议项。** 文首已把规格所在提交与对照代码提交 `bc3efef` 分开写。AC 已补同一雨天换曲、过夜后换次日曲、关掉声音仍能判断晴雨。短规格 Core Rules 第 8 条写明本小系统实现包含雨声和三张地图底噪。圣经 Mixing 已把峰值 dBFS 与综合响度 LUFS 分开。没体力画面兜底已改成「顶栏体力数字和拒绝提示仍写出所需与剩余」，不再锁死「黄字」。这些建议项都已改，未改也不单独作为失败理由。
7. **本步范围。** `git show --name-only 32ca014` 只有三份声音设计和四份工作底稿。简报 Out of scope 仍写「音效」。系统索引仍把音效放在 Full Vision。各 GDD 音效 Cut 与雨丝故事「没有雨声 / 不加雨声」仍在。`src/` 无 `AudioStream`。三份审核状态仍是待审。

### Required Before Implementation
无。

### Recommended Revisions
1. [RECOMMENDED] 短规格文首「规格所在提交：本修订提交」仍未写出提交号。声音修订现已落在 `32ca014`，对照代码仍是 `bc3efef`。宜把规格提交写成明确哈希，避免以后再对不上。不挡住实现。
2. [RECOMMENDED] 事件清单 §2 BGM 表里，菜市场与堆山仍写「若仍在该图但跨日变天，按新天气换曲」。现行过夜只发生在家园院内三点，跨日变天时人应已在家园。§2.1 已写过夜后起家园晴曲或家园雨曲。表内这句宜改成与 §2.1 同一口径，避免实现时去接一条现行到不了的跨日换曲。不挡住实现。

### Specialist Disagreements
solo 模式，未召专项代理。

### Nice-to-Have
1. 工作底稿 `sfx-spec.md` 过夜触发仍写「院内按 T 且过夜成功」，正式事件清单写的是走近屋门、米缸或腌菜缸后按 T。实现以正式清单为准即可。
2. 短规格 Systems Index 建议通过后把本系统列入 Presentation / Polish。通过后改索引，这一句可以保留。三份正文的「待审」也宜在主人确认通过后再改，本次不改正文。

### Scope Signal
Rough scope signal: M（producer should verify before sprint planning）

依赖世界地图、日程天气、移动互动、体力过夜和 HUD，公式少，但 6 条新作 BGM 加十余条音效，且要通过后才改范围正文。

### Verdict: APPROVED（通过）

Findings:
- [RECOMMENDED] 文首基线: 「规格所在提交」仍写「本修订提交」，未写出 `32ca014`。
- [RECOMMENDED] BGM 表: 菜市场与堆山仍写跨日变天换曲，与过夜只在家园不完全同口径。
Reviewed-Content-Hash: design/quick-specs/audio-bgm-2026-12-19.md c7b1f63443db0b07fec6467064d55ba1ffc8e44c
Reviewed-Content-Hash: design/audio/sound-bible.md a672cdbd9a0a8b97d5638718d62c24e8696b9e5c
Reviewed-Content-Hash: design/audio/audio-duishancun.md 89dafad47dc0d92ec018c7fe4e518ffda6ca187f
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/game-brief.md 95fbab021634367bc469ee2ecd70464dc333cc82
Reviewed-Content-Hash: design/gdd/systems-index.md 2d59273ceea59032ff7bed01569bc10e2785e970
Reviewed-Content-Hash: design/gdd/calendar-weather.md 3cdd3d0126e58e8d3516f01d3d019cd14e552367
Reviewed-Content-Hash: design/gdd/hud-feedback.md b9100e94e0c1d34bb1f25c4f85787e9e1fd644a0
Reviewed-Content-Hash: design/gdd/world-map.md 96e8e9a927d9e8d67c06c2237edc51ae60f1a9ba
Reviewed-Content-Hash: design/gdd/farming-soil.md e8f39f8df865c8cf1aea0cc6fc7d63a822e28147
Reviewed-Content-Hash: design/gdd/stamina-day-cycle.md 3925fc37d1aaa831db0c558afc011fa8f8f54048
Reviewed-Content-Hash: design/gdd/market-pricing.md 008d051eda9ae81596923a2e2a73053e13ee09a7
Reviewed-Content-Hash: design/gdd/food-processing.md facecd9f5de5fa3e7444ba94bfd2b89f078e7e12
Reviewed-Content-Hash: design/gdd/homestead-progression.md bcdbfa43fc029085d791734b335ff3ffe6702f79
Reviewed-Content-Hash: design/gdd/movement-interaction.md 38b97a15d8c6dbfffa64788fcbf91541123cc052
Reviewed-Content-Hash: design/narrative/world-rules.md b57fb4429c4cb7b297a4021f8ff0a49fc2fb2ebc
Reviewed-Content-Hash: design/narrative/narrative-brief.md 94780edceb8fab03172f0fe46738e4878f6791ff
Reviewed-Content-Hash: production/epics/duishancun/story-019-rain-fall-wrap.md 364a0e9e4ccc28aa8041f93f677bdea07e5f9819
Reviewed-Content-Hash: production/epics/duishancun/story-020-rain-layers-maps.md c178aa203c6b859b855e6d185d83f2be8c0aaeb1
Reviewed-Content-Hash: src/main/main.gd b3142790810c6b5b97ef522f00b85427c7d9041e
Reviewed-Content-Hash: src/world/farm_world.gd 7b218fe5f81f316ea8a2c0382eab73514b0b81dc
Reviewed-Content-Hash: src/world/map_router.gd c0a46683470fe2216105868e9dce3095006c715d
Reviewed-Content-Hash: data/config.json 4c2fc4a90e333362147c959dae82a5f9634597ee
Reviewed-Content-Hash: production/audio/duishancun/direction.md bdde39a0b6545b9cb7f5855b1c0f12365e1a7793
Reviewed-Content-Hash: production/audio/duishancun/sfx-spec.md d7a6ae0d19d33131b49e42bae22aee7f18b929c1
Reviewed-Content-Hash: production/audio/duishancun/integration-notes.md ebdc24f506b7de37624ca1feba47358bcdaf30a0
Reviewed-Content-Hash: production/audio/duishancun/accessibility.md 4cdcd01d57eadcb6cd7d13c4e372d20c5fec09d2

