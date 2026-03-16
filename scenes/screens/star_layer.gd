## Simple star field drawn in _draw(). Used by character_creation.gd.
extends Node2D


func _draw() -> void:
	var positions: Array = get_meta("positions", [])
	var alphas: Array    = get_meta("alphas", [])
	for i: int in positions.size():
		draw_circle(positions[i], 1.2, Color(1.0, 1.0, 1.0, alphas[i]))
