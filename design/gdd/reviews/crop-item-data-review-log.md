# Review Log: crop-item-data.md

## Review — 2026-12-17 — Verdict: NEEDS REVISION
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 4 | Recommended: 2
Summary: 初版 GDD 结构完整但存在四处内部矛盾：Overview 只提 11 种作物而 Core Rules 纳入山货与加工品；校验规则要求所有记录 days/seed ≥ 1 与非种植类物品冲突；未声明 tier 允许集合与 color 校验规则；加工品数值写作待定但 story-006 已给出默认倍率。
Prior verdict resolved: First review
Findings:
- [BLOCKING] Overview / Core Rules: Overview 仅写「11 种作物」，与 Summary 及 Core Rules #2（作物+山货+加工品）范围不一致。
- [BLOCKING] Detailed Design (Core Rules #5): 要求全部条目 `days`、`seed` ≥ 1，导致山货与加工品无法合法入表，缺少物品类型（`kind`）区分。
- [BLOCKING] Detailed Design (Core Rules #1/#5): 引用「已声明的 `tier` 集合」但正文中未列出具体集合，且未定义 `color` 字段格式校验。
- [BLOCKING] Detailed Design / Open Questions: 忽略了 `story-006` 已约定的加工品默认数值（`food=2`、卖价 1.5x、`wilts=false`），且缺少 11 种作物与山货的基准数据表。
- [RECOMMENDED] Dependencies / Cross-References: 下游 GDD 文件路径尚未具名。
- [RECOMMENDED] Acceptance Criteria: 部分 AC 直接测试下游系统（农耕播种扣钱、背篓过夜变蔫）而非本表接口契约，应明确区分本表校验与跨系统只读契约。
Reviewed-Content-Hash: design/gdd/crop-item-data.md 562ed3f4c58e3d582ae5fa5f268c1403359803b4
Reviewed-Content-Hash: design/registry/entities.yaml 741939b5215e5807139bc0063e0e5b4b6d4107f5
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/game-brief.md ab4443b3ce0e5ff0673f5c14fb8f05a9a9a20ec0

## Review — 2026-12-17 — Verdict: APPROVED
Review mode: solo · Workflow: minimal
Scope signal: M
Specialists: none (solo mode)
Blocking items: 0 | Recommended: 0
Summary: 复审通过。四项阻塞问题均已修复：Overview 与 Core Rules 统一覆盖作物/山货/加工品，新增 `kind` 区分种植类与非种植类校验，显式声明 7 项 `tier` 集合与 `#RRGGBB` 色值校验，补全 11 种作物与山货基准数据表及 `story-006` 加工品默认规则，并与 `design/registry/entities.yaml` 100% 一致。
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: design/gdd/crop-item-data.md f3ba66184d4e93e3abf4674d3368a0b2295853e6
Reviewed-Content-Hash: design/registry/entities.yaml 969284ada920d26bcbfcdb38cdb8af73c38ed6fe
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/game-brief.md ab4443b3ce0e5ff0673f5c14fb8f05a9a9a20ec0
