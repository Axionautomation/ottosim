## Small Control that draws an up or down triangle arrow.
## delta > 0 = green up arrow, delta < 0 = red down arrow, 0 = dash.
extends Control


func _draw() -> void:
	var delta: int = get_meta("delta", 0)
	var center: Vector2 = size * 0.5
	if delta > 0:
		# Green up triangle.
		draw_colored_polygon(PackedVector2Array([
			center + Vector2(0.0, -6.0),
			center + Vector2(6.0, 4.0),
			center + Vector2(-6.0, 4.0)
		]), GameData.COLOR_SUCCESS)
	elif delta < 0:
		# Red down triangle.
		draw_colored_polygon(PackedVector2Array([
			center + Vector2(0.0, 6.0),
			center + Vector2(6.0, -4.0),
			center + Vector2(-6.0, -4.0)
		]), GameData.COLOR_DANGER)
	else:
		# Neutral dash.
		draw_line(center + Vector2(-5.0, 0.0), center + Vector2(5.0, 0.0),
			GameData.COLOR_TEXT_SECONDARY, 2.0)
