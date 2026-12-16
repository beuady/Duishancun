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


var config: GameConfig
## The day's stamina allowance; every action below spends through it.
var budget: DayBudget
## Family food jar stored at home; dinner consumes ONLY from here.
var rice_jar: RiceJar
## Selling counter at 大平镇菜市场; sells ONLY from the basket.
var market_stall: MarketStall

var day: int
var plots: Array[Plot] = []
## Units carried in the basket (背篓), indexed like [member GameConfig.crops].
var basket: Array[int] = []
## Bundles of mountain wild goods carried in the basket.
var basket_wild_goods := 0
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

var _rng := RandomNumberGenerator.new()


## `config_data` is the parsed `data/config.json`; it is shared, not copied.
func _init(config_data: GameConfig) -> void:
	config = config_data
	budget = DayBudget.new(config.stamina_max, config.action_costs)
	rice_jar = RiceJar.new(config.crops.size())
	market_stall = MarketStall.new(config)
	_rng.randomize()
	reset()


## Restarts at the configured opening day, money, family, basket and rice jar.
func reset() -> void:
	day = config.start_day
	money = config.start_money
	total_earned = 0
	family = config.start_family
	house_stage = 1
	welfare = config.welfare_start
	plots.clear()
	for _cell in range(config.plot_cols * config.plot_rows):
		plots.append(Plot.new())
	basket.clear()
	for _crop in range(config.crops.size()):
		basket.append(0)
	for crop_id in config.start_basket:
		basket[config.crop_index_by_id[crop_id]] = int(config.start_basket[crop_id])
	basket_wild_goods = 0
	rice_jar.reset(config.crops.size())
	for crop_id in config.start_rice_jar:
		rice_jar.deposit_crop(config.crop_index_by_id[crop_id], int(config.start_rice_jar[crop_id]))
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


## The rect of one plot, inset from its grid cell so beds read as separate.
func plot_rect(index: int) -> Rect2:
	var column := index % config.plot_cols
	var row := floori(float(index) / float(config.plot_cols))
	var cell := config.plot_origin + Vector2(column * config.plot_size.x, row * config.plot_size.y)
	var inset := Vector2(config.plot_inset, config.plot_inset)
	return Rect2(cell + inset, config.plot_size - inset * 2.0)


## The plot closest to `position` within interaction range, or -1 when none is.
func nearest_plot_index(position: Vector2) -> int:
	var best := -1
	var best_distance := config.interact_range
	for index in range(plots.size()):
		var distance := position.distance_to(plot_rect(index).get_center())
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
	return rice_jar.total_food_value(config.crops, config.wild_goods_food)


## True when `position` stands inside 自家院内 (yard, rice jar and house).
func is_in_house_zone(position: Vector2) -> bool:
	return config.house_zone.has_point(position)


## True when `position` stands inside 大平镇菜市场.
func is_in_market_zone(position: Vector2) -> bool:
	return config.market_zone.has_point(position)


# --- Interaction -----------------------------------------------------------

## Runs the one interaction (E) for wherever the player stands. `crop_index` is
## the seed currently selected, used only when the interaction is a planting.
## Yard (rice jar) and market stall open dedicated selection panels in the view.
func interact(position: Vector2, crop_index: int) -> String:
	if is_game_over:
		return _game_over_message()
	if config.market_zone.has_point(position):
		return "大平镇菜市场：请挑选背篓里的作物与份数出售（米缸口粮不会被卖）。"
	if config.mountain_zone.has_point(position):
		return forage()
	if config.house_zone.has_point(position):
		return "自家院内：可把菜在背篓与米缸间拨进拨出，或攒钱修缮房屋。"
	if config.well_zone.has_point(position):
		return water_field()
	var plot_index := nearest_plot_index(position)
	if plot_index < 0:
		return "走近农田、堆山、水井、我家或大平镇菜市场再按 E。"
	return _plot_action(plot_index, crop_index)


## Ends the day, but only inside 自家院内. Pressed anywhere else it explains why
## and changes nothing: no day advance, no stamina refill.
func try_end_day(position: Vector2) -> String:
	if is_game_over:
		return _game_over_message()
	if not config.house_zone.has_point(position):
		return "只有回到自家院内才能按 T 过夜；田间、堆山、集市都过不了夜。"
	_advance_day()
	if is_game_over:
		return "安居归零，一家挨饿散伙！本局结束，按 R 重开。"
	return "第%d天到了！体力已回满。" % day


