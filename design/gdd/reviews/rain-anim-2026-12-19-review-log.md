# Review Log: rain-anim-2026-12-19.md

## Review — 2026-12-19 — Verdict: NEEDS REVISION
Review mode: solo · Workflow: minimal
Scope signal: S
Specialists: none (solo mode)
Blocking items: 2 | Recommended: 5
Summary: 本规格是 Tweak，审核状态仍为待审；文首已写明主人同意按推荐口径完善，不等于本次审核通过。对照 `hud-feedback.md`、`calendar-weather.md`、`game-brief.md` 与现行 `_draw_rain()` / `draw_overlay()` / `screen_overlay.gd` 后，斜向下落、远近两层、打散格子、不挡顶栏字和底栏、三张地图同一套雨、不改下雨概率与雨天浇水、不加雨声，这些口径都已写上。阻塞在循环接回：§2.3 把接回写死在窗口底边 `y = 720`，§5.3 又允许把雨丝裁在底栏上沿；斜向持续向左下走时，正文也没有写横向出界后同一根雨丝怎么回到可玩画面。workflow 为 minimal，缺 8 节 GDD 章节不作为失败理由。本次不改规格正文、GDD 和代码。
Prior verdict resolved: First review

### Completeness
workflow 为 `minimal`，本文件是 quick-spec，不要求 8 节 GDD。`gdd-structure-check.sh` 报 PRESENT: Acceptance Criteria；ABSENT: Overview, Player Fantasy, Detailed Rules, Formulas, Edge Cases, Dependencies, Tuning Knobs。按任务约定视为预期，不据此判失败。本文自有 Change Summary、Motivation、Design Delta、New Rules / Values §1–§7、Affected Systems、Acceptance Criteria。

本工作区分支 `feat/rain-anim` 当前 HEAD 为 `ed43e75`。本 checkout 没有 `.claude/`（该目录被 gitignore，且本 worktree 未带出），`/design-review` 技能正文按同仓库主工作树 `/Users/lespark/项目/Duishancun/.claude/skills/design-review/SKILL.md` 读取，哈希与既往审核记录一致。未改主目录，也未改 `Duishancun-market-hold`。

### Dependency Graph
本文无 GDD 式 Dependencies 节。点名对照文件均存在：
- ✓ design/gdd/hud-feedback.md
- ✓ design/gdd/calendar-weather.md
- ✓ design/game-brief.md
- ✓ design/gdd/world-map.md
- ✓ design/gdd/farming-soil.md
- ✓ src/main/main.gd（`_draw_rain()`、`draw_overlay()`）
- ✓ src/main/screen_overlay.gd
- ✓ src/world/maps/map_farm_home.tscn
- ✓ src/world/maps/map_market.tscn
- ✓ src/world/maps/map_mountain.tscn
- ✓ data/config.json（`weather.rain_chance` `0.28`，`weather.rain_from_day` `2`，viewport `1280×720`）

### Registry Values
检索了 registry 全部 `name` 及作物名、地力上下限、肥力产量等键。本文未改作物、地力、产量或房屋数值。写到的天气默认值 `rain_from_day = 2`、`rain_chance = 0.28` 与 `data/config.json` 及 `calendar-weather.md` 一致。未发现改写注册表数值。

### 对照结论（任务指定项）
1. **雨丝斜向下落并循环接回。** §2 写明沿用现行 `(x, y)` 到 `(x - 6, y + 16)`、水平:竖直 `6 : 16`、略向左下落，位置随时间连续变化，落到下沿后从上面接回。Motivation 对现行静止格子的描述与 `_draw_rain()` 一致：`x` 从 20 每隔 55，`y` 从 60 每隔 65，颜色 `Color(0.8, 0.9, 1.0, 0.55)`，线宽 `2.5`。`screen_overlay.gd` 每帧 `queue_redraw()`，`draw_overlay()` 仅在 `_world.is_rainy` 时先 `_draw_rain()` 再画 HUD，动画加得上。接回本身未收口，见阻塞项。
2. **远近两层能分开。** §3 要求两层同时在动、斜向相同；远层 `90` 像素/秒、透明度 `0.28`、线宽 `1.5`、竖向长度 `12`；近层 `180`、`0.62`、`2.5`、`16`。近层速度和透明度必须高于远层。AC「远近两层能分开」可在同一雨天画面上判定。
3. **不再是整齐格子。** §4 禁止现行 `x` 每隔 55、`y` 每隔 65；要求横向间距不得全部相等、不得整排齐头落在同一水平线、错位在一局内稳定。AC「格子不像贴图」可对一张雨天静帧判定。
4. **不挡顶栏字，也不挡底栏。** §5 写顶栏高 `54`、底栏 `BOTTOM_HUD_HEIGHT` `96`，与 `main.gd` 常量一致。现行 `_draw_hud()` 先画顶栏底再写第一行、第二行战报，再画底栏底再写背篓、米缸、键位。§1.3 保持先雨后 HUD。AC 要求顶栏两行和底栏各行都能读完。
5. **三张地图同一套雨。** §6 点名 `map_farm_home.tscn`、`map_market.tscn`、`map_mountain.tscn`。现行雨画在 `Main` 下的 `HudLayer` / `ScreenOverlay`，不跟地图镜头走，三张图共用这一层。AC 要求同一雨天依次走三张图。
6. **不改下雨概率、自动浇水、雨天播种即湿。不加雨声。** §7 写明不改 `weather.rain_from_day`、`weather.rain_chance`、第 1 天必晴、雨天未熟田自动湿、雨天新播即湿，并保持 Cut 雨声。与 `calendar-weather.md` Core Rules #2、Visual/Audio「首版 Cut 雨声」、`farm_world.gd` `_roll_day_conditions()` 与 `plant_at()` 一致。
7. **验收标准能实机判定。** 十条 AC 都指定 1280×720 实机画面，不靠读代码。雨天可用临时调高 `rain_chance` 后过夜得到，验收完改回。接回条在底栏遮挡下仍能看「下沿一带」再从上方出现，但循环能否铺满全屏，要等阻塞项收口后才能稳定判定。

