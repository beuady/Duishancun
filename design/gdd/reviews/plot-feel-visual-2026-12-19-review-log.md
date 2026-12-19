# Review Log: plot-feel-visual-2026-12-19.md

## Review — 2026-12-19 — Verdict: NEEDS REVISION
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 3 | Recommended: 5
Summary: 视觉规格按推荐方向 A 给 15 块田补浅垄、残茬、裂纹、草芽和收获次日淡茬，并写了 1280×720 尺寸底线、南排不探出、左下数字禁画区、蓝点仍在左上、Spawn 不加黄框。不改肥力、产量、休耕隔夜、半径 32，也不做院子摆设。方向 A、残茬色、草芽色、浅垄疏密、当天再种是否留淡茬、肥力 3 空夜草芽强度仍待主人确认，不据此判失败。阻塞在三处：刚收完被写成必须认出作物种类，玩法规格与已同步 GDD 只要求看出刚收过；肥力 2 与 1 被写成不看数字也要分开，玩法与 `farming-soil.md` 写精确档仍读数字；休耕后再种到可收时，右上草芽与上沿右角明黄标未写错开。workflow 为 minimal，缺 8 节 GDD 章节不作为失败理由。
Prior verdict resolved: First review

### Completeness
workflow 为 `minimal`，本文件是视觉规格，不要求 8 节 GDD。`gdd-structure-check.sh` 报 8 节均 ABSENT，按任务约定视为预期，不据此判失败。本文自有 §0–§6，含各态样子、禁挡、1280×720 验收与待确认。

### Dependency Graph
本文无 GDD 式 Dependencies 节。点名对照文件均存在：
- ✓ design/quick-specs/plot-feel-2026-12-19.md（先写于 `bc45e5f`，正文改于 `8ba4f7c`）
- ✓ design/art/play-features-visual-2026-12-19.md
- ✓ design/gdd/farming-soil.md
- ✓ design/gdd/hud-feedback.md
- ✓ design/game-brief.md
- ✓ production/qa/evidence/play-features-full/11-harvested.png（1280×720）
- ✓ production/qa/evidence/story-005-soil/02-monocrop-drop-to-2.png、03-fertility-1-rest-warning.png、04-rotation-and-fallow-recovery.png

### Registry Values
检索了 registry 全部 `name` 及地力、产量键。本文写肥力 1–3、开局 3、产量 3→2 份且 2 或 1→1 份，与 `entities.yaml` 地力上限 `3`、下限 `1`、肥力3产量 `2`、肥力2/1产量 `1` 一致。残茬用 `last_crop` 的 `crops[].color`，与现行 11 种作物色配置同向。未改玩法数值。

### 对照结论（任务指定项）
- 两份规格：本文文首写地上要能读出什么以玩法规格为准，但 §1.5 末句、§2 表、AC-P4、§6 已确认项要求刚收完能看出是哪一种；玩法 §1.5 / AC-5 写不要求认出全部 11 种。§1.6、§2、AC-P7、AC-P12 要求肥力 2 与 1 不读数字也能分开；玩法 §1.6 / AC-8 写精确档仍读数字。当天再种，本文 §1.2 与玩法 §1.5 都写不强制留残茬，是否留 1 根淡茬仍待确认。收获次日「还没歇成」，本文 §1.8 用 3 根淡茬、无乱土、无草芽，与玩法 §1.7 / AC-7 同向。
- 玩法数值、互动半径、Spawn 规则：文首、§3.4、§3.5 写明不改。与现行规则一致。
- 院子摆设 / 完整教程 / NPC 对话：§3.5、AC-P19 不做院子装饰和地牌。未写教程或对话。
- 南排、肥力数字、浇水蓝点、可收标记：§3.2 规定各态停在 14×14 内，只有可收株可上探 2 世界 px，禁止向下探出；南排底边 `y = 621`、底栏上沿 `y = 624`，与现行截图口径一致。§3.3 把左下 4×4 列为数字禁画区，残茬停在 `y ≤ 10`。蓝点仍在左上。可收仍保留上沿明黄标。风险在休耕后再种到可收：§1.4 / §1.7 把草芽收到右上角 2×2，§1.4 同时保留上沿两角明黄标，未写二者错开。按本文坐标，右上草芽可能盖住右角可收标。
- 验收能否对着 1280×720 截图判定：AC-P1 至 AC-P21 大多可对指定状态截图判定。AC-P4「能看出刚收的是哪一种」在浅色作物上不好判：白菜 `#ccf0b8`、萝卜 `#f2e6e6`、大蒜 `#f5f0d1` 压暗后仍接近浅土。AC-P12 要求 3、2、1 并排，§4 机位清单没有一张同时摆出三档的拍法。旧图 `11-harvested.png`、`story-005-soil/02`、`03` 只能证明现在收完像空土、地累主要靠数字，不能当通过证据。
- 8ba4f7c 已同步文档：`farming-soil.md` 新验收写「不读地角数字也能看出这块比肥力 3 的地累；精确档仍读数字」；`hud-feedback.md` 写数字仍须完整可见，地上样子按本文；brief 与 play-features 只要求刚收完、地累、歇过能从田上看到。这些对向文档跟玩法规格同向，跟本文多出来的「必须认出种类」「不看数字分开 2 与 1」不一致。

