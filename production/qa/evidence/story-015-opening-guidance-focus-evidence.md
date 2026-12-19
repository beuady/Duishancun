# Story 015 验收签收：开局视觉焦点：西田北排描边与向下箭头

> **Story**: `production/epics/duishancun/story-015-opening-guidance-focus.md`
> **Type**: Visual/Feel
> **Evidence folder**: `production/qa/evidence/opening-guidance/`
> **Stamp**: `production/qa/evidence/opening-guidance/stamp.txt`
> **Build**: Godot 4.7.2，窗口 1280×720，zoom 3，提交 `598bd9d` 之后独立重拍

## 截图

| 文件 | 内容 | 对应 AC |
|---|---|---|
| `opening-guidance/01-spawn.png` | 开局站在 `Spawn`，西田北排 `(6, 10)` 与 `(8, 10)` 暖金描边、草地格 `(5, 10)` 向下箭头、一条行动句 | AC-V1、AC-V2、AC-V3、AC-V4、AC-V10、AC-V12、AC-V13、AC-V14 |
| `opening-guidance/01-spawn-breath-a.png` | 开局机位慢呼吸第一帧，描边与箭头较暗，alpha `0.7003` | AC-V15 |
| `opening-guidance/01-spawn-breath-b.png` | 开局机位慢呼吸第二帧，间隔 `698` ms，alpha `0.9931`，位置与线宽不变 | AC-V15 |
| `opening-guidance/04-wasd-before-plot.png` | 从 `Spawn` 向下走出一步到 `(120, 124)`，距最近田心 `46.819`，描边、箭头、行动句仍在 | AC-V16 |
| `opening-guidance/02-spawn-e.png` | 站在 `Spawn` 按 E，拒绝短消息出现，描边与箭头仍在，未播种、未开面板 | AC-V19 |
| `opening-guidance/03-spawn-t.png` | 站在 `Spawn` 按 T，拒绝短消息出现，天数仍第 1 天，描边与箭头仍在 | AC-V19 |
| `opening-guidance/08-after-r.png` | 按 R 重开后回到 `Spawn`，开局焦点再次成立 | AC-V20 |
| `opening-guidance/09-after-r-spawn-e.png` | 按 R 之后仍站在 `Spawn` 按 E，描边与箭头仍在 | AC-V20 |
| `opening-guidance/10-after-r-spawn-t.png` | 按 R 之后仍站在 `Spawn` 按 T，描边与箭头仍在 | AC-V20 |

旧图 `02`、`03`、`08`、`09`、`10` 拍于 story 014 收口前，当时没有描边和箭头，本故事不沿用。实现代理在 `598bd9d` 之前拍的 `01`、`04` 与呼吸帧也不沿用。本目录上述九张均为本次独立实机重拍。

## AC 结论（独立实机核对）

| AC | 结论 | 依据 |
|---|---|---|
| AC-V1 开局第一眼焦点齐全 | 通过 | `01-spawn.png` 同时见到 `(6, 10)` 与 `(8, 10)` 暖金描边、`(5, 10)` 箭头、唯一一条「WASD 走到褐色的地里，按 E 播种。」顶栏长句、左上三行目的框、底栏整行键位、田上黄字均未出现 |
| AC-V2 描边只框两块 | 通过 | 放大核对：仅西田北排两块有暖金 `#f0c14a` 加深褐边；`(10, 10)` 与其余地块无此描边；无 `Color.YELLOW` 近身黄框；土色未改、框内不填色 |
| AC-V3 箭头落点与朝向 | 通过 | 箭头在草地格 `(5, 10)`，约 48×48，尖端朝下略偏右，指向两块描边地，不指向 `(10, 10)`，也不在 `(11, 10)` |
| AC-V4 开局没有近身黄框 | 通过 | 开局 15 块地无近身黄框，无地块绿字「按 E 播种」；日志 `near=-1`，三块北排距 Spawn 均 `≥ 32` |
| AC-V10 肥力数字仍在 | 通过 | 15 块地左下肥力 `3` 都在；描边在格外，未盖住数字 |
| AC-V12 南排整格可见 | 通过 | 南排五块整格底边屏幕 `y = 621`，在底栏上沿 `y = 624` 之上 |
| AC-V13 家与角色完整可见 | 通过 | 屋门、米缸、腌菜缸、出生点角色完整可见，未被箭头、描边或行动句盖住 |
| AC-V14 水井完整可见 | 通过 | 水井井口完整可见；箭头停在 `(5, 10)`，未进入井格、可种格内部、顶栏或底栏 |
| AC-V15 慢呼吸可读 | 通过 | 两帧间隔 `698` ms；alpha `0.7003` 与 `0.9931`，落在 `0.70`–`1.00`；描边与箭头包围盒同为 `(246, 371)–(435, 432)`，位置不跳、线宽不变、未扫过南排。工程无减弱动效开关，按 1.2 秒慢呼吸验收 |
| AC-V16 走路时焦点仍在 | 通过 | `04-wasd-before-plot.png`：走出一步后行动句、暖金描边、箭头仍在，距田心仍 `≥ 32` |

实现说明中的 AC-V19、AC-V20 一并核对：`02`/`03` 按 E / 按 T 后描边与箭头仍在，未播种、未开面板、未过夜；`08`/`09`/`10` 均在实机按下 R 之后重拍，开局焦点再次成立。近田同帧收起、院内面板、首次播种后消失、红砖楼短句属 story 016，本故事不核。

## 签收

- [x] Approved — 程序：独立实机 1280×720 / zoom 3 截图与像素核对照视觉规格通过
- [x] Approved — 美术：暖金描边、向下箭头、慢呼吸与禁挡符合 `design/art/opening-guidance-visual-2026-12-19.md`
- [x] Approved — 策划：开局焦点落在西田北排两块，不改玩法数值、互动半径与 Spawn 规则

签收人：独立核对 / Solo　日期：2026-12-19
