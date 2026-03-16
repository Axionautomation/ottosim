## Core isometric world scene.
## Builds the city at runtime (no hand-written .tscn entries for world objects).
## Handles player tap-to-walk, building interaction, depth sorting.
class_name IsometricWorld
extends Node2D

signal building_reached(building_id: String)

# ─────────────────────────────────────────────
# CHILD NODES
# ─────────────────────────────────────────────
@onready var _sky_layer: Node2D     = $SkyLayer
@onready var _ground_layer: Node2D  = $GroundLayer
@onready var _road_layer: Node2D    = $RoadLayer
@onready var _shadow_layer: Node2D  = $BuildingShadowLayer
@onready var _entity_layer: Node2D  = $EntityLayer
@onready var _label_layer: Node2D   = $LabelLayer

# Preloaded scenes.
const BuildingScene: PackedScene = preload("res://scenes/world/iso_building.tscn")
const TreeScene: PackedScene     = preload("res://scenes/world/iso_tree.tscn")
const NpcScene: PackedScene      = preload("res://scenes/world/iso_npc.tscn")
const CarScene: PackedScene      = preload("res://scenes/world/iso_car.tscn")
const PlayerScene: PackedScene   = preload("res://scenes/world/iso_player.tscn")

# Runtime references.
var _buildings: Array[IsoBuilding] = []
var _player: IsoPlayer = null
var _car: IsoCar = null

# Tap guard.
var _card_open: bool = false

# Occupied tiles (for walkability checks).
var _occupied_tiles: Array[Vector2i] = []

# Tree spawn data: [col, row, scale].
const TREE_DATA: Array = [
	[1.0, 3.0, 0.8], [5.0, 7.0, 1.0], [7.0, 8.0, 1.2], [0.0, 10.0, 0.8],
	[18.0, 4.0, 1.0], [17.0, 8.0, 1.2], [4.0, 18.0, 0.8], [8.0, 17.0, 1.0],
	[19.0, 13.0, 1.2], [1.0, 7.0, 0.8], [16.0, 2.0, 1.0], [12.0, 19.0, 1.0]
]

# NPC patrol data: [start_col, start_row, min, max, patrol_col, speed, skin, jacket].
const NPC_DATA: Array = [
	[2.0, 9.5, 2.0, 8.0, true, 0.012, "#FDBCB4", "#3498db"],
	[12.0, 10.5, 12.0, 18.0, true, 0.010, "#C68642", "#e67e22"],
	[10.5, 2.0, 2.0, 8.0, false, 0.011, "#FDDBB4", "#9b59b6"]
]


func _ready() -> void:
	_entity_layer.y_sort_enabled = true
	_build_world()
	GameManager.game_reset.connect(_on_game_reset)


# ─────────────────────────────────────────────
# WORLD CONSTRUCTION
# ─────────────────────────────────────────────
func _build_world() -> void:
	_spawn_buildings()
	_spawn_trees()
	_spawn_npcs()
	_spawn_car()
	_spawn_player()
	_build_occupied_tiles()


func _spawn_buildings() -> void:
	_buildings.clear()
	for def: Dictionary in GameData.BUILDING_DEFS:
		var b: IsoBuilding = BuildingScene.instantiate() as IsoBuilding
		_entity_layer.add_child(b)
		b.setup(def)
		b.tapped.connect(_on_building_tapped)
		_buildings.append(b)


func _spawn_trees() -> void:
	for data: Array in TREE_DATA:
		var t: IsoTree = TreeScene.instantiate() as IsoTree
		t.col = data[0]
		t.row = data[1]
		t.tree_scale = data[2]
		_entity_layer.add_child(t)
		t.position = IsoUtils.grid_to_screen(data[0], data[1])


func _spawn_npcs() -> void:
	for data: Array in NPC_DATA:
		var npc: IsoNpc = NpcScene.instantiate() as IsoNpc
		npc.start_col    = data[0]
		npc.start_row    = data[1]
		npc.path_min     = data[2]
		npc.path_max     = data[3]
		npc.patrol_col   = data[4]
		npc.walk_speed   = data[5]
		npc.skin_tone    = Color(data[6])
		npc.jacket_color = Color(data[7])
		_entity_layer.add_child(npc)
		npc.position = IsoUtils.grid_to_screen(data[0], data[1])


func _spawn_car() -> void:
	_car = CarScene.instantiate() as IsoCar
	_entity_layer.add_child(_car)