### Required Before Implementation
1. [BLOCKING] §1.5 / §2 / AC-P4 / §6：刚收完必须「能看出刚收的是哪一种」，§6 还把它写成已确认，并在待确认残茬色一条里写「玩法规格要求能看出刚收的是哪一种」。玩法规格 §1.5 / AC-5 写不要求靠残茬认出全部 11 种，种类可由黄字确认；`farming-soil.md` 新验收也只要求看出今天刚收过。本文文首又声明读法以玩法规格为准。实现前须改成与最终拍板后的玩法读法同一条。审核不代选要不要认出种类。
2. [BLOCKING] §1.6 / §2 / AC-P7 / AC-P12：肥力 2 与肥力 1 不读数字也能分开，三档不读数字也能按累的程度排出来。玩法规格 §1.6 / AC-8 与 `farming-soil.md` 验收写：不读数字要能看出比肥力 3 累，精确是 2 还是 1 仍读数字，`1休` 仍在。`hud-feedback.md` 仍写数字是必须的。实现前须改成与最终拍板后的玩法读法同一条。审核不代选精确档是否必须不看数字也能分开。
3. [BLOCKING] §1.4 / §1.7 / AC-P8：休耕后再种，草芽收成右上角 1 簇 2×2，直到收获；可收时上沿两角仍保留明黄标。两笔记号都落在土块右上，未写错开或叠放次序。玩法规格要求作物阶段与地力日子叠在同一块地上时两层都要读得出来。实现前须写明可收右角标与休耕草芽如何同时可见，且都不进数字禁画区、不挡南排。

### Recommended Revisions
1. [RECOMMENDED] §6 待确认「残茬用作物压暗色还是统一枯秆色」所依据的玩法句子写错了。玩法并不要求认出种类。改阻塞项 1 时应一并改正这句，避免主人按错误前提拍板。
2. [RECOMMENDED] AC-P4 若最终仍要求靠残茬色认种类，须补浅色作物在肥力 1 浅土上的可辨规则。现行跑图视觉规格已写萝卜、大蒜、白菜要靠描边才能从浅土里跳出来；2 世界 px 残茬没有同等描边条款。
3. [RECOMMENDED] §4 机位补一张肥力 3、2、1 空地或刚收完地并排的截图，否则 AC-P12 无法按「并排」判定。
4. [RECOMMENDED] 玩法 §1.2 要求刚种时仍能读出「昨天刚收过」。本文 §1.2 只写当天再种可选 1 根淡茬，没有收获次日再播种的样子。等玩法把这一条写死后再补画法。
5. [RECOMMENDED] AC-P1 要求开局空地必须有 3 条浅垄。浅垄疏密仍待主人确认；若主人改疏密，AC-P1 的「3 条」要跟着改，避免验收锁死未拍板的数值。

### 待主人拍板（审核不代选，不据此判失败）
- 是否采用推荐方向 A（§0、§6）。
- 残茬用「作物压暗色」还是统一枯秆色（§6）。
- 休耕草芽用草绿 `#6aa84a`，还是改成更接近田埂的颜色（§6）。
- 空地浅垄的疏密（§6）。
- 当天收完又立刻种下去时，是否留右下角那 1 根淡茬（§6）。
- 肥力本来就是 3、只是空夜记下 `rested` 时，3 簇草芽的强度是否要再加大（§6）。
- 与玩法规格打架、须主人选定后再改本文的两条：刚收完要不要认出作物种类；肥力 2 与 1 要不看数字也能分开，还是精确档仍读数字。

