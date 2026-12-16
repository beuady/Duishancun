extends Node

## Manages map-to-map transitions across the three prototype maps.

const SCENE_FARM := "res://Scenes/map_farm_home.tscn"
const SCENE_MARKET := "res://Scenes/map_market.tscn"
const SCENE_MOUNTAIN := "res://Scenes/map_mountain.tscn"

const PORTALS := {
	SCENE_FARM: [
		{
			"from_marker": "ExitToMarket",
			"to_scene": SCENE_MARKET,
			"to_marker": "ExitToFarm",
			"offset": Vector2(24.0, 0.0),
		},
		{
			"from_marker": "ExitToMountain",
			"to_scene": SCENE_MOUNTAIN,
			"to_marker": "ExitToFarm",
			"offset": Vector2(0.0, -24.0),
		},
	],
	SCENE_MARKET: [
		{
			"from_marker": "ExitToFarm",
			"to_scene": SCENE_FARM,
			"to_marker": "ExitToMarket",
			"offset": Vector2(-24.0, 0.0),
		},
	],
	SCENE_MOUNTAIN: [
		{
			"from_marker": "ExitToFarm",
			"to_scene": SCENE_FARM,
			"to_marker": "ExitToMountain",
			"offset": Vector2(0.0, 24.0),
		},
	],
}

var pending_marker: String = ""
var pending_offset: Vector2 = Vector2.ZERO
var _is_switching: bool = false


func get_portals_for_scene(scene_path: String) -> Array:
	return PORTALS.get(scene_path, [])


func transition_to(to_scene: String, to_marker: String, offset: Vector2) -> void:
	if _is_switching:
		return
	_is_switching = true
	pending_marker = to_marker
	pending_offset = offset
	call_deferred("_do_change_scene", to_scene)


func _do_change_scene(to_scene: String) -> void:
	var err := get_tree().change_scene_to_file(to_scene)
	_is_switching = false
	if err != OK:
		push_error("MapRouter: failed to load %s (err=%d)" % [to_scene, err])


func consume_pending_spawn(zones: Node) -> Variant:
	if pending_marker.is_empty() or zones == null:
		return null
	var marker := zones.get_node_or_null(pending_marker) as Node2D
	var offset := pending_offset
	pending_marker = ""
	pending_offset = Vector2.ZERO
	if marker == null:
		return null
	return marker.global_position + offset
