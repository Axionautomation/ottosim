## Decision card overlay — slides up from the bottom when entering a building.
## Instantiated dynamically by world_map.gd; freed after a choice is made.
class_name DecisionCard
extends CanvasLayer

signal choice_made(building_id: String, choice_index: int, impacts: Dictionary)

const ChoiceButtonScene: PackedScene = preload("res://scenes/ui/choice_button.tscn")

@onready var _dark_overlay: ColorRect    = $DarkOverlay
@onready var _card_panel: PanelContainer = $CardPanel
@onready var _location_pill: Label       = $CardPanel/Content/TopRow/LocationPill
@onready var _action_dots: HBoxContainer = $CardPanel/Content/TopRow/ActionDots
@onready var _title_label: Label         = $CardPanel/Content/TitleLabel
@onready var _body_label: Label          = $CardPanel/Content/BodyLabel
@onready var _choice_container: VBoxContainer = $CardPanel/Content/ChoiceContainer

var _building_id: String = ""
var _scenario_data: Dictionary = {}
var _closed: bool = false

const CARD_FINAL_Y: float = 160.0   ## Final Y position of card panel (from bottom of screen).


func _ready() -> void:
	layer = 20
	_dark_overlay.color = Color(0.0, 0.0, 0.0, 0.0)
	_dark_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_dark_overlay.gui_input.connect(_on_overlay_input)
	# Start card off-screen below.
	_card_panel.position.y = 1000.0


func setup(building_id: String, scenario: Dictionary) -> void:
	_building_id = building_id
	_scenario_data = scenario

	# Location pill.
	var def: Dictionary = GameData.get_building_def(building_id)
	_location_pill.text = def.get("name", building_id).to_upper()
	var pill_style: StyleBoxFlat = StyleBoxFlat.new()
	pill_style.bg_color = def.get("accent", GameData.COLOR_GOLD)
	pill_style.bg_color.a = 0.25
	pill_style.corner_radius_top_left     = 10
	pill_style.corner_radius_top_right    = 10
	pill_style.corner_radius_bottom_left  = 10
	pill_style.corner_radius_bottom_right = 10
	pill_style.content_margin_left  = 10
	pill_style.content_margin_right = 10
	pill_style.content_margin_top   = 4
	pill_style.content_margin_bottom = 4
	_location_pill.add_theme_stylebox_override("normal", pill_style)
	_location_pill.add_theme_color_override("font_color", def.get("accent", GameData.COLOR_GOLD))

	# Action dots.
	for child: Node in _action_dots.get_children():
		child.queue_free()
	for i: int in GameData.ACTIONS_PER_MONTH:
		var dot: ColorRect = ColorRect.new()
		dot.custom_minimum_size = Vector2(8.0, 8.0)
		var dot_style: StyleBoxFlat = StyleBoxFlat.new()
		dot_style.bg_color = GameData.COLOR_GOLD if i < GameManager.actions_left else Color(1.0, 1.0, 1.0, 0.2)
		dot_style.corner_radius_top_left = 4
		dot_style.corner_radius_top_right = 4
		dot_style.corner_radius_bottom_left = 4
		dot_style.corner_radius_bottom_right = 4
		dot.add_theme_stylebox_override("panel", dot_style)
		_action_dots.add_child(dot)

	# Title and body.
	_title_label.text = scenario.get("title", "")
	_body_label.text  = scenario.get("body", "")

	# Choice buttons.
	for child: Node in _choice_container.get_children():
		child.queue_free()
	var choices: Array = scenario.get("choices", [])
	for i: int in choices.size():
		var btn: ChoiceButton = ChoiceButtonScene.instantiate() as ChoiceButton
		_choice_container.add_child(btn)
		btn.setup(i, choices[i])
		btn.chosen.connect(_on_choice_made.bind(choices[i]))


func open() -> void:
	var vp_h: float = get_viewport().get_visible_rect().size.y
	var final_y: float = vp_h - _card_panel.size.y - 20.0
	_card_panel.position.y = vp_h + 20.0

	var tween: Tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(_dark_overlay, "color:a", 0.55, 0.3).set_ease(Tween.EASE_OUT)
	tween.tween_property(_card_panel, "position:y", final_y, 0.38).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)


func _close_and_free() -> void:
	if _closed:
		return
	_closed = true
	var vp_h: float = get_viewport().get_visible_rect().size.y
	var tween: Tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(_dark_overlay, "color:a", 0.0, 0.25).set_ease(Tween.EASE_IN)
	tween.tween_property(_card_panel, "position:y", vp_h + 60.0, 0.25).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	await tween.finished
	queue_free()


func _on_overlay_input(event: InputEvent) -> void:
	# Tapping the overlay dismisses the card without choosing.
	if event is InputEventMouseButton:
		if (event as InputEventMouseButton).pressed:
			_close_and_free()
	elif event is InputEventScreenTouch:
		if (event as InputEventScreenTouch).pressed:
			_close_and_free()


func _on_choice_made(choice_index: int, choice_data: Dictionary) -> void:
	if _closed:
		return
	# If no random field, apply impacts immediately.
	var random_data: Variant = choice_data.get("random", null)
	if random_data == null:
		var impacts: Dictionary = choice_data.get("impacts", {})
		choice_made.emit(_building_id, choice_index, impacts)
		GameManager.apply_impacts(impacts)
	# (random outcomes are handled inside ChoiceButton._on_pressed)
	await get_tree().process_frame
	_close_and_free()
