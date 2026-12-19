# Story 005 实机验收证据：地会累（连作减产、轮作休耕恢复）

- **Story**: `production/epics/duishancun/story-005-soil.md`
- **日期**: 2026-12-19
- **引擎**: Godot 4.7.2（1280×720 窗口实机验证）
- **解析检查**: `godot-parse-check.gd` 4/4 `ok`（`src/farm/soil.gd`、`src/config/game_config.gd`、`src/world/farm_world.gd`、`src/main/main.gd`）

## 验收结果

| AC | 验收标准 | 结果 | 实机观测与截图 |
|---|---|---|---|
| AC-1 | 每块地有肥力值（初始 3，上限 3） | PASS | 15 块地开局肥力均为 3，`last_crop = -1`；见 `01-opening-fertility-3.png` |
| AC-2 | 连续种同一种作物、收获后该地肥力 −1；换一种作物收获后肥力 +1（至多回到 3） | PASS | 地块 0 首次收白菜得 2 份（肥力仍 3）；第 2 次连作白菜肥力 3→2 得 1 份（`02-monocrop-drop-to-2.png`）；地块 1 肥力 2 时换种萝卜收获，肥力 2→3 得 2 份（`04-rotation-and-fallow-recovery.png`） |
| AC-3 | 肥力决定产量：3 → 2 份，2 → 1 份，1 → 1 份且提示这块地该休耕了 | PASS | 地块 0 第 3 次连作白菜，肥力 2→1、产量 1 份，消息输出「地力降至1，这块地该休耕了！」；见 `03-fertility-1-rest-warning.png` |
| AC-4 | 地空着过一个夜晚（休耕）恢复 1 点肥力 | PASS | 当天收获后当晚过夜（`harvested_today == true`）不恢复；之后连续空置 2 个完整夜晚，地块 0 肥力依次 1→2→3 且 `rested = true`，再种白菜恢复满产 2 份 |
| AC-5 | 地块当前肥力在地图上可辨认（土色深浅或数字） | PASS | 地图上每块地同时以三档土色深浅 + 左下角数字（`3` / `2` / `1休`）标识，站在地块旁提示行也显示 `肥力X` / `肥力1·休`；见 `04-rotation-and-fallow-recovery.png` |
| AC-6 | 15 块地不能一直全种同一种作物还拿满产——想拿 2 份就得换着种 | PASS | 15 块地全部连续两次收获白菜，第二次每块均只收 1 份、肥力降至 2 |

## 边界补充核验

- **背篓满拒绝收获**：背篓 23/24 时收获产量 2 份的成熟地，整次拒绝，地块保持成熟且肥力、`last_crop` 不变。
- **重开清零**：按 `R` 重开后 15 块地全部恢复肥力 3、`last_crop = -1`、`harvested_today = false`、`rested = false`（`05-restart-reset.png`）。
- **雨天湿润边界**：`_roll_day_conditions` 下雨仅将未成熟已种地标为 `watered = true`，不影响已成熟地块。
