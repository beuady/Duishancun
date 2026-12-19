# `data/config.json` — what each value does

Every balance number the 堆山村 slice reads lives in `data/config.json`; code
never hardcodes one. This file gives each value a line: what it controls and
where it is read. Tune the JSON, not the scripts.

## `day`

| Key | Value | What it does |
|-----|-------|--------------|
| `day.stamina_max` | 12 | The whole day's stamina allowance. Set at the start of day 1 and again after every overnight (`DayBudget`). |
| `day.action_costs.plant` | 1 | Stamina one planting costs (`FarmWorld.plant_at`). |
| `day.action_costs.water_plot` | 1 | Stamina watering a single plot costs (`FarmWorld.water_plot`). |
| `day.action_costs.water_field` | 2 | Stamina carrying well water over the whole field costs (`FarmWorld.water_field`). |
| `day.action_costs.forage` | 3 | Stamina one trip up the mountain costs (`FarmWorld.forage`). |

## `crops` (one row per crop)

| id | name | days | seed | price | food | tier | wilts | color |
|----|------|------|------|-------|------|------|-------|-------|
| `hong_taicai` | 红苔菜 | 2 | 2 | 5 | 1 | 速生 | true | `#d14059` |
| `suanmiao` | 蒜苗 | 2 | 2 | 5 | 1 | 速生 | true | `#73d173` |
| `baicai` | 白菜 | 3 | 3 | 7 | 2 | 口粮 | false | `#ccf0b8` |
| `luobo` | 萝卜 | 3 | 3 | 7 | 2 | 口粮 | false | `#f2e6e6` |
| `dabiandou` | 大扁豆 | 4 | 4 | 11 | 2 | 均衡 | false | `#947542` |
| `xihulu` | 西葫芦 | 4 | 4 | 11 | 2 | 均衡 | false | `#4db852` |
| `sijidou` | 四季豆 | 4 | 5 | 13 | 2 | 均衡 | false | `#5cc770` |
| `piaogua` | 瓢瓜 | 5 | 6 | 16 | 2 | 均衡 | false | `#9edb6b` |
| `caomi` | 糙米 | 5 | 6 | 17 | 3 | 主粮 | false | `#e0c257` |
| `dasuan` | 大蒜 | 6 | 8 | 23 | 1 | 高价 | false | `#f5f0d1` |
| `nangua` | 南瓜 | 6 | 9 | 26 | 3 | 高价 | false | `#f58a24` |

`days` = days of growth to ripen, `seed` = seed price in 文, `price` = base
market price in 文, `food` = portions one harvested unit feeds, `tier` = the
label shown when selecting seed, `wilts` = the basket ages this crop overnight
(`CropType`; missing or non-bool aborts load), `color` = the plot marker colour.

## `start`

| Key | Value | What it does |
|-----|-------|--------------|
| `start.money` | 50 | Cash the family begins day 1 with. |
| `start.family` | 4 | Mouths to feed each night; also the opening family size. |
| `start.day` | 1 | Calendar day the run begins on; drives rain/market rolling. |
| `start.basket.caomi` | 2 | 糙米 portions already in the basket on day 1 (available to sell or pour into the rice jar). |
| `start.rice_jar.baicai` | 2 | 白菜 portions already in the rice jar on day 1 (2 × 2 = 4 dinner portions, enough for night 1). |

## `welfare`

| Key | Value | What it does |
|-----|-------|--------------|
| `welfare.start` | 65 | 安居 (family welfare) at day 1. |
| `welfare.max` | 100 | Ceiling 安居 can climb to. |
| `welfare.ending_threshold` | 80 | 安居 needed for the 安居乐业 ending once the brick house stands. |
| `welfare.fail_threshold` | 0 | 安居 at or below which「一家挨饿散伙」triggers and ends the run. |

## `harvest`

| Key | Value | What it does |
|-----|-------|--------------|
| `harvest.yield` | 2 | Portions picked per harvest. |
| `harvest.growth_watered_days` | 2 | Growth days a watered crop gains overnight. |
| `harvest.growth_dry_days` | 1 | Growth days an unwatered crop gains overnight. |

## `basket`

| Key | Value | What it does |
|-----|-------|--------------|
| `basket.capacity` | 24 | Maximum units in the basket. A harvest or forage that does not fit is refused whole (`Basket.can_accept`). |
| `basket.wilt_shelf_nights` | 1 | Nights a `wilts` crop stays fresh in the basket. Other crops have no timer (`Basket.advance_spoilage`). |
| `basket.wilt_price_ratio` | 0.5 | Multiplier on the day's market price for a wilted portion (`MarketStall.quote_crop_sale`). |
| `basket.wilt_price_min` | 1 | Lowest wilted sale price, in 文. |
| `basket.wilt_food_penalty` | 1 | Food points removed from one wilted portion (`RiceJar.unit_food`). |
| `basket.wilt_food_min` | 1 | Lowest food value of a wilted portion. 红苔菜 and 蒜苗 stay at 1. |

