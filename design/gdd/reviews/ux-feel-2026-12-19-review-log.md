# Review Log: ux-feel-2026-12-19.md

## Review — 2026-12-19 — Verdict: NEEDS REVISION
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 1 | Recommended: 6
Summary: 对照提交 `7aa04df` 的三项分列短规格。没体力提示 = Tweak，北上堆山 = Tweak，R 重开确认 = Addition。审核状态仍为待审；主人要求做这三项，不等于本次审核通过。没体力时播种、浇一块地、挑井水、采山货、腌菜都写成按键前可见拒绝原因，体力上限 `12` 与五项消耗不改。北上写成家园北口只切一次、落地必须是堆山、回程仍走原出口；本次实机未复现中间家园转场，仍能按硬验收判定主人要的直达。R 先确认、`Enter` 确认、`Esc` 取消、`GAME_OVER` 与结局同样确认，这些已写死。阻塞在确认弹窗打开后的输入冻结：补充规则第 1 条列出的键不含现行院内/卖菜关面板键 `Q`，也不含院内拨菜键 `D`/`A`/`X`/`Backspace`，与「本局状态冻结」「面板都不改」打架。确认后的重开结果已写成现行 `_reset()`，第一次按 `R` 不算重开生效；音效触发应对准确认后的重开。workflow 为 minimal，缺 8 节 GDD 章节不作为失败理由。本次不改规格正文、GDD、代码和音效文档。
Prior verdict resolved: First review

### Completeness
workflow 为 `minimal`，本文件是 quick-spec，不要求 8 节 GDD。`gdd-structure-check.sh` 报 PRESENT: Acceptance Criteria；ABSENT: Overview, Player Fantasy, Detailed Rules, Formulas, Edge Cases, Dependencies, Tuning Knobs。按任务约定视为预期，不据此判失败。本文自有 Change Summary、Motivation、分类依据、三项 New Rules、Acceptance Criteria、Affected Systems、Out of Scope、GDD Update Required。

本工作区分支 `feat/ux-feel` 当前 HEAD 为 `7aa04df`。本 checkout 没有 `.claude/`，`/design-review` 技能正文按同仓库主工作树 `/Users/lespark/项目/Duishancun/.claude/skills/design-review/SKILL.md` 读取。未改主目录。

### Dependency Graph
本文无 GDD 式 Dependencies 节。点名对照文件均存在：
- ✓ design/gdd/hud-feedback.md
- ✓ design/gdd/stamina-day-cycle.md
- ✓ design/gdd/world-map.md
- ✓ design/gdd/movement-interaction.md
- ✓ design/gdd/food-processing.md
- ✓ design/gdd/homestead-progression.md
- ✓ design/quick-specs/opening-guidance-2026-12-19.md
- ✓ design/quick-specs/map-layout-2026-12-19.md
- ✓ design/quick-specs/rain-anim-2026-12-19.md
- ✓ design/quick-specs/market-hold-qty-2026-12-19.md
- ✓ design/game-brief.md
- ✓ src/world/farm_world.gd（`hint_text`、`_short_of_stamina`、`process_crop`）
- ✓ src/world/map_router.gd（`PORTALS`）
- ✓ src/main/main.gd（`KEY_R`、`_reset()`、院内/卖菜输入）
- ✓ production/qa/evidence/playthrough-2026-12-19/results.md
- ✓ production/qa/evidence/playthrough-2026-12-19/06-well-short-stamina.png
- ✓ production/qa/evidence/playthrough-2026-12-19/07-well-refused.png

### Registry Values
检索了 registry 全部 `name` 及体力、加工相关数值。本文写体力上限 `12`，播种 `1`、浇一块地 `1`、挑井水 `2`、采山货 `3`、腌菜 `2`，与 `data/config.json` 的 `stamina_max: 12`、`action_costs` 以及 `stamina-day-cycle.md` / `food-processing.md` 一致。未改写作物价、地力或房屋花费。registry 的「加工体力」为 `2`，与本文腌菜消耗一致。

