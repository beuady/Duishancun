# 移动与互动

> **Status**: Approved
> **Author**: user + agents
> **Last Updated**: 2026-12-19
> **Last Verified**: 2026-12-17
> **Implements Pillar**: 键位极简直观（WASD 走、E 一次互动、T 回家过夜），绝不让玩家因为操作繁琐感到「烦」（`design/game-brief.md` Controls & Kill condition；无 `game-pillars.md`）

## Summary

移动与互动系统是堆山村的统一输入与动作分发层：处理玩家在 2D 村落中的八方向步行移动、11 种作物的快捷选种、基于当前位置确定性分发的 `E` 键上下文互动、院内米缸与菜市场两大模态面板的键盘/滚轮导航，以及 `T` 键过夜与 `R` 键重开。

> **Quick reference** — Layer: `Core` · Priority: `MVP` · Key deps: `作物与物品数据表`, `世界地图与场景切换`, `体力与过夜结算`
> （Category: Core；Layer 与 Priority 来自 `design/gdd/systems-index.md`；本档为 `minimal` 可选 GDD；Godot `input` 模块参考存在，核心输入语义与 4.7.2 一致）

## Overview

移动与互动系统负责接收键盘与鼠标滚轮输入，驱动角色在地图中行走与选种，并将玩家的 `E`/`T`/`R` 等按键准确路由到农田、水井、堆山、自家院内面板或大平镇菜市场面板。玩家全程直接操作本系统，其响应流畅度与快捷键（如成组拨粮、一键凑够晚饭、一键卖全样）直接决定「算计得有意思」还是触碰「操作太烦」的 Kill condition。

## Detailed Design

### Core Rules

1. **步行移动（`NONE` 状态下生效）**：
   - 支持 `WASD` 与方向键（`↑↓←→`）八方向输入；对角线方向先做向量归一化（`normalized()`），再乘以配置速度 `player.speed`（一屏色块原型 `250.0 px/s`；像素底图 `zoom=3` 下 `80.0 px/s`）。
   - 打开任意模态面板（`YARD` / `MARKET`）或本局失败（`is_game_over == true`）时暂停角色移动。
   - 移动范围受世界地图（`world-map.md`）碰撞体或 `world_bounds` 约束，禁止越界。
2. **11 种作物选种（`NONE` 状态下生效）**：
   - 循环切换：`[` / `]` 键，或鼠标滚轮上/下（在 `0..10` 之间循环）。
   - 直接选种：数字键 `1`–`9` 对应索引 `0..8`，`0` 对应索引 `9`（大蒜），`-` 对应索引 `10`（南瓜）。
   - 仅遍历 `crop-item-data.md` 中 `kind == "crop"` 的记录，选种后在消息行显示作物名、品类、天数、种子价、卖价与口粮值。
   - 面板打开时，滚轮改为移动面板列表光标，不切换当前所选种子。
3. **`E` / `Space` 上下文互动分发优先级**：
   - 在 `NONE` 状态下按下 `E` 或 `Space`，按固定区域优先级分发（防止多区域重叠时行为飘忽）：
     1. **大平镇菜市场（`market_zone` / `SellPoint`）** → 打开 `MARKET` 面板（仅展示背篓可售物品）。
     2. **堆山（`mountain_zone` / 任一采集点）** → 执行同一次 `forage()`（`-3` 体力 → `+1` 山货进背篓）。`Forage_Bamboo_01/02` 与 `Forage_DryWood_01/02` 不分开计数，也不是每点每天各采一次。
     3. **自家院内（走近 `HouseDoor` / `RiceJar` / `PickleJar`，距该点 `≤ 18.0 px`）** → 打开 `YARD` 面板（米缸拨菜、修房 `U`、加工 `P`）。`Spawn` 不计入院内。腌菜缸不是按 `E` 的加工入口。
     4. **村口水井（`well_zone`）** → 执行 `water_field()`（`-2` 体力浇透全田）。合拢像素底图后仍保留，不改成纯装饰。`Well` 离最近田心正好 `32.000 px`，地块判定是 `< 32.0`，故水井处不走地块农活。
     5. **最近农田地块（距地块中心 `< 32.0 px`）** → 空田播种、成熟收获、未浇水则单块浇水、已浇水提示等待成熟。提示、黄色高亮与按 `E` 农活共用这一半径；地块判定不再读 `interact_range`（旧默认 `76.0 px`）。
     6. **其余位置** → 返回提示「走近农田、堆山、水井、我家或大平镇菜市场再按 E。」
