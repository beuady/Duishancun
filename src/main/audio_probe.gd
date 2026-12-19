extends Node

const MapRouterScript := preload("res://src/world/map_router.gd")

## Windowed 1280×720 listen walkthrough for story 026. Runs only with --audio-probe.

const OUT_DIR := "/Users/lespark/项目/Duishancun/production/qa/evidence/audio-bgm"

var _main: Node
var _lines: PackedStringArray = []
var _shots: Dictionary = {}
var _record_effect: AudioEffectRecord
var _record_bus := -1
var _rain_chance_saved := 0.28


func _ready() -> void:
	_main = get_parent()
	_run()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	_start_record()
	var ready := await _wait_until(func() -> bool:
		return _router() != null and _router().current_map() != null and not _router().is_switching() and _main._world.plot_centers.size() == 15
	, 8.0)
	_log("map ready: %s" % ready)
	if not ready:
		_finish()
		return
	await _hold(0.4)
	_check_audio("opening", {
		"bgm": "farm_clear",
		"rain_playing": false,
		"map_id": "farm",
	})
	await _shot("026-01-opening-clear")

	await _open_yard()
	_check_audio("yard-open", {"panel_open": true, "bgm": "farm_clear"})
	_check_sfx_tail(["panel_open"])
	await _shot("026-02-yard-panel")
	_tap(KEY_ESCAPE)
	await _hold(0.15)
	_check_audio("yard-close", {"panel_open": false, "bgm": "farm_clear"})
	_check_sfx_tail(["panel_close"])

	await _plant_success()
	await _shot("026-03-plant-success")
	await _water_success()
	await _plant_no_money()
	await _stamina_deny()
	await _harvest_too_soon()

	var before_market := _play_snapshot()
	await _goto_market()
	await _hold(0.9)
	_check_kept("after market portal", before_market)
	_check_audio("market-clear", {"bgm": "market_clear", "map_id": "market", "rain_playing": false})
	_check_sfx_contains("map_change")
	await _shot("026-05-market-clear")
	await _sell_success()
	await _shot("026-06-market-sell")
	_tap(KEY_ESCAPE)
	await _hold(0.15)
	_check_sfx_contains("panel_close")

	await _goto_farm_from_market()
	await _hold(0.9)
	_check_audio("farm-return", {"bgm": "farm_clear", "map_id": "farm"})
	await _shot("026-07-farm-return")

	await _goto_mountain()
	await _hold(0.9)
	_check_audio("mountain-clear", {"bgm": "mountain_clear", "map_id": "mountain"})
	await _shot("026-08-mountain-clear")
	await _forage_success()
	await _goto_farm_from_mountain()
	await _hold(0.9)

	await _well_success()
	await _wrong_overnight()
	await _pickle_and_repair_if_possible()

	_rain_chance_saved = _main._world.config.rain_chance
	_main._world.config.rain_chance = 1.0
	await _overnight_ok()
	_main._world.config.rain_chance = _rain_chance_saved
	_log("rain_chance restored to %s" % _main._world.config.rain_chance)
	await _hold(0.9)
	_check_audio("after-rain-overnight", {
		"bgm": "farm_rain" if _main._world.is_rainy else "farm_clear",
		"rain_playing": _main._world.is_rainy,
		"map_id": "farm",
	})
	await _shot("026-09-overnight-weather")

	if _main._world.is_rainy:
		var rain_path_farm: String = str(_audio().snapshot()["rain_path"])
		await _goto_market()
		await _hold(0.9)
		var rain_snap: Dictionary = _audio().snapshot()
		_check_audio("rain-market", {"bgm": "market_rain", "rain_playing": true, "map_id": "market"})
		_log("rain path farm=%s market=%s same=%s" % [
			rain_path_farm, rain_snap.get("rain_path", ""), rain_path_farm == str(rain_snap.get("rain_path", ""))])
		await _shot("026-10-rain-market")
		await _goto_farm_from_market()
		await _hold(0.9)
		_check_audio("rain-farm-return", {"bgm": "farm_rain", "rain_playing": true})
		await _goto_mountain()
		await _hold(0.9)
		_check_audio("rain-mountain", {"bgm": "mountain_rain", "rain_playing": true})
		await _shot("026-11-rain-mountain")
		await _goto_farm_from_mountain()
		await _hold(0.9)

	await _try_harvest_when_ripe()
	await _reach_market_day()
	await _try_harvest_when_ripe()
	if _main._world.is_market_day:
		await _goto_market()
		await _hold(0.9)
		_check_audio("market-day", {"map_id": "market"})
		_log("market day bgm=%s (no extra layer players)" % _audio().snapshot()["bgm"])
		await _shot("026-12-market-day")
		await _goto_farm_from_market()
		await _hold(0.9)

	await _force_ending()
	await _shot("026-13-ending")
	_check_audio("ending", {"bgm_stopped": true, "outcome_hold": true})
	_check_sfx_contains("end_win")
	_audio().clear_sfx_log()
	_tap(KEY_R)
	await _wait_until(func() -> bool: return not _router().is_switching() and _main._world.day == 1, 3.0)
	await _hold(0.3)
	_check_sfx_contains("restart")
	_check_audio("restart-from-ending", {"bgm": "farm_clear", "rain_playing": false, "bgm_stopped": false})
	await _shot("026-14-restart-from-ending")

	await _force_game_over()
	await _shot("026-15-game-over")
	_check_audio("game-over", {"bgm_stopped": true, "outcome_hold": true})
	_check_sfx_contains("end_fail")
	_audio().clear_sfx_log()
	_tap(KEY_R)
	await _wait_until(func() -> bool: return not _router().is_switching() and _main._world.day == 1, 3.0)
	await _hold(0.3)
	_check_sfx_contains("restart")
	_check_audio("restart-from-fail", {"bgm": "farm_clear", "rain_playing": false})
	await _shot("026-16-restart-from-fail")

	_tap(KEY_R)
	await _wait_until(func() -> bool: return not _router().is_switching() and _main._world.day == 1, 3.0)
	await _hold(0.2)
	_check_sfx_contains("restart")
	_log("plain R restart cue ok, day=%s rainy=%s" % [_main._world.day, _main._world.is_rainy])

	_finish()


