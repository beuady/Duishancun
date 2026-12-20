class_name FarmWorld
extends RefCounted

## Every rule and every piece of state behind the 堆山村 slice: the field, the
## home (with its rice jar), the well, the mountain, the market stall and the
## day loop.
##
## The scene owns one instance, hands it the player's position and chosen seed,
## and draws whatever it publishes here. Each mutating call returns the single
## line to show the player; a refused action returns the reason and changes
## nothing — no money, no goods, no stamina.
##
##     var world := FarmWorld.new(GameConfig.load_default())
##     message = world.interact(player_position, chosen_crop)
##     message = world.try_end_day(player_position)
##
## State fields below are read-only for the view. Change them through the action
## methods, which are the only places that enforce the day's stamina budget and
## container rules.

## One tilled plot. `crop_index` is -1 while the plot is empty.
class Plot extends RefCounted:
	var crop_index := -1
	var days := 0
	var watered := false
	var fertility := 3
	var last_crop := -1
	var harvested_today := false
	var rested := false


## Last action result Main can hear. NONE means no success cue and no stamina deny.
enum AudioCue {
	NONE,
	PLANT,
	WATER_PLOT,
	HARVEST,
	WATER_FIELD,
	FORAGE,
	SELL,
	PICKLE,
	REPAIR,
	DENY_STAMINA,
}

var config: GameConfig
## The day's stamina allowance; every action below spends through it.
var budget: DayBudget
## Family food jar stored at home; dinner consumes ONLY from here.
var rice_jar: RiceJar
## What the player is carrying. Selling and spoilage both go through it.
var basket: Basket
## Selling counter at 大平镇菜市场; sells ONLY from the basket.
var market_stall: MarketStall
## Yard food processing rules (腌菜 / 干菜).
var preserves: Preserves
## Soil fertility and harvest yield rules.
var soil: Soil
## Homestead upgrade tiers and win-condition rules.
var homestead: Homestead

var day: int
var plots: Array[Plot] = []
var money: int
var total_earned := 0
var family: int
var house_stage := 1
var welfare: float
var is_rainy := false
var is_market_day := false
## Indices into [member GameConfig.crops] that sell at the market-day multiplier.
var hot_crop_indices: Array[int] = []
## Last overnight's settlement line, shown under the HUD.
var daily_report := ""
var milestones: Array[String] = []
var ending_shown := false
## True once 安居 reaches `config.welfare_fail_threshold` (「一家挨饿散伙」).
var is_game_over := false
## Cue for the last mutating call. Reset to NONE at the start of each action.
var last_audio_cue := AudioCue.NONE

var _rng := RandomNumberGenerator.new()
## True while an overnight is running, so a second call cannot re-enter it.
var _settling := false
## World positions of the 15 plot anchors on the farm map. Empty until bound.
var plot_centers: Array[Vector2] = []


## `config_data` is the parsed `data/config.json`; it is shared, not copied.
func _init(config_data: GameConfig) -> void:
	config = config_data
	budget = DayBudget.new(config.stamina_max, config.action_costs)
	rice_jar = RiceJar.new(config.crops.size())
	basket = Basket.new()
	market_stall = MarketStall.new(config)
	preserves = Preserves.new(config)
	soil = Soil.new(
		config.soil_fertility_start,
		config.soil_fertility_min,
		config.soil_fertility_max,
		config.soil_yield_by_fertility
	)
	homestead = Homestead.new(
		config.house_stage2_cost,
		config.house_stage2_family,
		config.house_stage2_welfare_gain,
		config.house_stage3_cost,
		config.house_stage3_family,
		config.house_stage3_welfare_gain,
		config.welfare_max,
		config.welfare_ending_threshold
	)
	_rng.randomize()
	last_audio_cue = AudioCue.NONE
	reset()


## Restarts at the configured opening day, money, family, basket and rice jar.
func reset() -> void:
	last_audio_cue = AudioCue.NONE
	day = config.start_day
	money = config.start_money
	total_earned = 0
	family = config.start_family
	house_stage = 1
	welfare = config.welfare_start
	plots.clear()
	for _cell in range(config.plot_cols * config.plot_rows):
		var plot := Plot.new()
		plot.fertility = config.soil_fertility_start
		plots.append(plot)
	basket.reset(config.crops.size(), config.basket_capacity)
	for crop_id in config.start_basket:
		var crop_index: int = config.crop_index_by_id[crop_id]
		var count := int(config.start_basket[crop_id])
		var nights := config.wilt_shelf_nights if config.crops[crop_index].wilts else 0
		basket.add_fresh(crop_index, count, nights)
	rice_jar.reset(config.crops.size())
	for crop_id in config.start_rice_jar:
		rice_jar.deposit_crop(config.crop_index_by_id[crop_id], int(config.start_rice_jar[crop_id]))
	market_stall.reset()
	ending_shown = false
	is_game_over = false
	milestones.clear()
	milestones.append("第%d天：住老瓦房，一家%d口在堆山村起家。" % [day, family])
	budget.start_new_day()
	_roll_day_conditions()
	daily_report = "第%d天开局：家里%d口今晚晚饭需%d份口粮，米缸现有%d份；背篓里的菜可拨进米缸，也可挑去大平镇卖。" % [
		day, family, dinner_need(), rice_jar_food_value()]


# --- Geometry & queries ----------------------------------------------------

## Number of plots in the field.
func plot_count() -> int:
	return plots.size()


## Stores the farm map's FieldWest then FieldEast anchors. Length must be 15.
func bind_plot_centers(centers: Array[Vector2]) -> void:
	var expected := config.plot_cols * config.plot_rows
	if expected != 15 or centers.size() != 15:
		push_error("FarmWorld: plot anchors must be 15 (cols*rows=%d, anchors=%d)" % [expected, centers.size()])
		assert(false)
		return
	plot_centers = centers


## A small bed centered on the pixel-map anchor.
func plot_rect(index: int) -> Rect2:
	var size := Vector2(14, 14)
	if index < 0 or index >= plot_centers.size():
		return Rect2()
	return Rect2(plot_centers[index] - size * 0.5, size)


