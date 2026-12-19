# 浇水短音第二次重做记录

日期：2026-12-19  
窗口：实机截图像素 1278×718（工程视口 1280×720）  
观察：Godot AI MCP，`project_run` 主场景，未关编辑器，未另开 Godot。  
本轮只重做 `sfx_farm_water_01.wav`、`sfx_farm_water_02.wav`。未在 9ab993b 旧波形上微调。挂钩仍走现行浇水成功路径。未改玩法、BGM、其他短音、雨声、底噪。未跑 `/story-done`。story 027 仍未收口。

本轮执行方**无法用耳朵听到声音**。下面听辨写 **没听到**。波形、时长、峰值和实机探针只作辅助，不能代替听辨，也不能把「更像浇水」写成通过。  
**这版要等主人打开文件听过，确认前不当定稿。**

请直接打开：

- `/Users/lespark/项目/Duishancun/assets/audio/sfx_farm_water_01.wav`
- `/Users/lespark/项目/Duishancun/assets/audio/sfx_farm_water_02.wav`

## 新文件

| 文件 | 时长 | 格式 | 峰值 | RMS | SHA-256 |
|---|---|---|---|---|---|
| `assets/audio/sfx_farm_water_01.wav` | 0.410 s | WAV，44.1 kHz，16 bit，单声道 | -8.00 dBFS | -22.72 dBFS | `5a438d39c725fe4eb9ebc2ded6c65b7e5aa737b32b0cb61f53a0239ba9b6cfca` |
| `assets/audio/sfx_farm_water_02.wav` | 0.545 s | 同上 | -8.00 dBFS | -23.45 dBFS | `d32429bb75cbd51d39b82eab001827dcc703718b1b52af43f8853c32b7211d3b` |

两条内容不同，不是同一文件复制。与备份旧文件哈希不同：

- 旧 01：`81b20fe2872a6b4cb1df64c669aac0d151a8e79571e7566f398bfaa1ce09141b`（0.420 s）
- 旧 02：`afaa0e18772eb85dd09bf254cc81a9cfb43b93d24d9136b0f335bd2c6ace72f4`（0.480 s）

旧文件备份在 `/tmp/water-old-2026-12-19/`，未进仓库。`.import` 路径未变；Godot 已重新导入 `.sample`。Godot 读到的长度分别是 0.410 s、0.545 s。

波形见 `water2-wave-01.png`、`water2-wave-02.png`：先有较短离瓢段，再有打土起伏，随后收住并留下分开的渗开起伏。这是波形辅助，不是听辨。

## 实机挂钩

走播种后浇水成功。玩法脚本未改。

| 动作 | 画面 | 探针 |
|---|---|---|
| 第 0 块播种后未浇 | `water2-01-planted-dry.png`：体力 11/12，提示按 E 浇水 | 地块已种、未浇 |
| 第 0 块浇水成功 | `water2-02-success-01.png`：体力 10/12，短消息「浇了水（-1体力）」，地块有水点 | `cue=2`，`last_sfx=water`，`path=res://assets/audio/sfx_farm_water_01.wav` |
| 第 1 块浇水成功 | `water2-03-success-02.png`：体力 8/12，同样短消息，两块地有水点 | 正在播的 SFX 含 `sfx_farm_water_02.wav`，长度 0.545 s |
| 第 2 块浇水成功 | `water2-04-success-01-again.png`：体力 6/12，三块地有水点 | 正在播的 SFX 含 `sfx_farm_water_01.wav`，长度 0.410 s |

第二次浇水当时 SFX 峰值 `-9.11`，Music `-34.51`。第三次浇水当时 SFX 峰值 `-9.75`，Music `-31.27`。这是电平辅助，不是听辨。

日志：`water2-probe-log.txt`。

## 听辨

| 条目 | 听辨 |
|---|---|
| 新浇水音是否像一小瓢水泼到湿土上 | 没听到 |
| 是否先有水离开瓢的短促声，再是水打在土上、渗开 | 没听到 |
| 是否短、可重复，且不是雨声循环、辘轳、电子提示音、脚步或敲木头 | 没听到 |
| 响度是否中等 | 没听到 |

旧 `water-*`、025 / 026 / 027 证据未覆盖。
