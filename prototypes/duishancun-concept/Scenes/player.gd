extends CharacterBody2D

@export var speed: float = 80.0
@export var portal_trigger_radius: float = 18.0
@export var portal_cooldown: float = 0.35

@onready var sprite: Sprite2D = $Sprite2D

var _anim_time: float = 0.0
var _facing_row: int = 0
var _cooldown_left: float = 0.0
var _zones: Node = null
var _portals: Array = []


func _ready() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	_zones = scene.get_node_or_null("Zones")
	var router := get_node_or_null("/root/MapRouter")
	if router == null:
		return
	_portals = router.get_portals_for_scene(scene.scene_file_path)
	var spawn_pos: Variant = router.consume_pending_spawn(_zones)
	if spawn_pos is Vector2:
		global_position = spawn_pos
		_cooldown_left = portal_cooldown


func _physics_process(delta: float) -> void:
	if _cooldown_left > 0.0:
		_cooldown_left = maxf(0.0, _cooldown_left - delta)

	var dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_action_pressed("ui_up"):
		dir.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_action_pressed("ui_down"):
		dir.y += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_action_pressed("ui_left"):
		dir.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_action_pressed("ui_right"):
		dir.x += 1.0

	velocity = dir.normalized() * speed
	move_and_slide()

	if dir != Vector2.ZERO:
		if absf(dir.x) > absf(dir.y):
			_facing_row = 2 if dir.x > 0.0 else 1
		else:
			_facing_row = 0 if dir.y > 0.0 else 3
		_anim_time += delta * 8.0
		var col := int(_anim_time) % 3
		sprite.frame = _facing_row * 3 + col
	else:
		_anim_time = 0.0
		sprite.frame = _facing_row * 3 + 1

	_check_portals()


func _check_portals() -> void:
	if _cooldown_left > 0.0 or _zones == null or _portals.is_empty():
		return
	var router := get_node_or_null("/root/MapRouter")
	if router == null:
		return
	for portal in _portals:
		var marker := _zones.get_node_or_null(portal["from_marker"]) as Node2D
		if marker == null:
			continue
		if global_position.distance_to(marker.global_position) <= portal_trigger_radius:
			_cooldown_left = portal_cooldown
			router.transition_to(portal["to_scene"], portal["to_marker"], portal["offset"])
			return
