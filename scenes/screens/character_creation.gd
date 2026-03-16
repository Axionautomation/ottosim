## Character creation screen.
## Player selects an avatar and enters a name, then starts the game.
extends Control

const AvatarScene: PackedScene = preload("res://scenes/components/css_avatar.tscn")

# Child node refs — built in _ready().
var _avatar_row: HBoxContainer = null
var _name_input: LineEdit = null
var _start_button: Button = null
var _selected_avatar: int = 0
var _avatars: Array[CssAvatar] = []

# Star positions (pre-generated).
var _star_positions: Array[Vector2] = []
var _star_alphas: Array[float] = []


func _ready() -> void:
	_generate_stars()
	_build_ui()
	GameManager.all_stats_changed.connect(func() -> void: pass)  # Ensure GameManager is up.


func _generate_stars() -> void:
	for i: int in 40:
		_star_positions.append(Vector2(randf() * 480.0, randf() * 854.0))
		_star_alphas.append(randf_range(0.3, 0.8))


# ─────────────────────────────────────────────
# UI CONSTRUCTION
# ─────────────────────────────────────────────
func _build_ui() -> void:
	# Background.
	var bg: ColorRect = ColorRect.new()
	bg.name = "Background"
	bg.anchors_preset = Control.PRESET_FULL_RECT
	bg.color = GameData.COLOR_APP_BG
	add_child(bg)

	# Stars node (uses _draw override via StarLayer).
	var stars_node: Node2D = Node2D.new()
	stars_node.name = "Stars"
	add_child(stars_node)
	stars_node.set_script(load("res://scenes/screens/star_layer.gd"))
	(stars_node as Node2D).set_meta("positions", _star_positions)
	(stars_node as Node2D).set_meta("alphas", _star_alphas)

	# Scroll container so content works on small screens.
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.anchors_preset = Control.PRESET_FULL_RECT
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)

	# Content VBox.
	var content: VBoxContainer = VBoxContainer.new()
	content.name = "Content"
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 16)
	scroll.add_child(content)

	# Title.
	var title: Label = _make_label("OTTO", 56, GameData.COLOR_GOLD, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(title)

	# Subtitle.
	var sub: Label = _make_label("Game of Life", 18, GameData.COLOR_TEXT_SECONDARY, false)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(sub)

	_add_spacer(content, 12)

	# Section label.
	var sect: Label = _make_label("CHOOSE YOUR CHARACTER", 11, GameData.COLOR_TEXT_SECONDARY, false)
	sect.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(sect)

	# Avatar row.
	_avatar_row = HBoxContainer.new()
	_avatar_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_avatar_row.add_theme_constant_override("separation", 10)
	content.add_child(_avatar_row)
	_build_avatars()

	_add_spacer(content, 8)

	# Name label.
	var name_lbl: Label = _make_label("YOUR NAME", 11, GameData.COLOR_TEXT_SECONDARY, false)
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(name_lbl)

	# Name input.
	_name_input = LineEdit.new()
	_name_input.name = "NameInput"
	_name_input.placeholder_text = "Enter your name..."
	_name_input.custom_minimum_size = Vector2(320.0, 48.0)
	_name_input.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_name_input.max_length = 20
	_style_name_input(_name_input)
	content.add_child(_name_input)

	_add_spacer(content, 8)

	# Starting stats card.
	_build_stats_card(content)

	_add_spacer(content, 16)

	# Start button.
	_start_button = Button.new()
	_start_button.name = "StartButton"
	_start_button.text = "START YOUR LIFE"
	_start_button.custom_minimum_size = Vector2(320.0, 58.0)
	_start_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_style_start_button(_start_button)
	_start_button.pressed.connect(_on_start_pressed)
	content.add_child(_start_button)

	_add_spacer(content, 24)


func _build_avatars() -> void:
	_avatars.clear()
	for i: int in 4:
		var av: CssAvatar = AvatarScene.instantiate() as CssAvatar
		av.avatar_index = i
		av.avatar_selected.connect(_on_avatar_selected)
		_avatar_row.add_child(av)
		_avatars.append(av)
	# Select first by default.
	_on_avatar_selected(0)


func _build_stats_card(parent: VBoxContainer) -> void:
	var card: PanelContainer = PanelContainer.new()
	card.custom_minimum_size = Vector2(320.0, 0.0)
	card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var card_style: StyleBoxFlat = StyleBoxFlat.new()
	card_style.bg_color = GameData.COLOR_CARD_START
	card_style.corner_radius_top_left     = 12
	card_style.corner_radius_top_right    = 12
	card_style.corner_radius_bottom_left  = 12
	card_style.corner_radius_bottom_right = 12
	card.add_theme_stylebox_override("panel", card_style)
	parent.add_child(card)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	card.add_child(vbox)

	var title_lbl: Label = _make_label("Fresh Start", 20, GameData.COLOR_TEXT_PRIMARY, true)
	vbox.add_child(title_lbl)

	var desc: Label = _make_label(
		"You just graduated and moved to the city. No savings, no plan — just potential and bills.",
		13, GameData.COLOR_TEXT_SECONDARY, false
	)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(desc)

	# Stat pills.
	var pills_row: HBoxContainer = HBoxContainer.new()
	pills_row.add_theme_constant_override("separation", 6)
	vbox.add_child(pills_row)
	_add_stat_pill(pills_row, "Finances 30%", GameData.STAT_COLORS["finances"])
	_add_stat_pill(pills_row, "Health 70%", GameData.STAT_COLORS["health"])
	_add_stat_pill(pills_row, "Mental 65%", GameData.STAT_COLORS["mental"])
	_add_stat_pill(pills_row, "Social 50%", GameData.STAT_COLORS["relationships"])


func _add_stat_pill(parent: HBoxContainer, text: String, col: Color) -> void:
	var lbl: Label = Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", 10)
	lbl.add_theme_color_override("font_color", col)
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(col.r, col.g, col.b, 0.2)
	style.corner_radius_top_left     = 10
	style.corner_radius_top_right    = 10
	style.corner_radius_bottom_left  = 10
	style.corner_radius_bottom_right = 10
	style.content_margin_left   = 10
	style.content_margin_right  = 10
	style.content_margin_top    = 4
	style.content_margin_bottom = 4
	lbl.add_theme_stylebox_override("normal", style)
	parent.add_child(lbl)


# ─────────────────────────────────────────────
# STYLING HELPERS
# ─────────────────────────────────────────────
func _make_label(text: String, font_size: int, col: Color, bold: bool) -> Label:
	var lbl: Label = Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", col)
	return lbl


func _style_name_input(le: LineEdit) -> void:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.09, 0.14)
	style.border_color = Color(1.0, 1.0, 1.0, 0.15)
	style.border_width_left   = 1
	style.border_width_right  = 1
	style.border_width_top    = 1
	style.border_width_bottom = 1
	style.corner_radius_top_left     = 10
	style.corner_radius_top_right    = 10
	style.corner_radius_bottom_left  = 10
	style.corner_radius_bottom_right = 10
	style.content_margin_left   = 16
	style.content_margin_right  = 16
	style.content_margin_top    = 12
	style.content_margin_bottom = 12
	le.add_theme_stylebox_override("normal", style)
	le.add_theme_stylebox_override("focus", _make_focus_style())
	le.add_theme_color_override("font_color", GameData.COLOR_TEXT_PRIMARY)
	le.add_theme_color_override("font_placeholder_color", GameData.COLOR_TEXT_SECONDARY)
	le.add_theme_font_size_override("font_size", 16)


