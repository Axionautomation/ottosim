## Game Over screen — shows cause of death, stats summary, try again button.
extends Control

var _reason: String = ""


func _ready() -> void:
	anchors_preset = Control.PRESET_FULL_RECT
	_reason = GameManager.game_over_reason
	_build_ui()


func _build_ui() -> void:
	# Dark radial-ish background.
	var bg: ColorRect = ColorRect.new()
	bg.anchors_preset = Control.PRESET_FULL_RECT
	bg.color = Color(0.039, 0.020, 0.020)
	add_child(bg)

	# Pulsing red vignette.
	var vignette: ColorRect = ColorRect.new()
	vignette.name = "Vignette"
	vignette.anchors_preset = Control.PRESET_FULL_RECT
	vignette.color = Color(0.922, 0.102, 0.102, 0.15)
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vignette)
	_start_vignette_pulse(vignette)

	# Center VBox.
	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.anchors_preset = Control.PRESET_CENTER
	vbox.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vbox.size_flags_vertical   = Control.SIZE_SHRINK_CENTER
	vbox.add_theme_constant_override("separation", 20)
	add_child(vbox)

	# Icon.
	var icon_ctrl: Control = Control.new()
	icon_ctrl.custom_minimum_size = Vector2(80.0, 80.0)
	icon_ctrl.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon_ctrl.set_script(load("res://scenes/screens/game_over_icon.gd"))
	icon_ctrl.set_meta("reason", _reason)
	vbox.add_child(icon_ctrl)
	_animate_icon_in(icon_ctrl)

	# Game Over heading.
	var heading: Label = Label.new()
	heading.text = "Game Over"
	heading.add_theme_font_size_override("font_size", 40)
	heading.add_theme_color_override("font_color", GameData.COLOR_DANGER)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Drop shadow duplicate.
	var shadow_lbl: Label = Label.new()
	shadow_lbl.text = "Game Over"
	shadow_lbl.add_theme_font_size_override("font_size", 40)
	shadow_lbl.add_theme_color_override("font_color", Color(GameData.COLOR_DANGER.r, GameData.COLOR_DANGER.g, GameData.COLOR_DANGER.b, 0.3))
	shadow_lbl.position = Vector2(3.0, 3.0)
	shadow_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var heading_wrap: Control = Control.new()
	heading_wrap.custom_minimum_size = Vector2(0.0, 50.0)
	heading_wrap.add_child(shadow_lbl)
	heading_wrap.add_child(heading)
	heading_wrap.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vbox.add_child(heading_wrap)

	# Reason text.
	var reason_text: String = _get_reason_text()
	var reason_lbl: Label = Label.new()
	reason_lbl.text = reason_text
	reason_lbl.add_theme_font_size_override("font_size", 14)
	reason_lbl.add_theme_color_override("font_color", GameData.COLOR_TEXT_SECONDARY)
	reason_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reason_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	reason_lbl.custom_minimum_size = Vector2(360.0, 0.0)
	vbox.add_child(reason_lbl)

	# Stats card.
	var stats_card: PanelContainer = _build_stats_card()
	vbox.add_child(stats_card)

	# Try Again button.
	var btn: Button = Button.new()
	btn.text = "TRY AGAIN"
	btn.custom_minimum_size = Vector2(240.0, 52.0)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_style_danger_button(btn)
	btn.pressed.connect(_on_try_again)
	vbox.add_child(btn)


func _start_vignette_pulse(v: ColorRect) -> void:
	var tween: Tween = create_tween().set_loops()
	tween.tween_property(v, "color:a", 0.3, 1.0).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(v, "color:a", 0.1, 1.0).set_ease(Tween.EASE_IN_OUT)


func _animate_icon_in(icon: Control) -> void:
	icon.scale = Vector2.ZERO
	icon.pivot_offset = icon.custom_minimum_size * 0.5
	var tween: Tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tween.tween_property(icon, "scale", Vector2(1.0, 1.0), 0.7)


func _get_reason_text() -> String:
	match _reason:
		"finances":
			return "You ran out of money. Without financial stability, the basics of survival became impossible."
		"health":
			return "Your body finally gave out. Years of neglecting your physical health caught up all at once."
		"mental":
			return "The weight became too heavy to carry alone. Without proper support and care you lost the strength to continue."
		"relationships":
			return "Complete isolation consumed you. Humans are not built to be alone — without connection everything else crumbled."
	return "The weight of life became too much to bear."


func _build_stats_card() -> PanelContainer:
	var card: PanelContainer = PanelContainer.new()
	card.custom_minimum_size = Vector2(300.0, 0.0)
	card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.04, 0.04, 0.9)
	style.corner_radius_top_left     = 12
	style.corner_radius_top_right    = 12
	style.corner_radius_bottom_left  = 12
	style.corner_radius_bottom_right = 12
	style.border_color = Color(GameData.COLOR_DANGER.r, GameData.COLOR_DANGER.g, GameData.COLOR_DANGER.b, 0.3)
	style.border_width_left   = 1
	style.border_width_right  = 1
	style.border_width_top    = 1
	style.border_width_bottom = 1
	card.add_theme_stylebox_override("panel", style)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	card.add_child(vbox)

	var months_lbl: Label = Label.new()
	months_lbl.text = "Survived: %d months" % GameManager.months_survived
	months_lbl.add_theme_color_override("font_color", GameData.COLOR_TEXT_SECONDARY)
	months_lbl.add_theme_font_size_override("font_size", 13)
	vbox.add_child(months_lbl)

	var best: String = GameManager.get_best_stat()
	var best_lbl: Label = Label.new()
	best_lbl.text = "Best stat: %s (%d)" % [best.capitalize(), GameManager.get_stat(best)]
	best_lbl.add_theme_color_override("font_color", GameData.STAT_COLORS.get(best, Color.WHITE))
	best_lbl.add_theme_font_size_override("font_size", 13)
	vbox.add_child(best_lbl)

	var fail_lbl: Label = Label.new()
	fail_lbl.text = "Failed stat: %s" % _reason.capitalize()
	fail_lbl.add_theme_color_override("font_color", GameData.COLOR_DANGER)
	fail_lbl.add_theme_font_size_override("font_size", 13)
	vbox.add_child(fail_lbl)

	return card


func _style_danger_button(btn: Button) -> void:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(GameData.COLOR_DANGER.r, GameData.COLOR_DANGER.g, GameData.COLOR_DANGER.b, 0.15)
	style.border_color = GameData.COLOR_DANGER
	style.border_width_left   = 2
	style.border_width_right  = 2
	style.border_width_top    = 2
	style.border_width_bottom = 2
	style.corner_radius_top_left     = 14
	style.corner_radius_top_right    = 14
	style.corner_radius_bottom_left  = 14
	style.corner_radius_bottom_right = 14
	btn.add_theme_stylebox_override("normal", style)
	btn.add_theme_color_override("font_color", GameData.COLOR_DANGER)
	btn.add_theme_font_size_override("font_size", 16)


func _on_try_again() -> void:
	GameManager.reset_game()
	SceneManager.change_screen("res://scenes/screens/character_creation.tscn")
