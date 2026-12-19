extends Node

const MapRouterScript := preload("res://src/world/map_router.gd")

## Windowed 1280×720 mix and mute walkthrough for story 027. Runs only with --audio-listen.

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
	var ready := await _wait_until(func() -> bool:
		return _router() != null and _router().current_map() != null and not _router().is_switching() and _main._world.plot_centers.size() == 15
	, 8.0)
	_log("map ready: %s" % ready)
	if not ready:
		_finish()
		return
	_log_config("boot")
	_log_limiter()
	await _hold(0.5)
	_check_audio("opening", {"bgm": "farm_clear", "rain_playing": false, "map_id": "farm"})
	await _shot("027-01-opening-clear")
	await _record_clip("027-mix-opening", 1.2)

	await _open_yard()
	_check_audio("yard-open", {"panel_open": true, "bgm": "farm_clear"})
	_log("panel duck music_bus_db=%s" % _audio().snapshot()["music_bus_db"])
	await _shot("027-02-yard-panel")
	_tap(KEY_ESCAPE)
	await _hold(0.15)
	_log("panel restore music_bus_db=%s" % _audio().snapshot()["music_bus_db"])

	await _plant_and_measure("clear-plant")
	await _shot("027-03-plant-success")
	await _water_and_measure()
	await _stamina_deny()

	await _goto_market()
	await _hold(0.9)
	_check_audio("market-clear", {"bgm": "market_clear", "map_id": "market", "rain_playing": false})
	await _shot("027-04-market-clear")
	await _sell_and_measure()
	await _shot("027-05-market-sell")
	_tap(KEY_ESCAPE)
	await _hold(0.15)

	await _goto_farm_from_market()
	await _hold(0.9)
	_check_audio("farm-return", {"bgm": "farm_clear", "map_id": "farm"})
	await _goto_mountain()
	await _hold(0.9)
	_check_audio("mountain-clear", {"bgm": "mountain_clear", "map_id": "mountain"})
	await _shot("027-06-mountain-clear")
	await _goto_farm_from_mountain()
	await _hold(0.9)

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
	await _shot("027-07-rain-farm")
	await _record_clip("027-mix-rain-bed", 1.2)

	if _main._world.is_rainy:
		await _plant_rain_and_measure()
		var rain_path_farm: String = str(_audio().snapshot()["rain_path"])
		await _goto_market()
		await _hold(0.9)
		var rain_snap: Dictionary = _audio().snapshot()
		_check_audio("rain-market", {"bgm": "market_rain", "rain_playing": true, "map_id": "market"})
		_log("rain path farm=%s market=%s same=%s" % [
			rain_path_farm, rain_snap.get("rain_path", ""), rain_path_farm == str(rain_snap.get("rain_path", ""))])
		await _shot("027-08-rain-market")
		await _goto_farm_from_market()
		await _hold(0.9)
		await _goto_mountain()
		await _hold(0.9)
		_check_audio("rain-mountain", {"bgm": "mountain_rain", "rain_playing": true})
		await _shot("027-09-rain-mountain")
		await _goto_farm_from_mountain()
		await _hold(0.9)

	await _force_ending()
	await _shot("027-10-ending")
	_check_audio("ending", {"bgm_stopped": true, "outcome_hold": true})
	_audio().clear_sfx_log()
	_tap(KEY_R)
	await _wait_until(func() -> bool: return not _router().is_switching() and _main._world.day == 1, 3.0)
	await _hold(0.3)
	_check_sfx_contains("restart")
	_check_audio("restart-from-ending", {"bgm": "farm_clear", "rain_playing": false, "bgm_stopped": false})
	await _shot("027-11-restart-from-ending")

	await _force_game_over()
	await _shot("027-12-game-over")
	_check_audio("game-over", {"bgm_stopped": true, "outcome_hold": true})
	_audio().clear_sfx_log()
	_tap(KEY_R)
	await _wait_until(func() -> bool: return not _router().is_switching() and _main._world.day == 1, 3.0)
	await _hold(0.3)
	_check_sfx_contains("restart")
	_check_audio("restart-from-fail", {"bgm": "farm_clear", "rain_playing": false})
	await _shot("027-13-restart-from-fail")

	_tap(KEY_R)
	await _wait_until(func() -> bool: return not _router().is_switching() and _main._world.day == 1, 3.0)
	await _hold(0.2)
	_check_sfx_contains("restart")
	_log("plain R restart cue, day=%s rainy=%s bgm=%s" % [
		_main._world.day, _main._world.is_rainy, _audio().snapshot()["bgm"]])
	await _shot("027-14-plain-restart")

	await _mute_pass()
	_log_config("end")
	_finish()


