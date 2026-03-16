## Draws all ground tiles and road tiles in _draw().
## Attached to GroundLayer (draws ground) and RoadLayer (draws roads on top).
extends Node2D

@export var draw_roads: bool = false   ## True on RoadLayer, false on GroundLayer.


func _draw() -> void:
	if draw_roads:
		_draw_roads()
	else:
		_draw_ground()


func _draw_ground() -> void:
	for row: int in IsoUtils.GRID_SIZE:
		for col: int in IsoUtils.GRID_SIZE:
			var pts: PackedVector2Array = IsoUtils.tile_corners(float(col), float(row))
			# Checkerboard with occasional variation.
			var base_light: bool = (col + row) % 2 == 0
			var use_dark: bool = (col * 7 + row * 3) % 17 == 0
			var tile_color: Color
			if use_dark:
				tile_color = GameData.COLOR_GROUND_DARK
			elif base_light:
				tile_color = GameData.COLOR_GROUND_LIGHT
			else:
				tile_color = GameData.COLOR_GROUND_BASE
			draw_colored_polygon(pts, tile_color)
			# Subtle top-left highlight.
			draw_line(pts[0], pts[3], Color(1.0, 1.0, 1.0, 0.06), 0.8)


func _draw_roads() -> void:
	# Horizontal road: row 10.
	for col: int in IsoUtils.GRID_SIZE:
		_draw_road_tile(col, 10)
		_draw_road_tile(col, 11)
	# Vertical road: col 10.
	for row: int in IsoUtils.GRID_SIZE:
		if row != 10 and row != 11:  # Already drawn above.
			_draw_road_tile(10, row)
			_draw_road_tile(11, row)
	# Sidewalk borders.
	_draw_sidewalks()
	# Center-line markings.
	_draw_road_markings()
	# Intersection crosswalk.
	_draw_intersection()


func _draw_road_tile(col: int, row: int) -> void:
	var pts: PackedVector2Array = IsoUtils.tile_corners(float(col), float(row))
	draw_colored_polygon(pts, GameData.COLOR_ROAD)


func _draw_sidewalks() -> void:
	# Thin strips alongside the roads.
	for col: int in IsoUtils.GRID_SIZE:
		var pts9: PackedVector2Array = IsoUtils.tile_corners(float(col), 9.0)
		var pts12: PackedVector2Array = IsoUtils.tile_corners(float(col), 12.0)
		draw_colored_polygon(pts9, GameData.COLOR_SIDEWALK)
		draw_colored_polygon(pts12, GameData.COLOR_SIDEWALK)
	for row: int in IsoUtils.GRID_SIZE:
		if row < 9 or row > 12:
			var pts_l: PackedVector2Array = IsoUtils.tile_corners(9.0, float(row))
			var pts_r: PackedVector2Array = IsoUtils.tile_corners(12.0, float(row))
			draw_colored_polygon(pts_l, GameData.COLOR_SIDEWALK)
			draw_colored_polygon(pts_r, GameData.COLOR_SIDEWALK)


func _draw_road_markings() -> void:
	# Dashed center line on horizontal road.
	for col: int in IsoUtils.GRID_SIZE:
		if col % 3 == 0:
			var center: Vector2 = IsoUtils.grid_to_screen(float(col) + 0.5, 10.5)
			draw_rect(Rect2(center + Vector2(-3, -1.5), Vector2(6, 3)), GameData.COLOR_ROAD_MARK)
	# Dashed center line on vertical road.
	for row: int in IsoUtils.GRID_SIZE:
		if row % 3 == 0 and (row < 10 or row > 11):
			var center: Vector2 = IsoUtils.grid_to_screen(10.5, float(row) + 0.5)
			draw_rect(Rect2(center + Vector2(-3, -1.5), Vector2(6, 3)), GameData.COLOR_ROAD_MARK)


func _draw_intersection() -> void:
	# White crosswalk X pattern at (10,10).
	var center: Vector2 = IsoUtils.grid_to_screen(11.0, 11.0)
	var mark_col: Color = Color(1.0, 1.0, 1.0, 0.55)
	# 4 diagonal stripes.
	for i: int in 3:
		var offset: float = float(i - 1) * 5.0
		draw_line(center + Vector2(-12 + offset, -6), center + Vector2(12 + offset, 6), mark_col, 2.0)
