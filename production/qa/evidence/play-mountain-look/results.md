# 功能 5 实机验收：堆山坡脊与四个同类采集点

- 分支：`play/mountain-look`
- 基线：`916e90f`
- 引擎：Godot 4.7.2，视口 1280×720
- 日期：2026-12-19

## 截图

| 文件 | 内容 | 对应 AC |
|---|---|---|
| `01-mountain-entrance.png` | 从农田北口进入堆山后，南口土路接山道，画面可见连续山脊 | AC-5.1、山道衔接 |
| `02-ridge-stairs.png` | 中段东西向山崖山脊，山道石阶穿过坡坎，通行不断 | AC-5.1、AC-5.4 |
| `03-forage-bamboo-01.png` | `Forage_Bamboo_01` 同类山货锚点，近身提示采集 | AC-5.2、AC-5.4 |
| `04-forage-bamboo-02.png` | `Forage_Bamboo_02` 同一山货锚点外观 | AC-5.2、AC-5.4 |
| `05-forage-drywood-01.png` | `Forage_DryWood_01` 同一山货锚点外观 | AC-5.2、AC-5.4 |
| `06-forage-drywood-02.png` | `Forage_DryWood_02` 同一山货锚点外观 | AC-5.2、AC-5.4 |
| `07-forage-first.png` | 在 `Forage_Bamboo_01` 按 E，体力 12→9，山货 0→1 | AC-5.3 |
| `08-forage-second-shared.png` | 再到 `Forage_DryWood_02` 按 E，仍走同一次 `forage`，体力 9→6，山货 1→2 | AC-5.3 |

同一状态只截一次。日志见 `probe-log.txt`。

## AC 结论

| AC | 结论 | 依据 |
|---|---|---|
| AC-5.1 上坡与山脊 | 通过 | 进山画面与山道石阶画面均可连续追踪东西向山崖山脊；Ground 不再残留旧补丁瓦 `53,15` |
| AC-5.2 四个同类采集点 | 通过 | 四点坐标未改，均放置同一张 `forage_anchor_24x20.png` |
| AC-5.3 共用一次 forage | 通过 | 四点均判定为 `mountain`；两点先后按 E 都进入同一个 `forage()`，共用体力与背篓，未拆成每点独立次数 |
| AC-5.4 视觉规格 §3 | 通过 | 山崖/台阶瓦片构成连续山脊；四点地面同为深色山坡草地；山货锚点约 24×20 世界 px |

## 实机记录

- 农田北口进山落点 `(248, 368)`，偏差 `0.0`
- 沿第 15 列山道向北走过两道山脊石阶，到达 `y≈161`
- 山顶、出口与四个采集点均可站上，漂移 `0.0`
- 山涧水潭仍为 15 格水面瓦，未改碰撞