## Plot hint, yellow highlight and E farm work share this radius (world px).
## Distance to the plot center must be strictly less than this value.
## Plot checks no longer read `config.interact_range` (legacy 76.0).
const PLOT_INTERACT_RANGE := 32.0


## The plot closest to `position` within [constant PLOT_INTERACT_RANGE], or -1.
func nearest_plot_index(position: Vector2) -> int:
	var best := -1
	var best_distance := PLOT_INTERACT_RANGE
	for index in range(plots.size()):
		if index >= plot_centers.size():
			break
		var distance := position.distance_to(plot_centers[index])
		if distance < best_distance:
			best_distance = distance
			best = index
	return best


## Keeps the player inside the walkable band of the village.
func clamp_position(position: Vector2) -> Vector2:
	return Vector2(
		clampf(position.x, config.world_bounds.position.x, config.world_bounds.end.x),
		clampf(position.y, config.world_bounds.position.y, config.world_bounds.end.y)
	)


## Dinner food portions required tonight for the current family size.
func dinner_need() -> int:
	return family * config.food_portions_per_person


## Total dinner food portions currently stored in the rice jar.
func rice_jar_food_value() -> int:
	return rice_jar.total_food_value(
		config.crops, config.wild_goods_food, config.wilt_food_penalty,
		config.wilt_food_min, config.processing_food
	)


## True when `position` stands inside 自家院内 (yard, rice jar and house).
func is_in_house_zone(position: Vector2) -> bool:
	return config.house_zone.has_point(position)


## True when `position` stands inside 大平镇菜市场.
func is_in_market_zone(position: Vector2) -> bool:
	return config.market_zone.has_point(position)


# --- Interaction -----------------------------------------------------------

## True once the run has reached either failure or 「安居乐业」.
func is_ended() -> bool:
	return is_game_over or ending_shown


## Yard panel status line for the house upgrade / ending readiness row.
func yard_house_line() -> String:
	return homestead.yard_status_line(house_stage, money, welfare)


## Runs the one interaction (E) for the zone Main resolved from map markers.
## `zone` is market, mountain, house, well, or "" for the nearest plot.
## Yard and market panels are opened by Main before this is called.
func interact(zone: String, position: Vector2, crop_index: int) -> String:
	last_audio_cue = AudioCue.NONE
	if is_ended():
		return _locked_message()
	if zone == "market":
		return "大平镇菜市场：请挑选背篓里的作物与份数出售（米缸口粮不会被卖）。"
	if zone == "mountain":
		return forage()
	if zone == "house":
		return "自家院内：可把菜在背篓与米缸间拨进拨出，或攒钱修缮房屋。"
	if zone == "well":
		return water_field()
	var plot_index := nearest_plot_index(position)
	if plot_index < 0:
		return "走近农田、堆山、水井、我家或大平镇菜市场再按 E。"
	return _plot_action(plot_index, crop_index)


## Ends the day only when Main reports the player is near HouseDoor, RiceJar
## or PickleJar. Spawn and anywhere else refuse: no day advance, no refill.
func try_end_day(in_yard: bool) -> String:
	if is_ended():
		return _locked_message()
	if not in_yard:
		return "只有走近屋门、米缸或腌菜缸才能按 T 过夜；田间、堆山、集市都过不了夜。"
	var spoiled := _advance_day()
	if is_game_over:
		return "安居归零，一家挨饿散伙！本局结束，按 R 重开。"
	if ending_shown:
		return "达成「安居乐业」！本局结束，按 R 重开。"
	var wilt_note := ""
	if spoiled > 0:
		wilt_note = "背篓里 %d 份速生菜变蔫了。" % spoiled
	return "第%d天到了！体力已回满。%s" % [day, wilt_note]


## The one-line prompt for what E does in `zone`, or "" for none.
## Priority matches interact: market, mountain, house, well, then nearest plot.
func hint_text(zone: String, position: Vector2, crop_index: int) -> String:
	if is_game_over:
		return "一家挨饿散伙，本局已结束（按 R 重开）"
	if ending_shown:
		return "安居乐业，本局已结束（按 R 重开）"
	if zone == "market":
		if is_market_day:
			return "按 E 在大平镇菜市场挑菜出售（今日赶集 %s 倍价！只卖背篓）" % config.hot_multiplier
		return "按 E 在大平镇菜市场挑菜出售（只卖背篓，米缸不动）"
	if zone == "mountain":
		if not budget.can_afford(DayBudget.ACTION_FORAGE):
			return _short_of_stamina(DayBudget.ACTION_FORAGE, "上堆山砍柴挖笋")
		return "按 E 上堆山采山货（-%d体力，进背篓，可卖或拨进米缸）" % budget.cost_of(DayBudget.ACTION_FORAGE)
	if zone == "house":
		return homestead.house_hint_line(house_stage, money, welfare)
	if zone == "well":
		if _thirsty_plot_count() == 0:
			return "水井：地里暂时不需要浇水。"
		if not budget.can_afford(DayBudget.ACTION_WATER_FIELD):
			return _short_of_stamina(DayBudget.ACTION_WATER_FIELD, "挑井水浇全田")
		return "按 E 挑井水浇透全田（-%d体力）" % budget.cost_of(DayBudget.ACTION_WATER_FIELD)
	var plot_index := nearest_plot_index(position)
	if plot_index < 0:
		return ""
	var plot: Plot = plots[plot_index]
	var fert_tag := "肥力%d·休" % plot.fertility if plot.fertility <= config.soil_fertility_min else "肥力%d" % plot.fertility
	if plot.crop_index < 0:
		if not budget.can_afford(DayBudget.ACTION_PLANT):
			return _short_of_stamina(DayBudget.ACTION_PLANT, "播种")
		var crop: CropType = config.crops[crop_index]
		return "按 E 播种 %s（%d文，-%d体力，%d天熟｜%s）" % [
			crop.display_name, crop.seed_cost, budget.cost_of(DayBudget.ACTION_PLANT), crop.days, fert_tag]
	var grown: CropType = config.crops[plot.crop_index]
	if plot.days >= grown.days:
		var preview := soil.preview_harvest(plot.fertility, plot.last_crop, plot.crop_index, plot.rested)
		return "按 E 收获 %s（肥力→%d，可得%d份，进背篓）" % [
			grown.display_name, int(preview["new_fertility"]), int(preview["yield"])]
	if not plot.watered:
		if not budget.can_afford(DayBudget.ACTION_WATER_PLOT):
			return _short_of_stamina(DayBudget.ACTION_WATER_PLOT, "浇一块地")
		return "按 E 浇水（-%d体力，加速生长｜%s）" % [budget.cost_of(DayBudget.ACTION_WATER_PLOT), fert_tag]
	return "%s 生长中（已浇水 %d/%d天｜%s）" % [grown.display_name, plot.days, grown.days, fert_tag]


