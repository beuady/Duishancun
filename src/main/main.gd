## 堆山村 — playable slice on the pixel maps.
##
## Owns input and the HUD. Walking lives on the map's CharacterBody2D.
## Map swaps go through MapRouter and do not reset the FarmWorld held here.
## All rules and balance numbers live outside this script — in [FarmWorld],
## [Basket], [RiceJar], [MarketStall], [DayBudget] and `data/config.json`.
extends Node2D

const MapRouterScript := preload("res://src/world/map_router.gd")

enum PanelMode { NONE, YARD, MARKET, TRANSITIONING, GAME_OVER, ENDING }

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
const SOIL_FERTILITY_3 := Color(0.42, 0.28, 0.17)
const SOIL_FERTILITY_2 := Color(0.54, 0.40, 0.27)
const SOIL_FERTILITY_1 := Color(0.66, 0.56, 0.43)
const SOIL_EDGE := Color(0.24, 0.17, 0.10)
const DRY_SOIL_DOT := Color("#8a7358")
const FALLOW_GRASS := Color("#6aa84a")
const SOIL_RIDGE_DARKEN := 0.12
const SOIL_FAINT_RIDGE_DARKEN := 0.06
const SOIL_CRACK_DARKEN := 0.20
const HARVEST_SOIL_DARKEN := 0.18
const STUBBLE_DARKEN := 0.15
const FADED_STUBBLE_DARKEN := 0.35
const FERTILITY_TEXT := Color(1.0, 0.96, 0.85)
const FERTILITY_LOW_TEXT := Color(1.0, 0.72, 0.42)
const EMPTY_PLOT_TEXT := Color(0.82, 0.76, 0.66)
const PLAYER_BODY := Color(0.16, 0.30, 0.66)
const PLAYER_HEAD := Color(0.95, 0.80, 0.65)
const WATER_DOT := Color(0.35, 0.70, 1.0)
const CROP_OUTLINE := Color(0.122, 0.094, 0.071)
const RIPE_MARK := Color(1.0, 0.910, 0.353)
const JAR_WARN_BAR := Color(0.45, 0.10, 0.08, 0.85)
const JAR_WARN_STRIPE := Color(1.0, 0.38, 0.25, 1.0)
const JAR_WARN_EDGE := Color(0.95, 0.42, 0.30, 0.9)
const JAR_WARN_BADGE := Color(0.910, 0.282, 0.188)
const JAR_WARN_TEXT := Color(1.0, 0.93, 0.82)
const HINT_TEXT := Color(0.60, 1.0, 0.65)
const REPORT_TEXT := Color(0.95, 0.92, 0.72)
const CONTROLS_TEXT := Color(0.88, 0.88, 0.84)
const JAR_OK_TEXT := Color(0.70, 0.96, 0.70)
const JAR_SHORT_TEXT := Color(1.0, 0.62, 0.45)
## Wilted basket and jar rows. A dull yellow-brown so （蔫） is visible by color too.
const WILTED_TEXT := Color(0.72, 0.55, 0.28)
const PANEL_MAX_ROWS := 8

var _config: GameConfig
var _world: FarmWorld
var _font: SystemFont
var _router
var _canvas: CanvasItem
var _selected_crop := 0
var _message := ""
var _message_left := 0.0

var _active_panel := PanelMode.NONE
var _panel_cursor := 0
var _market_sell_count := 1
var _show_opening_hints := false
## Reset reloads the farm through MapRouter; keep the opening yellow line.
var _keep_message_on_transition := false


func _ready() -> void:
	_config = GameConfig.load_default()
	_world = FarmWorld.new(_config)
	_font = SystemFont.new()
	_font.font_names = PackedStringArray(FONT_NAMES)
	var window := get_window()
	window.mode = Window.MODE_WINDOWED
	window.size = Vector2i(_config.viewport_size)
	window.content_scale_size = Vector2i(_config.viewport_size)
	window.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	_build_view()
	_reset()
	if OS.get_cmdline_user_args().has("--map-probe"):
		var probe := Node.new()
		probe.set_script(load("res://src/main/map_probe.gd"))
		add_child(probe)


func _build_view() -> void:
	var slot := Node2D.new()
	slot.name = "MapSlot"
	add_child(slot)
	_router = MapRouterScript.new()
	_router.name = "MapRouter"
	add_child(_router)
	_router.boot(self, slot)
	var layer := CanvasLayer.new()
	layer.name = "HudLayer"
	layer.layer = 20
	add_child(layer)
	var overlay := Node2D.new()
	overlay.name = "ScreenOverlay"
	overlay.set_script(load("res://src/main/screen_overlay.gd"))
	layer.add_child(overlay)


func _reset() -> void:
	_world.reset()
	_selected_crop = _default_crop_index()
	_active_panel = PanelMode.NONE
	_panel_cursor = 0
	_market_sell_count = 1
	_show_opening_hints = true
	_keep_message_on_transition = true
	_show_message("WASD移动 | E互动(院内拨米缸/集市挑菜) | [ ]选种 | T回家过夜 | R重开")
	if _router != null:
		_router.force_farm()


func dismiss_opening_hints() -> void:
	_show_opening_hints = false


## New game and R both start on 白菜, which does not wilt. Days, seed price,
## sell price and food in the selection line are this crop's config values.
func _default_crop_index() -> int:
	assert(_config.crop_index_by_id.has("baicai"), "GameConfig: crops is missing baicai")
	var index := int(_config.crop_index_by_id["baicai"])
	var crop: CropType = _config.crops[index]
	assert(crop.id == "baicai" and not crop.wilts, "default seed must be fresh 白菜")
	return index


func _process(delta: float) -> void:
	if _message_left > 0.0:
		_message_left -= delta


func can_walk() -> bool:
	return _active_panel == PanelMode.NONE


func walk_speed() -> float:
	return _config.player_speed


func house_stage() -> int:
	return _world.house_stage


func begin_transition() -> void:
	if _active_panel == PanelMode.GAME_OVER or _active_panel == PanelMode.ENDING:
		return
	_active_panel = PanelMode.TRANSITIONING
	if not _keep_message_on_transition:
		_clear_yellow_message()


func end_transition() -> void:
	if _active_panel == PanelMode.TRANSITIONING:
		_active_panel = PanelMode.NONE
	if not _keep_message_on_transition:
		_clear_yellow_message()
	_keep_message_on_transition = false
	_sync_outcome_mode()
	if _router.current_scene_path() == MapRouterScript.SCENE_FARM:
		_router._apply_house_look(_router.current_map())


func bind_plot_centers(centers: Array[Vector2]) -> void:
	_world.bind_plot_centers(centers)


func _player_position() -> Vector2:
	if _router == null:
		return Vector2.ZERO
	return _router.player_position()


func _zone_at(position: Vector2) -> String:
	if _router == null:
		return ""
	var zone: String = _router.zone_at(position)
	if zone != "":
		return zone
	if _world.nearest_plot_index(position) >= 0:
		return "plot"
	return ""


