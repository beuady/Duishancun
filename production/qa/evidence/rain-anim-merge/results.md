# feat/rain-anim 合回实机验收

- 分支：`dev/1.0.0`
- 合并提交：`b2c3175`（合入 `feat/rain-anim` @ `358cbb7`）
- 引擎：Godot 4.7.2，`godot-nofocus --path . --windowed --resolution 1280x720`
- 视口：1280×720，zoom 3
- 日期：2026-12-19
- 证据目录：`production/qa/evidence/rain-anim-merge/`
- 探针日志：`probe-log.txt`
- 雨天取得：实机运行中把 `rain_chance` 临时调到 `1.0` 后过夜；随后改回 `0.28`。`data/config.json` 仍为 `0.28`。

把 Main 作为 `current_scene` 启动，截图从游戏视口 `get_viewport().get_texture()` 取。窗口实机跑图。同一状态只截一次。7 张 PNG 的 SHA-256 互不相同，也没有从功能分支 `rain-anim` 或市场长按合回证据目录复制。探针结束行：`unique_shots=7 failed=false`。

未改玩法数值、互动半径和 Spawn 规则。开局引导、空地浅垄与市场长按同时保留。`project.yaml` 的 run 命令仍走 `godot-nofocus`。EPIC 表留下 017、018、019、020，状态都是 Complete。

## 截图

| 文件 | 内容 | 对应项 |
|---|---|---|
| `01-clear-day1.png` | 第 1 天晴天开局。无斜雨丝；一条行动句、西田北排描边和箭头仍在；空地有浅垄 | 晴天无雨丝；开局引导与浅垄 |
| `02-rain-layers.png` | 第 2 天雨天。远近两层斜雨丝，顶栏两行和底栏仍可读 | 雨天两层；顶栏底栏可读 |
| `03-rain-moved.png` | 约 0.40 秒后雨丝位置已变，两层仍在 | 雨丝在动 |
| `04-rain-market.png` | 同一雨天菜市场，同一套远近雨丝，顶栏仍写雨天 | 菜市场同一套雨 |
| `05-market-open-qty-1.png` | 打开市场面板，白菜拟卖 1 份（+7文），存钱 50 文 | 打开拟卖为 1 |
| `06-tap-d-qty-2.png` | 点一下 `D`，拟卖变成 2 份（+13文） | 点一下立刻 +1 |
| `07-hold-d-qty-up.png` | 按住 `D` 连加到 4 份（+24文），存钱仍是 50 文 | 按住连加 |

## 结论

| 项 | 结论 | 依据 |
|---|---|---|
| 第 1 天晴天无雨丝 | 通过 | `01-clear-day1.png`；日志 `day 1 is clear` |
| 雨天雨丝在动 | 通过 | `02-rain-layers.png` 与 `03-rain-moved.png` 位置不同；日志 `rain drops moved` |
| 远近两层能分开 | 通过 | `02-rain-layers.png` 同时有较淡细丝和较清楚粗丝；日志 `far=57 near=31` |
| 顶栏底栏仍可读 | 通过 | `02-rain-layers.png` 顶栏「第2天(雨天…)」与底栏背篓、米缸行可读；雨丝 `min_top=54.8`、`max_bottom=617.9` |
| 菜市场同一套雨 | 通过 | `04-rain-market.png`；日志 `market still rainy`、`far=55 near=31` |
| 打开市场面板，拟卖为 1 | 通过 | `05-market-open-qty-1.png`；日志 `open qty is 1` |
| 点一下 `D` 变成 2 | 通过 | `06-tap-d-qty-2.png`；日志 `tap D -> 2` |
| 按住 `D` 能连加 | 通过 | `07-hold-d-qty-up.png`；按下到 2，停顿仍是 2，随后见到 3 和 4 |
| 开局引导仍在 | 通过 | `01-clear-day1.png`；日志 `opening=true` |
| 空地浅垄仍在 | 通过 | `01-clear-day1.png`；日志 `empty=15 ridges=15` |
