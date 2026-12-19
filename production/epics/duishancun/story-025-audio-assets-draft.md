# Story 025: 声音资产初稿：6 条新作 BGM、共用雨声、底噪与必做短音

> **Epic**: 堆山村
> **Status**: Complete
> **Layer**: Polish
> **Type**: Config/Data
> **Estimate**: L
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief Features 第 7 条`（音效和 BGM：6 条全新分地图晴雨 BGM，雨声共用一条，三张地图底噪，必做短音。关键玩法仍靠画面。）
**Design source**: 短规格 `design/quick-specs/audio-bgm-2026-12-19.md`（审核已通过，规格提交 `32ca014`，复审 `b2d61a5`）Core Rules 第 2–5、8、10 条与 Tuning Knobs；声音圣经 `design/audio/sound-bible.md` Music Direction、SFX、Technical Specifications；事件清单 `design/audio/audio-duishancun.md` §2、§3、§6、§9。简报和 GDD 范围已同步（`d9126aa`）。雨丝规格雨声口径已改（`12226b9`），对向复审 APPROVED（`d8c8404`）。
**Estimate source**: `production/estimates/audio-bgm-2026-12-19.md`（`4c5310b`，推荐 6.5 天；本故事约占资产初稿 2.5 天）

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**:
- N/A (minimal — no control manifest)

---

## Acceptance Criteria

*对着已通过规格、声音圣经与事件清单的资产口径。本故事只验收文件是否齐、是否新作、是否可循环、命名与格式是否对得上。进游戏后的换曲、短音触发、混音与关掉声音后的画面兜底，由 story-026、story-027 收口。验收可在编辑器或系统播放器听文件；窗口与进游戏听辨留给后续故事。*

- [ ] **6 条 BGM 全部新作且能循环。** 仓库里有 `bgm_farm_clear`、`bgm_farm_rain`、`bgm_market_clear`、`bgm_market_rain`、`bgm_mountain_clear`、`bgm_mountain_rain` 六条。每条都是堆山村新曲，能无缝循环，单条建议 60–120 秒。没有把早点 `morning_loop.wav` 用成其中任何一条，也没有把它写成候选。
- [ ] **晴雨曲和三张地图能分开。** 同一地图的晴天曲与雨天曲听起来不同。家园、菜市场、堆山的曲子能分开。菜市场曲可以稍亮，但仍无人声唱词。赶集日不另做市井节奏层。
- [ ] **共用雨声只有一条。** 有且只有一条循环 `amb_weather_rain_loop`。三张地图不各做一条雨声。雨声是细雨，无炸雷。
- [ ] **三张地图底噪。** 有家园、菜市场、堆山三条底噪循环。家园很轻，集市与堆山轻。集市底噪无可辨词。
- [ ] **必做短音齐。** 播种、浇水、收获各至少 2 个变体。挑井水、采山货、腌菜、修院、没体力拒绝、R 重开、切图、失败收束都有新做短音。卖菜、过夜、开面板、关面板、胜利收束可用新做，或只用设计写明的早点 `coin`、`settle`、`open`、`tick`、`goal`。
- [ ] **复用范围不扩大。** 若拷入早点短音，只允许 `coin.wav`、`open.wav`、`settle.wav`、`goal.wav`、`tick.wav`。仓库里没有 `leave.wav`、`protect.wav`、`morning_loop.wav`。失败收束不借用 `leave.wav`。
- [ ] **格式与命名。** BGM 与环境循环为 OGG，44.1 kHz，16 bit。短音为 WAV，44.1 kHz，16 bit。文件名按声音圣经：`bgm_*`、`sfx_*`、`amb_*`。走路脚步本版不做。
- [ ] **已收口雨丝故事原文不改。** `story-019`、`story-020` 正文与验收仍是改前原文，包括其中「不加雨声 / 没有雨声」。本故事不改那些文件。

---

## Implementation Notes

*无 ADR。资产初稿口径已定，写进本故事，不退回改规格或 GDD。本拆故事步不生成、不拷贝音频；实现本故事时才制作或按复用清单拷入。*

- 对照目录：`/Users/lespark/项目/simulated-experience-game/assets/audio/`。可复用仅限事件清单 §9.2 的 5 条。实现时才拷，且只拷这 5 条。
- `morning_loop.wav` 不得作为任何一条堆山村 BGM，也不得写成候选。约 27 秒的早点循环不能假装覆盖 6 条分地图晴雨曲。
- 其余必做事件早点没有对应素材，全部新做：播种、浇水、收获、挑井水、采山货、腌菜、修院、没体力拒绝、R 重开、切图、失败收束、共用雨声、三张地图底噪。
- 建议落点：`assets/audio/`。圣经命名例：`bgm_farm_clear.ogg`、`sfx_farm_plant_01.wav`、`amb_weather_rain_loop.ogg`、`amb_map_mountain_loop.ogg`。
- 初稿目标：能循环、能分清三张地图和晴雨、短音能对上事件。最终外包精修作曲不在本故事。
- 动作音变体优先播种、浇水、收获，各 2 个。
- 不改体力、价格、天气概率、过夜和胜负。不改 `src/` 玩法判定。本故事可以先不接播放。
- 跑游戏若需确认工程仍能开：`godot-nofocus --path . --windowed --resolution 1280x720`。不要改 `/Applications/Godot.app`。

### 风险与备注（本次不改文档）

- 雨丝规格 Design Delta 仍引同步前的画面句。资产与雨声实现以现行天气 GDD、HUD GDD 和声音短规格为准。
- 雨丝规格 GDD Update Required 仍写已写入的雨丝句。
- 声音短规格第 9 条仍写雨丝规格正文保持原样。雨丝规格已改雨声口径。
- 雨丝规格文首仍写待复审。对向复审已 APPROVED，记录 `d8c8404`。
- 设计步验收曾写「仓库里仍无拷入的早点音频文件」。那是设计步口径。本实现故事允许按清单拷入上述 5 条；`leave`、`protect`、`morning_loop` 仍禁止。

---

## Out of Scope

*由相邻 story 处理，不要在这里实现：*

- Story 026：播放器、总线、BGM 换曲、雨声与底噪接入、必做短音挂钩、重开音只跟真正生效的重开
- Story 027：1280×720 实机听辨、混音让路、关掉声音后画面仍能判断、规格验收全文收口
- 改游戏玩法数值、改规格正文、改 GDD、改 story-019 / story-020 原文
- 最终外包精修作曲
- story-021 到 story-024（另一工作区 `feat/ux-feel` 已占用，本目录不建这些编号）

---

## Files

- `assets/audio/amb_map_farm_loop.ogg`
- `assets/audio/amb_map_farm_loop.ogg.import`
- `assets/audio/amb_map_market_loop.ogg`
- `assets/audio/amb_map_market_loop.ogg.import`
- `assets/audio/amb_map_mountain_loop.ogg`
- `assets/audio/amb_map_mountain_loop.ogg.import`
- `assets/audio/amb_weather_rain_loop.ogg`
- `assets/audio/amb_weather_rain_loop.ogg.import`
- `assets/audio/bgm_farm_clear.ogg`
- `assets/audio/bgm_farm_clear.ogg.import`
- `assets/audio/bgm_farm_rain.ogg`
- `assets/audio/bgm_farm_rain.ogg.import`
- `assets/audio/bgm_market_clear.ogg`
- `assets/audio/bgm_market_clear.ogg.import`
- `assets/audio/bgm_market_rain.ogg`
- `assets/audio/bgm_market_rain.ogg.import`
- `assets/audio/bgm_mountain_clear.ogg`
- `assets/audio/bgm_mountain_clear.ogg.import`
- `assets/audio/bgm_mountain_rain.ogg`
- `assets/audio/bgm_mountain_rain.ogg.import`
- `assets/audio/sfx_day_overnight.wav`
- `assets/audio/sfx_day_overnight.wav.import`
- `assets/audio/sfx_day_restart.wav`
- `assets/audio/sfx_day_restart.wav.import`
- `assets/audio/sfx_end_fail.wav`
- `assets/audio/sfx_end_fail.wav.import`
- `assets/audio/sfx_end_win.wav`
- `assets/audio/sfx_end_win.wav.import`
- `assets/audio/sfx_farm_harvest_01.wav`
- `assets/audio/sfx_farm_harvest_01.wav.import`
- `assets/audio/sfx_farm_harvest_02.wav`
- `assets/audio/sfx_farm_harvest_02.wav.import`
- `assets/audio/sfx_farm_plant_01.wav`
- `assets/audio/sfx_farm_plant_01.wav.import`
- `assets/audio/sfx_farm_plant_02.wav`
- `assets/audio/sfx_farm_plant_02.wav.import`
- `assets/audio/sfx_farm_water_01.wav`
- `assets/audio/sfx_farm_water_01.wav.import`
- `assets/audio/sfx_farm_water_02.wav`
- `assets/audio/sfx_farm_water_02.wav.import`
- `assets/audio/sfx_farm_well.wav`
- `assets/audio/sfx_farm_well.wav.import`
- `assets/audio/sfx_home_pickle.wav`
- `assets/audio/sfx_home_pickle.wav.import`
- `assets/audio/sfx_home_repair.wav`
- `assets/audio/sfx_home_repair.wav.import`
- `assets/audio/sfx_map_change.wav`
- `assets/audio/sfx_map_change.wav.import`
- `assets/audio/sfx_market_sell.wav`
- `assets/audio/sfx_market_sell.wav.import`
- `assets/audio/sfx_mountain_forage.wav`
- `assets/audio/sfx_mountain_forage.wav.import`
- `assets/audio/sfx_stamina_deny.wav`
- `assets/audio/sfx_stamina_deny.wav.import`
- `assets/audio/sfx_ui_panel_close.wav`
- `assets/audio/sfx_ui_panel_close.wav.import`
- `assets/audio/sfx_ui_panel_open.wav`
- `assets/audio/sfx_ui_panel_open.wav.import`
- `production/qa/evidence/audio-bgm/amb_map_farm_loop-spectrum.png`
- `production/qa/evidence/audio-bgm/amb_map_farm_loop-wave.png`
- `production/qa/evidence/audio-bgm/amb_map_market_loop-spectrum.png`
- `production/qa/evidence/audio-bgm/amb_map_market_loop-wave.png`
- `production/qa/evidence/audio-bgm/amb_map_mountain_loop-spectrum.png`
- `production/qa/evidence/audio-bgm/amb_map_mountain_loop-wave.png`
- `production/qa/evidence/audio-bgm/amb_weather_rain_loop-spectrum.png`
- `production/qa/evidence/audio-bgm/amb_weather_rain_loop-wave.png`
- `production/qa/evidence/audio-bgm/analysis.json`
- `production/qa/evidence/audio-bgm/asset-inventory.md`
- `production/qa/evidence/audio-bgm/bgm_farm_clear-spectrum.png`
- `production/qa/evidence/audio-bgm/bgm_farm_clear-wave.png`
- `production/qa/evidence/audio-bgm/bgm_farm_rain-spectrum.png`
- `production/qa/evidence/audio-bgm/bgm_farm_rain-wave.png`
- `production/qa/evidence/audio-bgm/bgm_market_clear-spectrum.png`
- `production/qa/evidence/audio-bgm/bgm_market_clear-wave.png`
- `production/qa/evidence/audio-bgm/bgm_market_rain-spectrum.png`
- `production/qa/evidence/audio-bgm/bgm_market_rain-wave.png`
- `production/qa/evidence/audio-bgm/bgm_mountain_clear-spectrum.png`
- `production/qa/evidence/audio-bgm/bgm_mountain_clear-wave.png`
- `production/qa/evidence/audio-bgm/bgm_mountain_rain-spectrum.png`
- `production/qa/evidence/audio-bgm/bgm_mountain_rain-wave.png`
- `production/qa/evidence/audio-bgm/listen-log.md`
- `production/qa/evidence/audio-bgm/listen-reel-index.txt`
- `production/qa/evidence/audio-bgm/listen-reel.wav`
- `production/qa/evidence/audio-bgm/probe.json`
- `production/qa/evidence/audio-bgm/stamp.txt`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Config/Data
**Required evidence**:
- Config/Data: `qa.level: minimal` 下测试豁免。本故事仍须留下资产清单与听文件记录于 `production/qa/evidence/audio-bgm/`，写明 6 条 BGM、雨声、三条底噪、必做短音、复用了哪几条早点短音，以及未拷入 `leave`、`protect`、`morning_loop`。
- 进游戏 1280×720 听辨由 story-027 收口，不在本故事单独宣称规格全文通过。

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/duishancun/story-026-audio-playback-hooks.md`