### 对照结论（任务指定项）
1. **没体力时五种动作是否在按键前看见拒绝原因。** 现行 `hint_text` 在体力不够时仍写可执行句：播种、浇水、挑井水、采山货都不先看体力。`_short_of_stamina` 只在 `plant_at`、`water_plot`、`water_field`、`forage`、`process_crop` 里调用。`06-well-short-stamina.png`：体力 `1/12`，绿字仍是「按 E 挑井水浇透全田（-2体力）」。`07-well-refused.png`：按 `E` 后才出黄字拒绝。院内底栏现行「P腌菜(-2体力,2换1)」也不先报没体力。本文 §1 New Rules 第 2 条把五种情况都写成按键前必须看见拒绝原因，句子沿用 `_short_of_stamina`，含动作名、所需、剩余和「回家按 T 过夜。」井边无待浇地仍用现行「暂时不需要浇水」。腌菜写在院内面板、按 `P` 之前。规则本身覆盖任务点名的五种动作。
2. **体力上限和各动作消耗是否保持不变。** Design Delta、AC「不改体力上限 `12`，不改 `plant/water_plot/water_field/forage/process` 消耗」、Out of Scope「不改玩法数值」均写明不改。与现行配置一致。
3. **北上是否写成家园北口只切一次、落地必须是堆山；回程仍走原出口。未复现中间转场是否仍能验收直达。** §2 New Rules 与 AC 写死：北上只切 1 次，落地堆山 `ExitToFarm` + `(0, -24)` = `(248, 368)`，回程走堆山 `ExitToFarm` 回家园 `(248, 32)`。并写「本次实机未复现，不等于可以把中间家园转场写成允许」。现行 `PORTALS` 已是家园 `ExitToMountain` → `map_mountain.tscn`，堆山 `ExitToFarm` → `map_farm_home.tscn`。主人要的直达可以按「切图次数为 1、稳定画面是堆山、看不见家园房子和水井」实机判定，不依赖是否复现过中间转场。
4. **R 是否先出确认；确认键 Enter、取消键 Esc 是否写死；GAME_OVER 和结局是否同样确认；弹窗打开时 E 和其他玩法键是否不生效。** §3 写任意时刻按 `R` 先开确认，不立刻重开。确认键、取消键写死为 `Enter`、`Esc`，并禁止改用别的键。`GAME_OVER` 与结局「安居乐业」同样先确认。补充规则第 1 条列出 `E`、`Space`、`T`、`P`、`U`、`F`、`WASD`、方向键、选种键、市场调份数键不生效。现行院内/卖菜还用 `Q` 关面板，院内还用 `D`/`A`/`X`/`Backspace` 拨菜；这些键未写入冻结名单。见阻塞项 1。
5. **是否误改市场长按、雨丝、开局引导、先补地、玩法数值、互动半径、Spawn。** Out of Scope 写明不改这些项。§1 第 5 条写不改互动半径、开局引导、先补地。确认后重开仍回 `Spawn`、开局引导再出现，不改 Spawn 按 `E`/`T` 的失败结果。未发现把市场长按、雨丝或玩法数值改掉的句子。
6. **验收标准能否实机判定。** 没体力 AC 可在对应位置不按 `E`/`P` 读句子。北上 AC 可看稳定画面、切图次数和落点。R 的 AC 可按弹窗有无、天数位置、`Enter`/`Esc` 结果判定。AC 未覆盖 `Q` 与院内拨菜键，与阻塞项 1 同一缺口。
7. **音效对向提醒（不改音效文档）。** 主目录音效规格目前写「按 R 立刻重开」。本文 §3 写第一次按 `R` 只开确认，`Enter` 才执行现行 `_reset()`：回到第 1 天，人回家园 `Spawn`，开局引导再出现；AC 写确认重开后的第 1 天规则、开局引导、晴雨与现行重开一致。确认后的重开结果已经写清。若本规格通过，音效触发应跟确认后的重开，不跟第一次按 `R`；打开确认或按 `Esc` 取消都不应播重开音。本次不改音效文档。

### Required Before Implementation
1. [BLOCKING] §3 补充规则第 1、3 条 / AC「弹窗打开时按 `E`、`T`、`WASD`」：弹窗打开期间写「本局状态冻结」，打开确认时「面板都不改」。冻结名单列出 `E`、`Space`、`T`、`P`、`U`、`F`、`WASD`、方向键、选种键、市场调份数键。现行 `main.gd` 里院内与卖菜面板还用 `Q` 关闭，院内还用 `D`/`A` 单份拨菜、`X`/`Backspace` 成组拨回。第 3 条只写按 `Q` 不取消，没有写 `Q` 不得关掉底下的院内或卖菜面板，也没有把 `D`/`A`/`X`/`Backspace` 列入不生效。按字面实现时，确认框开着仍可能关面板或改米缸/背篓，与冻结句冲突。实现前须把弹窗打开期间的输入收成一条硬规则：除 `Enter` 确认、`Esc` 取消外，其余玩法键（至少包括 `Q`、`D`、`A`、`X`、`Backspace`，以及滚轮）都不生效、不关原来的面板、不改本局状态。AC 应能按这些键实机勾选。

