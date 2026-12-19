# 功能 6 合回实机验收：修院与两层红砖楼外观

- 分支：`dev/1.0.0`
- 合并提交：`1b6354b`（合入 `play/house-look` @ `1247797`）
- 引擎：Godot 4.7.2，视口 1280×720
- 日期：2026-12-19

窗口实机跑图。同一状态只截一次。日志见 `probe-log.txt`。探针 `failed=0`。

未改玩法数值。未做作物、切图黄字、南排镜头、院内光标、米缸警告。

## 截图

| 文件 | 内容 | 对应项 |
|---|---|---|
| `01-stage1-old-tile.png` | 开局站在 Spawn，老瓦房原色，无院墙 | 开局原色 |
| `02-stage2-yard.png` | 修院升级后立刻换成木篱笆院落合成图，未重启 | 修院外观 |
| `03-stage3-brick.png` | 红砖楼升级后换成两层红砖院落合成图 | 红砖楼外观 |
| `04-brick-housedoor.png` | 红砖楼后站上 HouseDoor，门前地面完整露出 | 四点可走 |
| `05-brick-ricejar.png` | 红砖楼后站上 RiceJar，米缸完整露出 | 四点可走 |
| `06-brick-picklejar.png` | 红砖楼后站上 PickleJar，腌菜缸完整露出 | 四点可走 |
| `07-spawn-e.png` | 红砖楼后站在 Spawn 按 E，不开院内面板 | Spawn 不开面板 |
| `08-spawn-t.png` | 红砖楼后站在 Spawn 按 T，仍是第 1 天 | Spawn 不过夜 |
| `09-housedoor-panel.png` | 走近 HouseDoor 按 E 打开院内面板 | 屋门开面板 |
| `10-housedoor-overnight.png` | 走近 HouseDoor 按 T 过夜，进入第 2 天并结算结局 | 屋门过夜 |

红砖楼后站回 Spawn 与 `03-stage3-brick.png` 同画面，故不另截。

## 结论

| 项 | 结论 | 依据 |
|---|---|---|
| 开局老瓦房原色 | 通过 | `01`；贴图 `house_01.png`，`modulate=(1,1,1,1)` |
| 修院后换成院落外观，红砖楼后换成两层红砖楼 | 通过 | `02` 用 `house_stage2_yard.png`；`03` 用 `house_stage3_yard.png` |
| 不靠 modulate 染色 | 通过 | 三阶段日志均为 `modulate=(1.0, 1.0, 1.0, 1.0)` |
| HouseDoor、RiceJar、PickleJar、Spawn 仍可走到 | 通过 | HouseDoor / Spawn 漂移 `0.0`。RiceJar / PickleJar 被原有缸碰撞顶到漂移 `2.041`，仍可站上且缸完整露出 |
| Spawn 按 E 不开面板，按 T 不过夜 | 通过 | `07` 面板关闭；`08` 仍是第 1 天 |
| 走近 HouseDoor 仍可开面板并过夜 | 通过 | `09` 打开院内面板；`10` 进入第 2 天 |
