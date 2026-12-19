# ADR-0004: 输入由单一 PanelMode 状态机分发

## Status

Accepted

## Date

2026-12-17

## Last Verified

2026-12-17

## Decision Makers

主人（授权按轻量补执行）、助理9527（推荐在现有面板枚举上补齐切图与结局）、本轮按已批准 GDD 记录

## Summary

键盘输入只从 `Main._unhandled_input` 进入。`PanelMode` 扩成 `NONE`、`YARD`、`MARKET`、`TRANSITIONING`、`GAME_OVER`、`ENDING` 六态。行走只在 `NONE`，并且由地图上的 `CharacterBody2D` 在 `_physics_process` 里执行。失败和结局都只剩 `R`。

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Input |
| **Layer** | Core |
| **Knowledge Risk** | HIGH |
| **References Consulted** | `modules/input.md`、`modules/ui.md`、`breaking-changes.md`、`deprecated-apis.md`、`modules/physics.md` |
| **Post-Cutoff APIs Used** | None。实现必须遵守 4.7 的设备号变化，不调用新的 `VirtualJoystick` |
| **Verification Required** | `CharacterBody2D` 速度 API 未在 physics 模块文档逐条列出，标未核验。键事件按类型判断已在 input.md 写明 |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0001, ADR-0003 |
| **Enables** | None |
| **Blocks** | None（现有 story 未引用本 ADR） |
| **Ordering Note** | `T` 要叫到过夜函数，`TRANSITIONING` 要等地图路由器存在 |

## Context

### Problem Statement

`movement-interaction.md` 规定自由行走、院内面板、卖菜面板，以及失败后只响应 `R`。`world-map.md` 另有切图中的 `TRANSITIONING`。家园 GDD 在胜利面板也只留 `R`。任务要求这六态归一个分发器。今天 `main.gd` 只有 `NONE`、`YARD`、`MARKET`，失败靠 `is_game_over` 提前 return，没有切图态和独立结局态。

### Current State

`_unhandled_input` 忽略 `echo`，`R` 随时重开，面板打开时 WASD 不移动色块角色。`E` 的区域顺序与 GDD 不一致的风险在 `farm_world.gd` 的提示文字：GDD 要求 `market > mountain > house > well > nearest_plot`，提示和实操必须同一顺序。行走写在 `_process`，原型玩家则是 `CharacterBody2D._physics_process`。

### Constraints

- 长按连发不得连跳两天、连卖两次、连修两次。
- 面板打开时 WASD 只操作光标或份数。
- 4.7 禁止用 `event.device == 0` 识别键盘。
- 触控是平台偏好，GDD 尚未给键位。本决策不发明第二套模式。

### Requirements

- `YARD` 的 `U` 修房、`P` 加工、`F` 凑晚饭必须留在面板里。
- `T` 在 `NONE` 和 `YARD` 尝试过夜，在 `MARKET` 不响应。`YARD` 里按 `T` 先关面板。
- 切图过程中不能走路、不能按 `E` 再开面板。

## Decision

`Main` 持有：

```gdscript
enum PanelMode { NONE, YARD, MARKET, TRANSITIONING, GAME_OVER, ENDING }
```

`GAME_OVER` 就是移动 GDD 表里的 `LOCKED_GAME_OVER`。`ENDING` 是 `ending_shown` 之后的面板。GDD 原文不改名，代码用这两个枚举值对应它们。

分发：

| 模式 | 按键 | 离开 |
|---|---|---|
| `NONE` | 行走、选种、`E`/`Space`、`T`、`R` | 院内 `E` → `YARD`；市场 `E` → `MARKET`；路由器 → `TRANSITIONING`；失败 → `GAME_OVER`；步骤 7 胜利 → `ENDING` |
| `YARD` | 光标、拨菜、`U`、`P`、`F`、`T`、`Esc`/`Q`、`R` | `Esc`/`Q` → `NONE`；`T` 关面板并过夜 |
| `MARKET` | 光标、份数、`E` 卖、`F` 卖光、`Esc`/`Q`、`R` | `Esc`/`Q` → `NONE`。不看 `T` |
| `TRANSITIONING` | 只留 `R`。行走、`E`、`T`、面板键丢弃 | 地图子节点换完 → `NONE` |
| `GAME_OVER` | 只留 `R` | `R` → 新局 `NONE` |
| `ENDING` | 只留 `R` | `R` → 新局 `NONE` |

`E` 在 `NONE` 的优先级：市场、堆山、院子、水井、最近地块。`hint_text` 使用同一函数，避免提示和结果不一致。堆山四个 Marker 都进同一次 `forage`。水井进 `water_field`。院子打开 `YARD`，不在腌菜缸上加工。

行走：模式不是 `NONE` 时，玩家 `_physics_process` 速度为 0。是 `NONE` 时读 WASD 与方向键，对角线先归一化，再乘速度。像素图速度 80。玩家通过 `Main` 交来的引用读模式，不查 Autoload。

按键判定用 `event is InputEventKey`，并丢掉 `event.echo`。不要读 `event.device`。

HUD 跟随模式画面板：`GAME_OVER` 画「一家挨饿散伙」，`ENDING` 画「安居乐业」，两者都只提示 `R`。HUD 不写入 `PanelMode`。

### Architecture Diagram

```
InputEventKey → Main._unhandled_input
  GAME_OVER / ENDING / TRANSITIONING → 仅 R
  YARD / MARKET → 面板键，不走路
  NONE → E 优先级 | T 过夜 | 选种
玩家 _physics_process 只在 NONE 写速度
```

