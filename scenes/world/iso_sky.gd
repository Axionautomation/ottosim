## Draws the sky gradient behind the isometric world.
extends Node2D


func _draw() -> void:
	var vp_size: Vector2 = get_viewport_rect().size
	# Draw gradient from top to bottom in horizontal strips.
	var steps: int = 32
	for i: int in steps:
		var t0: float = float(i) / float(steps)
		var t1: float = float(i + 1) / float(steps)
		var sky_strip_height: float = vp_size.y * 0.45  ## Sky takes upper 45%.
		var y0: float = t0 * sky_strip_height
		var y1: float = t1 * sky_strip_height

		var col: Color
		if t0 < 0.4:
			col = GameData.COLOR_SKY_TOP.lerp(GameData.COLOR_SKY_MID, t0 / 0.4)
		else:
			col = GameData.COLOR_SKY_MID.lerp(GameData.COLOR_SKY_BOTTOM, (t0 - 0.4) / 0.6)

		draw_colored_polygon(
			PackedVector2Array([
				Vector2(0.0, y0), Vector2(vp_size.x, y0),
				Vector2(vp_size.x, y1), Vector2(0.0, y1)
			]),
			col
		)