### Recommended Revisions
1. [RECOMMENDED] §3：卖菜面板现行 `Enter` 会卖出。弹窗打开时 `Enter` 只确认重开、不得卖菜，宜写死，避免确认键和卖出键抢同一下。
2. [RECOMMENDED] §1 AC 第 1 条只要求句子含所需点数和今日剩余点数。New Rules 第 2 条还要求动作名和「回家按 T 过夜。」AC 宜与规则对齐，否则缺动作名也能勾过。
3. [RECOMMENDED] §1 第 3 条没体力句「可以用现行绿提示色，也可以改用拒绝色」。实现前宜定一种，避免两套画面都能声称符合。
4. [RECOMMENDED] 文首写 `opening-guidance-2026-12-19.md`「写确认重开后开局引导再出现」。该规格现行仍写「按 `R` 重开」，没有「确认重开」四字。本文自己的确认后重开结果与开局引导再出现并不冲突，但文首引用不实。通过后还须同步 opening-guidance、rain-anim、market-hold 以及 `hud-feedback.md` 失败/胜利面板「只提示按 R」、`homestead-progression.md`「按 R」离开条件、`stamina-day-cycle.md` `GAME_OVER`「仅允许 R 重开」。GDD Update Required 目前未列后三份里与 `R` 触发有关的句子。
5. [RECOMMENDED] §3 AC 未单列 `TRANSITIONING` 期间按 `R`。正文写「任意时刻」，现行代码在切图中也先处理 `R`。宜补一条：切图中按 `R` 也先出确认，不立刻重开。
6. [RECOMMENDED] 腌菜没体力句只写「面板上」必须看见，未写落在底栏、选中行还是面板内提示位。AC 只要读得到即可判定，但实现时两处各写一句或只改底栏都能过。宜指定一处主位置。

### Specialist Disagreements
solo 模式，未召专项代理。

### Scope Signal
Rough scope signal: M（producer should verify before sprint planning）

### Verdict: NEEDS REVISION（需要修改）

Findings:
- [BLOCKING] §3 补充规则第 1、3 条: 确认弹窗冻结名单漏了现行 `Q` 关面板和院内 `D`/`A`/`X`/`Backspace` 拨菜，与本局状态冻结冲突。
- [RECOMMENDED] §3: 弹窗打开时 `Enter` 不得再卖菜，宜写死。
- [RECOMMENDED] §1 AC: 未要求动作名和「回家按 T 过夜。」
- [RECOMMENDED] §1 第 3 条: 没体力句颜色仍是二选一。
- [RECOMMENDED] 文首 / GDD Update Required: 误引开局引导已写「确认重开」；通过后还须同步其他「按 R 立刻重开」句子。
- [RECOMMENDED] §3 AC: 未单列切图中按 `R`。
- [RECOMMENDED] §1 腌菜: 没体力句在面板上的主位置未指定。
- [NOTE] 音效对向: 确认后的重开结果已写清；音效触发应跟确认后的重开，不跟第一次按 `R`。本次不改音效文档。
Reviewed-Content-Hash: design/quick-specs/ux-feel-2026-12-19.md c2abfd61c898d06ca1a2e468876fe3ef7d48d14c
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: /Users/lespark/项目/Duishancun/.claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/hud-feedback.md b9100e94e0c1d34bb1f25c4f85787e9e1fd644a0
Reviewed-Content-Hash: design/gdd/stamina-day-cycle.md 3925fc37d1aaa831db0c558afc011fa8f8f54048
Reviewed-Content-Hash: design/gdd/world-map.md 96e8e9a927d9e8d67c06c2237edc51ae60f1a9ba
Reviewed-Content-Hash: design/gdd/movement-interaction.md 38b97a15d8c6dbfffa64788fcbf91541123cc052
Reviewed-Content-Hash: design/gdd/food-processing.md facecd9f5de5fa3e7444ba94bfd2b89f078e7e12
Reviewed-Content-Hash: design/gdd/homestead-progression.md bcdbfa43fc029085d791734b335ff3ffe6702f79
Reviewed-Content-Hash: design/quick-specs/opening-guidance-2026-12-19.md 2206b22d3633cd0503008afbf15071719f6c3494
Reviewed-Content-Hash: design/quick-specs/map-layout-2026-12-19.md 854fb8108dc473ba6d86d2767f50079348eda4dc
Reviewed-Content-Hash: design/quick-specs/rain-anim-2026-12-19.md 30693b2ed8468687fd67cca3a965ccee9d4e67d2
Reviewed-Content-Hash: design/quick-specs/market-hold-qty-2026-12-19.md f9d56e09a884e35f0a75a22f8004758e0bd06f48
Reviewed-Content-Hash: design/game-brief.md 95fbab021634367bc469ee2ecd70464dc333cc82
Reviewed-Content-Hash: design/narrative/world-rules.md b57fb4429c4cb7b297a4021f8ff0a49fc2fb2ebc
Reviewed-Content-Hash: design/narrative/narrative-brief.md 94780edceb8fab03172f0fe46738e4878f6791ff
Reviewed-Content-Hash: data/config.json 4c2fc4a90e333362147c959dae82a5f9634597ee
Reviewed-Content-Hash: src/world/farm_world.gd 7b218fe5f81f316ea8a2c0382eab73514b0b81dc
Reviewed-Content-Hash: src/world/map_router.gd c0a46683470fe2216105868e9dce3095006c715d
Reviewed-Content-Hash: src/main/main.gd b3142790810c6b5b97ef522f00b85427c7d9041e
Reviewed-Content-Hash: production/qa/evidence/playthrough-2026-12-19/results.md 15c7c5df62f38971eaa0f530b14b86ee0829328c

