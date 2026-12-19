# 第一波跑图合回实机验收：功能 2 / 4 / 5 与 Art Girl 资产改接

> **Date**: 2026-12-19
> **Branch**: `dev/1.0.0`
> **Build**: Godot 4.7.2，`/Applications/Godot.app/Contents/MacOS/Godot --path . --windowed --resolution 1280x720`
> **Evidence folder**: `production/qa/evidence/play-wave1-merge/`
> **Probe log**: `probe-log.txt`

窗口 1280×720 实机跑图。同一状态只截一次。探针日志 `failed=0`。

合入顺序：`play/interact-range` → `play/market-stall` → `play/mountain-look`。合完后菜市场改接 `market_price_board_24x28.png` 与 `vendor_front_16x20.png`，堆山四个采集点改接 `forage_hill_goods_24x20.png`。分支带来的 `price_board_24x28.png`、`stall_vendor_front_16x20.png`、`forage_anchor_24x20.png` 及其 `.import` 已删除。价牌、摊主、采集点坐标与交互保持合入后的现状。未改房子外观接线，未改玩法数值。采集仍走同一次 `forage()`，体力不够才拒绝。

## 截图

| 文件 | 内容 | 对应项 |
|---|---|---|
| `01-spawn.png` | 开局站在 Spawn。无播种/浇水/收获提示，地块无黄色高亮 | 功能 2 |
| `02-spawn-e.png` | 站在 Spawn 按 E。未播种、未开院内面板 | 功能 2 |
| `03-spawn-t.png` | 站在 Spawn 按 T。仍是第 1 天、体力 12/12 | 功能 2 |
| `04-housedoor-panel.png` | 走近 HouseDoor 按 E 打开院内面板 | 功能 2 |
| `05-ricejar-panel.png` | 走近 RiceJar 按 E 打开院内面板 | 功能 2 |
| `06-picklejar-panel.png` | 走近 PickleJar 按 E 只开院内面板 | 功能 2 |
| `07-plot-near.png` | 站在西田北排田心。黄色高亮与播种提示同时出现 | 功能 2 |
| `08-plot-planted.png` | 该块按 E 播下白菜，体力 12→11 | 功能 2 |
| `09-plot-inside-31.png` | 距田心 31.5。仍高亮，提示浇水 | 功能 2 |
| `10-plot-edge-32.png` | 距田心正好 32.0。无高亮、无农活提示 | 功能 2 |
| `11-overnight-housedoor.png` | 走近 HouseDoor 按 T，进入第 2 天，体力回满 | 功能 2 |
| `12-overnight-ricejar.png` | 走近 RiceJar 按 T，进入第 2 天，体力回满 | 功能 2 |
| `13-overnight-picklejar.png` | 走近 PickleJar 按 T，进入第 2 天，体力回满 | 功能 2 |
| `14-market-board-vendor.png` | 菜市场可见 Art Girl 价牌与摊后无名摊主 | 功能 4 |
| `15-sellpoint-panel.png` | 站在 SellPoint 按 E 打开原有卖菜面板 | 功能 4 |
| `16-after-sell.png` | 卖出糙米 × 1，存钱 50→67，下份单价下降 | 功能 4 |
| `17-near-vendor-no-panel.png` | 走近摊主按 E，无对话、无种子面板、无卖菜面板 | 功能 4 |
| `18-mountain-entrance.png` | 从农田北口进入堆山，可见连续山脊 | 功能 5 |
| `19-ridge-stairs.png` | 中段山崖山脊，山道石阶穿过坡坎 | 功能 5 |
| `20-forage-bamboo-01.png` | Forage_Bamboo_01 使用同一张山货图 | 功能 5 |
| `21-forage-bamboo-02.png` | Forage_Bamboo_02 使用同一张山货图 | 功能 5 |
| `22-forage-drywood-01.png` | Forage_DryWood_01 使用同一张山货图 | 功能 5 |
| `23-forage-drywood-02.png` | Forage_DryWood_02 使用同一张山货图 | 功能 5 |
| `24-forage-first.png` | 在 Forage_Bamboo_01 按 E，体力 12→9，山货 0→1 | 功能 5 |
| `25-forage-second-shared.png` | 再到 Forage_DryWood_02 按 E，仍走同一次 forage，体力 9→6，山货 1→2 | 功能 5 |

## 结论

| 项 | 结论 | 依据 |
|---|---|---|
| 功能 2：Spawn 不开面板、不种植、按 T 不过夜 | 通过 | `01`–`03`；日志 nearest=-1、空地仍 15、天数仍 1 |
| 功能 2：走近屋门/米缸/腌菜缸可开面板并过夜 | 通过 | `04`–`06` 开院内面板；`11`–`13` 均进入第 2 天 |
| 功能 2：地块提示与农活半径 32 | 通过 | `07`–`10`；`< 32` 提示并播种，`= 32` 无提示；`PLOT_INTERACT_RANGE=32`，配置 76 未改 |
| 功能 4：价牌和摊主可见 | 通过 | `14`；节点坐标仍为 `(360, 176)` / `(368, 148)`，贴图为 Art Girl 资产 |
| 功能 4：走近 SellPoint 能卖菜 | 通过 | `15`–`16`；卖出糙米入账 17 文 |
| 功能 4：走近摊主按 E 无对话、无种子面板 | 通过 | `17`；面板保持关闭 |
| 功能 5：堆山能看出山脊和石阶 | 通过 | `18`–`19` |
| 功能 5：四个采集点用同一张山货图 | 通过 | `20`–`23`；四点贴图均为 `forage_hill_goods_24x20.png`，坐标未改 |
| 功能 5：两点先后按 E 仍走同一次 forage | 通过 | `24`–`25`；体力按 −3 递减，山货按 +1 递增，未改成每天只能采一次 |

## 实机记录

- 视口与窗口均为 1280×720。
- 重复图 `price_board_24x28.png`、`stall_vendor_front_16x20.png`、`forage_anchor_24x20.png` 已不在工程内。
- 未做功能 1、3、6，未做南排镜头、院内光标、米缸缺粮提示。
