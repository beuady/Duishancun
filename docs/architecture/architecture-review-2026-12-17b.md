# Architecture Review Report

Date: 2026-12-17（同日第二次；取代 `docs/architecture/architecture-review-2026-12-17.md` 的 CONCERNS）
Mode: full
Workflow: minimal（本轮按任务自愿重跑；minimal 档不把架构文档当作门禁必需品）
Engine: Godot 4.7.2
GDDs Reviewed: 12（另读 systems-index）
ADRs Reviewed: 5

Reviewed-Content-Hash: docs/architecture/adr-0001-overnight-scheduler.md c8354f9548f2c70b9faf43da0e080d49fe89f3db
Reviewed-Content-Hash: docs/architecture/adr-0002-state-ownership.md e529c156721c8a68291a19a8e09fc0aecb278874
Reviewed-Content-Hash: docs/architecture/adr-0003-map-merge.md 4f6b4029d1e1d6865b30cf39ce3304ed963a0883
Reviewed-Content-Hash: docs/architecture/adr-0004-input-state-machine.md 62d87f9c3649bb0ac03599d5667bb18a73313a1e
Reviewed-Content-Hash: docs/architecture/adr-0005-random-source.md f7b3456b95da31d26d533407596132cd4e8db38c
Reviewed-Content-Hash: design/gdd/basket-inventory.md 730c0804ff96255baea8d4de79390203da8c6e3d
Reviewed-Content-Hash: design/gdd/calendar-weather.md 44ad8bfeeadb802694dd715b0a4b1dcf12837506
Reviewed-Content-Hash: design/gdd/crop-item-data.md f3ba66184d4e93e3abf4674d3368a0b2295853e6
Reviewed-Content-Hash: design/gdd/farming-soil.md 64f3247c6a7c271115c98adcf41d399068c0c878
Reviewed-Content-Hash: design/gdd/food-processing.md facecd9f5de5fa3e7444ba94bfd2b89f078e7e12
Reviewed-Content-Hash: design/gdd/homestead-progression.md bcdbfa43fc029085d791734b335ff3ffe6702f79
Reviewed-Content-Hash: design/gdd/hud-feedback.md e875d354250c04b626c3065d30288088dead96e8
Reviewed-Content-Hash: design/gdd/market-pricing.md 008d051eda9ae81596923a2e2a73053e13ee09a7
Reviewed-Content-Hash: design/gdd/movement-interaction.md d30abfb7357d09142962e487cf0b7a617bc383b1
Reviewed-Content-Hash: design/gdd/rice-jar-wellbeing.md da5049c2b545f045108275db35cf5732a20ff578
Reviewed-Content-Hash: design/gdd/stamina-day-cycle.md 2ae4f1580485a27c147d08ab0955ded1c86d9adc
Reviewed-Content-Hash: design/gdd/systems-index.md 2d59273ceea59032ff7bed01569bc10e2785e970
Reviewed-Content-Hash: design/gdd/world-map.md 440597161110a8db531f697db40c2e01226e77fb
Reviewed-Content-Hash: docs/architecture/tr-registry.yaml 6bddcc20cbd8abb57dc3156d4df0f5b5b2b3ec59
Reviewed-Content-Hash: docs/architecture/architecture.md f78902985c2c9348509ee356763bfcef171bc506
Reviewed-Content-Hash: docs/engine-reference/godot/breaking-changes.md c01fad937ab444eeb872a94549355eeb4f4ee216
Reviewed-Content-Hash: docs/engine-reference/godot/current-best-practices.md f8813a42751708fc57825b3c48db1af3c215ec8f
Reviewed-Content-Hash: docs/engine-reference/godot/deprecated-apis.md 6a1353983e1db0d7bc0cc41a568b039495b5413c
Reviewed-Content-Hash: docs/engine-reference/godot/VERSION.md 116ff3cc586ecc7fa410f7192c9e942be0878a41
Reviewed-Content-Hash: docs/engine-reference/godot/modules/animation.md ee51f50a46f8c63b771f62fe438947d4d84c59e3
Reviewed-Content-Hash: docs/engine-reference/godot/modules/audio.md c72af247505908a04f84a1dd3e765939efe700bd
Reviewed-Content-Hash: docs/engine-reference/godot/modules/input.md 3406b1b813858898696e510ea0accfcc7df98af8
Reviewed-Content-Hash: docs/engine-reference/godot/modules/navigation.md 7ae18ffbd2c3230cb19d610373225bfba187a472
Reviewed-Content-Hash: docs/engine-reference/godot/modules/networking.md 6606880462a2241014f77feb9610c5611e659ec6
Reviewed-Content-Hash: docs/engine-reference/godot/modules/physics.md 3b6ac8947f3f3e8c9ac9e6e0ff6cac06fdb8d805
Reviewed-Content-Hash: docs/engine-reference/godot/modules/rendering.md 37e29e3eb4e0ca5aba4e8f3600800d0d183890f9
Reviewed-Content-Hash: docs/engine-reference/godot/modules/ui.md 30ad166ab8c4e92c15aa37ed3464483b92b7845b
Reviewed-Content-Hash: project.yaml b106e9203b67ea8cc5eac3e0763b5d914b324937
Reviewed-Content-Hash: .claude/docs/technical-preferences.md f078f79f49cf8bd620c669025ff3c1bbba9ee72e
Reviewed-Content-Hash: .claude/skills/architecture-review/SKILL.md 8c1dd9d6f27f396e3b769b939de27d780d7c486a
Reviewed-Content-Hash: .claude/skills/architecture-review/references/1-load.md 9a65759ebdbb2cb1f9744775bfed18cb25e76347
Reviewed-Content-Hash: .claude/skills/architecture-review/references/2-extract-requirements.md d08ea0b0e9ab9760b0d8bfe0cd9115f0bc40f8e2
Reviewed-Content-Hash: .claude/skills/architecture-review/references/3-traceability.md bb7b6b65c5e5e5b8869fa692413aa831615dede7
Reviewed-Content-Hash: .claude/skills/architecture-review/references/4-conflicts.md 0d30f8173b23248a32523a365b606dd1ce9642ab
Reviewed-Content-Hash: .claude/skills/architecture-review/references/5-engine.md 9a0de3ccca214e473e9433450462e0c6e57f9de2
Reviewed-Content-Hash: .claude/skills/architecture-review/references/6-document-coverage.md dcce78482ec2ce60048989b6f9d1f797dd0a9a0e
Reviewed-Content-Hash: .claude/skills/architecture-review/references/7-report.md a43e17378df952791974dab5f10d7a98c16156fe
Reviewed-Content-Hash: .claude/skills/architecture-review/references/8-write.md bf6d8946fc7b9e19eda7f65503a5c8f593a0d2b1
Reviewed-Content-Hash: .claude/skills/architecture-review/references/9-handoff.md ade419da14b200ae3bc8d00ed3f2c04707a6275b
Reviewed-Content-Hash: .claude/skills/architecture-review/references/lens-engine.md d7770f2737d185cf51a338aaf550fa01b773fb07

