# Epic: 堆山村

> **Status**: In progress
> **Brief**: `design/game-brief.md`
> **Engine**: Godot 4.7.2 (GDScript)
> **Tier**: minimal — no GDD, control manifest or ADRs; the brief is the design record.

## Goal

一天只有这么多力气：种什么、留几口人的饭、卖哪筐菜，都得你算——算对了，老瓦房才盖得成两层红砖楼。

## Scope

brief 的 6 条 Features：

1. 一天有预算：体力 12 是当天全部家当，T 只在自家过夜
2. 米缸与背篓分开：晚饭吃你留的、卖菜卖你挑的
3. 库存会变：背篓有上限，速生菜隔天蔫、价值减半
4. 市场会压价：同一作物卖多下滑、隔天回涨；赶集日 1.6x 保留
5. 地会累：连作减产，轮作或休耕恢复
6. 余粮加工：腌菜/干菜，用体力把吃不完的菜做成不烂的高价货

## Build order（brief 的顺序）

1. 米缸/背篓分配 + T 只在自家过夜 ← 决定与代价的地基
2. 变质 + 压价 ← 把「现在卖还是留着」变成真问题
3. 地力连作 + 腌菜加工 ← 第二个十天靠做法赚更多
4. 反馈可读性 ← 压价、米缸、地力要看得见（跨 story 的收尾，不是独立 Features 项）

## Stories

按 `design/gdd/systems-index.md` 的顺序执行（Story 编号保持不变，仅调整执行顺序）：

| Order | System | Story | Layer | Type | Status | ADR |
|-------|--------|-------|-------|------|--------|-----|
| 1 | 1 作物与物品数据表 | 无独立 story（数据在 `data/config.json`） | Foundation | — | — | N/A |
| 2 | 2 世界地图与场景切换 | 007 农田家园 / 008 菜市场 / 009 山上 | Foundation | Visual/Feel | Complete | N/A |
| 3 | 3 日程与天气 | 无独立 story（并入 001 的过夜与天气结算、004 的赶集日） | Foundation | — | — | N/A |
| 4 | 5 体力与过夜结算 | 001 一天有预算：体力 12 与只在家过夜 | Core | Logic | Complete | N/A |
| 5 | 7 背篓与库存变质 | 003 库存会变：背篓上限与速生菜变蔫 | Core | Logic | Complete | N/A |
| 6 | 4 移动与互动 | 无独立 story（E / U 键与拨菜面板并入 002） | Core | — | — | N/A |
| 7 | 8 米缸与安居度 | 002 米缸与背篓分开 | Core | Integration | Complete | N/A |
| 8 | 9 市场与动态定价 | 004 市场会压价：卖多了跌价、隔天回涨 | Feature | Logic | Complete | N/A |
| 9 | 6 农耕与地力 | 005 地会累：连作减产、轮作休耕恢复 | Feature | Logic | Complete | N/A |
| 10 | 10 余粮加工 | 006 余粮加工：腌菜 / 干菜 | Feature | Integration | Complete | N/A |
| 11 | 11 家园升级与胜负 | 010 家园升级与胜负：攒钱盖房、安居乐业或一家散伙 | Feature | Logic | Complete | N/A |
| 12 | 12 HUD 与可读性反馈 | 无独立 story（跨 story 收尾，见 Build order 第 4 步） | Presentation | — | — | N/A |
| 13 | 6 农耕与地力 / 12 HUD 与可读性反馈 | 011 先补地：空地浅垄与地累留在地上 | Presentation | Visual/Feel | Complete | N/A |
| 14 | 6 农耕与地力 / 12 HUD 与可读性反馈 | 012 先补地：刚收完、还没歇成与休耕留在地上 | Presentation | Visual/Feel | Complete | N/A |
| 15 | 6 农耕与地力 / 12 HUD 与可读性反馈 | 013 先补地：作物叠层、可收标与禁挡 | Presentation | Visual/Feel | Complete | N/A |
| 16 | 12 HUD 与可读性反馈 | 014 开局收字与一条行动句 | Presentation | UI | Complete | N/A |
| 17 | 12 HUD 与可读性反馈 | 015 开局视觉焦点：西田北排描边与向下箭头 | Presentation | Visual/Feel | Complete | N/A |
| 18 | 12 HUD 与可读性反馈 | 016 引导收起、分步露出与红砖楼短句 | Presentation | Integration | Complete | N/A |
| 19 | 4 移动与互动 | 017 市场拟卖份数点按与长按连调 | Core | Integration | Complete | N/A |
| 20 | 4 移动与互动 | 018 市场长按停调、换行复位与卖出键回归 | Core | Integration | Complete | N/A |
| 21 | 12 HUD 与可读性反馈 | 019 雨丝在可玩带内斜向下落并循环接回 | Presentation | Visual/Feel | Complete | N/A |
| 22 | 12 HUD 与可读性反馈 | 020 远近两层、打散可读与三张地图同一套雨 | Presentation | Visual/Feel | Complete | N/A |
| 23 | 12 HUD 与可读性反馈 | 021 没体力时按动作键前就能看见拒绝原因 | Presentation | UI | Complete | N/A |
| 24 | 2 世界地图与场景切换 | 022 家园北口去堆山只切一次且落地必须是堆山 | Foundation | Integration | Complete | N/A |
| 25 | 4 移动与互动 | 023 按 R 先出确认弹窗，Enter 重开，Esc 取消 | Core | UI | Complete | N/A |
| 26 | 4 移动与互动 | 024 确认弹窗打开期间冻结面板键、拨菜、滚轮与卖菜 Enter | Core | Integration | Complete | N/A |
| 27 | 音效与背景音乐 | 025 声音资产初稿：6 条新作 BGM、共用雨声、底噪与必做短音 | Polish | Config/Data | Complete | N/A |
| 28 | 音效与背景音乐 | 026 播放挂钩：分地图晴雨 BGM、雨声底噪与必做短音 | Polish | Integration | Complete | N/A |
| 29 | 音效与背景音乐 | 027 听辨验收：混音让路、画面兜底与规格全文收口 | Polish | Visual/Feel | Complete | N/A |