func _router():
	return _main._router


func _audio():
	return _main._audio


func _player() -> CharacterBody2D:
	return _router().player()


func _log(line: String) -> void:
	_lines.append(line)
	print("AUDIO_PROBE ", line)


func _play_snapshot() -> Dictionary:
	var world = _main._world
	return {
		"day": world.day,
		"stamina": world.budget.stamina(),
		"rainy": world.is_rainy,
	}


func _check_kept(label: String, before: Dictionary) -> void:
	var now := _play_snapshot()
	_log("%s kept=%s before=%s now=%s" % [label, str(now) == str(before), before, now])


func _check_audio(label: String, expect: Dictionary) -> void:
	var snap: Dictionary = _audio().snapshot()
	var ok := true
	for key in expect.keys():
		if snap.get(key) != expect[key]:
			ok = false
			_log("MISMATCH %s %s got=%s want=%s" % [label, key, snap.get(key), expect[key]])
	_log("audio %s ok=%s snap=%s" % [label, ok, snap])


func _check_sfx_tail(ids: Array) -> void:
	var log: Array = _audio().snapshot()["sfx_log"]
	var tail: Array = log.slice(maxi(0, log.size() - ids.size()), log.size())
	_log("sfx tail want=%s got=%s match=%s" % [ids, tail, str(tail) == str(ids)])


func _check_sfx_contains(sfx_id: String) -> void:
	var log: Array = _audio().snapshot()["sfx_log"]
	_log("sfx contains %s -> %s log=%s" % [sfx_id, log.has(sfx_id), log])


func _check_no_sfx(sfx_id: String, label: String) -> void:
	var log: Array = _audio().snapshot()["sfx_log"]
	_log("sfx absent %s at %s -> %s last=%s" % [sfx_id, label, not log.has(sfx_id), _audio().snapshot()["last_sfx"]])


