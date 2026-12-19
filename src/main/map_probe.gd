extends Node

const MapRouterScript := preload("res://src/world/map_router.gd")

## Windowed walkthrough for the map merge. Runs only with --map-probe.

const OUT_DIR := "/Users/lespark/项目/Duishancun/production/qa/evidence/world-map-merge"

var _main: Node
var _lines: PackedStringArray = []


func _ready() -> void:
	_main = get_parent()
	_run()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	var ready := await _wait_until(func() -> bool:
		return _router() != null and _router().current_map() != null and not _router().is_switching() and _main._world.plot_centers.size() == 15
	, 8.0)
	_log("map ready: %s" % ready)
	if not ready:
		_finish()
		return
	_router().cooldown_left = 0.0
	await _shot("01-spawn")
	_check_camera("spawn")
	_check_markers()
	await _reach_markers()
	await _check_collision()
	await _gameplay_on_farm()
	var before_market := _snapshot()
	await _portal_by_position()
	_check_snapshot("after market portal", before_market)
	await _shot("04-market-entrance")
	await _sell_at_market()
	var before_return := _snapshot()
	await _double_transition()
	_check_snapshot("after locked return", before_return)
	await _portal_mountain()
	await _forage()
	var before_home := _snapshot()
	await _step_portal(MapRouterScript.SCENE_MOUNTAIN, "ExitToFarm")
	_check_snapshot("after mountain return", before_home)
	await _well()
	await _basket_cap()
	await _overnight_wilt()
	await _missing_marker()
	await _shot("09-after-actions")
	_finish()


func _router():
	return _main._router


func _player() -> CharacterBody2D:
	return _router().player()


func _log(line: String) -> void:
	_lines.append(line)
	print("MAP_PROBE ", line)


func _snapshot() -> Dictionary:
	var world = _main._world
	return {
		"day": world.day,
		"money": world.money,
		"stamina": world.budget.stamina(),
		"basket": world.basket.total_units(),
		"jar": world.rice_jar_food_value(),
		"welfare": world.welfare,
		"plot0": world.plots[0].crop_index,
	}


func _check_snapshot(label: String, before: Dictionary) -> void:
	var now := _snapshot()
	_log("%s kept=%s before=%s now=%s" % [label, str(now) == str(before), before, now])


func _wait_until(pred: Callable, seconds: float) -> bool:
	var left := seconds
	while left > 0.0:
		if pred.call():
			return true
		await get_tree().process_frame
		left -= get_process_delta_time()
	return pred.call()


