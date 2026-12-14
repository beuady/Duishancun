## 堆山村 — the minimal playable slice for Story 001.
##
## Owns the view and the input: walks the player with WASD (or the arrow keys),
## sends E to [FarmWorld.interact] and T to [FarmWorld.try_end_day], and draws
## the village and the HUD. All rules and all balance numbers live outside this
## script — in [FarmWorld], [DayBudget] and `data/config.json`.
extends Node2D

const MESSAGE_SECONDS := 3.5
const CONTROLS_HINT := "WASD移动  E/空格互动  [ ]或滚轮/数字键选种  T回家过夜  R重开"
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

# Presentation palette — art, not balance; tuning lives in data/config.json.
const SKY_CLEAR := Color(0.70, 0.86, 0.94)
const SKY_RAIN := Color(0.55, 0.64, 0.72)
const GRASS := Color(0.56, 0.74, 0.38)
const ROAD := Color(0.80, 0.70, 0.52)
const ROAD_TEXT := Color(0.35, 0.26, 0.16)
const HUD_BACKDROP := Color(0, 0, 0, 0.58)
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

var _config: GameConfig
var _world: FarmWorld
var _font: SystemFont
var _player_pos: Vector2
var _selected_crop := 0
var _message := ""
var _message_left := 0.0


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
	_show_message("WASD移动 | E互动 | [ ]或滚轮选种 | T回家过夜 | R重开")


func _process(delta: float) -> void:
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
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_cycle_crop(-1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_cycle_crop(1)
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_E, KEY_SPACE:
				_show_message(_world.interact(_player_pos, _selected_crop))
			KEY_T:
				_show_message(_world.try_end_day(_player_pos))
			KEY_R:
				_reset()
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


func _cycle_crop(step: int) -> void:
	_selected_crop = (_selected_crop + step + _config.crops.size()) % _config.crops.size()
	var crop := _config.crops[_selected_crop]
	_show_message("选种：%s（%s｜%d天｜种子%d文｜卖%d文）" % [
		crop.display_name, crop.tier, crop.days, crop.seed_cost, crop.sell_price])


func _select_crop(index: int) -> void:
	if index < 0 or index >= _config.crops.size():
		return
	_selected_crop = index
	var crop := _config.crops[_selected_crop]
	_show_message("选种：%s（%d天｜种子%d文｜卖%d文）" % [
		crop.display_name, crop.days, crop.seed_cost, crop.sell_price])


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

	draw_rect(Rect2(0, height - 72, width, 72), HUD_BACKDROP)
	var parts := PackedStringArray()
	if _world.wild_goods > 0:
		parts.append("山货×%d" % _world.wild_goods)
	for crop_index in range(_world.inventory.size()):
		if _world.inventory[crop_index] > 0:
			parts.append("%s×%d" % [_config.crops[crop_index].display_name, _world.inventory[crop_index]])
	var basket := "背篓：" + ("、".join(parts) if parts.size() > 0 else "空")
	draw_string(_font, Vector2(14, height - 44), basket,
		HORIZONTAL_ALIGNMENT_LEFT, width - 28, 15, Color.WHITE)
	draw_string(_font, Vector2(14, height - 16), CONTROLS_HINT,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 13, CONTROLS_TEXT)

	var hint := _world.hint_text(_player_pos, _selected_crop)
	if hint != "":
		draw_string(_font, Vector2(340, height - HINT_BASELINE), hint,
			HORIZONTAL_ALIGNMENT_LEFT, -1, HINT_FONT_SIZE, HINT_TEXT)
	if _message_left > 0.0:
		draw_string(_font, Vector2(340, height - MESSAGE_BASELINE), _message,
			HORIZONTAL_ALIGNMENT_LEFT, -1, MESSAGE_FONT_SIZE, Color.YELLOW)

	if _world.ending_shown:
		_draw_ending_panel()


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
