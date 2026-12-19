# feat/plot-soil 合回实机验收

- 分支：`dev/1.0.0`
- 合并提交：`14f3189`（合入 `feat/plot-soil` @ `f64096c`）
- 引擎：Godot 4.7.2，`godot-nofocus --path . --windowed --resolution 1280x720`
- 视口：1280×720，zoom 3
- 日期：2026-12-19
- 证据目录：`production/qa/evidence/plot-feel-merge/`
- 探针日志：`probe-log.txt`

把 Main 作为 `current_scene` 启动，截图从游戏视口 `get_viewport().get_texture()` 取。窗口实机跑图。同一状态只截一次。5 张 PNG 的 SHA-256 互不相同，也没有从功能分支或开局引导证据目录复制。探针结束行：`unique_shots=5 failed=false`。

未改玩法数值、互动半径和 Spawn 规则。开局引导与先补地画面同时保留。`project.yaml` 的 run 命令仍走 `godot-nofocus`。

## 截图

| 文件 | 内容 | 对应项 |
|---|---|---|
| `01-spawn.png` | 开局站在 Spawn。一条行动句、西田北排描边和箭头仍在；东田与西田共 15 块空地有浅垄；没有近身黄框 | 开局 Spawn |
| `02-near-plot.png` | 走近空地。行动句、描边、箭头收起，出现播种提示和近身黄框 | 走近空地 |
| `03-after-plant-water.png` | 种下并浇水后，刚种嫩芽与蓝点仍在；开局引导不再回来 | 种下并浇水 |
| `04-ripe-marks.png` | 第 3 天可收白菜，上沿两角可收标可见 | 可收标 |
| `05-south-row.png` | 站在南排。南排整格在底栏之上 | 南排取景 |

## 结论

| 项 | 结论 | 依据 |
|---|---|---|
| 开局 Spawn：一条行动句、西田北排描边和箭头仍在 | 通过 | `01-spawn.png`；日志 `opening=true` |
| 开局 15 块空地有浅垄 | 通过 | `01-spawn.png`；日志 `empty=15 ridges=15`，`spawn plots on screen=15` |
| 开局没有近身黄框 | 通过 | `01-spawn.png`；日志 `near=-1` |
| 走近空地：行动句、描边、箭头收起，出现播种提示和近身黄框 | 通过 | `02-near-plot.png`；日志 `opening=false`，hint 为播种句 |
| 种下并浇水后，刚种与蓝点仍在；开局引导不再回来 | 通过 | `03-after-plant-water.png`；日志 `watered=true`，走回 Spawn 后 `opening=false` |
| 可收地能看见上沿两角可收标 | 通过 | `04-ripe-marks.png`；日志 `marks=8` |
| 站在南排时，南排整格在底栏之上 | 通过 | `05-south-row.png`；南排底边 `384`，底栏上沿 `624` |
