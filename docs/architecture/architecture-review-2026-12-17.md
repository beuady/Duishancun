# Architecture Review Report

Date: 2026-12-17
Mode: full
Workflow: minimal（本轮按任务自愿审查；minimal 档不把架构文档当作门禁必需品）
Engine: Godot 4.7.2
GDDs Reviewed: 12（另读 systems-index）
ADRs Reviewed: 5

Reviewed-Content-Hash: docs/architecture/adr-0001-overnight-scheduler.md 325df01bd67dca42b73e6d83276512b2756dbd4e
Reviewed-Content-Hash: docs/architecture/adr-0002-state-ownership.md d9b3def68e988770a48e3888c11229cdc517dd60
Reviewed-Content-Hash: docs/architecture/adr-0003-map-merge.md 809b7c1262e996d788c2ddaaa9582582bbf21d97
Reviewed-Content-Hash: docs/architecture/adr-0004-input-state-machine.md 8d6fd6f827a951b067c4ed89e13c1df9b4af0fa6
Reviewed-Content-Hash: docs/architecture/adr-0005-random-source.md bbd1486a1393b7451d5b066e55a1ffa2523c0be1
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

过程说明：技能建议架构审查与 ADR 撰写分开会话。本轮任务要求同一轮做完。审查仍按 Proposed 与引擎文档下结论，不把「同一轮写的」当成已接受。

GDD sync：对照五份 ADR 引用的 GDD。`try_end_day` 保持 GDD 原名。`GAME_OVER` 对应移动 GDD 的 `LOCKED_GAME_OVER`，`ENDING` 对应结局面板，GDD 正文未改。`world-map.md` 里的 `change_scene_to_file` 仍描述原型行为；主工程改为替换地图子节点，以便不重置玩法状态。没有改 GDD 文件。

---

### Traceability Summary

Total requirements: 31
✅ Covered (Accepted): 0
🟡 Covered (Proposed): 31
⚠️ Partial: 0
❌ Gaps: 0

完整矩阵：`docs/architecture/requirements-traceability.md`。注册表：`docs/architecture/tr-registry.yaml`（31 条 active）。

### Coverage Gaps (no ADR exists)

无。

### Cross-ADR Conflicts

无数据主人冲突、无接口互相否定、无依赖环。

`adr-dep-graph.sh`：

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

上游都还是 Proposed，所以现在实现任何一份都不算在已接受的决策上：

- ADR-0005、ADR-0003 依赖仍为 Proposed 的 ADR-0002
- ADR-0001 依赖仍为 Proposed 的 ADR-0002 与 ADR-0005
- ADR-0004 依赖仍为 Proposed 的 ADR-0001 与 ADR-0003

### ADR Dependency Order

脚本给出的顺序（依赖在前）：

1. ADR-0002 状态归属（Foundation，无依赖）
2. ADR-0003 地图合拢（依赖 ADR-0002）
3. ADR-0005 随机源（依赖 ADR-0002）
4. ADR-0001 过夜调度（依赖 ADR-0002、ADR-0005）
5. ADR-0004 输入状态机（依赖 ADR-0001、ADR-0003）

### GDD Revision Flags

No GDD revision flags — 已核对的引擎行为和 GDD 没有互相否定。

`CanvasItem` 线条变细已经写在 `calendar-weather.md`。4.7 的键鼠设备号由 ADR-0004 避开，GDD 没有写 `device == 0`。Jolt 只影响 3D，本项目用 Godot Physics 2D。

`world-map.md` 同时写了 `change_scene_to_file` 和「切图不重置业务状态」。ADR-0003 保留后者，换掉根场景调用。这是架构收口，不是把 GDD 标成 Needs Revision。systems-index 不改。

### Engine Compatibility Issues

### Engine Audit Results

Engine: Godot 4.7.2
ADRs with Engine Compatibility section: 5 / 5

版本：五份都写 Godot 4.7.2，与 `project.yaml` 一致。

Deprecated API References：ADR 未采用 `yield`、字符串 `connect`、`instance()`、`TileMap`、`event.device == 0`。ADR-0003 明确不把原型示例场景里的 `TileMap` 带进主工程。三张目标地图已经是 `TileMapLayer`。

Stale Version References：无。

Post-Cutoff API Conflicts：五份的 Post-Cutoff APIs Used 都是 None。没有两份 ADR 对同一条 4.7 API 做出相反假设。

缺失的 Engine Compatibility 节：无。

未核验（无 core / scripting 模块文档，审查不把训练记忆写成事实）：

- `RandomNumberGenerator` 的 `seed` / `randomize` / `randf` / `randi_range`
- `FileAccess`、`JSON.parse_string`
- `change_scene_to_file` 的释放范围、`PackedScene.instantiate`、卸子节点
- 信号调用顺序
- `CharacterBody2D` 的方法签名（physics.md 只确认 2D 引擎仍是 Godot Physics 2D）

已核对：input.md 的设备号、rendering.md 的线条无羽化、physics.md 的 2D 引擎、deprecated-apis.md 的 `TileMap`。

### Engine Specialist Findings

按 `references/lens-engine.md` 的 Godot 清单看过五份 ADR，没有另派子代理。

- 玩法对象用 `RefCounted`，地块不是上百个节点。与「不要用 Node 装纯数据」一致。
- 不新增玩法 Autoload，地图路由器放在 `Main` 下。避开了「用多个 Autoload 分存状态」。
- 行走放在 `CharacterBody2D._physics_process`，并禁止每帧改刚体位置。节点方法签名仍标未核验。
- 模块之间用 `Main` 持有的引用调用，不写长 `get_node` 路径，玩家也不再找 `/root/MapRouter`。
- 配置继续用 GDD 规定的 `data/config.json`，没有改成 `.tres`。这是设计契约，不是引擎文档里的 API 事实。解析 API 未核验。
- 过夜不用信号排序，因为顺序未核验。这符合「文档没写的行为不要断言」。
- 不需要对象池。没有每帧空转的 Timer。

Engine validation: 模块文档覆盖到的部分已核对；core / scripting 为 NOT ASSESSED — 模块文档缺失，且本轮不派引擎子代理。

### Architecture Document Coverage

`docs/architecture/architecture.md` v1 含全部 12 个系统的层、主人、数据流和 API。

- 数据入口、过夜 7 步、六态输入、三张地图与 15 块地都有专节。
- 没有无 GDD 的孤儿系统。`Household`、`DayCycle`、`Calendar` 是模块名，分别落实米缸/家园、体力过夜、日程天气。
- 存档写明本版不做，与 Brief 的 Out of scope 一致。

---

### Verdict: CONCERNS

31 条需求都有 Proposed ADR，没有缺口，也没有 ADR 互相否定。没有 Accepted ADR，因此不能 PASS。core / scripting 未核验，不单独把总评打成 NOT ASSESSED：审查范围已经跑完，未核验项写在引擎节里。

### Blocking Issues (must resolve before PASS)

- 接受 ADR-0002、ADR-0003、ADR-0005、ADR-0001、ADR-0004。现有 story 没有引用它们，所以没有被标成 Blocked 的 story 文件。
- 补上 core / scripting 模块文档后复核未核验 API。这不挡住把 ADR 从 Proposed 收成 Accepted，但实现那些调用之前要核对。

### Required ADRs

没有还没写的必须 ADR。下一动作是接受，不是再写一份。

门禁前仍缺：`tests/unit/`、`tests/integration/`、`.github/workflows/tests.yml`、`design/ux/interaction-patterns.md`、`design/accessibility-requirements.md`。
