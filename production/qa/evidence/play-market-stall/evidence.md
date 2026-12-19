# 功能 4 实机验收：菜市场价牌与无交互背景摊主

> **分支**: `play/market-stall`
> **基线**: `916e90f`
> **Date**: 2026-12-19
> **Build**: Godot 4.7.2，`/Applications/Godot.app/Contents/MacOS/Godot --path . --windowed --resolution 1280x720`
> **Evidence folder**: `production/qa/evidence/play-market-stall/`
> **Probe log**: `production/qa/evidence/play-market-stall/probe-log.txt`

窗口实机验证（1280×720）。同一状态只保留一张截图。

## 截图

| 文件 | 内容 | 对应 AC |
|---|---|---|
| `01-market-board-vendor.png` | 进入菜市场后站在中轴通道：可见木制价牌与摊后无名摊主；无对话气泡、无名称牌、无摊主互动提示 | AC-4.1、AC-4.4 |
| `02-sellpoint-panel.png` | 站在 `SellPoint (344, 200)` 按 `E` 打开原有卖菜面板，白菜单价 7 文 | AC-4.2 |
| `03-after-sell-price-drop.png` | 卖出白菜 × 1 入账 7 文，下份变为 6 文，存钱 50→57 | AC-4.2 |
| `04-market-day-panel.png` | 第 3 天赶集日面板标题 `【今日赶集 1.6x！】`，热销白菜单价 11 文（基础价 7 文） | AC-4.2 |
| `05-near-vendor-no-panel.png` | 走近摊位前按 `E`，不打开对话/买种子/卖菜面板，仅提示走近互动点 | AC-4.3 |

## AC 结论

| AC | 结论 | 依据 |
|---|---|---|
| AC-4.1 进入菜市场可见价牌与一位无名摊主，摊主无对话气泡、无名称牌、无独立交互提示 | 通过 | 截图 `01`；场景节点 `Props/price_board_22_11`、`Props/stall_vendor_23_9` 无子节点；Marker 仍为原来 5 个 |
| AC-4.2 走到卖菜点按 `E` 仍正常卖菜，压价与赶集日规则不变 | 通过 | 截图 `02`–`04`；白菜比率 1000→920，单价 7→6；第 3 天赶集热销单价 11 文 |
| AC-4.3 菜市场内不存在买种子入口或对话面板 | 通过 | 截图 `05`；靠近摊主按 `E` 后面板保持关闭，消息为「走近农田、堆山、水井、我家或大平镇菜市场再按 E。」 |
| AC-4.4 价牌位置、摊主立绘与非交互约束符合视觉规格 §2 | 通过 | 价牌在 `SellPoint` 东北侧 `(360, 176)`，约 24×28 世界 px，不挡中轴通道；摊主在北排摊位后方 `(368, 148)`，复用 `chara_6` 正面 16×20 单帧，无碰撞 |

## 实机记录

- 价牌、摊主均无 `StaticBody2D` 碰撞；从通道向东走到 `SellPoint` 后 `zone=market`。
- 未改 `farm_world.gd`、`market_stall.gd`、`price_board.gd`、`map_router.gd` 与卖菜数值。
- 未新增买种子、对话或好感。
