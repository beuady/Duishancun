## 堆山村 — playable slice for Story 001 & Story 002.
##
## Owns the view and the input: walks the player with WASD (or the arrow keys),
## opens the yard rice-jar panel or the market stall panel on E when standing in
## those zones, sends field/well/mountain E actions to [FarmWorld.interact],
## sends T to [FarmWorld.try_end_day], and draws the village, panels and HUD.
## All rules and balance numbers live outside this script — in [FarmWorld],
## [RiceJar], [MarketStall], [DayBudget] and `data/config.json`.
extends Node2D

enum PanelMode { NONE, YARD, MARKET }

const WILD_GOODS_ITEM_ID := -1
const MESSAGE_SECONDS := 3.5
const CONTROLS_HINT := "WASD移动  E/空格互动(院内拨米缸/集市挑菜卖)  [ ]或滚轮/数字键选种  T回家过夜  R重开"
# Baselines for the prompt and the message, measured up from the bottom edge.
# The 26 px gap between them clears both font sizes; the pair sits below the
# field's last-row labels and above the road label.
const HINT_BASELINE := 156.0
const MESSAGE_BASELINE := 130.0
const HINT_FONT_SIZE := 15
const MESSAGE_FONT_SIZE := 16
const FONT_NAMES := ["PingFang SC", "Hiragino Sans GB", "Heiti SC", "STHeiti", "Noto Sans CJK SC"]
const HORIZON_Y := 155.0
const ROAD_TOP := 595.0
const ROAD_HEIGHT := 42.0
const BOTTOM_HUD_HEIGHT := 96.0

# Presentation palette — art, not balance; tuning lives in data/config.json.
const SKY_CLEAR := Color(0.70, 0.86, 0.94)
const SKY_RAIN := Color(0.55, 0.64, 0.72)
const GRASS := Color(0.56, 0.74, 0.38)
const ROAD := Color(0.80, 0.70, 0.52)
const ROAD_TEXT := Color(0.35, 0.26, 0.16)
const HUD_BACKDROP := Color(0, 0, 0, 0.62)
const PANEL_BACKDROP := Color(0.08, 0.07, 0.05, 0.92)
const PANEL_ROW_SELECTED := Color(0.28, 0.38, 0.22, 0.75)
const SOIL_DRY := Color(0.48, 0.34, 0.22)
const SOIL_WET := Color(0.36, 0.24, 0.15)
const SOIL_EDGE := Color(0.24, 0.17, 0.10)
const EMPTY_PLOT_TEXT := Color(0.82, 0.76, 0.66)
const PLAYER_BODY := Color(0.16, 0.30, 0.66)
const PLAYER_HEAD := Color(0.95, 0.80, 0.65)
const WATER_DOT := Color(0.35, 0.70, 1.0)
const HINT_TEXT := Color(0.60, 1.0, 0.65)
const REPORT_TEXT := Color(0.95, 0.92, 0.72)
const CONTROLS_TEXT := Color(0.88, 0.88, 0.84)
const JAR_OK_TEXT := Color(0.70, 0.96, 0.70)
const JAR_SHORT_TEXT := Color(1.0, 0.62, 0.45)

var _config: GameConfig
var _world: FarmWorld
var _font: SystemFont
var _player_pos: Vector2
var _selected_crop := 0
var _message := ""
var _message_left := 0.0

var _active_panel := PanelMode.NONE
var _panel_cursor := 0
var _market_sell_count := 1


func _ready() -> void:
	_config = GameConfig.load_default()
	_world = FarmWorld.new(_config)
	_font = SystemFont.new()
	_font.font_names = PackedStringArray(FONT_NAMES)
	var window := get_window()
	window.content_scale_size = Vector2i(_config.viewport_size)
	window.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	_reset()


func _reset() -> void:
	_world.reset()
	_player_pos = _config.spawn
	_selected_crop = 0
	_active_panel = PanelMode.NONE
	_panel_cursor = 0
	_market_sell_count = 1
	_show_message("WASD移动 | E互动(院内拨米缸/集市挑菜) | [ ]选种 | T回家过夜 | R重开")