func _sync_outcome_mode() -> void:
	if _world.is_game_over:
		_active_panel = PanelMode.GAME_OVER
	elif _world.ending_shown:
		_active_panel = PanelMode.ENDING


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if _active_panel == PanelMode.NONE:
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				_cycle_crop(-1)
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_cycle_crop(1)
		elif _active_panel == PanelMode.YARD or _active_panel == PanelMode.MARKET:
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				_move_panel_cursor(-1)
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_move_panel_cursor(1)
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R:
			_reset()
			return
		if _active_panel == PanelMode.GAME_OVER or _active_panel == PanelMode.ENDING or _active_panel == PanelMode.TRANSITIONING:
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
				dismiss_opening_hints()
				_show_message(_world.try_end_day(_zone_at(_player_position()) == "house"))
				_sync_outcome_mode()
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
	dismiss_opening_hints()
	var position := _player_position()
	var zone := _zone_at(position)
	if zone == "house":
		_active_panel = PanelMode.YARD
		_panel_cursor = _yard_open_cursor()
		return
	if zone == "market":
		_active_panel = PanelMode.MARKET
		_panel_cursor = 0
		_market_sell_count = 1
		_sync_market_sell_count()
		return
	_show_message(_world.interact(zone, position, _selected_crop))
	_sync_outcome_mode()


# --- Yard panel (rice jar <-> basket, processing & house upgrade) ----------

func _stock_row(crop_index: int, wilted: bool) -> Dictionary:
	return {
		"kind": "wild" if crop_index == WILD_GOODS_ITEM_ID else "crop",
		"crop_index": crop_index,
		"wilted": wilted,
		"unit_price": 0,
	}


func _processed_row(crop_index: int, unit_price: int) -> Dictionary:
	return {
		"kind": "processed",
		"crop_index": crop_index,
		"wilted": false,
		"unit_price": unit_price,
	}


func _yard_rows() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for crop_index in range(_config.crops.size()):
		if _world.basket.fresh_count(crop_index) > 0 or _world.rice_jar.crops[crop_index] > 0:
			rows.append(_stock_row(crop_index, false))
		if _world.basket.wilted_count(crop_index) > 0 or _world.rice_jar.wilted_crops[crop_index] > 0:
			rows.append(_stock_row(crop_index, true))
	if _world.basket.wild_goods > 0 or _world.rice_jar.wild_goods > 0:
		rows.append(_stock_row(WILD_GOODS_ITEM_ID, false))
	var seen_processed: Dictionary = {}
	var processed_rows: Array[Dictionary] = []
	for batch in _world.basket.processed_batches():
		var key := "%d:%d" % [batch.crop_index, batch.unit_price]
		if not seen_processed.has(key):
			seen_processed[key] = true
			processed_rows.append(_processed_row(batch.crop_index, batch.unit_price))
	for batch in _world.rice_jar.processed:
		if batch.count <= 0:
			continue
		var key := "%d:%d" % [batch.crop_index, batch.unit_price]
		if not seen_processed.has(key):
			seen_processed[key] = true
			processed_rows.append(_processed_row(batch.crop_index, batch.unit_price))
	processed_rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a["crop_index"]) != int(b["crop_index"]):
			return int(a["crop_index"]) < int(b["crop_index"])
		return int(a["unit_price"]) > int(b["unit_price"])
	)
	for prow in processed_rows:
		rows.append(prow)
	return rows


func _yard_row_basket_count(row: Dictionary) -> int:
	var kind: String = row["kind"]
	var crop_index := int(row["crop_index"])
	if kind == "wild":
		return _world.basket.wild_goods
	if kind == "processed":
		return _world.basket.processed_count(crop_index, int(row["unit_price"]))
	if row["wilted"]:
		return _world.basket.wilted_count(crop_index)
	return _world.basket.fresh_count(crop_index)


## First yard row whose basket count is > 0. Empty basket falls back to row 0.
func _yard_open_cursor() -> int:
	var rows := _yard_rows()
	if rows.is_empty():
		return 0
	for index in range(rows.size()):
		if _yard_row_basket_count(rows[index]) > 0:
			return index
	return 0


func _handle_yard_input(keycode: Key) -> void:
	var rows := _yard_rows()
	if rows.size() > 0:
		_panel_cursor = clampi(_panel_cursor, 0, rows.size() - 1)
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
			if rows.size() > 0:
				_transfer_yard_item(rows[_panel_cursor], true, 1)
		KEY_E, KEY_SPACE:
			if rows.size() > 0:
				_transfer_yard_item(rows[_panel_cursor], true, _config.food_transfer_batch_size)
		KEY_A, KEY_LEFT:
			if rows.size() > 0:
				_transfer_yard_item(rows[_panel_cursor], false, 1)
		KEY_X, KEY_BACKSPACE:
			if rows.size() > 0:
				_transfer_yard_item(rows[_panel_cursor], false, _config.food_transfer_batch_size)
		KEY_F:
			_show_message(_world.fill_jar_for_dinner())
		KEY_U:
			_show_message(_world.upgrade_house())
			if _router.current_map() != null:
				_router._apply_house_look(_router.current_map())
		KEY_P:
			if rows.is_empty():
				_show_message("背篓里没有可加工的作物。")
			else:
				var row: Dictionary = rows[_panel_cursor]
				var kind: String = row["kind"]
				if kind == "wild":
					_show_message("山货不能加工，只有背篓里的作物可以腌制。")
				elif kind == "processed":
					_show_message("腌菜已经是加工品，不能再次加工。")
				else:
					_show_message(_world.process_crop(int(row["crop_index"]), bool(row["wilted"])))
		KEY_T:
			_active_panel = PanelMode.NONE
			_show_message(_world.try_end_day(_zone_at(_player_position()) == "house"))
			_sync_outcome_mode()


func _transfer_yard_item(row: Dictionary, to_jar: bool, count: int) -> void:
	var kind: String = row["kind"]
	var crop_index := int(row["crop_index"])
	var wilted: bool = row["wilted"]
	if kind == "wild":
		if to_jar:
			_show_message(_world.transfer_wild_to_jar(count))
		else:
			_show_message(_world.transfer_wild_to_basket(count))
	elif kind == "processed":
		var unit_price := int(row["unit_price"])
		if to_jar:
			_show_message(_world.transfer_processed_to_jar(crop_index, unit_price, count))
		else:
			_show_message(_world.transfer_processed_to_basket(crop_index, unit_price, count))
	elif to_jar:
		_show_message(_world.transfer_crop_to_jar(crop_index, count, wilted))
	else:
		_show_message(_world.transfer_crop_to_basket(crop_index, count, wilted))


# --- Market stall panel (per-crop selling from basket only) ----------------

func _market_rows() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for crop_index in range(_config.crops.size()):
		if _world.basket.fresh_count(crop_index) > 0:
			rows.append(_stock_row(crop_index, false))
		if _world.basket.wilted_count(crop_index) > 0:
			rows.append(_stock_row(crop_index, true))
	if _world.basket.wild_goods > 0:
		rows.append(_stock_row(WILD_GOODS_ITEM_ID, false))
	for batch in _world.basket.processed_batches():
		rows.append(_processed_row(batch.crop_index, batch.unit_price))
	return rows


func _market_available_for(row: Dictionary) -> int:
	var kind: String = row["kind"]
	var crop_index := int(row["crop_index"])
	if kind == "wild":
		return _world.basket.wild_goods
	if kind == "processed":
		return _world.basket.processed_count(crop_index, int(row["unit_price"]))
	if row["wilted"]:
		return _world.basket.wilted_count(crop_index)
	return _world.basket.fresh_count(crop_index)


func _sync_market_sell_count() -> void:
	var rows := _market_rows()
	if rows.is_empty():
		_panel_cursor = 0
		_market_sell_count = 0
		return
	_panel_cursor = clampi(_panel_cursor, 0, rows.size() - 1)
	var available := _market_available_for(rows[_panel_cursor])
	_market_sell_count = clampi(maxi(1, _market_sell_count), 1, available)


