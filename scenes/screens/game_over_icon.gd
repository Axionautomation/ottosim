## Procedurally drawn icon for game over screen based on the fail reason.
extends Control


func _draw() -> void:
	var reason: String = get_meta("reason", "")
	var center: Vector2 = size * 0.5

	match reason:
		"finances":
			# Gold coin with "$".
			draw_circle(center, 30.0, GameData.COLOR_GOLD)
			draw_circle(center, 26.0, IsoUtils.color_shade(GameData.COLOR_GOLD, 0.85))
			draw_string(ThemeDB.fallback_font, center + Vector2(-10.0, 12.0), "$",
				HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color(0.1, 0.05, 0.0))
		"health":
			# Heart shape.
			var col: Color = GameData.COLOR_DANGER
			draw_circle(center + Vector2(-14.0, -6.0), 18.0, col)
			draw_circle(center + Vector2(14.0, -6.0), 18.0, col)
			draw_colored_polygon(PackedVector2Array([
				center + Vector2(-30.0, 4.0),
				center + Vector2(30.0, 4.0),
				center + Vector2(0.0, 32.0)
			]), col)
		"mental":
			# Circle with sad face.
			draw_circle(center, 30.0, Color(0.6, 0.4, 0.7, 0.9))
			draw_circle(center + Vector2(-10.0, -6.0), 4.0, Color(0.1, 0.05, 0.1))
			draw_circle(center + Vector2(10.0, -6.0), 4.0, Color(0.1, 0.05, 0.1))
			# Frown.
			draw_arc(center + Vector2(0.0, 14.0), 10.0, PI + 0.3, TAU - 0.3, 12,
				Color(0.1, 0.05, 0.1), 2.5)
		"relationships":
			# Two overlapping circles.
			var col2: Color = GameData.COLOR_SOFT_BLUE
			draw_circle(center + Vector2(-14.0, 0.0), 22.0, col2)
			draw_circle(center + Vector2(14.0, 0.0), 22.0, Color(col2.r, col2.g, col2.b, 0.7))
		_:
			draw_circle(center, 28.0, GameData.COLOR_DANGER)
