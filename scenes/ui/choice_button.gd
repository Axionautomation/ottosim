## A single choice button inside the decision card.
## Draws its own styled background in _draw(); shows label + impact pills.
class_name ChoiceButton
extends Button

signal chosen(index: int)

var choice_index: int = 0
var choice_data: Dictionary = {}
var button_type: String = "recommended"  ## "recommended" | "alternative" | "risky"

# Colors per button type.
const COLORS: Dictionary = {
	"recommended": { "bg": Color(0.094, 0.404, 0.235, 0.9), "border": Color("#6fcf97"), "text": Color("#ffffff") },
	"alternative": { "bg": Color(1.0, 1.0, 1.0, 0.05), "border": Color(1.0, 1.0, 1.0, 0.15), "text": Color("#ffffff") },
	"risky":       { "bg": Color(0.922, 0.341, 0.341, 0.12), "border": Color("#eb5757"), "text": Color("#eb5757") }
}


func _ready() -> void:
	flat = true
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	custom_minimum_size = Vector2(0.0, 52.0)
	pressed.connect(_on_pressed)
	queue_redraw()


func setup(idx: int, data: Dictionary) -> void:
	choice_index = idx
	choice_data = data
	button_type = data.get("button_type", "alternative")
	queue_redraw()


func _on_pressed() -> void:
	# Brief scale animation.
	var tween: Tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(self, "scale", Vector2(0.97, 0.97), 0.06)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.06)
	await tween.finished

	# Handle random outcomes.
	var random_data: Variant = choice_data.get("random", null)
	if random_data != null:
		var threshold: float = random_data.get("threshold", 0.5)
		var roll: float = randf()
		var won: bool = roll >= (1.0 - threshold)
		# Show brief feedback.
		_show_random_feedback(won)
		await get_tree().create_timer(0.6).timeout
		var outcome: Dictionary = random_data["win"] if won else random_data["lose"]
		chosen.emit(choice_index)
		# Pass outcome back via GameManager.
		GameManager.apply_impacts(outcome)
		return

	chosen.emit(choice_index)


func _show_random_feedback(won: bool) -> void:
	var label: Label = Label.new()
	label.text = "Lucky!" if won else "Unlucky..."
	label.add_theme_color_override("font_color", GameData.COLOR_SUCCESS if won else GameData.COLOR_DANGER)
	label.add_theme_font_size_override("font_size", 14)
	label.position = Vector2(size.x * 0.5 - 30.0, -25.0)
	add_child(label)
	var t: Tween = create_tween()
	t.tween_property(label, "modulate:a", 0.0, 0.6)
	await t.finished
	label.queue_free()


func _draw() -> void:
	var cols: Dictionary = COLORS.get(button_type, COLORS["alternative"])
	var r: Rect2 = Rect2(Vector2.ZERO, size)

	# Background.
	draw_rect(r, cols["bg"])
	# Border.
	draw_rect(r, Color(0, 0, 0, 0), false)  # clear
	_draw_rounded_border(r, cols["border"], 2.0, 8.0)

	# Label text.
	var label_str: String = choice_data.get("label", "")
	draw_string(ThemeDB.fallback_font, Vector2(14.0, size.y * 0.5 + 5.0),
		label_str, HORIZONTAL_ALIGNMENT_LEFT, int(size.x * 0.55), 12, cols["text"])

	# Impact pills on the right.
	_draw_impact_pills()


func _draw_rounded_border(r: Rect2, col: Color, width: float, radius: float) -> void:
	# Draw 4 straight sides.
	var inset: float = radius
	draw_line(r.position + Vector2(inset, 0), r.position + Vector2(r.size.x - inset, 0), col, width)
	draw_line(r.position + Vector2(r.size.x, inset), r.position + Vector2(r.size.x, r.size.y - inset), col, width)
	draw_line(r.position + Vector2(inset, r.size.y), r.position + Vector2(r.size.x - inset, r.size.y), col, width)
	draw_line(r.position + Vector2(0, inset), r.position + Vector2(0, r.size.y - inset), col, width)


func _draw_impact_pills() -> void:
	var impacts: Dictionary = choice_data.get("impacts", {})
	if impacts.is_empty():
		return
	var pill_x: float = size.x - 14.0
	var pill_y: float = 8.0
	var sorted_keys: Array = impacts.keys()

	for stat_key: String in sorted_keys:
		var delta: int = impacts[stat_key]
		var sign_str: String = "+" if delta >= 0 else ""
		var pill_text: String = "%s%d" % [sign_str, delta]
		var pill_w: float = float(pill_text.length()) * 7.0 + 8.0
		var pill_bg: Color = Color(0.43, 0.81, 0.59, 0.25) if delta >= 0 else Color(0.92, 0.34, 0.34, 0.25)
		var pill_text_col: Color = GameData.COLOR_SUCCESS if delta >= 0 else GameData.COLOR_DANGER
		pill_x -= pill_w + 2.0
		draw_rect(Rect2(Vector2(pill_x, pill_y), Vector2(pill_w, 16.0)), pill_bg)
		draw_string(ThemeDB.fallback_font, Vector2(pill_x + 3.0, pill_y + 12.0),
			pill_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, pill_text_col)
		if pill_y + 20.0 < size.y - 8.0:
			pill_y += 18.0
		else:
			pill_y = 8.0