## True when [method hint_text] is a stamina refusal, so the HUD can paint yellow
## without guessing from the sentence.
func hint_is_stamina_refusal(zone: String, position: Vector2, _crop_index: int) -> bool:
	if is_ended():
		return false
	if zone == "market" or zone == "house":
		return false
	if zone == "mountain":
		return not budget.can_afford(DayBudget.ACTION_FORAGE)
	if zone == "well":
		return _thirsty_plot_count() > 0 and not budget.can_afford(DayBudget.ACTION_WATER_FIELD)
	var plot_index := nearest_plot_index(position)
	if plot_index < 0:
		return false
	var plot: Plot = plots[plot_index]
	if plot.crop_index < 0:
		return not budget.can_afford(DayBudget.ACTION_PLANT)
	if plot.days >= config.crops[plot.crop_index].days:
		return false
	if not plot.watered:
		return not budget.can_afford(DayBudget.ACTION_WATER_PLOT)
	return false


## Yard-panel hint before P. Empty unless the selected row is a processable crop
## and today's stamina cannot cover processing.
func yard_process_stamina_hint(row_kind: String) -> String:
	if row_kind != "crop":
		return ""
	if budget.can_afford(DayBudget.ACTION_PROCESS):
		return ""
	return _short_of_stamina(DayBudget.ACTION_PROCESS, "加工腌菜")


# --- Field actions ---------------------------------------------------------

## Plants the chosen seed on an empty plot. Refuses without spending anything
## when the day's stamina or the family's money falls short.
func plant_at(plot_index: int, crop_index: int) -> String:
	last_audio_cue = AudioCue.NONE
	if is_ended():
		return _locked_message()
	if plot_index < 0 or plot_index >= plots.size():
		return "无效的地块。"
	var crop: CropType = config.crops[crop_index]
	if not budget.can_afford(DayBudget.ACTION_PLANT):
		return _short_of_stamina(DayBudget.ACTION_PLANT, "播种")
	if money < crop.seed_cost:
		return "钱不够，%s种子要 %d 文。" % [crop.display_name, crop.seed_cost]
	budget.try_spend(DayBudget.ACTION_PLANT)
	money -= crop.seed_cost
	var plot: Plot = plots[plot_index]
	plot.crop_index = crop_index
	plot.days = 0
	plot.watered = is_rainy
	last_audio_cue = AudioCue.PLANT
	return "播下%s（-%d文，-%d体力）。" % [
		crop.display_name, crop.seed_cost, budget.cost_of(DayBudget.ACTION_PLANT)]


## Harvests a ripe plot into the basket (背篓). Harvesting costs no stamina.
## Yield and resulting fertility come from Soil; refuses the whole yield when
## the basket cannot hold it, leaving the plot and its fertility unchanged.
func harvest_at(plot_index: int) -> String:
	last_audio_cue = AudioCue.NONE
	if is_ended():
		return _locked_message()
	if plot_index < 0 or plot_index >= plots.size():
		return "无效的地块。"
	var plot: Plot = plots[plot_index]
	if plot.crop_index < 0:
		return "这块地还是空的。"
	var crop: CropType = config.crops[plot.crop_index]
	if plot.days < crop.days:
		return "%s还没成熟（%d/%d天）。" % [crop.display_name, plot.days, crop.days]
	var preview := soil.preview_harvest(plot.fertility, plot.last_crop, plot.crop_index, plot.rested)
	var amount: int = int(preview["yield"])
	if not basket.can_accept(amount):
		return _basket_short_message(amount)
	var nights := config.wilt_shelf_nights if crop.wilts else 0
	basket.add_fresh(plot.crop_index, amount, nights)
	var new_fertility: int = int(preview["new_fertility"])
	plot.fertility = new_fertility
	plot.last_crop = plot.crop_index
	plot.rested = false
	plot.harvested_today = true
	plot.crop_index = -1
	plot.days = 0
	plot.watered = false
	last_audio_cue = AudioCue.HARVEST
	var soon := "（隔夜会变蔫）" if crop.wilts else ""
	var soil_note := ""
	if preview["needs_rest"]:
		soil_note = " 地力降至%d，这块地该休耕了！" % new_fertility
	elif preview["is_monocrop"]:
		soil_note = " 连作使肥力降至%d（换种或休耕可恢复）。" % new_fertility
	elif preview["is_rotation"]:
		soil_note = " 轮作养地，肥力升至%d。" % new_fertility
	return "收获了%s × %d，放进背篓%s！%s" % [crop.display_name, amount, soon, soil_note]


## Waters one plot. Refuses without spending anything when stamina is short.
func water_plot(plot_index: int) -> String:
	last_audio_cue = AudioCue.NONE
	if is_ended():
		return _locked_message()
	var plot: Plot = plots[plot_index]
	if plot.watered:
		return "这块地已经浇过水了，等它长成。"
	if not budget.can_afford(DayBudget.ACTION_WATER_PLOT):
		return _short_of_stamina(DayBudget.ACTION_WATER_PLOT, "浇一块地")
	budget.try_spend(DayBudget.ACTION_WATER_PLOT)
	plot.watered = true
	last_audio_cue = AudioCue.WATER_PLOT
	return "浇了水（-%d体力），长势更好。" % budget.cost_of(DayBudget.ACTION_WATER_PLOT)


