# Review Log: ux-feel GDD 同步（55920f0）

## Review — 2026-12-19 — Verdict: APPROVED
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 0 | Recommended: 4
Summary: 独立复审提交 `55920f0` 把已通过三项规格同步进 GDD 与点名旧规格后的正文。对照源是 `design/quick-specs/ux-feel-2026-12-19.md`（审核状态已通过，规格提交 `0b1d0df`，复审 `6ea63b5`）。没体力五种动作已写入 `hud-feedback.md`、`stamina-day-cycle.md`、`food-processing.md`：按键前可见，句子含动作名、所需点数、今日剩余点数和「回家按 T 过夜。」，颜色为现行黄字拒绝色；腌菜主位置在院内面板内提示位。体力上限 `12` 与五项消耗未改。北上直达堆山已写入 `world-map.md`：只切一次、落地必须是堆山、禁止中间再进家园、回程仍走原出口；互动半径、Spawn、菜市场东西口未改。R 先确认已写入 `hud-feedback.md`、`stamina-day-cycle.md`、`movement-interaction.md`、`homestead-progression.md`：第一次按 R 只开确认，Enter 才重开，Esc 取消；弹窗打开期间冻结，含 Q、D、A、X、Backspace、滚轮；切图中、失败面板、胜利面板同样先确认。opening-guidance、rain-anim、market-hold 以及失败/胜利面板里立刻按 R 重开的句子已改成先确认；雨丝画法和市场长按调份数未改。`rice-jar-wellbeing.md`、`calendar-weather.md`、`basket-inventory.md`、`market-pricing.md` 仍把按 R 写成重开；独立判断为重开结果或失败后仍可重开，输入以已写死先确认的 `movement-interaction.md` 为准，记为建议，不单独作为失败理由。未改代码。workflow 为 minimal，缺 8 节 GDD 章节不作为失败理由。本次不改 GDD、规格正文、代码和音效文档。
Prior verdict resolved: First review

### Completeness
workflow 为 `minimal`。本轮复审对象是同步后的 GDD 与点名规格，不是新写一份 8 节 GDD。任务约定缺 8 节不作为失败理由。本 checkout 没有 `.claude/`，`/design-review` 技能正文按 `/Users/lespark/项目/Duishancun/.claude/skills/design-review/SKILL.md` 读取。未改主目录。

被审 HEAD 为 `55920f0`，分支 `feat/ux-feel`，复审开始时工作区干净。`55920f0` 改动文件仅：
- design/gdd/food-processing.md
- design/gdd/homestead-progression.md
- design/gdd/hud-feedback.md
- design/gdd/movement-interaction.md
- design/gdd/stamina-day-cycle.md
- design/gdd/world-map.md
- design/quick-specs/market-hold-qty-2026-12-19.md
- design/quick-specs/opening-guidance-2026-12-19.md
- design/quick-specs/rain-anim-2026-12-19.md
- design/quick-specs/ux-feel-2026-12-19.md（审核状态与同步说明；三项规则正文未改）

`git diff 6ea63b5 55920f0 -- src data` 无输出。代码与 `data/config.json` 未改。

### Dependency Graph
点名对照文件均存在：
- ✓ design/quick-specs/ux-feel-2026-12-19.md
- ✓ design/gdd/hud-feedback.md
- ✓ design/gdd/stamina-day-cycle.md
- ✓ design/gdd/food-processing.md
- ✓ design/gdd/world-map.md
- ✓ design/gdd/movement-interaction.md
- ✓ design/gdd/homestead-progression.md
- ✓ design/quick-specs/opening-guidance-2026-12-19.md
- ✓ design/quick-specs/rain-anim-2026-12-19.md
- ✓ design/quick-specs/market-hold-qty-2026-12-19.md
- ✓ design/gdd/rice-jar-wellbeing.md
- ✓ design/gdd/calendar-weather.md
- ✓ design/gdd/basket-inventory.md
- ✓ design/gdd/market-pricing.md
- ✓ design/game-brief.md
- ✓ data/config.json

### Registry Values
检索了 registry 的 `name` 及体力、加工相关数值。同步后的 GDD 仍写体力上限 `12`，播种 `1`、浇一块地 `1`、挑井水 `2`、采山货 `3`、腌菜 `2`。与 `data/config.json` 的 `stamina_max: 12`、`action_costs` 以及 registry「加工体力」`2` 一致。未改写作物价、地力或房屋花费。

