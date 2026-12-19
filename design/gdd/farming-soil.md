# 农耕与地力

> **Status**: Approved
> **Author**: user + agents
> **Last Updated**: 2026-12-19
> **Last Verified**: 2026-12-17
> **Implements Pillar**: 地会累，连作减产，换着种或让地歇一歇才拿得回满产（`design/game-brief.md` Hooks & Feature 5；无 `game-pillars.md`）

## Summary

农耕与地力系统管 15 块田的播种、浇水、生长、收获，以及每块地独立的肥力。肥力从 3 起算，上下限是 1 和 3；连着种同一种，这次收获的份数会下降，换种或让地空过完整的一夜则回升。产量只有三档：肥力 3 收 2 份，肥力 2 或 1 收 1 份。肥力 1 时收获提示这块地该歇了。

> **Quick reference** — Layer: `Feature` · Priority: `MVP` · Key deps: `移动与互动`, `作物与物品数据表`, `世界地图与场景切换`, `日程与天气`, `体力与过夜结算`
> （Category: Gameplay；本档为 `minimal` 可选 GDD；Godot `scripting` 模块参考缺失，引擎可行性未对照版本文档核验。`creative-director` / `systems-designer` 镜头未单独咨询 — Solo mode。）

## Overview

农耕与地力系统把「今天力气花在哪块地、这块地还能不能再种同一种」变成每天的选择。玩家在空地上播种、给没浇过的地浇水，过夜时长成熟；收获份数由这块地当时的肥力决定，而不是固定 2 份。15 块地一天种不完（播种每块 1 点体力，体力上限 12）。只种同一种并且收完就接着种，拿不到一直满产；换一种，或让地空过至少一个完整夜晚，肥力才回来。

## Detailed Design

### Core Rules

1. **地块**：
   - 玩法地块数固定为 `world.plot.cols × world.plot.rows` = 5 × 3 = 15。2026-12-17 已确认：像素底图合拢后也不增加块数。西田、东田只决定这 15 块摆在哪。
   - 每块地保存：`crop_index`（空为 -1）、`growth_days`、`watered`、`fertility`（1–3，开局 3）、`last_crop`（未收过为 -1）、`harvested_today`（开局 false）、`rested`（开局 false，表示歇过完整的一夜，下一次收获免去连作惩罚）。
   - 收完只清作物、生长、浇水和 `rested`。`fertility` 与 `last_crop` 留在地块上。
2. **播种**（空地、`E`，消耗 `plant` 1 点体力，并扣该作物 `seed` 文）：
   - 先同时检查体力和金钱，再改地块。任一项不够就整次拒绝，不扣另一项。
   - 只能播 `kind == "crop"`。雨天播下时 `watered = true`，晴天为 false。`growth_days = 0`。
   - 播种不改肥力、`last_crop` 和 `rested`。歇过的地种下去之后，记号留到收获。
3. **浇水**：
   - 单块：未成熟、未浇水的已种地，`water_plot` 耗 1 点体力，置 `watered = true`。已浇、已熟、空地都拒绝且不扣体力。
   - 全田：人在水井按 `E`，`water_field` 耗 2 点体力，把所有未成熟已种地标为浇过。合拢后仍保留。单块浇水也仍在。
   - 浇水不改肥力。
4. **过夜生长与休耕（过夜步骤 2）**：
   - 已种且未成熟：浇过的 `growth_days += 2`，没浇的 `+= 1`，然后 `watered = false`。`growth_days` 不超过该作物 `days`。达到 `days` 即成熟，可收获。已成熟的地块过夜不再加天数。
   - 休耕：地是空的，且 `harvested_today == false`，则 `fertility = min(3, fertility + 1)`，并置 `rested = true`。肥力已经是 3 时数字不加，但 `rested` 仍要设为 true，否则「歇过」没有记录。
   - 当天收获过的地，即使过夜时已经空着，当晚也不加肥力、也不记 `rested`。否则刚发生的连作会在睡觉时被抵消，不换种、不歇天也能一直满产。
   - 步骤 2 结束后把所有地的 `harvested_today` 清回 false。`rested` 保留到下一次收获。
   - 雨天自动浇水发生在步骤 6（日程系统），影响的是下一夜的生长，以及当天新播下的地。
