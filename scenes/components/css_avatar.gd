## Procedurally drawn avatar card for character creation.
## Draws a simple face + selection state in _draw().
class_name CssAvatar
extends Control

signal avatar_selected(index: int)

@export var avatar_index: int = 0
var is_selected: bool = false

var _skin_tone: Color  = Color("#FDBCB4")
var _hair_color: Color = Color("#5a3825")
var _shirt_color: Color = Color("#3a86ff")

const CARD_SIZE: Vector2 = Vector2(72.0, 86.0)


func _ready() -> void:
	custom_minimum_size = CARD_SIZE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_load_avatar_data()
	gui_input.connect(_on_gui_input)


func _load_avatar_data() -> void:
	var data: Array = GameData.AVATAR_DATA
	if avatar_index >= 0 and avatar_index < data.size():
		_skin_tone   = data[avatar_index]["skin_tone"]
		_hair_color  = data[avatar_index]["hair_color"]
		_shirt_color = data[avatar_index]["shirt_color"]


func select() -> void:
	is_selected = true
	var tween: Tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(self, "scale", Vector2(1.1, 1.1), 0.15)
	queue_redraw()


func deselect() -> void:
	is_selected = false
	var tween: Tween = create_tween().set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.15)
	queue_redraw()


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mbe: InputEventMouseButton = event as InputEventMouseButton
		if mbe.pressed and mbe.button_index == MOUSE_BUTTON_LEFT:
			avatar_selected.emit(avatar_index)
	elif event is InputEventScreenTouch:
		var ste: InputEventScreenTouch = event as InputEventScreenTouch
		if ste.pressed:
			avatar_selected.emit(avatar_index)


func _draw() -> void:
	var card_rect: Rect2 = Rect2(Vector2.ZERO, CARD_SIZE)
	var center: Vector2  = CARD_SIZE * 0.5

	# Card background.
	if is_selected:
		draw_rect(card_rect, Color(0.961, 0.784, 0.259, 0.15))
		_draw_rounded_border(card_rect, GameData.COLOR_GOLD, 2.0, 8.0)
	else:
		draw_rect(card_rect, Color(1.0, 1.0, 1.0, 0.07))
		_draw_rounded_border(card_rect, Color(1.0, 1.0, 1.0, 0.10), 1.0, 8.0)

	# Face position — upper-center of card.
	var face_center: Vector2 = Vector2(center.x, 28.0)
	_draw_face(face_center)

	# Shirt body below face.
	draw_rect(Rect2(face_center + Vector2(-8.0, 14.0), Vector2(16.0, 14.0)), _shirt_color)


func _draw_face(c: Vector2) -> void:
	# Face circle.
	draw_circle(c, 18.0, _skin_tone)
	# Eyes.
	draw_circle(c + Vector2(-5.0, -3.0), 2.0, Color("#2d1a0e"))
	draw_circle(c + Vector2(5.0, -3.0), 2.0, Color("#2d1a0e"))
	# Smile.
	draw_arc(c + Vector2(0.0, 0.0), 6.0, 0.2, PI - 0.2, 10, Color("#2d1a0e"), 1.5)
	# Hair.
	draw_arc(c, 18.0, PI + 0.4, TAU - 0.4, 16, _hair_color, 7.0)


func _draw_rounded_border(r: Rect2, col: Color, width: float, _radius: float) -> void:
	var pts: PackedVector2Array = PackedVector2Array([
		r.position,
		r.position + Vector2(r.size.x, 0),
		r.position + r.size,
		r.position + Vector2(0, r.size.y),
		r.position
	])
	draw_polyline(pts, col, width)
