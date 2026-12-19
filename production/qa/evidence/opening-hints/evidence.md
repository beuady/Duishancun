# 开局三行提示实机验收

> **状态（2026-12-19）**：本目录截图与断言按旧口径验收——左上三行目的、做出第一个动作后消失。该口径已被 `design/quick-specs/opening-guidance-2026-12-19.md` 作废。下列文件内容保持原样，**不能沿用为新开局引导的验收证据**。实现新引导后，须按该规格 §5 在 `production/qa/evidence/opening-guidance/` 重拍。

> **Evidence folder**: `production/qa/evidence/opening-hints/`
> **Date**: 2026-12-19
> **Build**: Godot 4.7.2，`/Applications/Godot.app/Contents/MacOS/Godot --path . --windowed --resolution 1280x720`

窗口实机验证（1280×720），11 项断言全部通过（0 失败）。

## 截图

| 文件 | 内容 | 验证点 |
|---|---|---|
| `01-opening-hints-visible.png` | 新局开局画面，顶部 HUD 下方左上角显示三行提示：「今天有 12 体力」「米缸还有 4 份口粮」「按 T 在家过夜」，数值从实时游戏状态读取（体力 12、米缸 4 份），不挡人物行走区域 | 开局显示、实时读数、位置不挡走路 |
| `02-after-first-action-hidden.png` | 玩家做出第一个动作（向下移动）后，左上角三行提示立即消失，本局不再出现 | 首个动作后消失 |

## 行为断言核对

- 新开一局默认显示三行提示，且数值读取自 `_world.budget.stamina()`（12）与 `_world.rice_jar_food_value()`（4）：通过。
- 做出第一个动作——移动（WASD / 方向键）后立即消失：通过。
- 按 `R` 重开后重新出现一次；按 `E` 互动后立即消失：通过。
- 再次按 `R` 重开后重新出现一次；按 `T` 过夜后立即消失：通过。
