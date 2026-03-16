## Static isometric math helpers.
## All functions are static — no instantiation needed.
## Use: IsoUtils.grid_to_screen(col, row, origin)
class_name IsoUtils
extends RefCounted

const TILE_WIDTH: float  = 64.0   ## Full tile width in pixels (diamond width).
const TILE_HEIGHT: float = 32.0   ## Tile height in pixels (diamond height, 2:1 ratio).
const GRID_SIZE: int = 20         ## Grid is GRID_SIZE × GRID_SIZE tiles.

## World origin — where grid (0,0) maps to in screen space.
## Centered horizontally, pushed down to leave room for sky.
const WORLD_ORIGIN: Vector2 = Vector2(240.0, 140.0)


## Convert grid (col, row) to screen pixel position (top diamond vertex).
static func grid_to_screen(col: float, row: float, origin: Vector2 = WORLD_ORIGIN) -> Vector2:
	return Vector2(
		origin.x + (col - row) * (TILE_WIDTH * 0.5),
		origin.y + (col + row) * (TILE_HEIGHT * 0.5)
	)


## Convert screen pixel position to nearest grid (col, row).
static func screen_to_grid(screen_pos: Vector2, origin: Vector2 = WORLD_ORIGIN) -> Vector2:
	var offset: Vector2 = screen_pos - origin
	var col: float = (offset.x / (TILE_WIDTH * 0.5) + offset.y / (TILE_HEIGHT * 0.5)) * 0.5
	var row: float = (offset.y / (TILE_HEIGHT * 0.5) - offset.x / (TILE_WIDTH * 0.5)) * 0.5
	var result: Vector2 = Vector2(roundf(col), roundf(row))
	result.x = clampf(result.x, 0.0, float(GRID_SIZE - 1))
	result.y = clampf(result.y, 0.0, float(GRID_SIZE - 1))
	return result


## Depth sort key: higher value = drawn in front.
static func depth_key(col: float, row: float) -> float:
	return col + row


## Returns a darker or lighter shade of a color by multiplying RGB by factor.
static func color_shade(color: Color, factor: float) -> Color:
	return Color(
		clampf(color.r * factor, 0.0, 1.0),
		clampf(color.g * factor, 0.0, 1.0),
		clampf(color.b * factor, 0.0, 1.0),
		color.a
	)


## The 4 screen-space corners of a ground diamond tile at (col, row).
## Returns [top, right, bottom, left] in clockwise order.
static func tile_corners(col: float, row: float, origin: Vector2 = WORLD_ORIGIN) -> PackedVector2Array:
	var hw: float = TILE_WIDTH * 0.5
	var hh: float = TILE_HEIGHT * 0.5
	var center: Vector2 = grid_to_screen(col + 0.5, row + 0.5, origin)
	var pts: PackedVector2Array = PackedVector2Array()
	pts.append(center + Vector2(0.0, -hh))   # top
	pts.append(center + Vector2(hw, 0.0))    # right
	pts.append(center + Vector2(0.0, hh))    # bottom
	pts.append(center + Vector2(-hw, 0.0))   # left
	return pts


## Returns true if grid position is within the playable grid.
static func is_valid_grid(col: int, row: int) -> bool:
	return col >= 0 and col < GRID_SIZE and row >= 0 and row < GRID_SIZE


## Manhattan distance between two grid positions.
static func grid_distance(a: Vector2, b: Vector2) -> float:
	return absf(a.x - b.x) + absf(a.y - b.y)


## Building footprint tiles: returns all (col,row) occupied by a building.
static func building_tiles(col: int, row: int, tile_w: int, tile_d: int) -> Array[Vector2i]:
	var tiles: Array[Vector2i] = []
	for dc: int in range(tile_w):
		for dr: int in range(tile_d):
			tiles.append(Vector2i(col + dc, row + dr))
	return tiles


## Building center grid position as float.
static func building_center(col: int, row: int, tile_w: int, tile_d: int) -> Vector2:
	return Vector2(col + tile_w * 0.5, row + tile_d * 0.5)