func _handle_market_input(keycode: Key) -> void:
	var rows := _market_rows()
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
			if rows.size() > 0:
				_market_sell_count = maxi(1, _market_sell_count - 1)
		KEY_D, KEY_RIGHT:
			if rows.size() > 0:
				var available := _market_available_for(rows[_panel_cursor])
				_market_sell_count = mini(available, _market_sell_count + 1)
		KEY_E, KEY_SPACE, KEY_ENTER:
			if rows.size() > 0:
				var row: Dictionary = rows[_panel_cursor]
				var kind: String = row["kind"]
				var crop_index := int(row["crop_index"])
				if kind == "wild":
					_show_message(_world.sell_wild_goods(_market_sell_count))
				elif kind == "processed":
					_show_message(_world.sell_processed(crop_index, int(row["unit_price"]), _market_sell_count))
				else:
					_show_message(_world.sell_crop(crop_index, _market_sell_count, row["wilted"]))
				_sync_market_sell_count()
		KEY_F:
			if rows.size() > 0:
				var row: Dictionary = rows[_panel_cursor]
				var kind: String = row["kind"]
				var crop_index := int(row["crop_index"])
				if kind == "wild":
					_show_message(_world.sell_wild_goods_all())
				elif kind == "processed":
					_show_message(_world.sell_processed_all(crop_index, int(row["unit_price"])))
				else:
					_show_message(_world.sell_crop_all(crop_index, row["wilted"]))
				_sync_market_sell_count()


func _move_panel_cursor(step: int) -> void:
	var rows := _yard_rows() if _active_panel == PanelMode.YARD else _market_rows()
	if rows.is_empty():
		_panel_cursor = 0
		return
	_panel_cursor = (_panel_cursor + step + rows.size()) % rows.size()


func _panel_window(row_count: int) -> Vector2i:
	if row_count <= PANEL_MAX_ROWS:
		return Vector2i(0, row_count)
	var start := clampi(_panel_cursor - 3, 0, row_count - PANEL_MAX_ROWS)
	return Vector2i(start, start + PANEL_MAX_ROWS)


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


func _clear_yellow_message() -> void:
	_message = ""
	_message_left = 0.0


# --- Drawing ---------------------------------------------------------------

func draw_overlay(canvas: CanvasItem) -> void:
	_canvas = canvas
	if _world.is_rainy:
		_draw_rain()
	_draw_hud()
	if _active_panel == PanelMode.YARD:
		_draw_yard_panel()
	elif _active_panel == PanelMode.MARKET:
		_draw_market_panel()
	if _active_panel == PanelMode.GAME_OVER:
		_draw_game_over_panel()
	elif _active_panel == PanelMode.ENDING:
		_draw_ending_panel()


func draw_plots(canvas: CanvasItem) -> void:
	if _world.plot_centers.size() != _world.plot_count():
		return
	var saved := _canvas
	_canvas = canvas
	var near := _world.nearest_plot_index(_player_position())
	for index in range(_world.plot_count()):
		_draw_plot(index)
		if index == near:
			_canvas.draw_rect(_world.plot_rect(index).grow(1.0), Color.YELLOW, false, 1.0)
	var stage_label := Homestead.stage_name(_world.house_stage)
	var stage_color := Color(1.0, 0.95, 0.80)
	match _world.house_stage:
		Homestead.STAGE_YARD:
			stage_color = Color(0.85, 1.0, 0.78)
		Homestead.STAGE_BRICK:
			stage_color = Color(1.0, 0.82, 0.55)
	_canvas.draw_string(_font, Vector2(52, 28), stage_label, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, stage_color)
	_canvas = saved


func _draw_plot(index: int) -> void:
	var rect := _world.plot_rect(index)
	var plot := _world.plots[index]
	var soil_color := _soil_color_for(plot.fertility)
	if plot.watered:
		soil_color = soil_color.darkened(0.22)
	_canvas.draw_rect(rect, soil_color)
	_draw_plot_soil_texture(rect, plot, soil_color)
	# Planted plots always draw the crop stage first. `harvested_today` can
	# still be true after a same-day replant; empty-plot stubble must not win.
	if plot.crop_index >= 0:
		var crop: CropType = _config.crops[plot.crop_index]
		var ripe := plot.days >= crop.days
		_draw_plot_crop(rect, crop, plot, soil_color)
		if plot.rested:
			_draw_planted_fallow_tuft(rect)
		if plot.watered and not ripe:
			_canvas.draw_circle(rect.position + Vector2(2, 2), 1.5, WATER_DOT)
	else:
		_draw_empty_plot_days(rect, plot)
	var fert_label := "1休" if plot.fertility <= 1 else str(plot.fertility)
	var fert_color := FERTILITY_LOW_TEXT if plot.fertility <= 1 else FERTILITY_TEXT
	_canvas.draw_string(_font, rect.position + Vector2(1, rect.size.y - 2), fert_label,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 6, fert_color)
	_canvas.draw_rect(rect, SOIL_EDGE, false, 1.0)
	# Soil edge covers the outer pixel of the 14×14 bed. Ripe marks are drawn
	# after it so both 2×2 corners, including `(13, 0)`–`(13, 1)`, stay visible.
	if plot.crop_index >= 0:
		var crop: CropType = _config.crops[plot.crop_index]
		if plot.days >= crop.days:
			_draw_ripe_marks(rect)


func _soil_color_for(fertility: int) -> Color:
	if fertility == 2:
		return SOIL_FERTILITY_2
	if fertility <= 1:
		return SOIL_FERTILITY_1
	return SOIL_FERTILITY_3


## Opening empty plots keep three shallow ridges. Harvested-today plots skip
## them; unrested and fallow empty plots may keep a fainter set.
func _is_opening_empty(plot: FarmWorld.Plot) -> bool:
	return (
		plot.crop_index < 0
		and plot.last_crop < 0
		and not plot.harvested_today
		and not plot.rested
	)


func _is_just_harvested(plot: FarmWorld.Plot) -> bool:
	return plot.crop_index < 0 and plot.harvested_today


func _is_unrested_empty(plot: FarmWorld.Plot) -> bool:
	return (
		plot.crop_index < 0
		and not plot.harvested_today
		and not plot.rested
		and plot.last_crop >= 0
	)


func _is_fallow_empty(plot: FarmWorld.Plot) -> bool:
	return plot.crop_index < 0 and plot.rested and not plot.harvested_today


func _draw_plot_soil_texture(rect: Rect2, plot: FarmWorld.Plot, soil_color: Color) -> void:
	if _is_just_harvested(plot):
		_draw_harvest_turned_soil(rect, soil_color)
	elif _is_opening_empty(plot):
		_draw_empty_ridges(rect, soil_color, SOIL_RIDGE_DARKEN)
	elif _is_unrested_empty(plot) or _is_fallow_empty(plot):
		_draw_empty_ridges(rect, soil_color, SOIL_FAINT_RIDGE_DARKEN)
	# Cracks sit above turned soil so tired harvest plots still read as tired.
	# Darken from the turned patch when present; otherwise 18% turned soil and
	# 20% cracks land on nearly the same shade.
	var crack_base := soil_color
	if _is_just_harvested(plot):
		crack_base = soil_color.darkened(HARVEST_SOIL_DARKEN)
	if plot.fertility == 2:
		_draw_fertility_cracks(rect, crack_base, false)
	elif plot.fertility <= 1:
		_draw_fertility_cracks(rect, crack_base, true)


