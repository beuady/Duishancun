# 功能 2 实机验收：地块近身半径 32 与院内三点

> **Date**: 2026-12-19
> **Branch**: `play/interact-range`
> **Build**: Godot 4.7.2，`/Applications/Godot.app/Contents/MacOS/Godot --path . --windowed --resolution 1280x720`
> **Evidence folder**: `production/qa/evidence/play-interact-range/`
> **Probe log**: `probe-log.txt`

窗口 1280×720 实机跑图。同一状态只截一次。探针日志 `failed=0`。

## 截图

| 文件 | 内容 | 对应 AC |
|---|---|---|
| `01-spawn.png` | 开局站在 `Spawn (7,7)`。无播种/浇水/收获提示，地块无黄色高亮 | AC-2.1 |
| `02-spawn-e.png` | 站在 Spawn 按 E。未播种、未开院内面板，提示走近后再按 E | AC-2.2 |
| `03-spawn-t.png` | 站在 Spawn 按 T。仍是第 1 天、体力 12/12，提示须走近屋门、米缸或腌菜缸 | Spawn 不过夜 |
| `04-housedoor-stand.png` | 走近 HouseDoor。提示为院内拨菜/过夜，无农活提示，地块不高亮 | AC-2.4 |
| `05-housedoor-panel.png` | HouseDoor 按 E 打开院内面板 | AC-2.3 |
| `04-ricejar-stand.png` | 走近 RiceJar。无农活提示，地块不高亮 | AC-2.4 |
| `05-ricejar-panel.png` | RiceJar 按 E 打开院内面板 | AC-2.3 |
| `04-picklejar-stand.png` | 走近 PickleJar。无农活提示，地块不高亮 | AC-2.4 |
| `05-picklejar-panel.png` | PickleJar 按 E 只开院内面板，体力仍 12/12，未直接加工 | AC-2.3 |
| `06-plot-near.png` | 站在西田北排田心。黄色高亮与「按 E 播种 白菜」同时出现 | AC-2.5 |
| `07-plot-planted.png` | 该块按 E 播下白菜，体力 12→11，存钱 50→47 | AC-2.5 |
| `08-plot-inside-31.png` | 距田心 31.5。仍高亮，提示浇水 | AC-2.5 |
| `09-plot-edge-32.png` | 距田心正好 32.0。无高亮、无农活提示 | AC-2.5、AC-2.7 |
| `10-well.png` | 站在水井。提示挑井水浇透全田，无单块地提示、无高亮 | AC-2.6 |
| `11-well-e.png` | 水井按 E 浇透 1 块田，体力 11→9，未误触单块农活 | AC-2.6 |
| `12-overnight-housedoor.png` | 走近 HouseDoor 按 T，进入第 2 天，体力回满 | 三点过夜 |
| `12-overnight-ricejar.png` | 走近 RiceJar 按 T，进入第 2 天，体力回满 | 三点过夜 |
| `12-overnight-picklejar.png` | 走近 PickleJar 按 T，进入第 2 天，体力回满 | 三点过夜 |

## AC 结论

| AC | 结论 | 依据 |
|---|---|---|
| AC-2.1 开局 Spawn 无地块提示、不高亮 | 通过 | `01-spawn.png`：人在出生点，田块无黄框，底部无播种/浇水/收获提示。日志 `nearest=-1 dist=50.596 hint=''` |
| AC-2.2 Spawn 按 E 不播种、不开院内面板 | 通过 | `02-spawn-e.png`：15 块仍空，面板未开，体力与存钱不变 |
| AC-2.3 走近 HouseDoor / RiceJar / PickleJar 按 E 开院内面板；PickleJar 不直接加工 | 通过 | `05-housedoor-panel.png`、`05-ricejar-panel.png`、`05-picklejar-panel.png` 均为「自家院内 · 米缸拨菜、余粮加工与修房」。PickleJar 按 E 后体力仍 12/12 |
| AC-2.4 站在三点无农活提示，按 E 不农活 | 通过 | 三张 stand 图提示均为院内拨菜/过夜。按 E 后空地仍 15 块 |
| AC-2.5 距田心 `< 32.0` 提示、高亮、按 E 同时生效；`≥ 32.0` 同时不生效 | 通过 | `06-plot-near.png` 与 `08-plot-inside-31.png` 有黄框和农活提示；`07-plot-planted.png` 播种成功；`09-plot-edge-32.png` 距 32.000 无黄框、无农活提示 |
| AC-2.6 站在 Well 按 E 浇全田，不误触地块农活 | 通过 | Well 标记距最近田心 32.000。实机站位被井碰撞推到距田心 34.041，仍 `≥ 32`。`10-well.png` 提示浇透全田且无黄框；`11-well-e.png` 浇透已种地，作物仍在 |
| AC-2.7 地块判定不再读取 interact_range 76 | 通过 | `FarmWorld.nearest_plot_index()` 使用 `PLOT_INTERACT_RANGE = 32.0`。Spawn 距田心 50.596，旧 76 会命中，现在不命中。`data/config.json` 的 76 未改，地块路径不再读取 |
| Spawn 按 T 不过夜 | 通过 | `03-spawn-t.png`：第 1 天、体力 12/12 |
| 走近三点按 T 能过夜 | 通过 | 三张 overnight 图均为第 2 天、体力 12/12 |

## 实现要点

- 提示、黄色高亮、按 E 农活共用 `FarmWorld.nearest_plot_index()`，半径 `< 32.0`。
- 院内开面板与过夜只认 `HouseDoor` / `RiceJar` / `PickleJar`，半径 `≤ 18.0`。`HOUSE_MARKERS` 不再包含 `HouseUpgradeOrigin`。
- 互动优先级仍是 `market > mountain > house > well > nearest_plot`。
- 未改核心数值。未做作物三阶段、切图清黄字、菜市场、堆山、房子外观、南排镜头、院内光标、米缸警示。
