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

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | 一天有预算：体力 12 与只在家过夜 | Logic | Complete | N/A |
| 002 | 米缸与背篓分开：晚饭吃你留的、卖菜卖你挑的 | Integration | Ready | N/A |
| 003 | 库存会变：背篓上限与速生菜变蔫 | Logic | Ready | N/A |
| 004 | 市场会压价：卖多了跌价、隔天回涨 | Logic | Ready | N/A |
| 005 | 地会累：连作减产、轮作休耕恢复 | Logic | Ready | N/A |
| 006 | 余粮加工：腌菜 / 干菜 | Integration | Ready | N/A |
| 007 | 底图：农田家园（`Scenes/map_farm_home.tscn`，田块 / 小院 / 塘） | Visual/Feel | Ready | N/A |
| 008 | 底图：菜市场（大平镇，`Scenes/map_market.tscn`，摊位 / 卖菜点） | Visual/Feel | Ready | N/A |
| 009 | 底图：山上（`Scenes/map_mountain.tscn`，小道 / 山顶 / 采集点） | Visual/Feel | Ready | N/A |