func _draw_empty_ridges(rect: Rect2, soil_color: Color, darken: float) -> void:
	var ridge := soil_color.darkened(darken)
	for y in [3, 6, 9]:
		for x in range(2, 12):
			_plot_pixel(rect, x, y, ridge)


## Disturbed harvest soil stays in x ∈ [3, 10], y ∈ [4, 9], clear of the
## fertility label at `(0, 10)`–`(3, 13)`.
func _draw_harvest_turned_soil(rect: Rect2, soil_color: Color) -> void:
	var turned := soil_color.darkened(HARVEST_SOIL_DARKEN)
	for y in range(4, 10):
		for x in range(3, 11):
			_plot_pixel(rect, x, y, turned)


## Cracks sit in the lower-middle right, clear of the fertility label
## `(0, 10)`–`(3, 13)` and the watered dot at the top-left.
func _draw_fertility_cracks(rect: Rect2, soil_color: Color, heavy: bool) -> void:
	var crack := soil_color.darkened(SOIL_CRACK_DARKEN)
	var cells: Array[Vector2i] = []
	if heavy:
		cells = [
			Vector2i(6, 5), Vector2i(7, 6), Vector2i(8, 7), Vector2i(9, 8), Vector2i(10, 9),
			Vector2i(8, 4), Vector2i(9, 5), Vector2i(10, 6), Vector2i(11, 7),
			Vector2i(7, 8), Vector2i(8, 9), Vector2i(9, 10), Vector2i(10, 11),
			Vector2i(11, 4), Vector2i(12, 5), Vector2i(12, 6), Vector2i(11, 8), Vector2i(12, 9),
		]
	else:
		cells = [
			Vector2i(7, 6), Vector2i(8, 7), Vector2i(9, 8),
			Vector2i(9, 5), Vector2i(10, 6), Vector2i(11, 7), Vector2i(12, 8),
		]
	_stamp_pixels(rect, cells, crack)
	if heavy:
		var dots: Array[Vector2i] = [Vector2i(6, 7), Vector2i(11, 10), Vector2i(8, 11)]
		_stamp_pixels(rect, dots, DRY_SOIL_DOT)


## Empty-plot day marks: today's stubble, next-morning faded stubble, or
## fallow grass. Never called for a planted plot.
func _draw_empty_plot_days(rect: Rect2, plot: FarmWorld.Plot) -> void:
	if _is_just_harvested(plot):
		_draw_harvest_stubble(rect, plot)
	elif _is_fallow_empty(plot):
		_draw_fallow_tufts(rect)
	elif _is_unrested_empty(plot):
		_draw_faded_stubble(rect, plot)


func _last_crop_color(plot: FarmWorld.Plot) -> Color:
	if plot.last_crop < 0 or plot.last_crop >= _config.crops.size():
		return SOIL_EDGE
	var crop: CropType = _config.crops[plot.last_crop]
	return crop.color


func _needs_light_stubble_outline(plot: FarmWorld.Plot) -> bool:
	if plot.fertility > 2 or plot.last_crop < 0 or plot.last_crop >= _config.crops.size():
		return false
	var crop_id: String = _config.crops[plot.last_crop].id
	return crop_id == "baicai" or crop_id == "luobo" or crop_id == "dasuan"


## Four 1×2 stubble stalks, darkened last-crop color, dark roots, two leaves.
## Light crops on fertility 2 / 1 soil get a 1 px outline so the cut remains
## readable. All marks stay at y ≤ 10.
func _draw_harvest_stubble(rect: Rect2, plot: FarmWorld.Plot) -> void:
	var stalk := _last_crop_color(plot).darkened(STUBBLE_DARKEN)
	var stalks: Array[Vector2i] = [
		Vector2i(4, 5), Vector2i(4, 6),
		Vector2i(6, 6), Vector2i(6, 7),
		Vector2i(8, 5), Vector2i(8, 6),
		Vector2i(10, 6), Vector2i(10, 7),
	]
	var roots: Array[Vector2i] = [
		Vector2i(4, 7), Vector2i(6, 8), Vector2i(8, 7), Vector2i(10, 8),
	]
	var leaves: Array[Vector2i] = [Vector2i(5, 5), Vector2i(9, 5)]
	var marks: Array[Vector2i] = []
	marks.append_array(stalks)
	marks.append_array(leaves)
	if _needs_light_stubble_outline(plot):
		_outline_pixels(rect, marks)
	_stamp_pixels(rect, stalks, stalk)
	_stamp_pixels(rect, leaves, stalk)
	_stamp_pixels(rect, roots, SOIL_EDGE)


## Three 1 px faded stalks from the previous harvest. No turned soil, no grass.
func _draw_faded_stubble(rect: Rect2, plot: FarmWorld.Plot) -> void:
	var faded := _last_crop_color(plot).darkened(FADED_STUBBLE_DARKEN)
	var stalks: Array[Vector2i] = [Vector2i(5, 4), Vector2i(7, 5), Vector2i(9, 7)]
	if _needs_light_stubble_outline(plot):
		_outline_pixels(rect, stalks)
	_stamp_pixels(rect, stalks, faded)


## Three 2×2 grass tufts on the inner soil edge: top-center, left-center,
## right-center. Fertility 3 empty nights keep the same three tufts.
func _draw_fallow_tufts(rect: Rect2) -> void:
	var tufts: Array[Vector2i] = [
		Vector2i(6, 1), Vector2i(7, 1), Vector2i(6, 2), Vector2i(7, 2),
		Vector2i(1, 5), Vector2i(2, 5), Vector2i(1, 6), Vector2i(2, 6),
		Vector2i(11, 5), Vector2i(12, 5), Vector2i(11, 6), Vector2i(12, 6),
	]
	var roots: Array[Vector2i] = [
		Vector2i(6, 3), Vector2i(7, 3),
		Vector2i(1, 7), Vector2i(2, 7),
		Vector2i(11, 7), Vector2i(12, 7),
	]
	_stamp_pixels(rect, tufts, FALLOW_GRASS)
	_stamp_pixels(rect, roots, SOIL_EDGE)


## Pixel crop on a planted plot. Empty plots never call this.
## Stages: days == 0 sprout, 0 < days < crop.days leaves, days >= crop.days ripe.
## A rested plot keeps one 2×2 grass tuft at `(10, 2)`–`(11, 3)`; growing and
## ripe plants leave that square, and its outline, uncovered.
func _draw_plot_crop(rect: Rect2, crop: CropType, plot: FarmWorld.Plot, soil_color: Color) -> void:
	var keep_tuft := plot.rested
	if plot.days <= 0:
		_draw_crop_sprout(rect, crop.color, soil_color)
	elif plot.days < crop.days:
		_draw_crop_growing(rect, crop.color, keep_tuft)
	else:
		_draw_crop_ripe(rect, crop.color, keep_tuft)


## After fallow, one tuft stays on the inner top-right until harvest.
## `(10, 2)`–`(11, 3)` leaves `y = 1` empty under the right ripe mark.
func _draw_planted_fallow_tuft(rect: Rect2) -> void:
	var tuft: Array[Vector2i] = [
		Vector2i(10, 2), Vector2i(11, 2), Vector2i(10, 3), Vector2i(11, 3),
	]
	var roots: Array[Vector2i] = [Vector2i(10, 4), Vector2i(11, 4)]
	_stamp_pixels(rect, tuft, FALLOW_GRASS)
	_stamp_pixels(rect, roots, SOIL_EDGE)


