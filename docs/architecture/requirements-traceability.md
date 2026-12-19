# Architecture Traceability Index

Last Updated: 2026-12-17
Engine: Godot 4.7.2
Last Review: docs/architecture/architecture-review-2026-12-17b.md

## Coverage Summary

- Total requirements: 31
- Covered (Accepted): 31 (100%)
- Covered (Proposed): 0
- Partial: 0
- Gaps: 0

五份 ADR 都已 Accepted。覆盖记为 ✅。同日早先的审查仍是 CONCERNS，因为那时还是 Proposed。

## Full Matrix

| Requirement ID | GDD | System | Requirement | ADR Coverage | Status |
|---|---|---|---|---|---|
| TR-crop-item-data-001 | crop-item-data.md | 作物与物品数据表 | 统一 schema 与 kind | ADR-0002 | ✅ |
| TR-crop-item-data-002 | crop-item-data.md | 作物与物品数据表 | 启动加载一次，运行中只读 | ADR-0002 | ✅ |
| TR-crop-item-data-003 | crop-item-data.md | 作物与物品数据表 | 校验失败即停，未知 id 不回退 | ADR-0002 | ✅ |
| TR-world-map-001 | world-map.md | 世界地图 | 三张图、星型 Portal、Marker | ADR-0003 | ✅ |
| TR-world-map-002 | world-map.md | 世界地图 | 切图不重置玩法，地块 15 | ADR-0003 | ✅ |
| TR-world-map-003 | world-map.md | 世界地图 | 切换锁、冷却、缺 Marker 不崩 | ADR-0003, ADR-0004 | ✅ |
| TR-calendar-weather-001 | calendar-weather.md | 日程与天气 | 只有过夜推进天数 | ADR-0001 | ✅ |
| TR-calendar-weather-002 | calendar-weather.md | 日程与天气 | 第 1 天晴，其后按概率下雨并只打湿未熟地 | ADR-0001, ADR-0005 | ✅ |
| TR-calendar-weather-003 | calendar-weather.md | 日程与天气 | 赶集日无放回抽作物，山货不进池 | ADR-0005 | ✅ |
| TR-calendar-weather-004 | calendar-weather.md | 日程与天气 | 独立 RNG，不靠全局随机 | ADR-0005 | ✅ |
| TR-movement-interaction-001 | movement-interaction.md | 移动与互动 | 只有 NONE 走路，对角线归一化 | ADR-0004, ADR-0003 | ✅ |
| TR-movement-interaction-002 | movement-interaction.md | 移动与互动 | E 与提示同一优先级 | ADR-0004 | ✅ |
| TR-movement-interaction-003 | movement-interaction.md | 移动与互动 | 院内与市场键位，含 U 与 P | ADR-0004 | ✅ |
| TR-movement-interaction-004 | movement-interaction.md | 移动与互动 | T、R，忽略连发 | ADR-0004 | ✅ |
| TR-movement-interaction-005 | movement-interaction.md | 移动与互动 | 失败后只剩 R | ADR-0004 | ✅ |
| TR-stamina-day-cycle-001 | stamina-day-cycle.md | 体力与过夜 | 先校验再扣体力 | ADR-0002 | ✅ |
| TR-stamina-day-cycle-002 | stamina-day-cycle.md | 体力与过夜 | 只在院内过夜 | ADR-0001, ADR-0004 | ✅ |
| TR-stamina-day-cycle-003 | stamina-day-cycle.md | 体力与过夜 | 7 步、步骤 3 后可终止、单帧 | ADR-0001 | ✅ |
| TR-farming-soil-001 | farming-soil.md | 农耕与地力 | 15 块地及其字段 | ADR-0002, ADR-0003 | ✅ |
| TR-farming-soil-002 | farming-soil.md | 农耕与地力 | 步骤 2 生长与休耕 | ADR-0001 | ✅ |
| TR-farming-soil-003 | farming-soil.md | 农耕与地力 | 播种浇水收获原子拒绝，水井保留 | ADR-0002 | ✅ |
| TR-basket-inventory-001 | basket-inventory.md | 背篓 | 与米缸分开，有容量 | ADR-0002 | ✅ |
| TR-basket-inventory-002 | basket-inventory.md | 背篓 | 步骤 4 变蔫，拨回即蔫 | ADR-0001 | ✅ |
| TR-rice-jar-wellbeing-001 | rice-jar-wellbeing.md | 米缸与安居 | 晚饭只吃米缸，归零则停 | ADR-0001 | ✅ |
| TR-market-pricing-001 | market-pricing.md | 市场 | 逐份压价，下限 400 | ADR-0002 | ✅ |
| TR-market-pricing-002 | market-pricing.md | 市场 | 步骤 5 回涨，市场不抽签 | ADR-0001, ADR-0005 | ✅ |
| TR-market-pricing-003 | market-pricing.md | 市场 | 只卖背篓；山货与加工品不走压价 | ADR-0002 | ✅ |
| TR-food-processing-001 | food-processing.md | 余粮加工 | 只有院内 P，单价写死 | ADR-0002, ADR-0004 | ✅ |
| TR-homestead-progression-001 | homestead-progression.md | 家园 | U 升级，胜利只在步骤 7 | ADR-0001, ADR-0002, ADR-0004 | ✅ |
| TR-hud-feedback-001 | hud-feedback.md | HUD | 只读，作物总价走市场函数 | ADR-0002 | ✅ |
| TR-hud-feedback-002 | hud-feedback.md | HUD | 画面跟随模式，两个终局面板 | ADR-0004 | ✅ |

✅ = Covered (Accepted)。五份 ADR 的 Status 都是 Accepted。

## Known Gaps

无 ❌。

现有 `production/epics/duishancun/story-*.md` 不引用这些 TR-ID。那是 story 还没改口，不是本矩阵的需求缺口。

## Superseded Requirements

无。注册表为新建，没有被替换的 ID。
