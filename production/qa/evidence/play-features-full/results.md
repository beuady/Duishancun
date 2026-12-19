# 跑图体验合回完整实机验收

- 分支：`dev/1.0.0`
- 基线提交：`692393d`
- 引擎：Godot 4.7.2，视口 1280×720
- 日期：2026-12-19
- 证据目录：`production/qa/evidence/play-features-full/`
- 探针日志：`probe-log.txt`

把 Main 作为 `current_scene` 启动，保证 `PlotOverlay` 能调用 `draw_plots`。截图前等到地块覆盖层画完。窗口实机跑图。同一状态只截一次。36 张 PNG 的 SHA-256 互不相同。探针结束行：`unique_shots=36 failed=false`。

未改玩法数值，也未改游戏代码。画面上能看到深色土块、肥力数字 3、浇水蓝点，以及刚种、生长中、可收三阶段作物。

## 截图

| 文件 | 内容 | 对应项 |
|---|---|---|
| `01-spawn-empty.png` | 开局站在 Spawn。空地无作物，肥力数字 3；最南排整格露在底栏上沿之上。老瓦房原色。无播种提示 | 功能 1 空地、功能 2、功能 6、修复 1 |
| `02-spawn-e.png` | 站在 Spawn 按 E。未播种、未开院内面板 | 功能 2 |
| `03-spawn-t.png` | 站在 Spawn 按 T。仍是第 1 天、体力 12/12 | 功能 2 |
| `04-plot-near.png` | 站在西田南排田心。黄色高亮与播种提示同时出现 | 功能 2 |
| `05-plot-inside-31.png` | 距田心 31.5。仍高亮，提示播种 | 功能 2 |
| `06-plot-edge-32.png` | 距田心正好 32.0。无高亮、无农活提示 | 功能 2 |
| `07-planted-sprout.png` | 南排白菜刚种，地上是小嫩芽，浇水蓝点和肥力 3 仍在 | 功能 1 |
| `08-growing.png` | 第 2 天白菜进入生长中，叶丛大于刚种，肥力 3 仍在 | 功能 1 |
| `09-ripe-west-south.png` | 第 3 天站在西田南排。白菜成熟可收，株型更大并带明黄标记；最南排完整可见 | 功能 1、修复 1 |
| `10-east-south.png` | 站在东田南排。可收白菜、肥力 3 完整露在底栏上方 | 功能 1、修复 1 |
| `11-harvested.png` | 收获西田南排后该地立刻回到空地，东田南排白菜仍在 | 功能 1 |
| `13-farm-yellow-before-market.png` | 家园黄字「选种：萝卜……」仍在 | 功能 3 切前 |
| `14-market-first-frame.png` | 进菜市场第一帧，无上一张图黄字；右上可见价牌 | 功能 3、功能 4 |
| `15-market-board-vendor.png` | 菜市场中段可见木制价牌与摊后无名摊主，无对话气泡、无名称牌 | 功能 4 |
| `16-near-vendor-e.png` | 走近摊主按 E，不打开对话或卖菜面板 | 功能 4 |
| `17-sellpoint-panel.png` | 站在 SellPoint 按 E 打开原有卖菜面板 | 功能 4 |
| `18-market-yellow-before-return.png` | 菜市场黄字「卖出白菜 × 1……」仍在 | 功能 3 切前 |
| `19-farm-return-no-yellow.png` | 从菜市场回家第一帧，无上一张图黄字 | 功能 3 |
| `20-farm-yellow-before-mountain.png` | 家园黄字「选种：大扁豆……」仍在 | 功能 3 切前 |
| `21-mountain-first-frame.png` | 上堆山第一帧，无上一张图黄字，画面可见山脊 | 功能 3、功能 5 |
| `22-mountain-ridge.png` | 山道中段可见连续山崖山脊 | 功能 5 |
| `23-forage-bamboo-01.png` | Forage_Bamboo_01 同类山货外观 | 功能 5 |
| `24-forage-bamboo-02.png` | Forage_Bamboo_02 同一山货外观 | 功能 5 |
| `25-forage-drywood-01.png` | Forage_DryWood_01 同一山货外观 | 功能 5 |
| `26-forage-drywood-02.png` | Forage_DryWood_02 同一山货外观 | 功能 5 |
| `27-forage-first.png` | 在 Forage_Bamboo_01 按 E，体力 12→9，山货 0→1 | 功能 5 |
| `28-forage-second-shared.png` | 再到 Forage_DryWood_02 按 E，仍走同一次 forage，体力 9→6，山货 1→2 | 功能 5 |
| `29-farm-from-mountain-no-yellow.png` | 从堆山回家第一帧，无上一张图黄字 | 功能 3 |
| `30-yard-cursor-stock.png` | HouseDoor 按 E 打开院内面板。白菜行背篓为 0，光标落在有货的糙米行 | 修复 2、HouseDoor 开面板 |
| `31-hud-short.png` | 米缸 0/4，底栏写差 4 份、今晚会掉 28 安居 | 修复 3 |
| `32-yard-short.png` | 院内面板写今晚需 4 份、还差 4 份、今晚会掉 28 安居 | 修复 3 |
| `33-housedoor-overnight.png` | 走近 HouseDoor 按 T，进入第 4 天；缺 4 份实扣 28 安居，41→13 | 修复 3、HouseDoor 过夜 |
| `34-stage2-yard.png` | 修院后换成木篱笆院落合成图，modulate 为白色 | 功能 6 |
| `35-stage3-brick.png` | 红砖楼后换成两层红砖院落合成图，modulate 为白色 | 功能 6 |
| `36-stage3-housedoor-panel.png` | 红砖楼后走近 HouseDoor 仍可开院内面板 | HouseDoor 开面板 |
| `37-stage3-spawn-e.png` | 红砖楼后站在 Spawn 按 E 不开面板，按 T 不过夜 | 功能 2、功能 6 |

