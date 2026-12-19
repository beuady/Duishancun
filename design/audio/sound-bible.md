# Sound Bible: 堆山村

> **Location**: `design/audio/sound-bible.md`
> **Owned By**: 声音设计（`team.size: individual`，本轮不另开音频指导编制）
> **Status**: 待审
> **Date**: 2026-12-19
> **Related**: `design/audio/audio-duishancun.md`、`design/quick-specs/audio-bgm-2026-12-19.md`

本圣经描述堆山村以后该有的声音。现行简报 Out of scope 仍写音效不做，各 GDD 仍写音效 Cut。审核通过前，那些正文保持原样；本文件不代替通过后的范围改写。

## Audio Vision

### Sonic Identity

堆山村听起来像一家在院子里过日子：土、井、筐、缸、石板路、山风。节奏慢，动作有一声落地，曲子不催人赶路。雨天可以换一层更湿的曲子，但晴雨仍先看天空、雨丝和顶栏。

### Audio Pillars

1. **田园慢日子**：声音服务种、浇、收、卖、过夜，不做成战斗或竞赛。
2. **三张地图分得开**：农田家园、大平镇菜市场、堆山各有自己的 BGM。人走到哪，曲子跟到哪。
3. **画面先于声音**：没体力、卖出、过夜、胜负、晴雨，都必须仍能从画面读出。关掉声音也能把这一天过完。

### Reference Games / Media

| Reference | What to Take From It | What to Avoid |
| ---- | ---- | ---- |
| 田园经营里常见的木管、拨弦、轻打击 | 慢速、可循环、不抢动作 | 史诗管弦、战斗鼓点 |
| 乡村环境录音 | 雨、风、远鸟、集市远嗡 | 突然炸雷、可辨认的叫卖词、NPC 对白 |

本轮未指定具体参考曲名。上表只约束气质。

---

## Music Direction

### Style and Genre

慢速田园小品。速度大约每分钟 72–88 拍。旋律短，留白多，适合一天里反复听。

### Instrumentation Palette

- **Core instruments**: 木吉他或琵琶一类拨弦、箫或笛一类气息、轻木鱼或框鼓。
- **Accent instruments**: 雨天可加更湿的铺底或更疏的音符；菜市场可加一点市井节奏，但仍无人声唱词。
- **Avoid**: 电子舞曲、战斗铜管、恐怖铺底、带歌词的歌。

### Adaptive Music System

BGM 按地图和晴雨分成 6 条，雨天换曲，不靠雨声单独传达天气。

| Game State | Music Behavior | Transition |
| ---- | ---- | ---- |
| 农田家园 · 晴 | `bgm_farm_clear`：院子与田，最稳 | 开局、切回家园且当日晴时起 |
| 农田家园 · 雨 | `bgm_farm_rain`：同一地方，更湿、更疏 | 过夜后天晴转雨，或雨天切回家园 |
| 大平镇菜市场 · 晴 | `bgm_market_clear`：石板街与摊位，稍亮 | 从家园东口切入且当日晴 |
| 大平镇菜市场 · 雨 | `bgm_market_rain`：集市仍在，节奏收住 | 雨天进入菜市场，或人在菜市场时天气已是雨 |
| 堆山 · 晴 | `bgm_mountain_clear`：坡与林，更空 | 从家园北口切入且当日晴 |
| 堆山 · 雨 | `bgm_mountain_rain`：山雨，仍能听见动作 | 雨天进入堆山 |
| 面板打开 | 不换曲，BGM 略压低 | 开院内或卖菜面板 |
| 过夜 | 先收束当前曲，播过夜音 | 次日按所在地图与新天气起曲。现行过夜后仍在家园 |
| 胜负面板 | BGM 收到很轻或停 | 只留面板与按 R 提示 |
| R 重开 | 停掉本局曲子 | 回到第 1 天家园晴天曲 |

赶集日不另换一套战斗式高潮曲。赶集仍看顶栏「赶集日」和菜市场标题。

### Music Rules

- 6 条 BGM 都要能无缝循环，单条长度建议 60–120 秒。
- 切图用约 0.8 秒交叉淡入，不要先静音再突然起。
- 晴雨换曲跟 `is_rainy` 走，与天空色、雨丝同一时刻切换。第 1 天必晴。
- 同时只播一条地图 BGM。雨声是环境层，不是第二条主旋律。
- 音乐让路给动作音。玩家应先听见播种、浇水、卖出，再听见曲子。