4. **模态面板键位契约（对齐 `src/main/main.gd` 现行实现）**：
   - **`YARD`（自家院内面板）**：
     - `W/S`、`↑/↓`、滚轮：上下选物品（仅列出背篓或米缸任一数量 `> 0` 的条目）
     - `D` / `→`：拨 `1` 份进米缸；`E` / `Space`：成组拨 `transfer_batch_size`（默认 `4`）份进米缸
     - `A` / `←`：从米缸拨 `1` 份回背篓；`X` / `Backspace`：成组拨 `4` 份回背篓
     - `F`：一键凑够今晚晚饭所需口粮（`fill_jar_for_dinner`）
     - `U`：触发修院 / 盖两层红砖楼升级（`upgrade_house`）。此键永久保留，不改回 `E`。
     - `P`：对当前所选作物执行腌/晒加工（`-2` 体力 + `2` 份同种原料 → `1` 份加工品）。这是唯一加工入口。
     - `T`：关闭面板并立即在院内过夜；`Esc` / `Q`：关闭面板
   - **`MARKET`（大平镇卖菜面板）**：
     - `W/S`、`↑/↓`、滚轮：上下选背篓内可售物品（切换行时拟卖份数复位为 `1`）
     - `A/D`、`←/→`：调节拟卖份数，钳位在 `[1, available]`。点一下立刻 ±1。按住同一方向键后先停 `0.40` 秒；等待结束后第一次连调立刻发生，之后每隔 `0.08` 秒再连调 1 份；松手即停。到 `1` 或 `available` 后继续按住，份数停在边界。换行仍复位为 `1`。卖出、卖空、换行、关面板时，尚未松开的调份数键立刻停止连调。长按只改拟卖份数和预览，不卖出。
     - `E` / `Space` / `Enter`：按拟卖份数出售所选物品
     - `F`：一键卖出当前所选物品的全部背篓存量
     - `Esc` / `Q`：关闭面板
5. **全局快捷键**：
   - `T`：在 `NONE` 或 `YARD` 状态下调用 `try_end_day(player_pos)`。过夜院内与开面板同一判定：走近 `HouseDoor` / `RiceJar` / `PickleJar`、距该点 `≤ 18.0 px`。站在 `Spawn` 按 `T` 不过夜。在 `MARKET` 面板内不响应。
   - `R`：任意时刻（含 `GAME_OVER`、`ending_shown` 与切图中）按 `R` 先打开确认弹窗，不立刻重开。确认键写死为 `Enter`，取消键写死为 `Esc`。`Enter` 才执行重开：回到第 1 天，人回家园 `Spawn`。`Esc` 关掉弹窗，本局完全不变。弹窗打开期间本局状态冻结：除 `Enter` 确认、`Esc` 取消外，其余玩法键和滚轮都不生效，至少包括 `Q`、`D`、`A`、`X`、`Backspace`、滚轮、`E`、`Space`、`T`、`P`、`U`、`F`、`WASD`、方向键、选种键、市场调份数键。`Q` 不得关掉底下的院内或卖菜面板。弹窗打开时再按 `R`，弹窗保持打开。若打开前是卖菜面板，确认用的 `Enter` 不得卖出。`GAME_OVER` 与结局同样先确认。细则见 `design/quick-specs/ux-feel-2026-12-19.md`。
   - 按键均忽略长按系统自动连发（`not event.echo`），防止误触多次过夜、多次卖菜或多次修房。唯一例外是 `MARKET` 面板调拟卖份数：连续加减由面板按住计时驱动，不把 `event.echo` 当作调份数输入，也不走 `event.echo` 连卖。

### States and Transitions

| 输入模式（`PanelMode`） | 允许输入 | 离开条件 |
|---|---|---|
| `NONE`（自由行走） | `WASD`/方向键移动、选种、`E`/`Space` 互动、`T` 过夜、`R` 打开重开确认 | 走近 `HouseDoor` / `RiceJar` / `PickleJar` 且距该点 `≤ 18.0` 后按 `E` → `YARD`；市场按 `E` → `MARKET`；安居归零 → `LOCKED_GAME_OVER`；按 `R` → `CONFIRM_RESTART` |
| `YARD`（院内面板） | `W/S`/滚轮选行、`D/E/F/A/X` 拨菜、`U` 修房、`P` 加工、`T` 过夜、`Esc/Q` 关闭、`R` 打开重开确认 | `Esc/Q` 或 `T` → `NONE`；过夜饿死 → `LOCKED_GAME_OVER`；按 `R` → `CONFIRM_RESTART` |
| `MARKET`（卖菜面板） | `W/S`/滚轮选行、`A/D` 调份数、`E/Space/Enter` 卖、`F` 卖全样、`Esc/Q` 关闭、`R` 打开重开确认 | `Esc/Q` → `NONE`；按 `R` → `CONFIRM_RESTART` |
| `LOCKED_GAME_OVER` | 仅 `R` 打开重开确认（其余全部忽略） | 按 `R` → `CONFIRM_RESTART`；`Enter` 确认后 → `NONE`（新局第 1 天）；`Esc` 后仍停在失败 |
| `CONFIRM_RESTART` | 仅 `Enter` 确认重开、`Esc` 取消。其余玩法键和滚轮都不生效 | `Enter` → `NONE`（新局第 1 天）；`Esc` → 回到打开前的模式，本局不变 |