func _mute_pass() -> void:
	_set_master_mute(true)
	_log("master muted=%s" % AudioServer.is_bus_mute(AudioServer.get_bus_index(&"Master")))
	await _hold(0.3)
	await _shot("027-15-muted-opening-clear")

	_main._world.config.rain_chance = 1.0
	await _overnight_ok()
	_main._world.config.rain_chance = _rain_chance_saved
	await _hold(0.6)
	_log("muted rain day=%s rainy=%s report=%s" % [
		_main._world.day, _main._world.is_rainy, _main._world.daily_report])
	await _shot("027-16-muted-rain-overnight")

	await _stamina_deny_muted()
	await _goto_market()
	await _hold(0.8)
	await _sell_success_muted()
	await _shot("027-18-muted-market-sell")
	_tap(KEY_ESCAPE)
	await _hold(0.1)
	await _goto_farm_from_market()
	await _hold(0.6)

	await _force_ending()
	await _shot("027-19-muted-ending")
	_tap(KEY_R)
	await _wait_until(func() -> bool: return not _router().is_switching() and _main._world.day == 1, 3.0)
	await _hold(0.2)
	await _force_game_over()
	await _shot("027-20-muted-game-over")
	_set_master_mute(false)
	_log("master unmuted")


func _router():
	return _main._router


func _audio():
	return _main._audio


func _player() -> CharacterBody2D:
	return _router().player()


func _log(line: String) -> void:
	_lines.append(line)
	print("AUDIO_LISTEN ", line)


func _log_config(label: String) -> void:
	var cfg = _main._world.config
	_log("config %s rain_chance=%s rain_from_day=%s stamina_max=%s music=%s sfx=%s amb=%s rain_db=%s" % [
		label, cfg.rain_chance, cfg.rain_from_day, cfg.stamina_max,
		cfg.audio_music_volume_db, cfg.audio_sfx_volume_db,
		cfg.audio_ambient_volume_db, cfg.audio_rain_volume_db])


func _log_limiter() -> void:
	var master := AudioServer.get_bus_index(&"Master")
	var found := false
	var ceiling := 0.0
	for i in AudioServer.get_bus_effect_count(master):
		var effect := AudioServer.get_bus_effect(master, i)
		if effect is AudioEffectHardLimiter:
			found = true
			ceiling = effect.ceiling_db
	_log("master limiter found=%s ceiling_db=%s effects=%s" % [
		found, ceiling, AudioServer.get_bus_effect_count(master)])


func _check_audio(label: String, expect: Dictionary) -> void:
	var snap: Dictionary = _audio().snapshot()
	var ok := true
	for key in expect.keys():
		if snap.get(key) != expect[key]:
			ok = false
			_log("MISMATCH %s %s got=%s want=%s" % [label, key, snap.get(key), expect[key]])
	_log("audio %s ok=%s snap=%s master_peak=%s" % [label, ok, snap, _master_peak()])


func _check_sfx_contains(sfx_id: String) -> void:
	var log: Array = _audio().snapshot()["sfx_log"]
	_log("sfx contains %s -> %s log=%s" % [sfx_id, log.has(sfx_id), log])


func _master_peak() -> float:
	var index := AudioServer.get_bus_index(&"Master")
	if index < 0:
		return -80.0
	return AudioServer.get_bus_peak_volume_left_db(index, 0)


func _sample_mix(label: String, seconds: float) -> void:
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
	_log("mix %s music_max=%.2f sfx_max=%.2f amb_max=%.2f master_max=%.2f sfx_over_music=%s sfx_over_amb=%s" % [
		label, music_max, sfx_max, amb_max, master_max, sfx_max > music_max, sfx_max > amb_max])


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
	var path := OUT_DIR + "/" + name + ".png"
	if FileAccess.file_exists(path):
		_log("shot skip existing %s" % name)
		return
	await get_tree().process_frame
	await get_tree().process_frame
	var image := get_viewport().get_texture().get_image()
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


func _plant_and_measure(label: String) -> void:
	_main._active_panel = _main.PanelMode.NONE
	var centers: Array = _main._world.plot_centers
	_player().global_position = centers[0]
	_router().cooldown_left = 10.0
	await get_tree().physics_frame
	_audio().clear_sfx_log()
	_tap(KEY_E)
	_check_sfx_contains("plant")
	await _sample_mix(label, 0.35)
	_log("plant crop=%s cue=%s" % [_main._world.plots[0].crop_index, _main._world.last_audio_cue])


