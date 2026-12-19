extends CharacterBody2D

## Pixel-map walker. Speed and input mode come from Main; portals come from the
## MapRouter Main owns. This node never looks up an Autoload.

const MAP_SIZE := Vector2(640, 400)
const CAMERA_ZOOM := 3.0
const VIEWPORT_HEIGHT := 720.0
## Matches Main.BOTTOM_HUD_HEIGHT. Farm framing keeps row 14 above this strip.
const BOTTOM_HUD_HEIGHT := 96.0
## South plantable row is map row 14. Tile spans world y [224, 240).
const SOUTH_ROW_TOP := 224.0
const SOUTH_ROW_BOTTOM := 240.0

var _main: Node = null
var _router: Node = null
var _sprite: Sprite2D
var _anim_time := 0.0
var _facing_row := 0
## Probe-only steering. Zero in normal play.
var probe_dir := Vector2.ZERO


func _ready() -> void:
	_sprite = $Sprite2D
	var camera := $Camera2D as Camera2D
	camera.zoom = Vector2(3, 3)
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(MAP_SIZE.x)
	camera.limit_bottom = int(MAP_SIZE.y)
	camera.position_smoothing_enabled = false
	camera.drag_horizontal_enabled = false
	camera.drag_vertical_enabled = false
	camera.enabled = true
	camera.make_current()
	_fit_farm_camera()


## Main hands over the input owner and the router after the map is in the tree.
func bind_input(main_node: Node, router: Node) -> void:
	_main = main_node
	_router = router
	_fit_farm_camera()


func _process(_delta: float) -> void:
	_fit_farm_camera()


func _physics_process(delta: float) -> void:
	var walking := false
	if _main != null:
		walking = _main.can_walk()
	var direction := Vector2.ZERO
	if walking:
		if probe_dir != Vector2.ZERO:
			direction = probe_dir
		else:
			if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
				direction.y -= 1.0
			if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
				direction.y += 1.0
			if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
				direction.x -= 1.0
			if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
				direction.x += 1.0
		if direction != Vector2.ZERO:
			direction = direction.normalized()
			if _main != null and _main.has_method("dismiss_opening_hints"):
				_main.dismiss_opening_hints()
	var speed := 80.0
	if _main != null:
		speed = _main.walk_speed()
	velocity = direction * speed
	move_and_slide()
	_animate(delta, direction)
	if walking and _router != null:
		_router.consider_portal(global_position)
	_fit_farm_camera()


## On the farm, keep row 14 fully above the bottom HUD whenever that row is
## inside the camera view and the player can stay on screen. Other maps keep
## the default follow camera.
func _fit_farm_camera() -> void:
	var camera := $Camera2D as Camera2D
	if camera == null:
		return
	if not _on_farm_map():
		camera.position = Vector2.ZERO
		return
	var view_h := VIEWPORT_HEIGHT / CAMERA_ZOOM
	var half_h := view_h * 0.5
	var hud_world := BOTTOM_HUD_HEIGHT / CAMERA_ZOOM
	var follow_top := clampf(global_position.y - half_h, 0.0, MAP_SIZE.y - view_h)
	var south_in_view := follow_top + view_h > SOUTH_ROW_TOP and follow_top < SOUTH_ROW_BOTTOM
	var needed_top := SOUTH_ROW_BOTTOM - (view_h - hud_world) + 1.0
	var desired_top := follow_top
	if south_in_view and follow_top < needed_top and global_position.y >= needed_top:
		desired_top = needed_top
	camera.position = Vector2(0.0, desired_top + half_h - global_position.y)


func _on_farm_map() -> bool:
	var props := get_parent()
	if props == null:
		return false
	var map := props.get_parent()
	if map == null:
		return false
	if map.scene_file_path.ends_with("map_farm_home.tscn"):
		return true
	return map.name == "FarmHome"


func _animate(delta: float, direction: Vector2) -> void:
	if _sprite == null:
		return
	if direction != Vector2.ZERO:
		if absf(direction.x) > absf(direction.y):
			_facing_row = 2 if direction.x > 0.0 else 1
		else:
			_facing_row = 0 if direction.y > 0.0 else 3
		_anim_time += delta * 8.0
		var column := int(_anim_time) % 3
		_sprite.frame = _facing_row * 3 + column
	else:
		_anim_time = 0.0
		_sprite.frame = _facing_row * 3 + 1