## Carries well water over every planted plot at once. Refuses without spending
## anything when stamina is short.
func water_field() -> String:
	last_audio_cue = AudioCue.NONE
	if is_ended():
		return _locked_message()
	var thirsty := _thirsty_plot_count()
	if thirsty == 0:
		return "水井：地里暂时不需要浇水。"
	if not budget.can_afford(DayBudget.ACTION_WATER_FIELD):
		return _short_of_stamina(DayBudget.ACTION_WATER_FIELD, "挑井水浇全田")
	budget.try_spend(DayBudget.ACTION_WATER_FIELD)
	for plot in plots:
		if plot.crop_index >= 0 and plot.days < config.crops[plot.crop_index].days:
			plot.watered = true
	last_audio_cue = AudioCue.WATER_FIELD
	return "从水井挑水，一口气浇透了 %d 块田！（-%d体力）" % [
		thirsty, budget.cost_of(DayBudget.ACTION_WATER_FIELD)]


# --- Mountain and market ---------------------------------------------------

## One trip up 堆山 for a bundle of wild goods into the basket. Refuses without
## spending anything when stamina is short.
func forage() -> String:
	last_audio_cue = AudioCue.NONE
	if is_ended():
		return _locked_message()
	if not basket.can_accept(1):
		return _basket_short_message(1)
	if not budget.can_afford(DayBudget.ACTION_FORAGE):
		return _short_of_stamina(DayBudget.ACTION_FORAGE, "上堆山砍柴挖笋")
	budget.try_spend(DayBudget.ACTION_FORAGE)
	basket.add_wild_goods(1)
	last_audio_cue = AudioCue.FORAGE
	return "在堆山采了 1 捆山货放进背篓（可拨进米缸顶 %d 份口粮，或去大平镇卖 %d 文）！" % [
		config.wild_goods_food, config.wild_goods_price]


## Today's price for one unit of `crop_index`, with the market-day multiplier.
func get_crop_price(crop_index: int) -> int:
	return market_stall.get_crop_price(crop_index, is_market_day, hot_crop_indices)


## Today's price for one bundle of mountain wild goods.
func get_wild_goods_price() -> int:
	return market_stall.get_wild_goods_price(is_market_day)


## Quoted sale for `count` units of one basket row. The revenue is the figure
## the HUD shows; it does not remove anything.
func quote_basket_sale(crop_index: int, count: int, wilted: bool) -> Dictionary:
	var available := basket.wilted_count(crop_index) if wilted else basket.fresh_count(crop_index)
	return market_stall.quote_crop_sale(
		crop_index, count, available, is_market_day, hot_crop_indices, wilted
	)


## Dinner portions one unit feeds. Wilted units use the reduced config value.
func food_per_unit(crop_index: int, wilted: bool) -> int:
	return _food_per_unit(crop_index, wilted)


## Sells `count` fresh or wilted units of `crop_index` from the basket.
## Never touches the rice jar.
func sell_crop(crop_index: int, count: int, wilted: bool = false) -> String:
	last_audio_cue = AudioCue.NONE
	if is_ended():
		return _locked_message()
	if crop_index < 0 or crop_index >= config.crops.size():
		return "无效的作物选择。"
	var crop: CropType = config.crops[crop_index]
	var available := basket.wilted_count(crop_index) if wilted else basket.fresh_count(crop_index)
	var label := _crop_label(crop, wilted)
	if available <= 0:
		return "背篓里没有%s可卖（米缸里的口粮不会出售）。" % label
	var result := market_stall.commit_crop_sale(
		crop_index, count, available, is_market_day, hot_crop_indices, wilted
	)
	var sold: int = result["sold"]
	if sold <= 0:
		return "请至少选择 1 份%s出售。" % label
	if wilted:
		basket.take_wilted(crop_index, sold)
	else:
		basket.take_fresh(crop_index, sold)
	var revenue: int = result["revenue"]
	var unit_price: int = result["unit_price"]
	var next_price: int = result["next_price_after_sale"]
	money += revenue
	total_earned += revenue
	last_audio_cue = AudioCue.SELL
	var tag := "（赶集热销！）" if is_market_day and hot_crop_indices.has(crop_index) else ""
	var wilt_tag := "（变蔫半价）" if wilted else ""
	var price_note := "（已到收购下限%d文）" % next_price if market_stall.price_board.is_at_floor(crop_index) else "（下份%d文）" % next_price
	if sold == 1:
		return "卖出%s × 1（单价%d文），入账 %d 文！%s%s%s" % [
			label, unit_price, revenue, wilt_tag, tag, price_note]
	return "卖出%s × %d（首份%d文），入账 %d 文！%s%s%s" % [
		label, sold, unit_price, revenue, wilt_tag, tag, price_note]


## Shortcut: sells every fresh or wilted unit of `crop_index` in the basket.
func sell_crop_all(crop_index: int, wilted: bool = false) -> String:
	if crop_index < 0 or crop_index >= config.crops.size():
		return "无效的作物选择。"
	var available := basket.wilted_count(crop_index) if wilted else basket.fresh_count(crop_index)
	return sell_crop(crop_index, available, wilted)


## Sells `count` bundles of wild goods from the basket. Never touches the rice jar.
func sell_wild_goods(count: int) -> String:
	last_audio_cue = AudioCue.NONE
	if is_ended():
		return _locked_message()
	if basket.wild_goods <= 0:
		return "背篓里没有山货可卖（米缸里的存粮不会出售）。"
	var result := market_stall.sell_wild_goods(basket.wild_goods, count, is_market_day)
	var sold: int = result["sold"]
	if sold <= 0:
		return "请至少选择 1 捆山货出售。"
	basket.take_wild_goods(sold)
	var revenue: int = result["revenue"]
	var unit_price: int = result["unit_price"]
	money += revenue
	total_earned += revenue
	last_audio_cue = AudioCue.SELL
	var tag := "（赶集高价！）" if is_market_day else ""
	return "卖出山货 × %d（单价%d文），入账 %d 文！%s" % [sold, unit_price, revenue, tag]


## Shortcut: sells all bundles of wild goods currently in the basket.
func sell_wild_goods_all() -> String:
	return sell_wild_goods(basket.wild_goods)