## Ripe marks sit on the top corners: `(0, 0)`–`(1, 1)` and `(12, 0)`–`(13, 1)`.
## Drawn after the soil edge so the outer corner pixels stay visible.
func _draw_ripe_marks(rect: Rect2) -> void:
	var marks: Array[Vector2i] = [
		Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1),
		Vector2i(12, 0), Vector2i(13, 0), Vector2i(12, 1), Vector2i(13, 1),
	]
	_stamp_pixels(rect, marks, RIPE_MARK)


func _planted_fallow_cells() -> Array[Vector2i]:
	return [
		Vector2i(10, 2), Vector2i(11, 2), Vector2i(10, 3), Vector2i(11, 3),
	]


func _without_cells(cells: Array[Vector2i], blocked: Array[Vector2i]) -> Array[Vector2i]:
	if blocked.is_empty():
		return cells
	var skip: Dictionary = {}
	for cell in blocked:
		skip[cell] = true
	var kept: Array[Vector2i] = []
	for cell in cells:
		if not skip.has(cell):
			kept.append(cell)
	return kept


func _plot_pixel(rect: Rect2, x: int, y: int, color: Color) -> void:
	_canvas.draw_rect(Rect2(rect.position + Vector2(x, y), Vector2.ONE), color)


func _stamp_pixels(rect: Rect2, cells: Array[Vector2i], color: Color) -> void:
	for cell in cells:
		_plot_pixel(rect, cell.x, cell.y, color)


func _outline_pixels(rect: Rect2, cells: Array[Vector2i], blocked: Array[Vector2i] = []) -> void:
	var filled: Dictionary = {}
	for cell in cells:
		filled[cell] = true
	var skip: Dictionary = {}
	for cell in blocked:
		skip[cell] = true
	var seen: Dictionary = {}
	for cell in cells:
		for offset in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
			var edge: Vector2i = cell + offset
			if filled.has(edge) or seen.has(edge) or skip.has(edge):
				continue
			seen[edge] = true
			_plot_pixel(rect, edge.x, edge.y, CROP_OUTLINE)


func _draw_crop_sprout(rect: Rect2, crop_color: Color, soil_color: Color) -> void:
	var ridge := soil_color.darkened(0.15)
	var sprout := crop_color.lightened(0.10)
	var ridges: Array[Vector2i] = [
		Vector2i(4, 8), Vector2i(5, 8), Vector2i(8, 8), Vector2i(9, 8),
		Vector2i(5, 9), Vector2i(6, 9), Vector2i(7, 9), Vector2i(8, 9),
	]
	var buds: Array[Vector2i] = [
		Vector2i(4, 5), Vector2i(5, 5), Vector2i(8, 5), Vector2i(9, 5),
		Vector2i(4, 6), Vector2i(5, 6), Vector2i(6, 6), Vector2i(7, 6), Vector2i(8, 6), Vector2i(9, 6),
		Vector2i(5, 7), Vector2i(6, 7), Vector2i(7, 7), Vector2i(8, 7),
	]
	var shadow: Array[Vector2i] = [
		Vector2i(5, 10), Vector2i(6, 10), Vector2i(7, 10), Vector2i(8, 10),
	]
	_stamp_pixels(rect, ridges, ridge)
	_outline_pixels(rect, buds)
	_stamp_pixels(rect, buds, sprout)
	_stamp_pixels(rect, shadow, soil_color.darkened(0.35))


func _draw_crop_growing(rect: Rect2, crop_color: Color, keep_tuft: bool = false) -> void:
	var leaf := crop_color
	var shade := crop_color.darkened(0.28)
	var leaves: Array[Vector2i] = [
		Vector2i(5, 2), Vector2i(6, 2), Vector2i(8, 2),
		Vector2i(4, 3), Vector2i(5, 3), Vector2i(6, 3), Vector2i(7, 3), Vector2i(8, 3), Vector2i(9, 3),
		Vector2i(3, 4), Vector2i(4, 4), Vector2i(5, 4), Vector2i(6, 4), Vector2i(7, 4), Vector2i(8, 4), Vector2i(9, 4), Vector2i(10, 4),
		Vector2i(3, 5), Vector2i(4, 5), Vector2i(5, 5), Vector2i(6, 5), Vector2i(7, 5), Vector2i(8, 5), Vector2i(9, 5), Vector2i(10, 5),
		Vector2i(4, 6), Vector2i(5, 6), Vector2i(6, 6), Vector2i(7, 6), Vector2i(8, 6), Vector2i(9, 6),
		Vector2i(4, 7), Vector2i(5, 7), Vector2i(6, 7), Vector2i(7, 7), Vector2i(8, 7),
		Vector2i(5, 8), Vector2i(6, 8), Vector2i(7, 8),
		Vector2i(6, 9),
	]
	var darks: Array[Vector2i] = [
		Vector2i(5, 6), Vector2i(6, 7), Vector2i(7, 6), Vector2i(6, 8),
	]
	var blocked: Array[Vector2i] = []
	if keep_tuft:
		blocked = _planted_fallow_cells()
	leaves = _without_cells(leaves, blocked)
	darks = _without_cells(darks, blocked)
	_outline_pixels(rect, leaves, blocked)
	_stamp_pixels(rect, leaves, leaf)
	_stamp_pixels(rect, darks, shade)


func _draw_crop_ripe(rect: Rect2, crop_color: Color, keep_tuft: bool = false) -> void:
	var fruit := crop_color
	var highlight := crop_color.lightened(0.35)
	var crown: Array[Vector2i] = [
		Vector2i(5, -1), Vector2i(6, -1), Vector2i(7, -1), Vector2i(8, -1),
		Vector2i(4, 0), Vector2i(5, 0), Vector2i(6, 0), Vector2i(7, 0), Vector2i(8, 0), Vector2i(9, 0),
		Vector2i(3, 1), Vector2i(4, 1), Vector2i(5, 1), Vector2i(6, 1), Vector2i(7, 1), Vector2i(8, 1), Vector2i(9, 1), Vector2i(10, 1),
		Vector2i(2, 2), Vector2i(3, 2), Vector2i(4, 2), Vector2i(5, 2), Vector2i(6, 2), Vector2i(7, 2), Vector2i(8, 2), Vector2i(9, 2), Vector2i(10, 2), Vector2i(11, 2),
		Vector2i(2, 3), Vector2i(3, 3), Vector2i(4, 3), Vector2i(5, 3), Vector2i(6, 3), Vector2i(7, 3), Vector2i(8, 3), Vector2i(9, 3), Vector2i(10, 3), Vector2i(11, 3),
		Vector2i(2, 4), Vector2i(3, 4), Vector2i(4, 4), Vector2i(5, 4), Vector2i(6, 4), Vector2i(7, 4), Vector2i(8, 4), Vector2i(9, 4), Vector2i(10, 4), Vector2i(11, 4),
		Vector2i(2, 5), Vector2i(3, 5), Vector2i(4, 5), Vector2i(5, 5), Vector2i(6, 5), Vector2i(7, 5), Vector2i(8, 5), Vector2i(9, 5), Vector2i(10, 5), Vector2i(11, 5),
		Vector2i(3, 6), Vector2i(4, 6), Vector2i(5, 6), Vector2i(6, 6), Vector2i(7, 6), Vector2i(8, 6), Vector2i(9, 6), Vector2i(10, 6),
		Vector2i(3, 7), Vector2i(4, 7), Vector2i(5, 7), Vector2i(6, 7), Vector2i(7, 7), Vector2i(8, 7), Vector2i(9, 7), Vector2i(10, 7),
		Vector2i(4, 8), Vector2i(5, 8), Vector2i(6, 8), Vector2i(7, 8), Vector2i(8, 8), Vector2i(9, 8),
		Vector2i(5, 9), Vector2i(6, 9), Vector2i(7, 9), Vector2i(8, 9),
	]
	var shine: Array[Vector2i] = [
		Vector2i(6, 3), Vector2i(7, 3), Vector2i(6, 4), Vector2i(7, 4),
	]
	var blocked: Array[Vector2i] = []
	if keep_tuft:
		blocked = _planted_fallow_cells()
	crown = _without_cells(crown, blocked)
	shine = _without_cells(shine, blocked)
	_outline_pixels(rect, crown, blocked)
	_stamp_pixels(rect, crown, fruit)
	_stamp_pixels(rect, shine, highlight)


