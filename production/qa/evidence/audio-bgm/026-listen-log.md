# Story 026 实机听辨记录

日期：2026-12-19  
窗口：1280×720  
命令：`godot-nofocus --path . --windowed --resolution 1280x720 -- --audio-probe`  
对照：同目录 `026-probe-log.txt`、截图 `026-*.png`、母带 `026-master.wav`（15.20 s，`afplay` 退出码 0）。

本记录覆盖播放挂钩。混音是否让动作压过 BGM、关掉声音后的画面兜底留给 story 027。  
雨天由探针在运行时把 `rain_chance` 临时调到 1.0，过夜后已改回 0.28。`data/config.json` 未改天气概率。

成功判定读 `FarmWorld.last_audio_cue`，不解析短消息。

## 该响的响了

| 状态 | 画面 | 听到 / 探针 |
|---|---|---|
| 开局家园晴 | `026-01-opening-clear.png` 第1天晴天，无雨丝 | BGM `bgm_farm_clear`，雨声未播，Music 峰值约 -35 dB |
| 开院内面板 | `026-02-yard-panel.png` | 开面板短音；BGM 仍是家园晴曲；Music 总线从 -8 dB 降到 -12 dB |
| 关面板 | 关后面板消失 | 关面板短音；Music 回到 -8 dB |
| 播种成功 | `026-03-plant-success.png` | 播种短音 |
| 浇水成功 | 探针日志 `water watered=true` | 浇水短音 |
| 收获成功 | `026-03b-harvest-success.png` | 收获短音 |
| 挑井水成功 | 探针日志浇透 1 块田 | 井水短音 |
| 采山货成功 | 探针日志山货 0→1 | 采山货短音 |
| 卖菜成功 | `026-06-market-sell.png` 存钱 47→64 | 卖出短音 |
| 腌菜成功 | `026-08b-pickle-success.png` | 腌菜短音 |
| 修院成功 | 探针日志 stage 1→2 | 修院短音 |
| 切图去菜市场 | `026-05-market-clear.png` 第1天，体力 12/12 | 切图短音；BGM 换成 `bgm_market_clear`；天数体力未重置 |
| 切回家园 | `026-07-farm-return.png` | 切图短音；BGM 回到 `bgm_farm_clear` |
| 切去堆山 | `026-08-mountain-clear.png` | BGM `bgm_mountain_clear` |
| 过夜转雨 | `026-09-overnight-weather.png` 第2天雨天，雨丝与战报在 | 院内按 T 先关面板再过夜；过夜短音；BGM `bgm_farm_rain`；共用雨声开始 |
| 雨天菜市场 | `026-10-rain-market.png` | BGM `bgm_market_rain`；雨声仍是 `amb_weather_rain_loop` |
| 雨天堆山 | `026-11-rain-mountain.png` | BGM `bgm_mountain_rain`；雨声仍是同一条 |
| 赶集日菜市场 | `026-12-market-day.png` 顶栏「赶集日」 | BGM 仍是菜市场晴曲，没有另加市井层 |
| 胜利面板 | `026-13-ending.png` | 胜利收束；Music / Ambient 峰值 -200 dB，BGM 已停 |
| 胜利后按 R | `026-14-restart-from-ending.png` 回到第1天 | 重开短音仍在；随后家园晴曲，无雨声 |
| 失败面板 | `026-15-game-over.png` | 失败收束；BGM 已停 |
| 失败后按 R | `026-16-restart-from-fail.png` | 重开短音仍在 |
| 平时按 R | 探针日志 day=1 rainy=false | 重开短音；现行代码立刻 `_reset()` |

走路过程中没有脚步声。重开音挂在 `_reset()` 真正执行之后，不挂在按键探测的其他路径。

## 失败时没播成功音

| 拒绝 | 结果 |
|---|---|
| 缺钱播种 | 短消息「钱不够」；没有播种音，也没有拒绝音 |
| 没体力播种 | `026-04-stamina-deny.png` 体力 0/12，提示写出所需与剩余；有拒绝音，没有播种音 |
| 未成熟地再按 E | 没有收获音 |
| 背篓满收获 | 短消息「背篓空间不足（24/24…）」；没有收获音，也没有拒绝音 |
| 缺钱修院 | 没有修院音，也没有拒绝音 |
| 田间按 T | 过夜被拒绝；没有过夜音，也没有拒绝音 |

## 母带

`026-master.wav` 是本轮窗口实机 Master 总线录音。峰值到 0 dBFS，综合约 -19 dBFS。动作是否压过曲子、有没有削波，由 story 027 收口。

## 截图

同一状态只留一张。开局、切图、晴雨、过夜、成功、拒绝、面板、赶集、胜负、重开见上表文件名。