## The one-line prompt for what E does where the player stands, or "" for none.
func hint_text(position: Vector2, crop_index: int) -> String:
	if is_game_over:
		return "一家挨饿散伙，本局已结束（按 R 重开）"
	if config.market_zone.has_point(position):
		if is_market_day:
			return "按 E 在大平镇菜市场挑菜出售（今日赶集 %s 倍价！只卖背篓）" % config.hot_multiplier
		return "按 E 在大平镇菜市场挑菜出售（只卖背篓，米缸不动）"
	if config.mountain_zone.has_point(position):
		return "按 E 上堆山采山货（-%d体力，进背篓，可卖或拨进米缸）" % budget.cost_of(DayBudget.ACTION_FORAGE)
	if config.well_zone.has_point(position):
		return "按 E 挑井水浇透全田（-%d体力）" % budget.cost_of(DayBudget.ACTION_WATER_FIELD)
	if config.house_zone.has_point(position):
		match house_stage:
			1:
				return "按 E 拨菜进出米缸 / 修院（需 %d 文）｜按 T 过夜" % config.house_stage2_cost
			2:
				return "按 E 拨菜进出米缸 / 盖红砖楼（需 %d 文）｜按 T 过夜" % config.house_stage3_cost
			_:
				return "按 E 拨菜进出米缸（红砖两层楼已建成）｜按 T 过夜"
	var plot_index := nearest_plot_index(position)
	if plot_index < 0:
		return ""
	var plot: Plot = plots[plot_index]
	if plot.crop_index < 0:
		var crop: CropType = config.crops[crop_index]
		return "按 E 播种 %s（%d文，-%d体力，%d天熟）" % [
			crop.display_name, crop.seed_cost, budget.cost_of(DayBudget.ACTION_PLANT), crop.days]
	var grown: CropType = config.crops[plot.crop_index]
	if plot.days >= grown.days:
		return "按 E 收获 %s（进背篓）" % grown.display_name
	if not plot.watered:
		return "按 E 浇水（-%d体力，加速生长）" % budget.cost_of(DayBudget.ACTION_WATER_PLOT)
	return "%s 生长中（已浇水 %d/%d天）" % [grown.display_name, plot.days, grown.days]


# --- Field actions ---------------------------------------------------------

## Plants the chosen seed on an empty plot. Refuses without spending anything
## when the day's stamina or the family's money falls short.
func plant_at(plot_index: int, crop_index: int) -> String:
	if is_game_over:
		return _game_over_message()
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
	return "播下%s（-%d文，-%d体力）。" % [
		crop.display_name, crop.seed_cost, budget.cost_of(DayBudget.ACTION_PLANT)]


## Harvests a ripe plot into the basket (背篓). Harvesting costs no stamina.
func harvest_at(plot_index: int) -> String:
	if is_game_over:
		return _game_over_message()
	var plot: Plot = plots[plot_index]
	var crop: CropType = config.crops[plot.crop_index]
	basket[plot.crop_index] += config.harvest_yield
	plot.crop_index = -1
	plot.days = 0
	plot.watered = false
	return "收获了%s × %d，放进背篓！" % [crop.display_name, config.harvest_yield]


## Waters one plot. Refuses without spending anything when stamina is short.
func water_plot(plot_index: int) -> String:
	if is_game_over:
		return _game_over_message()
	var plot: Plot = plots[plot_index]
	if plot.watered:
		return "这块地已经浇过水了，等它长成。"
	if not budget.can_afford(DayBudget.ACTION_WATER_PLOT):
		return _short_of_stamina(DayBudget.ACTION_WATER_PLOT, "浇一块地")
	budget.try_spend(DayBudget.ACTION_WATER_PLOT)
	plot.watered = true
	return "浇了水（-%d体力），长势更好。" % budget.cost_of(DayBudget.ACTION_WATER_PLOT)


