## A single stat bar in the HUD.
## Drawn entirely in _draw() — no child nodes needed.
class_name StatBar
extends Control

@export var stat_name: String = "finances"
@export var label_text: String = "FIN"

var _current_value: int = 50
var _display_value: float = 50.0   ## Tweened toward _current_value.
var _tween: Tween = null
var _pulse_tween: Tween = null
var _danger_mode: bool = false

const BAR_WIDTH: float   = 80.0
const BAR_HEIGHT: float  = 7.0
const ICON_SIZE: float   = 14.0
const DANGER_THRESHOLD: int = 25


func _ready() -> void:
	custom_minimum_size = Vector2(100.0, 32.0)
	GameManager.stats_changed.connect(_on_stats_changed)
	GameManager.all_stats_changed.connect(_refresh_all)
	_refresh_value(GameManager.get_stat(stat_name))


func _refresh_all() -> void:
	_refresh_value(GameManager.get_stat(stat_name))


func _on_stats_changed(changed_stat: String, new_value: int, _old_value: int) -> void:
	if changed_stat == stat_name:
		_refresh_value(new_value)


func _refresh_value(new_val: int) -> void:
	_current_value = new_val
	if _tween:
		_tween.kill()
	_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	_tween.tween_property(self, "_display_value", float(new_val), 0.4).from(_display_value)
	_tween.tween_callback(queue_redraw)
	# Trigger redraw each step of the tween.
	_tween.tween_callback(queue_redraw)

	var was_danger: bool = _danger_mode
	_danger_mode = new_val < DANGER_THRESHOLD
	if _danger_mode and not was_danger:
		_start_pulse()
	elif not _danger_mode and was_danger:
		if _pulse_tween:
			_pulse_tween.kill()
		modulate = Color.WHITE
	queue_redraw()


func _start_pulse() -> void:
	if _pulse_tween:
		_pulse_tween.kill()
	_pulse_tween = create_tween().set_loops()
	_pulse_tween.tween_property(self, "modulate:a", 0.4, 0.5)
	_pulse_tween.tween_property(self, "modulate:a", 1.0, 0.5)


func _process(_delta: float) -> void:
	if _tween and _tween.is_running():
		queue_redraw()


func _draw() -> void:
	var stat_color: Color = GameData.STAT_COLORS.get(stat_name, Color.WHITE)
	if _danger_mode:
		stat_color = GameData.COLOR_DANGER

	# Icon.
	_draw_icon(Vector2(2.0, size.y * 0.5), stat_color)

	# Label.
	draw_string(ThemeDB.fallback_font, Vector2(ICON_SIZE + 4.0, size.y * 0.5 + 4.0),
		label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, GameData.COLOR_TEXT_SECONDARY)

	# Bar track.
	var track_x: float = ICON_SIZE + 26.0
	var track_y: float = (size.y - BAR_HEIGHT) * 0.5
	draw_rect(Rect2(Vector2(track_x, track_y), Vector2(BAR_WIDTH, BAR_HEIGHT)),
		Color(1.0, 1.0, 1.0, 0.10), true, -1.0)

	# Bar fill.
	var fill_w: float = (clampf(_display_value, 0.0, 100.0) / 100.0) * BAR_WIDTH
	if fill_w > 0.0:
		draw_rect(Rect2(Vector2(track_x, track_y), Vector2(fill_w, BAR_HEIGHT)), stat_color, true, -1.0)

	# Danger indicator.
	if _danger_mode:
		var exclaim_x: float = track_x + BAR_WIDTH + 3.0
		draw_string(ThemeDB.fallback_font, Vector2(exclaim_x, size.y * 0.5 + 4.0),
			"!", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, GameData.COLOR_DANGER)

	# Value number.
	var val_str: String = str(_current_value)
	draw_string(ThemeDB.fallback_font, Vector2(track_x + BAR_WIDTH + 10.0, size.y * 0.5 + 4.0),
		val_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, GameData.COLOR_TEXT_SECONDARY)


func _draw_icon(center: Vector2, col: Color) -> void:
	match GameData.STAT_ICONS.get(stat_name, ""):
		"coin":   _draw_coin(center, col)
		"heart":  _draw_heart(center, col)
		"brain":  _draw_brain(center, col)
		"people": _draw_people(center, col)
		_:        draw_circle(center, 5.0, col)


func _draw_coin(c: Vector2, col: Color) -> void:
	draw_circle(c, 6.0, col)
	draw_circle(c, 5.0, IsoUtils.color_shade(col, 0.85))
	draw_string(ThemeDB.fallback_font, c + Vector2(-3.0, 4.0), "$",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.05, 0.05, 0.05))


func _draw_heart(c: Vector2, col: Color) -> void:
	# Heart as two circles + diamond.
	draw_circle(c + Vector2(-3.0, -1.0), 3.5, col)
	draw_circle(c + Vector2(3.0, -1.0), 3.5, col)
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(-6.0, 1.0),
		c + Vector2(6.0, 1.0),
		c + Vector2(0.0, 8.0)
	]), col)


func _draw_brain(c: Vector2, col: Color) -> void:
	draw_circle(c, 5.5, col)
	draw_circle(c, 4.0, GameData.COLOR_HUD_BG)
	draw_arc(c, 4.0, PI * 0.1, PI * 0.9, 8, col, 1.5)


func _draw_people(c: Vector2, col: Color) -> void:
	# Two overlapping circles.
	draw_circle(c + Vector2(-3.0, 0.0), 3.5, col)
	draw_circle(c + Vector2(3.0, 0.0), 3.5, col)
	# Small body rects below.
	draw_rect(Rect2(c + Vector2(-6.0, 3.0), Vector2(5.0, 4.0)), IsoUtils.color_shade(col, 0.75))
	draw_rect(Rect2(c + Vector2(1.0, 3.0), Vector2(5.0, 4.0)), IsoUtils.color_shade(col, 0.75))