### Specialist Disagreements
solo 模式，未召专项代理。

### Scope Signal
Rough scope signal: M（producer should verify before sprint planning）

### Verdict: NEEDS REVISION（需要修改）

Findings:
- [BLOCKING] §1.5 / AC-P4 / §6: 刚收完必须认出作物种类，与玩法规格及已同步 GDD 冲突。
- [BLOCKING] §1.6 / AC-P7 / AC-P12: 肥力 2 与 1 不看数字也要分开，与玩法规格及 `farming-soil.md` 冲突。
- [BLOCKING] §1.4 / §1.7: 休耕后再种到可收时，右上草芽与上沿右角明黄标未写错开。
- [RECOMMENDED] §6: 残茬色待确认条误写玩法要求认出种类。
- [RECOMMENDED] AC-P4: 浅色作物残茬在浅土上可能认不出种类。
- [RECOMMENDED] §4: AC-P12 缺三档并排机位。
- [RECOMMENDED] §1.2: 未画「昨天刚收过、今天才种下」。
- [RECOMMENDED] AC-P1: 把尚未拍板的 3 条浅垄写成验收硬条件。
- [OWNER] §0 / §6: 方向 A、残茬色、草芽色、浅垄疏密、当天再种是否留淡茬、肥力 3 草芽强度，以及与玩法打架的两条读法，待主人拍板。
Reviewed-Content-Hash: design/art/plot-feel-visual-2026-12-19.md 0607acd975d31f78006d2969fab132c7a0bb0d2b
Reviewed-Content-Hash: design/quick-specs/plot-feel-2026-12-19.md 588dec4002153ddf65b22790a2a6771d5da0c177
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/farming-soil.md e8f39f8df865c8cf1aea0cc6fc7d63a822e28147
Reviewed-Content-Hash: design/gdd/hud-feedback.md d275079eb68a2499c28ddcca74b99ea69da7ffd2
Reviewed-Content-Hash: design/gdd/movement-interaction.md 71269f0dcead3324927876d67f4a85ceae81d1a7
Reviewed-Content-Hash: design/game-brief.md ab1e8ef850fc70dbf5c8578f7e5a99bfd4b96bde
Reviewed-Content-Hash: design/quick-specs/play-features-2026-12-19.md b38295aebd1d35366c84edaaf3ea25fbabe41c22
Reviewed-Content-Hash: design/art/play-features-visual-2026-12-19.md da67a6280c965d4bb7f732d605a21bfbfc837867
Reviewed-Content-Hash: design/narrative/world-rules.md b57fb4429c4cb7b297a4021f8ff0a49fc2fb2ebc
Reviewed-Content-Hash: design/narrative/narrative-brief.md 94780edceb8fab03172f0fe46738e4878f6791ff
Reviewed-Content-Hash: data/config.json 4c2fc4a90e333362147c959dae82a5f9634597ee
Reviewed-Content-Hash: production/qa/evidence/play-features-full/11-harvested.png 2902a3fd8662a47dd163c84aad3411467d59dab3
Reviewed-Content-Hash: production/qa/evidence/play-features-full/01-spawn-empty.png 28d68ec453de643ff23e44b960d788059e5f0b00
Reviewed-Content-Hash: production/qa/evidence/story-005-soil/02-monocrop-drop-to-2.png fa775a40e55dedfc5c177b5fd5da916d49b2a671
Reviewed-Content-Hash: production/qa/evidence/story-005-soil/03-fertility-1-rest-warning.png 98b7d1cf02d6128daacdd47bddb7f18b4891218e
Reviewed-Content-Hash: production/qa/evidence/story-005-soil/04-rotation-and-fallow-recovery.png 39efee4f7aa8ef606e21e3a6b9c8c4f3814bdcda
Reviewed-Content-Hash: production/qa/evidence/story-005-soil/evidence.md 89ee39ca4eb06280e373223b46db329b815c5735

## Review — 2026-12-19 — Verdict: APPROVED
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 0 | Recommended: 4
Summary: 独立复审提交 `f0d6312` 的视觉规格，不以口头通过「地自己记住」直接给通过。已定口径均已写入正文与验收：方向 A、残茬作物压暗色、草芽草绿 `#6aa84a`、空地浅垄 3 条、当天再种不留淡茬、肥力 3 空夜保持 3 簇草芽。读法已改成与玩法规格 `16cf786` 同一条：刚收完不要求认出全部 11 种，肥力 2 与 1 仍读数字。上一轮阻塞已消除：休耕后再种到可收时，草芽画在 `(10, 2)`–`(11, 3)`，与右角明黄标 `(12, 0)`–`(13, 1)` 错开。workflow 为 minimal，缺 8 节 GDD 章节不作为失败理由。
Prior verdict resolved: Yes