## Review — 2026-12-19 — Verdict: APPROVED
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 0 | Recommended: 0
Summary: 对照提交 `0b1d0df` 复审按上一轮意见改过的三项短规格。审核状态仍为待审；主人要求做这三项，不等于本次复审通过。上一轮阻塞已收口：确认弹窗打开期间除 `Enter` 确认、`Esc` 取消外，其余玩法键和滚轮都不生效；`Q` 不得关掉底下的院内或卖菜面板；`D`/`A`/`X`/`Backspace` 不得拨菜；滚轮不得改选中行或份数；原面板保持打开前的样子。对应 AC 能按这些键实机勾选。上一轮六条建议均已写入：弹窗打开时 `Enter` 不得卖菜；没体力 AC 含动作名和「回家按 T 过夜。」；没体力句定为拒绝色；文首不再误引 opening-guidance 已写确认重开；切图中按 `R` 也先确认；腌菜没体力句主位置定在院内面板内提示位。没体力五种动作、体力上限 `12` 与五项消耗、北上直达硬验收本轮未改坏，不重开。workflow 为 minimal，缺 8 节 GDD 章节不作为失败理由。本次不改规格正文、GDD、代码和音效文档。
Prior verdict resolved: Yes

### Completeness
workflow 为 `minimal`，本文件是 quick-spec，不要求 8 节 GDD。`gdd-structure-check.sh` 报 PRESENT: Acceptance Criteria；ABSENT: Overview, Player Fantasy, Detailed Rules, Formulas, Edge Cases, Dependencies, Tuning Knobs。按任务约定视为预期，不据此判失败。本文自有 Change Summary、Motivation、分类依据、三项 New Rules、Acceptance Criteria、Affected Systems、Out of Scope、GDD Update Required。

本工作区分支 `feat/ux-feel` 当前 HEAD 为 `0b1d0df`。本 checkout 没有 `.claude/`，`/design-review` 技能正文按同仓库主工作树 `/Users/lespark/项目/Duishancun/.claude/skills/design-review/SKILL.md` 读取。未改主目录。

### Dependency Graph
本文无 GDD 式 Dependencies 节。点名对照文件均存在：
- ✓ design/gdd/hud-feedback.md
- ✓ design/gdd/stamina-day-cycle.md
- ✓ design/gdd/world-map.md
- ✓ design/gdd/movement-interaction.md
- ✓ design/gdd/food-processing.md
- ✓ design/gdd/homestead-progression.md
- ✓ design/quick-specs/opening-guidance-2026-12-19.md
- ✓ design/quick-specs/map-layout-2026-12-19.md
- ✓ design/quick-specs/rain-anim-2026-12-19.md
- ✓ design/quick-specs/market-hold-qty-2026-12-19.md
- ✓ design/game-brief.md
- ✓ src/world/farm_world.gd（`hint_text`、`_short_of_stamina`、`process_crop`）
- ✓ src/world/map_router.gd（`PORTALS`）
- ✓ src/main/main.gd（`KEY_R`、`_reset()`、院内/卖菜输入）
- ✓ production/qa/evidence/playthrough-2026-12-19/results.md
- ✓ production/qa/evidence/playthrough-2026-12-19/06-well-short-stamina.png
- ✓ production/qa/evidence/playthrough-2026-12-19/07-well-refused.png