### Interactions with Other Systems

- **作物与物品数据表（`crop-item-data.md`，上游）**：读取 `kind == "crop"` 列表以驱动 11 种选种与提示文案。
- **世界地图与场景切换（`world-map.md`，上游）**：读取碰撞阻挡、区域判定（`house/market/mountain/well`）并委托 Portal 切图。
- **体力与过夜结算（`stamina-day-cycle.md`，上游）**：转发 `T` 键过夜与耗体力动作反馈。
- **农耕与地力（`farming-soil.md`，下游）**：将田块 `E` 键转发至播种/收获/浇水。
- **米缸与安居度（`rice-jar-wellbeing.md`，下游）**：将 `YARD` 面板的 `D/E/F/A/X` 转发至米缸存取方法。
- **市场与动态定价（`market-pricing.md`，下游）**：将 `MARKET` 面板的 `E/F` 转发至卖菜接口。
- **余粮加工（`food-processing.md`，下游）**：只把院内面板的 `P` 转发到加工接口。`hint_text` 与 `interact` 使用同一优先级：`market > mountain > house > well > nearest_plot`。现行 `farm_world.gd` 若把水井提示排在院子前面，实现时改成这一顺序。
- **家园升级与胜负（`homestead-progression.md`，下游）**：将 `YARD` 面板的 `U` 键转发至修房升级。

## Edge Cases

- **If** 玩家长按 `T`、`E` 或 `U` 触发键盘 `echo` 事件：输入处理器过滤 `event.echo == true`，绝不连跳两天、连续卖出两批或连续修房。
- **If** 玩家在 `MARKET` 面板长按 `A`/`D`/`←`/`→` 调拟卖份数：只改拟卖份数和预览，不卖出；按住 `E` 仍只卖一次。卖出、卖空、换行或关面板时，尚未松开的调份数键立刻停止连调。
- **If** 角色同时处于多个区域交界处（如靠近水井与田块、或靠近院子与西田）：严格按 `market > mountain > house > well > nearest_plot` 固定优先级分发，且底部提示行（`hint_text`）与实际按 `E` 的行为保持 100% 一致。
- **If** 在 `MARKET` 面板卖出某作物的最后 1 份后该行消失：光标 `_panel_cursor` 自动钳位到剩余列表合法范围，`_market_sell_count` 重新同步为 `[1, available]`；若背篓已空则显示空背篓提示且按 `E/F` 安全无操作。
- **If** 在 `YARD` 面板拨空全部物品后背篓与米缸都为空：光标归 `0`，按 `D/E/A/X` 安全无操作，不越界崩溃。
- **If** 在 `YARD` 或 `MARKET` 面板打开时玩家按住 `WASD`：`W/S` 仅移动面板光标，`A/D` 仅调拨或调份数，角色在世界地图上不移动。
- **If** `is_game_over == true`：禁止打开面板、禁止移动、禁止 `E`/`T`。按 `R` 只打开确认，不立刻清档；`Esc` 后仍停在失败；`Enter` 后才重开。
- **If** 确认弹窗已打开：除 `Enter`、`Esc` 外，其余玩法键和滚轮都不生效。院内或卖菜面板若打开前已开着，保持打开前的样子。切图中按 `R` 同样先出确认。
- **If** 玩家同时按住 `W` 和 `D` 斜向走动：移动向量经归一化处理，斜向速度不超过直线速度 `player.speed`。

## Dependencies

**上游依赖**：
- `design/gdd/crop-item-data.md`（1 作物与物品数据表）— 软依赖：选种清单与提示文本。
- `design/gdd/world-map.md`（2 世界地图与场景切换）— 硬依赖：碰撞、区域判定与切图。
- `design/gdd/stamina-day-cycle.md`（5 体力与过夜结算）— 硬依赖：`T` 键过夜路由与体力反馈。