## Carries well water over every planted plot at once. Refuses without spending
## anything when stamina is short.
func water_field() -> String:
	if is_game_over:
		return _game_over_message()
	var thirsty := 0
	for plot in plots:
		if _needs_water(plot):
			thirsty += 1
	if thirsty == 0:
		return "水井：地里暂时不需要浇水。"
	if not budget.can_afford(DayBudget.ACTION_WATER_FIELD):
		return _short_of_stamina(DayBudget.ACTION_WATER_FIELD, "挑井水浇全田")
	budget.try_spend(DayBudget.ACTION_WATER_FIELD)
	for plot in plots:
		if plot.crop_index >= 0 and plot.days < config.crops[plot.crop_index].days:
			plot.watered = true
	return "从水井挑水，一口气浇透了 %d 块田！（-%d体力）" % [
		thirsty, budget.cost_of(DayBudget.ACTION_WATER_FIELD)]


# --- Mountain and market ---------------------------------------------------

## One trip up 堆山 for a bundle of wild goods into the basket. Refuses without
## spending anything when stamina is short.
func forage() -> String:
	if is_game_over:
		return _game_over_message()
	if not budget.can_afford(DayBudget.ACTION_FORAGE):
		return _short_of_stamina(DayBudget.ACTION_FORAGE, "上堆山砍柴挖笋")
	budget.try_spend(DayBudget.ACTION_FORAGE)
	basket_wild_goods += 1
	return "在堆山采了 1 捆山货放进背篓（可拨进米缸顶 %d 份口粮，或去大平镇卖 %d 文）！" % [
		config.wild_goods_food, config.wild_goods_price]


## Today's price for one unit of `crop_index`, with the market-day multiplier.
func get_crop_price(crop_index: int) -> int:
	return market_stall.get_crop_price(crop_index, is_market_day, hot_crop_indices)


## Today's price for one bundle of mountain wild goods.
func get_wild_goods_price() -> int:
	return market_stall.get_wild_goods_price(is_market_day)


## Sells `count` units of `crop_index` from the basket. Never touches the rice jar.
func sell_crop(crop_index: int, count: int) -> String:
	if is_game_over:
		return _game_over_message()
	if crop_index < 0 or crop_index >= basket.size():
		return "无效的作物选择。"
	var crop: CropType = config.crops[crop_index]
	if basket[crop_index] <= 0:
		return "背篓里没有%s可卖（米缸里的口粮不会出售）。" % crop.display_name
	var result := market_stall.sell_crop(basket, crop_index, count, is_market_day, hot_crop_indices)
	var sold: int = result["sold"]
	if sold <= 0:
		return "请至少选择 1 份%s出售。" % crop.display_name
	var revenue: int = result["revenue"]
	var unit_price: int = result["unit_price"]
	money += revenue
	total_earned += revenue
	var tag := "（赶集热销！）" if is_market_day and hot_crop_indices.has(crop_index) else ""
	return "卖出%s × %d（单价%d文），入账 %d 文！%s" % [
		crop.display_name, sold, unit_price, revenue, tag]


## Shortcut: sells all units of `crop_index` currently in the basket.
func sell_crop_all(crop_index: int) -> String:
	if crop_index < 0 or crop_index >= basket.size():
		return "无效的作物选择。"
	return sell_crop(crop_index, basket[crop_index])


## Sells `count` bundles of wild goods from the basket. Never touches the rice jar.
func sell_wild_goods(count: int) -> String:
	if is_game_over:
		return _game_over_message()
	if basket_wild_goods <= 0:
		return "背篓里没有山货可卖（米缸里的存粮不会出售）。"
	var result := market_stall.sell_wild_goods(basket_wild_goods, count, is_market_day)
	var sold: int = result["sold"]
	if sold <= 0:
		return "请至少选择 1 捆山货出售。"
	basket_wild_goods -= sold
	var revenue: int = result["revenue"]
	var unit_price: int = result["unit_price"]
	money += revenue
	total_earned += revenue
	var tag := "（赶集高价！）" if is_market_day else ""
	return "卖出山货 × %d（单价%d文），入账 %d 文！%s" % [sold, unit_price, revenue, tag]


## Shortcut: sells all bundles of wild goods currently in the basket.
func sell_wild_goods_all() -> String:
	return sell_wild_goods(basket_wild_goods)


