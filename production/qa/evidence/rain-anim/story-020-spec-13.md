# 短规格 Acceptance Criteria 全文 13 条手测记录

窗口 1280×720。雨天由运行中临时 `rain_chance=1.0` 后过夜得到。`data/config.json` 的 `weather.rain_chance` 仍为 `0.28`。

1. **雨天雨丝在动。** 通过。`06-rain-burst-00.png`–`06-rain-burst-04.png`。
2. **雨丝连续推进，不闪成噪点。** 通过。同上连拍。
3. **方向是斜向下。** 通过。`05-rain-layers-opening.png`。
4. **落到下沿后从上面接回。** 通过。`07-rain-after-wrap.png`。
5. **不从侧面飞入，右侧不长时间无雨。** 通过。`story-020-probe-log.txt` 的 `right_mid_hits=0`；静帧右侧有雨。右缘 80 像素条带曾连续约 1 秒计数为 0。
6. **远近两层能分开。** 通过。`05-rain-layers-opening.png`。
7. **格子不像贴图。** 通过。`05-rain-layers-opening.png`。
8. **顶栏字仍可读。** 通过。`05-rain-layers-opening.png`。
9. **底栏不被盖住。** 通过。`05` 与 `09-rain-planted-hint.png`。
10. **可玩区字和作物仍能认。** 通过。`05` 与 `09`。
11. **晴天无雨丝。** 通过。`01-clear-day1.png`。
12. **三张地图都看得到同一套雨。** 通过。`05`、`11-rain-market.png`、`13-rain-mountain.png`。
13. **No regression。** 通过。第 1 天晴；雨天播种即湿；过夜后未熟田仍湿；无雨声；切图与开面板后仍是雨天有雨丝。