func _draw_rain() -> void:
	for rain_x in range(20, int(_config.viewport_size.x), 55):
		for rain_y in range(60, int(_config.viewport_size.y) - 70, 65):
			_canvas.draw_line(Vector2(rain_x, rain_y), Vector2(rain_x - 6, rain_y + 16),
				Color(0.8, 0.9, 1.0, 0.55), 2.5)


func _format_basket_items() -> String:
	var parts := PackedStringArray()
	if _world.basket.wild_goods > 0:
		parts.append("山货×%d" % _world.basket.wild_goods)
	for crop_index in range(_config.crops.size()):
		var crop := _config.crops[crop_index]
		var fresh := _world.basket.fresh_count(crop_index)
		if fresh > 0:
			var soon := "（明蔫）" if crop.wilts else ""
			parts.append("%s×%d%s" % [crop.display_name, fresh, soon])
		var wilted := _world.basket.wilted_count(crop_index)
		if wilted > 0:
			parts.append("%s(蔫)×%d" % [crop.display_name, wilted])
	for batch in _world.basket.processed_batches():
		var crop := _config.crops[batch.crop_index]
		parts.append("%s(%d文)×%d" % [Preserves.display_name(crop), batch.unit_price, batch.count])
	return "、".join(parts) if parts.size() > 0 else "空"


func _format_jar_items() -> String:
	var parts := PackedStringArray()
	if _world.rice_jar.wild_goods > 0:
		parts.append("山货×%d" % _world.rice_jar.wild_goods)
	for crop_index in range(_config.crops.size()):
		var crop_name := _config.crops[crop_index].display_name
		if _world.rice_jar.crops[crop_index] > 0:
			parts.append("%s×%d" % [crop_name, _world.rice_jar.crops[crop_index]])
		if _world.rice_jar.wilted_crops[crop_index] > 0:
			parts.append("%s(蔫)×%d" % [crop_name, _world.rice_jar.wilted_crops[crop_index]])
	for batch in _world.rice_jar.processed:
		if batch.count <= 0:
			continue
		var crop := _config.crops[batch.crop_index]
		parts.append("%s(%d文)×%d" % [Preserves.display_name(crop), batch.unit_price, batch.count])
	return "、".join(parts) if parts.size() > 0 else "空"


func _draw_hud() -> void:
	var width := _config.viewport_size.x
	var height := _config.viewport_size.y

	_canvas.draw_rect(Rect2(0, 0, width, 54), HUD_BACKDROP)
	var weather := "雨天" if _world.is_rainy else "晴天"
	var market := "｜赶集日！" if _world.is_market_day else ""
	var crop: CropType = _config.crops[_selected_crop]
	var top := "第%d天(%s%s)  |  体力 %d/%d  |  家里%d口  |  存钱 %d文  |  安居 %d  |  选种:%s(%d文)" % [
		_world.day, weather, market, _world.budget.stamina(), _world.budget.maximum(),
		_world.family, _world.money, int(_world.welfare), crop.display_name, crop.seed_cost]
	_canvas.draw_string(_font, Vector2(14, 24), top, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)
	_canvas.draw_string(_font, Vector2(14, 46), _world.daily_report,
		HORIZONTAL_ALIGNMENT_LEFT, width - 28, 13, REPORT_TEXT)

	_canvas.draw_rect(Rect2(0, height - BOTTOM_HUD_HEIGHT, width, BOTTOM_HUD_HEIGHT), HUD_BACKDROP)
	var basket_text := "背篓（%d/%d，可卖/可拨）：%s" % [
		_world.basket.total_units(), _world.basket.capacity, _format_basket_items()]
	_canvas.draw_string(_font, Vector2(14, height - 70), basket_text,
		HORIZONTAL_ALIGNMENT_LEFT, width - 28, 15, Color.WHITE)

	var need := _world.dinner_need()
	var jar_food := _world.rice_jar_food_value()
	if jar_food >= need:
		var jar_text := "米缸（晚饭 %d/%d份 · 够吃）：%s" % [
			jar_food, need, _format_jar_items()]
		_canvas.draw_string(_font, Vector2(14, height - 44), jar_text,
			HORIZONTAL_ALIGNMENT_LEFT, width - 28, 15, JAR_OK_TEXT)
	else:
		_draw_jar_short_bar(width, height, jar_food, need)

	_canvas.draw_string(_font, Vector2(14, height - 16), CONTROLS_HINT,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 13, CONTROLS_TEXT)

	if _active_panel == PanelMode.NONE:
		if _show_opening_hints:
			_draw_opening_hints()
		var hint := _world.hint_text(_zone_at(_player_position()), _player_position(), _selected_crop)
		if hint != "":
			_canvas.draw_string(_font, Vector2(340, height - HINT_BASELINE), hint,
				HORIZONTAL_ALIGNMENT_LEFT, -1, HINT_FONT_SIZE, HINT_TEXT)
	if _message_left > 0.0 and _active_panel != PanelMode.GAME_OVER and _active_panel != PanelMode.ENDING:
		_canvas.draw_string(_font, Vector2(340, height - MESSAGE_BASELINE), _message,
			HORIZONTAL_ALIGNMENT_LEFT, -1, MESSAGE_FONT_SIZE, Color.YELLOW)