`docs/consistency-failures.md` 不存在，未盖章。本轮没有 🔴 冲突要追加。

新鲜度：相对同日第一份报告，只有五份 ADR 的内容哈希变了，变化是 Status 从 Proposed 改为 Accepted。GDD、注册表、`architecture.md`、引擎参考和本技能都未变。需求条文没有新增或改写，注册表不追加 ID。

---

### Traceability Summary

Total requirements: 31
✅ Covered (Accepted): 31
🟡 Covered (Proposed): 0
⚠️ Partial: 0
❌ Gaps: 0

完整矩阵：`docs/architecture/requirements-traceability.md`。注册表：`docs/architecture/tr-registry.yaml`（31 条 active，本轮未改）。

story 文件仍不引用这些 TR-ID。那是 minimal 档对着 brief 写故事，不是需求缺口。`qa.level` 为 minimal，本轮也不是 `rtm` 模式，不把「没有测试文件」算进这次结论。

### Coverage Gaps (no ADR exists)

无。

### Cross-ADR Conflicts

无数据主人冲突、无接口互相否定、无依赖环。

`adr-dep-graph.sh` 与上一份相同：

```
ADRS: 5
EDGES:
  adr-0001 -> adr-0002
  adr-0001 -> adr-0005
  adr-0003 -> adr-0002
  adr-0004 -> adr-0001
  adr-0004 -> adr-0003
  adr-0005 -> adr-0002
ORDER: adr-0002, adr-0003, adr-0005, adr-0001, adr-0004
```

无 `NO_DEPS_SECTION`、`UNFILLED_DEPS`、`CYCLE`、`BLOCKED_BY_CYCLE`。

五份依赖的上游现在都是 Accepted。上一份里「依赖仍为 Proposed」的三条警告消失。

### ADR Dependency Order