### Registry Values
检索了 registry 全部 `name` 及体力、加工相关数值。本文写体力上限 `12`，播种 `1`、浇一块地 `1`、挑井水 `2`、采山货 `3`、腌菜 `2`，与 `data/config.json` 的 `stamina_max: 12`、`action_costs` 以及 `stamina-day-cycle.md` / `food-processing.md` 一致。未改写作物价、地力或房屋花费。registry 的「加工体力」为 `2`，与本文腌菜消耗一致。文中「采山货」是动作称呼，对应消耗 `3`，与山货道具条目无冲突。

### 对照上一轮阻塞
1. **弹窗打开期间除 Enter / Esc 外其余玩法键和滚轮都不生效。** §3 补充规则第 1 条现写：除 `Enter` 确认、`Esc` 取消外，其余玩法键和滚轮都不生效；不重开，不互动，不走路，不过夜，不拨菜，不卖菜，不改选中行，不改拟卖份数，不改选种，不关原来的面板。名单至少包括 `Q`、`D`、`A`、`X`、`Backspace`、滚轮、`E`、`Space`、`T`、`P`、`U`、`F`、`WASD`、方向键、选种键、市场调份数键。现行 `main.gd` 里院内/卖菜 `Q` 关面板、院内 `D`/`A`/`X`/`Backspace` 拨菜、滚轮改选中行、卖菜 `Enter`/`E`/`Space`/`F` 卖出，均落入该冻结句。第 3 条写 `Q` 不取消，也不得关掉底下的院内或卖菜面板。
2. **Q 不得关掉底下的院内或卖菜面板。** 规则第 1、3 条写死。AC 写：院内或卖菜面板打开时按 `R` 先出确认；弹窗仍开着时按 `Q`，底下的院内或卖菜面板仍开着，选中行与打开前相同。可实机勾选。
3. **D、A、X、Backspace 不得拨菜。** 规则第 1 条写死。AC 写：院内面板打开且确认弹窗打开时，按 `D`、`A`、`X`、`Backspace`，米缸和背篓数量与打开前相同，不拨菜。可实机勾选。
4. **滚轮不得改选中行或份数。** 规则第 1 条写死。AC 写：院内或卖菜面板打开且确认弹窗打开时，滚轮不改选中行；卖菜拟卖份数与打开前相同；自由行走时弹窗打开，滚轮不改选种。可实机勾选。
5. **原来的面板保持打开前的样子。** 规则第 1 条写：面板仍开着，选中行、米缸、背篓、拟卖份数都与打开前相同。AC 写：`Esc` 后原面板仍在，样子与打开前相同。可实机勾选。
6. **AC 能按这些键实机勾选。** 上一轮缺的 `Q`、拨菜键、滚轮现已各有独立 AC，判定条件是面板仍开、选中行/米缸/背篓/拟卖份数与打开前相同。

### 对照上一轮建议
1. 弹窗打开时 `Enter` 不得卖菜：确认行、补充规则第 4 条、AC「只重开，不先卖出当前选中行」均已写死。
2. 没体力 AC 含动作名和「回家按 T 过夜。」：§1 AC 第 1、2 条已与 New Rules 第 2 条对齐。
3. 没体力句定为拒绝色：§1 第 3 条定为与现行按键后黄字拒绝句同一色（`Color.YELLOW`）；AC 要求拒绝色。现行可执行提示是 `HINT_TEXT` 绿，拒绝短消息是 `Color.YELLOW`，规格与现行画面一致。
4. 文首不再误引 opening-guidance 已写确认重开：文首现写该规格仍写「按 `R` 重开」，没有「确认重开」四字；通过后须同步立刻按 `R` 重开的句子。GDD Update Required 已补 `hud-feedback.md` 失败/胜利面板、`stamina-day-cycle.md` `GAME_OVER`、`homestead-progression.md`「按 R」、以及 opening-guidance / rain-anim / market-hold。
5. 切图中按 `R` 也先确认：Design Delta、补充规则第 7 条、AC 均已单列。
6. 腌菜没体力句主位置：§1 第 2 条定为面板框内、底栏键位行之上的提示位；AC 要求在面板内提示位读到，底栏「P腌菜」不能代替。现行院内面板底栏在 `y = 514`，房屋行在 `y = 468`，主位置可画在面板框内。

