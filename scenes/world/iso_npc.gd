## Ambient isometric NPC with a simple patrol path.
## Drawn entirely in _draw().
class_name IsoNpc
extends Node2D

@export var start_col: float = 2.0
@export var start_row: float = 9.5
@export var path_min: float = 2.0   ## Min value on the patrol axis.
@export var path_max: float = 8.0   ## Max value on the patrol axis.
@export var patrol_col: bool = true ## True = patrol along col axis, false = along row axis.
@export var walk_speed: float = 0.012
@export var skin_tone: Color = Color("#FDBCB4")
@export var jacket_color: Color = Color("#3498db")

var depth_sort_value: float = 0.0

var _col: float = 0.0
var _row: float = 0.0
var _direction: float = 1.0   ## 1 or -1.
var _walk_phase: float = 0.0


func _ready() -> void:
	_col = start_col
	_row = start_row
	_direction = 1.0
	position = IsoUtils.grid_to_screen(_col, _row)
	depth_sort_value = IsoUtils.depth_key(_col, _row)
	# Offset walk phase so NPCs don't look synchronized.
	_walk_phase = randf() * TAU


func _process(delta: float) -> void:
	var step: float = walk_speed * 60.0 * delta
	_walk_phase += delta * 7.0

	if patrol_col:
		_col += step * _direction
		if _col >= path_max:
			_col = path_max
			_direction = -1.0
		elif _col <= path_min:
			_col = path_min
			_direction = 1.0
	else:
		_row += step * _direction
		if _row >= path_max:
			_row = path_max
			_direction = -1.0
		elif _row <= path_min:
			_row = path_min
			_direction = 1.0

	position = IsoUtils.grid_to_screen(_col, _row)
	depth_sort_value = IsoUtils.depth_key(_col, _row)
	queue_redraw()


func _draw() -> void:
	var leg_swing: float = sin(_walk_phase) * 2.5

	# Legs.
	draw_line(Vector2(-2.0, 6.0), Vector2(-2.0 + leg_swing, 11.0), IsoUtils.color_shade(jacket_color, 0.55), 2.0)
	draw_line(Vector2(2.0, 6.0), Vector2(2.0 - leg_swing, 11.0), IsoUtils.color_shade(jacket_color, 0.55), 2.0)

	# Body.
	draw_rect(Rect2(Vector2(-3.0, -2.0), Vector2(6.0, 8.0)), jacket_color)

	# Head.
	draw_circle(Vector2(0.0, -7.0), 4.0, skin_tone)
