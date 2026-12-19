# Story 026: 播放挂钩：分地图晴雨 BGM、雨声底噪与必做短音

> **Epic**: 堆山村
> **Status**: Complete
> **Layer**: Polish
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief Features 第 7 条`（音效和 BGM：6 条全新分地图晴雨 BGM，雨声共用一条，三张地图底噪，必做短音。关键玩法仍靠画面。）
**Design source**: 短规格 `design/quick-specs/audio-bgm-2026-12-19.md`（审核已通过，规格提交 `32ca014`，复审 `b2d61a5`）Core Rules 全文与 Acceptance Criteria；声音圣经 Adaptive Music、SFX Rules、Mix Bus；事件清单 §2、§3、§5、§7。GDD 范围已同步（`d9126aa`）。
**Estimate source**: `production/estimates/audio-bgm-2026-12-19.md`（`4c5310b`，推荐 6.5 天；本故事约占挂钩对照 0.5 天、BGM 与环境接入 1.5 天、短音挂钩 1 天）

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**:
- N/A (minimal — no control manifest)

---

## Acceptance Criteria

*对着已通过规格 Acceptance Criteria 里与播放、换曲、短音触发有关的条目。窗口固定 1280×720。跑游戏用 `godot-nofocus --path . --windowed --resolution 1280x720`。雨天可用临时调高 `weather.rain_chance` 后过夜得到，验收完改回。混音是否压过动作、关掉声音后画面是否仍能判断，由 story-027 收口；本故事先把该响的响对、不该响的不响。*

- [ ] **开局家园晴曲，无雨声。** 开局或重开真正生效后，人在家园、第 1 天晴天，能听到家园晴曲；此时没有雨声。
- [ ] **切图换对应地图曲。** 从家园走到菜市场、再走回、再上堆山，BGM 分别换成对应地图的曲子。切图交叉淡入约 0.8 秒。切图不重置天数和体力。切图有短音。
- [ ] **晴雨换曲，雨声共用。** 同一张地图上晴天与雨天曲子不同。雨天能听到共用雨声；切到另一张地图后仍是同一条雨声，只换地图曲和底噪。雨声不得在切图瞬间爆音。同时顶栏晴雨、天空色和雨丝仍按现行画面规则变化。
- [ ] **过夜换家园次日曲。** 过夜后能听到家园次日天气对应的曲子，同时天数、体力回满和战报仍更新。
- [ ] **成功才播成功音。** 播种、浇水、收获、挑井水、采山货、卖菜、腌菜、修院成功时各有一声。失败或拒绝时不播对应成功音。卖出后有卖出音，同时存钱、背篓和短消息仍更新。
- [ ] **没体力有拒绝音，其他拒绝不另做声。** 没体力拒绝时有拒绝音，同时顶栏体力数字和拒绝提示仍写出所需与剩余。缺钱、背篓满、过夜地点不对时，没有另做的拒绝音，现行短消息仍在。
- [ ] **面板、切图短音。** 开院内或卖菜面板、关面板、切图，各有对应短音，同时面板或地图的画面变化仍在。开面板不换曲，只压低 BGM。院内按 T 过夜前先关面板也算关面板。
- [ ] **重开音只跟真正生效的重开。** 只有重开真正生效时才有重开音，并停本局曲子、起第 1 天家园晴曲。主目录现行代码仍是按 R 立刻 `_reset()`，此时按 R 即真正重开，应播重开音。若确认框已合回：第一次按 R 只打开确认，不播重开音、不停曲、不换曲；Esc 取消确认也不播、也不重开；Enter 确认后才播。这一声不代替确认框。
- [ ] **胜负停曲，重开音仍能听见。** 胜负面板出现后 BGM 停掉，只留面板与重开提示；没有突然巨响，也没有另起的战斗式终曲。面板上真正重开时，重开音仍能听见。胜利收束、失败收束按事件清单播放。
- [ ] **赶集不加层，走路可无脚步。** 赶集日菜市场晴雨曲上没有另加的市井节奏层；顶栏「赶集日」和菜市场标题仍在。走路可以没有脚步声。

---

## Implementation Notes

*无 ADR。Godot 4.7.2 自带 `AudioStreamPlayer` 即可。本版不引入 FMOD / Wwise。实现口径已定，不退回改规格或 GDD。*

- 新建播放与总线。建议 Music / SFX / Ambient 分总线。音量与交叉淡入、面板衰减进数据或音频设置，不写死在玩法判定里。本故事可以改 `project.godot` 加总线，可以给 `data/config.json` 与 `game_config.gd` 加音频键；不改体力、价格、天气概率、过夜步数和胜负条件。
- 同时只播一条地图 BGM。雨声是环境层。切图：旧图 BGM 与旧图底噪淡出，新图淡入。`0.35 s` 切图冷却期间不反复切曲。雨天切图共用雨声不断。
- 晴雨换曲跟 `is_rainy` 走，与天空色、雨丝同一时刻。第 1 天必晴。雨声仅 `is_rainy == true`。
- 过夜：先收束当前曲，播过夜音，再按家园与新一天天气起曲。现行过夜后仍在家园。
- 成功判定不要靠解析短消息字符串。`FarmWorld` 与卖出、腌菜、修院目前只返回字符串。用动作前后状态或明确成功标记。没体力只认 `_short_of_stamina()` 那一类拒绝。
- 开面板：`main.gd` 里 `_trigger_interact()` 把 `_active_panel` 设为 `YARD` 或 `MARKET`。关面板：院内或卖菜 `Esc` / `Q`，以及院内按 T 过夜前先关面板。
- 重开：现行 `_unhandled_input` 在 `KEY_R` 按下后立刻 `_reset()`。重开音、停曲、起第 1 天家园晴曲都挂在 `_reset()` 真正执行之后，不挂在按键探测的其他路径。不要改 `/Users/lespark/项目/Duishancun-ux-feel`。确认框若尚未合回，主目录仍按立刻重开验收；故事必须写清合回后的口径，避免把声音绑死在「第一次按 R」。
- 胜负：`GAME_OVER` / `ENDING` 面板出现后停 BGM。此时真正重开，重开音仍播。
- 玩法音效用 2D。动作音在动作生效的同一帧或下一帧。
- 不改 story-019、story-020 原文。不改雨丝画法。不改 `/Applications/Godot.app`。

### 风险与备注（本次不改文档）

- 雨丝规格 Design Delta 仍引同步前的画面句。播放雨声时以现行 `calendar-weather.md`、`hud-feedback.md` 和声音短规格为准。
- 雨丝规格 GDD Update Required 仍写已写入的雨丝句。
- 声音短规格第 9 条仍写雨丝规格正文保持原样。
- 雨丝规格文首仍写待复审。对向复审已 APPROVED（`d8c8404`）。
- `feat/ux-feel` 已拆出 R 先确认故事，尚未合回。合回后必须重核：第一次按 R 和取消都不播重开音。

---

## Out of Scope

*由相邻 story 处理，不要在这里实现：*

- Story 025：资产初稿、命名、格式、复用清单（本故事使用那些文件，不重做 6 条 BGM 作曲）
- Story 027：混音是否让动作压过 BGM、关掉声音后画面兜底、规格验收全文与证据收口
- 改体力、价格、天气概率、过夜 7 步、胜负条件
- 改规格正文、GDD、story-019 / story-020
- 改 ux-feel 工作区；不占用 story-021 到 story-024

---

## Files

- `src/audio/audio_director.gd`
- `src/main/main.gd`
- `src/main/audio_probe.gd`
- `src/world/farm_world.gd`
- `src/config/game_config.gd`
- `data/config.json`
- `data/config-notes.md`
- `project.godot`
- `default_bus_layout.tres`
- `production/qa/evidence/audio-bgm/026-listen-log.md`
- `production/qa/evidence/audio-bgm/026-probe-log.txt`
- `production/qa/evidence/audio-bgm/026-master.wav`
- `production/qa/evidence/audio-bgm/026-*.png`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `qa.level: minimal` 测试豁免。须留下 1280×720 实机听辨记录于 `production/qa/evidence/audio-bgm/`，覆盖开局、切图、晴雨、雨声跨图、过夜、成功短音、没体力拒绝、面板、重开、胜负停曲。
- Visual/Feel 听辨截图与关掉声音后的画面核对由 story-027 收口；本故事记录至少要能证明该响的响了、失败时没播成功音。
- 跑游戏：`godot-nofocus --path . --windowed --resolution 1280x720`。

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/duishancun/story-025-audio-assets-draft.md`
- Unlocks: `production/epics/duishancun/story-027-audio-listen-accept.md`