func _process(delta: float) -> void:
	if _active_panel == PanelMode.NONE and not _world.is_game_over:
		var direction := Vector2.ZERO
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			direction.x -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			direction.x += 1.0
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			direction.y -= 1.0
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			direction.y += 1.0
		if direction != Vector2.ZERO:
			_player_pos += direction.normalized() * _config.player_speed * delta
		_player_pos = _world.clamp_position(_player_pos)
	if _message_left > 0.0:
		_message_left -= delta
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if _active_panel == PanelMode.NONE and not _world.is_game_over:
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				_cycle_crop(-1)
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_cycle_crop(1)
		elif _active_panel != PanelMode.NONE:
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				_move_panel_cursor(-1)
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_move_panel_cursor(1)
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R:
			_reset()
			return
		if _world.is_game_over:
			return
		if _active_panel == PanelMode.YARD:
			_handle_yard_input(event.keycode)
			return
		if _active_panel == PanelMode.MARKET:
			_handle_market_input(event.keycode)
			return
		match event.keycode:
			KEY_E, KEY_SPACE:
				_trigger_interact()
			KEY_T:
				_show_message(_world.try_end_day(_player_pos))
			KEY_BRACKETLEFT:
				_cycle_crop(-1)
			KEY_BRACKETRIGHT:
				_cycle_crop(1)
			KEY_1: _select_crop(0)
			KEY_2: _select_crop(1)
			KEY_3: _select_crop(2)
			KEY_4: _select_crop(3)
			KEY_5: _select_crop(4)
			KEY_6: _select_crop(5)
			KEY_7: _select_crop(6)
			KEY_8: _select_crop(7)
			KEY_9: _select_crop(8)
			KEY_0: _select_crop(9)
			KEY_MINUS: _select_crop(10)


func _trigger_interact() -> void:
	if _world.is_in_house_zone(_player_pos):
		_active_panel = PanelMode.YARD
		_panel_cursor = 0
		return
	if _world.is_in_market_zone(_player_pos):
		_active_panel = PanelMode.MARKET
		_panel_cursor = 0
		_market_sell_count = 1
		_sync_market_sell_count()
		return
	_show_message(_world.interact(_player_pos, _selected_crop))


# --- Yard panel (rice jar <-> basket & house upgrade) ----------------------

func _yard_item_ids() -> Array[int]:
	var ids: Array[int] = []
	for crop_index in range(_config.crops.size()):
		if _world.basket[crop_index] > 0 or _world.rice_jar.crops[crop_index] > 0:
			ids.append(crop_index)
	if _world.basket_wild_goods > 0 or _world.rice_jar.wild_goods > 0:
		ids.append(WILD_GOODS_ITEM_ID)
	return ids


func _handle_yard_input(keycode: Key) -> void:
	var ids := _yard_item_ids()
	if ids.size() > 0:
		_panel_cursor = clampi(_panel_cursor, 0, ids.size() - 1)
	else:
		_panel_cursor = 0
	match keycode:
		KEY_ESCAPE, KEY_Q:
			_active_panel = PanelMode.NONE
		KEY_W, KEY_UP:
			_move_panel_cursor(-1)
		KEY_S, KEY_DOWN:
			_move_panel_cursor(1)
		KEY_D, KEY_RIGHT:
			if ids.size() > 0:
				_transfer_yard_item(ids[_panel_cursor], true, 1)
		KEY_E, KEY_SPACE:
			if ids.size() > 0:
				_transfer_yard_item(ids[_panel_cursor], true, _config.food_transfer_batch_size)
		KEY_A, KEY_LEFT:
			if ids.size() > 0:
				_transfer_yard_item(ids[_panel_cursor], false, 1)
		KEY_X, KEY_BACKSPACE:
			if ids.size() > 0:
				_transfer_yard_item(ids[_panel_cursor], false, _config.food_transfer_batch_size)
		KEY_F:
			_show_message(_world.fill_jar_for_dinner())
		KEY_U:
			_show_message(_world.upgrade_house())
		KEY_T:
			_active_panel = PanelMode.NONE
			_show_message(_world.try_end_day(_player_pos))


