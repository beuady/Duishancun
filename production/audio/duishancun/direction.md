# 工作底稿：堆山村声音方向

> 本文件是 `/team-audio` 在 `team.size: individual` 下的工作底稿。只走声音设计，由声音设计一并承担方向、无障碍与接入备忘。未假装跑过完整工作室编制。
> 正式记录见 `design/audio/sound-bible.md`、`design/audio/audio-duishancun.md`、`design/quick-specs/audio-bgm-2026-12-19.md`。
> 本步不改代码、不生成或拷贝音频文件、不改 GDD 正文。审核状态：待审。

## 编制说明

- Active set（`team.size: individual`）：声音设计。
- 本轮不单独展开：audio-director、accessibility-specialist、technical-artist、gameplay-programmer、godot-specialist。方向、关键玩法画面兜底、总线与 Godot 接入备忘，都写在声音设计里。
- 开写前没有 `design/audio/sound-bible.md`，也没有 `assets/audio/`，仓库里没有 wav / ogg / mp3。声音方向从简报、GDD 与世界规则出发。

## 声音身份

田园、慢节奏、一家过日子。声音要像院子里做事：土、水、筐、缸、石板路、山风。玩家应感到日子在过，而不是在打关。

## 三条支柱

1. **慢，但不空。** 动作有一声落地，BGM 不催人。
2. **三张地图听得出地方。** 农田家园、大平镇菜市场、堆山各有自己的曲子。
3. **画面先说话。** 没体力、卖出、过夜、晴雨，都不能只靠声音。

## BGM 口径

- 6 条：三张地图 × 晴 / 雨。全部新作。雨天换曲，不靠雨声单独报天气。
- 不用早点 `morning_loop.wav`。它不得作为任何一条堆山村 BGM，也不得写成候选。
- 开局在农田家园、第 1 天必晴，起 `bgm_farm_clear`。重开真正生效后同样起这条。
- 切图交叉淡入约 0.8 秒。过夜先收束再起次日曲子。
- 面板打开时 BGM 略压低，不换曲。
- 胜负面板出现后 BGM 停掉，只留面板与重开提示。不要突然巨响，也不要另起战斗式终曲。
- 赶集日不在菜市场晴雨曲上加市井节奏层。

## 明确不做（本设计步）

- 不改 `design/game-brief.md` Out of scope。
- 不改各 GDD 的音效 Cut。
- 不改已收口故事（含雨丝故事验收里的「没有雨声」）。
- 不写实现、不下载素材、不把早点 wav 拷进本仓库。