# --- Home: rice jar transfers & house upgrade ------------------------------

## Moves up to `count` units of `crop_index` from the basket into the rice jar.
func transfer_crop_to_jar(crop_index: int, count: int) -> String:
	if is_game_over:
		return _game_over_message()
	if crop_index < 0 or crop_index >= basket.size():
		return "无效的作物。"
	var crop: CropType = config.crops[crop_index]
	var moved := mini(maxi(0, count), basket[crop_index])
	if moved <= 0:
		return "背篓里没有%s可拨进米缸。" % crop.display_name
	basket[crop_index] -= moved
	rice_jar.deposit_crop(crop_index, moved)
	return "把%s × %d 拨进米缸（米缸现有 %d 份口粮，今晚需 %d 份）。" % [
		crop.display_name, moved, rice_jar_food_value(), dinner_need()]


## Moves up to `count` units of `crop_index` from the rice jar back to the basket.
func transfer_crop_to_basket(crop_index: int, count: int) -> String:
	if is_game_over:
		return _game_over_message()
	if crop_index < 0 or crop_index >= basket.size():
		return "无效的作物。"
	var crop: CropType = config.crops[crop_index]
	var moved := rice_jar.withdraw_crop(crop_index, maxi(0, count))
	if moved <= 0:
		return "米缸里没有%s可拨回背篓。" % crop.display_name
	basket[crop_index] += moved
	return "把%s × %d 从米缸拨回背篓（米缸现有 %d 份口粮，今晚需 %d 份）。" % [
		crop.display_name, moved, rice_jar_food_value(), dinner_need()]


## Moves up to `count` bundles of wild goods from the basket into the rice jar.
func transfer_wild_to_jar(count: int) -> String:
	if is_game_over:
		return _game_over_message()
	var moved := mini(maxi(0, count), basket_wild_goods)
	if moved <= 0:
		return "背篓里没有山货可拨进米缸。"
	basket_wild_goods -= moved
	rice_jar.deposit_wild_goods(moved)
	return "把山货 × %d 拨进米缸（米缸现有 %d 份口粮，今晚需 %d 份）。" % [
		moved, rice_jar_food_value(), dinner_need()]


## Moves up to `count` bundles of wild goods from the rice jar back to the basket.
func transfer_wild_to_basket(count: int) -> String:
	if is_game_over:
		return _game_over_message()
	var moved := rice_jar.withdraw_wild_goods(maxi(0, count))
	if moved <= 0:
		return "米缸里没有山货可拨回背篓。"
	basket_wild_goods += moved
	return "把山货 × %d 从米缸拨回背篓（米缸现有 %d 份口粮，今晚需 %d 份）。" % [
		moved, rice_jar_food_value(), dinner_need()]


## One-action group transfer: moves crops (and wild goods if needed) from the
## basket into the rice jar until tonight's dinner need is covered or the basket
## runs out, so feeding a family of 4 never takes 4+ presses.
func fill_jar_for_dinner() -> String:
	if is_game_over:
		return _game_over_message()
	var need := dinner_need()
	var deficit := need - rice_jar_food_value()
	if deficit <= 0:
		return "米缸已有 %d 份口粮，够今晚一家%d口吃饱。" % [rice_jar_food_value(), family]
	var moved_units := 0
	for crop_index in range(basket.size()):
		while deficit > 0 and basket[crop_index] > 0:
			basket[crop_index] -= 1
			rice_jar.deposit_crop(crop_index, 1)
			deficit -= config.crops[crop_index].food
			moved_units += 1
	while deficit > 0 and basket_wild_goods > 0:
		basket_wild_goods -= 1
		rice_jar.deposit_wild_goods(1)
		deficit -= config.wild_goods_food
		moved_units += 1
	if moved_units == 0:
		return "背篓里没有余粮可拨！米缸还差 %d 份口粮，快去收菜或上山采货。" % deficit
	var jar_food := rice_jar_food_value()
	if jar_food >= need:
		return "一键拨入 %d 样进米缸：米缸现有 %d 份口粮，够今晚一家%d口吃饱！" % [
			moved_units, jar_food, family]
	return "已把背篓里 %d 样全拨进米缸（现有 %d 份口粮），今晚晚饭仍差 %d 份！" % [
		moved_units, jar_food, need - jar_food]