func _transfer_yard_item(item_id: int, to_jar: bool, count: int) -> void:
	if item_id == WILD_GOODS_ITEM_ID:
		if to_jar:
			_show_message(_world.transfer_wild_to_jar(count))
		else:
			_show_message(_world.transfer_wild_to_basket(count))
	else:
		if to_jar:
			_show_message(_world.transfer_crop_to_jar(item_id, count))
		else:
			_show_message(_world.transfer_crop_to_basket(item_id, count))


# --- Market stall panel (per-crop selling from basket only) ----------------

func _market_item_ids() -> Array[int]:
	var ids: Array[int] = []
	for crop_index in range(_config.crops.size()):
		if _world.basket[crop_index] > 0:
			ids.append(crop_index)
	if _world.basket_wild_goods > 0:
		ids.append(WILD_GOODS_ITEM_ID)
	return ids


func _market_available_for(item_id: int) -> int:
	if item_id == WILD_GOODS_ITEM_ID:
		return _world.basket_wild_goods
	return _world.basket[item_id]


func _sync_market_sell_count() -> void:
	var ids := _market_item_ids()
	if ids.is_empty():
		_panel_cursor = 0
		_market_sell_count = 0
		return
	_panel_cursor = clampi(_panel_cursor, 0, ids.size() - 1)
	var available := _market_available_for(ids[_panel_cursor])
	_market_sell_count = clampi(maxi(1, _market_sell_count), 1, available)


func _handle_market_input(keycode: Key) -> void:
	var ids := _market_item_ids()
	match keycode:
		KEY_ESCAPE, KEY_Q:
			_active_panel = PanelMode.NONE
		KEY_W, KEY_UP:
			_move_panel_cursor(-1)
			_market_sell_count = 1
			_sync_market_sell_count()
		KEY_S, KEY_DOWN:
			_move_panel_cursor(1)
			_market_sell_count = 1
			_sync_market_sell_count()
		KEY_A, KEY_LEFT:
			if ids.size() > 0:
				_market_sell_count = maxi(1, _market_sell_count - 1)
		KEY_D, KEY_RIGHT:
			if ids.size() > 0:
				var available := _market_available_for(ids[_panel_cursor])
				_market_sell_count = mini(available, _market_sell_count + 1)
		KEY_E, KEY_SPACE, KEY_ENTER:
			if ids.size() > 0:
				var item_id := ids[_panel_cursor]
				if item_id == WILD_GOODS_ITEM_ID:
					_show_message(_world.sell_wild_goods(_market_sell_count))
				else:
					_show_message(_world.sell_crop(item_id, _market_sell_count))
				_sync_market_sell_count()
		KEY_F:
			if ids.size() > 0:
				var item_id := ids[_panel_cursor]
				if item_id == WILD_GOODS_ITEM_ID:
					_show_message(_world.sell_wild_goods_all())
				else:
					_show_message(_world.sell_crop_all(item_id))
				_sync_market_sell_count()


func _move_panel_cursor(step: int) -> void:
	var ids := _yard_item_ids() if _active_panel == PanelMode.YARD else _market_item_ids()
	if ids.is_empty():
		_panel_cursor = 0
		return
	_panel_cursor = (_panel_cursor + step + ids.size()) % ids.size()


func _cycle_crop(step: int) -> void:
	_selected_crop = (_selected_crop + step + _config.crops.size()) % _config.crops.size()
	var crop := _config.crops[_selected_crop]
	_show_message("选种：%s（%s｜%d天｜种子%d文｜卖%d文｜口粮%d）" % [
		crop.display_name, crop.tier, crop.days, crop.seed_cost, crop.sell_price, crop.food])


func _select_crop(index: int) -> void:
	if index < 0 or index >= _config.crops.size():
		return
	_selected_crop = index
	var crop := _config.crops[_selected_crop]
	_show_message("选种：%s（%d天｜种子%d文｜卖%d文｜口粮%d）" % [
		crop.display_name, crop.days, crop.seed_cost, crop.sell_price, crop.food])


