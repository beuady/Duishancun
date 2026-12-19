# Story 025 资产清单

日期：2026-12-19  
故事：`production/epics/duishancun/story-025-audio-assets-draft.md`  
落点：`assets/audio/`

本故事只交声音资产初稿。未接播放，未做 story-026 挂钩，未做 story-027 全文听辨收口。未改玩法数值、规格正文、GDD、story-019、story-020。

## 6 条新作 BGM

全部为本仓库新合成，未使用早点 `morning_loop.wav`，也未把它写成候选。母带为 44.1 kHz、16 bit WAV，再编码为 OGG Vorbis、44.1 kHz。Godot 导入已开 `loop=true`。

| 文件 | 地图 | 天气 | 时长 | 作法 |
|---|---|---|---|---|
| `bgm_farm_clear.ogg` | 农田家园 | 晴 | 84.00 s | D 宫五声，80 BPM，偏低拨弦加箫，院子稳 |
| `bgm_farm_rain.ogg` | 农田家园 | 雨 | 100.00 s | 同主音改羽调色彩，72 BPM，音符更疏，低通更暗 |
| `bgm_market_clear.ogg` | 大平镇菜市场 | 晴 | 78.14 s | G 宫五声，86 BPM，旋律抬高八度，稍亮，无人声 |
| `bgm_market_rain.ogg` | 大平镇菜市场 | 雨 | 94.74 s | 同地图雨天，76 BPM，节奏收住，无赶集市井层 |
| `bgm_mountain_clear.ogg` | 堆山 | 晴 | 90.81 s | A 宫五声，74 BPM，拨弦间隔加倍，留白更多 |
| `bgm_mountain_rain.ogg` | 堆山 | 雨 | 100.00 s | 山雨色彩，72 BPM，更疏，仍能让动作音让路 |

合成路径：拨弦谐波衰减、箫音加轻气息、暗铺底、轻木鱼。不是采样早点曲子，也不是把一条循环改名成六条。

## 共用雨声与三张地图底噪

| 文件 | 用途 | 时长 | 峰值目标 | 说明 |
|---|---|---|---|---|
| `amb_weather_rain_loop.ogg` | 三张地图共用细雨 | 16.00 s | 约 -22 dBFS | 只有这一条雨声。中高频雨幕加细雨点，无炸雷 |
| `amb_map_farm_loop.ogg` | 家园底噪 | 18.00 s | 约 -26 dBFS | 很轻的院落空气，偶有远鸟 |
| `amb_map_market_loop.ogg` | 集市底噪 | 18.00 s | 约 -22 dBFS | 轻的远处嗡嗡，无可辨词 |
| `amb_map_mountain_loop.ogg` | 堆山底噪 | 18.00 s | 约 -22 dBFS | 风与林叶 |

雨声循环文件只有 `amb_weather_rain_loop.ogg` 一条。没有 `amb_map_*_rain*`。

## 必做短音

短音均为 WAV，44.1 kHz，16 bit，单声道。走路脚步本版未做。

| 事件 | 文件 | 来源 |
|---|---|---|
| 播种 | `sfx_farm_plant_01.wav`、`sfx_farm_plant_02.wav` | 新做，2 变体 |
| 浇水 | `sfx_farm_water_01.wav`、`sfx_farm_water_02.wav` | 新做，2 变体 |
| 收获 | `sfx_farm_harvest_01.wav`、`sfx_farm_harvest_02.wav` | 新做，2 变体 |
| 挑井水 | `sfx_farm_well.wav` | 新做，辘轳加较长水声 |
| 采山货 | `sfx_mountain_forage.wav` | 新做 |
| 腌菜 | `sfx_home_pickle.wav` | 新做 |
| 修院 | `sfx_home_repair.wav` | 新做，木作短促落成 |
| 没体力拒绝 | `sfx_stamina_deny.wav` | 新做，闷、短 |
| R 重开 | `sfx_day_restart.wav` | 新做 |
| 切图 | `sfx_map_change.wav` | 新做 |
| 失败收束 | `sfx_end_fail.wav` | 新做，短、低；未借用 `leave.wav` |
| 卖菜 | `sfx_market_sell.wav` | 复用早点 `sfx/coin.wav`，按圣经改名 |
| 开面板 | `sfx_ui_panel_open.wav` | 复用早点 `sfx/open.wav`，按圣经改名 |
| 过夜 | `sfx_day_overnight.wav` | 复用早点 `sfx/settle.wav`，按圣经改名 |
| 胜利收束 | `sfx_end_win.wav` | 复用早点 `sfx/goal.wav`，按圣经改名 |
| 关面板 | `sfx_ui_panel_close.wav` | 复用早点 `sfx/tick.wav`，按圣经改名 |

## 复用范围

只从 `/Users/lespark/项目/simulated-experience-game/assets/audio/` 拷了这 5 条：

- `sfx/coin.wav` → `sfx_market_sell.wav`（SHA-256 与源文件相同）
- `sfx/open.wav` → `sfx_ui_panel_open.wav`
- `sfx/settle.wav` → `sfx_day_overnight.wav`
- `sfx/goal.wav` → `sfx_end_win.wav`
- `sfx/tick.wav` → `sfx_ui_panel_close.wav`

未拷入、仓库 `assets/` 中也不存在：

- `morning_loop.wav`
- `leave.wav`
- `protect.wav`

失败收束是新做的 `sfx_end_fail.wav`，哈希与 `leave.wav` 不同。

## 格式与命名

- BGM 与环境循环：`.ogg`，Vorbis，44.1 kHz。母带 16 bit。
- 短音：`.wav`，PCM S16LE，44.1 kHz，16 bit。
- 文件名按声音圣经：`bgm_*`、`sfx_*`、`amb_*`。
- 无脚步文件。

探测明细见同目录 `probe.json`。
