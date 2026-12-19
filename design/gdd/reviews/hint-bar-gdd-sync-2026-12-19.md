# 引导条可读性 GDD 同步记录

- 日期：2026-12-19
- 分支：`dev/1.0.0`
- 规格：`design/quick-specs/hint-bar-2026-12-19.md`
- 审核记录：`design/gdd/reviews/hint-bar-2026-12-19-review-log.md`
- 审核结论：通过，没有阻塞项。5 条非阻塞建议已写入文档，未改成新的玩法规则。
- 规格状态：已通过
- 代码：未改。实现要等这次同步再审过。

## Change Summary: hud-feedback.md
Date of revision: 2026-12-19

Changed sections:
- Detailed Design / Core Rules #5：补上开局行动句、`hint_text`、短消息共用深色底板、1 px 暖金边；`hint_text` 改浅暖白；三张地图同一套底板；禁挡与对比取样。并写入主人原话「这段提示词的UI也改清晰点，带蒙层比较好。」近田播种提示例如「按 E 播种 白菜 (3文, -1体力, 3天熟 | 肥力3)」全文不改，`hint_text` 必须带蒙层，不能再让绿字贴在草地上。
- Edge Cases：`hint_text` 与短消息同时出现时两块底板分槽。
- Visual/Audio Requirements：去掉「提示绿」，改成浅暖白 / 黄字加底板。
- UI Requirements：实现时按 Core Rules #5 画底板。
- Cross-References：补 `hint-bar-2026-12-19.md`。
- Acceptance Criteria：补开局行动句底板、近田播种提示可读且带蒙层、短消息底板、菜市场与堆山、雨天静帧、Spawn 按 T 不过夜。

Unchanged sections:
- Summary、Overview、Formulas、Dependencies、Tuning Knobs、Game Feel、Open Questions
- Core Rules #1–#4、#6–#9 的玩法与开局句子、时机、半径、Spawn 规则

Key changes affecting architecture:
- 只改 HUD 怎么画引导条，不改 `hint_text` 与 `E` 的优先级，不改输入模式，不改价格公式。

Downstream GDDs to re-check:
- `design/registry/entities.yaml` 没有 `source: design/gdd/hud-feedback.md` 的条目。本次 diff 也没有改注册表数值。无下游 GDD 因本系统自有数值而需重核。

## 同步进的文档

- `design/gdd/hud-feedback.md`
- `design/art/opening-guidance-visual-2026-12-19.md`（开局引导视觉；位置和禁挡未改）
- `design/art/plot-feel-visual-2026-12-19.md`（去掉「绿字 / 黄字可以叠在草地上」）
- `design/art/play-features-visual-2026-12-19.md`（同上，并改切图清提示时黄字须在底板上）

未改：`feat/ux-feel`、turbot、`/Applications/Godot.app`、玩法代码、音频文件、已收口故事正文。

## 审核建议写入情况

1. 两块底板分槽：写入 Core Rules #5 与 Edge Cases。一块停在田块外侧，另一块错开。
2. 对比取样：写入 Core Rules #5。在 1280×720 截图上取字心和底板像素。
3. Spawn 按 T 不过夜：写入 Acceptance Criteria。
4. 雨天静帧：写入 Core Rules #5 与 Acceptance Criteria。
5. 菜市场长句：写入 Core Rules #5 与 Acceptance Criteria。单行画完、右缘不裁切；画不下只许加宽底板。

## propagate-design-change

`workflow: minimal`（`system_overrides: none`）。

No ADR check at minimal workflow — design change recorded; no architecture impact analysis.

`TD-CHANGE-IMPACT skipped — Solo mode`

已收口故事保持原文，未回头改故事正文。

Verdict: COMPLETE — change impact recorded at minimal workflow; no ADR check.

## 补记：主人点名近田提示要带蒙层

GDD 再次改动后仍按 `workflow: minimal` 记录，不假装查过 ADR。

No ADR check at minimal workflow — design change recorded; no architecture impact analysis.

本次只补文档：主人原话和近田播种提示写入 `hud-feedback.md` 与开局引导视觉。未改这句全文，未改代码。