func _make_focus_style() -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.09, 0.14)
	style.border_color = GameData.COLOR_GOLD
	style.border_width_left   = 2
	style.border_width_right  = 2
	style.border_width_top    = 2
	style.border_width_bottom = 2
	style.corner_radius_top_left     = 10
	style.corner_radius_top_right    = 10
	style.corner_radius_bottom_left  = 10
	style.corner_radius_bottom_right = 10
	style.content_margin_left   = 16
	style.content_margin_right  = 16
	style.content_margin_top    = 12
	style.content_margin_bottom = 12
	return style


func _style_start_button(btn: Button) -> void:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = GameData.COLOR_GOLD
	style.corner_radius_top_left     = 16
	style.corner_radius_top_right    = 16
	style.corner_radius_bottom_left  = 16
	style.corner_radius_bottom_right = 16
	style.shadow_color = Color(0.961, 0.784, 0.259, 0.4)
	style.shadow_size  = 12
	style.shadow_offset = Vector2(0.0, 4.0)
	btn.add_theme_stylebox_override("normal", style)
	var hover_style: StyleBoxFlat = style.duplicate() as StyleBoxFlat
	hover_style.bg_color = GameData.COLOR_GOLD_DARK
	btn.add_theme_stylebox_override("hover", hover_style)
	btn.add_theme_color_override("font_color", GameData.COLOR_APP_BG)
	btn.add_theme_font_size_override("font_size", 18)


func _add_spacer(parent: Control, height: float) -> void:
	var spacer: Control = Control.new()
	spacer.custom_minimum_size = Vector2(0.0, height)
	parent.add_child(spacer)


# ─────────────────────────────────────────────
# CALLBACKS
# ─────────────────────────────────────────────
func _on_avatar_selected(idx: int) -> void:
	_selected_avatar = idx
	for av: CssAvatar in _avatars:
		if av.avatar_index == idx:
			av.select()
		else:
			av.deselect()


func _on_start_pressed() -> void:
	var player_name: String = _name_input.text.strip_edges()
	if player_name.is_empty():
		_shake_input()
		return
	GameManager.set_player_info(player_name, _selected_avatar)
	GameManager.start_new_game()
	SceneManager.change_screen("res://scenes/screens/world_map.tscn")


func _shake_input() -> void:
	var original_x: float = _name_input.position.x
	var tween: Tween = create_tween()
	tween.tween_property(_name_input, "position:x", original_x + 8.0, 0.05)
	tween.tween_property(_name_input, "position:x", original_x - 8.0, 0.05)
	tween.tween_property(_name_input, "position:x", original_x + 6.0, 0.05)
	tween.tween_property(_name_input, "position:x", original_x - 6.0, 0.05)
	tween.tween_property(_name_input, "position:x", original_x, 0.05)
