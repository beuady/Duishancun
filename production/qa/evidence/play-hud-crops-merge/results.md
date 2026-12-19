# play/hud-crops 合回实机验收

- 分支：`dev/1.0.0`
- 合并提交：`2b5822e`（合入 `play/hud-crops` @ `849fe28`）
- 引擎：Godot 4.7.2，视口 1280×720
- 日期：2026-12-19
- 证据目录：`production/qa/evidence/play-hud-crops-merge/`
- 探针日志：`probe-log.txt`

窗口实机跑图。同一状态只截一次。27 张 PNG 的 SHA-256 互不相同。探针结束行：`unique_shots=27 failed=0`。

未改玩法数值。未做南排镜头。房子外观仍走主分支已合入的真实贴图，三阶段 `modulate` 均为 `(1,1,1,1)`。

## 截图

| 文件 | 内容 | 对应项 |
|---|---|---|
| `01-empty-plots-stage1.png` | 开局空地无作物，老瓦房原色 | 功能 1 空地、功能 6 |
| `02-planted-sprout.png` | 南排白菜、南瓜刚种，地上是小嫩芽 | 功能 1 |
| `03-growing.png` | 第 2 天白菜、南瓜进入生长中，叶丛大于刚种 | 功能 1 |
| `04-ripe.png` | 第 3 天白菜成熟可收，株型更大并带明黄标记；南瓜仍在生长中 | 功能 1 |
| `05-harvested.png` | 收获白菜后该地立刻回到空地，旁边南瓜仍在 | 功能 1 |
| `06-farm-yellow-before-market.png` | 家园黄字「播下白菜（-3文，-1体力）。」仍在 | 功能 3 切前 |
| `07-market-first-frame.png` | 进菜市场第一帧，无上一张图黄字 | 功能 3 |
| `08-market-yellow-before-return.png` | 菜市场黄字「卖出白菜 × 1……」仍在 | 功能 3 切前 |
| `09-farm-return-no-yellow.png` | 从菜市场回家第一帧，无上一张图黄字 | 功能 3 |
| `10-farm-yellow-before-mountain.png` | 家园选种黄字「选种：萝卜……」仍在 | 功能 3 切前 |
| `11-mountain-first-frame.png` | 上堆山第一帧，无上一张图黄字 | 功能 3 |
| `12-farm-from-mountain-no-yellow.png` | 从堆山回家第一帧，无上一张图黄字 | 功能 3 |
| `13-yard-cursor-stock.png` | 白菜背篓 0、糙米背篓 2，光标落在糙米行 | 修复 2 |
| `14-yard-cursor-empty-basket.png` | 背篓全空，光标落在第 1 行白菜 | 修复 2 |
| `15-yard-empty-list.png` | 背篓和米缸都空，只显示空状态句子，无假光标 | 修复 2 |
| `16-yard-cursor-scrolled.png` | 默认行在南瓜，窗口滚到可见该行 | 修复 2 |
| `17-hud-enough.png` | 4 口、米缸 4/4 够吃，底栏无警示条 | 修复 3 |
| `18-hud-short-need4.png` | 米缸 3/4，底栏写差 1 份、今晚会掉 7 安居 | 修复 3 |
| `19-yard-short-need4.png` | 院内面板写今晚需 4 份、还差 1 份、今晚会掉 7 安居 | 修复 3 |
| `20-overnight-short.png` | 缺 3 份过夜后第 4 天，顶栏安居 20；过夜前安居 41，实扣 21 | 修复 3 |
| `21-stage2-yard.png` | 修院后换成木篱笆院落合成图 | 功能 6 |
| `22-hud-enough-stage2.png` | 修院后 3 口、米缸 3/3 够吃，无警示 | 修复 3 |
| `23-hud-short-stage2.png` | 修院后米缸 2/3，差 1 份、今晚会掉 7 安居 | 修复 3 |
| `24-stage3-brick.png` | 红砖楼后换成两层红砖院落合成图 | 功能 6 |
| `25-hud-enough-stage3.png` | 红砖楼后 2 口、米缸 2/2 够吃，无警示 | 修复 3 |
| `26-hud-short-stage3.png` | 红砖楼后米缸 1/2，差 1 份、今晚会掉 7 安居 | 修复 3 |
| `27-yard-short-stage3.png` | 红砖楼后院内面板写需 2 份、还差 1 份、今晚会掉 7 安居 | 修复 3 |

开局空地与老瓦房原色同在 `01`，故不另截。

## 结论

| 项 | 结论 | 依据 |
|---|---|---|
| 功能 1 空地、刚种、生长中、可收、收获后清空 | 通过 | `01`–`05`；日志白菜 `days=0/2/3`，收获后 `crop=-1` |
| 功能 3 进菜市场/上山及返回家园第一帧无旧黄字 | 通过 | `07`、`09`、`11`、`12`；日志 `msg='' left=0.00` |
| 修复 2 有货落在有货第一行，全空落第 1 行，空列表无假光标，裁切时窗口跟随 | 通过 | `13`–`16`；日志 `cursor=1/0/0/10`，`window=(3, 11)` |
| 修复 3 四/三/二口够吃无警示，缺口写差几份和掉几安居，缺 3 份过夜实扣 21 | 通过 | `17`–`20`、`22`–`27`；安居 41→20 |
| 功能 6 开局老瓦房原色，修院和红砖楼仍是真实院落图 | 通过 | `01` 用 `house_01.png`；`21` 用 `house_stage2_yard.png`；`24` 用 `house_stage3_yard.png` |