5. **收获**（已成熟、`E`，不耗体力）：
   - 先算出收获后的肥力和产量，再问背篓能不能一次放下这么多份。放不下则整次拒绝：地仍成熟，肥力、`last_crop`、`rested`、背篓都不变。
   - 这次算「已恢复」，当且仅当：`last_crop < 0`，或这次作物与 `last_crop` 不同，或 `rested == true`。
   - 未恢复（连作）：`fertility = max(1, fertility - 1)`，再按新肥力给产量。这样第二次接着种同一种，就会从 3 降到 2、只收 1 份。
   - 已恢复且是换种（`last_crop >= 0` 且不同）：`fertility = min(3, fertility + 1)`，再按新肥力给产量。换种的好处体现在这一次收获上。
   - 已恢复且是第一次收获，或歇过之后仍种同一种：肥力数字先不动，按当前肥力给产量。休耕把肥力养回 3 之后，同一种可以再收 2 份。
   - 肥力结果为 1 时，收获消息里写「这块地该休耕了」。
   - 然后写入背篓（新鲜），`last_crop` 改为这次的作物，`rested = false`，`harvested_today = true`，清空作物、生长和浇水。
6. **重开**：15 块回到空地、肥力 3、`last_crop = -1`、`harvested_today = false`、`rested = false`。
7. **与现行代码的差异**：`farm_world.gd` 的收获仍把 `config.harvest.yield`（固定 2）全部加入背篓，没有肥力，也没有背篓容量检查。`_roll_day_conditions` 下雨时会把所有已种地（含已成熟）标湿。本 GDD 以 `story-005` 和背篓容量契约为准：产量改查肥力；雨只湿未成熟的已种地（与 `calendar-weather.md` 一致）。

### States and Transitions

| 状态 | 条件 | 按 E | 过夜 |
|---|---|---|---|
| `EMPTY` | `crop_index < 0` | 体力与钱都够则播种 | 若 `harvested_today` 为 false，肥力 +1（上限 3）且 `rested = true` |
| `GROWING_DRY` | 已种、未成熟、未浇 | 浇这块，-1 体力 | 生长 +1，浇水标记清除 |
| `GROWING_WET` | 已种、未成熟、已浇 | 提示已经浇过 | 生长 +2，浇水标记清除 |
| `RIPE` | `growth_days >= crop.days` | 背篓放得下则收获 | 不加生长；收获若发生在白天，当晚不休耕 |

### Interactions with Other Systems

- **移动与互动**：地块提示、黄色高亮与按 `E` 农活共用距田心 `< 32.0` 世界 px；在该半径内，地块上的 `E` 按空地 / 成熟 / 未浇 / 已浇分发。站在 `Spawn (7,7)` 不出现地块提示、不高亮、不播种。
- **作物数据**：读 `days`、`seed`、`color`、`kind`。不播种山货和加工品。
- **世界地图**：提供 15 块的位置；西田东田不改变块数。
- **日程与天气**：读 `is_rainy`。步骤 6 只把未成熟已种地标为浇过。
- **体力与过夜**：播种、单块浇、全田浇走体力预算；订阅步骤 2。
- **背篓**：收获前做容量检查；写入的是新鲜作物。
- **HUD**：每块地提供肥力数字，以及生长进度供提示行使用。刚收完、地累、休耕还要画在地块上，不能只交给黄字。

## Formulas

```
fertility 开局 = 3，此后始终为整数且 1 ≤ fertility ≤ 3
rested 开局 = false

已恢复 = (last_crop < 0) 或 (作物 ≠ last_crop) 或 (rested = true)

收获时先改肥力再查产量：
  若未恢复：
      fertility = max(1, fertility - 1)
  若已恢复 且 last_crop ≥ 0 且 作物 ≠ last_crop：
      fertility = min(3, fertility + 1)
  否则：
      fertility 不变
  产量 = 2  若 fertility = 3
       = 1  若 fertility = 2 或 1
  背篓剩余空位 < 产量 → 本次肥力、rested、背篓都不改
  否则产出该产量，rested = false，last_crop = 本次作物

过夜步骤 2，空地且 harvested_today = false：
  fertility = min(3, fertility + 1)
  rested = true

未成熟生长：
  growth_days = min(crop.days, growth_days + (2 若 watered 否则 1))
```

不会出现肥力 0 或 4，也不会出现产量 0 或负数。第一次收获走「否则」，肥力保持 3，产量 2。

示例（中间省略浇水和等待成熟，只看收获与过夜）：

1. 肥力 3，`last_crop = -1`，第一次收白菜 → 已恢复，肥力仍为 3，产量 2。当晚不休耕。
2. 不歇夜，再次收白菜 → 未恢复，肥力先降到 2，产量 1。
3. 不重种，再过一整夜（上一夜已把 `harvested_today` 清掉）→ 肥力 2→3，`rested = true`。之后再收白菜 → 已恢复，肥力保持 3，产量 2。
4. 若第 2 步之后肥力为 2、尚未歇夜时改收萝卜 → 换种，肥力先升到 3，这次产量 2。
5. 肥力已是 1 再连作 → 保持 1，产量 1，并提示休耕。歇两整夜可从 1 回到 3。

`data/config.json` 里的 `harvest.yield = 2` 只等于肥力 3 的那一档。实现时改为按上表取值，不要两套产量并存。

