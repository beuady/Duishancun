# 浇水短音换成主人确认的水滴声

日期：2026-12-19  
窗口：实机截图像素 1278×718（工程视口 1280×720）  
观察：Godot AI MCP，`project_run` 主场景，未关编辑器，未另开 Godot。  
本轮只替换 `sfx_farm_water_01.wav`、`sfx_farm_water_02.wav`。两条都改用主人确认的同一条水滴声，没有另做变体。挂钩仍走现行浇水成功路径，文件名未改。未改玩法、提示词 UI、BGM、其他短音、雨声、底噪。未跑 `/story-done`。story 027 仍未收口。提示词蒙层提交 `4bd9558` 未回退。

本轮执行方**无法用耳朵听到声音**。下面听辨写 **没听到**。波形、时长和实机探针只作辅助，不能代替听辨。

主人确认的试听文件：

- `/Users/lespark/Downloads/堆山村-洒水-水滴.wav`
- SHA-256：`6a534a1c70b5024eda7831360c14b2ea7dd868b3e2f0d5087edfd226b166b3ca`
- 原格式：WAV，22050 Hz，16 bit，单声道，0.800 s，峰值 -6.89 dBFS，RMS -18.51 dBFS

现行浇水文件原是 44.1 kHz 单声道，因此只做了采样率转换，未改时长、峰值和响度意图。

## 换入后的游戏文件

| 文件 | 时长 | 格式 | 峰值 | RMS | SHA-256 |
|---|---|---|---|---|---|
| `assets/audio/sfx_farm_water_01.wav` | 0.800 s | WAV，44.1 kHz，16 bit，单声道 | -6.89 dBFS | -18.51 dBFS | `c4f129d788944084cf9864f9d3261ec6de6ddb1b993fbe8d2eb082b563a2dc3e` |
| `assets/audio/sfx_farm_water_02.wav` | 0.800 s | 同上 | -6.89 dBFS | -18.51 dBFS | `c4f129d788944084cf9864f9d3261ec6de6ddb1b993fbe8d2eb082b563a2dc3e` |

两条是同一文件内容，对应主人听过的那一条。旧文件备份在 `/tmp/water-before-droplet-2026-12-19/`，未进仓库：

- 旧 01：`5a438d39c725fe4eb9ebc2ded6c65b7e5aa737b32b0cb61f53a0239ba9b6cfca`（0.410 s）
- 旧 02：`d32429bb75cbd51d39b82eab001827dcc703718b1b52af43f8853c32b7211d3b`（0.545 s）

`.import` 路径未变。Godot 重新导入后，两条缓存长度都是 0.800 s。

## 实机挂钩

走播种后浇水成功。玩法脚本未改。`AudioDirector` 仍轮换 `sfx_farm_water_01.wav` 与 `sfx_farm_water_02.wav`。

| 动作 | 画面 | 探针 |
|---|---|---|
| 第 0 块浇水成功 | `water3-01-success-01.png`：体力 10/12，地块有水点，提示已浇水 | `cue=2`，`last_sfx=water`，正在播 `sfx_farm_water_01.wav`，长度 0.800 s |
| 第 1 块浇水成功 | `water3-02-success-02.png`：体力 8/12，两块地有水点 | `cue=2`，`last_sfx=water`，正在播 `sfx_farm_water_02.wav`，长度 0.800 s |
| 第 2 块浇水成功 | `water3-03-success-01-again.png`：体力 6/12，三块地有水点 | `cue=2`，`last_sfx=water`，正在播 `sfx_farm_water_01.wav`，长度 0.800 s |

MCP 当场截到浇水成功短消息「浇了水（-1体力），长势更好。」落盘 PNG 时短消息已收起，画面仍是浇水成功后的田块。这是画面辅助，不是听辨。

日志：`water3-probe-log.txt`。

## 听辨

| 条目 | 听辨 |
|---|---|
| 浇水成功是否播到主人确认的水滴声 | 没听到 |
| 两条轮换是否都是这一条已确认声音 | 没听到 |

旧 `water-*`、`water2-*`、025 / 026 / 027 证据未覆盖。
