class_name AudioDirector
extends Node

## Plays map BGM, shared rain, map beds and one-shot cues.
## Reads map, weather, panel and action results. Does not decide gameplay.

const MapRouterScript := preload("res://src/world/map_router.gd")

const BUS_MUSIC := &"Music"
const BUS_SFX := &"SFX"
const BUS_AMBIENT := &"Ambient"

const BGM_PATHS := {
	"farm_clear": "res://assets/audio/bgm_farm_clear.ogg",
	"farm_rain": "res://assets/audio/bgm_farm_rain.ogg",
	"market_clear": "res://assets/audio/bgm_market_clear.ogg",
	"market_rain": "res://assets/audio/bgm_market_rain.ogg",
	"mountain_clear": "res://assets/audio/bgm_mountain_clear.ogg",
	"mountain_rain": "res://assets/audio/bgm_mountain_rain.ogg",
}
const AMB_PATHS := {
	"farm": "res://assets/audio/amb_map_farm_loop.ogg",
	"market": "res://assets/audio/amb_map_market_loop.ogg",
	"mountain": "res://assets/audio/amb_map_mountain_loop.ogg",
}
const RAIN_PATH := "res://assets/audio/amb_weather_rain_loop.ogg"
const SFX_PATHS := {
	"plant": ["res://assets/audio/sfx_farm_plant_01.wav", "res://assets/audio/sfx_farm_plant_02.wav"],
	"water": ["res://assets/audio/sfx_farm_water_01.wav", "res://assets/audio/sfx_farm_water_02.wav"],
	"harvest": ["res://assets/audio/sfx_farm_harvest_01.wav", "res://assets/audio/sfx_farm_harvest_02.wav"],
	"well": ["res://assets/audio/sfx_farm_well.wav"],
	"forage": ["res://assets/audio/sfx_mountain_forage.wav"],
	"sell": ["res://assets/audio/sfx_market_sell.wav"],
	"pickle": ["res://assets/audio/sfx_home_pickle.wav"],
	"repair": ["res://assets/audio/sfx_home_repair.wav"],
	"overnight": ["res://assets/audio/sfx_day_overnight.wav"],
	"deny_stamina": ["res://assets/audio/sfx_stamina_deny.wav"],
	"restart": ["res://assets/audio/sfx_day_restart.wav"],
	"panel_open": ["res://assets/audio/sfx_ui_panel_open.wav"],
	"panel_close": ["res://assets/audio/sfx_ui_panel_close.wav"],
	"map_change": ["res://assets/audio/sfx_map_change.wav"],
	"end_win": ["res://assets/audio/sfx_end_win.wav"],
	"end_fail": ["res://assets/audio/sfx_end_fail.wav"],
}

const SILENT_DB := -80.0
const SFX_POOL_SIZE := 6
## Bible: Master true peak stays at or below -1 dBTP, with a limiter and no clip.
const MASTER_CEILING_DB := -1.0

var _config: GameConfig
var _bgm_players: Array[AudioStreamPlayer] = []
var _amb_players: Array[AudioStreamPlayer] = []
var _rain_player: AudioStreamPlayer
var _sfx_pool: Array[AudioStreamPlayer] = []
var _bgm_index := 0
var _amb_index := 0
var _bgm_tween: Tween
var _amb_tween: Tween
var _current_bgm := ""
var _current_amb := ""
var _map_id := "farm"
var _is_rainy := false
var _panel_open := false
var _outcome_hold := false
var _overnight_hold := false
var _bgm_stopped := true
var _variant_cursor: Dictionary = {}
var _last_sfx := ""
var _last_sfx_path := ""
var _sfx_log: PackedStringArray = []
var _streams: Dictionary = {}


## Builds players and applies bus levels from `config`.
func boot(config: GameConfig) -> void:
	_config = config
	_ensure_buses()
	_ensure_master_limiter()
	_apply_bus_volumes()
	for _i in 2:
		_bgm_players.append(_make_player(BUS_MUSIC))
		_amb_players.append(_make_player(BUS_AMBIENT))
	_rain_player = _make_player(BUS_AMBIENT)
	_rain_player.volume_db = _config.audio_rain_volume_db
	for _i in SFX_POOL_SIZE:
		_sfx_pool.append(_make_player(BUS_SFX))
	_preload_streams()