**下游依赖方**：
- `design/gdd/farming-soil.md`（6 农耕与地力）— 硬依赖：接收地块互动事件。
- `design/gdd/market-pricing.md`（9 市场与动态定价）— 硬依赖：驱动卖菜面板交互。
- `design/gdd/food-processing.md`（10 余粮加工）— 硬依赖：触发院内加工入口。
- `design/gdd/rice-jar-wellbeing.md`（8 米缸与安居度）— 硬依赖：驱动院内拨菜面板交互。
- `design/gdd/homestead-progression.md`（11 家园升级与胜负）— 软依赖：触发 `U` 键修房。

## Visual/Audio Requirements

- 像素底图角色（`player.gd`）按主移动轴（`|x| > |y|`）切换四方向行走帧（3 帧循环，8 fps），静止时停在中间帧（列 1）。
- 仅当角色距某田块中心 `< 32.0 px` 时，该地块以黄色边框（3 px）高亮，让玩家按 `E` 前一眼确认目标地块；超出该半径不高亮。
- 开面板、关面板、切图各有短音。走路本版不播脚步，角色仍靠行走帧表示在动。R 重开只在重开真正生效时播重开音；若先出现确认框，打开确认框和取消确认都不播、也不重开。细则见 `design/quick-specs/audio-bgm-2026-12-19.md`。

## Game Feel

- 单手/双手键盘即可流畅操作所有流程，无需频繁切鼠标点击；院内一键凑晚饭（`F`）与成组拨菜（`E`）保证喂饱一家四口只需 1 次按键。

## UI Requirements

- 底部 HUD 在第一次成功播种之后显示一行简洁键位提示；开局第一眼不显示这行。院内与市场面板底部各自显示该面板的完整快捷键说明（`hud-feedback.md`）。
- 屏幕下方实时显示上下文提示行（`hint_text`），明确告知「现在按 E 会做什么、花多少体力」。体力不够做当前提示对应的耗体力动作时，按 `E` 之前就要写出拒绝原因。
- **开局行动句出现/消失（不改 E/T 判定）**：新开一局或确认重开后，人在 `Spawn` 时显示「WASD 走到褐色的地里，按 E 播种。」第一次按 `R` 只开确认，不算重开生效。仅走路、仅选种、在 `Spawn` 按 E、在 `Spawn` 按 T、打开又关闭院内面板，都不结束这句。播种前关掉院内面板后，若人尚未近田，行动句回到同一句。玩家走近任一块田（距田心 `< 32`），或本局成功播下第一块地，二者先到的那一帧必须消失。近田后不得继续显示开局行动句。细则见 `design/quick-specs/opening-guidance-2026-12-19.md`。

## Cross-References

| 本文位置 | 引用系统 | 引用规则 | 来源文档 |
|---|---|---|---|
| Core Rules #3/#4 | 米缸与安居度（8） | 院内面板 `D/E/F/A/X` 拨菜与 `U` 修房键位 | `design/gdd/rice-jar-wellbeing.md` / `story-002` |
| Core Rules #4 | 市场与动态定价（9） | 卖菜面板 `W/S`、`A/D`、`E`、`F` 键位 | `design/gdd/market-pricing.md` / `story-002`, `story-004` |
| Core Rules #3 | 世界地图与场景切换（2） | 像素底图 `player.gd` 移动速度 `80` 与 Portal 触发 | `design/gdd/world-map.md` |

## Acceptance Criteria

