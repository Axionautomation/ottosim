## Heads-up display — fixed CanvasLayer showing all stats and month info.
## Built entirely in _ready(); no child nodes in .tscn.
class_name HUD
extends CanvasLayer

const StatBarScene: PackedScene = preload("res://scenes/ui/stat_bar.tscn")

@onready var _panel: PanelContainer  = $Panel
@onready var _date_label: Label      = $Panel/VBox/Row1/DateLabel
@onready var _actions_label: Label   = $Panel/VBox/Row1/ActionsLabel
@onready var _name_label: Label      = $Panel/VBox/Row1/NameLabel
@onready var _stats_grid: GridContainer = $Panel/VBox/Row2

var _stat_bars: Dictionary = {}


func _ready() -> void:
	_build_panel()
	_connect_signals()
	_refresh_all()


func _build_panel() -> void:
	# Style the panel.
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = GameData.COLOR_HUD_BG
	style.corner_radius_bottom_left  = 20
	style.corner_radius_bottom_right = 20
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.4)
	style.shadow_size  = 8
	_panel.add_theme_stylebox_override("panel", style)


func _connect_signals() -> void:
	GameManager.stats_changed.connect(_on_stats_changed)
	GameManager.actions_changed.connect(_on_actions_changed)
	GameManager.month_advanced.connect(_on_month_advanced)
	GameManager.all_stats_changed.connect(_refresh_all)
	GameManager.game_reset.connect(_refresh_all)


func _refresh_all() -> void:
	_name_label.text = GameManager.player_name
	_on_actions_changed(GameManager.actions_left)
	_on_month_advanced(GameManager.month, GameManager.year)


func _on_stats_changed(_stat_name: String, _new_val: int, _old_val: int) -> void:
	pass  # StatBar listens directly to GameManager.


func _on_actions_changed(remaining: int) -> void:
	_actions_label.text = "Actions: %d" % remaining


func _on_month_advanced(month: int, year: int) -> void:
	_date_label.text = "Y%d M%d" % [year, month]
