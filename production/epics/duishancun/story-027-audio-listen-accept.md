# Story 027: 听辨验收：混音让路、画面兜底与规格全文收口

> **Epic**: 堆山村
> **Status**: Complete
> **Layer**: Polish
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-20

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief Features 第 7 条`（音效和 BGM：6 条全新分地图晴雨 BGM，雨声共用一条，三张地图底噪，必做短音。关键玩法仍靠画面。）
**Design source**: 短规格 `design/quick-specs/audio-bgm-2026-12-19.md` Acceptance Criteria 全文；声音圣经 Mixing、Accessibility；事件清单 §4、§5。HUD `design/gdd/hud-feedback.md` Visual/Audio；天气 `design/gdd/calendar-weather.md` Visual/Audio。对向复审 APPROVED（`d8c8404`）。
**Estimate source**: `production/estimates/audio-bgm-2026-12-19.md`（`4c5310b`，推荐 6.5 天；本故事约占混音与实机听辨 1 天）

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**:
- N/A (minimal — no control manifest)

---

## Acceptance Criteria

*对着短规格 Acceptance Criteria 全文。窗口固定 1280×720。跑游戏用 `godot-nofocus --path . --windowed --resolution 1280x720`。不要改 `/Applications/Godot.app`。story-025、story-026 已核的资产与挂钩，本故事收口时仍要再过一遍。雨天可用临时调高 `weather.rain_chance` 后过夜，验收完改回。*

- [x] **规格全文听辨。** 在 1280×720 实机按短规格 Acceptance Criteria 全文逐条判定，含开局晴曲、切图换曲、晴雨不同曲、共用雨声跨图、过夜换曲、成功短音、没体力拒绝、面板与切图短音、重开音、胜负停曲、赶集不加层、走路可无脚步。
- [x] **动作音压过 BGM 和雨声。** 播种、浇水、卖出时先听见动作，再听见曲子。雨声不得盖过动作音，也不得成为判断雨天的唯一办法。面板打开时 BGM 降低，关面板后恢复。
- [x] **关掉声音后仍能判断晴雨。** 关掉声音后，顶栏晴雨、天空色和雨丝仍在。第 1 天开局无雨声，画面仍是晴天。
- [x] **关掉声音后仍能判断关键结果。** 关掉声音后仍能从画面知道：没体力没做成、卖掉了、过了一夜、胜负结果。没体力仍看顶栏体力数字和拒绝提示；卖出仍看存钱、背篓和短消息；过夜仍看天数、体力回满和战报；胜负仍看面板。
- [x] **重开口径再核。** 只有重开真正生效时才有重开音。主目录若仍是按 R 立刻重开，按 R 后应听到重开音并回到第 1 天家园晴曲。若确认框已合回：打开确认框和取消确认都没有重开音，本局也不重开。
- [x] **已收口雨丝故事原文仍在。** story-019、story-020 验收仍是改前原文。实现包含雨声和底噪，但不改那些故事正文。
- [x] **No regression。** 不改下雨概率、自动浇水、雨天播种即湿、体力上限、卖价、过夜 7 步、胜负条件。`data/config.json` 的 `stamina_max` 仍为 12，`rain_chance` 验收后仍为 0.28，`rain_from_day` 仍为 2。
- [x] **证据落盘。** 听辨记录、关键画面截图、关掉声音后的画面截图放在 `production/qa/evidence/audio-bgm/`。

---

## Implementation Notes

*无 ADR。本故事以听辨、混音微调和证据收口为主。若挂钩或资产不合格，退回 story-026 或 story-025，不在本故事改玩法规则。*

- 默认混音在扬声器和耳机上都应能听清动作。音乐默认电平低于动作音。雨声默认轻，可关到 0。
- 圣经目标：Music 峰值约 -16 dBFS，SFX 约 -8 dBFS，Ambient 约 -22 dBFS。综合响度约 -18 LUFS，与峰值不是同一个量。本故事按实机听清动作、雨声不盖动作来收口。
- 胜负面板出现后 BGM 已停。此时真正重开，重开音仍要能听见。
- 不因压价播放警报声。
- 复审建议项不在本故事改文档：雨丝规格 Design Delta 仍引同步前画面句；雨丝规格 GDD Update Required 仍写已写入的雨丝句；声音短规格第 9 条仍写雨丝规格正文保持原样；雨丝规格文首仍写待复审。听辨以现行 GDD 与声音短规格播放规则为准。
- 不改 `/Users/lespark/项目/Duishancun-ux-feel`。不改 turbot。

---

## Out of Scope

*由相邻 story 处理，不要在这里实现：*

- Story 025：补做缺失资产或扩大复用范围
- Story 026：重做播放器与挂钩（本故事只验收；不合格则退回）
- 改规格正文、GDD、story-019 / story-020
- 最终外包精修作曲
- story-021 到 story-024

---

## Files

- `src/audio/audio_director.gd`
- `src/main/main.gd`
- `src/main/audio_listen_probe.gd`
- `src/main/audio_listen_gap.gd`
- `production/qa/evidence/audio-bgm/`

（`qa.level: minimal` — 不写测试文件）

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**:
- Visual/Feel: 保留 1280×720 截图于 `production/qa/evidence/audio-bgm/`，并签核。至少覆盖：开局晴天画面、雨天顶栏与雨丝仍在、没体力拒绝提示、卖出后存钱与背篓、过夜后战报、胜负面板、关掉声音后的晴雨与上述画面。
- 听辨不能只靠截图。须留下逐条听辨记录，写明每条规格验收是听到还是没听到。
- `qa.level: minimal` 测试豁免；1280×720 截图不豁免。
- 跑游戏：`godot-nofocus --path . --windowed --resolution 1280x720`。

**Status**: [x] Verified — `production/qa/evidence/audio-bgm/`（关声音后画面仍用已有 `027-*.png`；听辨记录 `027-listen-log.md`；签核 `production/qa/evidence/story-027-audio-listen-accept-evidence.md`；合回后实机 `production/qa/evidence/ux-feel-merge/observe.md`）

---

## Dependencies

- Depends on: `production/epics/duishancun/story-026-audio-playback-hooks.md`
- Unlocks: None

## Completion Notes
**Completed**: 2026-12-20
**Criteria**: 8/8 passing
**Deviations**: ADVISORY — 故事 Manifest Version 为 N/A，现行 control-manifest 为 2026-12-17。Master 限幅 ceiling -1.0 dB 写在 `src/audio/audio_director.gd`。
**Test Evidence**: production/qa/evidence/audio-bgm/ ；签核 production/qa/evidence/story-027-audio-listen-accept-evidence.md ；合回后实机 production/qa/evidence/ux-feel-merge/observe.md
**Reviewed by**: self, no independent review
**Run result**: OBSERVED — 关声音后晴雨、没体力、卖出、过夜、胜负画面仍用已有 027 截图。合回后浇水成功会播 0.800 秒的 sfx_farm_water_01.wav（observe.md 播放记录；执行方没听到）。
**主人听辨（原话）**:
- 总体很不错。浇水的声效改一下，更像浇水一些。
- 嗯，6条都顺。
- 先用吧。指带水滴的洒水试听，已换进游戏，提交 b6be815。
**执行方听辨**: 各轮都记为没听到。不把执行方没听到写成听到。
**证据戳**: src/main/main.gd 在 027 截图之后因 feat/ux-feel 合回而改过；关声音后画面仍沿用已有 027 截图。

## Calls beyond the design
- Master 限幅 ceiling -1.0 dB（`src/audio/audio_director.gd`）；总线电平未改 · kept 2026-12-20
- 浇水短音沿用主人确认的 0.800 秒水滴洒水（`assets/audio/sfx_farm_water_01.wav`、`sfx_farm_water_02.wav`，提交 `b6be815`） · kept 2026-12-20