func _water_and_measure() -> void:
	if _main._world.plots[0].watered:
		_log("water skip, plot already wet")
		return
	_audio().clear_sfx_log()
	_tap(KEY_E)
	_check_sfx_contains("water")
	await _sample_mix("clear-water", 0.35)
	_log("water watered=%s cue=%s" % [_main._world.plots[0].watered, _main._world.last_audio_cue])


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
	await _shot("027-03b-stamina-deny")
	_main._world.budget.start_new_day()


func _stamina_deny_muted() -> void:
	while _main._world.budget.stamina() > 0:
		if not _main._world.budget.try_spend(DayBudget.ACTION_PLANT):
			break
	var centers: Array = _main._world.plot_centers
	_player().global_position = centers[2]
	await get_tree().physics_frame
	_tap(KEY_E)
	await _hold(0.12)
	_log("muted stamina-deny stamina=%s msg=%s" % [_main._world.budget.stamina(), _main._message])
	await _shot("027-17-muted-stamina-deny")
	_main._world.budget.start_new_day()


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


func _sell_and_measure() -> void:
	_stand("SellPoint")
	await get_tree().physics_frame
	_audio().clear_sfx_log()
	_tap(KEY_E)
	await _hold(0.1)
	_log("market panel=%s duck=%s" % [_main._active_panel, _audio().snapshot()["music_bus_db"]])
	var money_before: int = _main._world.money
	_audio().clear_sfx_log()
	_tap(KEY_E)
	await _sample_mix("clear-sell", 0.3)
	_log("sell money %s -> %s cue=%s msg=%s" % [
		money_before, _main._world.money, _main._world.last_audio_cue, _main._message])
	if _main._world.money > money_before:
		_check_sfx_contains("sell")


func _sell_success_muted() -> void:
	_stand("SellPoint")
	await get_tree().physics_frame
	_tap(KEY_E)
	await _hold(0.1)
	var money_before: int = _main._world.money
	_tap(KEY_E)
	await _hold(0.12)
	_log("muted sell money %s -> %s msg=%s free_slots=%s" % [
		money_before, _main._world.money, _main._message, _main._world.basket.free_slots()])


func _plant_rain_and_measure() -> void:
	if _main._world.plots[1].crop_index >= 0:
		_log("rain plant skip, plot 1 already planted")
		await _sample_mix("rain-bed-only", 0.4)
		return
	_main._world.budget.start_new_day()
	var centers: Array = _main._world.plot_centers
	_player().global_position = centers[1]
	_router().cooldown_left = 10.0
	await get_tree().physics_frame
	_audio().clear_sfx_log()
	_tap(KEY_E)
	_check_sfx_contains("plant")
	await _sample_mix("rain-plant", 0.35)
	_log("rain plant crop=%s watered=%s" % [_main._world.plots[1].crop_index, _main._world.plots[1].watered])


func _overnight_ok() -> void:
	_stand("HouseDoor")
	await get_tree().physics_frame
	_fill_jar_for_dinner()
	_tap(KEY_E)
	await _hold(0.1)
	var day_before: int = _main._world.day
	_audio().clear_sfx_log()
	_tap(KEY_T)
	await _hold(0.25)
	_log("overnight day %s -> %s rainy=%s stamina=%s report=%s" % [
		day_before, _main._world.day, _main._world.is_rainy,
		_main._world.budget.stamina(), _main._world.daily_report])
	if _main._world.day > day_before:
		_check_sfx_contains("overnight")


func _fill_jar_for_dinner() -> void:
	var need: int = _main._world.dinner_need()
	while _main._world.rice_jar_food_value() < need:
		_main._world.rice_jar.deposit_crop(2, 1)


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


func _set_master_mute(muted: bool) -> void:
	var index := AudioServer.get_bus_index(&"Master")
	if index >= 0:
		AudioServer.set_bus_mute(index, muted)


func _record_clip(name: String, seconds: float) -> void:
	_start_record()
	await _hold(seconds)
	_stop_record(name)


func _start_record() -> void:
	_record_bus = AudioServer.get_bus_index(&"Master")
	if _record_bus < 0:
		_log("record skip, no Master bus")
		return
	_record_effect = AudioEffectRecord.new()
	AudioServer.add_bus_effect(_record_bus, _record_effect)
	_record_effect.set_recording_active(true)
	_log("record start bus=%s" % _record_bus)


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
	var path := OUT_DIR + "/027-probe-log.txt"
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string("\n".join(_lines) + "\n")
	get_tree().quit()
