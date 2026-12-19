extends Node

const MapRouterScript := preload("res://src/world/map_router.gd")

## Fills story 027 gaps only. Does not overwrite existing 027 screenshots.

const OUT_DIR := "/Users/lespark/项目/Duishancun/production/qa/evidence/audio-bgm"

var _main: Node
var _lines: PackedStringArray = []
var _record_effect: AudioEffectRecord
var _record_bus := -1
var _rain_chance_saved := 0.28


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
	_log_config("boot")
	await _hold(0.4)

	await _record_action_mix()
	await _capture_market_day()
	_log_config("end")
	_finish()


func _record_action_mix() -> void:
	_main._active_panel = _main.PanelMode.NONE
	var centers: Array = _main._world.plot_centers
	_player().global_position = centers[0]
	_router().cooldown_left = 10.0
	await get_tree().physics_frame
	await _record_during("027-mix-plant", func() -> void:
		_tap(KEY_E)
	, 0.45)
	_log("plant cue=%s crop=%s" % [_main._world.last_audio_cue, _main._world.plots[0].crop_index])

	await _record_during("027-mix-water", func() -> void:
		_tap(KEY_E)
	, 0.45)
	_log("water cue=%s watered=%s" % [_main._world.last_audio_cue, _main._world.plots[0].watered])

	await _goto_market()
	await _hold(0.8)
	_stand("SellPoint")
	await get_tree().physics_frame
	_tap(KEY_E)
	await _hold(0.12)
	var money_before: int = _main._world.money
	await _record_during("027-mix-sell", func() -> void:
		_tap(KEY_E)
	, 0.4)
	_log("sell money %s -> %s cue=%s" % [money_before, _main._world.money, _main._world.last_audio_cue])
	_tap(KEY_ESCAPE)
	await _hold(0.1)
	await _goto_farm_from_market()
	await _hold(0.6)

	_rain_chance_saved = _main._world.config.rain_chance
	_main._world.config.rain_chance = 1.0
	await _overnight_ok()
	_main._world.config.rain_chance = _rain_chance_saved
	_log("rain_chance restored to %s rainy=%s" % [_main._world.config.rain_chance, _main._world.is_rainy])
	await _hold(0.6)
	if _main._world.is_rainy:
		_main._world.budget.start_new_day()
		_player().global_position = centers[1]
		_router().cooldown_left = 10.0
		await get_tree().physics_frame
		await _record_during("027-mix-rain-plant", func() -> void:
			_tap(KEY_E)
		, 0.45)
		_log("rain plant cue=%s amb_peak=%s" % [
			_main._world.last_audio_cue, _audio().snapshot()["ambient_peak_db"]])


func _capture_market_day() -> void:
	if FileAccess.file_exists(OUT_DIR + "/027-21-market-day.png"):
		_log("shot skip existing 027-21-market-day")
		return
	_tap(KEY_R)
	await _wait_until(func() -> bool: return not _router().is_switching() and _main._world.day == 1, 3.0)
	await _hold(0.25)
	var guard := 0
	while not _main._world.is_market_day and not _main._world.is_ended() and guard < 6:
		await _overnight_ok()
		guard += 1
	_log("market day reached=%s day=%s" % [_main._world.is_market_day, _main._world.day])
	if not _main._world.is_market_day:
		return
	await _goto_market()
	await _hold(0.9)
	var snap: Dictionary = _audio().snapshot()
	_log("market-day bgm=%s rain=%s map=%s" % [snap["bgm"], snap["rain_playing"], snap["map_id"]])
	await _shot_new("027-21-market-day")


func _record_during(name: String, action: Callable, seconds: float) -> void:
	var path := OUT_DIR + "/" + name + ".wav"
	if FileAccess.file_exists(path):
		_log("record skip existing %s" % name)
		action.call()
		await _hold(seconds)
		return
	_start_record()
	action.call()
	var music_max := -200.0
	var sfx_max := -200.0
	var amb_max := -200.0
	var master_max := -200.0
	var left := seconds
	while left > 0.0:
		var snap: Dictionary = _audio().snapshot()
		music_max = maxf(music_max, float(snap["music_peak_db"]))
		sfx_max = maxf(sfx_max, float(snap["sfx_peak_db"]))
		amb_max = maxf(amb_max, float(snap["ambient_peak_db"]))
		master_max = maxf(master_max, _master_peak())
		await get_tree().process_frame
		left -= get_process_delta_time()
	_stop_record(name)
	_log("mix %s music_max=%.2f sfx_max=%.2f amb_max=%.2f master_max=%.2f sfx_over_music=%s sfx_over_amb=%s" % [
		name, music_max, sfx_max, amb_max, master_max, sfx_max > music_max, sfx_max > amb_max])