func _show_message(text: String) -> void:
	_message = text
	_message_left = MESSAGE_SECONDS


# --- Drawing ---------------------------------------------------------------

func _draw() -> void:
	_draw_ground()
	_draw_mountain()
	_draw_road()
	_draw_well()
	_draw_house()
	_draw_plots()
	_draw_market()
	_draw_player()
	if _world.is_rainy:
		_draw_rain()
	_draw_hud()
	if _active_panel == PanelMode.YARD:
		_draw_yard_panel()
	elif _active_panel == PanelMode.MARKET:
		_draw_market_panel()
	if _world.is_game_over:
		_draw_game_over_panel()
	elif _world.ending_shown:
		_draw_ending_panel()


func _draw_ground() -> void:
	var sky := SKY_RAIN if _world.is_rainy else SKY_CLEAR
	draw_rect(Rect2(Vector2.ZERO, _config.viewport_size), sky)
	draw_rect(Rect2(0, HORIZON_Y, _config.viewport_size.x, _config.viewport_size.y - HORIZON_Y), GRASS)


func _draw_mountain() -> void:
	draw_colored_polygon(PackedVector2Array([
		Vector2(-30, 175), Vector2(180, 40), Vector2(400, 175)]), Color(0.32, 0.46, 0.38))
	draw_colored_polygon(PackedVector2Array([
		Vector2(300, 175), Vector2(590, 22), Vector2(880, 175)]), Color(0.26, 0.40, 0.32))
	draw_colored_polygon(PackedVector2Array([
		Vector2(760, 175), Vector2(1040, 50), Vector2(1310, 175)]), Color(0.30, 0.45, 0.36))
	draw_rect(_config.mountain_zone, Color(0.22, 0.38, 0.24, 0.35))
	draw_string(_font, Vector2(500, 118), "湖北·堆山（走近可上山采竹笋/干柴）",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.96, 0.96, 0.90))


func _draw_road() -> void:
	draw_rect(Rect2(0, ROAD_TOP, _config.viewport_size.x, ROAD_HEIGHT), ROAD)
	draw_string(_font, Vector2(520, 622), "← 堆山村口土路 · 往东去大平镇 →",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 15, ROAD_TEXT)


func _draw_well() -> void:
	draw_circle(Vector2(105, 535), 28, Color(0.45, 0.48, 0.52))
	draw_circle(Vector2(105, 535), 20, Color(0.25, 0.55, 0.80))
	draw_string(_font, Vector2(62, 578), "村口水井", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)


func _draw_house() -> void:
	match _world.house_stage:
		3:
			draw_rect(Rect2(55, 255, 240, 82), Color(0.74, 0.28, 0.20))
			draw_rect(Rect2(55, 337, 240, 82), Color(0.70, 0.25, 0.18))
			for window_x in [95, 175, 255]:
				draw_rect(Rect2(window_x - 14, 275, 28, 28), Color(0.86, 0.94, 1.0))
				draw_rect(Rect2(window_x - 14, 357, 28, 28), Color(0.86, 0.94, 1.0))
			draw_colored_polygon(PackedVector2Array([
				Vector2(38, 258), Vector2(175, 195), Vector2(312, 258)]), Color(0.34, 0.22, 0.18))
			draw_string(_font, Vector2(55, 444), "我家：两层红砖楼（两娃皆成婚）",
				HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1.0, 0.95, 0.7))
		2:
			draw_rect(Rect2(55, 290, 240, 110), Color(0.92, 0.87, 0.76))
			draw_colored_polygon(PackedVector2Array([
				Vector2(38, 295), Vector2(175, 225), Vector2(312, 295)]), Color(0.38, 0.42, 0.46))
			draw_rect(Rect2(145, 335, 60, 65), Color(0.55, 0.25, 0.18))
			draw_rect(Rect2(165, 345, 20, 20), Color(0.88, 0.15, 0.15))
			draw_string(_font, Vector2(55, 424), "我家：修缮瓦房（大娃已成婚）",
				HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)
		_:
			draw_rect(Rect2(55, 295, 240, 105), Color(0.86, 0.82, 0.72))
			draw_colored_polygon(PackedVector2Array([
				Vector2(38, 300), Vector2(175, 232), Vector2(312, 300)]), Color(0.42, 0.43, 0.45))
			draw_rect(Rect2(145, 340, 60, 60), Color(0.44, 0.29, 0.18))
			draw_string(_font, Vector2(55, 424), "我家：老瓦房（一家%d口）" % _world.family,
				HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)