func _spawn_player() -> void:
	_player = PlayerScene.instantiate() as IsoPlayer
	_entity_layer.add_child(_player)
	_player.set_target(10.0, 10.0)
	_player.arrived_at_building.connect(_on_player_arrived_at_building)


func _build_occupied_tiles() -> void:
	_occupied_tiles.clear()
	for def: Dictionary in GameData.BUILDING_DEFS:
		var tiles: Array[Vector2i] = IsoUtils.building_tiles(
			def["col"], def["row"], def["tile_w"], def["tile_d"]
		)
		_occupied_tiles.append_array(tiles)


# ─────────────────────────────────────────────
# INPUT — TAP / CLICK
# ─────────────────────────────────────────────
func _unhandled_input(event: InputEvent) -> void:
	if _card_open:
		return
	if GameManager.actions_left <= 0:
		return

	var tap_pos: Vector2 = Vector2.ZERO
	var did_tap: bool = false

	if event is InputEventMouseButton:
		var mbe: InputEventMouseButton = event as InputEventMouseButton
		if mbe.pressed and mbe.button_index == MOUSE_BUTTON_LEFT:
			tap_pos = mbe.position
			did_tap = true
	elif event is InputEventScreenTouch:
		var ste: InputEventScreenTouch = event as InputEventScreenTouch
		if ste.pressed:
			tap_pos = ste.position
			did_tap = true

	if not did_tap:
		return

	get_viewport().set_input_as_handled()
	_handle_tap(tap_pos)


func _handle_tap(screen_pos: Vector2) -> void:
	# Convert viewport tap to world space.
	var world_pos: Vector2 = get_canvas_transform().affine_inverse() * screen_pos
	var grid_pos: Vector2 = IsoUtils.screen_to_grid(world_pos)

	# Check if tap is near a building center (within 2.5 tiles).
	var closest_building: IsoBuilding = null
	var closest_dist: float = 2.5

	for b: IsoBuilding in _buildings:
		var def: Dictionary = b.building_def
		var bc: Vector2 = IsoUtils.building_center(def["col"], def["row"], def["tile_w"], def["tile_d"])
		var dist: float = IsoUtils.grid_distance(grid_pos, bc)
		if dist < closest_dist:
			closest_dist = dist
			closest_building = b

	if closest_building != null:
		# Walk to the building center.
		var def: Dictionary = closest_building.building_def
		var bc: Vector2 = IsoUtils.building_center(def["col"], def["row"], def["tile_w"], def["tile_d"])
		_player.set_target(bc.x, bc.y, closest_building.building_id)
		# Highlight selected building.
		for b: IsoBuilding in _buildings:
			b.is_selected = (b == closest_building)
			b.queue_redraw()
	else:
		# Walk to tapped grid position (if walkable).
		var gi: Vector2i = Vector2i(int(grid_pos.x), int(grid_pos.y))
		if not _occupied_tiles.has(gi):
			_player.set_target(grid_pos.x, grid_pos.y)


# ─────────────────────────────────────────────
# BUILDING TAP SIGNAL (from Area2D inside building)
# ─────────────────────────────────────────────
func _on_building_tapped(building_id: String) -> void:
	if _card_open or GameManager.actions_left <= 0:
		return
	# Walk player to building, then open card on arrival.
	var def: Dictionary = GameData.get_building_def(building_id)
	if def.is_empty():
		return
	var bc: Vector2 = IsoUtils.building_center(def["col"], def["row"], def["tile_w"], def["tile_d"])
	_player.set_target(bc.x, bc.y, building_id)
	for b: IsoBuilding in _buildings:
		b.is_selected = (b.building_id == building_id)
		b.queue_redraw()


func _on_player_arrived_at_building(building_id: String) -> void:
	if _card_open:
		return
	# Clear selection glow.
	for b: IsoBuilding in _buildings:
		b.is_selected = false
		b.queue_redraw()
	# Delay before card opens.
	var timer: SceneTreeTimer = get_tree().create_timer(0.6)
	await timer.timeout
	if _card_open:
		return
	building_reached.emit(building_id)


# ─────────────────────────────────────────────
# CARD OPEN / CLOSE CALLBACKS
# ─────────────────────────────────────────────
func set_card_open(is_open: bool) -> void:
	_card_open = is_open


# ─────────────────────────────────────────────
# DRAWING — GROUND, ROADS, SKY
# ─────────────────────────────────────────────
func _on_game_reset() -> void:
	for b: IsoBuilding in _buildings:
		b.is_selected = false
		b.queue_redraw()
	_card_open = false
