# Review Log: world-map.md

## Review — 2026-12-17 — Verdict: APPROVED
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 0 | Recommended: 0
Summary: 结构完整（5 项标准章节 + Summary + 可选章节齐全），精确对齐 `production/levels/农田家园/layout.md`、`story-007/008/009` 与 `map_router.gd`/`player.gd` 的 23 个 Marker、4 条跨图 Portal 偏移及冷却防抖规则，并诚实列出主工程与像素底图双轨合拢、水井与山上采集点三项待主人拍板问题。
Prior verdict resolved: First review
Findings:
- none
Reviewed-Content-Hash: design/gdd/world-map.md 992315f837872ad00b1629bd8bc77552dba1c643
Reviewed-Content-Hash: design/registry/entities.yaml 969284ada920d26bcbfcdb38cdb8af73c38ed6fe
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/game-brief.md ab4443b3ce0e5ff0673f5c14fb8f05a9a9a20ec0

## Review — 2026-12-19 — Verdict: APPROVED
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 0 | Recommended: 3
Summary: 院子后勤三角仍含 `Spawn (7,7)`，但已写明它只是开局站位；开面板和过夜只走近 `HouseDoor` / `RiceJar` / `PickleJar` 且 `≤ 18.0`，`Spawn` 不算这两条。Edge Cases 已去掉 `house_zone`，并写明站在 `Spawn` 按 `T` 不过夜。红砖楼四点改为仍须可走。minimal 档下缺 Player Fantasy / Formulas / Tuning Knobs 不阻塞。
Prior verdict resolved: Yes
Findings:
- [RECOMMENDED] Acceptance Criteria: 未验收站在 `Spawn` 按 `T` 不过夜、走近三点才报告可过夜。
- [RECOMMENDED] Interactions: 仍写读取 `house/market/mountain/well` 区域判定，未改成三点 Marker。
- [RECOMMENDED] 跨文档: `homestead-progression.md` 只要求红砖楼不盖住四点，未写四点须可走，也未写 `Spawn` 不开面板、不过夜。
Reviewed-Content-Hash: design/gdd/world-map.md 96e8e9a927d9e8d67c06c2237edc51ae60f1a9ba
Reviewed-Content-Hash: design/registry/entities.yaml 3478ace2e7794e6b753ea23bd1dadd4c490a72d2
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/game-brief.md 7e0945b6a5e6c8782f7b8cfc5e445b1a43afa5c5
Reviewed-Content-Hash: design/gdd/movement-interaction.md 71269f0dcead3324927876d67f4a85ceae81d1a7
Reviewed-Content-Hash: design/gdd/farming-soil.md ea15385debcb017e5a6b7ad7f7b77d837c5cada7
Reviewed-Content-Hash: design/gdd/stamina-day-cycle.md 3925fc37d1aaa831db0c558afc011fa8f8f54048
Reviewed-Content-Hash: design/gdd/homestead-progression.md bcdbfa43fc029085d791734b335ff3ffe6702f79
Reviewed-Content-Hash: design/quick-specs/play-features-2026-12-19.md 4564a50f98c7f6b0bb3cb94a628f2fc88da45162
Reviewed-Content-Hash: design/narrative/world-rules.md b57fb4429c4cb7b297a4021f8ff0a49fc2fb2ebc