## `house`

| Key | Value | What it does |
|-----|-------|--------------|
| `house.stage2_cost` | 200 | 文 to repair the yard and marry off the eldest (house stage 1 → 2). |
| `house.stage2_family` | 3 | Mouths to feed after the eldest marries out. |
| `house.stage2_welfare_gain` | 15 | 安居 gained by the stage-2 upgrade. |
| `house.stage3_cost` | 500 | 文 to build the two-storey brick house (stage 2 → 3). |
| `house.stage3_family` | 2 | Mouths to feed after the second child marries out. |
| `house.stage3_welfare_gain` | 20 | 安居 gained by the stage-3 upgrade. |

## `food`

| Key | Value | What it does |
|-----|-------|--------------|
| `food.portions_per_person` | 1 | Dinner food portions consumed per family member each night (`FarmWorld.dinner_need`). |
| `food.welfare_gain_full` | 4 | 安居 gained by a night where every mouth is fed from the rice jar. |
| `food.welfare_loss_per_portion` | 7 | 安居 lost per portion still missing after the night's meal. |
| `food.wild_goods_food` | 2 | Portions one bundle of mountain goods covers at dinner when stored in the rice jar. |
| `food.transfer_batch_size` | 4 | Units moved per batch transfer between basket and rice jar at home (`FarmWorld`). |

## `weather`

| Key | Value | What it does |
|-----|-------|--------------|
| `weather.rain_chance` | 0.28 | Chance per overnight that the new day is rainy. |
| `weather.rain_from_day` | 2 | First day rain may fall; rain auto-waters the planted field. |

## `audio`

| Key | Value | What it does |
|-----|-------|--------------|
| `audio.crossfade_seconds` | 0.8 | Seconds to crossfade map BGM and map beds on a portal or weather change (`AudioDirector`). |
| `audio.panel_duck_db` | 4.0 | How far the Music bus drops while the yard or market panel is open. Closing the panel restores it. |
| `audio.music_volume_db` | -8.0 | Default Music bus level. Story 027 still owns whether action cues sit clearly above BGM. |
| `audio.sfx_volume_db` | 0.0 | Default SFX bus level for action, panel, map, overnight and restart cues. |
| `audio.ambient_volume_db` | -6.0 | Default Ambient bus level for the three map beds. |
| `audio.rain_volume_db` | -4.0 | Extra trim on the shared rain loop player, on top of the Ambient bus. |

## `market`

| Key | Value | What it does |
|-----|-------|--------------|
| `market.period_days` | 3 | A market day falls every N days (`day % period_days == 0`). |
| `market.hot_multiplier` | 1.6 | Price multiplier for hot crops on a market day. |
| `market.hot_crop_count` | 3 | How many crops are hot on a market day. |
| `market.wild_goods_price` | 14 | 文 one bundle of mountain goods fetches on a normal day. |
| `market.wild_goods_market_price` | 18 | 文 one bundle fetches on a market day. |

## `player`

| Key | Value | What it does |
|-----|-------|--------------|
| `player.speed` | 80 | Pixel-map walking speed at Camera2D zoom 3. The one-screen block prototype used 250 and is no longer the play path. |
| `player.interact_range` | 76 | How close a plot must be to count as "the plot under the player". |
| `player.spawn` | `[250, 440]` | Where the player stands at day 1: in front of the old tile house's right side, inside `world.zones.house` and clear of the house caption, so pressing T the first time works. |

## `world`

| Key | Value | What it does |
|-----|-------|--------------|
| `world.viewport` | `[1280, 720]` | Design resolution the layout is drawn in; the window is scaled to it. |
| `world.bounds` | `[24, 165, 1256, 636]` | Movement clamp, as left, top, right, bottom. |
| `world.plot.cols` | 5 | Field columns (5 × 3 = 15 plots). |
| `world.plot.rows` | 3 | Field rows. |
| `world.plot.size` | `[104, 88]` | Grid cell size of one plot. |
| `world.plot.origin` | `[350, 290]` | Top-left of the field grid. |
| `world.plot.inset` | 4 | Pixels trimmed from each cell so plots read as separate beds. |
| `world.zones.mountain` | `[320, 145, 580, 95]` | 堆山 interaction zone (x, y, width, height). |
| `world.zones.house` | `[30, 230, 290, 230]` | 自家院内 zone — the only place T may end the day. |
| `world.zones.well` | `[30, 480, 150, 110]` | 村口水井 interaction zone. |
| `world.zones.market` | `[950, 210, 310, 300]` | 大平镇菜市场 interaction zone, reachable only on foot. |

## Budget arithmetic these values produce

A day's actions cannot all fit: 15 plots × 1 stamina (plant) = 15 already
exceeds the 12 allowance, and one mountain trip adds 3 more. The trip to the
market costs walking time, not stamina — it has no shortcut.