- **GIVEN** 角色处于 `NONE` 状态且未结束本局，**WHEN** 玩家同时按住 `W` 和 `D` 移动 1 秒，**THEN** 角色沿东北方向移动的距离约等于 `player.speed × 1s`（不超过直线速度），且不超出地图边界或穿过障碍。
- **GIVEN** 角色处于 `NONE` 状态，**WHEN** 依次按下 `]`、`[`、数字键 `1`、`0`、`-`，**THEN** 当前选中作物分别正确循环切换或跳转到红苔菜（0）、大蒜（9）、南瓜（10）。
- **GIVEN** 角色走近 `HouseDoor`、`RiceJar` 或 `PickleJar`（距该点 `≤ 18.0 px`），**WHEN** 按下 `E`，**THEN** 打开 `YARD` 面板，此后按 `WASD` 不再移动角色，而是操作光标与拨菜；按 `Esc` 或 `Q` 返回 `NONE` 状态恢复移动。`Spawn` 不算这条。
- **GIVEN** 角色站在开局点 `Spawn (7,7)`，**WHEN** 查看提示并按下 `E`，**THEN** 不出现播种/浇水/收获提示、地块不高亮，且不播种、不打开 `YARD` 面板。开局行动句「WASD 走到褐色的地里，按 E 播种。」仍在。
- **GIVEN** 角色走近 `HouseDoor`、`RiceJar` 或 `PickleJar`（距该点 `≤ 18.0 px`），**WHEN** 按下 `E`，**THEN** 仍打开 `YARD` 面板。
- **GIVEN** 角色站在开局点 `Spawn (7,7)`，**WHEN** 按下 `T`，**THEN** 不过夜，天数和体力不变。开局行动句「WASD 走到褐色的地里，按 E 播种。」仍在。
- **GIVEN** 角色距某田块中心 `< 32.0 px`，**WHEN** 查看提示、高亮并按下 `E`，**THEN** 该块提示、黄色高亮与播种/浇水/收获同时生效；距中心 `≥ 32.0 px` 时三者同时不生效。
- **GIVEN** 角色站在 `Well (8,8)`，**WHEN** 按下 `E`，**THEN** 浇全田，且不出现单块地提示、不误触地块农活。
- **GIVEN** 角色站在大平镇菜市场且背篓有 3 份白菜，**WHEN** 按 `E` 打开 `MARKET` 面板，按 `D` 一次将份数调为 `2` 再按 `E`，**THEN** 精确卖出 `2` 份白菜，背篓剩余 `1` 份，面板拟卖份数自动钳位为 `1`。
- **GIVEN** 角色打开 `MARKET` 面板且当前行 `available ≥ 2`、拟卖为 `1`，**WHEN** 点一下 `D`（或 `→`），**THEN** 拟卖立刻变成 `2`，预览跟着变；再点一下 `A`（或 `←`）立刻回到 `1`。短按期间金钱、背篓份数与该作物压价状态都不变。
- **GIVEN** 角色打开 `MARKET` 面板且当前行 `available ≥ 8`、拟卖为 `1`，**WHEN** 按住 `D`（或 `→`）不放，**THEN** 按下瞬间先变成 `2`；随后有一段短暂停顿，份数停在 `2`；`0.40` 秒等待结束后第一次连调立刻发生，之后每隔 `0.08` 秒连续上升，能看到 `3`、`4`、`5` 依次出现，预览跟着变。全程不卖出。
- **GIVEN** 角色打开 `MARKET` 面板、拟卖为 `2` 且该行 `available ≥ 4`，**WHEN** 按住 `E` 至少 1 秒再松开，**THEN** 只卖出这一笔 2 份，金钱只加这一笔的预览额，该行仍剩原来的 `available - 2`，不得出现第二笔卖出。`Space`、`Enter` 同样按住不连卖。
- **GIVEN** `is_game_over == true`，**WHEN** 玩家按 `W`、`E`、`T`，**THEN** 全部被忽略无状态变化；**WHEN** 按 `R`，**THEN** 先出确认弹窗，天数不变。**WHEN** 按 `Esc`，**THEN** 仍是失败画面。**WHEN** 再按 `R` 后按 `Enter`，**THEN** 重置为第 1 天且恢复正常移动与互动。
- **GIVEN** 自由行走、院内面板、卖菜面板、切图中、失败或结局，**WHEN** 按 `R`，**THEN** 先出现确认弹窗，本局状态不变。**WHEN** 弹窗打开时按 `E`、`T`、`WASD`、`Q`、拨菜键或滚轮，**THEN** 不重开、不互动、不走路、不关原来的面板、不改选中行或份数。
- **GIVEN** 角色站在田块与院子交界区域，**WHEN** 查看 `hint_text` 并按下 `E`，**THEN** 实际执行的动作与 `hint_text` 描述完全一致，且遵守 `market > mountain > house > well > nearest_plot` 优先级。

## Open Questions

无未决问题。2026-12-17 已确认：修房永久用 `U`；加工只在院内面板按 `P`；`hint_text` 与 `interact` 都按 `market > mountain > house > well > nearest_plot`。水井保留浇全田，山上四个采集点共用一次 `forage`。2026-12-19 已确认：地块提示、高亮与按 `E` 农活共用近身半径 `32.0 px`，不再读 `interact_range` 76；院内面板仍只在走近 `HouseDoor` / `RiceJar` / `PickleJar` 时打开，半径保持 `18.0 px`。过夜与开面板同一三点，`Spawn` 按 `T` 不过夜。