func _draw_plots() -> void:
	var near := _world.nearest_plot_index(_player_pos)
	for index in range(_world.plot_count()):
		_draw_plot(index)
		if index == near:
			draw_rect(_world.plot_rect(index), Color.YELLOW, false, 3.0)


func _draw_plot(index: int) -> void:
	var rect := _world.plot_rect(index)
	var plot := _world.plots[index]
	draw_rect(rect, SOIL_WET if plot.watered else SOIL_DRY)
	if plot.crop_index >= 0:
		var crop: CropType = _config.crops[plot.crop_index]
		var ratio := clampf(float(plot.days) / float(crop.days), 0.0, 1.0)
		draw_circle(rect.get_center() + Vector2(0, -8), 7.0 + 16.0 * ratio, crop.color)
		var label := "★可收" if ratio >= 1.0 else "%s %d/%d" % [crop.display_name, plot.days, crop.days]
		draw_string(_font, Vector2(rect.position.x, rect.end.y - 6), label,
			HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 13,
			Color.YELLOW if ratio >= 1.0 else Color.WHITE)
		if plot.watered:
			draw_circle(rect.position + Vector2(10, 10), 4.0, WATER_DOT)
	else:
		draw_string(_font, Vector2(rect.position.x, rect.end.y - 6), "空田",
			HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 13, EMPTY_PLOT_TEXT)
	draw_rect(rect, SOIL_EDGE, false, 2.0)


func _draw_market() -> void:
	draw_rect(Rect2(1010, 240, 230, 175), Color(0.84, 0.54, 0.38))
	draw_colored_polygon(PackedVector2Array([
		Vector2(990, 245), Vector2(1125, 185), Vector2(1260, 245)]), Color(0.56, 0.28, 0.18))
	var title := "大平镇菜市场【赶集！】" if _world.is_market_day else "大平镇菜市场"
	draw_string(_font, Vector2(1010, 325), title, HORIZONTAL_ALIGNMENT_CENTER, 230, 18,
		Color.YELLOW if _world.is_market_day else Color.WHITE)
	if _world.is_market_day:
		var hot := PackedStringArray()
		for crop_index in _world.hot_crop_indices:
			hot.append(_config.crops[crop_index].display_name)
		draw_string(_font, Vector2(990, 360), "热销:" + " ".join(hot),
			HORIZONTAL_ALIGNMENT_CENTER, 270, 14, Color(1.0, 0.95, 0.65))


func _draw_player() -> void:
	draw_circle(_player_pos, 12, PLAYER_BODY)
	draw_circle(_player_pos + Vector2(0, -16), 8, PLAYER_HEAD)


func _draw_rain() -> void:
	for rain_x in range(20, int(_config.viewport_size.x), 55):
		for rain_y in range(60, int(_config.viewport_size.y) - 70, 65):
			draw_line(Vector2(rain_x, rain_y), Vector2(rain_x - 6, rain_y + 16),
				Color(0.8, 0.9, 1.0, 0.45), 1.5)


func _format_container_items(crops_array: Array[int], wild_count: int) -> String:
	var parts := PackedStringArray()
	if wild_count > 0:
		parts.append("山货×%d" % wild_count)
	for crop_index in range(crops_array.size()):
		if crops_array[crop_index] > 0:
			parts.append("%s×%d" % [_config.crops[crop_index].display_name, crops_array[crop_index]])
	return "、".join(parts) if parts.size() > 0 else "空"