编号跳过 `12`，不影响对照。

## 结论

| 项 | 结论 | 依据 |
|---|---|---|
| 功能 1 空地、刚种、生长中、可收、收获后清空；肥力数字和浇水蓝点仍在 | 通过 | `01` 空地肥力 3；`07` 嫩芽+蓝点+肥力 3；`08` 生长中；`09` 可收明黄标记；`11` 收获后西田南排回到空地 |
| 功能 2 近身半径 32；Spawn 按 E 不开面板、不播种；Spawn 按 T 不过夜 | 通过 | `01`–`03`；`04`–`05` 距 `< 32` 有高亮和播种提示；`06` 距 `32.000` 无高亮、无农活提示。日志 `nearest=-1` |
| 功能 3 家园进菜市场/上山、以及返回家园的第一帧，都没有上一张图的黄字 | 通过 | `14`、`19`、`21`、`29`；日志 `msg='' left=0.00` |
| 功能 4 菜市场价牌和无交互摊主 | 通过 | `15` 价牌与摊主同框；`16` 走近摊主按 E 面板关闭；`17` SellPoint 仍开卖菜面板 |
| 功能 5 堆山坡脊，四个采集点外观同类 | 通过 | `21`–`22` 可见山脊；`23`–`26` 四点均为 `forage_hill_goods_24x20.png`；`27`–`28` 两点先后按 E 仍走同一次 forage |
| 功能 6 开局老瓦房原色，修院和红砖楼换成真实院落图，不用 modulate 染色 | 通过 | `01` 用 `house_01.png`；`34` 用 `house_stage2_yard.png`；`35` 用 `house_stage3_yard.png`；三阶段 `modulate` 均为白色 |
| 修复 1 开局及站在西田、东田南排时，最南排整格露在底栏上方 | 通过 | `01` 南排底边 `621`，底栏上沿 `624`；`09`、`10` 站南排时南排底边 `330` |
| 修复 2 院内光标默认落在背篓有货的第一行 | 通过 | `30`；日志 `cursor=1 first_basket=1`，画面高亮糙米行 |
| 修复 3 米缸不够时写清还差几份、会掉多少安居 | 通过 | `31`–`32` 写差 4 份、今晚会掉 28 安居；`33` 过夜安居 41→13，实扣 28 |
| HouseDoor 可开面板并过夜 | 通过 | `30` 打开院内面板；`33` 进入第 4 天 |

本次未发现需要改代码的缺陷。