### 对照结论（任务指定项）
1. **没体力提示。** `hud-feedback.md` Core Rules 第 5 条写：体力不够时按键前必须看见拒绝原因；句子含动作名、所需体力、今日剩余体力，并保留「回家按 T 过夜。」；颜色定为拒绝色，与现行按键后黄字拒绝句同一色（`Color.YELLOW`）。覆盖播种、浇一块地、挑井水浇全田、上堆山采山货。第 6 条写腌菜：院内面板已打开且选中可加工作物时，面板框内、底栏键位行之上的提示位必须在按 `P` 之前写出；底栏「P腌菜」不能成为唯一信息。`stamina-day-cycle.md` Core Rules 第 2 条写拒绝提示要提前显示，覆盖播种、浇一块地、挑井水浇全田、上堆山砍柴挖笋、加工腌菜，并写明体力上限 `12` 与各动作消耗不改。`food-processing.md` Core Rules 第 2 条、Edge Cases 与 AC 写腌菜按 `P` 前在面板内提示位可读，句子含所需点数、今日剩余点数和「回家按 T 过夜。」；加工体力仍是 `2`。现行代码拒绝短消息仍是 `Color.YELLOW`，`_short_of_stamina` 动作名仍是「播种」「浇一块地」「挑井水浇全田」「上堆山砍柴挖笋」「加工腌菜」。五种动作在对应 GDD 里都能在按键前读到原因。
2. **北上直达堆山。** `world-map.md` Core Rules 第 4 条补写：从家园北口去堆山只允许这一次切图，落地必须是堆山；禁止中间再进入 `map_farm_home.tscn`，也禁止落到家园 `Spawn` 或其他家园 Marker；落地 `(248, 368)`；回程仍走堆山 `ExitToFarm`，落回家园 `(248, 32)`。并写本次实机未复现中间家园转场，不等于可以把中间转场写成允许。Portal 表、菜市场东西口、触发半径 `18`、冷却 `0.35 s`、`Spawn` 未改。新增 AC 可按稳定画面、切图次数和落点判定。
3. **R 先确认。** `movement-interaction.md` Core Rules 第 5 条写死：任意时刻含 `GAME_OVER`、`ending_shown` 与切图中，按 `R` 先开确认；`Enter` 确认，`Esc` 取消；弹窗打开期间除这两键外其余玩法键和滚轮都不生效，至少包括 `Q`、`D`、`A`、`X`、`Backspace`、滚轮。States 表新增 `CONFIRM_RESTART`。`hud-feedback.md` 失败/胜利面板、Core Rules 第 8 条、`CONFIRM_RESTART` 画法同样先确认。`stamina-day-cycle.md` `GAME_OVER` 与按 `R` 的 Edge Case 改为先确认，`Enter` 才把体力回到 `12`、天数回到 `1`。`homestead-progression.md` Core Rules 第 3–5 条、States 表 `ENDED`/`FAILED`、失败/结局 AC 改为先确认再重开。
4. **点名旧规格与失败/胜利面板。** `opening-guidance-2026-12-19.md` 把「刚按 R」「按 R 重开」改成确认重开后才算生效；S7–S9 与 AC-10 同步。`rain-anim-2026-12-19.md` 只改第 1 天无雨丝那一句为确认重开后；斜向、下落、接回、远近两层未改。`market-hold-qty-2026-12-19.md` 只改 `R` 为先确认、确认后的重开仍可用；`0.40` / `0.08` 长按调份数未改。`hud-feedback.md` 失败/胜利面板不再写「只提示按 R」。
5. **未点名 GDD 里仍写按 R 重开。** 独立判断如下，不照抄同步回报。
   - `rice-jar-wellbeing.md` 第 48 行「仅可按 `R` 重开」、States 表「按 `R` 重开 → `FED_NORMAL`」、AC「支持按 `R` 重开」：写的是失败后仍能重开，以及重开后安居回到 65。没有写「立刻」「立即」或「按下即清档」。输入路由以 `movement-interaction.md` 为准，该文件已写死先确认。记为建议，不单独作为失败理由。
   - `calendar-weather.md`「按 `R` 重开新局」及 AC「新开局或按 `R` 重开」：写的是重开后的天数与晴雨初始化结果。记为建议。
   - `basket-inventory.md`「按 `R` 重开新局时」清空背篓：写的是重开结果。记为建议。
   - `market-pricing.md`「按 R 重开后全部回到 1000」：写的是重开后的价格结果。记为建议。
6. **代码与范围。** 本轮同步未改 `src/`、`data/`。未改主目录 `/Users/lespark/项目/Duishancun`。未改音效文档。未动 turbot。

### Required Before Implementation
none