## Sells `count` processed units of `(crop_index, unit_price)` from the basket.
## Never reads or mutates `price_board`, and never applies the market-day 1.6x.
func sell_processed(crop_index: int, unit_price: int, count: int) -> String:
	last_audio_cue = AudioCue.NONE
	if is_ended():
		return _locked_message()
	if crop_index < 0 or crop_index >= config.crops.size():
		return "无效的加工品选择。"
	var crop: CropType = config.crops[crop_index]
	var label := Preserves.display_name(crop)
	var available := basket.processed_count(crop_index, unit_price)
	if available <= 0:
		return "背篓里没有单价 %d 文的%s可卖（米缸里的存粮不会出售）。" % [unit_price, label]
	var result := market_stall.sell_processed(available, count, unit_price)
	var sold: int = result["sold"]
	if sold <= 0:
		return "请至少选择 1 份%s出售。" % label
	basket.take_processed(crop_index, unit_price, sold)
	var revenue: int = result["revenue"]
	money += revenue
	total_earned += revenue
	last_audio_cue = AudioCue.SELL
	return "卖出%s × %d（固定单价%d文），入账 %d 文！" % [label, sold, unit_price, revenue]


## Shortcut: sells every unit of the processed batch `(crop_index, unit_price)`.
func sell_processed_all(crop_index: int, unit_price: int) -> String:
	if crop_index < 0 or crop_index >= config.crops.size():
		return "无效的加工品选择。"
	return sell_processed(crop_index, unit_price, basket.processed_count(crop_index, unit_price))


# --- Home: rice jar transfers, processing & house upgrade ------------------

## Processes 2 units of `crop_index` from the basket into 1 non-perishable
## pickle batch (`腌{crop}`) at a locked unit price. Costs `process` stamina (2).
## Atomic: refuses without spending stamina or removing inputs on any failure.
## Never auto-deposits into the rice jar and never auto-sells.
func process_crop(crop_index: int, prefer_wilted: bool = false) -> String:
	last_audio_cue = AudioCue.NONE
	if is_ended():
		return _locked_message()
	if crop_index < 0 or crop_index >= config.crops.size():
		return "这种东西不能加工（只有背篓里的作物可以腌制）。"
	var crop: CropType = config.crops[crop_index]
	var need_in := preserves.input_count()
	var fresh_avail := basket.fresh_count(crop_index)
	var wilted_avail := basket.wilted_count(crop_index)
	var total_avail := fresh_avail + wilted_avail
	if total_avail < need_in:
		var in_jar := rice_jar.crops[crop_index] + rice_jar.wilted_crops[crop_index]
		if in_jar > 0:
			return "背篓里%s不够 %d 份（现有 %d 份），请先把米缸里的菜拨回背篓再加工。" % [
				crop.display_name, need_in, total_avail]
		return "加工%s需要背篓里至少 %d 份（现有 %d 份）。" % [
			crop.display_name, need_in, total_avail]
	if not budget.can_afford(DayBudget.ACTION_PROCESS):
		return _short_of_stamina(DayBudget.ACTION_PROCESS, "加工腌菜")
	var net_delta := preserves.output_count() - need_in
	if basket.total_units() + net_delta > basket.capacity:
		return _basket_short_message(maxi(1, net_delta))
	var plan := preserves.plan_inputs(fresh_avail, wilted_avail, prefer_wilted)
	if not plan["ok"]:
		return "加工%s需要背篓里至少 %d 份（现有 %d 份）。" % [
			crop.display_name, need_in, total_avail]
	var fresh_used: int = plan["fresh"]
	var wilted_used: int = plan["wilted"]
	var unit_price := preserves.compute_unit_price(crop.sell_price, fresh_used, wilted_used)
	budget.try_spend(DayBudget.ACTION_PROCESS)
	if fresh_used > 0:
		basket.take_fresh(crop_index, fresh_used)
	if wilted_used > 0:
		basket.take_wilted(crop_index, wilted_used)
	basket.add_processed(crop_index, unit_price, preserves.output_count())
	var used_desc := ""
	if fresh_used > 0 and wilted_used > 0:
		used_desc = "新鲜%s×%d + 变蔫%s×%d" % [crop.display_name, fresh_used, crop.display_name, wilted_used]
	elif wilted_used > 0:
		used_desc = "变蔫%s×%d" % [crop.display_name, wilted_used]
	else:
		used_desc = "新鲜%s×%d" % [crop.display_name, fresh_used]
	last_audio_cue = AudioCue.PICKLE
	return "花了 %d 体力，用%s做成「%s」×%d（单价 %d 文，口粮 %d，不腐坏），放进背篓。" % [
		budget.cost_of(DayBudget.ACTION_PROCESS),
		used_desc,
		Preserves.display_name(crop),
		preserves.output_count(),
		unit_price,
		preserves.food_value(),
	]


## Moves up to `count` processed units from the basket into the rice jar.
func transfer_processed_to_jar(crop_index: int, unit_price: int, count: int) -> String:
	if is_ended():
		return _locked_message()
	if crop_index < 0 or crop_index >= config.crops.size():
		return "无效的加工品。"
	var crop: CropType = config.crops[crop_index]
	var label := "%s(%d文)" % [Preserves.display_name(crop), unit_price]
	var available := basket.processed_count(crop_index, unit_price)
	var moved := mini(maxi(0, count), available)
	if moved <= 0:
		return "背篓里没有%s可拨进米缸。" % label
	basket.take_processed(crop_index, unit_price, moved)
	rice_jar.deposit_processed(crop_index, unit_price, moved)
	return "把%s × %d 拨进米缸（米缸现有 %d 份口粮，今晚需 %d 份）。" % [
		label, moved, rice_jar_food_value(), dinner_need()]


## Moves up to `count` processed units from the rice jar back into the basket.
## Processed goods never wilt on return.
func transfer_processed_to_basket(crop_index: int, unit_price: int, count: int) -> String:
	if is_ended():
		return _locked_message()
	if crop_index < 0 or crop_index >= config.crops.size():
		return "无效的加工品。"
	var crop: CropType = config.crops[crop_index]
	var label := "%s(%d文)" % [Preserves.display_name(crop), unit_price]
	var available := rice_jar.processed_count(crop_index, unit_price)
	if available <= 0:
		return "米缸里没有%s可拨回背篓。" % label
	if basket.free_slots() <= 0:
		return _basket_short_message(1)
	var requested := mini(maxi(0, count), available)
	var moved := mini(requested, basket.free_slots())
	rice_jar.withdraw_processed(crop_index, unit_price, moved)
	basket.add_processed(crop_index, unit_price, moved)
	var clamp_note := ""
	if moved < requested:
		clamp_note = "背篓空位不够，其余仍留在米缸。"
	return "把%s × %d 从米缸拨回背篓（米缸现有 %d 份口粮，今晚需 %d 份）。%s" % [
		label, moved, rice_jar_food_value(), dinner_need(), clamp_note]

