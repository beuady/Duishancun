# Review Log: plot-feel-2026-12-19.md

## Review — 2026-12-19 — Verdict: NEEDS REVISION
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 2 | Recommended: 5
Summary: 玩法规格按「地自己记住」写 15 块田上必须读出的结果：刚收完、地累、休耕、收获次日还没歇成要留在地上；肥力 1–3、产量 2/1/1、当天收获当晚不休耕、完整空夜才休耕、地块半径不到 32、院内三点 ≤ 18、Spawn 不开面板不播种不过夜，都写明不改。也不做院子摆设、完整教程或 NPC 对话。文首虽写「已通过」，本次仍独立审核，不据此给 APPROVED。阻塞在两处：与视觉规格在「刚收完要不要认出作物种类」「肥力 2 与 1 要不看数字也能分开」上互相打架，§5 第 8 条与 AC-15 又分别指向本文和视觉规格；§1.2 要求刚种时仍能读出「昨天刚收过」，但 §1.5 允许当天再种不留残茬，视觉规格也没有这一档画法。workflow 为 minimal，缺 8 节 GDD 章节不作为失败理由。
Prior verdict resolved: First review

### Completeness
workflow 为 `minimal`，本文件是 quick-spec，不要求 8 节 GDD。`gdd-structure-check.sh` 报 8 节均 ABSENT，按任务约定视为预期，不据此判失败。本文自有 §0–§6，含七态读法、范围、1280×720 验收与待确认。

### Dependency Graph
本文无 GDD 式 Dependencies 节。点名对照文件均存在：
- ✓ design/art/plot-feel-visual-2026-12-19.md（提交 `c5defcc`）
- ✓ design/gdd/farming-soil.md
- ✓ design/gdd/hud-feedback.md
- ✓ design/game-brief.md
- ✓ design/quick-specs/play-features-2026-12-19.md
- ✓ design/art/play-features-visual-2026-12-19.md
- ✓ design/gdd/movement-interaction.md
- ✓ production/qa/evidence/play-features-full/11-harvested.png（1280×720）
- ✓ production/qa/evidence/story-005-soil/

### Registry Values
检索了 registry 全部 `name` 及地力上限/下限、肥力 3/2/1 产量、白菜等键。本文写肥力 1–3、开局 3、产量 3→2 份且 2 或 1→1 份、白菜，与 `entities.yaml` 的地力上限 `3`、下限 `1`、肥力3产量 `2`、肥力2产量 `1`、肥力1产量 `1`，以及 `data/config.json` 的 `soil.yield_by_fertility` 一致。未发现改写注册表数值。

### 对照结论（任务指定项）
- 两份规格：刚收完，本文 §1.5 / AC-5 写不要求靠残茬认出全部 11 种，种类可由黄字确认；视觉 §1.5、§2、AC-P4、§6 写必须能看出刚收的是哪一种。肥力档，本文 §1.6 / AC-8 写不读数字也要看出比肥力 3 累，精确 2 还是 1 仍读数字；视觉 §1.6、§2、AC-P7、AC-P12 写肥力 2 与 1 不读数字也能分开、三档能按累的程度排出来。当天收完又立刻种下去，两份都写不强制留残茬；视觉把是否留右下 1 根淡茬标待确认。收获次日「还没歇成」，本文 §1.7 / AC-7 要求独立可读，视觉 §1.8 / AC-P6 用淡茬、无草芽来画，这一条同向。
- 玩法数值、互动半径、Spawn 规则：§2.3、§3、AC-14 写明不改。与现行规则一致：肥力 1–3、产量、当天收获当晚不休耕、完整空夜才休耕；地块 `< 32`；院内三点 `≤ 18`；Spawn 按 E 不开面板、不播种，按 T 不过夜。
- 院子摆设 / 完整教程 / NPC 对话：§0、§3、AC-14 明确不做。符合 brief Out of scope。
- 南排、肥力数字、浇水蓝点、可收标记：本文 AC 要求南排整格露在底栏上方、数字仍在、蓝点仍在。现行 `11-harvested.png` 南排完整可见，但收完后西田南排与旁边空地几乎一样，只剩黄字「收获了白菜 × 2」。新画法会不会挡住，要看视觉规格；本文不规定像素。
- 验收能否对着 1280×720 截图判定：AC-1 至 AC-13 都指定了状态，可对新截图判定。AC-5 对照失败样例 `11-harvested.png` 成立。AC-15 把画法交给视觉规格，在两份「必须读出什么」未收口前，同一张收获后截图会同时面对两套门槛。
- 8ba4f7c 已同步文档：`farming-soil.md`、`hud-feedback.md`、`game-brief.md`、`play-features-2026-12-19.md` AC-1.4、`play-features-visual-2026-12-19.md` §1 已改成「刚收完不得回到与开局空地无差别的空土」「精确档仍读数字」「收获次日还没歇成要能从田上看到」，与本文同向。它们与视觉规格里多出来的「必须认出种类」「不看数字分开肥力 2 与 1」不一致。冲突根因在两份先补地规格尚未收成同一条硬规则。