## Day-1 farm, always clear. Used after boot and after a real restart.
func start_run(is_rainy: bool) -> void:
	_outcome_hold = false
	_overnight_hold = false
	_panel_open = false
	_restore_music_bus()
	_map_id = "farm"
	_is_rainy = is_rainy
	_play_bgm(_bgm_key(_map_id, _is_rainy), false)
	_play_amb(_map_id, false)
	_sync_rain(_is_rainy, false)


## Portal arrival: short cue, then crossfade map BGM and bed. Rain keeps going.
func arrive_map(scene_path: String, is_rainy: bool) -> void:
	if _outcome_hold:
		return
	play_sfx("map_change")
	_map_id = _map_id_for(scene_path)
	_is_rainy = is_rainy
	_play_bgm(_bgm_key(_map_id, _is_rainy), true)
	_play_amb(_map_id, true)
	_sync_rain(_is_rainy, true)


## Weather follows `is_rainy` at the same moment as sky and rain streaks.
func sync_weather(is_rainy: bool) -> void:
	if _outcome_hold or _overnight_hold:
		_is_rainy = is_rainy
		return
	if is_rainy == _is_rainy and _current_bgm == _bgm_key(_map_id, is_rainy):
		_sync_rain(is_rainy, true)
		return
	_is_rainy = is_rainy
	_play_bgm(_bgm_key(_map_id, _is_rainy), true)
	_sync_rain(_is_rainy, true)


## Yard or market panel: keep the current track, duck Music, play the open cue.
func on_panel_opened() -> void:
	_panel_open = true
	_duck_music_bus()
	play_sfx("panel_open")


## Esc / Q, and yard T before overnight. Restore Music.
func on_panel_closed() -> void:
	if not _panel_open:
		return
	_panel_open = false
	_restore_music_bus()
	play_sfx("panel_close")


## Fade the current track, then play the overnight cue.
func begin_overnight() -> void:
	if _outcome_hold:
		return
	_overnight_hold = true
	_fade_out_bgm()
	play_sfx("overnight")


## After a successful overnight that did not end the run: farm track for the new day.
func after_overnight(is_rainy: bool) -> void:
	_overnight_hold = false
	if _outcome_hold:
		return
	_map_id = "farm"
	_is_rainy = is_rainy
	_play_bgm(_bgm_key(_map_id, _is_rainy), true)
	_play_amb(_map_id, true)
	_sync_rain(_is_rainy, true)


## Win or fail panel: stop BGM and beds, play the short close, no battle sting.
func on_outcome(won: bool) -> void:
	_outcome_hold = true
	_overnight_hold = false
	_panel_open = false
	_restore_music_bus()
	_stop_music_and_beds()
	play_sfx("end_win" if won else "end_fail")


## Restart cue only. Caller then reloads the farm and calls [method start_run].
func on_restart() -> void:
	play_sfx("restart")
	_outcome_hold = false
	_overnight_hold = false
	_panel_open = false
	_restore_music_bus()
	_stop_music_and_beds()


## Plays a world cue from [member FarmWorld.last_audio_cue]. NONE is silent.
func play_world_cue(cue: int) -> void:
	match cue:
		FarmWorld.AudioCue.PLANT:
			play_sfx("plant")
		FarmWorld.AudioCue.WATER_PLOT:
			play_sfx("water")
		FarmWorld.AudioCue.HARVEST:
			play_sfx("harvest")
		FarmWorld.AudioCue.WATER_FIELD:
			play_sfx("well")
		FarmWorld.AudioCue.FORAGE:
			play_sfx("forage")
		FarmWorld.AudioCue.SELL:
			play_sfx("sell")
		FarmWorld.AudioCue.PICKLE:
			play_sfx("pickle")
		FarmWorld.AudioCue.REPAIR:
			play_sfx("repair")
		FarmWorld.AudioCue.DENY_STAMINA:
			play_sfx("deny_stamina")
		_:
			pass


## One-shot on the SFX bus. Unknown ids are ignored.
func play_sfx(sfx_id: String) -> void:
	if not SFX_PATHS.has(sfx_id):
		return
	var paths: Array = SFX_PATHS[sfx_id]
	var cursor := int(_variant_cursor.get(sfx_id, 0))
	var path: String = paths[cursor % paths.size()]
	_variant_cursor[sfx_id] = cursor + 1
	var stream: AudioStream = _streams.get(path)
	if stream == null:
		stream = load(path) as AudioStream
		_streams[path] = stream
	if stream == null:
		push_error("AudioDirector: missing %s" % path)
		return
	var player := _free_sfx_player()
	player.stream = stream
	player.volume_db = 0.0
	player.play()
	_last_sfx = sfx_id
	_last_sfx_path = path
	_sfx_log.append(sfx_id)


