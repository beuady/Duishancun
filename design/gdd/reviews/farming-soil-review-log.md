# Review Log: farming-soil.md

## Review — 2026-12-17 — Verdict: APPROVED
Review mode: solo · Workflow: minimal
Scope signal: L
Specialists: none (solo mode)
Blocking items: 0 | Recommended: 0
Summary: 15 块地、肥力 1–3、产量 2/1/1 与 story-005 一致。连作在本次收获前降肥力，所以第二次不换种、不歇夜只收 1 份；当天收获的空地当晚不加肥力，避免惩罚被立刻抵消。完整空夜把肥力养回并记下 rested，同一种可以再拿满产。收获前检查背篓容量。与体力、雨天和作物天数没有冲突。
Prior verdict resolved: First review
Findings:
- none
Reviewed-Content-Hash: design/gdd/farming-soil.md c3a42b020395d91a3724a1cc21aba49f4f1533bd
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/game-brief.md ab4443b3ce0e5ff0673f5c14fb8f05a9a9a20ec0
Reviewed-Content-Hash: data/config.json 219025e3c3ade62e044664586fd4cfb41f86bbe7
Reviewed-Content-Hash: design/gdd/crop-item-data.md f3ba66184d4e93e3abf4674d3368a0b2295853e6
Reviewed-Content-Hash: design/gdd/calendar-weather.md 44ad8bfeeadb802694dd715b0a4b1dcf12837506
Reviewed-Content-Hash: design/gdd/stamina-day-cycle.md fc23c730994955e7d4a06fd156dca23154641cbb
Reviewed-Content-Hash: design/gdd/basket-inventory.md 0c30d0bc2aea75468febf3f3109a111e5ceea122
Reviewed-Content-Hash: design/gdd/movement-interaction.md abb3a63db2eb0208d2e321030b65fe7a6500a749
Reviewed-Content-Hash: design/gdd/world-map.md 992315f837872ad00b1629bd8bc77552dba1c643
Reviewed-Content-Hash: production/epics/duishancun/story-005-soil.md c9ac02dc1b795f34b8d26bcf2cdfe9c1c37bf8aa

## Review — 2026-12-19 — Verdict: APPROVED
Review mode: solo · Workflow: minimal
Scope signal: L
Specialists: none (solo mode)
Blocking items: 0 | Recommended: 3
Summary: 「站在地块上」已改为距田心 `< 32.0` 时提示、高亮与按 `E` 农活同时生效，`≥ 32.0` 同时不生效；并写明站在 `Spawn (7,7)` 不出现地块提示、不高亮、不播种。肥力 3/2/1 对应产量 2/1/1 仍与登记表一致。独立复测 `Spawn` 到最近田心 `50.596 ≥ 32.0`，`Well` 正好 `32.000` 不触发地块农活。minimal 档下缺 Player Fantasy 不阻塞。
Prior verdict resolved: Yes
Findings:
- [RECOMMENDED] Core Rules #2/#3/#5: 播种、浇水、收获仍只写按 `E`，未复述距田心 `< 32.0`；实现时应以 Interactions、UI Requirements 与新增 AC 为准。
- [RECOMMENDED] 跨文档: `hud-feedback.md` 仍写「站上去之后的详细句子由农耕系统提供」，未回写 32 半径。
- [RECOMMENDED] Open Questions: 未记录 2026-12-19 地块半径改为 `32.0`。
Reviewed-Content-Hash: design/gdd/farming-soil.md ea15385debcb017e5a6b7ad7f7b77d837c5cada7
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/game-brief.md 7e0945b6a5e6c8782f7b8cfc5e445b1a43afa5c5
Reviewed-Content-Hash: data/config.json 4c2fc4a90e333362147c959dae82a5f9634597ee
Reviewed-Content-Hash: design/gdd/crop-item-data.md f3ba66184d4e93e3abf4674d3368a0b2295853e6
Reviewed-Content-Hash: design/gdd/calendar-weather.md 591a43aae0fcf94d1608b325e5145e2099a28688
Reviewed-Content-Hash: design/gdd/stamina-day-cycle.md 3925fc37d1aaa831db0c558afc011fa8f8f54048
Reviewed-Content-Hash: design/gdd/basket-inventory.md 730c0804ff96255baea8d4de79390203da8c6e3d
Reviewed-Content-Hash: design/gdd/movement-interaction.md 71269f0dcead3324927876d67f4a85ceae81d1a7
Reviewed-Content-Hash: design/gdd/world-map.md 96e8e9a927d9e8d67c06c2237edc51ae60f1a9ba
Reviewed-Content-Hash: design/gdd/hud-feedback.md e875d354250c04b626c3065d30288088dead96e8
Reviewed-Content-Hash: design/quick-specs/play-features-2026-12-19.md 4564a50f98c7f6b0bb3cb94a628f2fc88da45162
Reviewed-Content-Hash: production/epics/duishancun/story-005-soil.md 930ab6901a6f06c4363a8d6b6db61e701bda8f2e