### Required Before Implementation
1. [BLOCKING] §1.5 / §1.6 / AC-5 / AC-8 / AC-15 / §5 第 8 条，对照视觉规格 §1.5、§1.6、§2、AC-P4、AC-P7、AC-P12：两份对「必须读出什么」不是同一条。本文写刚收完不要求认出全部 11 种、精确肥力档仍读数字；视觉写刚收完必须看出是哪一种、肥力 2 与 1 不读数字也能分开。文首与 AC-15 又把画法验收交给视觉规格。实现前须把这两条收成同一套硬规则，并写明验收以哪一份的 AC 为准。审核不代选收成哪一档。
2. [BLOCKING] §1.2：写「若这块昨天刚收过……那些日子仍要能从地上读到，不能因为画出嫩芽就消失」。§1.5 同时写当天又种下去不要求刚种地上继续堆残茬。视觉 §1.2 只处理当天再种是否留 1 根淡茬，没有「昨天刚收过、今天才种下」的样子。实现前须写清：昨天收过、经过「还没歇成」再播种时，地上还要不要留收获痕迹；若要留，交给视觉规格补画法。

### Recommended Revisions
1. [RECOMMENDED] 文首基线仍写 HEAD `3916fc8`，当前分支 HEAD 已是 `8ba4f7c`。
2. [RECOMMENDED] 文首「审核状态：已通过」把主人产品口头通过「地自己记住」写成了本规格已通过。本次 `/design-review` 未通过，宜改回待审或写明口头通过不等于规格审核通过。
3. [RECOMMENDED] §1.1 空地判定只排除「刚收完」，没有排除「空着、还没歇成」。§1.7 与 AC-7 已把后者写成独立档，§1.1 宜补上同一排除，避免实现时把收获次日空地画成开局空地。
4. [RECOMMENDED] §1.5「玩家应能从地上感到今晚睡下去地力不会回来」偏软。可判定部分已有 AC-5、AC-7，建议把这句改成截图上能勾的「刚收完 / 还没歇成 / 休耕」三副样子。
5. [RECOMMENDED] §6 把「地自己记住」、还没歇成独立档、当天再种不强制留残茬、肥力 3 空夜必须看出歇过，写成「已确认（2026-12-19 审核）」。视觉规格 §6 仍把方向 A、残茬色、草芽色、浅垄疏密、当天再种是否留淡茬、肥力 3 草芽强度列为待确认。玩法侧已写死的读法可以保留，但不要把视觉审美项写成已经审过。

### 待主人拍板（审核不代选，不据此判失败）
- 是否采用本文推荐的「地自己记住」档（§0）。文首口头通过不等于本次审核通过。
- 刚收完要不要从地上认出作物种类：本文写不要求认出全部 11 种；视觉规格写必须看出是哪一种。
- 肥力 2 与 1：本文写精确档仍读数字，肥力 1 样子可比 2 更重；视觉规格写不看数字也要分开。
- 当天收完又立刻种下去，是否留一点收获痕迹（本文不强制；视觉列为待确认）。
- 视觉侧仍待拍板、本文不代选：方向 A、残茬色、草芽色、浅垄疏密、肥力 3 空夜草芽强度。

### Specialist Disagreements
solo 模式，未召专项代理。

### Scope Signal
Rough scope signal: M（producer should verify before sprint planning）

