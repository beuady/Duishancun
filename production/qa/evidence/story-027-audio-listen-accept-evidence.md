# Story 027 验收签收：听辨验收：混音让路、画面兜底与规格全文收口

> **Story**: `production/epics/duishancun/story-027-audio-listen-accept.md`
> **Type**: Visual/Feel
> **Evidence folder**: `production/qa/evidence/audio-bgm/`
> **Stamp**: `production/qa/evidence/audio-bgm/027-stamp.txt`
> **Build**: Godot 4.7.2。关声音后的画面仍用已有 `027-*.png`。合回后实机见 `production/qa/evidence/ux-feel-merge/`。HEAD 收口时为 `ef8bfe3`。

## 截图

关声音后的画面证据仍用已有 027 截图，本轮未重拍。

| 文件 | 内容 | 对应 AC |
|---|---|---|
| `audio-bgm/027-01-opening-clear.png` | 第1天（晴天），体力 12/12，无雨丝 | 开局晴天画面 |
| `audio-bgm/027-07-rain-farm.png` | 第2天（雨天），顶栏雨天，雨丝仍在，过夜战报 | 雨天画面 |
| `audio-bgm/027-08-rain-market.png` | 菜市场雨天，雨丝仍在 | 雨天跨图画面 |
| `audio-bgm/027-09-rain-mountain.png` | 堆山雨天，雨丝仍在 | 雨天跨图画面 |
| `audio-bgm/027-03b-stamina-deny.png` | 体力 0/12，拒绝提示写出所需与剩余 | 没体力画面 |
| `audio-bgm/027-05-market-sell.png` | 卖出后面板、存钱 64 文、短消息 | 卖出画面 |
| `audio-bgm/027-10-ending.png` | 胜局面板「安居乐业」 | 胜负画面 |
| `audio-bgm/027-12-game-over.png` | 负局面板「一家挨饿散伙」 | 胜负画面 |
| `audio-bgm/027-15-muted-opening-clear.png` | 关声音后第1天（晴天），无雨丝 | 关声音后晴雨 |
| `audio-bgm/027-16-muted-rain-overnight.png` | 关声音后第2天（雨天），雨丝、体力回满、战报 | 关声音后晴雨与过夜 |
| `audio-bgm/027-17-muted-stamina-deny.png` | 关声音后体力 0/12，拒绝提示仍在 | 关声音后没体力 |
| `audio-bgm/027-18-muted-market-sell.png` | 关声音后存钱 67 文，背篓白菜 0，短消息卖出 | 关声音后卖出 |
| `audio-bgm/027-19-muted-ending.png` | 关声音后胜局面板 | 关声音后胜负 |
| `audio-bgm/027-20-muted-game-over.png` | 关声音后负局面板 | 关声音后胜负 |
| `audio-bgm/027-21-market-day.png` | 第3天（晴天）赶集日，顶栏「赶集日」，菜市场标题仍在 | 赶集日画面 |
| `ux-feel-merge/05-r-confirm.png` | 合回后按 R 先出确认框，未重开 | 重开口径（画面） |
| `ux-feel-merge/06-esc-cancel.png` | 合回后 Esc 取消，仍停在堆山 | 重开口径（画面） |
| `ux-feel-merge/08-enter-restart-spawn.png` | 合回后 Enter 才回到第1天家园开局 | 重开口径（画面） |
| `ux-feel-merge/02-water-success.png` | 合回后浇水成功画面 | 浇水画面 |

## 听辨

主人听辨结论，按原话记录：

- 总体很不错。浇水的声效改一下，更像浇水一些。
- 嗯，6条都顺。
- 先用吧。指带水滴的洒水试听，已换进游戏，提交 `b6be815`。

执行方各轮听辨都记为没听到。`027-listen-log.md`、`water3-listen-log.md`、`bgm-remake-log.md` 与合回后 `ux-feel-merge/observe.md` 凡涉及听感都写没听到。合回后实机记录：浇水成功会播 0.800 秒的 `sfx_farm_water_01.wav`。播放记录不能写成执行方听到。

## 签收

- [x] Approved — 程序：关声音后 027 截图仍能从画面判断晴雨、没体力、卖出、过夜与胜负；合回后确认框画面与浇水播放记录已核对
- [x] Approved — 美术：本故事不改画面资产；关声音后顶栏、天空色、雨丝与面板仍按已有截图可读
- [x] Approved — 策划：主人听辨原话已记录；浇水按主人「先用吧」沿用水滴洒水；玩法数值未改

签收人：主人听辨 / Solo　日期：2026-12-20