func _shot(name: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var image := get_viewport().get_texture().get_image()
	var path := OUT_DIR + "/" + name + ".png"
	var err := image.save_png(path)
	_log("shot %s err=%s" % [name, err])


func _check_camera(label: String) -> void:
	var body := _player()
	var camera := body.get_node("Camera2D") as Camera2D
	var screen := get_viewport().get_visible_rect().size
	var view := screen / camera.zoom
	var center := camera.get_screen_center_position()
	var rect := Rect2(center - view * 0.5, view)
	var inside := rect.position.x >= -1.0 and rect.position.y >= -1.0 and rect.end.x <= 641.0 and rect.end.y <= 401.0
	_log("camera %s view=%s inside=%s zoom=%s" % [label, rect, inside, camera.zoom])


func _check_markers() -> void:
	var farm: PackedStringArray = _router().marker_names()
	_log("farm markers %d %s" % [farm.size(), " ".join(farm)])
	_log("anchors %d" % _main._world.plot_centers.size())
	for needed in MapRouterScript.FARM_MARKERS:
		if not farm.has(needed):
			_log("MISSING farm " + needed)


func _marker_list(map: Node) -> Array[Node2D]:
	var found: Array[Node2D] = []
	var zones := map.get_node_or_null("Zones")
	if zones == null:
		return found
	for child in zones.get_children():
		if child is Marker2D:
			found.append(child)
	return found


func _reach_markers() -> void:
	var body := _player()
	for marker in _marker_list(_router().current_map()):
		_router().cooldown_left = 10.0
		body.global_position = marker.global_position
		body.velocity = Vector2.ZERO
		for _i in 8:
			await get_tree().physics_frame
		var drift := body.global_position.distance_to(marker.global_position)
		_log("reach %s drift=%.1f" % [marker.name, drift])
	var spawn := _router().current_map().get_node("Zones/Spawn") as Node2D
	body.global_position = spawn.global_position
	_router().cooldown_left = 10.0


func _check_collision() -> void:
	var body := _player() as Node
	_router().cooldown_left = 10.0
	body.global_position = Vector2(104, 140)
	body.probe_dir = Vector2(0, -1)
	for _i in 90:
		await get_tree().physics_frame
	body.probe_dir = Vector2.ZERO
	_log("house block y=%.1f" % body.global_position.y)
	body.global_position = Vector2(40, 264)
	body.probe_dir = Vector2(-1, 0)
	for _i in 90:
		await get_tree().physics_frame
	body.probe_dir = Vector2.ZERO
	_log("left bound x=%.1f" % body.global_position.x)
	_router().cooldown_left = 0.0
	await _shot("02-collision")
	_check_camera("after collision")


func _tap(key: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = true
	event.echo = false
	_main._unhandled_input(event)


func _gameplay_on_farm() -> void:
	var body := _player()
	var centers: Array = _main._world.plot_centers
	body.global_position = centers[4]
	_router().cooldown_left = 10.0
	await get_tree().physics_frame
	_tap(KEY_E)
	_log("plant msg=%s crop=%s" % [_main._message, _main._world.plots[4].crop_index])
	body.global_position = Vector2(72, 120)
	await get_tree().physics_frame
	_tap(KEY_E)
	_log("yard mode=%s" % _main._active_panel)
	await _shot("03-yard-panel")
	_main._world.basket.add_fresh(0, 1, 1)
	_tap(KEY_D)
	_log("to jar=%s" % _main._message)
	_tap(KEY_A)
	_log("back basket=%s wilted=%s" % [_main._message, _main._world.basket.wilted_count(0)])
	await _shot("05-wilt-return")
	_tap(KEY_ESCAPE)


func _portal_by_position() -> void:
	var body := _player()
	_router().cooldown_left = 0.0
	_main._active_panel = _main.PanelMode.NONE
	body.global_position = Vector2(620, 264)
	var left := 2.0
	while left > 0.0 and _router().current_scene_path() != MapRouterScript.SCENE_MARKET:
		await get_tree().physics_frame
		left -= get_physics_process_delta_time()
	await _wait_until(func() -> bool: return not _router().is_switching(), 2.0)
	var market: Node2D = _router().current_map()
	var names: PackedStringArray = _router().marker_names()
	_log("market scene=%s markers=%d %s" % [_router().current_scene_path(), names.size(), " ".join(names)])
	for needed in MapRouterScript.MARKET_MARKERS:
		if not names.has(needed):
			_log("MISSING market " + needed)
	var exit_marker := market.get_node("Zones/ExitToFarm") as Node2D
	var landed := body.global_position if _router().player() == body else _player().global_position
	# Body was freed with the old map. Read the new player.
	landed = _player().global_position
	var expected := exit_marker.global_position + Vector2(24, 0)
	_log("market land %s expected %s dist %.1f cooldown=%.3f" % [
		landed, expected, landed.distance_to(expected), _router().cooldown_left])
	_check_camera("market")
	await _shot("04-market-entrance")
	_player().global_position = exit_marker.global_position
	for _i in 12:
		await get_tree().physics_frame
	_log("cooldown hold scene=%s cooldown=%.3f" % [_router().current_scene_path(), _router().cooldown_left])
	_player().global_position = (market.get_node("Zones/SellPoint") as Node2D).global_position
	_router().cooldown_left = 10.0
	for marker in _marker_list(market):
		_router().cooldown_left = 10.0
		_player().global_position = marker.global_position
		for _i in 6:
			await get_tree().physics_frame
		_log("reach market %s drift=%.1f" % [marker.name, _player().global_position.distance_to(marker.global_position)])
	_player().global_position = (market.get_node("Zones/SellPoint") as Node2D).global_position
	_router().cooldown_left = 10.0


func _sell_at_market() -> void:
	var sell := _router().current_map().get_node("Zones/SellPoint") as Node2D
	_player().global_position = sell.global_position
	_router().cooldown_left = 10.0
	_main._active_panel = _main.PanelMode.NONE
	await get_tree().physics_frame
	var money_before: int = _main._world.money
	_log("sell scene=%s zone=%s" % [_router().current_scene_path(), _router().zone_at(_player().global_position)])
	_tap(KEY_E)
	_log("market mode=%s" % _main._active_panel)
	_tap(KEY_E)
	_log("sold msg=%s money %s -> %s" % [_main._message, money_before, _main._world.money])
	await _shot("06-market-sell")
	_tap(KEY_ESCAPE)


func _double_transition() -> void:
	var discarded_before: int = _router().discarded_transitions
	_router().cooldown_left = 0.0
	_main._active_panel = _main.PanelMode.NONE
	_router().transition_to(MapRouterScript.SCENE_FARM, "ExitToMarket", Vector2(-24, 0))
	_router().transition_to(MapRouterScript.SCENE_MOUNTAIN, "ExitToFarm", Vector2(0, -24))
	_log("discarded delta=%s children_during=%s" % [_router().discarded_transitions - discarded_before, _router().map_child_count()])
	await _wait_until(func() -> bool: return not _router().is_switching(), 2.0)
	var exit_marker := _router().current_map().get_node("Zones/ExitToMarket") as Node2D
	var expected := exit_marker.global_position + Vector2(-24, 0)
	var landed := _player().global_position
	_log("return land %s expected %s dist %.1f scene=%s children=%s" % [
		landed, expected, landed.distance_to(expected), _router().current_scene_path(), _router().map_child_count()])


func _portal_mountain() -> void:
	await _step_portal(MapRouterScript.SCENE_FARM, "ExitToMountain")
	var names: PackedStringArray = _router().marker_names()
	_log("mountain markers %d %s" % [names.size(), " ".join(names)])
	for needed in MapRouterScript.MOUNTAIN_MARKERS:
		if not names.has(needed):
			_log("MISSING mountain " + needed)
	var exit_marker := _router().current_map().get_node("Zones/ExitToFarm") as Node2D
	var expected := exit_marker.global_position + Vector2(0, -24)
	_log("mountain land %s expected %s dist %.1f" % [_player().global_position, expected, _player().global_position.distance_to(expected)])
	_check_camera("mountain")
	await _shot("07-mountain-entrance")
	for marker in _marker_list(_router().current_map()):
		_router().cooldown_left = 10.0
		_player().global_position = marker.global_position
		for _i in 6:
			await get_tree().physics_frame
		_log("reach mountain %s drift=%.1f" % [marker.name, _player().global_position.distance_to(marker.global_position)])


func _step_portal(from_scene: String, marker_name: String) -> void:
	if _router().current_scene_path() != from_scene:
		_log("portal skip, scene is %s not %s" % [_router().current_scene_path(), from_scene])
		return
	var marker := _router().current_map().get_node("Zones/" + marker_name) as Node2D
	_main._active_panel = _main.PanelMode.NONE
	_router().cooldown_left = 0.0
	_player().global_position = marker.global_position
	var left := 2.0
	var before: String = _router().current_scene_path()
	while left > 0.0 and _router().current_scene_path() == before:
		await get_tree().physics_frame
		left -= get_physics_process_delta_time()
	await _wait_until(func() -> bool: return not _router().is_switching(), 2.0)
	_log("portal from %s via %s now %s" % [from_scene, marker_name, _router().current_scene_path()])


func _forage() -> void:
	var marker := _router().current_map().get_node("Zones/Forage_Bamboo_01") as Node2D
	_player().global_position = marker.global_position
	_router().cooldown_left = 10.0
	_main._active_panel = _main.PanelMode.NONE
	await get_tree().physics_frame
	var stamina_before: int = _main._world.budget.stamina()
	var wild_before: int = _main._world.basket.wild_goods
	_tap(KEY_E)
	_log("forage msg=%s stamina %s -> %s wild %s -> %s" % [
		_main._message, stamina_before, _main._world.budget.stamina(), wild_before, _main._world.basket.wild_goods])
	await _shot("08-forage")


func _well() -> void:
	_player().global_position = Vector2(136, 136)
	_router().cooldown_left = 10.0
	_main._active_panel = _main.PanelMode.NONE
	await get_tree().physics_frame
	var stamina_before: int = _main._world.budget.stamina()
	_tap(KEY_E)
	_log("well msg=%s stamina %s -> %s watered=%s" % [
		_main._message, stamina_before, _main._world.budget.stamina(), _main._world.plots[4].watered])


func _basket_cap() -> void:
	var world = _main._world
	while world.basket.free_slots() > 0:
		world.basket.add_fresh(2, world.basket.free_slots(), 0)
	_player().global_position = Vector2(72, 120)
	_main._active_panel = _main.PanelMode.NONE
	_tap(KEY_E)
	_main._show_message(world.transfer_crop_to_basket(2, 1, false))
	_log("full basket msg=%s units=%s/%s" % [_main._message, world.basket.total_units(), world.basket.capacity])
	await _shot("11-basket-full")
	_tap(KEY_ESCAPE)


func _overnight_wilt() -> void:
	var world = _main._world
	if world.basket.free_slots() <= 0 and world.basket.fresh_count(2) > 0:
		world.basket.take_fresh(2, 1)
	world.basket.add_fresh(0, 1, 1)
	_player().global_position = Vector2(104, 104)
	_main._active_panel = _main.PanelMode.NONE
	_router().cooldown_left = 10.0
	var wilted_before: int = _main._world.basket.wilted_count(0)
	_tap(KEY_T)
	_log("overnight msg=%s wilted %s -> %s day=%s" % [
		_main._message, wilted_before, _main._world.basket.wilted_count(0), _main._world.day])
	await _shot("10-overnight")


func _missing_marker() -> void:
	_router().cooldown_left = 0.0
	_router().transition_to(MapRouterScript.SCENE_MARKET, "NoSuchMarker", Vector2.ZERO)
	await _wait_until(func() -> bool: return not _router().is_switching(), 2.0)
	var spawn := _router().current_map().get_node("Zones/Spawn") as Node2D
	_log("missing marker land %s spawn %s dist %.1f" % [
		_player().global_position, spawn.global_position, _player().global_position.distance_to(spawn.global_position)])


func _finish() -> void:
	var path := OUT_DIR + "/probe-log.txt"
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string("\n".join(_lines))
	get_tree().quit()
