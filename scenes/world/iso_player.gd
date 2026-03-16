## Isometric player character drawn in _draw().
## Smooth grid-based movement: taps set a target, player glides toward it.
class_name IsoPlayer
extends Node2D

signal arrived_at_building(building_id: String)

## Current fractional grid position (updated in _process).
var grid_col: float = 10.0
var grid_row: float = 10.0
## Target grid position (set by tap).
var target_col: float = 10.0
var target_row: float = 10.0
## Set when walking toward a building.
var pending_building_id: String = ""

var depth_sort_value: float = 0.0

const MOVE_SPEED: float = 0.12  ## Lerp factor × 60fps.
const ARRIVE_THRESHOLD: float = 0.5  ## Tiles — within this = arrived.

# Avatar colors (fetched from GameManager in _ready).
var _skin_tone: Color = Color("#FDBCB4")
var _hair_color: Color = Color("#5a3825")
var _shirt_color: Color = Color("#3a86ff")

# Walk animation.
var _walk_phase: float = 0.0
var _is_moving: bool = false


func _ready() -> void:
	_refresh_avatar()
	GameManager.game_reset.connect(_on_game_reset)
	position = IsoUtils.grid_to_screen(grid_col, grid_row)
	depth_sort_value = IsoUtils.depth_key(grid_col, grid_row)


func _refresh_avatar() -> void:
	var idx: int = GameManager.player_avatar
	var avatars: Array = GameData.AVATAR_DATA
	if idx >= 0 and idx < avatars.size():
		_skin_tone  = avatars[idx]["skin_tone"]
		_hair_color = avatars[idx]["hair_color"]
		_shirt_color = avatars[idx]["shirt_color"]


func set_target(col: float, row: float, building_id: String = "") -> void:
	target_col = col
	target_row = row
	pending_building_id = building_id


func _process(delta: float) -> void:
	var factor: float = MOVE_SPEED * 60.0 * delta
	factor = minf(factor, 1.0)

	grid_col += (target_col - grid_col) * factor
	grid_row += (target_row - grid_row) * factor

	var dist: float = IsoUtils.grid_distance(
		Vector2(grid_col, grid_row),
		Vector2(target_col, target_row)
	)
	_is_moving = dist > 0.05

	if _is_moving:
		_walk_phase += delta * 8.0
	else:
		grid_col = target_col
		grid_row = target_row

	# Check arrival at a building.
	if pending_building_id != "" and dist < ARRIVE_THRESHOLD:
		var bid: String = pending_building_id
		pending_building_id = ""
		arrived_at_building.emit(bid)

	position = IsoUtils.grid_to_screen(grid_col, grid_row)
	depth_sort_value = IsoUtils.depth_key(grid_col, grid_row)
	queue_redraw()


func _draw() -> void:
	var s: float = 1.0
	# Golden halo beneath feet.
	for i: int in 4:
		draw_circle(Vector2.ZERO, float(8 - i) * 1.2, Color(0.96, 0.78, 0.26, 0.04 * float(4 - i)))

	# Legs with walk animation.
	var leg_swing: float = sin(_walk_phase) * (3.0 if _is_moving else 0.0)
	draw_line(Vector2(-2.0, 7.0), Vector2(-2.0 + leg_swing, 13.0), IsoUtils.color_shade(_shirt_color, 0.6), 2.5)
	draw_line(Vector2(2.0, 7.0), Vector2(2.0 - leg_swing, 13.0), IsoUtils.color_shade(_shirt_color, 0.6), 2.5)

	# Body.
	draw_rect(Rect2(Vector2(-4.0, -3.0), Vector2(8.0, 10.0)), _shirt_color)
	# Shadow on right of body.
	draw_rect(Rect2(Vector2(2.0, -3.0), Vector2(2.0, 10.0)), IsoUtils.color_shade(_shirt_color, 0.75))

	# Head.
	draw_circle(Vector2(0.0, -9.0), 5.0, _skin_tone)
	# Eyes.
	draw_circle(Vector2(-2.0, -10.0), 1.0, Color("#2d1a0e"))
	draw_circle(Vector2(2.0, -10.0), 1.0, Color("#2d1a0e"))
	# Smile.
	draw_arc(Vector2(0.0, -8.0), 2.5, 0.2, PI - 0.2, 8, Color("#2d1a0e"), 1.0)
	# Hair.
	draw_arc(Vector2(0.0, -9.0), 5.0, PI + 0.3, TAU - 0.3, 12, _hair_color, 3.5)

	# Name tag.
	var p_name: String = GameManager.player_name
	if not p_name.is_empty():
		var tag_x: float = -float(p_name.length()) * 3.0
		# Shadow.
		draw_string(ThemeDB.fallback_font, Vector2(tag_x + 1.0, -20.0), p_name,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.0, 0.0, 0.0, 0.5))
		draw_string(ThemeDB.fallback_font, Vector2(tag_x, -21.0), p_name,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)


func _on_game_reset() -> void:
	grid_col = 10.0
	grid_row = 10.0
	target_col = 10.0
	target_row = 10.0
	pending_building_id = ""
	_refresh_avatar()