### Completeness
workflow 为 `minimal`，本文件是视觉规格，不要求 8 节 GDD。`gdd-structure-check.sh` 报 8 节均 ABSENT，按任务约定视为预期，不据此判失败。本文自有 §0–§6，含各态样子、禁挡、1280×720 验收与已确认项。

### Dependency Graph
本文无 GDD 式 Dependencies 节。点名对照文件均存在：
- ✓ design/quick-specs/plot-feel-2026-12-19.md（提交 `16cf786`）
- ✓ design/art/play-features-visual-2026-12-19.md
- ✓ design/gdd/farming-soil.md
- ✓ design/gdd/hud-feedback.md
- ✓ design/game-brief.md
- ✓ production/qa/evidence/play-features-full/11-harvested.png（1280×720）
- ✓ production/qa/evidence/story-005-soil/02-monocrop-drop-to-2.png、03-fertility-1-rest-warning.png、04-rotation-and-fallow-recovery.png

### Registry Values
检索了 registry 全部 `name` 及地力、产量键。本文写肥力 1–3、开局 3、产量 3→2 份且 2 或 1→1 份，与 `entities.yaml` 地力上限 `3`、下限 `1`、肥力3产量 `2`、肥力2/1产量 `1` 一致。残茬用 `last_crop` 的 `crops[].color`；白菜 `#ccf0b8`、萝卜 `#f2e6e6`、大蒜 `#f5f0d1` 与 `data/config.json` 一致。未改玩法数值。

### 对照结论（任务指定项）
- 已定口径：§0、§1.1、§1.5、§1.7、AC-P1、AC-P4、AC-P8、§6 写方向 A、残茬作物压暗色、草芽 `#6aa84a`、浅垄 3 条、当天再种不留淡茬、肥力 3 空夜保持 3 簇草芽。§0、§1.5、§1.6、§2、AC-P4、AC-P7、AC-P12 写刚收完只要求看出今天刚收过，精确肥力档仍读数字。§6 待确认为「无」。
- 上一轮阻塞：§1.5、§2、AC-P4 不再要求认出作物种类；浅色作物描边只为让茬从浅土里跳出来。§1.6、AC-P7、AC-P12 不再要求不看数字分开 2 与 1。§1.4、§1.7、AC-P8 写明可收时草芽与右角明黄标错开，都不进左下数字禁画区，都不挡南排。
- 两份规格：读法以玩法规格为准。玩法 `16cf786` 的硬规则、§1.2、AC-2 与本文 §1.2、§1.8、AC-P2 同向：还没歇成后再种不必继续留收获残茬或淡茬；当天再种不留淡茬；地累和休耕记号若还在仍留。
- 玩法数值、互动半径、Spawn 规则：文首、§3.4、§3.5 写明不改。与现行规则一致。
- 院子摆设 / 完整教程 / NPC 对话：§3.5、AC-P19 不做院子装饰和地牌。未写教程或对话。
- 南排、肥力数字、浇水蓝点、可收标记：§3.2 规定各态停在 14×14 内，只有可收株可上探 2 世界 px，禁止向下探出；南排底边 `y = 621`、底栏上沿 `y = 624`。§3.3 把左下 4×4 列为数字禁画区。蓝点仍在左上。可收仍保留上沿两角明黄标。休耕后再种到可收，草芽与右角标按坐标错开。
- 验收能否对着 1280×720 截图判定：AC-P1 至 AC-P21 可对指定状态截图判定。§4 机位 9 补了肥力 3、2、1 并排；机位 12 要求草芽与右角标同时入画；机位 16、17 要求还没歇成后再种、当天再种的截图。旧图只能证明现在收完像空土、地累主要靠数字。
- 8ba4f7c 已同步文档：`farming-soil.md` 写精确档仍读数字；`hud-feedback.md` 写数字仍须完整可见，地上样子按本文；brief 与 play-features 只要求刚收完、地累、歇过能从田上看到。这些对向文档跟本文现行读法同向，不再跟「必须认出种类」「不看数字分开 2 与 1」冲突。对向文档未复述方向 A 的像素画法，画法以本文为准。本次不改对向文档。

