## Month summary screen shown after all 4 actions are used.
## Displays stat deltas (before and after decay), then advances to next month.
extends Control

var _stat_cards: Array[Control] = []


func _ready() -> void:
	anchors_preset = Control.PRESET_FULL_RECT
	_build_ui()
	_animate_cards()


func _build_ui() -> void:
	# Dark background.
	var bg: ColorRect = ColorRect.new()
	bg.anchors_preset = Control.PRESET_FULL_RECT
	bg.color = Color(0.039, 0.063, 0.094, 0.97)
	add_child(bg)

	# Center VBox.
	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 16)
	vbox.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vbox.size_flags_vertical   = Control.SIZE_SHRINK_CENTER
	vbox.anchors_preset = Control.PRESET_CENTER
	add_child(vbox)

	# Month heading.
	var heading: Label = Label.new()
	heading.text = "Month %d Complete" % GameManager.month
	heading.add_theme_font_size_override("font_size", 28)
	heading.add_theme_color_override("font_color", GameData.COLOR_GOLD)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(heading)

	# Stat change cards.
	var stat_names: Array[String] = ["finances", "health", "mental", "relationships"]
	var stat_labels: Array[String] = ["Finances", "Health", "Mental", "Relationships"]
	_stat_cards.clear()

	for i: int in 4:
		var stat: String = stat_names[i]
		var old_val: int = GameManager.previous_stats.get(stat, 0)
		var new_val: int = GameManager.get_stat(stat)
		var delta: int   = new_val - old_val

		var card: PanelContainer = _build_stat_card(stat_labels[i], stat, old_val, new_val, delta)
		card.modulate = Color(1, 1, 1, 0)  ## Start invisible for stagger animation.
		vbox.add_child(card)
		_stat_cards.append(card)

	# Dynamic summary sentence.
	var summary_lbl: Label = Label.new()
	summary_lbl.text = _get_summary_text()
	summary_lbl.add_theme_font_size_override("font_size", 13)
	summary_lbl.add_theme_color_override("font_color", GameData.COLOR_TEXT_SECONDARY)
	summary_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	summary_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary_lbl.custom_minimum_size = Vector2(380.0, 0.0)
	vbox.add_child(summary_lbl)

	# Next month button.
	var btn: Button = Button.new()
	btn.text = "NEXT MONTH"
	btn.custom_minimum_size = Vector2(260.0, 52.0)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_style_gold_button(btn)
	btn.pressed.connect(_on_next_pressed)
	vbox.add_child(btn)


func _build_stat_card(label: String, stat: String, old_val: int, new_val: int, delta: int) -> PanelContainer:
	var card: PanelContainer = PanelContainer.new()
	card.custom_minimum_size = Vector2(380.0, 50.0)
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.10, 0.16)
	style.corner_radius_top_left     = 10
	style.corner_radius_top_right    = 10
	style.corner_radius_bottom_left  = 10
	style.corner_radius_bottom_right = 10
	card.add_theme_stylebox_override("panel", style)

	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 10)
	card.add_child(hbox)

	# Stat name.
	var name_lbl: Label = Label.new()
	name_lbl.text = label
	name_lbl.custom_minimum_size = Vector2(100.0, 0.0)
	name_lbl.add_theme_color_override("font_color", GameData.STAT_COLORS.get(stat, Color.WHITE))
	name_lbl.add_theme_font_size_override("font_size", 13)
	hbox.add_child(name_lbl)

	# Old value.
	var old_lbl: Label = Label.new()
	old_lbl.text = str(old_val)
	old_lbl.add_theme_color_override("font_color", GameData.COLOR_TEXT_SECONDARY)
	old_lbl.add_theme_font_size_override("font_size", 13)
	hbox.add_child(old_lbl)

	# Arrow indicator (drawn Control).
	var arrow: Control = _build_arrow(delta)
	hbox.add_child(arrow)

	# New value.
	var new_lbl: Label = Label.new()
	new_lbl.text = str(new_val)
	new_lbl.add_theme_color_override("font_color", GameData.COLOR_TEXT_PRIMARY)
	new_lbl.add_theme_font_size_override("font_size", 13)
	hbox.add_child(new_lbl)

	# Delta pill.
	var delta_str: String = ("+%d" % delta) if delta >= 0 else str(delta)
	var delta_lbl: Label = Label.new()
	delta_lbl.text = delta_str
	delta_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	delta_lbl.horizontal_alignment  = HORIZONTAL_ALIGNMENT_RIGHT
	var pill_color: Color = GameData.COLOR_SUCCESS if delta >= 0 else GameData.COLOR_DANGER
	delta_lbl.add_theme_color_override("font_color", pill_color)
	delta_lbl.add_theme_font_size_override("font_size", 13)
	hbox.add_child(delta_lbl)

	return card


func _build_arrow(delta: int) -> Control:
	var c: Control = Control.new()
	c.custom_minimum_size = Vector2(18.0, 18.0)
	c.set_script(load("res://scenes/screens/arrow_indicator.gd"))
	c.set_meta("delta", delta)
	return c


func _get_summary_text() -> String:
	var biggest_stat: String = "finances"
	var biggest_abs: int = 0
	for stat: String in ["finances", "health", "mental", "relationships"]:
		var old_v: int = GameManager.previous_stats.get(stat, 0)
		var new_v: int = GameManager.get_stat(stat)
		var abs_d: int = absi(new_v - old_v)
		if abs_d > biggest_abs:
			biggest_abs = abs_d
			biggest_stat = stat
	var old_v: int = GameManager.previous_stats.get(biggest_stat, 0)
	var new_v: int = GameManager.get_stat(biggest_stat)
	if new_v > old_v:
		return "Your %s improved the most this month. Keep it up." % biggest_stat.capitalize()
	elif new_v < old_v:
		return "Your %s took the biggest hit this month. Watch out." % biggest_stat.capitalize()
	return "A steady month overall. Keep making choices that matter."


func _animate_cards() -> void:
	var delays: Array[float] = [0.1, 0.25, 0.4, 0.55]
	for i: int in _stat_cards.size():
		var card: Control = _stat_cards[i]
		var tween: Tween = create_tween()
		tween.tween_interval(delays[i])
		tween.tween_property(card, "modulate:a", 1.0, 0.3).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(card, "position:y", card.position.y, 0.3).from(card.position.y + 12.0)


func _style_gold_button(btn: Button) -> void:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = GameData.COLOR_GOLD
	style.corner_radius_top_left     = 14
	style.corner_radius_top_right    = 14
	style.corner_radius_bottom_left  = 14
	style.corner_radius_bottom_right = 14
	btn.add_theme_stylebox_override("normal", style)
	btn.add_theme_color_override("font_color", GameData.COLOR_APP_BG)
	btn.add_theme_font_size_override("font_size", 16)


func _on_next_pressed() -> void:
	GameManager.apply_decay()
	if GameManager._game_over_triggered:
		SceneManager.change_screen("res://scenes/screens/game_over.tscn")
		return
	var year_complete: bool = GameManager.advance_month()
	if GameManager._game_over_triggered:
		SceneManager.change_screen("res://scenes/screens/game_over.tscn")
		return
	if year_complete:
		SceneManager.change_screen("res://scenes/screens/year_banner.tscn")
	else:
		SceneManager.change_screen("res://scenes/screens/world_map.tscn")