### Key Interfaces

```gdscript
Main.panel_mode  # 只由 Main 改
Main.interact_at(position) -> String  # 与 hint 同一优先级
Player.bind_input(main: Node) -> void
```

### Implementation Guidelines

- 必须只在 `Main._unhandled_input` 里处理 `E`、`T`、`R`、面板键和选种。
- 必须在 `NONE` 以外把玩家速度设为 0。行走必须写在 `_physics_process`，禁止每帧改 `RigidBody` 的位置。
- 必须忽略 `echo`。
- 必须用 `event is InputEventKey` 识别键盘。禁止 `event.device == 0`。
- 必须让 `hint_text` 和 `E` 调用同一个优先级函数。
- 加工必须只绑定 `YARD` 的 `P`。修房必须只绑定 `YARD` 的 `U`。
- `TRANSITIONING`、`GAME_OVER`、`ENDING` 必须丢弃除 `R` 以外的玩法键。

## Alternatives Considered

### Alternative 1: 每个地图和面板各自 `_unhandled_input`

- **Description**: 玩家脚本处理行走和 `E`，面板节点处理自己的键，结局界面再处理 `R`。
- **Pros**: 和场景里的控件放在一起。
- **Cons**: `R` 和 `T` 会有多处实现；切图卸掉面板时可能把 `R` 一起卸掉；区域优先级会和提示各写一遍。
- **Rejection Reason**: GDD 要求一个上下文动作层。键已经集中在 `main.gd`，轻量补是补状态，不是拆回各节点。

### Alternative 2: 失败和胜利共用一个 LOCKED

- **Description**: 不设 `ENDING`，两个结局都用 `GAME_OVER`，画哪块面板再看标志。
- **Pros**: 枚举更短。
- **Cons**: 任务和家园 GDD 把散伙与安居乐业分成两个面板。一个模式值会让绘制和文案再分支一次。
- **Rejection Reason**: 六态把「只剩 R」的原因留在模式上，HUD 不用再猜。

## Consequences

### Positive

- 切图、失败、胜利不会再走路或误开面板。
- 提示行和 `E` 不会各排一版优先级。

### Negative

- 玩家节点要拿到 `Main` 的引用才能知道能不能走。
- 色块原型的 `_process` 移动要删掉，否则合拢后会有两套位移。

### Neutral

- `LOCKED_GAME_OVER` 在代码里写成 `GAME_OVER`。行为与移动 GDD 的那一行相同。

## Risks

- 4.6 起鼠标焦点和键盘焦点分离。本面板是自绘，不用 `Control` 焦点，这条变化不改变键位。若以后改成控件，要同时测鼠标和键盘。
- 触控尚未映射。缓解：QQ-02，将来把触控合成同样的动作，不新增模式。

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|---|---|---|
| movement-interaction.md | TR-movement-interaction-001 只有自由行走时移动 | `NONE` 以外速度为 0 |
| movement-interaction.md | TR-movement-interaction-002 E 的固定优先级 | 一个函数供提示和实操 |
| movement-interaction.md | TR-movement-interaction-003 院内与市场键位，含 U 与 P | `YARD` / `MARKET` 分支 |
| movement-interaction.md | TR-movement-interaction-004 T、R，忽略连发 | 模式表；`echo` 丢弃 |
| movement-interaction.md | TR-movement-interaction-005 失败后只剩 R | `GAME_OVER` |
| homestead-progression.md | TR-homestead-progression-001 结局后只剩 R；U 才升级 | `ENDING` 与 `YARD` 的 `U` |
| food-processing.md | TR-food-processing-001 只有院内 P 加工 | `YARD` 的 `P` |
| hud-feedback.md | TR-hud-feedback-002 HUD 跟随模式 | 绘制读 `PanelMode`，不写它 |
| world-map.md | TR-world-map-003 切图中不接受第二次玩法操作 | `TRANSITIONING` |
| stamina-day-cycle.md | TR-stamina-day-cycle-002 T 的地点守卫 | `NONE`/`YARD` 才调用 GDD 原名 `try_end_day(position)`；地点守卫在该函数里 |

## Performance Implications

- **CPU**: 一次按键一次分发。行走在物理帧，符合 `CharacterBody2D` 的用法。
- **Memory**: 一个枚举。
- **Load Time**: 无。
- **Network**: 无。

## Migration Plan

扩展 `main.gd` 的 `PanelMode`。失败分支改成进入 `GAME_OVER` 而不是只靠布尔提前 return（布尔仍由 `Household` 持有，模式跟随它）。合拢时删除 `_process` 里的色块位移，改到玩家物理帧。把 `interact` 与 `hint_text` 收成一个优先级。

**Rollback plan**: 可以暂时不进入像素玩家，色块移动仍须尊重同一枚举。不要把按键再复制进地图脚本。

## Validation Criteria

- `YARD` 打开时按住 WASD，角色坐标不变，光标会动。
- `MARKET` 里按 `T`，天数不变。
- `is_game_over` 或 `ending_shown` 时，`W`/`E`/`T` 无效果，`R` 回到第 1 天的 `NONE`。
- 切图锁期间按 `E` 不打开面板。
- 交界处提示文案与按下 `E` 的动作一致。

## Related

- ADR-0001 是 `T` 的下游。
- ADR-0003 在切换开始时把模式设为 `TRANSITIONING`。
- `design/gdd/movement-interaction.md`、`design/gdd/world-map.md`、`design/gdd/hud-feedback.md`。