### Required Before Implementation
无。上一轮三处阻塞已消除。

### Recommended Revisions
1. [RECOMMENDED] §1.3 生长中叶丛约 10×9，§1.7 把再种后草芽画在 `(10, 2)`–`(11, 3)`。可收已写株型须让出草芽和右角标；生长中未写叶丛让出这 2×2。AC-P8 要求草芽留到收获，实现时须保证生长中草芽仍可见。
2. [RECOMMENDED] AC-P2 写了当天再种不留淡茬，未像玩法 AC-2 那样写「若同时地累或休耕，记号仍在」。正文 §1.2 已写留下。宜把验收补成与正文同一句。
3. [RECOMMENDED] §1.5「残茬本身就要让人感到今晚睡下去地力不会回来」偏软。可判定部分已有 AC-P4、AC-P6、AC-P11。
4. [RECOMMENDED] `design/art/play-features-visual-2026-12-19.md` §1 仍写可收标记可在「四角或顶部」。本文已锁上沿两角，并禁止进入左下数字区。若实现按四角落标，会挡肥力数字。本文不必改；对向文档以后收口。

### Specialist Disagreements
solo 模式，未召专项代理。

### Scope Signal
Rough scope signal: M（producer should verify before sprint planning）

### Verdict: APPROVED（通过）

Findings:
- [RECOMMENDED] §1.3 / §1.7: 生长中未写叶丛让出再种后的草芽 2×2。
- [RECOMMENDED] AC-P2: 当天再种未写地累或休耕记号仍在。
- [RECOMMENDED] §1.5: 「感到今晚不休耕」偏软。
- [RECOMMENDED] 跨文档: 跑图视觉规格 §1 仍写可收标可在四角或顶部。
Reviewed-Content-Hash: design/art/plot-feel-visual-2026-12-19.md e1810fa5dfe5e1dffd7b9a222ec400d0d660bcfd
Reviewed-Content-Hash: design/quick-specs/plot-feel-2026-12-19.md e1627a0b8b39ea58fd811547b3071168ceeee507
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/farming-soil.md e8f39f8df865c8cf1aea0cc6fc7d63a822e28147
Reviewed-Content-Hash: design/gdd/hud-feedback.md d275079eb68a2499c28ddcca74b99ea69da7ffd2
Reviewed-Content-Hash: design/gdd/movement-interaction.md 71269f0dcead3324927876d67f4a85ceae81d1a7
Reviewed-Content-Hash: design/game-brief.md ab1e8ef850fc70dbf5c8578f7e5a99bfd4b96bde
Reviewed-Content-Hash: design/quick-specs/play-features-2026-12-19.md b38295aebd1d35366c84edaaf3ea25fbabe41c22
Reviewed-Content-Hash: design/art/play-features-visual-2026-12-19.md da67a6280c965d4bb7f732d605a21bfbfc837867
Reviewed-Content-Hash: design/narrative/world-rules.md b57fb4429c4cb7b297a4021f8ff0a49fc2fb2ebc
Reviewed-Content-Hash: design/narrative/narrative-brief.md 94780edceb8fab03172f0fe46738e4878f6791ff
Reviewed-Content-Hash: data/config.json 4c2fc4a90e333362147c959dae82a5f9634597ee
Reviewed-Content-Hash: production/qa/evidence/play-features-full/11-harvested.png 2902a3fd8662a47dd163c84aad3411467d59dab3
Reviewed-Content-Hash: production/qa/evidence/play-features-full/01-spawn-empty.png 28d68ec453de643ff23e44b960d788059e5f0b00
Reviewed-Content-Hash: production/qa/evidence/story-005-soil/02-monocrop-drop-to-2.png fa775a40e55dedfc5c177b5fd5da916d49b2a671
Reviewed-Content-Hash: production/qa/evidence/story-005-soil/03-fertility-1-rest-warning.png 98b7d1cf02d6128daacdd47bddb7f18b4891218e
Reviewed-Content-Hash: production/qa/evidence/story-005-soil/04-rotation-and-fallow-recovery.png 39efee4f7aa8ef606e21e3a6b9c8c4f3814bdcda
Reviewed-Content-Hash: production/qa/evidence/story-005-soil/evidence.md 89ee39ca4eb06280e373223b46db329b815c5735