## Edge Cases

- **If** 体力只够播种、钱不够种子：不扣体力，地仍为空。反过来钱够、体力不够，也不扣钱。
- **If** 成熟地产量 2 份、背篓只剩 1 格：不收获，地保持成熟，肥力不变。
- **If** 收获后当晚立刻睡觉、地是空的：肥力不加，`rested` 仍为 false。下一天仍空着再睡觉，才 +1，并记 `rested`。
- **If** 肥力 3 时换种：肥力保持 3，产量 2，不惩罚多样化。
- **If** 肥力 1 时空过一夜：变为 2。再空一夜变为 3。不会变成 4。
- **If** 雨天对已成熟的地：不标浇水，收获逻辑不变。
- **If** 在已浇水的未成熟地上再按 E：提示等待，不扣体力。
- **If** 游戏已经失败：播种、浇水、收获都拒绝，过夜步骤 2 也不再跑（步骤 3 已中断流水线）。
- **If** 地块索引越界：拒绝，不改任何地。

## Dependencies

**上游**：

- `design/gdd/crop-item-data.md`（1）— 硬依赖：天数、种子价、是否可种。
- `design/gdd/world-map.md`（2）— 硬依赖：15 块的位置与西田/东田只是分区。
- `design/gdd/calendar-weather.md`（3）— 硬依赖：雨天播种即湿、步骤 6 湿润未成熟地。
- `design/gdd/movement-interaction.md`（4）— 硬依赖：地块 `E` 与水井 `E`。
- `design/gdd/stamina-day-cycle.md`（5）— 硬依赖：体力与过夜步骤 2。
- `design/gdd/basket-inventory.md`（7）— 硬依赖：收获容量；放不下就整次取消。

**下游**：

- `design/gdd/hud-feedback.md`（12）— 读取肥力数字与生长进度。

加工品、山货、市场价格都不读肥力。

## Tuning Knobs

| 键 | 默认 | 作用 |
|---|---:|---|
| `world.plot.cols` / `rows` | 5 / 3 | 地块总数，必须仍是 15，除非另行改体力预算 |
| `day.action_costs.plant` | 1 | 播种 |
| `day.action_costs.water_plot` | 1 | 单块浇水 |
| `day.action_costs.water_field` | 2 | 全田浇水 |
| `harvest.growth_watered_days` | 2 | 浇过水的一夜生长 |
| `harvest.growth_dry_days` | 1 | 没浇水的一夜生长 |
| `soil.fertility_start` / `max` | 3 / 3 | 开局与上限 |
| `soil.fertility_min` | 1 | 下限 |
| `soil.yield_by_fertility` | `{3: 2, 2: 1, 1: 1}` | 产量表 |

`story-005` 把 2/1/1 定为初始曲线。改表可以，但不能让三档都变成 2，否则连作没有后果。

## Visual/Audio Requirements

- 每块地始终画出肥力数字 1、2 或 3，不单靠土色。肥力 3 土色较深，2 居中，1 较浅，并在数字旁标「休」。数字是核对用的，不能再当地力日子的唯一读法。
- 已浇水用现有湿土色或水点区分，和肥力数字分开，避免「湿」和「肥」用同一种深浅。浇水不得冒充地累或休耕。
- 作物生长期用数据表的 `color` 区分种类。成熟状态要和未成熟分得开（例如亮一圈或写「可收」）。
- 玩家不走近、不读黄字时，扫一眼这块地应能读出：空地、刚种、生长、可收、刚收完、地累、休耕，以及收获次日「空着还没歇成」。作物阶段与地力日子可以叠在同一块地上，两层都要读得出来。细则见 `design/quick-specs/plot-feel-2026-12-19.md`；画法见 `design/art/plot-feel-visual-2026-12-19.md`。
- 刚收完不得回到与开局空地无差别的空土。黄字「收获了…」和底栏背篓可以继续报份数，但不能是唯一痕迹。
- 播种、浇水、收获、挑井水成功时各有短音；失败或拒绝不播对应成功音。没体力拒绝时有拒绝音，画面提示仍在。关键结果仍靠画面。细则见 `design/quick-specs/audio-bgm-2026-12-19.md`。

## Game Feel

连作的惩罚要落在这一次收获的份数上，玩家才知道换种有用。只把土色变一变、份数却永远是 2，地力就等于没有。休息一整夜再种，应该能把肥力养回来，休息本身也是一种做法，不是只能换作物。收完、地累了、歇过了，都要留在这块地上，不能只变成黄字和地角数字。

## UI Requirements

