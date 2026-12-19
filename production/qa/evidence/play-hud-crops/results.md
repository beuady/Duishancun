# 功能 1 / 功能 3 / 修复 2 / 修复 3 实机验收

> **Date**: 2026-12-19
> **Branch**: `play/hud-crops`
> **Build**: Godot 4.7.2，`/Applications/Godot.app/Contents/MacOS/Godot --path . --windowed --resolution 1280x720`
> **Evidence folder**: `production/qa/evidence/play-hud-crops/`
> **Probe log**: `probe-log.txt`

窗口 1280×720 实机重拍。同一状态只截一次。25 张 PNG 的 SHA-256 互不相同，并与 `probe-log.txt` 里每张图的 `hash=` 前缀一致。探针结束行：`unique_shots=25 failed=0`。

上一轮 `05-harvested.png` 到 `25-yard-short-stage3.png` 因视口缓冲未刷新而复用同一帧，本轮截图前等待 `RenderingServer.frame_post_draw`，重复哈希会直接失败。

## 截图

| 文件 | 内容 | 对应 AC |
|---|---|---|
| `01-empty-plots.png` | 第 1 天晴天，开局空地无作物，地力数字仍在 | AC-1.4 空地 |
| `02-planted-sprout.png` | 第 1 天，南排白菜、南瓜刚种，地上是小嫩芽，白菜浅色、南瓜橙色 | AC-1.1、AC-1.5 |
| `03-growing.png` | 第 2 天雨天，白菜、南瓜进入生长中，叶丛比刚种更大，左上有浇水蓝点 | AC-1.2、AC-1.5 |
| `04-ripe.png` | 第 3 天雨天，白菜成熟可收，株型更大并带明黄成熟标记；南瓜尚未到 6 天仍为生长中 | AC-1.3、AC-1.5 |
| `05-harvested.png` | 第 3 天雨天，收获白菜后该地立刻回到空地，旁边南瓜仍在；黄字写收获了白菜 × 2 | AC-1.4 |
| `06-farm-yellow-before-market.png` | 家园黄字「播下白菜（-3文，-1体力）。」仍在 | AC-3.1 切前 |
| `07-market-first-frame.png` | 进菜市场第一帧，画面是集市摊位，无上一张图黄字 | AC-3.1 |
| `08-market-yellow-before-return.png` | 菜市场黄字「大平镇菜市场：请挑选背篓里的作物与份数出售……」仍在 | AC-3.2 切前 |
| `09-farm-return-no-yellow.png` | 从菜市场回家第一帧，人在家园东侧，无上一张图黄字 | AC-3.2 |
| `10-farm-yellow-before-mountain.png` | 家园选种黄字「选种：白菜（口粮｜3天｜种子3文｜卖7文｜口粮2）」仍在 | AC-3.1 切前 |
| `11-mountain-first-frame.png` | 上堆山第一帧，画面是山路与采集点，无上一张图黄字 | AC-3.1 |
| `12-farm-from-mountain-no-yellow.png` | 从堆山回家第一帧，人在家园北口，无上一张图黄字 | AC-3.2 |
| `13-yard-cursor-stock.png` | 白菜背篓 0、糙米背篓 2，光标落在糙米行 | AC-F2.1 |
| `14-yard-cursor-empty-basket.png` | 背篓全空，光标落在第 1 行白菜 | AC-F2.2 |
| `15-yard-empty-list.png` | 背篓和米缸都空，只显示空状态句子，无假光标 | 修复 2 空列表 |
| `16-yard-cursor-scrolled.png` | 默认行在南瓜，窗口滚到可见该行，光标在南瓜 | 修复 2 窗口跟随 |
| `17-hud-enough.png` | 4 口、米缸 4/4 够吃，底栏无警示条 | AC-F3.5 |
| `18-hud-short-need4.png` | 米缸 3/4，底栏警示条写差 1 份、今晚会掉 7 安居 | AC-F3.1、AC-F3.6 |
| `19-yard-short-need4.png` | 院内面板写今晚需 4 份、还差 1 份、今晚会掉 7 安居 | AC-F3.1 |
| `20-overnight-short.png` | 缺 3 份过夜后第 4 天，顶栏安居 52；过夜前安居 73，实扣 21 | AC-F3.4 |
| `21-hud-enough-stage2.png` | 修院后 3 口、米缸 3/3 够吃，无警示 | AC-F3.2、AC-F3.5 |
| `22-hud-short-stage2.png` | 修院后米缸 2/3，差 1 份、今晚会掉 7 安居 | AC-F3.2、AC-F3.6 |
| `23-hud-enough-stage3.png` | 红砖楼后 2 口、米缸 2/2 够吃，无警示 | AC-F3.3、AC-F3.5 |
| `24-hud-short-stage3.png` | 红砖楼后米缸 1/2，差 1 份、今晚会掉 7 安居 | AC-F3.3、AC-F3.6 |
| `25-yard-short-stage3.png` | 红砖楼后院内面板写需 2 份、还差 1 份、今晚会掉 7 安居 | AC-F3.3 |