func _draw_hud() -> void:
	var width := _config.viewport_size.x
	var height := _config.viewport_size.y

	draw_rect(Rect2(0, 0, width, 54), HUD_BACKDROP)
	var weather := "雨天" if _world.is_rainy else "晴天"
	var market := "｜赶集日！" if _world.is_market_day else ""
	var crop: CropType = _config.crops[_selected_crop]
	var top := "第%d天(%s%s)  |  体力 %d/%d  |  家里%d口  |  存钱 %d文  |  安居 %d  |  选种:%s(%d文)" % [
		_world.day, weather, market, _world.budget.stamina(), _world.budget.maximum(),
		_world.family, _world.money, int(_world.welfare), crop.display_name, crop.seed_cost]
	draw_string(_font, Vector2(14, 24), top, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)
	draw_string(_font, Vector2(14, 46), _world.daily_report,
		HORIZONTAL_ALIGNMENT_LEFT, width - 28, 13, REPORT_TEXT)

	draw_rect(Rect2(0, height - BOTTOM_HUD_HEIGHT, width, BOTTOM_HUD_HEIGHT), HUD_BACKDROP)
	var basket_text := "背篓（可卖/可拨）：" + _format_container_items(_world.basket, _world.basket_wild_goods)
	draw_string(_font, Vector2(14, height - 70), basket_text,
		HORIZONTAL_ALIGNMENT_LEFT, width - 28, 15, Color.WHITE)

	var need := _world.dinner_need()
	var jar_food := _world.rice_jar_food_value()
	var jar_status := "够吃" if jar_food >= need else "差%d份！" % (need - jar_food)
	var jar_text := "米缸（晚饭 %d/%d份 · %s）：%s" % [
		jar_food, need, jar_status,
		_format_container_items(_world.rice_jar.crops, _world.rice_jar.wild_goods)]
	draw_string(_font, Vector2(14, height - 44), jar_text,
		HORIZONTAL_ALIGNMENT_LEFT, width - 28, 15,
		JAR_OK_TEXT if jar_food >= need else JAR_SHORT_TEXT)

	draw_string(_font, Vector2(14, height - 16), CONTROLS_HINT,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 13, CONTROLS_TEXT)

	if _active_panel == PanelMode.NONE:
		var hint := _world.hint_text(_player_pos, _selected_crop)
		if hint != "":
			draw_string(_font, Vector2(340, height - HINT_BASELINE), hint,
				HORIZONTAL_ALIGNMENT_LEFT, -1, HINT_FONT_SIZE, HINT_TEXT)
	if _message_left > 0.0:
		draw_string(_font, Vector2(340, height - MESSAGE_BASELINE), _message,
			HORIZONTAL_ALIGNMENT_LEFT, -1, MESSAGE_FONT_SIZE, Color.YELLOW)