## Probe snapshot: current streams, rain, duck, peaks and the SFX log.
func snapshot() -> Dictionary:
	var rain_path := ""
	if _rain_player != null and _rain_player.playing and _rain_player.stream != null:
		rain_path = _rain_player.stream.resource_path
	return {
		"bgm": _current_bgm,
		"bgm_path": BGM_PATHS.get(_current_bgm, ""),
		"amb": _current_amb,
		"amb_path": AMB_PATHS.get(_current_amb, ""),
		"rain_playing": _rain_player != null and _rain_player.playing,
		"rain_path": rain_path,
		"map_id": _map_id,
		"is_rainy": _is_rainy,
		"panel_open": _panel_open,
		"outcome_hold": _outcome_hold,
		"bgm_stopped": _bgm_stopped,
		"last_sfx": _last_sfx,
		"last_sfx_path": _last_sfx_path,
		"sfx_log": Array(_sfx_log),
		"music_peak_db": _bus_peak(BUS_MUSIC),
		"sfx_peak_db": _bus_peak(BUS_SFX),
		"ambient_peak_db": _bus_peak(BUS_AMBIENT),
		"music_bus_db": _bus_volume(BUS_MUSIC),
	}


func clear_sfx_log() -> void:
	_sfx_log.clear()
	_last_sfx = ""
	_last_sfx_path = ""


func _make_player(bus: StringName) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = bus
	add_child(player)
	return player


func _preload_streams() -> void:
	for path in BGM_PATHS.values():
		_streams[path] = load(path)
	for path in AMB_PATHS.values():
		_streams[path] = load(path)
	_streams[RAIN_PATH] = load(RAIN_PATH)
	for paths in SFX_PATHS.values():
		for path in paths:
			_streams[path] = load(path)


func _ensure_buses() -> void:
	_ensure_bus(BUS_MUSIC)
	_ensure_bus(BUS_SFX)
	_ensure_bus(BUS_AMBIENT)


func _ensure_bus(bus_name: StringName) -> void:
	if AudioServer.get_bus_index(bus_name) >= 0:
		return
	AudioServer.add_bus()
	var index := AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, bus_name)
	AudioServer.set_bus_send(index, &"Master")


## Caps Master so summed BGM, beds and cues cannot clip at 0 dBFS.
func _ensure_master_limiter() -> void:
	var master := AudioServer.get_bus_index(&"Master")
	if master < 0:
		return
	for i in AudioServer.get_bus_effect_count(master):
		if AudioServer.get_bus_effect(master, i) is AudioEffectHardLimiter:
			return
	var limiter := AudioEffectHardLimiter.new()
	limiter.ceiling_db = MASTER_CEILING_DB
	limiter.pre_gain_db = 0.0
	AudioServer.add_bus_effect(master, limiter)


func _apply_bus_volumes() -> void:
	_set_bus_volume(BUS_MUSIC, _config.audio_music_volume_db)
	_set_bus_volume(BUS_SFX, _config.audio_sfx_volume_db)
	_set_bus_volume(BUS_AMBIENT, _config.audio_ambient_volume_db)


func _duck_music_bus() -> void:
	_set_bus_volume(BUS_MUSIC, _config.audio_music_volume_db - _config.audio_panel_duck_db)


func _restore_music_bus() -> void:
	_set_bus_volume(BUS_MUSIC, _config.audio_music_volume_db)


func _play_bgm(key: String, fade: bool) -> void:
	if _outcome_hold:
		return
	if key == _current_bgm and not _bgm_stopped and _bgm_players[_bgm_index].playing:
		return
	var path: String = BGM_PATHS[key]
	var stream: AudioStream = _streams.get(path)
	if stream == null:
		stream = load(path) as AudioStream
		_streams[path] = stream
	var next := 1 - _bgm_index
	var incoming := _bgm_players[next]
	var outgoing := _bgm_players[_bgm_index]
	incoming.stream = stream
	incoming.volume_db = SILENT_DB if fade and outgoing.playing else 0.0
	incoming.play()
	_kill_tween(_bgm_tween)
	if fade and outgoing.playing:
		_bgm_tween = create_tween()
		_bgm_tween.set_parallel(true)
		_bgm_tween.tween_property(incoming, "volume_db", 0.0, _config.audio_crossfade_seconds)
		_bgm_tween.tween_property(outgoing, "volume_db", SILENT_DB, _config.audio_crossfade_seconds)
		_bgm_tween.chain().tween_callback(outgoing.stop)
	else:
		outgoing.stop()
		incoming.volume_db = 0.0
	_bgm_index = next
	_current_bgm = key
	_bgm_stopped = false