## Repairs the yard or builds the brick house when the family can afford it;
## otherwise explains what the next milestone costs.
func upgrade_house() -> String:
	if is_game_over:
		return _game_over_message()
	if house_stage == 1:
		if money >= config.house_stage2_cost:
			money -= config.house_stage2_cost
			house_stage = 2
			family = config.house_stage2_family
			welfare = minf(config.welfare_max, welfare + config.house_stage2_welfare_gain)
			milestones.append("第%d天：攒够%d文修缮院子，大娃热热闹闹成了婚！" % [day, config.house_stage2_cost])
			return "喜事！大娃成婚了，院子修缮一新，家里剩 %d 口人吃饭。" % family
		return "「修院+大娃成婚」需 %d 文（差 %d 文）。" % [
			config.house_stage2_cost, config.house_stage2_cost - money]
	if house_stage == 2:
		if money >= config.house_stage3_cost:
			money -= config.house_stage3_cost
			house_stage = 3
			family = config.house_stage3_family
			welfare = minf(config.welfare_max, welfare + config.house_stage3_welfare_gain)
			milestones.append("第%d天：攒够%d文盖起两层红砖楼，二娃也成了家！" % [day, config.house_stage3_cost])
			_check_ending()
			return "红砖两层楼落成！两个娃都成家立业，家里 %d 口人安居乐业！" % family
		return "「盖两层红砖楼+二娃成婚」需 %d 文（差 %d 文）。" % [
			config.house_stage3_cost, config.house_stage3_cost - money]
	return "红砖两层楼已建成，按 T 过夜继续种地享受田园。"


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


func _short_of_stamina(action: StringName, label: String) -> String:
	return "%s要 %d 点体力，今天只剩 %d 点。回家按 T 过夜。" % [
		label, budget.cost_of(action), budget.stamina()]


func _game_over_message() -> String:
	return "一家已经挨饿散伙，本局结束。按 R 重开。"


# --- The overnight ---------------------------------------------------------

## One overnight, in the fixed order the story pins: growth, dinner, mood,
## weather and market, milestones. The day counter and the refill are part of it.
func _advance_day() -> void:
	var closed_day := day
	day += 1
	budget.start_new_day()
	var matured := _grow_crops()
	var food_note := _settle_food(closed_day)
	if is_game_over:
		daily_report = "第%d天结算：%s" % [closed_day, food_note]
		return
	_roll_day_conditions()
	var weather_note := "今日下雨（全田自动浇水）" if is_rainy else "今日晴朗"
	var market_note := ""
	if is_market_day:
		var names := PackedStringArray()
		for crop_index in hot_crop_indices:
			names.append(config.crops[crop_index].display_name)
		market_note = "｜大平镇赶集日！热销(%sx)：" % config.hot_multiplier + "、".join(names)
	daily_report = "第%d天结算：%s；熟了%d块地。%s%s" % [
		closed_day, food_note, matured, weather_note, market_note]
	_check_ending()


## Grows every planted crop by the watered or dry amount and clears the watering
## flag; returns how many plots ripened overnight.
func _grow_crops() -> int:
	var matured := 0
	for plot in plots:
		if plot.crop_index < 0:
			continue
		var crop: CropType = config.crops[plot.crop_index]
		if plot.days < crop.days:
			var growth := config.growth_watered_days if plot.watered else config.growth_dry_days
			plot.days = mini(crop.days, plot.days + growth)
			if plot.days >= crop.days:
				matured += 1
		plot.watered = false
	return matured


## Feeds the family ONLY from the rice jar and moves 安居; returns the dinner
## line for the daily report (specifying exact meal and shortfall when short).
func _settle_food(closed_day: int) -> String:
	var result := rice_jar.consume_dinner(dinner_need(), config.crops, config.wild_goods_food)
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
			if plot.crop_index >= 0:
				plot.watered = true


func _check_ending() -> void:
	if not is_game_over and house_stage >= 3 and welfare >= config.welfare_ending_threshold and not ending_shown:
		ending_shown = true
		milestones.append("第%d天：达成「安居乐业」，累计卖菜 %d 文。" % [day, total_earned])