## Moves up to `count` fresh or wilted units from the basket into the rice jar.
## The jar does not spoil them further. A wilting crop keeps its mark: pulling
## it back out makes that portion wilted immediately.
func transfer_crop_to_jar(crop_index: int, count: int, wilted: bool = false) -> String:
	if is_ended():
		return _locked_message()
	if crop_index < 0 or crop_index >= config.crops.size():
		return "无效的作物。"
	var crop: CropType = config.crops[crop_index]
	var label := _crop_label(crop, wilted)
	var available := basket.wilted_count(crop_index) if wilted else basket.fresh_count(crop_index)
	var moved := mini(maxi(0, count), available)
	if moved <= 0:
		return "背篓里没有%s可拨进米缸。" % label
	if wilted:
		basket.take_wilted(crop_index, moved)
		rice_jar.deposit_wilted_crop(crop_index, moved)
	else:
		basket.take_fresh(crop_index, moved)
		rice_jar.deposit_crop(crop_index, moved)
	return "把%s × %d 拨进米缸（米缸现有 %d 份口粮，今晚需 %d 份）。" % [
		label, moved, rice_jar_food_value(), dinner_need()]


## Moves up to `count` units from the rice jar back into the basket.
## `from_wilted` chooses the jar pile. A `wilts` crop, and anything already
## wilted, lands in the basket as wilted. Other crops and the count that does
## not fit stay put.
func transfer_crop_to_basket(crop_index: int, count: int, from_wilted: bool = false) -> String:
	if is_ended():
		return _locked_message()
	if crop_index < 0 or crop_index >= config.crops.size():
		return "无效的作物。"
	var crop: CropType = config.crops[crop_index]
	var jar_label := _crop_label(crop, from_wilted)
	var available := rice_jar.wilted_crops[crop_index] if from_wilted else rice_jar.crops[crop_index]
	if available <= 0:
		return "米缸里没有%s可拨回背篓。" % jar_label
	if basket.free_slots() <= 0:
		return _basket_short_message(1)
	var moved := mini(mini(maxi(0, count), available), basket.free_slots())
	var lands_wilted := from_wilted or crop.wilts
	if from_wilted:
		rice_jar.withdraw_wilted_crop(crop_index, moved)
	else:
		rice_jar.withdraw_crop(crop_index, moved)
	if lands_wilted:
		basket.add_wilted(crop_index, moved)
	else:
		basket.add_fresh(crop_index, moved, 0)
	var clamp_note := ""
	if moved < mini(maxi(0, count), available):
		clamp_note = "背篓空位不够，其余仍留在米缸。"
	var wilt_note := ""
	if lands_wilted and crop.wilts and not from_wilted:
		wilt_note = "拨回后立即变蔫，卖价按半价。"
	elif lands_wilted:
		wilt_note = "拨回仍是蔫的。"
	return "把%s × %d 从米缸拨回背篓（米缸现有 %d 份口粮，今晚需 %d 份）。%s%s" % [
		_crop_label(crop, lands_wilted), moved, rice_jar_food_value(), dinner_need(),
		wilt_note, clamp_note]


## Moves up to `count` bundles of wild goods from the basket into the rice jar.
func transfer_wild_to_jar(count: int) -> String:
	if is_ended():
		return _locked_message()
	var moved := mini(maxi(0, count), basket.wild_goods)
	if moved <= 0:
		return "背篓里没有山货可拨进米缸。"
	basket.take_wild_goods(moved)
	rice_jar.deposit_wild_goods(moved)
	return "把山货 × %d 拨进米缸（米缸现有 %d 份口粮，今晚需 %d 份）。" % [
		moved, rice_jar_food_value(), dinner_need()]


## Moves up to `count` bundles of wild goods from the rice jar back to the basket.
## Wild goods do not wilt on the way back. Extra units stay in the jar.
func transfer_wild_to_basket(count: int) -> String:
	if is_ended():
		return _locked_message()
	if rice_jar.wild_goods <= 0:
		return "米缸里没有山货可拨回背篓。"
	if basket.free_slots() <= 0:
		return _basket_short_message(1)
	var requested := mini(maxi(0, count), rice_jar.wild_goods)
	var moved := mini(requested, basket.free_slots())
	rice_jar.withdraw_wild_goods(moved)
	basket.add_wild_goods(moved)
	var clamp_note := ""
	if moved < requested:
		clamp_note = "背篓空位不够，其余仍留在米缸。"
	return "把山货 × %d 从米缸拨回背篓（米缸现有 %d 份口粮，今晚需 %d 份）。%s" % [
		moved, rice_jar_food_value(), dinner_need(), clamp_note]


## One-action group transfer: moves items from the basket into the rice jar
## until tonight's dinner need is covered or the basket runs out.
## Priority (per `rice-jar-wellbeing.md`):
## 1. Wilted crops before fresh crops, wild goods, and processed goods.
## 2. Within a tier, highest food/price ratio first; tie-break by lower price,
##    then crop index < wild goods < processed.
func fill_jar_for_dinner() -> String:
	if is_ended():
		return _locked_message()
	var need := dinner_need()
	var deficit := need - rice_jar_food_value()
	if deficit <= 0:
		return "米缸已有 %d 份口粮，够今晚一家%d口吃饱。" % [rice_jar_food_value(), family]
	var moved_units := 0
	while deficit > 0:
		var pick := _pick_next_dinner_item()
		if pick.is_empty():
			break
		var kind: String = pick["kind"]
		if kind == "crop":
			var crop_index: int = pick["crop_index"]
			var wilted: bool = pick["wilted"]
			if wilted:
				basket.take_wilted(crop_index, 1)
				rice_jar.deposit_wilted_crop(crop_index, 1)
			else:
				basket.take_fresh(crop_index, 1)
				rice_jar.deposit_crop(crop_index, 1)
		elif kind == "wild":
			basket.take_wild_goods(1)
			rice_jar.deposit_wild_goods(1)
		elif kind == "processed":
			var crop_index: int = pick["crop_index"]
			var unit_price: int = pick["unit_price"]
			basket.take_processed(crop_index, unit_price, 1)
			rice_jar.deposit_processed(crop_index, unit_price, 1)
		deficit -= int(pick["food"])
		moved_units += 1
	if moved_units == 0:
		return "背篓里没有余粮可拨！米缸还差 %d 份口粮，快去收菜或上山采货。" % deficit
	var jar_food := rice_jar_food_value()
	if jar_food >= need:
		return "一键拨入 %d 样进米缸：米缸现有 %d 份口粮，够今晚一家%d口吃饱！" % [
			moved_units, jar_food, family]
	return "已把背篓里 %d 样全拨进米缸（现有 %d 份口粮），今晚晚饭仍差 %d 份！" % [
		moved_units, jar_food, need - jar_food]


