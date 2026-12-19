class_name GameConfig
extends RefCounted

## Tuning and layout for the 堆山村 slice, parsed once from
## `res://data/config.json`.
##
## Every balance number the day loop reads lives in that file; nothing here
## hardcodes a value the design might tune. Load it at startup and hand the one
## instance to the world, the view and the day budget:
##
##     var config := GameConfig.load_default()
##     var world := FarmWorld.new(config)
##     var budget := DayBudget.new(config.stamina_max, config.action_costs)

const CONFIG_PATH := "res://data/config.json"

# --- Day budget ------------------------------------------------------------
## Full daily stamina allowance.
var stamina_max: int
## Action name (a `DayBudget.ACTION_*` constant) to stamina cost.
var action_costs: Dictionary

# --- Crops -----------------------------------------------------------------
## The 11 native crops, in seed-selection order.
var crops: Array[CropType]
## Crop id to index in [member crops].
var crop_index_by_id: Dictionary

# --- Starting state --------------------------------------------------------
var start_money: int
var start_family: int
var start_day: int
## Crop id to units already in the basket on day 1.
var start_basket: Dictionary
## Crop id to units already in the rice jar on day 1.
var start_rice_jar: Dictionary

# --- 安居 (family welfare) -------------------------------------------------
var welfare_start: float
var welfare_max: float
var welfare_ending_threshold: float
var welfare_fail_threshold: float

# --- Harvest and growth ----------------------------------------------------
var harvest_yield: int
var growth_watered_days: int
var growth_dry_days: int

# --- Soil fertility --------------------------------------------------------
var soil_fertility_start: int
var soil_fertility_min: int
var soil_fertility_max: int
## Fertility level (int) -> harvest yield (int).
var soil_yield_by_fertility: Dictionary

# --- Basket ----------------------------------------------------------------
## Maximum units the basket holds.
var basket_capacity: int
## Nights a `wilts` crop stays fresh in the basket. Other crops have no timer.
var wilt_shelf_nights: int
## Multiplier applied to the day's market price when the portion is wilted.
var wilt_price_ratio: float
## Lowest wilted sale price, in 文.
var wilt_price_min: int
## Food points removed from a wilted portion.
var wilt_food_penalty: int
## Lowest food value of a wilted portion.
var wilt_food_min: int

# --- Processing (余粮加工) --------------------------------------------------
## Raw units of one crop consumed per processing action.
var processing_input_count: int
## Processed units produced per processing action.
var processing_output_count: int
## Fixed dinner portions per processed unit.
var processing_food: int
## Multiplier applied to the sum of the two raw input valuations.
var processing_price_multiplier: float
## Base-price ratio used when a raw input unit is wilted.
var processing_wilted_input_ratio: float

# --- House upgrades --------------------------------------------------------
var house_stage2_cost: int
var house_stage2_family: int
var house_stage2_welfare_gain: float
var house_stage3_cost: int
var house_stage3_family: int
var house_stage3_welfare_gain: float

# --- Dinner ----------------------------------------------------------------
var food_portions_per_person: int
var food_welfare_gain: float
var food_welfare_loss_per_portion: float
var wild_goods_food: int
var food_transfer_batch_size: int

# --- Weather ---------------------------------------------------------------
var rain_chance: float
var rain_from_day: int

# --- Audio -----------------------------------------------------------------
## Crossfade when the map or weather changes BGM, in seconds.
var audio_crossfade_seconds: float
## Music-bus drop while a yard or market panel is open, in dB.
var audio_panel_duck_db: float
var audio_music_volume_db: float
var audio_sfx_volume_db: float
var audio_ambient_volume_db: float
var audio_rain_volume_db: float

# --- Market ----------------------------------------------------------------
var market_period_days: int
var hot_multiplier: float
var hot_crop_count: int
var wild_goods_price: int
var wild_goods_market_price: int
## Permille of base price lost per unit sold in the same cycle (80 = -8%).
var market_drop_milli: int
## Permille floor relative to base price (400 = 40%).
var market_floor_milli: int
## Permille recovered toward base price each overnight (200 = +20%).
var market_recover_milli: int

# --- Player ----------------------------------------------------------------
var player_speed: float
var interact_range: float
var spawn: Vector2

# --- Layout ----------------------------------------------------------------
var viewport_size: Vector2
## Movement clamp, as (left, top, right, bottom).
var world_bounds: Rect2
var plot_cols: int
var plot_rows: int
var plot_size: Vector2
var plot_origin: Vector2
var plot_inset: float
var mountain_zone: Rect2
## 自家院内 — the only zone where T may end the day.
var house_zone: Rect2
var well_zone: Rect2
var market_zone: Rect2