### Recommended Revisions
1. [RECOMMENDED] `design/gdd/rice-jar-wellbeing.md` Core Rules 失败判定、States 表 `STARVED_GAME_OVER`、失败 AC：仍写「按 `R` 重开」。宜改成 `R` 先确认、`Enter` 才重开，避免只读米缸 GDD 的人把失败离开条件写成按下 R 立刻清档。当前不阻塞，因为 `movement-interaction.md` 已写死先确认。
2. [RECOMMENDED] `design/gdd/calendar-weather.md`、`design/gdd/basket-inventory.md`、`design/gdd/market-pricing.md`：仍写「按 `R` 重开」表示重开结果。宜改成「确认重开后」，与已同步的体力、HUD、家园口径对齐。
3. [RECOMMENDED] `design/gdd/hud-feedback.md` 腌菜没体力 AC：只要求面板内提示位能读到「加工腌菜」的没体力原因。Core Rules 第 6 条和 `food-processing.md` AC 还要求所需点数、今日剩余点数和「回家按 T 过夜。」HUD 这条 AC 宜补齐，避免缺数字也能勾过。
4. [RECOMMENDED] `design/gdd/stamina-day-cycle.md` 按键前可见 AC 只覆盖采山货。Core Rules 已覆盖五种动作。宜再补播种、浇一块地、挑井水、腌菜的按键前 AC，或明确指向 `hud-feedback.md` 对应验收。

### Specialist Disagreements
solo 模式，未召专项代理。

### Scope Signal
Rough scope signal: M（producer should verify before sprint planning）

### Verdict: APPROVED（通过）

Findings:
- none
- [RECOMMENDED] rice-jar-wellbeing.md: 失败离开条件仍写按 R 重开，宜改成先确认。
- [RECOMMENDED] calendar-weather.md / basket-inventory.md / market-pricing.md: 仍用按 R 重开表示重开结果。
- [RECOMMENDED] hud-feedback.md 腌菜 AC: 未复述点数和「回家按 T 过夜。」
- [RECOMMENDED] stamina-day-cycle.md: 按键前可见 AC 只覆盖采山货。
- [NOTE] 音效对向: 确认后的重开结果仍是现行重开。第一次按 R 只开确认。本次不改音效文档。
Reviewed-Content-Hash: design/quick-specs/ux-feel-2026-12-19.md 8f8f38fc9cc75de32376302dcea99e47ffb266f9
Reviewed-Content-Hash: design/gdd/hud-feedback.md 7e58bee17ea5831fdaf239bb7b0ac45f6fd5e870
Reviewed-Content-Hash: design/gdd/stamina-day-cycle.md 9a769076e2e4dc865eac42bdd5644a8b9c6f5aa0
Reviewed-Content-Hash: design/gdd/food-processing.md 58510210f4b20f1dece856319a1b1970f7b34504
Reviewed-Content-Hash: design/gdd/world-map.md 45fca508647d80b3c5aa07b1716f3a00576c9c3d
Reviewed-Content-Hash: design/gdd/movement-interaction.md d90f99c11b5d123759e8a743069841f86dbb2a59
Reviewed-Content-Hash: design/gdd/homestead-progression.md a0ba7160541e58cbb9e5d7c69201911dc70ee2f3
Reviewed-Content-Hash: design/quick-specs/opening-guidance-2026-12-19.md 98b2b4a53721ed83e4ad13c358625c92ce7e6903
Reviewed-Content-Hash: design/quick-specs/rain-anim-2026-12-19.md 7185b4dd14f77e536252ba540424219dca792dc6
Reviewed-Content-Hash: design/quick-specs/market-hold-qty-2026-12-19.md c0a2fa3ca70a64867973e87c3a620a15e12e9a5b
Reviewed-Content-Hash: design/gdd/rice-jar-wellbeing.md 666d3248355acd70bf922cf5977a23df33af667e
Reviewed-Content-Hash: design/gdd/calendar-weather.md 3cdd3d0126e58e8d3516f01d3d019cd14e552367
Reviewed-Content-Hash: design/gdd/basket-inventory.md 730c0804ff96255baea8d4de79390203da8c6e3d
Reviewed-Content-Hash: design/gdd/market-pricing.md 008d051eda9ae81596923a2e2a73053e13ee09a7
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: /Users/lespark/项目/Duishancun/.claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/game-brief.md 95fbab021634367bc469ee2ecd70464dc333cc82
Reviewed-Content-Hash: data/config.json 4c2fc4a90e333362147c959dae82a5f9634597ee