func _shot_new(name: String) -> void:
	var path := OUT_DIR + "/" + name + ".png"
	if FileAccess.file_exists(path):
		_log("shot skip existing %s" % name)
		return
	await get_tree().process_frame
	await get_tree().process_frame
	var image := get_viewport().get_texture().get_image()
	var err := image.save_png(path)
	_log("shot %s err=%s size=%sx%s" % [name, err, image.get_width(), image.get_height()])


func _overnight_ok() -> void:
	_stand("HouseDoor")
	await get_tree().physics_frame
	_fill_jar_for_dinner()
	_tap(KEY_E)
	await _hold(0.1)
	_tap(KEY_T)
	await _hold(0.25)
	_log("overnight day=%s rainy=%s market=%s" % [
		_main._world.day, _main._world.is_rainy, _main._world.is_market_day])


func _fill_jar_for_dinner() -> void:
	var need: int = _main._world.dinner_need()
	while _main._world.rice_jar_food_value() < need:
		_main._world.rice_jar.deposit_crop(2, 1)


func _goto_market() -> void:
	await _step_portal(MapRouterScript.SCENE_FARM, "ExitToMarket")


func _goto_farm_from_market() -> void:
	await _step_portal(MapRouterScript.SCENE_MARKET, "ExitToFarm")


func _step_portal(from_scene: String, marker_name: String) -> void:
	if _router().current_scene_path() != from_scene:
		_log("portal skip, scene is %s not %s" % [_router().current_scene_path(), from_scene])
		return
	_main._active_panel = _main.PanelMode.NONE
	var marker := _router().current_map().get_node("Zones/" + marker_name) as Node2D
	_router().cooldown_left = 0.0
	_player().global_position = marker.global_position
	var left := 2.0
	var before: String = _router().current_scene_path()
	while left > 0.0 and _router().current_scene_path() == before:
		await get_tree().physics_frame
		left -= get_physics_process_delta_time()
	await _wait_until(func() -> bool: return not _router().is_switching(), 2.0)
	_log("portal now %s day=%s" % [_router().current_scene_path(), _main._world.day])


func _router():
	return _main._router


func _audio():
	return _main._audio


func _player() -> CharacterBody2D:
	return _router().player()


func _log(line: String) -> void:
	_lines.append(line)
	print("AUDIO_GAP ", line)


func _log_config(label: String) -> void:
	var cfg = _main._world.config
	_log("config %s rain_chance=%s rain_from_day=%s stamina_max=%s" % [
		label, cfg.rain_chance, cfg.rain_from_day, cfg.stamina_max])


func _master_peak() -> float:
	var index := AudioServer.get_bus_index(&"Master")
	if index < 0:
		return -80.0
	return AudioServer.get_bus_peak_volume_left_db(index, 0)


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


func _start_record() -> void:
	_record_bus = AudioServer.get_bus_index(&"Master")
	if _record_bus < 0:
		_log("record skip, no Master bus")
		return
	_record_effect = AudioEffectRecord.new()
	AudioServer.add_bus_effect(_record_bus, _record_effect)
	_record_effect.set_recording_active(true)


func _stop_record(name: String) -> void:
	if _record_effect == null:
		return
	_record_effect.set_recording_active(false)
	var wav: AudioStreamWAV = _record_effect.get_recording()
	if wav == null:
		_log("record empty %s" % name)
		return
	var path := OUT_DIR + "/" + name + ".wav"
	var err := wav.save_to_wav(path)
	_log("record save %s err=%s" % [path, err])
	if _record_bus >= 0:
		var count := AudioServer.get_bus_effect_count(_record_bus)
		if count > 0:
			AudioServer.remove_bus_effect(_record_bus, count - 1)
	_record_effect = null


func _finish() -> void:
	var path := OUT_DIR + "/027-gap-log.txt"
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string("\n".join(_lines) + "\n")
	get_tree().quit()
