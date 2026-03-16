## Central game state singleton.
## All mutable game state lives here. Emits signals on every change.
## Scenes call methods DOWN into GameManager; GameManager signals UP to listeners.
extends Node

# ─────────────────────────────────────────────
# SIGNALS
# ─────────────────────────────────────────────
signal stats_changed(stat_name: String, new_value: int, old_value: int)
signal all_stats_changed()
signal actions_changed(remaining: int)
signal month_advanced(month: int, year: int)
signal year_changed(new_year: int)
signal game_over(reason: String)
signal game_reset()
signal scenario_ready(scenario_data: Dictionary, building_id: String)

# ─────────────────────────────────────────────
# STATE
# ─────────────────────────────────────────────
var finances: int = 30
var health: int = 70
var mental: int = 65
var relationships: int = 50

var month: int = 1
var year: int = 1
var actions_left: int = GameData.ACTIONS_PER_MONTH

var player_name: String = ""
var player_avatar: int = 0

## Snapshot taken before decay for the month summary delta display.
var previous_stats: Dictionary = {}
## Tracks months survived for game over screen.
var months_survived: int = 0

var game_over_reason: String = ""
var _game_over_triggered: bool = false

# ─────────────────────────────────────────────
# SETUP
# ─────────────────────────────────────────────
func set_player_info(p_name: String, avatar_idx: int) -> void:
	player_name = p_name.strip_edges()
	player_avatar = clampi(avatar_idx, 0, 3)


func start_new_game() -> void:
	finances = GameData.STARTING_STATS["finances"]
	health = GameData.STARTING_STATS["health"]
	mental = GameData.STARTING_STATS["mental"]
	relationships = GameData.STARTING_STATS["relationships"]
	month = 1
	year = 1
	actions_left = GameData.ACTIONS_PER_MONTH
	months_survived = 0
	game_over_reason = ""
	_game_over_triggered = false
	previous_stats = _current_stats_snapshot()
	all_stats_changed.emit()
	actions_changed.emit(actions_left)

# ─────────────────────────────────────────────
# SCENARIO DISPATCH
# ─────────────────────────────────────────────
func request_scenario(building_id: String) -> void:
	var idx: int = GameData.get_random_scenario_index(building_id)
	var data: Dictionary = GameData.get_scenario(building_id, idx)
	scenario_ready.emit(data, building_id)

# ─────────────────────────────────────────────
# STAT MANIPULATION
# ─────────────────────────────────────────────
## Apply a dict of stat impacts (e.g. {"finances": -12, "mental": 5}).
## Clamps all to 0–100. Emits stats_changed for each modified stat.
## Decrements actions_left. Checks game over after applying.
func apply_impacts(impacts: Dictionary) -> void:
	for stat_name: String in impacts.keys():
		var delta: int = impacts[stat_name]
		_apply_single_stat(stat_name, delta)

	actions_left -= 1
	actions_changed.emit(actions_left)
	_check_game_over()


## Apply end-of-month stat decay without consuming an action.
func apply_decay() -> void:
	for stat_name: String in GameData.DECAY.keys():
		var delta: int = GameData.DECAY[stat_name]
		_apply_single_stat(stat_name, delta)
	months_survived += 1
	_check_game_over()


func _apply_single_stat(stat_name: String, delta: int) -> void:
	var old_val: int = get_stat(stat_name)
	var new_val: int = clampi(old_val + delta, 0, 100)
	_set_stat(stat_name, new_val)
	if new_val != old_val:
		stats_changed.emit(stat_name, new_val, old_val)


func _set_stat(stat_name: String, value: int) -> void:
	match stat_name:
		"finances":      finances      = value
		"health":        health        = value
		"mental":        mental        = value
		"relationships": relationships = value
		_:
			push_warning("GameManager: unknown stat '%s'" % stat_name)


func get_stat(stat_name: String) -> int:
	match stat_name:
		"finances":      return finances
		"health":        return health
		"mental":        return mental
		"relationships": return relationships
		_:
			push_warning("GameManager: unknown stat '%s'" % stat_name)
			return 0


func snapshot_stats() -> void:
	previous_stats = _current_stats_snapshot()


func _current_stats_snapshot() -> Dictionary:
	return {
		"finances":      finances,
		"health":        health,
		"mental":        mental,
		"relationships": relationships
	}


## Returns the stat with the highest value (name).
func get_best_stat() -> String:
	var best: String = "finances"
	var best_val: int = finances
	for s: String in ["health", "mental", "relationships"]:
		if get_stat(s) > best_val:
			best_val = get_stat(s)
			best = s
	return best

# ─────────────────────────────────────────────
# GAME OVER CHECK
# ─────────────────────────────────────────────
func _check_game_over() -> void:
	if _game_over_triggered:
		return
	# Priority order matches spec.
	for stat_name: String in ["finances", "health", "mental", "relationships"]:
		if get_stat(stat_name) <= 0:
			_set_stat(stat_name, 0)
			game_over_reason = stat_name
			_game_over_triggered = true
			game_over.emit(stat_name)
			return

# ─────────────────────────────────────────────
# MONTH / YEAR PROGRESSION
# ─────────────────────────────────────────────
## Returns true if a year just rolled over.
func advance_month() -> bool:
	var year_complete: bool = false
	month += 1
	if month > 12:
		month = 1
		year += 1
		year_complete = true
		year_changed.emit(year)
	actions_left = GameData.ACTIONS_PER_MONTH
	actions_changed.emit(actions_left)
	month_advanced.emit(month, year)
	snapshot_stats()
	return year_complete

# ─────────────────────────────────────────────
# RESET
# ─────────────────────────────────────────────
func reset_game() -> void:
	player_name = ""
	player_avatar = 0
	start_new_game()
	game_reset.emit()
