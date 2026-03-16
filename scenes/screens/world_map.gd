## World map screen — wraps IsometricWorld + HUD + DecisionCard lifecycle.
extends Control

const IsometricWorldScene: PackedScene = preload("res://scenes/world/isometric_world.tscn")
const HUDScene: PackedScene            = preload("res://scenes/ui/hud.tscn")
const DecisionCardScene: PackedScene   = preload("res://scenes/ui/decision_card.tscn")
const MonthSummaryScene: PackedScene   = preload("res://scenes/screens/month_summary.tscn")

var _world: IsometricWorld = null
var _hud: HUD = null
var _active_card: DecisionCard = null


func _ready() -> void:
	anchors_preset = Control.PRESET_FULL_RECT

	# Spawn world.
	_world = IsometricWorldScene.instantiate() as IsometricWorld
	add_child(_world)
	_world.building_reached.connect(_on_building_reached)

	# Spawn HUD.
	_hud = HUDScene.instantiate() as HUD
	add_child(_hud)

	# Connect game signals.
	GameManager.actions_changed.connect(_on_actions_changed)
	GameManager.game_over.connect(_on_game_over)


func _on_building_reached(building_id: String) -> void:
	if _active_card != null:
		return
	if GameManager.actions_left <= 0:
		return
	GameManager.scenario_ready.connect(_on_scenario_ready, CONNECT_ONE_SHOT)
	GameManager.request_scenario(building_id)


func _on_scenario_ready(scenario: Dictionary, building_id: String) -> void:
	_active_card = DecisionCardScene.instantiate() as DecisionCard
	add_child(_active_card)
	_active_card.setup(building_id, scenario)
	_active_card.open()
	_active_card.tree_exited.connect(_on_card_closed)
	_world.set_card_open(true)


func _on_card_closed() -> void:
	_active_card = null
	_world.set_card_open(false)


func _on_actions_changed(remaining: int) -> void:
	if remaining <= 0:
		# All 4 actions used — show month summary after short delay.
		await get_tree().create_timer(0.4).timeout
		_show_month_summary()


func _show_month_summary() -> void:
	if GameManager._game_over_triggered:
		return  # game_over signal already handled.
	SceneManager.change_screen("res://scenes/screens/month_summary.tscn")


func _on_game_over(_reason: String) -> void:
	await get_tree().create_timer(0.8).timeout
	SceneManager.change_screen("res://scenes/screens/game_over.tscn")