---

## Sound Effects

### SFX Palette

| Category | Description | Style Notes |
| ---- | ---- | ---- |
| Player Actions | 播种、浇水、收获、挑井水、采山货、腌菜、修院 | 实物声，短，可重复 |
| Environment | 雨声；家园、集市、堆山底噪 | 循环，很轻，不报玩法状态 |
| Feedback | 卖出、过夜、没体力拒绝、R 重开 | 清楚，但不吓人 |
| UI | 开面板、关面板、切图 | 轻，连按也不烦 |
| Movement | 走路 | 本版省略脚步 |

### Audio Feedback Priority

同时发声时按这个顺序让路：

1. 没体力拒绝、本局结束
2. 玩家刚做成的动作（播种、浇水、收获、挑井水、采山货、卖菜、腌菜、修院、过夜）
3. 开面板、关面板、切图、R 重开
4. 地图 BGM
5. 雨声与地方底噪

### SFX Rules

- 成功才播成功音。体力不够、钱不够、背篓满，不播对应的成功音。
- 同一动作每分钟会响多次的，至少准备 2 个变体，避免同一声砸耳朵。优先：播种、浇水、收获。
- 玩法音效用 2D 播放即可。本版镜头是俯视经营，不做复杂 3D 衰减。
- 动作音在动作生效的同一帧或下一帧响起。
- 走路脚步本版省略。角色仍靠行走帧表示在动。
- 不因压价播放警报声。

---

## Mixing

### Mix Bus Structure

| Bus | Content | Target Level |
| ---- | ---- | ---- |
| Master | 全部 | 0 dB，限幅，不削波 |
| Music | 6 条 BGM | 约 -16 dBFS 峰值附近，低于动作音 |
| SFX | 动作、拒绝、面板、切图、过夜、重开 | 约 -8 dBFS 峰值附近 |
| Ambient | 雨声与三张地图底噪 | 约 -22 dBFS 峰值附近 |

本版无对白总线。

### Mixing Rules

- 动作音必须压过 BGM。听不清播种或卖出，就是音乐太大。
- 雨声不得盖过动作音，也不得成为判断雨天的唯一办法。
- 面板打开时 BGM 降约 4 dB，关面板后回到原电平。
- 默认混音在扬声器和耳机上都应能听清动作。
- 实现时应能分别调节音乐、音效、环境。本设计步不改设置界面。

### Dynamic Range

- 目标综合响度约 -16 LUFS，真峰值不超过 -1 dBTP。
- 音效只做很轻的压缩。BGM 保持慢曲子自己的起伏，不做电台式压平。
- 拒绝音用闷、短，不用高频尖啸，也不做突然巨响。

---

## Technical Specifications

### Format Requirements

| Type | Format | Sample Rate | Bit Depth | Notes |
| ---- | ---- | ---- | ---- | ---- |
| Music | OGG | 44.1 kHz | 16 bit | 循环，可流式 |
| SFX | WAV | 44.1 kHz | 16 bit | 短音，进内存 |
| Ambient | OGG | 44.1 kHz | 16 bit | 循环 |

本步不生成、不下载这些文件。上表只约束以后的资产。

### Naming Convention

`[category]_[place]_[name]_[weather_or_var].ext`

- 例：`bgm_farm_clear.ogg`、`bgm_market_rain.ogg`
- 例：`sfx_farm_plant_01.wav`、`sfx_ui_panel_open.wav`
- 例：`amb_weather_rain_loop.ogg`、`amb_map_mountain_loop.ogg`

### Memory Budget

- 桌面与 Web 合计音频内存目标：不超过 32 MB。
- 短音效进内存；BGM 与环境循环可流式。
- 本版曲子少，优先保证 6 条 BGM 能切、能循环。

---

## Accessibility

- 没体力、卖出、过夜、晴雨、赶集、米缸缺口、胜负，都必须仍有画面。细则见 `design/audio/audio-duishancun.md`。
- 本版无对白，动作结果继续走现行短消息，约 3.5 秒。
- 关键拒绝不用只靠一声。顶栏体力数字和黄字必须还在。
- 提供以后可关的突然音：本版拒绝音和过夜音都保持短、中等响度。
- 实现阶段再做分总线音量。本设计步不改 HUD。
