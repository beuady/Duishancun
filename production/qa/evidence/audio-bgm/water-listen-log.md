# 浇水短音重做记录

日期：2026-12-19  
窗口：1280×720  
命令：`godot-nofocus --path . --windowed --resolution 1280x720`  
本轮只重做 `sfx_farm_water_01.wav`、`sfx_farm_water_02.wav`。挂钩仍走现行浇水成功路径。未改玩法、BGM、其他短音、雨声、底噪。未跑 `/story-done`。story 027 仍未收口。

本轮执行方**无法用耳朵听到声音**。系统音量 69、未静音；`afplay` 播放两条新浇水音退出码 0，只说明文件能送进播放器，不等于听到。  
下面听辨写 **没听到**。波形、时长、峰值和实机探针只作辅助，不能代替听辨，也不能把「更像浇水」写成通过。最终是否更像「一小瓢水落到土上」，留给能听到的人。

## 新文件

| 文件 | 时长 | 格式 | 峰值 | RMS |
|---|---|---|---|---|
| `assets/audio/sfx_farm_water_01.wav` | 0.420 s | WAV，44.1 kHz，16 bit，单声道 | -8.00 dBFS | -20.75 dBFS |
| `assets/audio/sfx_farm_water_02.wav` | 0.480 s | 同上 | -8.00 dBFS | -21.82 dBFS |

两条 MD5 不同，不是同一文件复制。Godot 读到的长度分别是 0.420 s、0.480 s。`.import` 路径未变，Godot 已重新导入 `.sample`。两条都短于挑井水 `sfx_farm_well.wav` 的 0.850 s，也不是雨声循环。

波形见 `water-wave-01.png`、`water-wave-02.png`：先有一段泼洒，随后落下并收住，后面有分开的水滴起伏。这是波形辅助，不是听辨。

## 实机挂钩

临时探针走播种后按 E 浇水成功。探针未留在仓库里，玩法脚本未改。

| 动作 | 画面 | 探针 |
|---|---|---|
| 第 0 块播种后未浇 | `water-01-planted-dry.png`：体力 11/12，提示按 E 浇水 | `watered=false` |
| 第 0 块浇水成功 | `water-02-success-01.png`：体力 10/12，短消息「浇了水（-1体力）」，地块有水点 | `cue=2`，`last_sfx=water`，`path=res://assets/audio/sfx_farm_water_01.wav` |
| 第 1 块浇水成功 | `water-03-success-02.png`：体力 8/12，同样短消息，两块地有水点 | `cue=2`，`last_sfx=water`，`path=res://assets/audio/sfx_farm_water_02.wav` |

浇水当时 SFX 峰值高于同时段 Music 与 Ambient：第一次 `-7.09` 对 `-31.54` / `-38.95`，第二次 `-6.34` 对 `-26.48` / `-45.76`。母带 `water-mix-01.wav` 峰值 -7.03 dBFS，`water-mix-02.wav` 峰值 -6.37 dBFS，削波采样 0。这是电平辅助，不是听辨。

日志：`water-probe-log.txt`。

## 听辨

| 条目 | 听辨 |
|---|---|
| 新浇水音是否更像一小瓢水落到土上 | 没听到 |
| 是否有泼洒或落下，再落到土里 | 没听到 |
| 是否短、可重复，且不是雨声循环、辘轳加水、电子提示音 | 没听到 |
| 动作音是否压过 BGM | 没听到 |

旧 025 / 026 / 027 证据未覆盖。