建议项本轮均已改，没有未改而挡住实现的项。

### 未改坏项（本轮不重开）
没体力五种动作仍写按键前可见拒绝原因。体力上限 `12` 与播种 `1`、浇一块地 `1`、挑井水 `2`、采山货 `3`、腌菜 `2` 未改。北上仍写家园北口只切一次、落地必须是堆山、回程仍走原出口；本次实机未复现中间家园转场，硬验收仍可判定直达。R 仍先确认，`Enter` 确认，`Esc` 取消，`GAME_OVER` 与结局同样确认。Out of Scope 仍写不改市场长按、雨丝、开局引导、先补地、玩法数值、互动半径、Spawn。

### 音效对向提醒（不改音效文档）
确认后的重开结果仍是现行 `_reset()`。第一次按 `R` 只开确认。若本规格通过，音效触发应跟确认后的重开，不跟第一次按 `R`；打开确认或按 `Esc` 取消都不应播重开音。本次不改音效文档。

### Required Before Implementation
none

### Recommended Revisions
none

### Specialist Disagreements
solo 模式，未召专项代理。

### Scope Signal
Rough scope signal: M（producer should verify before sprint planning）

### Verdict: APPROVED（通过）

Findings:
- none
- [NOTE] 音效对向: 确认后的重开结果已写清；音效触发应跟确认后的重开，不跟第一次按 `R`。本次不改音效文档。
- [NOTE] 规格文首审核状态仍写待审。本次按任务不改规格正文；通过结论只记在本审核记录。
Reviewed-Content-Hash: design/quick-specs/ux-feel-2026-12-19.md 5c9ddbb605b0c88861bfee3db5f41c13ef6aafa6
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: /Users/lespark/项目/Duishancun/.claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/hud-feedback.md b9100e94e0c1d34bb1f25c4f85787e9e1fd644a0
Reviewed-Content-Hash: design/gdd/stamina-day-cycle.md 3925fc37d1aaa831db0c558afc011fa8f8f54048
Reviewed-Content-Hash: design/gdd/world-map.md 96e8e9a927d9e8d67c06c2237edc51ae60f1a9ba
Reviewed-Content-Hash: design/gdd/movement-interaction.md 38b97a15d8c6dbfffa64788fcbf91541123cc052
Reviewed-Content-Hash: design/gdd/food-processing.md facecd9f5de5fa3e7444ba94bfd2b89f078e7e12
Reviewed-Content-Hash: design/gdd/homestead-progression.md bcdbfa43fc029085d791734b335ff3ffe6702f79
Reviewed-Content-Hash: design/quick-specs/opening-guidance-2026-12-19.md 2206b22d3633cd0503008afbf15071719f6c3494
Reviewed-Content-Hash: design/quick-specs/map-layout-2026-12-19.md 854fb8108dc473ba6d86d2767f50079348eda4dc
Reviewed-Content-Hash: design/quick-specs/rain-anim-2026-12-19.md 30693b2ed8468687fd67cca3a965ccee9d4e67d2
Reviewed-Content-Hash: design/quick-specs/market-hold-qty-2026-12-19.md f9d56e09a884e35f0a75a22f8004758e0bd06f48
Reviewed-Content-Hash: design/game-brief.md 95fbab021634367bc469ee2ecd70464dc333cc82
Reviewed-Content-Hash: design/narrative/world-rules.md b57fb4429c4cb7b297a4021f8ff0a49fc2fb2ebc
Reviewed-Content-Hash: design/narrative/narrative-brief.md 94780edceb8fab03172f0fe46738e4878f6791ff
Reviewed-Content-Hash: data/config.json 4c2fc4a90e333362147c959dae82a5f9634597ee
Reviewed-Content-Hash: src/world/farm_world.gd 7b218fe5f81f316ea8a2c0382eab73514b0b81dc
Reviewed-Content-Hash: src/world/map_router.gd c0a46683470fe2216105868e9dce3095006c715d
Reviewed-Content-Hash: src/main/main.gd b3142790810c6b5b97ef522f00b85427c7d9041e
Reviewed-Content-Hash: production/qa/evidence/playthrough-2026-12-19/results.md 15c7c5df62f38971eaa0f530b14b86ee0829328c