### Verdict: NEEDS REVISION（需要修改）

Findings:
- [BLOCKING] §1.5 / §1.6 / AC-15: 与视觉规格在「刚收完是否必须认出种类」「肥力 2 与 1 是否不看数字也能分开」上打架，验收以谁为准未收口。
- [BLOCKING] §1.2 / §1.5: 「昨天刚收过」在再种后是否仍须从地上读出，与「当天再种不强制留残茬」未写清。
- [RECOMMENDED] 文首基线: 仍写 `3916fc8`。
- [RECOMMENDED] 文首审核状态: 写成「已通过」，本次独立审核未通过。
- [RECOMMENDED] §1.1: 空地判定未排除「还没歇成」。
- [RECOMMENDED] §1.5: 「感到今晚不休耕」偏软。
- [RECOMMENDED] §6: 把部分项写成已经审核确认，视觉规格仍待确认。
- [OWNER] §0 / §1.5 / §1.6 / 视觉 §6: 「地自己记住」、刚收完是否认种类、肥力 2 与 1 怎么读、当天再种是否留淡茬，以及视觉审美项，待主人拍板。
Reviewed-Content-Hash: design/quick-specs/plot-feel-2026-12-19.md 588dec4002153ddf65b22790a2a6771d5da0c177
Reviewed-Content-Hash: design/art/plot-feel-visual-2026-12-19.md 0607acd975d31f78006d2969fab132c7a0bb0d2b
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
Summary: 独立复审提交 `16cf786` 的玩法规格，不以口头通过「地自己记住」直接给通过。已定口径均已写入正文与验收：方向 A、残茬作物压暗色、草芽草绿、空地浅垄 3 条、当天再种不留淡茬、肥力 3 空夜保持歇过可读、刚收完不要求认出全部 11 种、肥力 2 与 1 仍读数字。上一轮阻塞已消除：与视觉规格 `f0d6312` 读法不再打架；昨天收过、经过「还没歇成」再播种后不必继续留收获残茬，地累和休耕记号仍留。workflow 为 minimal，缺 8 节 GDD 章节不作为失败理由。
Prior verdict resolved: Yes

### Completeness
workflow 为 `minimal`，本文件是 quick-spec，不要求 8 节 GDD。`gdd-structure-check.sh` 报 8 节均 ABSENT，按任务约定视为预期，不据此判失败。本文自有 §0–§6，含七态读法、范围、1280×720 验收与已确认项。

### Dependency Graph
本文无 GDD 式 Dependencies 节。点名对照文件均存在：
- ✓ design/art/plot-feel-visual-2026-12-19.md（提交 `f0d6312`）
- ✓ design/gdd/farming-soil.md
- ✓ design/gdd/hud-feedback.md
- ✓ design/game-brief.md
- ✓ design/quick-specs/play-features-2026-12-19.md
- ✓ design/art/play-features-visual-2026-12-19.md
- ✓ design/gdd/movement-interaction.md
- ✓ production/qa/evidence/play-features-full/11-harvested.png（1280×720）
- ✓ production/qa/evidence/story-005-soil/

### Registry Values
检索了 registry 全部 `name` 及地力上限/下限、肥力 3/2/1 产量、白菜等键。本文写肥力 1–3、开局 3、产量 3→2 份且 2 或 1→1 份、白菜，与 `entities.yaml` 的地力上限 `3`、下限 `1`、肥力3产量 `2`、肥力2产量 `1`、肥力1产量 `1`，以及 `data/config.json` 的 `soil.yield_by_fertility` 一致。未发现改写注册表数值。

