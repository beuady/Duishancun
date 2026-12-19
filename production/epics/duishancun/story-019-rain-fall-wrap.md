# Story 019: 雨丝在可玩带内斜向下落并循环接回

> **Epic**: 堆山村
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief Look`（雨天斜雨丝；非 Features 条目）
**Design source**: 短规格 `design/quick-specs/rain-anim-2026-12-19.md`（复审 APPROVED，记录 `25bcf44`）§1、§2、§4.3、§5.3、§7；HUD `design/gdd/hud-feedback.md` Core Rules #7 与 Visual/Audio；天气 `design/gdd/calendar-weather.md` Visual/Audio（文档同步 `41cc749`，HUD 与天气复审 APPROVED，记录 `90a0fa8`）。
**Estimate source**: `production/estimates/rain-anim-2026-12-19.md`（`62c0198`，推荐 1.5 天；本故事约占下落、裁切、接回与侧面禁入）

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**:
- N/A (minimal — no control manifest)

---

## Acceptance Criteria

*对着短规格 Acceptance Criteria。验收窗口固定 1280×720，实机画面判定，不靠读代码。可玩带按顶栏下沿 `y = 54`、底栏上沿 `y = 624`。雨天可用把 `data/config.json` 里 `weather.rain_chance` 临时调高后过夜得到，验收完改回；改概率不是本故事交付物。本故事先核下落、接回与侧面禁入；远近两层、打散静帧、可读性与三张地图由 story-020 收口。*

- [x] **雨天雨丝在动。** 当日顶栏写「雨天」时，盯住画面约 1 秒：斜雨丝的位置相对刚才已经变了，不是钉在原地的格子。
- [x] **雨丝连续推进，不闪成噪点。** 盯住约 1 秒：雨丝连续沿斜向推进，不整屏闪成噪点。
- [x] **方向是斜向下。** 同一雨天里连续看几根雨丝：它们沿斜线往画面下方走，上端相对下端偏右，与现行「略向左下落」同向。看不到竖直下落、往上走或往右斜。
- [x] **落到下沿后从上面接回。** 看到雨丝进入底栏上沿 `y = 624` 一带后，能在画面上方（顶栏下沿 `y = 54` 一带）看到同层、同斜向的雨丝继续下落。不会掉出可玩带后永远消失。接回高度只走这一条，不得落到窗口底边 `y = 720` 再接回。
- [x] **不从侧面飞入，右侧不长时间无雨。** 雨丝只从画面上方进入可玩区，不从左右侧面飞进来。一局里可玩画面始终铺满，右侧不会长时间无雨。
- [x] **晴天无雨丝。** 第 1 天开局，或任一晴天：天空是晴天色，画面上没有斜雨丝。
- [x] **雨丝不进入顶栏和底栏。** 雨天看画面：斜线段裁在可玩带 `y = 54` 到 `y = 624` 内，没有画进顶栏或底栏。不得先画满窗再靠 HUD 盖住来充当接回条件。

---

## Implementation Notes

*无 ADR。实现口径已定，写进本故事，不退回改规格或 GDD。主改 `src/main/main.gd` 的 `_draw_rain()`；`draw_overlay()` 保持先雨后 HUD；`screen_overlay.gd` 已每帧 `queue_redraw()`，预期不改。*

- 仅当 `_world.is_rainy == true` 时画雨丝。`is_rainy == false` 时一根都不画。第 1 天必晴，开局与按 `R` 重开后的第 1 天没有雨丝。
- 雨丝画在 `ScreenOverlay` 屏幕空间，不跟镜头走，不钉在地图坐标上。切图、走路不另做一套雨。
- 斜向沿用现行：线段上端相对下端偏右，水平位移与竖直位移之比保持 `6 : 16`。不得改成竖直雨、向右斜的雨，或横着飘的雨。
- 位置随时间连续变化。时间源可沿用 `Time.get_ticks_msec()`，与 `_opening_breath_alpha()` 相同，不必另起天气时钟。站着不动看画面，雨丝必须在动。
- 雨丝只画在顶栏下沿到底栏上沿之间。现行 `1280×720` 下可玩带是 `y = 54` 到 `y = 624`。斜线段要裁在可玩带内：近层竖向长度约 16、远层约 12，若只判断锚点而不裁线段，下端接近 `y = 624` 或上端刚从 `y = 54` 接回时，线会画进底栏或顶栏。
- 一根雨丝的下端到达 `y = 624` 后，从 `y = 54` 接回，继续下落。接回后仍是同一斜向、同一层。循环不断。不得改成落到 `y = 720` 再接回。
- 雨丝只允许从画面上方进入可玩区，不得从左右侧面飞进来。
- 向左走出左缘后，本根不再从侧面接回。它继续按同一斜向、同一层在可玩带高度内推进；到下一次纵向接回时，把横向位置加上画面宽度，从画面右上方重新进入。
- 开局排布要在画面右侧外预留一段雨丝。右侧外预留的雨丝也只从画面上方进入，不从右缘中段滑入。右侧外、尚未进入画面的雨丝可以不画。一局里可玩画面必须始终铺满。
- 错位在一局内保持稳定：同一根雨丝每帧只沿斜向推进，不得每帧重新随机位置。
- 本故事可以先用一层能看出斜向下落的雨丝把裁切与接回做对；远近两层默认值、条数与打散静帧由 story-020 补齐。不得为了本故事先画满窗再靠 HUD 盖住。
- Godot 4.7 的 CanvasItem 线条无默认抗锯齿，线宽保持清晰。雨丝常量写在视图脚本即可，不必进 `data/config.json`。
- 不改下雨概率、自动浇水、雨天播种即湿。不加雨声。不改市场长按。不改晴雨天空色。

---

## Out of Scope

*由相邻 story 处理，不要在这里实现：*

- Story 020：远近两层默认值与条数、打散格子静帧、顶栏底栏与可玩区字可读、三张地图同一套雨、规格全文 13 条收口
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
- Visual/Feel: 保留 1280×720 截图或约 1 秒连拍于 `production/qa/evidence/rain-anim/`，并签核。下落是否在动、是否闪成噪点，单张静帧不够，须留下连拍或短记录。
- 至少覆盖：雨天约 1 秒在动、斜向下、下沿接回上沿、不从侧面飞入、晴天无雨丝、雨丝不进入顶栏和底栏。
- `qa.level: minimal` 测试豁免；1280×720 截图不豁免。
- 验收可临时调高 `weather.rain_chance` 后过夜，验收完改回。

**Status**: [x] Created — `production/qa/evidence/rain-anim/`

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/duishancun/story-020-rain-layers-maps.md`

## Completion Notes
**Completed**: 2026-12-19
**Criteria**: 7/7 passing
**Deviations**: None
**Test Evidence**: `production/qa/evidence/rain-anim/` ；独立核对日志 `production/qa/evidence/rain-anim/independent-verify-log.txt`。`qa.level: minimal` 豁免测试文件；1280×720 截图与约 1 秒连拍仍保留。既有 8 张 PNG 哈希互不相同。
**Reviewed by**: self, no independent review
**Run result**: OBSERVED — 独立实机 1280×720。第 1 天晴天无雨丝；过夜成雨后约 1 秒连拍雨丝斜向下落且不闪成噪点；下端贴近 `y = 624` 后从顶栏下沿接回；右侧不长时间无雨；雨丝不进入顶栏和底栏。`data/config.json` 的 `rain_chance` 仍为 `0.28`。

## Calls beyond the design
- none beyond the design