## AC 结论

| AC | 结论 | 依据 |
|---|---|---|
| AC-1.1 播种后立刻显示刚种 | 通过 | `02-planted-sprout.png` 南排可见白菜、南瓜嫩芽；日志 `days=0` |
| AC-1.2 未成熟过夜后为生长中 | 通过 | `03-growing.png` 叶丛大于刚种；日志白菜 `days=2` |
| AC-1.3 成熟后为可收 | 通过 | `04-ripe.png` 白菜更大并带明黄标记；日志白菜 `days=3` |
| AC-1.4 收获后立刻清空 | 通过 | `05-harvested.png` 白菜地回到空地、南瓜仍在；日志该块 `crop=-1` |
| AC-1.5 三阶段与作物色可读 | 通过 | 刚种嫩芽、生长中叶丛、可收更大株型加黄标；白菜浅色、南瓜橙色；地力数字与浇水蓝点保留 |
| AC-3.1 家园进菜市场/上山首帧无旧黄字 | 通过 | `07-market-first-frame.png`、`11-mountain-first-frame.png` 无家园黄字；日志 `msg='' left=0.00` |
| AC-3.2 返回家园首帧无旧黄字 | 通过 | `09-farm-return-no-yellow.png`、`12-farm-from-mountain-no-yellow.png` 无集市/山上黄字 |
| AC-F2.1 光标落在背篓有货第一行 | 通过 | `13-yard-cursor-stock.png` 光标在糙米；日志 `cursor=1` |
| AC-F2.2 背篓全空落在第 1 行 | 通过 | `14-yard-cursor-empty-basket.png` 光标在第 1 行白菜 |
| 列表为空不画假光标 | 通过 | `15-yard-empty-list.png` 只有空状态句子 |
| 默认行被窗口裁切时窗口跟随 | 通过 | `16-yard-cursor-scrolled.png` 光标在南瓜；日志 `cursor=10`，`window=(3, 11)` |
| AC-F3.1 4 口缺口与扣安居 | 通过 | 截图 `18`、`19` 写差 1 份、掉 7；日志 jar 3/2/1/0 对应差 1/2/3/4、掉 7/14/21/28 |
| AC-F3.2 3 口缺口 | 通过 | 截图 `21` 够吃、`22` 写需 3 份、差 1 份；日志 jar 2/1/0 |
| AC-F3.3 2 口缺口 | 通过 | 截图 `23` 够吃、`24`、`25` 写需 2 份、差 1 份 |
| AC-F3.4 过夜实扣与提示一致，每份仍 −7 | 通过 | 缺 3 份，安居 73→52，扣 21；`20-overnight-short.png` 顶栏安居 52 |
| AC-F3.5 够吃不显示缺口警告 | 通过 | `17`、`21`、`23` 底栏为够吃，无警示条 |
| AC-F3.6 底栏警示态符合视觉规格 §5 | 通过 | 深红底条、左侧橙红竖标、`晚饭不够` 徽标，限制在 96 px 底栏内 |

## 未改范围

- 未改房子外观资源、南排镜头、播种/浇水/收获规则、作物天数与每份 −7 安居。修院、红砖楼截图里的房子变化来自局内升级，不是本轮改资源。
- 主目录 `/Users/lespark/项目/Duishancun` 未改。
- 本轮未改 `src/main/main.gd`；验收画面与现有实现对得上。