GDD 现状仍是「雨天画斜雨丝、不遮住顶栏文字」，尚未写下落与远近两层。本文 GDD Update Required 为 Yes，并写明本步不改 GDD 正文。这与 Tweak 范围一致，不作为本次失败理由。

### Required Before Implementation
1. [BLOCKING] §2.3 / §5.3：接回条件写死「下端落到画面下沿（窗口底边，`y = viewport` 高度，现行 720）」，同时又允许实现把雨丝裁在顶栏下沿与底栏上沿之间。底栏高 96，裁切后可玩下沿是 `y = 624`，雨丝到不了 720。实现若走裁切，按正文接回条件不会触发。须写死一种接回高度，或写明裁切时改在底栏上沿接回，并让 AC「落到下沿后从上面接回」跟同一条高度走。
2. [BLOCKING] §2.1–§2.4 / §4.4：斜向是持续向左下，竖直分量近层 `180` 像素/秒时，水平分量约 `67.5` 像素/秒。一根从画面右侧出发的雨丝大约 19 秒就会走出左缘。§2.4 只禁止从侧面接回，没有写同一根雨丝横向走出画面后如何回到可玩宽度。只做纵向接回时，雨幕会从右侧空掉，§4.4「铺满可玩画面」无法在一局里保持。须写清横向出界后的接回规则，且仍不得改成从侧面飞进来的雨。

### Recommended Revisions
1. [RECOMMENDED] 文首基线仍写 HEAD `a4f210a`，当前分支 HEAD 已是规格提交 `ed43e75`。代码对照基线仍是合入前的 `a4f210a`，宜把「规格所在提交」和「对照代码提交」分开写。
2. [RECOMMENDED] §4.4 要求不要密到糊住地块肥力数字和作物，§5.4 要求 `hint_text`、短消息、开局行动句、肥力数字仍可读；AC 只核顶栏和底栏。宜补一条雨天静帧：肥力数字和作物仍能认。
3. [RECOMMENDED] §4.3 禁止每帧重随机导致闪成噪点，AC 没有对应条。宜补「盯住约 1 秒，雨丝连续推进，不整屏闪成噪点」。
4. [RECOMMENDED] 雨丝条数没有给出可调范围，只写「铺满可玩画面、又能看出远近两层」。实现可以猜一个数量；宜给远近两层各自的大约条数或疏密上限。
5. [RECOMMENDED] AC「落到下沿后从上面接回」要求盯住同一根雨丝。近层较快、底栏又盖住下沿时，同一根不容易认。宜改成：看到雨丝进入底栏上沿一带后，能在画面上方看到同层、同斜向的雨丝继续下落。

### Specialist Disagreements
solo 模式，未召专项代理。

### Scope Signal
Rough scope signal: S（producer should verify before sprint planning）

### Verdict: NEEDS REVISION（需要修改）

Findings:
- [BLOCKING] §2.3 / §5.3: 接回写死窗口底边 `y = 720`，又允许裁切到底栏上沿 `y = 624`，两条不能同时按字面执行。
- [BLOCKING] §2 / §4.4: 斜向持续向左下，未写横向出界后如何接回，雨幕会从右侧空掉。
- [RECOMMENDED] 文首基线: 仍写 `a4f210a`，当前 HEAD 已是 `ed43e75`。
- [RECOMMENDED] §4.4 / §5.4 / AC: 肥力数字、作物、底栏上方提示字的可读性没有对应验收条。
- [RECOMMENDED] §4.3 / AC: 禁止闪成噪点，没有对应验收条。
- [RECOMMENDED] §4.4: 雨丝条数未给出大约范围。
- [RECOMMENDED] AC 接回: 底栏遮住下沿时，盯住同一根雨丝不好判定。
Reviewed-Content-Hash: design/quick-specs/rain-anim-2026-12-19.md 913a82c708bb1c2733416e871a498ea8d35e3d9b
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/hud-feedback.md 79b8511ba059141a362e90ab608129a9cf1a96f3
Reviewed-Content-Hash: design/gdd/calendar-weather.md 591a43aae0fcf94d1608b325e5145e2099a28688
Reviewed-Content-Hash: design/game-brief.md 95fbab021634367bc469ee2ecd70464dc333cc82
Reviewed-Content-Hash: design/gdd/world-map.md 96e8e9a927d9e8d67c06c2237edc51ae60f1a9ba
Reviewed-Content-Hash: design/gdd/farming-soil.md e8f39f8df865c8cf1aea0cc6fc7d63a822e28147
Reviewed-Content-Hash: src/main/main.gd fcaf3f80fd93aed0e13d752ba6f187dbb8e4a8fe
Reviewed-Content-Hash: src/main/screen_overlay.gd 597133b1ef37c4b8c0a5a1f7eead508b1c063a1b
Reviewed-Content-Hash: data/config.json 4c2fc4a90e333362147c959dae82a5f9634597ee
