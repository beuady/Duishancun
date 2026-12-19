# Story 020: 远近两层、打散可读与三张地图同一套雨

> **Epic**: 堆山村
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: S
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief Look`（雨天斜雨丝；非 Features 条目）
**Design source**: 短规格 `design/quick-specs/rain-anim-2026-12-19.md`（复审 APPROVED，记录 `25bcf44`）§3、§4、§5、§6、§7 与 Acceptance Criteria 全文 13 条；HUD `design/gdd/hud-feedback.md` Core Rules #7、Visual/Audio 与雨天/晴天验收（HUD 新增两条不够当画面清单）；天气 `design/gdd/calendar-weather.md` Visual/Audio（文档同步 `41cc749`，HUD 与天气复审 APPROVED，记录 `90a0fa8`）。
**Estimate source**: `production/estimates/rain-anim-2026-12-19.md`（`62c0198`，推荐 1.5 天；本故事约占两层、打散、可读性、三张地图与规格全文手测）

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**:
- N/A (minimal — no control manifest)

---

## Acceptance Criteria

*对着短规格 Acceptance Criteria 全文。验收窗口固定 1280×720，实机画面判定。手测对照规格全文 13 条，不只跑 HUD 新增的两条。可玩带按 `y = 54` 到 `y = 624`。雨天可用临时调高 `weather.rain_chance` 后过夜得到，验收完改回。story-019 已核的下落、接回、侧面禁入，本故事收口时仍要再过一遍。*

- [x] **远近两层能分开。** 同一雨天画面上能同时看到较慢较淡的一层和较快较清楚的一层，两层都在斜向下落。
- [x] **格子不像贴图。** 同一雨天截一张静帧：雨丝不是现行那种横竖等距的整齐网，也没有整排雨丝齐头排在同一水平线上。
- [x] **顶栏字仍可读。** 雨天看顶栏：第一行「第N天(雨天…)」、体力、家里几口、存钱、安居、选种都能读完；若第二行有过夜战报，战报也能读完。雨丝没有盖住这些字，也没有进入顶栏。
- [x] **底栏不被盖住。** 雨天看底栏：背篓行、米缸行都能读完；本局已播种时键位行也能读完。雨丝没有盖住底栏，也没有进入底栏。
- [x] **可玩区字和作物仍能认。** 雨天静帧里，地块肥力数字和作物仍能认；底栏上方的 `hint_text`、短消息、开局行动句仍可读。
- [x] **三张地图都看得到同一套雨。** 同一雨天里依次站在农田家园、走进菜市场、再上堆山：三张图都有同一套斜向下落的远近雨丝，顶栏仍写雨天。
- [x] **晴天无雨丝。** 第 1 天开局，或任一晴天：天空是晴天色，画面上没有斜雨丝。
- [x] **No regression。** 第 1 天仍必晴。雨天未熟已种田仍自动湿润，雨天新播仍立刻湿。没有雨声。晴天仍不画雨丝。切图、走路、开院内或卖菜面板，都不改变「雨天有雨丝、晴天无雨丝」。
- [x] **规格全文 13 条。** 实现后在 1280×720 实机按短规格 Acceptance Criteria 全文 13 条逐条判定，含 story-019 的「雨天雨丝在动」「连续推进不闪成噪点」「方向是斜向下」「落到下沿后从上面接回」「不从侧面飞入，右侧不长时间无雨」。HUD 新增的雨天/晴天两条不能代替这 13 条。

---

## Implementation Notes

*无 ADR。在 story-019 的下落、裁切与接回之上补两层、打散与可读性。已定口径继续遵守，不退回改规格或 GDD。*

- 必须同时有远层和近层，两层都在动，斜向相同。近层速度必须大于远层，近层透明度必须高于远层。不得做成两层速度、透明度相同。
- 写死的默认值（可在不破坏远近关系的前提下微调，但远近必须一眼能分开）：
  - 远层：下落速度竖直分量 `90` 像素/秒；颜色 `Color(0.8, 0.9, 1.0, 0.28)`；线宽 `1.5`；线段竖向长度 `12`；水平位移按 `6 : 16` 同比缩短；大约 `48–72` 根。
  - 近层：下落速度竖直分量 `180` 像素/秒；颜色 `Color(0.8, 0.9, 1.0, 0.62)`；线宽 `2.5`；线段竖向长度 `16`；水平位移沿用 `6`；大约 `24–40` 根。
- 不得再使用现行整齐格子：`x` 从 20 起每隔 55、`y` 从 60 起每隔 65。每根雨丝的横向位置、循环相位、层内间距都要错开。同一层里相邻雨丝的横向间距不得全部相等；同一时刻不得出现整排雨丝齐头落在同一条水平线上。
- 错位在一局内保持稳定，不得每帧重新随机。
- 条数大约远层 `48–72`、近层 `24–40`，以铺满可玩画面、又能看出两层为准。不要密到把地块肥力数字、作物、`hint_text`、短消息、开局行动句糊成一片。
- 顶栏高度仍是 `54`。顶栏第一行和第二行战报必须仍能读完。底栏高度仍是 `96`。背篓行、米缸行、播种后出现的键位行必须仍能读完。
- 雨丝只画在 `y = 54` 与 `y = 624` 之间。不得画进顶栏或底栏，也不得先画满窗再靠 HUD 盖住。HUD 仍后画。
- 农田家园、菜市场、堆山三张地图同一套雨：同样的斜向、同样的远近两层、同样的下落与接回。切图过程中若当日仍是雨天，落地后仍是这套雨。不改三张地图场景。
- 晴天仍不画。不改下雨概率、自动浇水、雨天播种即湿。不加雨声。不改市场长按。不改晴雨天空色。
- 手测对照规格全文 13 条。证据放到 `production/qa/evidence/rain-anim/`。

---

## Out of Scope

*由相邻 story 处理，不要在这里实现：*

- Story 019：可玩带裁切、纵向接回、左缘加宽、只从上方进入（本故事沿用，不另起一套接回）
- 改下雨概率、自动浇水、雨天播种即湿
- 加雨声或集市环境音
- 改市场长按
- 改规格正文、GDD、`design/game-brief.md`
- 市场长按占用的 story-017、story-018

---

## Files

- `src/main/main.gd`
- `production/qa/evidence/rain-anim/`

（`qa.level: minimal` — 不写测试文件）

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**:
- Visual/Feel: 保留 1280×720 截图于 `production/qa/evidence/rain-anim/`，并签核。
- 至少覆盖：雨天静帧能分开远近两层且格子不像贴图；顶栏两行、底栏各行、肥力数字、作物、`hint_text`、短消息、开局行动句仍可读；农田家园、菜市场、堆山三张地图同一套雨；第 1 天或晴天无雨丝。
- 规格全文 13 条的手测记录一并放入该目录。story-019 的连拍可沿用，但本故事仍须按 13 条收口。
- `qa.level: minimal` 测试豁免；1280×720 截图不豁免。
- 验收可临时调高 `weather.rain_chance` 后过夜，验收完改回。

**Status**: [x] Verified — `production/qa/evidence/rain-anim/`（独立实机 1280×720；`story-020-evidence.md`、`story-020-spec-13.md`、`story-020-independent-verify-log.txt`）

---

## Dependencies

- Depends on: `production/epics/duishancun/story-019-rain-fall-wrap.md`
- Unlocks: None

## Completion Notes
**Completed**: 2026-12-19
**Criteria**: 9/9 passing
**Deviations**: None
**Test Evidence**: `production/qa/evidence/rain-anim/` ；独立核对日志 `production/qa/evidence/rain-anim/story-020-independent-verify-log.txt`。`qa.level: minimal` 豁免测试文件；1280×720 截图与约 1 秒连拍仍保留。既有 PNG 哈希互不相同。
**Reviewed by**: self, no independent review
**Run result**: OBSERVED — 独立实机 1280×720。第 1 天晴天无雨丝；过夜成雨后远近两层斜向下落、格子不像贴图；顶栏底栏与可玩区字仍可读；三张地图同一套雨。规格 13 条含下落、接回、侧面禁入本轮重核。10 秒监视右缘 80 像素最长约 0.40 秒空档，不是长时间无雨。`data/config.json` 的 `rain_chance` 仍为 `0.28`。

## Calls beyond the design
- none beyond the design