func _pick_next_dinner_item() -> Dictionary:
	var candidates: Array[Dictionary] = []
	for crop_index in range(config.crops.size()):
		var crop := config.crops[crop_index]
		if basket.wilted_count(crop_index) > 0:
			candidates.append({
				"kind": "crop",
				"crop_index": crop_index,
				"wilted": true,
				"tier": 0,
				"kind_rank": 0,
				"food": _food_per_unit(crop_index, true),
				"price": crop.sell_price,
				"unit_price": 0,
			})
		if basket.fresh_count(crop_index) > 0:
			candidates.append({
				"kind": "crop",
				"crop_index": crop_index,
				"wilted": false,
				"tier": 1,
				"kind_rank": 0,
				"food": _food_per_unit(crop_index, false),
				"price": crop.sell_price,
				"unit_price": 0,
			})
	if basket.wild_goods > 0:
		candidates.append({
			"kind": "wild",
			"crop_index": -1,
			"wilted": false,
			"tier": 1,
			"kind_rank": 1,
			"food": config.wild_goods_food,
			"price": config.wild_goods_price,
			"unit_price": 0,
		})
	for batch in basket.processed_batches():
		candidates.append({
			"kind": "processed",
			"crop_index": batch.crop_index,
			"wilted": false,
			"tier": 1,
			"kind_rank": 2,
			"food": config.processing_food,
			"price": batch.unit_price,
			"unit_price": batch.unit_price,
		})
	if candidates.is_empty():
		return {}
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a["tier"]) != int(b["tier"]):
			return int(a["tier"]) < int(b["tier"])
		var lhs := int(a["food"]) * int(b["price"])
		var rhs := int(b["food"]) * int(a["price"])
		if lhs != rhs:
			return lhs > rhs
		if int(a["price"]) != int(b["price"]):
			return int(a["price"]) < int(b["price"])
		if int(a["kind_rank"]) != int(b["kind_rank"]):
			return int(a["kind_rank"]) < int(b["kind_rank"])
		return int(a["crop_index"]) < int(b["crop_index"])
	)
	return candidates[0]


## Repairs the yard or builds the brick house when the family can afford it;
## otherwise explains what the next milestone costs. Never triggers the ending
## directly — win evaluation runs at overnight step 7.
func upgrade_house() -> String:
	last_audio_cue = AudioCue.NONE
	if is_ended():
		return _locked_message()
	var result := homestead.try_upgrade(house_stage, money, welfare)
	if bool(result["at_max"]):
		var gap := homestead.welfare_gap(welfare)
		if gap > 0:
			return "两层红砖楼已建成。当前安居 %d，还差 %d 才能安居乐业。" % [int(welfare), gap]
		return "两层红砖楼已建成，安居已达标（%d/%d），今晚过夜时结算结局。" % [
			int(welfare), int(config.welfare_ending_threshold)]
	if not bool(result["upgraded"]):
		return "「%s」需 %d 文（差 %d 文）。" % [
			String(result["label"]), int(result["cost"]), int(result["shortfall"])]
	money = int(result["new_money"])
	house_stage = int(result["new_stage"])
	family = int(result["new_family"])
	welfare = float(result["new_welfare"])
	last_audio_cue = AudioCue.REPAIR
	var cost: int = int(result["cost"])
	var gain: int = int(result["welfare_gain"])
	if house_stage == Homestead.STAGE_YARD:
		milestones.append("第%d天：攒够%d文修缮院子，大娃热热闹闹成了婚！" % [day, cost])
		return "喜事！大娃成婚了，院子修缮一新，家里剩 %d 口人，安居+%d。" % [family, gain]
	milestones.append("第%d天：攒够%d文盖起两层红砖楼，二娃也成了家！" % [day, cost])
	var gap := homestead.welfare_gap(welfare)
	if gap > 0:
		return "两层红砖楼落成！二娃也成了家，家里剩 %d 口人，安居+%d；还差 %d 安居才能安居乐业。" % [
			family, gain, gap]
	return "两层红砖楼落成！二娃也成了家，家里剩 %d 口人，安居+%d；今晚过夜时结算结局。" % [
		family, gain]


# --- Plot dispatch ---------------------------------------------------------

func _plot_action(plot_index: int, crop_index: int) -> String:
	var plot: Plot = plots[plot_index]
	if plot.crop_index < 0:
		return plant_at(plot_index, crop_index)
	if plot.days >= config.crops[plot.crop_index].days:
		return harvest_at(plot_index)
	if plot.watered:
		return "这块地已经浇过水了，等它长成。"
	return water_plot(plot_index)


func _needs_water(plot: Plot) -> bool:
	if plot.crop_index < 0 or plot.watered:
		return false
	return plot.days < config.crops[plot.crop_index].days


func _thirsty_plot_count() -> int:
	var thirsty := 0
	for plot in plots:
		if _needs_water(plot):
			thirsty += 1
	return thirsty


func _short_of_stamina(action: StringName, label: String) -> String:
	last_audio_cue = AudioCue.DENY_STAMINA
	return "%s要 %d 点体力，今天只剩 %d 点。回家按 T 过夜。" % [
		label, budget.cost_of(action), budget.stamina()]


