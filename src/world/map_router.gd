extends Node

## Swaps the map under Main. Gameplay numbers stay on Main. This is not an Autoload.

const SCENE_FARM := "res://src/world/maps/map_farm_home.tscn"
const SCENE_MARKET := "res://src/world/maps/map_market.tscn"
const SCENE_MOUNTAIN := "res://src/world/maps/map_mountain.tscn"

const HOUSE_TEX_STAGE1 := preload("res://src/world/maps/Props/Houses/Sprites/house_01.png")
const HOUSE_TEX_STAGE2 := preload("res://src/world/maps/Props/Houses/Sprites/house_stage2_yard.png")
const HOUSE_TEX_STAGE3 := preload("res://src/world/maps/Props/Houses/Sprites/house_stage3_yard.png")
## Yard composites are 112 px wide. Left edge sits on reserved x=48, south edge on y=96.
const HOUSE_FOOT := Vector2(104.0, 96.0)

const PORTAL_RADIUS := 18.0
const PORTAL_COOLDOWN := 0.35
## House, well, market and forage markers use the same stand-on-cell radius as portals.
const MARKER_RADIUS := 18.0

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

## Yard panel (E) and overnight (T) only. Spawn and HouseUpgradeOrigin stay out.
const HOUSE_MARKERS: Array[String] = ["HouseDoor", "RiceJar", "PickleJar"]
const FORAGE_MARKERS: Array[String] = [
	"Forage_Bamboo_01", "Forage_Bamboo_02", "Forage_DryWood_01", "Forage_DryWood_02",
]
const FARM_MARKERS: Array[String] = [
	"Spawn", "HouseDoor", "HouseUpgradeOrigin", "RiceJar", "PickleJar",
	"FieldWest", "FieldEast", "Pond", "VillageGate", "Well", "ExitToMarket", "ExitToMountain",
]
const MARKET_MARKERS: Array[String] = ["Spawn", "SellPoint", "StallNorth", "StallSouth", "ExitToFarm"]
const MOUNTAIN_MARKERS: Array[String] = [
	"Spawn", "Summit", "Forage_Bamboo_01", "Forage_Bamboo_02",
	"Forage_DryWood_01", "Forage_DryWood_02", "ExitToFarm",
]

var cooldown_left := 0.0
var accepted_transitions := 0
var discarded_transitions := 0

var _main: Node = null
var _slot: Node2D = null
var _is_switching := false
var _current_scene := ""
var _pending_marker := ""
var _pending_offset := Vector2.ZERO


func _process(delta: float) -> void:
	if cooldown_left > 0.0:
		cooldown_left = maxf(0.0, cooldown_left - delta)


## Main builds the slot, then calls this once.
func boot(main_node: Node, slot: Node2D) -> void:
	_main = main_node
	_slot = slot


func current_scene_path() -> String:
	return _current_scene


func is_switching() -> bool:
	return _is_switching


func player() -> CharacterBody2D:
	var map := current_map()
	if map == null:
		return null
	return map.get_node_or_null("Props/Player") as CharacterBody2D


func player_position() -> Vector2:
	var body := player()
	if body == null:
		return Vector2.ZERO
	return body.global_position


func current_map() -> Node2D:
	if _slot == null or _slot.get_child_count() == 0:
		return null
	return _slot.get_child(0) as Node2D


func map_child_count() -> int:
	if _slot == null:
		return 0
	return _slot.get_child_count()


## Drops the call while a swap is in flight. Does not call change_scene_to_file.
func transition_to(scene_path: String, marker: String, offset: Vector2) -> void:
	if _is_switching:
		discarded_transitions += 1
		return
	_is_switching = true
	accepted_transitions += 1
	_pending_marker = marker
	_pending_offset = offset
	if _main != null and _main.has_method("begin_transition"):
		_main.begin_transition()
	call_deferred("_swap", scene_path)


## Clears the lock so R can reload the farm even mid-swap.
func force_farm() -> void:
	_is_switching = false
	cooldown_left = 0.0
	transition_to(SCENE_FARM, "Spawn", Vector2.ZERO)


func consider_portal(position: Vector2) -> void:
	if _is_switching or cooldown_left > 0.0 or _current_scene == "":
		return
	var zones := _zones()
	if zones == null:
		return
	for portal in PORTALS.get(_current_scene, []):
		var marker := zones.get_node_or_null(portal["from_marker"]) as Node2D
		if marker == null:
			continue
		if position.distance_to(marker.global_position) <= PORTAL_RADIUS:
			transition_to(portal["to_scene"], portal["to_marker"], portal["offset"])
			return