距田心 `< 32.0` 世界 px 时，提示、高亮与按 `E` 农活同时生效，上下文提示写出：空地则「播种某作物，-1 体力，-N 文，这块地肥力 X」；未浇则「浇水 -1 体力」；已浇则「已浇，生长 a/b」；成熟则「收获，肥力将变为 Y，可得 Z 份」。距田心 `≥ 32.0` 时三者同时不生效。站在 `Spawn (7,7)` 不出现地块提示、不高亮、不播种。肥力 1 的收获消息含「这块地该休耕了」。地图上的数字规格见 `hud-feedback.md`。

## Cross-References

| 本文位置 | 引用系统 | 引用规则 | 来源 |
|---|---|---|---|
| Core Rules #4 | 体力过夜（5） | 生长在步骤 2；浇水 +2 / 干燥 +1 | `stamina-day-cycle.md` / `story-001` |
| Core Rules #4 | 日程（3） | 雨天只湿未成熟的已种地；雨天播种即湿 | `calendar-weather.md` |
| Core Rules #5 | 背篓（7） | 容量不够则整次不收获 | `basket-inventory.md` |
| Core Rules #1 | 世界地图（2） | 玩法地块 15；西田东田是分区 | `world-map.md` / `data/config.json` |
| Formulas | Story 005 | 肥力 3/2/1 对应产量 2/1/1；空夜 +1 | `story-005-soil.md` |
| Core Rules #2 | 体力（5） | 15 块各种一次要 15 点体力，超过每日 12 | `stamina-day-cycle.md` |

## Acceptance Criteria

- **GIVEN** 一块肥力 3、`last_crop = -1` 的成熟白菜，背篓有空位，**WHEN** 收获，**THEN** 背篓白菜 +2，肥力仍为 3，`last_crop` 为白菜，`harvested_today` 为 true。
- **GIVEN** 上一则之后当晚过夜，地是空的，**WHEN** 步骤 2 结束，**THEN** 肥力仍为 3。
- **GIVEN** 肥力 3 且 `last_crop` 已是白菜，**WHEN** 再收获白菜，**THEN** 只获得 1 份，肥力变为 2。
- **GIVEN** 肥力 2 且 `last_crop` 是白菜，**WHEN** 收获萝卜，**THEN** 获得 2 份，肥力变为 3。
- **GIVEN** 肥力 1 且再次收获同一种，**WHEN** 收获成功，**THEN** 获得 1 份，肥力仍为 1，消息含「这块地该休耕了」。
- **GIVEN** 收获使肥力从 3 降到 2 的那天已经睡过（`harvested_today` 已清除），地仍空，**WHEN** 再过一夜，**THEN** 肥力变为 3 且 `rested` 为 true；此后收获同一种白菜得到 2 份，肥力仍为 3。
- **GIVEN** 产量应为 2、背篓只剩 1 个空位，**WHEN** 对成熟地按 E，**THEN** 背篓不变，地仍成熟，肥力与 `last_crop` 不变。
- **GIVEN** 金钱少于种子价或体力为 0，**WHEN** 对空地播种，**THEN** 地仍为空，金钱和体力都不变。
- **GIVEN** 未浇水的未成熟作物 `days` 需求为 4、`growth_days` 为 0，**WHEN** 连过 4 个不下雨的夜且从不浇水，**THEN** 第 4 夜后成熟（每晚 +1）。若第一夜前浇过水，则该夜 +2。
- **GIVEN** 15 块都种同一种且从不换种、也不留出完整空夜，**WHEN** 每块经历两次收获，**THEN** 第二次每块只收 1 份，不能仍是 2 份。中间若插入完整空夜，则该块可以按休耕规则再收 2 份，这不算「一直连作」。
- **GIVEN** 角色距某田块中心 `< 32.0` 世界 px，**WHEN** 查看提示、高亮并按下 `E`，**THEN** 该块提示、黄色高亮与播种/浇水/收获同时生效；距中心 `≥ 32.0` 时三者同时不生效。
- **GIVEN** 角色站在开局点 `Spawn (7,7)`，**WHEN** 查看提示并按下 `E`，**THEN** 不出现地块提示、地块不高亮、不播种。
- **GIVEN** 一块地刚收获成功，**WHEN** 黄字消失后不按键看这块地，**THEN** 地上仍能看出今天刚收过，且与从未种过的空地不是同一副样子。份数仍可由背篓核对。
- **GIVEN** 一块地肥力已降到 2 或 1，**WHEN** 不按键看地图，**THEN** 不读地角数字也能看出这块比肥力 3 的地累；精确档仍读数字，肥力 1 仍标「休」。
- **GIVEN** 一块地空过完整可休耕夜且 `rested` 为 true，**WHEN** 不按键看这块地，**THEN** 地上能看出歇过，且与刚收完、与收获次日还没歇成分得开。

## Open Questions

无未决问题。2026-12-17 已确认：地块维持 15；水井保留浇全田。生长与休耕在过夜第 2 步，雨天湿润在第 6 步，该 7 步顺序已是最终契约。
