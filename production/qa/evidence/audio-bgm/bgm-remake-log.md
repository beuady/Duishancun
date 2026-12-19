# BGM 重做记录

日期：2026-12-19  
分支：`dev/1.0.0`  
原因：主人反馈旧曲偏阴森，要求六条旋律全部重做，先改造，等确认。

这版要等主人听过确认，确认前不当定稿。

未改声音圣经已通过的范围句。播放文件名未变。未改音效短音、雨声、地图底噪。未改玩法、引导条、GDD、已收口故事。未使用早点 `morning_loop.wav`，也未使用那边任何曲子。旧文件备份在 `/tmp/bgm-old-2026-12-19/`，未提交进仓库。

## 新文件

全部新作旋律。母带 44.1 kHz、16 bit 立体声 WAV，再编码为 OGG Vorbis、44.1 kHz。Godot 导入仍为 `loop=true`。速度落在每分钟 72–88 拍。主旋律用中高音区拨弦与气息，轻木鱼点拍；没有暗色长音铺底当主色。

| 文件 | 地图 | 天气 | 时长 | 速度 | 作法 |
|---|---|---|---|---|---|
| `assets/audio/bgm_farm_clear.ogg` | 农田家园 | 晴 | 96.00 s | 80 BPM | G 宫五声新曲，院子最稳 |
| `assets/audio/bgm_farm_rain.ogg` | 农田家园 | 雨 | 97.30 s | 74 BPM | 另一首家园曲，更疏、更湿，仍走宫调亮色 |
| `assets/audio/bgm_market_clear.ogg` | 大平镇菜市场 | 晴 | 80.00 s | 84 BPM | A 宫五声新曲，音区更高，稍亮 |
| `assets/audio/bgm_market_rain.ogg` | 大平镇菜市场 | 雨 | 94.74 s | 76 BPM | 集市仍在，节奏收住，仍愉悦 |
| `assets/audio/bgm_mountain_clear.ogg` | 堆山 | 晴 | 90.00 s | 72 BPM | C 宫五声新曲，长音与留白更多 |
| `assets/audio/bgm_mountain_rain.ogg` | 堆山 | 雨 | 100.00 s | 72 BPM | 更空、更疏，山雨仍不走阴暗 |

六条时长都在 60–120 秒。母带首尾采样差为 0。解码后循环接点约 0.002–0.007，与 Vorbis 重建误差同级。峰值约 -15.5 至 -17.0 dBFS。六条哈希都不同于旧曲，也不同于早点 `morning_loop.wav`。

## 实机观察

走 Godot AI MCP，编辑器保持原已打开的堆山村工程，没有另开第二个 Godot。

- 开局画面：`production/qa/evidence/audio-bgm/bgm-remake-01-opening-clear.png`，实拍 1278×718。第 1 天晴天，无雨丝。
- `AudioDirector.snapshot()`：`bgm=farm_clear`，路径 `res://assets/audio/bgm_farm_clear.ogg`，Music 正在播，流长度 96.0 s（旧家园晴曲是 84.0 s），`loop=true`，雨声未播，Music 峰值约 -31.2 dB。
- 听辨：没听到。不能把听感写成通过。

`Run result: OBSERVED — 开局家园晴天播到新的 bgm_farm_clear（96.0 s，loop），画面见 bgm-remake-01-opening-clear.png。听辨没听到。`

## 待确认

请主人实际听六条新曲。确认前这版只是改造稿。
