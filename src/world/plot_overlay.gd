extends Node2D

## Draws the 15 fixed plots on the farm map. State stays on FarmWorld.
## Opening gold outlines and the grass-cell arrow are forwarded through Main.draw_plots.


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var main := get_tree().current_scene
	if main != null and main.has_method("draw_plots"):
		main.draw_plots(self)
