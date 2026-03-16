## Ambient car driving along the horizontal road (row 10).
## Drawn entirely in _draw(). Loops infinitely left-to-right.
class_name IsoCar
extends Node2D

const CAR_SPEED: float = 0.025   ## Grid tiles per frame at 60fps.
const ROW: float = 10.0
const START_COL: float = -2.0
const END_COL: float = 22.0

var _car_col: float = START_COL
var depth_sort_value: float = 0.0


func _ready() -> void:
	position = IsoUtils.grid_to_screen(_car_col, ROW)
	depth_sort_value = IsoUtils.depth_key(_car_col, ROW)


func _process(delta: float) -> void:
	_car_col += CAR_SPEED * 60.0 * delta
	if _car_col > END_COL:
		_car_col = START_COL

	position = IsoUtils.grid_to_screen(_car_col, ROW)
	depth_sort_value = IsoUtils.depth_key(_car_col, ROW)
	queue_redraw()


func _draw() -> void:
	# Car body — isometric box shape.
	# Bottom face (ground contact).
	var body_w: float = 20.0
	var body_h: float = 8.0   ## Cabin height.

	# Main body parallelogram (left face + right face).
	var body_top_l: Vector2  = Vector2(-10.0, -10.0)
	var body_top_r: Vector2  = Vector2(10.0, -6.0)
	var body_bot_l: Vector2  = Vector2(-10.0, -2.0)
	var body_bot_r: Vector2  = Vector2(10.0, 2.0)

	# Left face.
	draw_colored_polygon(PackedVector2Array([body_top_l, body_bot_l, body_bot_l + Vector2(0, body_h), body_top_l + Vector2(0, body_h)]),
		Color("#c0392b"))
	# Right face.
	draw_colored_polygon(PackedVector2Array([body_top_r, body_bot_r, body_bot_r + Vector2(0, body_h), body_top_r + Vector2(0, body_h)]),
		Color("#a5311f"))
	# Top.
	draw_colored_polygon(PackedVector2Array([body_top_l, body_top_r, body_bot_r, body_bot_l]),
		Color("#e74c3c"))

	# Windshield on top face.
	draw_colored_polygon(PackedVector2Array([
		body_top_l + Vector2(4, 1), body_top_r + Vector2(-4, 1),
		body_bot_r + Vector2(-4, 1), body_bot_l + Vector2(4, 1)
	]), Color(0.7, 0.88, 1.0, 0.7))

	# 4 wheels (ellipses).
	var wheel_color: Color = Color(0.15, 0.15, 0.15)
	var wheel_rim: Color   = Color(0.7, 0.7, 0.7)
	for wx: float in [-7.0, 7.0]:
		for wy: float in [2.0, body_h + 2.0]:
			_draw_wheel(Vector2(wx, wy), wheel_color, wheel_rim)

	# Headlights.
	draw_circle(Vector2(-8.0, body_h + 1.0), 2.0, Color(1.0, 0.95, 0.7, 0.9))
	draw_circle(Vector2(8.0, body_h + 1.0), 2.0, Color(1.0, 0.95, 0.7, 0.9))


func _draw_wheel(center: Vector2, body_col: Color, rim_col: Color) -> void:
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in 12:
		var angle: float = float(i) * TAU / 12.0
		pts.append(center + Vector2(cos(angle) * 4.0, sin(angle) * 2.5))
	draw_colored_polygon(pts, body_col)
	draw_circle(center, 1.5, rim_col)
