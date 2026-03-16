## Isometric tree drawn entirely in _draw().
## Parameterized by scale and color variation.
class_name IsoTree
extends Node2D

@export var tree_scale: float = 1.0
@export var col: float = 0.0
@export var row: float = 0.0

var depth_sort_value: float = 0.0

## Slight random color variation per tree (set in _ready).
var _canopy_outer: Color = Color("#2a6a1a")
var _canopy_mid: Color   = Color("#3a8a2a")
var _canopy_inner: Color = Color("#5aaa3a")


func _ready() -> void:
	depth_sort_value = IsoUtils.depth_key(col, row)
	# Small random variation so trees don't look identical.
	var variation: float = randf_range(-0.05, 0.05)
	_canopy_outer = Color(0.16 + variation, 0.42 + variation, 0.10 + variation)
	_canopy_mid   = Color(0.23 + variation, 0.54 + variation, 0.16 + variation)
	_canopy_inner = Color(0.35 + variation, 0.67 + variation, 0.23 + variation)


func _draw() -> void:
	var s: float = tree_scale
	# Shadow.
	draw_ellipse_fill(Vector2(0.0, 4.0 * s), Vector2(10.0 * s, 5.0 * s), Color(0.08, 0.16, 0.04, 0.18))
	# Trunk.
	var trunk_rect: Rect2 = Rect2(Vector2(-2.0 * s, -4.0 * s), Vector2(4.0 * s, 10.0 * s))
	draw_rect(trunk_rect, Color(0.545, 0.412, 0.078))
	# Right edge shadow on trunk.
	draw_rect(Rect2(trunk_rect.position + Vector2(trunk_rect.size.x * 0.6, 0.0),
		Vector2(trunk_rect.size.x * 0.4, trunk_rect.size.y)), Color(0.0, 0.0, 0.0, 0.18))
	# Canopy — 3 concentric circles for gradient effect.
	var canopy_center: Vector2 = Vector2(0.0, -12.0 * s)
	draw_circle(canopy_center, 12.0 * s, _canopy_outer)
	draw_circle(canopy_center, 9.0 * s, _canopy_mid)
	draw_circle(canopy_center, 5.5 * s, _canopy_inner)


func draw_ellipse_fill(center: Vector2, radii: Vector2, color: Color) -> void:
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in 20:
		var angle: float = float(i) * TAU / 20.0
		pts.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(pts, color)