1. ADR-0002 状态归属（无依赖，Accepted）
2. ADR-0003 地图合拢（依赖 ADR-0002，Accepted）
3. ADR-0005 随机源（依赖 ADR-0002，Accepted）
4. ADR-0001 过夜调度（依赖 ADR-0002、ADR-0005，Accepted）
5. ADR-0004 输入状态机（依赖 ADR-0001、ADR-0003，Accepted）

### GDD Revision Flags

No GDD revision flags — 已核对的引擎行为和 GDD 没有互相否定。systems-index 不改。

`world-map.md` 仍同时写了原型的 `change_scene_to_file` 和「切图不重置业务状态」。ADR-0003 保留后者。这是架构收口，不是 Needs Revision。

### Engine Compatibility Issues

### Engine Audit Results

Engine: Godot 4.7.2
ADRs with Engine Compatibility section: 5 / 5

版本：五份都写 Godot 4.7.2，与 `project.yaml` 一致。

Deprecated API References：ADR 未采用 `yield`、字符串 `connect`、`instance()`、`TileMap`、`event.device == 0`。ADR-0003 明确不把原型里的 `TileMap` 带进主工程。

Stale Version References：无。

Post-Cutoff API Conflicts：五份的 Post-Cutoff APIs Used 都是 None。没有两份 ADR 对同一条 4.7 API 做出相反假设。

缺失的 Engine Compatibility 节：无。

未核验（无 core / scripting 模块文档，不把训练记忆写成事实）：

- `RandomNumberGenerator` 的 `seed` / `randomize` / `randf` / `randi_range`
- `FileAccess`、`JSON.parse_string`
- `change_scene_to_file` 的释放范围、`PackedScene.instantiate`、卸子节点
- 信号调用顺序
- `CharacterBody2D` 的方法签名（physics.md 只确认 2D 引擎仍是 Godot Physics 2D）

已核对且与上一份相同：input.md 的设备号、rendering.md 的线条无羽化、physics.md 的 2D 引擎、deprecated-apis.md 的 `TileMap`。这些模块文档的哈希没有变。

### Engine Specialist Findings

按 `references/lens-engine.md` 的 Godot 清单又看过五份 ADR，没有另派子代理。结论与上一份相同，因为决策正文没改，只改了 Status：

- 玩法对象用 `RefCounted`，地块不是上百个节点。
- 不新增玩法 Autoload，地图路由器放在 `Main` 下。
- 行走放在 `CharacterBody2D._physics_process`，并禁止每帧改刚体位置。节点方法签名仍是 unverified。
- 模块之间用 `Main` 持有的引用调用，不写长 `get_node` 路径。
- 配置继续用 `data/config.json`。解析 API 未核验。
- 过夜不用信号排序，因为顺序未核验。
- 不需要对象池。没有每帧空转的 Timer。

Engine validation: 已有模块文档覆盖的部分一致，没有弃用 API，也没有互相矛盾的 4.7 假设。core / scripting 仍是 NOT ASSESSED（模块文档缺失）。这不是「没有配置引擎」：`engine.name` 是 Godot。Phase 7 只在没有引擎或没有 `architecture.md` 时因此不能 PASS。未核验的调用在实现前仍要对照文档，不构成需求缺口或 ADR 冲突。

### Architecture Document Coverage

`docs/architecture/architecture.md` 未改。12 个系统都有层、主人和数据流。没有无 GDD 的孤儿系统。存档写明本版不做，与 Brief 的 Out of scope 一致。

---

### Verdict: PASS

31 条需求都由 Accepted ADR 覆盖。没有部分覆盖，没有缺口，没有冲突，依赖上游都已接受。上一份 CONCERNS 的原因是零条 Accepted。那个条件没有了。

core / scripting 仍未核验。它留在引擎节里，不把总评打回 CONCERNS 或 NOT ASSESSED。

### Blocking Issues (must resolve before PASS)

无。本轮不是 FAIL。

实现这些调用之前仍要核对，但不挡住这次 PASS：`RandomNumberGenerator`、`FileAccess`、`JSON.parse_string`、场景实例化与卸载、信号调用顺序、`CharacterBody2D` 的方法签名。

### Required ADRs

没有还没写的必须 ADR。

### Pre-gate checklist

架构结论是 PASS，不等于 Pre-Production 门禁已经通过。下面仍缺：

- ❌ `tests/unit/`、`tests/integration/` — 跑 `/test-setup`
- ❌ `.github/workflows/tests.yml` — 跑 `/test-setup`
- ❌ `design/accessibility-requirements.md` — 跑 `/ux-design`
- ❌ `design/ux/interaction-patterns.md` — 跑 `/ux-design`

每新写一份 ADR 后再跑 `/architecture-review`，确认覆盖还在。