func _draw_yard_panel() -> void:
	var panel_rect := Rect2(200, 100, 880, 440)
	draw_rect(panel_rect, PANEL_BACKDROP)
	draw_rect(panel_rect, Color(0.85, 0.75, 0.45), false, 3.0)

	draw_string(_font, Vector2(220, 138), "自家院内 · 米缸拨菜与修房",
		HORIZONTAL_ALIGNMENT_LEFT, 840, 22, Color(1.0, 0.94, 0.65))

	var need := _world.dinner_need()
	var jar_food := _world.rice_jar_food_value()
	var status := "已够今晚吃饱" if jar_food >= need else "还差 %d 份口粮（缺1份安居-%d）" % [
		need - jar_food, int(_config.food_welfare_loss_per_portion)]
	draw_string(_font, Vector2(220, 168),
		"今晚晚饭需 %d 份口粮 ｜ 米缸现有 %d 份（%s）" % [need, jar_food, status],
		HORIZONTAL_ALIGNMENT_LEFT, 840, 16,
		JAR_OK_TEXT if jar_food >= need else JAR_SHORT_TEXT)

	var ids := _yard_item_ids()
	if ids.is_empty():
		draw_string(_font, Vector2(220, 230), "背篓和米缸目前都是空的。先下地收菜或上堆山采点山货。",
			HORIZONTAL_ALIGNMENT_LEFT, 840, 16, Color(0.85, 0.85, 0.80))
	else:
		_panel_cursor = clampi(_panel_cursor, 0, ids.size() - 1)
		var row_y := 204.0
		var max_rows := mini(ids.size(), 8)
		for row_index in range(max_rows):
			var item_id := ids[row_index]
			if row_index == _panel_cursor:
				draw_rect(Rect2(216, row_y - 20, 848, 28), PANEL_ROW_SELECTED)
			var prefix := "▶ " if row_index == _panel_cursor else "   "
			var item_name := ""
			var food_val := 0
			var basket_cnt := 0
			var jar_cnt := 0
			if item_id == WILD_GOODS_ITEM_ID:
				item_name = "山货"
				food_val = _config.wild_goods_food
				basket_cnt = _world.basket_wild_goods
				jar_cnt = _world.rice_jar.wild_goods
			else:
				var crop: CropType = _config.crops[item_id]
				item_name = crop.display_name
				food_val = crop.food
				basket_cnt = _world.basket[item_id]
				jar_cnt = _world.rice_jar.crops[item_id]
			var line := "%s%s（每份顶%d口粮）    背篓: %d    ⇄    米缸: %d" % [
				prefix, item_name, food_val, basket_cnt, jar_cnt]
			draw_string(_font, Vector2(224, row_y), line,
				HORIZONTAL_ALIGNMENT_LEFT, 830, 16, Color.WHITE)
			row_y += 30.0

	var house_line := ""
	match _world.house_stage:
		1:
			house_line = "按 U：修院+大娃成婚（需 %d 文，当前 %d 文）" % [_config.house_stage2_cost, _world.money]
		2:
			house_line = "按 U：盖两层红砖楼+二娃成婚（需 %d 文，当前 %d 文）" % [_config.house_stage3_cost, _world.money]
		_:
			house_line = "两层红砖楼已建成（按 T 过夜）"
	draw_string(_font, Vector2(220, 468), house_line,
		HORIZONTAL_ALIGNMENT_LEFT, 840, 15, Color(0.95, 0.90, 0.65))

	var footer := "W/S选菜  D拨1进缸  E成组拨(%d)进缸  F一键凑够今晚  A拨1回背篓  X成组拨回  U修房  Esc关闭" % _config.food_transfer_batch_size
	draw_string(_font, Vector2(220, 514), footer,
		HORIZONTAL_ALIGNMENT_LEFT, 840, 14, CONTROLS_TEXT)


