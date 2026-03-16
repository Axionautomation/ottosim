## Year transition banner with confetti. Auto-dismisses after 2.5s.
extends Control

const CONFETTI_COLORS: Array[Color] = [
	Color("#f5c842"), Color("#6fcf97"), Color("#eb5757"),
	Color("#56ccf2"), Color("#bc80bd"), Color("#fc8d59")
]


func _ready() -> void:
	anchors_preset = Control.PRESET_FULL_RECT
	_build_ui()
	_spawn_confetti()
	# Auto-dismiss.
	var timer: Timer = Timer.new()
	timer.wait_time = 2.5
	timer.one_shot = true
	timer.timeout.connect(_on_dismiss)
	add_child(timer)
	timer.start()
	# Tap to skip.
	gui_input.connect(_on_gui_input)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _build_ui() -> void:
	var bg: ColorRect = ColorRect.new()
	bg.anchors_preset = Control.PRESET_FULL_RECT
	bg.color = Color(0.039, 0.063, 0.094, 0.97)
	add_child(bg)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.anchors_preset = Control.PRESET_CENTER
	vbox.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vbox.size_flags_vertical   = Control.SIZE_SHRINK_CENTER
	vbox.add_theme_constant_override("separation", 16)
	add_child(vbox)

	var year_lbl: Label = Label.new()
	year_lbl.text = "Year %d Complete!" % (GameManager.year - 1)
	year_lbl.add_theme_font_size_override("font_size", 36)
	year_lbl.add_theme_color_override("font_color", GameData.COLOR_GOLD)
	year_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(year_lbl)
	# Animate scale in.
	year_lbl.scale = Vector2(0.3, 0.3)
	year_lbl.pivot_offset = year_lbl.size * 0.5
	var tween: Tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tween.tween_property(year_lbl, "scale", Vector2(1.0, 1.0), 0.6)

	var sub_lbl: Label = Label.new()
	sub_lbl.text = "Tap to continue"
	sub_lbl.add_theme_font_size_override("font_size", 14)
	sub_lbl.add_theme_color_override("font_color", GameData.COLOR_TEXT_SECONDARY)
	sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(sub_lbl)


func _spawn_confetti() -> void:
	var vp_size: Vector2 = get_viewport_rect().size
	for i: int in 15:
		var piece: ColorRect = ColorRect.new()
		piece.custom_minimum_size = Vector2(8.0, 8.0)
		piece.color = CONFETTI_COLORS[i % CONFETTI_COLORS.size()]
		piece.position = Vector2(randf() * vp_size.x, randf_range(-40.0, vp_size.y * 0.3))
		add_child(piece)
		var tween: Tween = create_tween()
		tween.set_parallel(true)
		tween.tween_property(piece, "position:y", piece.position.y + randf_range(300.0, 600.0), randf_range(1.5, 2.5))
		tween.tween_property(piece, "rotation", randf_range(-TAU, TAU), randf_range(1.5, 2.5))
		tween.tween_property(piece, "modulate:a", 0.0, randf_range(1.8, 2.5))


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		_on_dismiss()
	elif event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		_on_dismiss()


func _on_dismiss() -> void:
	SceneManager.change_screen("res://scenes/screens/world_map.tscn")