## Completion Notes
**Completed**: 2026-12-19
**Criteria**: 10/10 passing
**Deviations**: ADVISORY — 故事 Manifest Version 为 N/A，现行 control-manifest 为 2026-12-17。过夜淡出 0.35 秒写在 `src/audio/audio_director.gd`，协调方已保留。
**Test Evidence**: production/qa/evidence/audio-bgm/（qa.level minimal 下 Integration 测试豁免；听辨记录、探针日志与 1280×720 截图仍在）
**Reviewed by**: self, no independent review
**Run result**: OBSERVED — 1280×720 开局家园晴曲无雨声，切图换曲，雨天共用雨声跨图，成功才播成功音，胜负停曲后重开音仍在。证据 production/qa/evidence/audio-bgm/026-listen-log.md

## Calls beyond the design
- 默认电平 Music -8 dB、SFX 0 dB、Ambient -6 dB、雨声再减 4 dB（`data/config.json`）；混音是否压过动作留给 story 027 · kept 2026-12-19
- 过夜时当前曲 0.35 秒淡出（`src/audio/audio_director.gd`） · kept 2026-12-19
- 胜负面板出现后底噪和雨声也停（`src/audio/audio_director.gd`） · kept 2026-12-19
- Music / SFX / Ambient 三条总线（`default_bus_layout.tres`） · kept 2026-12-19
- 播种、浇水、收获两条短音按顺序轮换（`src/audio/audio_director.gd`） · kept 2026-12-19