### 对照结论（任务指定项）
- 已定口径：§6 写方向 A、残茬作物压暗色、草芽草绿、浅垄 3 条、当天再种不留淡茬、肥力 3 空夜草芽按推荐稿。文首硬规则、§1.5、§1.6、AC-5、AC-8 写刚收完不要求认出全部 11 种，精确肥力 2 还是 1 仍读数字。§6 待确认为「无」。
- 上一轮阻塞：文首、§1.5、§1.6、AC-5、AC-8、AC-15 与视觉 §1.5、§1.6、§2、AC-P4、AC-P7、AC-P12 已收成同一条读法。§1.2、硬规则 3、AC-2 写清还没歇成后再种不必继续留收获残茬或淡茬，地累和休耕记号仍留。视觉 §1.2、§1.8、AC-P2 同向。
- 两份规格：读法以本文为准，画法以视觉规格为准。视觉不再要求认出种类，也不再要求不看数字分开肥力 2 与 1。当天再种不留淡茬、还没歇成后再种不留收获痕迹，两份一致。
- 玩法数值、互动半径、Spawn 规则：§2.3、§3、AC-14 写明不改。与 `farming-soil.md`、`movement-interaction.md` 的肥力 1–3、产量 2/1/1、地块 `< 32`、院内 `≤ 18`、Spawn 按 E 不开面板不播种、按 T 不过夜一致。
- 院子摆设 / 完整教程 / NPC 对话：§0、§3、AC-14 明确不做。符合 brief Out of scope 与世界规则「本版不做 NPC 对白」。
- 南排、肥力数字、浇水蓝点、可收标记：本文不规定像素。AC 要求南排整格露在底栏上方、数字仍在、蓝点仍在。现行 `11-harvested.png` 南排完整可见，但收完后西田南排与旁边空地几乎一样。新画法会不会挡住，看视觉规格。
- 验收能否对着 1280×720 截图判定：AC-1 至 AC-14 都指定了状态。AC-2 可勾当天再种与还没歇成后再种是否留茬、地累/休耕记号是否仍在。AC-5 可勾刚收完与空地、还没歇成、休耕不是同一副样子。旧图只作对照。
- 8ba4f7c 已同步文档：`farming-soil.md`、`hud-feedback.md`、`game-brief.md`、`play-features-2026-12-19.md` AC-1.4、`play-features-visual-2026-12-19.md` §1 仍写刚收完不得回到与开局空地无差别的空土、精确档仍读数字、还没歇成要能从田上看到，与本文读法同向。它们未复述当天再种不留淡茬、还没歇成后再种不必留残茬；细则指向本文，不构成正文冲突。本次不改对向文档。

### Required Before Implementation
无。上一轮两处阻塞已消除。

### Recommended Revisions
1. [RECOMMENDED] 文首、§1.6、AC-5、AC-8、AC-15 仍写「视觉规格现在写的更严门槛」或「若视觉规格要求认出种类 / 不看数字分开 2 与 1」。视觉 `f0d6312` 已改成与本文同一条读法。这些句子不再造成验收打架，但会让后人以为视觉仍更严。
2. [RECOMMENDED] 文首基线仍写 HEAD `4acf250`，玩法正文提交是 `16cf786`，当前分支 HEAD 已是 `93759ed`。
3. [RECOMMENDED] §1.2、§5 第 8 条仍写复审通过后由 Art Girl 按本文收视觉规格。视觉 `f0d6312` 已补还没歇成后再种、当天再种不留淡茬的画法。
4. [RECOMMENDED] §1.2、AC-2 写还没歇成后再种「若同时地累或休耕」。按 `farming-soil.md`，收获成功会把 `rested` 清掉；「还没歇成」本身要求尚未 `rested`。这一档再种时休耕记号实际不会在。句子用「若」未改规则，宜写清当天再种、还没歇成后再种时真正还可能留下的是地累记号。

### Specialist Disagreements
solo 模式，未召专项代理。

### Scope Signal
Rough scope signal: M（producer should verify before sprint planning）

### Verdict: APPROVED（通过）

Findings:
- [RECOMMENDED] 文首 / §1.6 / AC-5 / AC-8 / AC-15: 仍按视觉更严门槛写防御句，现行视觉规格已对齐。
- [RECOMMENDED] 文首基线: 仍写 `4acf250`。
- [RECOMMENDED] §1.2 / §5: 仍写视觉待收口，视觉正文已补画法。
- [RECOMMENDED] §1.2 / AC-2: 「还没歇成后再种若同时休耕」与收获清 `rested` 的现行规则对不上。
Reviewed-Content-Hash: design/quick-specs/plot-feel-2026-12-19.md e1627a0b8b39ea58fd811547b3071168ceeee507
Reviewed-Content-Hash: design/art/plot-feel-visual-2026-12-19.md e1810fa5dfe5e1dffd7b9a222ec400d0d660bcfd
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
