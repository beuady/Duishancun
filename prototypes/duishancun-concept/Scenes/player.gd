extends CharacterBody2D

@export var speed: float = 80.0

@onready var sprite: Sprite2D = $Sprite2D

var _anim_time: float = 0.0
var _facing_row: int = 0


func _physics_process(delta: float) -> void:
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
