# 功能 6 实机验收：修院与两层红砖楼外观

- 分支：`play/house-look`
- 基线：`8cf09b0`
- 引擎：Godot 4.7.2，视口 1280×720
- 日期：2026-12-19

窗口实机跑图。同一状态只截一次。日志见 `probe-log.txt`。

## 截图

| 文件 | 内容 | 对应 AC |
|---|---|---|
| `01-stage1-old-tile.png` | 开局站在 Spawn，老瓦房原色，无院墙 | AC-6.1、AC-6.2 |
| `02-stage2-yard.png` | 修院升级后立刻换成木篱笆院落合成图，未重启 | AC-6.1、AC-6.2 |
| `03-stage3-brick.png` | 红砖楼升级后换成两层红砖院落合成图，屋顶向北加高 | AC-6.1、AC-6.2、AC-6.3 |
| `05-brick-housedoor.png` | 红砖楼后站上 HouseDoor，门前地面完整露出 | AC-6.4 |
| `05-brick-ricejar.png` | 红砖楼后站上 RiceJar，米缸完整露出 | AC-6.4 |
| `05-brick-picklejar.png` | 红砖楼后站上 PickleJar，腌菜缸完整露出 | AC-6.4 |
| `06-spawn-e.png` | 红砖楼后站在 Spawn 按 E，不开院内面板 | AC-6.4 |
| `07-spawn-t.png` | 红砖楼后站在 Spawn 按 T，仍是第 1 天 | AC-6.4 |
| `08-housedoor-panel.png` | 走近 HouseDoor 按 E 打开院内面板 | AC-6.4 |
| `09-housedoor-overnight.png` | 走近 HouseDoor 按 T 过夜，进入第 2 天并结算结局 | AC-6.4 |

从菜市场走回家园后，房子仍是 `house_stage3_yard.png`，无需重启。该状态与 `03-stage3-brick.png` 同画面，故不另截。

## AC 结论

| AC | 结论 | 依据 |
|---|---|---|
| AC-6.1 三阶段外观切换，升级后不用重启 | 通过 | 开局 `house_01.png`；修院后立刻换成 `house_stage2_yard.png`；红砖楼后换成 `house_stage3_yard.png`。去菜市场再回家仍是阶段 3 贴图 |
| AC-6.2 三阶段可区分，不靠 modulate 染色 | 通过 | 三张图分别是老瓦房、木篱笆修院、两层红砖楼。日志 `modulate=(1,1,1,1)` |
| AC-6.3 占地落在预留区 | 通过 | 修院合成图 `[48,160)×[32,96)`。红砖楼南沿 `y=96`、左右仍 `[48,160)`，屋顶进入 `y=16..31`。房子碰撞仍停在南沿 `y=96` |
| AC-6.4 四点可走，开面板与过夜只认院内三点 | 通过 | HouseDoor / Spawn 漂移 `0.0`。RiceJar / PickleJar 被原有缸碰撞顶到漂移 `2.041`，仍可站上且缸完整露出。三点按 E 均开院内面板。Spawn 按 E 不开面板，按 T 不过夜。HouseDoor 按 T 能过夜 |

## 实现要点

- `_apply_house_look()` 按阶段换真实贴图，阶段 1 保持老瓦房原色。
- 阶段 2 / 3 优先使用院落合成图，宽 112，左缘 `x=48`，南沿 `y=96`。
- 未改玩法数值，未改院内三点判定。