## Short-dinner warning stays inside the 96 px bottom HUD. Need comes from dinner_need().
func _draw_jar_short_bar(width: float, height: float, jar_food: int, need: int) -> void:
	var shortfall := need - jar_food
	var loss := int(_config.food_welfare_loss_per_portion) * shortfall
	var bar := Rect2(10, height - 59, width - 20, 24)
	_canvas.draw_rect(bar, JAR_WARN_BAR)
	_canvas.draw_rect(Rect2(bar.position, Vector2(4, bar.size.y)), JAR_WARN_STRIPE)
	_canvas.draw_rect(bar, JAR_WARN_EDGE, false, 1.0)
	var badge := "晚饭不够"
	var badge_size := _font.get_string_size(badge, HORIZONTAL_ALIGNMENT_LEFT, -1, 13)
	var badge_rect := Rect2(18, height - 56, badge_size.x + 8.0, 18)
	_canvas.draw_rect(badge_rect, JAR_WARN_BADGE)
	_canvas.draw_string(_font, Vector2(badge_rect.position.x + 4.0, height - 43), badge,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.96, 0.72))
	var gap := "差%d份！" % shortfall
	var detail := "米缸（晚饭 %d/%d份 · %s 今晚会掉%d安居）：%s" % [
		jar_food, need, gap, loss, _format_jar_items()]
	var text_x := badge_rect.end.x + 8.0
	var max_width := width - 14.0 - text_x
	if _font.get_string_size(detail, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x > max_width:
		detail = "米缸（晚饭 %d/%d份 · %s 今晚会掉%d安居）" % [jar_food, need, gap, loss]
	if _font.get_string_size(detail, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x > max_width:
		detail = "米缸（晚饭 %d/%d份 · %s）" % [jar_food, need, gap]
	_canvas.draw_string(_font, Vector2(text_x, height - 44), detail,
		HORIZONTAL_ALIGNMENT_LEFT, max_width, 15, JAR_WARN_TEXT)


func _opening_purpose_lines() -> PackedStringArray:
	return PackedStringArray([
		"今晚 %d 口人要留够 %d 份晚饭" % [_world.family, _world.dinner_need()],
		"攒钱把老瓦房盖成红砖楼",
		"走到褐色的地里，按 E 播种",
	])


func _draw_opening_hints() -> void:
	var lines := _opening_purpose_lines()
	var font_size := 15
	var text_width := 0.0
	for line in lines:
		text_width = maxf(text_width, _font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
	var box := Rect2(14, 64, text_width + 24.0, 86)
	_canvas.draw_rect(box, HUD_BACKDROP)
	_canvas.draw_rect(box, Color(0.85, 0.78, 0.55, 0.75), false, 1.5)
	for i in range(lines.size()):
		_canvas.draw_string(_font, Vector2(26, 88 + i * 24), lines[i],
			HORIZONTAL_ALIGNMENT_LEFT, text_width + 4.0, font_size, REPORT_TEXT)


func _draw_yard_panel() -> void:
	var panel_rect := Rect2(200, 100, 880, 440)
	_canvas.draw_rect(panel_rect, PANEL_BACKDROP)
	_canvas.draw_rect(panel_rect, Color(0.85, 0.75, 0.45), false, 3.0)

	_canvas.draw_string(_font, Vector2(220, 138), "自家院内 · 米缸拨菜、余粮加工与修房",
		HORIZONTAL_ALIGNMENT_LEFT, 840, 22, Color(1.0, 0.94, 0.65))

	var need := _world.dinner_need()
	var jar_food := _world.rice_jar_food_value()
	var jar_line := "今晚晚饭需 %d 份口粮 ｜ 米缸现有 %d 份（已够今晚吃饱）" % [need, jar_food]
	if jar_food < need:
		var shortfall := need - jar_food
		var loss := int(_config.food_welfare_loss_per_portion) * shortfall
		jar_line = "今晚晚饭需 %d 份口粮 ｜ 米缸现有 %d 份（还差 %d 份，今晚会掉 %d 安居）" % [
			need, jar_food, shortfall, loss]
	_canvas.draw_string(_font, Vector2(220, 168), jar_line,
		HORIZONTAL_ALIGNMENT_LEFT, 840, 16,
		JAR_OK_TEXT if jar_food >= need else JAR_SHORT_TEXT)

	var rows := _yard_rows()
	if rows.is_empty():
		_canvas.draw_string(_font, Vector2(220, 230), "背篓和米缸目前都是空的。先下地收菜或上堆山采点山货。",
			HORIZONTAL_ALIGNMENT_LEFT, 840, 16, Color(0.85, 0.85, 0.80))
	else:
		_panel_cursor = clampi(_panel_cursor, 0, rows.size() - 1)
		var window := _panel_window(rows.size())
		var row_y := 204.0
		for row_index in range(window.x, window.y):
			var row: Dictionary = rows[row_index]
			if row_index == _panel_cursor:
				_canvas.draw_rect(Rect2(216, row_y - 20, 848, 28), PANEL_ROW_SELECTED)
			var prefix := "▶ " if row_index == _panel_cursor else "   "
			var kind: String = row["kind"]
			var crop_index := int(row["crop_index"])
			var wilted: bool = row["wilted"]
			var item_name := ""
			var food_val := 0
			var basket_cnt := 0
			var jar_cnt := 0
			var line_color := Color.WHITE
			var swatch_color := Color.TRANSPARENT
			if kind == "wild":
				item_name = "山货"
				food_val = _config.wild_goods_food
				basket_cnt = _world.basket.wild_goods
				jar_cnt = _world.rice_jar.wild_goods
			elif kind == "processed":
				var crop: CropType = _config.crops[crop_index]
				var unit_price := int(row["unit_price"])
				item_name = "%s(%d文·不腐)" % [Preserves.display_name(crop), unit_price]
				food_val = _config.processing_food
				basket_cnt = _world.basket.processed_count(crop_index, unit_price)
				jar_cnt = _world.rice_jar.processed_count(crop_index, unit_price)
				swatch_color = crop.color
			else:
				var crop: CropType = _config.crops[crop_index]
				item_name = "%s(蔫)" % crop.display_name if wilted else crop.display_name
				if not wilted and crop.wilts and _world.basket.fresh_count(crop_index) > 0:
					item_name = "%s（明蔫）" % crop.display_name
				food_val = _world.food_per_unit(crop_index, wilted)
				basket_cnt = _world.basket.wilted_count(crop_index) if wilted else _world.basket.fresh_count(crop_index)
				jar_cnt = _world.rice_jar.wilted_crops[crop_index] if wilted else _world.rice_jar.crops[crop_index]
				if wilted:
					line_color = WILTED_TEXT
			var text_x := 224.0
			if swatch_color.a > 0.0:
				_canvas.draw_rect(Rect2(246, row_y - 13, 12, 12), swatch_color)
				_canvas.draw_rect(Rect2(246, row_y - 13, 12, 12), Color(0.15, 0.12, 0.08), false, 1.0)
				_canvas.draw_string(_font, Vector2(224, row_y), prefix,
					HORIZONTAL_ALIGNMENT_LEFT, 24, 16, line_color)
				text_x = 264.0
				prefix = ""
			var line := "%s%s（每份顶%d口粮）    背篓: %d    ⇄    米缸: %d" % [
				prefix, item_name, food_val, basket_cnt, jar_cnt]
			_canvas.draw_string(_font, Vector2(text_x, row_y), line,
				HORIZONTAL_ALIGNMENT_LEFT, 1054.0 - text_x, 16, line_color)
			row_y += 30.0

	var house_line := _world.yard_house_line()
	_canvas.draw_string(_font, Vector2(220, 468), house_line,
		HORIZONTAL_ALIGNMENT_LEFT, 840, 15, Color(0.95, 0.90, 0.65))

	var footer := "W/S选菜  D/E拨进缸(%d)  F一键凑饭  A/X拨回  P腌菜(-%d体力,2换1)  U修房  Esc关" % [
		_config.food_transfer_batch_size, _world.budget.cost_of(DayBudget.ACTION_PROCESS)]
	_canvas.draw_string(_font, Vector2(220, 514), footer,
		HORIZONTAL_ALIGNMENT_LEFT, 840, 14, CONTROLS_TEXT)


func _draw_market_panel() -> void:
	var panel_rect := Rect2(200, 100, 880, 440)
	_canvas.draw_rect(panel_rect, PANEL_BACKDROP)
	_canvas.draw_rect(panel_rect, Color(0.92, 0.62, 0.35), false, 3.0)

	var title := "大平镇菜市场 · 挑选卖菜"
	if _world.is_market_day:
		title += "【今日赶集 %sx！】" % _config.hot_multiplier
	_canvas.draw_string(_font, Vector2(220, 138), title,
		HORIZONTAL_ALIGNMENT_LEFT, 840, 22, Color(1.0, 0.92, 0.55))

	_canvas.draw_string(_font, Vector2(220, 168),
		"只卖背篓里的菜；家中米缸存粮（%d 份口粮）留着吃晚饭，不会被卖掉。" % _world.rice_jar_food_value(),
		HORIZONTAL_ALIGNMENT_LEFT, 840, 15, JAR_OK_TEXT)

	var rows := _market_rows()
	var selected_detail := ""
	if rows.is_empty():
		_canvas.draw_string(_font, Vector2(220, 230),
			"背篓里空空的。先回家收菜、上堆山采货，或回自家院里从米缸拨点出来。",
			HORIZONTAL_ALIGNMENT_LEFT, 840, 16, Color(0.85, 0.85, 0.80))
	else:
		_sync_market_sell_count()
		var window := _panel_window(rows.size())
		var row_y := 206.0
		for row_index in range(window.x, window.y):
			var row: Dictionary = rows[row_index]
			var selected := row_index == _panel_cursor
			if selected:
				_canvas.draw_rect(Rect2(216, row_y - 20, 848, 28), PANEL_ROW_SELECTED)
			var prefix := "▶ " if selected else "   "
			var kind: String = row["kind"]
			var crop_index := int(row["crop_index"])
			var wilted: bool = row["wilted"]
			var item_name := ""
			var available := 0
			var unit_price := 0
			var revenue := 0
			var hot_tag := ""
			var price_str := ""
			var line_color := Color.WHITE
			var swatch_color := Color.TRANSPARENT
			var qty := _market_sell_count if selected else 1
			if kind == "wild":
				item_name = "山货"
				available = _world.basket.wild_goods
				unit_price = _world.get_wild_goods_price()
				revenue = unit_price * qty
				hot_tag = "【赶集】" if _world.is_market_day else ""
				price_str = "单价:%d文" % unit_price
			elif kind == "processed":
				var crop: CropType = _config.crops[crop_index]
				item_name = Preserves.display_name(crop)
				unit_price = int(row["unit_price"])
				available = _world.basket.processed_count(crop_index, unit_price)
				revenue = unit_price * qty
				price_str = "固定单价:%d文" % unit_price
				swatch_color = crop.color
				if selected:
					selected_detail = "%s：加工品固定单价 %d 文/份（不压价、不参与赶集热销）" % [
						item_name, unit_price]
			else:
				var crop: CropType = _config.crops[crop_index]
				item_name = "%s(蔫)" % crop.display_name if wilted else crop.display_name
				if not wilted and crop.wilts:
					item_name = "%s（明蔫）" % crop.display_name
				available = _market_available_for(row)
				var quote := _world.quote_basket_sale(crop_index, qty, wilted)
				unit_price = int(quote["unit_price"])
				var base_price := int(quote["base_price"])
				revenue = int(quote["revenue"])
				var at_floor: bool = quote["at_floor"]
				var next_one := int(quote["next_price_after_one"])
				if _world.is_market_day and _world.hot_crop_indices.has(crop_index):
					hot_tag = "【热销】"
				if wilted:
					line_color = WILTED_TEXT
				price_str = "单价:%d文(基%d)" % [unit_price, base_price]
				if selected:
					if at_floor:
						selected_detail = "%s：已到收购下限（%d文/份，基础价%d文）" % [
							item_name, unit_price, base_price]
					else:
						selected_detail = "%s：再卖 1 份是 %d 文（基础价 %d 文，隔夜回涨）" % [
							item_name, next_one, base_price]
			var text_x := 224.0
			if swatch_color.a > 0.0:
				_canvas.draw_rect(Rect2(246, row_y - 13, 12, 12), swatch_color)
				_canvas.draw_rect(Rect2(246, row_y - 13, 12, 12), Color(0.15, 0.12, 0.08), false, 1.0)
				_canvas.draw_string(_font, Vector2(224, row_y), prefix,
					HORIZONTAL_ALIGNMENT_LEFT, 24, 16, line_color)
				text_x = 264.0
				prefix = ""
			var line := "%s%s%s   背篓:%d   %s   拟卖:%d份（+%d文）" % [
				prefix, item_name, hot_tag, available, price_str, qty, revenue]
			_canvas.draw_string(_font, Vector2(text_x, row_y), line,
				HORIZONTAL_ALIGNMENT_LEFT, 1054.0 - text_x, 16, line_color)
			row_y += 30.0

	if selected_detail != "":
		_canvas.draw_string(_font, Vector2(220, 448), selected_detail,
			HORIZONTAL_ALIGNMENT_LEFT, 840, 15, REPORT_TEXT)

	_canvas.draw_string(_font, Vector2(220, 478), "当前存钱：%d 文" % _world.money,
		HORIZONTAL_ALIGNMENT_LEFT, 840, 16, Color(1.0, 0.94, 0.65))
	_canvas.draw_string(_font, Vector2(220, 514),
		"W/S选作物   A/D调份数   E/空格卖出所选份数   F卖出该作物全部   Esc/Q离开",
		HORIZONTAL_ALIGNMENT_LEFT, 840, 14, CONTROLS_TEXT)


func _draw_game_over_panel() -> void:
	_canvas.draw_rect(Rect2(250, 170, 780, 320), Color(0.14, 0.04, 0.04, 0.94))
	_canvas.draw_rect(Rect2(250, 170, 780, 320), Color(0.95, 0.30, 0.25), false, 3.0)
	_canvas.draw_string(_font, Vector2(250, 215), "一家挨饿散伙 · 本局结束",
		HORIZONTAL_ALIGNMENT_CENTER, 780, 26, Color(1.0, 0.45, 0.40))
	_canvas.draw_string(_font, Vector2(250, 250), "米缸见底，安居降到了 0，这一家人没能熬过去。",
		HORIZONTAL_ALIGNMENT_CENTER, 780, 17, Color(0.98, 0.85, 0.80))
	var line_y := 292
	var start_index := maxi(0, _world.milestones.size() - 4)
	for index in range(start_index, _world.milestones.size()):
		_canvas.draw_string(_font, Vector2(290, line_y), "• " + _world.milestones[index],
			HORIZONTAL_ALIGNMENT_LEFT, 700, 16, Color.WHITE)
		line_y += 32
	_canvas.draw_string(_font, Vector2(250, 460), "按 R 重开新局",
		HORIZONTAL_ALIGNMENT_CENTER, 780, 18, Color(1.0, 0.92, 0.60))


func _draw_ending_panel() -> void:
	_canvas.draw_rect(Rect2(250, 170, 780, 320), Color(0.08, 0.06, 0.04, 0.88))
	_canvas.draw_rect(Rect2(250, 170, 780, 320), Color.GOLD, false, 3.0)
	_canvas.draw_string(_font, Vector2(250, 215), "安居乐业 · 堆山村人生账本",
		HORIZONTAL_ALIGNMENT_CENTER, 780, 26, Color.GOLD)
	var line_y := 260
	var start_index := maxi(0, _world.milestones.size() - 5)
	for index in range(start_index, _world.milestones.size()):
		_canvas.draw_string(_font, Vector2(290, line_y), "• " + _world.milestones[index],
			HORIZONTAL_ALIGNMENT_LEFT, 700, 17, Color.WHITE)
		line_y += 34
	_canvas.draw_string(_font, Vector2(250, 460), "按 R 重开",
		HORIZONTAL_ALIGNMENT_CENTER, 780, 16, Color(0.85, 0.95, 0.80))