func _wait_until(pred: Callable, seconds: float) -> bool:
	var left := seconds
	while left > 0.0:
		if pred.call():
			return true
		await get_tree().process_frame
		left -= get_process_delta_time()
	return pred.call()


func _hold(seconds: float) -> void:
	var left := seconds
	while left > 0.0:
		await get_tree().process_frame
		left -= get_process_delta_time()


func _shot(name: String) -> void:
	if _shots.has(name):
		_log("shot skip duplicate %s" % name)
		return
	_shots[name] = true
	await get_tree().process_frame
	await get_tree().process_frame
	var image := get_viewport().get_texture().get_image()
	var path := OUT_DIR + "/" + name + ".png"
	var err := image.save_png(path)
	_log("shot %s err=%s size=%sx%s" % [name, err, image.get_width(), image.get_height()])


func _tap(key: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = true
	event.echo = false
	_main._unhandled_input(event)


func _stand(marker_name: String) -> void:
	var marker := _router().current_map().get_node("Zones/" + marker_name) as Node2D
	_player().global_position = marker.global_position
	_player().velocity = Vector2.ZERO
	_router().cooldown_left = 10.0


func _open_yard() -> void:
	_stand("HouseDoor")
	await get_tree().physics_frame
	_audio().clear_sfx_log()
	_tap(KEY_E)
	await _hold(0.1)
	_log("yard panel=%s" % _main._active_panel)


func _plant_success() -> void:
	_main._active_panel = _main.PanelMode.NONE
	var centers: Array = _main._world.plot_centers
	_player().global_position = centers[0]
	_router().cooldown_left = 10.0
	await get_tree().physics_frame
	_audio().clear_sfx_log()
	var crop_before: int = _main._world.plots[0].crop_index
	_tap(KEY_E)
	await _hold(0.12)
	_log("plant crop %s -> %s cue=%s" % [crop_before, _main._world.plots[0].crop_index, _main._world.last_audio_cue])
	_check_sfx_contains("plant")


func _water_success() -> void:
	if _main._world.is_rainy:
		_log("water skip, already rainy")
		return
	if _main._world.plots[0].watered:
		_log("water skip, plot already wet")
		return
	_audio().clear_sfx_log()
	_tap(KEY_E)
	await _hold(0.12)
	_log("water watered=%s cue=%s" % [_main._world.plots[0].watered, _main._world.last_audio_cue])
	_check_sfx_contains("water")


func _plant_no_money() -> void:
	var centers: Array = _main._world.plot_centers
	_player().global_position = centers[1]
	await get_tree().physics_frame
	var money_saved: int = _main._world.money
	_main._world.money = 0
	_audio().clear_sfx_log()
	_tap(KEY_E)
	await _hold(0.12)
	_log("no-money plant crop=%s cue=%s msg=%s" % [
		_main._world.plots[1].crop_index, _main._world.last_audio_cue, _main._message])
	_check_no_sfx("plant", "no-money")
	_check_no_sfx("deny_stamina", "no-money")
	_main._world.money = money_saved


func _stamina_deny() -> void:
	while _main._world.budget.stamina() > 0:
		if not _main._world.budget.try_spend(DayBudget.ACTION_PLANT):
			break
	var centers: Array = _main._world.plot_centers
	_player().global_position = centers[2]
	await get_tree().physics_frame
	_audio().clear_sfx_log()
	_tap(KEY_E)
	await _hold(0.12)
	_log("stamina-deny stamina=%s cue=%s msg=%s" % [
		_main._world.budget.stamina(), _main._world.last_audio_cue, _main._message])
	_check_sfx_contains("deny_stamina")
	_check_no_sfx("plant", "stamina-deny")
	await _shot("026-04-stamina-deny")
	_main._world.budget.start_new_day()


func _harvest_too_soon() -> void:
	var centers: Array = _main._world.plot_centers
	_player().global_position = centers[0]
	await get_tree().physics_frame
	_audio().clear_sfx_log()
	_tap(KEY_E)
	await _hold(0.12)
	_log("harvest-too-soon cue=%s msg=%s" % [_main._world.last_audio_cue, _main._message])
	_check_no_sfx("harvest", "too-soon")


func _goto_market() -> void:
	await _step_portal(MapRouterScript.SCENE_FARM, "ExitToMarket")


func _goto_farm_from_market() -> void:
	await _step_portal(MapRouterScript.SCENE_MARKET, "ExitToFarm")


func _goto_mountain() -> void:
	await _step_portal(MapRouterScript.SCENE_FARM, "ExitToMountain")


func _goto_farm_from_mountain() -> void:
	await _step_portal(MapRouterScript.SCENE_MOUNTAIN, "ExitToFarm")


func _step_portal(from_scene: String, marker_name: String) -> void:
	if _router().current_scene_path() != from_scene:
		_log("portal skip, scene is %s not %s" % [_router().current_scene_path(), from_scene])
		return
	_main._active_panel = _main.PanelMode.NONE
	_audio().clear_sfx_log()
	var marker := _router().current_map().get_node("Zones/" + marker_name) as Node2D
	_router().cooldown_left = 0.0
	_player().global_position = marker.global_position
	var left := 2.0
	var before: String = _router().current_scene_path()
	while left > 0.0 and _router().current_scene_path() == before:
		await get_tree().physics_frame
		left -= get_physics_process_delta_time()
	await _wait_until(func() -> bool: return not _router().is_switching(), 2.0)
	_log("portal from %s via %s now %s day=%s stamina=%s" % [
		from_scene, marker_name, _router().current_scene_path(),
		_main._world.day, _main._world.budget.stamina()])


func _sell_success() -> void:
	_stand("SellPoint")
	await get_tree().physics_frame
	_audio().clear_sfx_log()
	_tap(KEY_E)
	await _hold(0.1)
	_log("market panel=%s" % _main._active_panel)
	_check_sfx_contains("panel_open")
	var money_before: int = _main._world.money
	_audio().clear_sfx_log()
	_tap(KEY_E)
	await _hold(0.12)
	_log("sell money %s -> %s cue=%s msg=%s" % [
		money_before, _main._world.money, _main._world.last_audio_cue, _main._message])
	if _main._world.money > money_before:
		_check_sfx_contains("sell")
	else:
		_check_no_sfx("sell", "sell-failed")


func _forage_success() -> void:
	_stand("Forage_Bamboo_01")
	await get_tree().physics_frame
	_audio().clear_sfx_log()
	var wild_before: int = _main._world.basket.wild_goods
	_tap(KEY_E)
	await _hold(0.12)
	_log("forage wild %s -> %s cue=%s" % [wild_before, _main._world.basket.wild_goods, _main._world.last_audio_cue])
	if _main._world.basket.wild_goods > wild_before:
		_check_sfx_contains("forage")
	else:
		_check_no_sfx("forage", "forage-failed")


func _well_success() -> void:
	_stand("Well")
	await get_tree().physics_frame
	if _main._world.plots[0].crop_index < 0:
		_log("well skip, nothing planted")
		return
	_main._world.plots[0].watered = false
	_audio().clear_sfx_log()
	_tap(KEY_E)
	await _hold(0.12)
	_log("well cue=%s msg=%s" % [_main._world.last_audio_cue, _main._message])
	if _main._world.last_audio_cue == FarmWorld.AudioCue.WATER_FIELD:
		_check_sfx_contains("well")
	else:
		_check_no_sfx("well", "well-no-need")


func _wrong_overnight() -> void:
	var centers: Array = _main._world.plot_centers
	_player().global_position = centers[0]
	_router().cooldown_left = 10.0
	await get_tree().physics_frame
	var day_before: int = _main._world.day
	_audio().clear_sfx_log()
	_tap(KEY_T)
	await _hold(0.12)
	_log("wrong overnight day %s -> %s msg=%s" % [day_before, _main._world.day, _main._message])
	_check_no_sfx("overnight", "wrong-place")
	_check_no_sfx("deny_stamina", "wrong-place")


func _pickle_and_repair_if_possible() -> void:
	_stand("HouseDoor")
	await get_tree().physics_frame
	_tap(KEY_E)
	await _hold(0.1)
	if _main._world.basket.fresh_count(2) < 2:
		_main._world.basket.add_fresh(2, 2 - _main._world.basket.fresh_count(2), 0)
	_move_yard_cursor_to_fresh(2)
	_audio().clear_sfx_log()
	_tap(KEY_P)
	await _hold(0.12)
	_log("pickle cue=%s msg=%s" % [_main._world.last_audio_cue, _main._message])
	if _main._world.last_audio_cue == FarmWorld.AudioCue.PICKLE:
		_check_sfx_contains("pickle")
		await _shot("026-08b-pickle-success")
	else:
		_check_no_sfx("pickle", "pickle-failed")
	var money_saved: int = _main._world.money
	_main._world.money = 0
	_audio().clear_sfx_log()
	_tap(KEY_U)
	await _hold(0.12)
	_log("repair-no-money cue=%s msg=%s" % [_main._world.last_audio_cue, _main._message])
	_check_no_sfx("repair", "no-money")
	_check_no_sfx("deny_stamina", "repair-no-money")
	_main._world.money = maxi(money_saved, 200)
	_audio().clear_sfx_log()
	_tap(KEY_U)
	await _hold(0.12)
	_log("repair cue=%s stage=%s msg=%s" % [_main._world.last_audio_cue, _main._world.house_stage, _main._message])
	if _main._world.last_audio_cue == FarmWorld.AudioCue.REPAIR:
		_check_sfx_contains("repair")
	_tap(KEY_ESCAPE)
	await _hold(0.1)


func _move_yard_cursor_to_fresh(crop_index: int) -> void:
	var rows: Array = _main._yard_rows()
	for index in range(rows.size()):
		var row: Dictionary = rows[index]
		if str(row.get("kind", "")) == "crop" and int(row.get("crop_index", -1)) == crop_index and not bool(row.get("wilted", false)):
			_main._panel_cursor = index
			_log("yard cursor -> %s for crop %s" % [index, crop_index])
			return
	_log("yard cursor miss crop %s rows=%s" % [crop_index, rows.size()])


func _basket_full_harvest() -> void:
	if _router().current_scene_path() != MapRouterScript.SCENE_FARM:
		return
	var centers: Array = _main._world.plot_centers
	_player().global_position = centers[1]
	_router().cooldown_left = 10.0
	_main._active_panel = _main.PanelMode.NONE
	await get_tree().physics_frame
	if _main._world.plots[1].crop_index < 0:
		_main._world.money = maxi(_main._world.money, 10)
		_tap(KEY_E)
		await _hold(0.1)
	if _main._world.plots[1].crop_index < 0:
		_log("basket-full skip, plot 1 not planted")
		return
	_main._world.plots[1].days = _main._world.config.crops[_main._world.plots[1].crop_index].days
	while _main._world.basket.free_slots() > 0:
		_main._world.basket.add_fresh(2, _main._world.basket.free_slots(), 0)
	_audio().clear_sfx_log()
	_tap(KEY_E)
	await _hold(0.12)
	_log("basket-full harvest cue=%s crop=%s msg=%s" % [
		_main._world.last_audio_cue, _main._world.plots[1].crop_index, _main._message])
	_check_no_sfx("harvest", "basket-full")
	_check_no_sfx("deny_stamina", "basket-full")
	while _main._world.basket.fresh_count(2) > 2:
		_main._world.basket.take_fresh(2, 1)


func _overnight_ok() -> void:
	_stand("HouseDoor")
	await get_tree().physics_frame
	_fill_jar_for_dinner()
	_tap(KEY_E)
	await _hold(0.1)
	_log("yard before overnight T panel=%s" % _main._active_panel)
	var day_before: int = _main._world.day
	_audio().clear_sfx_log()
	_tap(KEY_T)
	await _hold(0.2)
	_check_sfx_contains("panel_close")
	_log("overnight day %s -> %s rainy=%s report=%s" % [
		day_before, _main._world.day, _main._world.is_rainy, _main._world.daily_report])
	if _main._world.day > day_before:
		_check_sfx_contains("overnight")


func _fill_jar_for_dinner() -> void:
	var need: int = _main._world.dinner_need()
	while _main._world.rice_jar_food_value() < need:
		_main._world.rice_jar.deposit_crop(2, 1)


func _try_harvest_when_ripe() -> void:
	if _router().current_scene_path() != MapRouterScript.SCENE_FARM:
		return
	var plot: FarmWorld.Plot = _main._world.plots[0]
	if plot.crop_index < 0:
		return
	var crop: CropType = _main._world.config.crops[plot.crop_index]
	if plot.days < crop.days:
		_log("harvest wait days=%s/%s" % [plot.days, crop.days])
		return
	var centers: Array = _main._world.plot_centers
	_player().global_position = centers[0]
	_router().cooldown_left = 10.0
	_main._active_panel = _main.PanelMode.NONE
	await get_tree().physics_frame
	_audio().clear_sfx_log()
	_tap(KEY_E)
	await _hold(0.12)
	_log("harvest cue=%s msg=%s" % [_main._world.last_audio_cue, _main._message])
	if _main._world.last_audio_cue == FarmWorld.AudioCue.HARVEST:
		_check_sfx_contains("harvest")
		await _shot("026-03b-harvest-success")
	else:
		_check_no_sfx("harvest", "harvest-failed")
	await _basket_full_harvest()


func _reach_market_day() -> void:
	var guard := 0
	while not _main._world.is_market_day and not _main._world.is_ended() and guard < 6:
		_stand("HouseDoor")
		await get_tree().physics_frame
		_fill_jar_for_dinner()
		_tap(KEY_T)
		await _hold(0.25)
		guard += 1
	_log("market day reached=%s day=%s" % [_main._world.is_market_day, _main._world.day])


func _force_ending() -> void:
	_main._world.house_stage = 3
	_main._world.welfare = 90.0
	_stand("HouseDoor")
	await get_tree().physics_frame
	_fill_jar_for_dinner()
	_audio().clear_sfx_log()
	_tap(KEY_T)
	await _hold(0.25)
	_log("ending shown=%s panel=%s" % [_main._world.ending_shown, _main._active_panel])


func _force_game_over() -> void:
	_main._world.welfare = 1.0
	_main._world.rice_jar.reset(_main._world.config.crops.size())
	_stand("HouseDoor")
	await get_tree().physics_frame
	_audio().clear_sfx_log()
	_tap(KEY_T)
	await _hold(0.25)
	_log("game over=%s panel=%s welfare=%s" % [
		_main._world.is_game_over, _main._active_panel, _main._world.welfare])


func _start_record() -> void:
	_record_bus = AudioServer.get_bus_index(&"Master")
	if _record_bus < 0:
		_log("record skip, no Master bus")
		return
	_record_effect = AudioEffectRecord.new()
	AudioServer.add_bus_effect(_record_bus, _record_effect)
	_record_effect.set_recording_active(true)
	_log("record start bus=%s" % _record_bus)


func _stop_record() -> void:
	if _record_effect == null:
		return
	_record_effect.set_recording_active(false)
	var wav: AudioStreamWAV = _record_effect.get_recording()
	if wav == null:
		_log("record empty")
		return
	var path := OUT_DIR + "/026-master.wav"
	var err := wav.save_to_wav(path)
	_log("record save %s err=%s" % [path, err])
	if _record_bus >= 0:
		var count := AudioServer.get_bus_effect_count(_record_bus)
		if count > 0:
			AudioServer.remove_bus_effect(_record_bus, count - 1)


func _finish() -> void:
	_stop_record()
	var path := OUT_DIR + "/026-probe-log.txt"
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string("\n".join(_lines) + "\n")
	get_tree().quit()
