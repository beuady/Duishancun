extends Node2D

## Screen-space HUD. The map camera does not scroll this layer.


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var main := get_parent().get_parent()
	if main != null and main.has_method("draw_overlay"):
		main.draw_overlay(self)