func _play_amb(map_id: String, fade: bool) -> void:
	if _outcome_hold:
		return
	if map_id == _current_amb and _amb_players[_amb_index].playing:
		return
	var path: String = AMB_PATHS[map_id]
	var stream: AudioStream = _streams.get(path)
	if stream == null:
		stream = load(path) as AudioStream
		_streams[path] = stream
	var next := 1 - _amb_index
	var incoming := _amb_players[next]
	var outgoing := _amb_players[_amb_index]
	incoming.stream = stream
	incoming.volume_db = SILENT_DB if fade and outgoing.playing else 0.0
	incoming.play()
	_kill_tween(_amb_tween)
	if fade and outgoing.playing:
		_amb_tween = create_tween()
		_amb_tween.set_parallel(true)
		_amb_tween.tween_property(incoming, "volume_db", 0.0, _config.audio_crossfade_seconds)
		_amb_tween.tween_property(outgoing, "volume_db", SILENT_DB, _config.audio_crossfade_seconds)
		_amb_tween.chain().tween_callback(outgoing.stop)
	else:
		outgoing.stop()
		incoming.volume_db = 0.0
	_amb_index = next
	_current_amb = map_id


func _sync_rain(is_rainy: bool, keep_if_playing: bool) -> void:
	if _outcome_hold:
		_rain_player.stop()
		return
	if is_rainy:
		if keep_if_playing and _rain_player.playing:
			return
		var stream: AudioStream = _streams.get(RAIN_PATH)
		if stream == null:
			stream = load(RAIN_PATH) as AudioStream
			_streams[RAIN_PATH] = stream
		_rain_player.stream = stream
		_rain_player.volume_db = _config.audio_rain_volume_db
		if not _rain_player.playing:
			_rain_player.play()
	else:
		_rain_player.stop()


func _fade_out_bgm() -> void:
	var outgoing := _bgm_players[_bgm_index]
	_kill_tween(_bgm_tween)
	if outgoing.playing:
		_bgm_tween = create_tween()
		_bgm_tween.tween_property(outgoing, "volume_db", SILENT_DB, minf(0.35, _config.audio_crossfade_seconds))
		_bgm_tween.tween_callback(outgoing.stop)
	_bgm_stopped = true
	_current_bgm = ""


func _stop_music_and_beds() -> void:
	_kill_tween(_bgm_tween)
	_kill_tween(_amb_tween)
	for player in _bgm_players:
		player.stop()
		player.volume_db = 0.0
	for player in _amb_players:
		player.stop()
		player.volume_db = 0.0
	_rain_player.stop()
	_current_bgm = ""
	_current_amb = ""
	_bgm_stopped = true


func _free_sfx_player() -> AudioStreamPlayer:
	for player in _sfx_pool:
		if not player.playing:
			return player
	return _sfx_pool[0]


func _bgm_key(map_id: String, is_rainy: bool) -> String:
	return "%s_%s" % [map_id, "rain" if is_rainy else "clear"]


func _map_id_for(scene_path: String) -> String:
	if scene_path == MapRouterScript.SCENE_MARKET:
		return "market"
	if scene_path == MapRouterScript.SCENE_MOUNTAIN:
		return "mountain"
	return "farm"


func _kill_tween(tween: Tween) -> void:
	if tween != null and tween.is_valid():
		tween.kill()


func _set_bus_volume(bus_name: StringName, volume_db: float) -> void:
	var index := AudioServer.get_bus_index(bus_name)
	if index >= 0:
		AudioServer.set_bus_volume_db(index, volume_db)


func _bus_volume(bus_name: StringName) -> float:
	var index := AudioServer.get_bus_index(bus_name)
	if index < 0:
		return 0.0
	return AudioServer.get_bus_volume_db(index)


func _bus_peak(bus_name: StringName) -> float:
	var index := AudioServer.get_bus_index(bus_name)
	if index < 0:
		return SILENT_DB
	return AudioServer.get_bus_peak_volume_left_db(index, 0)