## Completion Notes
**Completed**: 2026-12-19
**Criteria**: 8/8 passing
**Deviations**: ADVISORY — 故事 Manifest Version 为 N/A，现行 control-manifest 为 2026-12-17。OGG 文件本身是 Vorbis，16 bit 指 44.1 kHz 母带与解码；短音为 WAV PCM 16 bit。
**Test Evidence**: production/qa/evidence/audio-bgm/（qa.level minimal 下 Config/Data 测试豁免；资产清单与听文件记录仍在）
**Reviewed by**: self, no independent review
**Run result**: N/A — 本故事只交资产文件，播放挂钩留给 story-026；听文件记录在 production/qa/evidence/audio-bgm/listen-log.md。进游戏换曲与 1280×720 听辨留给 story-026 / story-027，本故事不宣称已在游戏里听到。

## Calls beyond the design
- BGM 用拨弦、箫、暗铺底与轻木鱼新合成（`assets/audio/bgm_*.ogg`） · kept 2026-12-19
- 雨声循环 16 秒、三张地图底噪循环 18 秒（`assets/audio/amb_*.ogg`） · kept 2026-12-19
- 复用短音按圣经改名：coin→卖菜、open→开面板、settle→过夜、goal→胜利、tick→关面板 · kept 2026-12-19
- Godot 导入把 10 条循环的 loop 打开（`assets/audio/*.ogg.import`） · kept 2026-12-19