func _locked_message() -> String:
	if is_game_over:
		return "一家已经挨饿散伙，本局结束。按 R 重开。"
	return "已达成「安居乐业」，本局结束。按 R 重开。"


## Dinner portions one basket or jar unit is worth. Wilted units use the
## reduced value from config; the view should call this instead of subtracting.
func _food_per_unit(crop_index: int, wilted: bool) -> int:
	return RiceJar.unit_food(
		config.crops[crop_index], wilted, config.wilt_food_penalty, config.wilt_food_min
	)


## Player-facing name. Wilted portions carry the （蔫） suffix.
func _crop_label(crop: CropType, wilted: bool) -> String:
	if wilted:
		return "%s(蔫)" % crop.display_name
	return crop.display_name


## Refusal used when a harvest, a forage or a transfer would exceed the basket.
## Nothing is spent and nothing is discarded.
func _basket_short_message(incoming: int) -> String:
	if incoming > 1:
		return "背篓空间不足（%d/%d，本次需要 %d 格），请先卖、先吃或先加工。" % [
			basket.total_units(), basket.capacity, incoming]
	return "背篓空间不足（%d/%d），请先卖、先吃或先加工。" % [
		basket.total_units(), basket.capacity]


# --- The overnight ---------------------------------------------------------

## One overnight. Order: new day and stamina, growth, dinner, then basket
## spoilage, then market price recovery, then weather. A dinner that ends the
## game returns before spoilage, price recovery, and the new weather.
## Returns how many basket portions wilted, or 0 when the night stopped early.
func _advance_day() -> int:
	if _settling:
		return 0
	_settling = true
	var closed_day := day
	day += 1
	budget.start_new_day()
	var matured := _grow_crops()
	var food_note := _settle_food(closed_day)
	if is_game_over:
		daily_report = "第%d天结算：%s" % [closed_day, food_note]
		_settling = false
		return 0
	var spoiled := basket.advance_spoilage(config.crops)
	market_stall.recover_overnight()
	_roll_day_conditions()
	var weather_note := "今日下雨（全田自动浇水）" if is_rainy else "今日晴朗"
	var market_note := ""
	if is_market_day:
		var names := PackedStringArray()
		for crop_index in hot_crop_indices:
			names.append(config.crops[crop_index].display_name)
		market_note = "｜大平镇赶集日！热销(%sx)：" % config.hot_multiplier + "、".join(names)
	var spoil_note := ""
	if spoiled > 0:
		spoil_note = "；背篓 %d 份速生菜变蔫" % spoiled
	daily_report = "第%d天结算：%s；熟了%d块地%s。%s%s" % [
		closed_day, food_note, matured, spoil_note, weather_note, market_note]
	_check_ending(closed_day)
	_settling = false
	return spoiled


## Grows every planted crop by the watered or dry amount, settles fallow
## fertility recovery on empty plots not harvested today, clears watering and
## `harvested_today`; returns how many plots ripened overnight.
func _grow_crops() -> int:
	var matured := 0
	for plot in plots:
		if plot.crop_index >= 0:
			var crop: CropType = config.crops[plot.crop_index]
			if plot.days < crop.days:
				var growth := config.growth_watered_days if plot.watered else config.growth_dry_days
				plot.days = mini(crop.days, plot.days + growth)
				if plot.days >= crop.days:
					matured += 1
			plot.watered = false
		else:
			var fallow := soil.settle_fallow(plot.fertility, true, plot.harvested_today, plot.rested)
			plot.fertility = int(fallow["fertility"])
			plot.rested = bool(fallow["rested"])
		plot.harvested_today = false
	return matured


## Feeds the family ONLY from the rice jar and moves 安居; returns the dinner
## line for the daily report (specifying exact meal and shortfall when short).
func _settle_food(closed_day: int) -> String:
	var result := rice_jar.consume_dinner(
		dinner_need(), config.crops, config.wild_goods_food,
		config.wilt_food_penalty, config.wilt_food_min, config.processing_food
	)
	var shortfall: int = result["shortfall"]
	var fed: int = result["fed"]
	var remaining_food: int = result["remaining_food"]
	if shortfall == 0:
		welfare = minf(config.welfare_max, welfare + config.food_welfare_gain)
		return "第%d天晚饭一家%d口吃饱（米缸余%d份口粮，安居+%d）" % [
			closed_day, family, remaining_food, int(config.food_welfare_gain)]
	var loss := config.food_welfare_loss_per_portion * float(shortfall)
	welfare = maxf(config.welfare_fail_threshold, welfare - loss)
	if welfare <= config.welfare_fail_threshold:
		is_game_over = true
		milestones.append("第%d天：安居归零，一家挨饿散伙。" % closed_day)
		return "第%d天晚饭缺 %d 份口粮（家里%d口只凑出%d份，安居-%d），一家挨饿散伙！" % [
			closed_day, shortfall, family, fed, int(loss)]
	return "第%d天晚饭缺 %d 份口粮（家里%d口只凑出%d份，安居-%d），记得往米缸拨菜！" % [
		closed_day, shortfall, family, fed, int(loss)]


## Rolls the new day's weather and market, and soaks the field when it rains.
func _roll_day_conditions() -> void:
	is_rainy = day >= config.rain_from_day and _rng.randf() < config.rain_chance
	is_market_day = day % config.market_period_days == 0
	hot_crop_indices.clear()
	if is_market_day:
		var pool: Array[int] = []
		for crop_index in range(config.crops.size()):
			pool.append(crop_index)
		for _pick in range(mini(config.hot_crop_count, pool.size())):
			var chosen := _rng.randi_range(0, pool.size() - 1)
			hot_crop_indices.append(pool[chosen])
			pool.remove_at(chosen)
	if is_rainy:
		for plot in plots:
			if plot.crop_index >= 0 and plot.days < config.crops[plot.crop_index].days:
				plot.watered = true


func _check_ending(closed_day: int) -> void:
	if homestead.should_trigger_ending(house_stage, welfare, is_game_over, ending_shown):
		ending_shown = true
		milestones.append("第%d天：达成「安居乐业」，累计卖菜 %d 文。" % [closed_day, total_earned])