## Reads and parses the project's config file. Fails loudly: a missing or
## malformed file is a development error, not a state the game can play through.
static func load_default() -> GameConfig:
	var text := FileAccess.get_file_as_string(CONFIG_PATH)
	assert(text != "", "GameConfig: cannot read %s" % CONFIG_PATH)
	var parsed: Variant = JSON.parse_string(text)
	assert(parsed is Dictionary, "GameConfig: %s is not a JSON object" % CONFIG_PATH)
	return _from_dictionary(parsed as Dictionary)


static func _from_dictionary(data: Dictionary) -> GameConfig:
	var config := GameConfig.new()

	var day_data: Dictionary = data["day"]
	config.stamina_max = int(day_data["stamina_max"])
	config.action_costs = (day_data["action_costs"] as Dictionary).duplicate()
	assert(config.action_costs.has("process"), "GameConfig: day.action_costs.process is required")
	assert(int(config.action_costs["process"]) > 0, "GameConfig: day.action_costs.process must be > 0")

	var crops_data: Array = data["crops"]
	for crop_data in crops_data:
		var crop := CropType.from_dictionary(crop_data as Dictionary)
		config.crop_index_by_id[crop.id] = config.crops.size()
		config.crops.append(crop)

	var start_data: Dictionary = data["start"]
	config.start_money = int(start_data["money"])
	config.start_family = int(start_data["family"])
	config.start_day = int(start_data["day"])
	config.start_basket = (start_data["basket"] as Dictionary).duplicate()
	config.start_rice_jar = (start_data["rice_jar"] as Dictionary).duplicate()

	var welfare_data: Dictionary = data["welfare"]
	config.welfare_start = float(welfare_data["start"])
	config.welfare_max = float(welfare_data["max"])
	config.welfare_ending_threshold = float(welfare_data["ending_threshold"])
	config.welfare_fail_threshold = float(welfare_data["fail_threshold"])

	var harvest_data: Dictionary = data["harvest"]
	config.harvest_yield = int(harvest_data["yield"])
	config.growth_watered_days = int(harvest_data["growth_watered_days"])
	config.growth_dry_days = int(harvest_data["growth_dry_days"])

	assert(data.has("soil"), "GameConfig: data/config.json is missing soil")
	var soil_data: Dictionary = data["soil"]
	config.soil_fertility_start = int(soil_data["fertility_start"])
	config.soil_fertility_min = int(soil_data["fertility_min"])
	config.soil_fertility_max = int(soil_data["fertility_max"])
	assert(config.soil_fertility_min >= 1, "GameConfig: soil.fertility_min must be >= 1")
	assert(config.soil_fertility_start >= config.soil_fertility_min and config.soil_fertility_start <= config.soil_fertility_max,
		"GameConfig: soil.fertility_start must be within [fertility_min, fertility_max]")
	var raw_yield: Dictionary = soil_data["yield_by_fertility"]
	config.soil_yield_by_fertility = {}
	for level in range(config.soil_fertility_min, config.soil_fertility_max + 1):
		var key := str(level)
		assert(raw_yield.has(key), "GameConfig: soil.yield_by_fertility missing level %s" % key)
		var amount := int(raw_yield[key])
		assert(amount >= 1, "GameConfig: soil.yield_by_fertility[%s] must be >= 1" % key)
		config.soil_yield_by_fertility[level] = amount

	assert(data.has("basket"), "GameConfig: data/config.json is missing basket")
	var basket_data: Dictionary = data["basket"]
	config.basket_capacity = int(basket_data["capacity"])
	config.wilt_shelf_nights = int(basket_data["wilt_shelf_nights"])
	config.wilt_price_ratio = float(basket_data["wilt_price_ratio"])
	config.wilt_price_min = int(basket_data["wilt_price_min"])
	config.wilt_food_penalty = int(basket_data["wilt_food_penalty"])
	config.wilt_food_min = int(basket_data["wilt_food_min"])
	assert(config.basket_capacity > 0, "GameConfig: basket.capacity must be > 0")
	assert(config.wilt_shelf_nights > 0, "GameConfig: basket.wilt_shelf_nights must be > 0")

	assert(data.has("processing"), "GameConfig: data/config.json is missing processing")
	var proc_data: Dictionary = data["processing"]
	config.processing_input_count = int(proc_data["input_count"])
	config.processing_output_count = int(proc_data["output_count"])
	config.processing_food = int(proc_data["food"])
	config.processing_price_multiplier = float(proc_data["price_multiplier"])
	config.processing_wilted_input_ratio = float(proc_data["wilted_input_ratio"])
	assert(config.processing_input_count > 0, "GameConfig: processing.input_count must be > 0")
	assert(config.processing_output_count > 0, "GameConfig: processing.output_count must be > 0")
	assert(config.processing_food > 0, "GameConfig: processing.food must be > 0")
	assert(config.processing_price_multiplier > 0.0, "GameConfig: processing.price_multiplier must be > 0")
	assert(config.processing_wilted_input_ratio > 0.0, "GameConfig: processing.wilted_input_ratio must be > 0")

	assert(data.has("house"), "GameConfig: data/config.json is missing house")
	var house_data: Dictionary = data["house"]
	config.house_stage2_cost = int(house_data["stage2_cost"])
	config.house_stage2_family = int(house_data["stage2_family"])
	config.house_stage2_welfare_gain = float(house_data["stage2_welfare_gain"])
	config.house_stage3_cost = int(house_data["stage3_cost"])
	config.house_stage3_family = int(house_data["stage3_family"])
	config.house_stage3_welfare_gain = float(house_data["stage3_welfare_gain"])
	assert(config.house_stage2_cost > 0 and config.house_stage3_cost > 0,
		"GameConfig: house upgrade costs must be > 0")
	assert(config.house_stage2_family > 0 and config.house_stage3_family > 0,
		"GameConfig: house family sizes must be > 0")

	var food_data: Dictionary = data["food"]
	config.food_portions_per_person = int(food_data["portions_per_person"])
	config.food_welfare_gain = float(food_data["welfare_gain_full"])
	config.food_welfare_loss_per_portion = float(food_data["welfare_loss_per_portion"])
	config.wild_goods_food = int(food_data["wild_goods_food"])
	config.food_transfer_batch_size = int(food_data["transfer_batch_size"])

	var weather_data: Dictionary = data["weather"]
	config.rain_chance = float(weather_data["rain_chance"])
	config.rain_from_day = int(weather_data["rain_from_day"])

	assert(data.has("audio"), "GameConfig: data/config.json is missing audio")
	var audio_data: Dictionary = data["audio"]
	config.audio_crossfade_seconds = float(audio_data["crossfade_seconds"])
	config.audio_panel_duck_db = float(audio_data["panel_duck_db"])
	config.audio_music_volume_db = float(audio_data["music_volume_db"])
	config.audio_sfx_volume_db = float(audio_data["sfx_volume_db"])
	config.audio_ambient_volume_db = float(audio_data["ambient_volume_db"])
	config.audio_rain_volume_db = float(audio_data["rain_volume_db"])
	assert(config.audio_crossfade_seconds > 0.0, "GameConfig: audio.crossfade_seconds must be > 0")
	assert(config.audio_panel_duck_db >= 0.0, "GameConfig: audio.panel_duck_db must be >= 0")

	var market_data: Dictionary = data["market"]
	config.market_period_days = int(market_data["period_days"])
	config.hot_multiplier = float(market_data["hot_multiplier"])
	config.hot_crop_count = int(market_data["hot_crop_count"])
	config.wild_goods_price = int(market_data["wild_goods_price"])
	config.wild_goods_market_price = int(market_data["wild_goods_market_price"])
	assert(market_data.has("drop_milli"), "GameConfig: market.drop_milli is required")
	assert(market_data.has("floor_milli"), "GameConfig: market.floor_milli is required")
	assert(market_data.has("recover_milli"), "GameConfig: market.recover_milli is required")
	config.market_drop_milli = int(market_data["drop_milli"])
	config.market_floor_milli = int(market_data["floor_milli"])
	config.market_recover_milli = int(market_data["recover_milli"])
	assert(config.market_floor_milli > 0 and config.market_floor_milli < 1000,
		"GameConfig: market.floor_milli must be in (0, 1000)")
	assert(config.market_drop_milli > 0, "GameConfig: market.drop_milli must be > 0")
	assert(config.market_recover_milli > 0, "GameConfig: market.recover_milli must be > 0")

	var player_data: Dictionary = data["player"]
	config.player_speed = float(player_data["speed"])
	config.interact_range = float(player_data["interact_range"])
	config.spawn = _vector2_from(player_data["spawn"])

	var world_data: Dictionary = data["world"]
	config.viewport_size = _vector2_from(world_data["viewport"])
	config.world_bounds = _rect2_from(world_data["bounds"])
	var plot_data: Dictionary = world_data["plot"]
	config.plot_cols = int(plot_data["cols"])
	config.plot_rows = int(plot_data["rows"])
	assert(config.plot_cols * config.plot_rows == 15, "GameConfig: plot cols*rows must be 15")
	config.plot_size = _vector2_from(plot_data["size"])
	config.plot_origin = _vector2_from(plot_data["origin"])
	config.plot_inset = float(plot_data["inset"])
	var zones_data: Dictionary = world_data["zones"]
	config.mountain_zone = _rect2_from(zones_data["mountain"])
	config.house_zone = _rect2_from(zones_data["house"])
	config.well_zone = _rect2_from(zones_data["well"])
	config.market_zone = _rect2_from(zones_data["market"])

	return config


static func _vector2_from(value: Array) -> Vector2:
	return Vector2(float(value[0]), float(value[1]))


static func _rect2_from(value: Array) -> Rect2:
	return Rect2(float(value[0]), float(value[1]), float(value[2]), float(value[3]))