## market > mountain > house > well. Plots are resolved by FarmWorld.
func zone_at(position: Vector2) -> String:
	var zones := _zones()
	if zones == null:
		return ""
	if _near(zones, "SellPoint", position):
		return "market"
	if _near_any(zones, FORAGE_MARKERS, position):
		return "mountain"
	if _near_any(zones, HOUSE_MARKERS, position):
		return "house"
	if _near(zones, "Well", position):
		return "well"
	return ""


func marker_names() -> PackedStringArray:
	var zones := _zones()
	var names := PackedStringArray()
	if zones == null:
		return names
	for child in zones.get_children():
		if child is Marker2D:
			names.append(child.name)
	return names


func _swap(scene_path: String) -> void:
	var packed = load(scene_path)
	if not packed is PackedScene:
		push_error("MapRouter: failed to load %s" % scene_path)
		_is_switching = false
		if _main != null:
			_main.end_transition()
		return
	for child in _slot.get_children():
		_slot.remove_child(child)
		child.free()
	var map := (packed as PackedScene).instantiate() as Node2D
	if map == null:
		push_error("MapRouter: instantiate returned null for %s" % scene_path)
		_is_switching = false
		if _main != null:
			_main.end_transition()
		return
	_slot.add_child(map)
	_current_scene = scene_path
	_place_player(map)
	if scene_path == SCENE_FARM:
		_bind_farm(map)
	_apply_house_look(map)
	var body := map.get_node_or_null("Props/Player") as CharacterBody2D
	if body != null:
		body.bind_input(_main, self)
		var camera := body.get_node_or_null("Camera2D") as Camera2D
		if camera != null:
			camera.make_current()
	_is_switching = false
	cooldown_left = PORTAL_COOLDOWN
	if _main != null:
		_main.end_transition()


func _place_player(map: Node2D) -> void:
	var zones := map.get_node_or_null("Zones") as Node2D
	var body := map.get_node_or_null("Props/Player") as Node2D
	if body == null:
		push_error("MapRouter: map has no Props/Player")
		_pending_marker = ""
		_pending_offset = Vector2.ZERO
		return
	var marker: Node2D = null
	if zones != null and _pending_marker != "":
		marker = zones.get_node_or_null(_pending_marker) as Node2D
	if marker == null:
		if _pending_marker != "" and _pending_marker != "Spawn":
			push_error("MapRouter: missing marker %s, falling back to Spawn" % _pending_marker)
		if zones != null:
			marker = zones.get_node_or_null("Spawn") as Node2D
		if marker != null:
			body.global_position = marker.global_position
		_pending_marker = ""
		_pending_offset = Vector2.ZERO
		return
	body.global_position = marker.global_position + _pending_offset
	_pending_marker = ""
	_pending_offset = Vector2.ZERO


func _bind_farm(map: Node2D) -> void:
	var zones := map.get_node_or_null("Zones")
	var centers: Array[Vector2] = []
	if zones != null:
		for group_name in ["FieldWest", "FieldEast"]:
			var group := zones.get_node_or_null(group_name)
			if group == null:
				continue
			for child in group.get_children():
				if child is Marker2D:
					centers.append((child as Node2D).global_position)
	if _main != null:
		_main.bind_plot_centers(centers)
	var overlay := Node2D.new()
	overlay.name = "PlotOverlay"
	overlay.z_index = 1
	var props := map.get_node_or_null("Props") as Node2D
	if props != null:
		props.z_index = 2
	overlay.set_script(load("res://src/world/plot_overlay.gd"))
	map.add_child(overlay)


func _apply_house_look(map: Node2D) -> void:
	if map == null or _current_scene != SCENE_FARM or _main == null:
		return
	var house := map.get_node_or_null("Props/house_01_6_5") as Sprite2D
	if house == null:
		return
	## Real textures per stage. modulate stays original; stages are not tinted.
	house.modulate = Color.WHITE
	house.position = HOUSE_FOOT
	match int(_main.house_stage()):
		2:
			house.texture = HOUSE_TEX_STAGE2
			house.offset = Vector2(0.0, -32.0)
		3:
			house.texture = HOUSE_TEX_STAGE3
			house.offset = Vector2(0.0, -40.0)
		_:
			house.texture = HOUSE_TEX_STAGE1
			house.offset = Vector2(0.0, -24.0)


func _zones() -> Node:
	var map := current_map()
	if map == null:
		return null
	return map.get_node_or_null("Zones")


func _near(zones: Node, marker_name: String, position: Vector2) -> bool:
	var marker := zones.get_node_or_null(marker_name) as Node2D
	if marker == null:
		return false
	return position.distance_to(marker.global_position) <= MARKER_RADIUS


func _near_any(zones: Node, names: Array[String], position: Vector2) -> bool:
	for marker_name in names:
		if _near(zones, marker_name, position):
			return true
	return false