func _draw_market_panel() -> void:
	var panel_rect := Rect2(200, 100, 880, 440)
	draw_rect(panel_rect, PANEL_BACKDROP)
	draw_rect(panel_rect, Color(0.92, 0.62, 0.35), false, 3.0)

	var title := "大平镇菜市场 · 挑选卖菜"
	if _world.is_market_day:
		title += "【今日赶集 %sx！】" % _config.hot_multiplier
	draw_string(_font, Vector2(220, 138), title,
		HORIZONTAL_ALIGNMENT_LEFT, 840, 22, Color(1.0, 0.92, 0.55))

	draw_string(_font, Vector2(220, 168),
		"只卖背篓里的菜；家中米缸存粮（%d 份口粮）留着吃晚饭，不会被卖掉。" % _world.rice_jar_food_value(),
		HORIZONTAL_ALIGNMENT_LEFT, 840, 15, JAR_OK_TEXT)

	var ids := _market_item_ids()
	if ids.is_empty():
		draw_string(_font, Vector2(220, 230),
			"背篓里空空的。先回家收菜、上堆山采货，或回自家院里从米缸拨点出来。",
			HORIZONTAL_ALIGNMENT_LEFT, 840, 16, Color(0.85, 0.85, 0.80))
	else:
		_sync_market_sell_count()
		var row_y := 206.0
		var max_rows := mini(ids.size(), 8)
		for row_index in range(max_rows):
			var item_id := ids[row_index]
			var selected := row_index == _panel_cursor
			if selected:
				draw_rect(Rect2(216, row_y - 20, 848, 28), PANEL_ROW_SELECTED)
			var prefix := "▶ " if selected else "   "
			var item_name := ""
			var available := 0
			var unit_price := 0
			var hot_tag := ""
			if item_id == WILD_GOODS_ITEM_ID:
				item_name = "山货"
				available = _world.basket_wild_goods
				unit_price = _world.get_wild_goods_price()
				hot_tag = "【赶集】" if _world.is_market_day else ""
			else:
				item_name = _config.crops[item_id].display_name
				available = _world.basket[item_id]
				unit_price = _world.get_crop_price(item_id)
				if _world.is_market_day and _world.hot_crop_indices.has(item_id):
					hot_tag = "【热销】"
			var qty := _market_sell_count if selected else 1
			var line := "%s%s%s   背篓:%d   单价:%d文   拟卖:%d份（+%d文）" % [
				prefix, item_name, hot_tag, available, unit_price, qty, qty * unit_price]
			draw_string(_font, Vector2(224, row_y), line,
				HORIZONTAL_ALIGNMENT_LEFT, 830, 16, Color.WHITE)
			row_y += 30.0

	draw_string(_font, Vector2(220, 474), "当前存钱：%d 文" % _world.money,
		HORIZONTAL_ALIGNMENT_LEFT, 840, 16, Color(1.0, 0.94, 0.65))
	draw_string(_font, Vector2(220, 514),
		"W/S选作物   A/D调份数   E/空格卖出所选份数   F卖出该作物全部   Esc/Q离开",
		HORIZONTAL_ALIGNMENT_LEFT, 840, 14, CONTROLS_TEXT)


func _draw_game_over_panel() -> void:
	draw_rect(Rect2(250, 170, 780, 320), Color(0.14, 0.04, 0.04, 0.94))
	draw_rect(Rect2(250, 170, 780, 320), Color(0.95, 0.30, 0.25), false, 3.0)
	draw_string(_font, Vector2(250, 215), "一家挨饿散伙 · 本局结束",
		HORIZONTAL_ALIGNMENT_CENTER, 780, 26, Color(1.0, 0.45, 0.40))
	draw_string(_font, Vector2(250, 250), "米缸见底，安居降到了 0，这一家人没能熬过去。",
		HORIZONTAL_ALIGNMENT_CENTER, 780, 17, Color(0.98, 0.85, 0.80))
	var line_y := 292
	var start_index := maxi(0, _world.milestones.size() - 4)
	for index in range(start_index, _world.milestones.size()):
		draw_string(_font, Vector2(290, line_y), "• " + _world.milestones[index],
			HORIZONTAL_ALIGNMENT_LEFT, 700, 16, Color.WHITE)
		line_y += 32
	draw_string(_font, Vector2(250, 460), "按 R 重开新局",
		HORIZONTAL_ALIGNMENT_CENTER, 780, 18, Color(1.0, 0.92, 0.60))


func _draw_ending_panel() -> void:
	draw_rect(Rect2(250, 170, 780, 320), Color(0.08, 0.06, 0.04, 0.88))
	draw_rect(Rect2(250, 170, 780, 320), Color.GOLD, false, 3.0)
	draw_string(_font, Vector2(250, 215), "安居乐业 · 堆山村人生账本",
		HORIZONTAL_ALIGNMENT_CENTER, 780, 26, Color.GOLD)
	var line_y := 260
	for milestone in _world.milestones:
		draw_string(_font, Vector2(290, line_y), "• " + milestone,
			HORIZONTAL_ALIGNMENT_LEFT, 700, 17, Color.WHITE)
		line_y += 34
	draw_string(_font, Vector2(250, 460), "按 R 可重开体验不同致富路线，或继续留在堆山村种地",
		HORIZONTAL_ALIGNMENT_CENTER, 780, 16, Color(0.85, 0.95, 0.80))
