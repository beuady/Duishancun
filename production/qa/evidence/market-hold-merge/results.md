# feat/market-hold 合回实机验收

- 分支：`dev/1.0.0`
- 合并提交：`75afba8`（合入 `feat/market-hold` @ `d342fd1`）
- 引擎：Godot 4.7.2，`godot-nofocus --path . --windowed --resolution 1280x720`
- 视口：1280×720，zoom 3
- 日期：2026-12-19
- 证据目录：`production/qa/evidence/market-hold-merge/`
- 探针日志：`probe-log.txt`

把 Main 作为 `current_scene` 启动，截图从游戏视口 `get_viewport().get_texture()` 取。窗口实机跑图。同一状态只截一次。7 张 PNG 的 SHA-256 互不相同，也没有从功能分支 `market-hold-qty`、实机一局或先补地合回证据目录复制。探针结束行：`unique_shots=7 failed=false`。

未改玩法数值、互动半径和 Spawn 规则。开局引导与空地浅垄同时保留。雨丝这次不验收。`project.yaml` 的 run 命令仍走 `godot-nofocus`。EPIC 表保留 011–016，并留下 017、018，状态都是 Complete。

## 截图

| 文件 | 内容 | 对应项 |
|---|---|---|
| `01-spawn.png` | 开局站在 Spawn。一条行动句、西田北排描边和箭头仍在；空地有浅垄 | 开局引导与浅垄 |
| `02-market-open-qty-1.png` | 打开市场面板，白菜拟卖 1 份（+7文），存钱 50 文 | 打开拟卖为 1 |
| `03-tap-d-qty-2.png` | 点一下 `D`，拟卖变成 2 份（+13文） | 点一下立刻 +1 |
| `04-hold-d-qty-up.png` | 按住 `D` 连加到 4 份（+24文），存钱仍是 50 文 | 按住连加 |
| `05-hold-e-once.png` | 拟卖 2 份时按住 `E` 超过 1 秒，只卖出一次，白菜剩 2，存钱 63 文 | 按住 E 只卖一次 |
| `06-row-change-qty-1.png` | 拟卖大于 1 后按 `S` 换到糙米行，拟卖回到 1 | 换行后拟卖复位为 1 |
| `07-yard-hold-d-once.png` | 院内按住 `D` 超过 1 秒，背篓白菜 2→1，米缸白菜 2→3 | 院内按住仍只拨 1 份 |

## 结论

| 项 | 结论 | 依据 |
|---|---|---|
| 打开市场面板，拟卖为 1 | 通过 | `02-market-open-qty-1.png`；日志 `open qty is 1` |
| 点一下 `D` 变成 2 | 通过 | `03-tap-d-qty-2.png`；日志 `tap D -> 2` |
| 按住 `D` 能连加 | 通过 | `04-hold-d-qty-up.png`；按下到 2，停顿仍是 2，随后见到 3 和 4 |
| 按住 `E` 只卖一次 | 通过 | `05-hold-e-once.png`；按住并送 echo 超过 1 秒，白菜 4→2，存钱 50→63，没有第二笔 |
| 换行后拟卖回到 1 | 通过 | `06-row-change-qty-1.png`；`S` 换行后 `qty=1` |
| 院内按住 `D` 仍只拨 1 份 | 通过 | `07-yard-hold-d-once.png`；背篓 2→1，米缸 2→3 |
| 开局引导仍在 | 通过 | `01-spawn.png`；日志 `opening=true` |
| 空地浅垄仍在 | 通过 | `01-spawn.png`；日志 `empty=15 ridges=15` |
