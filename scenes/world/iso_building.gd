## Isometric building drawn entirely in _draw() in LOCAL coordinate space.
## Node position is set to the building's base-center screen coordinate.
## All _draw() geometry is relative to that anchor point.
class_name IsoBuilding
extends Node2D

signal tapped(building_id: String)

var building_id: String = ""
var building_def: Dictionary = {}

var depth_sort_value: float = 0.0
var is_interactive: bool = true
var is_selected: bool = false

# Local-space geometry (relative to node position / anchor).
var _base_pts: PackedVector2Array = PackedVector2Array()
var _top_pts: PackedVector2Array  = PackedVector2Array()

var _col: float = 0.0
var _row: float = 0.0
var _tile_w: float = 2.0
var _tile_d: float = 2.0
var _height: float = 40.0
var _wall_color: Color = Color.WHITE
var _roof_color: Color = Color.GRAY
var _accent: Color     = Color.YELLOW
var _building_type: String = "flat"

var _window_lit: Array[bool] = []
var _neon_alpha: float = 1.0
var _input_area: Area2D = null


func setup(def: Dictionary) -> void:
	building_def  = def
	building_id   = def.get("id", "")
	_col          = float(def.get("col", 0))
	_row          = float(def.get("row", 0))
	_tile_w       = float(def.get("tile_w", 2))
	_tile_d       = float(def.get("tile_d", 2))
	_height       = float(def.get("height", 40))
	_wall_color   = def.get("wall_color", Color.WHITE)
	_roof_color   = def.get("roof_color", Color.GRAY)
	_accent       = def.get("accent", Color.YELLOW)
	_building_type = def.get("type", "flat")

	# Anchor = base center of the building footprint.
	var anchor: Vector2 = IsoUtils.grid_to_screen(
		_col + _tile_w * 0.5,
		_row + _tile_d * 0.5
	)
	position = anchor

	# Depth sort by center of footprint (higher = drawn in front).
	depth_sort_value = IsoUtils.depth_key(_col + _tile_w * 0.5, _row + _tile_d * 0.5)

	_build_local_geometry(anchor)
	_randomize_windows()
	_build_input_area()
	queue_redraw()


## Convert 4 world-space base corners to local space by subtracting anchor.
func _build_local_geometry(anchor: Vector2) -> void:
	var tl_w: Vector2 = IsoUtils.grid_to_screen(_col, _row)
	var tr_w: Vector2 = IsoUtils.grid_to_screen(_col + _tile_w, _row)
	var br_w: Vector2 = IsoUtils.grid_to_screen(_col + _tile_w, _row + _tile_d)
	var bl_w: Vector2 = IsoUtils.grid_to_screen(_col, _row + _tile_d)

	var tl: Vector2 = tl_w - anchor
	var tr: Vector2 = tr_w - anchor
	var br: Vector2 = br_w - anchor
	var bl: Vector2 = bl_w - anchor

	_base_pts = PackedVector2Array([tl, tr, br, bl])

	var vy: float = -_height
	_top_pts = PackedVector2Array([
		tl + Vector2(0.0, vy),
		tr + Vector2(0.0, vy),
		br + Vector2(0.0, vy),
		bl + Vector2(0.0, vy)
	])


func _randomize_windows() -> void:
	_window_lit.clear()
	for i: int in 60:
		_window_lit.append(randf() < 0.70)


func _build_input_area() -> void:
	if _building_type == "park":
		return
	if _input_area != null:
		_input_area.queue_free()
	_input_area = Area2D.new()
	_input_area.name = "InputArea"
	_input_area.collision_layer = 2
	_input_area.collision_mask  = 0
	var poly: CollisionPolygon2D = CollisionPolygon2D.new()
	# Use top face (roof polygon) as tap hitbox — already in local space.
	poly.polygon = _top_pts
	_input_area.add_child(poly)
	add_child(_input_area)
	_input_area.input_event.connect(_on_area_input)


func _on_area_input(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton:
		var mbe: InputEventMouseButton = event as InputEventMouseButton
		if mbe.pressed and mbe.button_index == MOUSE_BUTTON_LEFT:
			tapped.emit(building_id)
	elif event is InputEventScreenTouch:
		var ste: InputEventScreenTouch = event as InputEventScreenTouch
		if ste.pressed:
			tapped.emit(building_id)


func _process(_delta: float) -> void:
	if building_id == "casino":
		_neon_alpha = sin(Time.get_ticks_msec() / 400.0) * 0.3 + 0.7
		queue_redraw()


func _draw() -> void:
	if building_def.is_empty():
		return
	match _building_type:
		"park":   _draw_park()
		"peaked": _draw_peaked_building()
		_:        _draw_flat_building()
	if is_selected or is_interactive:
		_draw_selection_glow()
	_draw_label()


# ─────────────────────────────────────────────
# BASE ISOMETRIC BOX
# ─────────────────────────────────────────────
func _draw_flat_building() -> void:
	_draw_shadow()
	_draw_left_face()
	_draw_right_face()
	_draw_roof_face()
	_draw_windows()
	_draw_unique_details()


func _draw_peaked_building() -> void:
	_draw_shadow()
	_draw_left_face()
	_draw_right_face()
	_draw_peaked_roof()
	_draw_windows()
	_draw_unique_details()


func _draw_shadow() -> void:
	var offset: Vector2 = Vector2(6.0, 4.0)
	var pts: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in _base_pts:
		pts.append(p + offset)
	draw_colored_polygon(pts, Color(0.0, 0.0, 0.0, 0.18))


func _draw_left_face() -> void:
	var pts: PackedVector2Array = PackedVector2Array([
		_top_pts[0], _top_pts[3], _base_pts[3], _base_pts[0]
	])
	draw_colored_polygon(pts, IsoUtils.color_shade(_wall_color, 0.85))
	draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]]),
		IsoUtils.color_shade(_wall_color, 0.55), 0.8)


func _draw_right_face() -> void:
	var pts: PackedVector2Array = PackedVector2Array([
		_top_pts[1], _top_pts[2], _base_pts[2], _base_pts[1]
	])
	draw_colored_polygon(pts, IsoUtils.color_shade(_wall_color, 0.70))
	draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]]),
		IsoUtils.color_shade(_wall_color, 0.45), 0.8)


func _draw_roof_face() -> void:
	draw_colored_polygon(_top_pts, _roof_color)
	var accent_col: Color = Color(_accent.r, _accent.g, _accent.b, 0.6)
	draw_polyline(PackedVector2Array([
		_top_pts[0], _top_pts[1], _top_pts[2], _top_pts[3], _top_pts[0]
	]), accent_col, 2.0)
	draw_line(_top_pts[0], _top_pts[3], Color(1.0, 1.0, 1.0, 0.2), 1.5)


func _draw_peaked_roof() -> void:
	# Ridge at building top-center, elevated by half height again.
	var ridge: Vector2 = Vector2(0.0, -_height * 1.5)
	var front: PackedVector2Array = PackedVector2Array([_top_pts[3], _top_pts[2], ridge])
	draw_colored_polygon(front, IsoUtils.color_shade(_roof_color, 0.84))
	var back: PackedVector2Array = PackedVector2Array([_top_pts[0], _top_pts[1], ridge])
	draw_colored_polygon(back, _roof_color)
	draw_line(ridge, ridge + Vector2(0.0, 4.0), IsoUtils.color_shade(_roof_color, 0.7), 2.0)


func _draw_windows() -> void:
	if _building_type == "park":
		return
	_draw_windows_on_face(
		PackedVector2Array([_top_pts[0], _top_pts[3], _base_pts[3], _base_pts[0]]), true
	)
	_draw_windows_on_face(
		PackedVector2Array([_top_pts[1], _top_pts[2], _base_pts[2], _base_pts[1]]), false
	)


func _draw_windows_on_face(face: PackedVector2Array, is_left: bool) -> void:
	var rows_n: int = 3
	var cols_n: int = clampi(int(_tile_w) * 2, 2, 6)
	var top_left: Vector2  = face[0]
	var top_right: Vector2 = face[1] if not is_left else face[3]
	var step_col: Vector2  = (top_right - top_left) / float(cols_n + 1)
	var step_row: Vector2  = Vector2(0.0, _height * 0.9 / float(rows_n + 1))

	for r: int in rows_n:
		for c: int in cols_n:
			var lit: bool = _window_lit[(r * cols_n + c) % _window_lit.size()]
			var wo: Vector2 = top_left + step_col * (float(c) + 0.8) + step_row * (float(r) + 0.8)
			var win_color: Color
			if lit:
				win_color = Color(1.0, 0.94, 0.7, 0.9)
				draw_rect(Rect2(wo - Vector2(2, 2), Vector2(9, 11)), Color(1.0, 0.9, 0.4, 0.12))
			else:
				win_color = Color(0.39, 0.51, 0.71, 0.35)
			draw_rect(Rect2(wo, Vector2(5, 7)), win_color)


# ─────────────────────────────────────────────
# UNIQUE BUILDING DETAILS  (all local-space)
# ─────────────────────────────────────────────
func _draw_unique_details() -> void:
	match building_id:
		"home":      _draw_home_details()
		"workplace": _draw_workplace_details()
		"bank":      _draw_bank_details()
		"gym":       _draw_gym_details()
		"bar":       _draw_bar_details()
		"casino":    _draw_casino_details()
		"hospital":  _draw_hospital_details()
		"friends":   _draw_friends_details()


func _draw_home_details() -> void:
	var door_pos: Vector2 = _base_pts[3] + Vector2(4.0, -16.0)
	draw_rect(Rect2(door_pos, Vector2(6.0, 10.0)), Color("#4a3520"))
	draw_circle(door_pos + Vector2(5.0, 5.0), 1.2, Color("#f5c842"))
	var chimney: Vector2 = _top_pts[1] + Vector2(-8.0, -8.0)
	draw_rect(Rect2(chimney, Vector2(5.0, 10.0)), Color("#b8a898"))
	for i: int in 3:
		draw_circle(chimney + Vector2(2.5, -5.0 - float(i) * 4.0), 2.5 + float(i), Color(0.78, 0.78, 0.78, 0.2))


func _draw_workplace_details() -> void:
	var lobby: Vector2 = _base_pts[3] + Vector2(3.0, -14.0)
	draw_rect(Rect2(lobby, Vector2(12.0, 14.0)), Color(0.7, 0.86, 1.0, 0.7))
	draw_line(lobby + Vector2(6, 0), lobby + Vector2(6, 14), Color(0.5, 0.7, 0.9, 0.8), 1.0)
	var antenna: Vector2 = _top_pts[0] + Vector2(8.0, -20.0)
	draw_line(antenna + Vector2(0, 20), antenna, Color(0.7, 0.7, 0.8), 1.5)
	draw_line(antenna + Vector2(-4, 6), antenna + Vector2(4, 6), Color(0.7, 0.7, 0.8), 1.5)
	draw_rect(Rect2(_top_pts[0] + Vector2(4, -8), Vector2(8, 5)), IsoUtils.color_shade(_roof_color, 0.8))


func _draw_bank_details() -> void:
	for i: int in 3:
		var t: float = (float(i) + 0.5) / 3.0
		var cb: Vector2 = _base_pts[3].lerp(_base_pts[0], t)
		var ct: Vector2 = _top_pts[3].lerp(_top_pts[0], t)
		draw_line(cb, ct, Color(1.0, 1.0, 0.9, 0.6), 2.5)
	var ped_c: Vector2 = _top_pts[3].lerp(_top_pts[0], 0.5) + Vector2(0.0, -8.0)
	draw_colored_polygon(PackedVector2Array([_top_pts[3], _top_pts[0], ped_c]),
		IsoUtils.color_shade(_wall_color, 0.95))
	var flag_base: Vector2 = _top_pts[0] + Vector2(4.0, 0.0)
	draw_line(flag_base, flag_base + Vector2(0.0, -18.0), Color(0.7, 0.7, 0.7), 1.5)
	draw_colored_polygon(PackedVector2Array([
		flag_base + Vector2(0, -18), flag_base + Vector2(10, -15), flag_base + Vector2(0, -12)
	]), _accent)


func _draw_gym_details() -> void:
	var wo: Vector2 = _top_pts[3] + Vector2(3.0, _height * 0.2)
	var ww: float = (_base_pts[3] - _base_pts[0]).length() * 0.75
	var wh: float = _height * 0.45
	draw_rect(Rect2(wo, Vector2(ww, wh)), Color(1.0, 0.95, 0.8, 0.55))
	for i: int in 3:
		var x: float = wo.x + ww * float(i + 1) / 4.0
		draw_line(Vector2(x, wo.y), Vector2(x, wo.y + wh), Color(0.6, 0.7, 0.8, 0.7), 1.0)
	draw_string(ThemeDB.fallback_font, wo + Vector2(ww * 0.3, -4.0),
		"GYM", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, _accent)
	var sky_pos: Vector2 = (_top_pts[0] + _top_pts[2]) * 0.5 + Vector2(-8, -4)
	draw_rect(Rect2(sky_pos, Vector2(16, 8)), Color(0.7, 0.9, 1.0, 0.6))


func _draw_bar_details() -> void:
	var rows_c: int = int(_height / 7.0)
	for r: int in rows_c:
		var t: float = float(r) / float(rows_c)
		var lp: Vector2 = _top_pts[3].lerp(_base_pts[3], t)
		var rp: Vector2 = _top_pts[0].lerp(_base_pts[0], t)
		draw_line(lp, rp, Color(0.0, 0.0, 0.0, 0.07), 0.8)
	var aw: PackedVector2Array = PackedVector2Array([
		_top_pts[3] + Vector2(0, _height * 0.65),
		_top_pts[0] + Vector2(0, _height * 0.65),
		_base_pts[0] + Vector2(0, -_height * 0.1),
		_base_pts[3] + Vector2(0, -_height * 0.1)
	])
	draw_colored_polygon(aw, Color(0.55, 0.3, 0.7, 0.85))
	var sign_p: Vector2 = _top_pts[1] + Vector2(-20.0, _height * 0.3)
	draw_rect(Rect2(sign_p - Vector2(2, 2), Vector2(28, 12)), Color(0.1, 0.0, 0.2, 0.8))
	draw_string(ThemeDB.fallback_font, sign_p, "BAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, _accent)


func _draw_casino_details() -> void:
	var neon_col: Color = Color(_accent.r, _accent.g, _accent.b, _neon_alpha)
	draw_polyline(PackedVector2Array([
		_top_pts[0], _top_pts[1], _top_pts[2], _top_pts[3], _top_pts[0]
	]), neon_col, 2.5)
	var sign_p: Vector2 = _top_pts[1] + Vector2(-32.0, _height * 0.25)
	draw_rect(Rect2(sign_p - Vector2(2, 2), Vector2(38, 12)), Color(0.0, 0.0, 0.1, 0.9))
	draw_string(ThemeDB.fallback_font, sign_p, "CASINO", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, _accent)
	var door: Vector2 = _base_pts[2] + Vector2(-8.0, -12.0)
	draw_rect(Rect2(door, Vector2(7.0, 11.0)), _accent)
	var spire_base: Vector2 = (_top_pts[0] + _top_pts[2]) * 0.5
	draw_line(spire_base, spire_base + Vector2(0.0, -20.0), _accent, 2.0)
	draw_circle(spire_base + Vector2(0.0, -20.0), 3.0, _accent)


func _draw_hospital_details() -> void:
	var cc: Vector2 = _top_pts[3] + (_base_pts[3] - _top_pts[3]) * 0.45
	cc.x += (_base_pts[0] - _base_pts[3]).x * 0.3
	draw_rect(Rect2(cc + Vector2(-3.0, -8.0), Vector2(6.0, 16.0)), Color("#eb5757"))
	draw_rect(Rect2(cc + Vector2(-8.0, -3.0), Vector2(16.0, 6.0)), Color("#eb5757"))
	var dm: Vector2 = (_base_pts[3] + _base_pts[0]) * 0.5
	draw_rect(Rect2(dm + Vector2(-7.0, -12.0), Vector2(6.0, 12.0)), Color(0.9, 0.95, 1.0, 0.9))
	draw_rect(Rect2(dm + Vector2(1.0, -12.0), Vector2(6.0, 12.0)), Color(0.9, 0.95, 1.0, 0.9))
	draw_arc(dm + Vector2(0.0, -12.0), 7.0, PI, 0.0, 12, Color(0.9, 0.95, 1.0, 0.8), 1.5)


func _draw_friends_details() -> void:
	var door: Vector2 = _base_pts[3] + Vector2(4.0, -12.0)
	draw_rect(Rect2(door, Vector2(5.0, 11.0)), Color("#5a4030"))
	draw_circle(door + Vector2(4.0, 6.0), 1.2, Color(0.8, 0.8, 0.85))
	var box: Vector2 = _base_pts[0] + Vector2(4.0, -10.0)
	draw_rect(Rect2(box, Vector2(6.0, 5.0)), Color(0.2, 0.45, 0.8))
	draw_rect(Rect2(box + Vector2(5.0, -6.0), Vector2(1.5, 6.0)), Color(0.5, 0.35, 0.25))
	draw_rect(Rect2(box + Vector2(5.5, -6.5), Vector2(5.0, 3.0)), Color(0.85, 0.2, 0.2))
	draw_rect(Rect2(_base_pts[3] + Vector2(2.0, -3.0), Vector2(12.0, 4.0)), Color(0.6, 0.4, 0.3, 0.8))


# ─────────────────────────────────────────────
# PARK  (special — no box, origin = footprint center)
# ─────────────────────────────────────────────
func _draw_park() -> void:
	# Draw brighter grass tiles in local space.
	for dc: int in range(int(_tile_w)):
		for dr: int in range(int(_tile_d)):
			# World corners → local.
			var world_anchor: Vector2 = IsoUtils.grid_to_screen(_col + _tile_w * 0.5, _row + _tile_d * 0.5)
			var world_pts: PackedVector2Array = IsoUtils.tile_corners(_col + float(dc), _row + float(dr))
			var local_pts: PackedVector2Array = PackedVector2Array()
			for p: Vector2 in world_pts:
				local_pts.append(p - world_anchor)
			var col: Color = Color("#6aba50") if (dc + dr) % 2 == 0 else Color("#78ca5a")
			draw_colored_polygon(local_pts, col)

	# Everything relative to local origin (0,0) = park center.
	_draw_ellipse_fill(Vector2.ZERO, Vector2(22.0, 11.0), Color(0.48, 0.72, 0.84, 0.65))
	_draw_ellipse_outline(Vector2.ZERO, Vector2(24.0, 12.0), Color("#7ab8d4"), 3.0)
	_draw_ellipse_fill(Vector2.ZERO, Vector2(12.0, 6.0), Color(0.38, 0.62, 0.78, 0.7))
	# Fountain spout.
	draw_line(Vector2.ZERO, Vector2(0.0, -14.0), Color(0.6, 0.85, 1.0, 0.7), 2.0)
	for i: int in 3:
		var angle: float = PI * 0.35 + float(i) * 0.32
		draw_circle(Vector2(0.0, -14.0) + Vector2(cos(angle), sin(angle)) * 5.0, 1.8, Color(0.7, 0.9, 1.0, 0.6))
	# Bench.
	draw_rect(Rect2(Vector2(16.0, -7.0), Vector2(14, 3)), Color(0.7, 0.5, 0.3))
	draw_line(Vector2(18.0, -7.0), Vector2(18.0, -3.0), Color(0.6, 0.4, 0.2), 1.5)
	draw_line(Vector2(28.0, -7.0), Vector2(28.0, -3.0), Color(0.6, 0.4, 0.2), 1.5)
	draw_rect(Rect2(Vector2(16.0, -11.0), Vector2(14, 2)), Color(0.6, 0.4, 0.2))
	# Flowers.
	var fpos: Array[Vector2] = [Vector2(-22, -3), Vector2(22, -5), Vector2(-10, 10), Vector2(8, 12)]
	var fcol: Array[Color]   = [Color("#eb5757"), Color("#f5c842"), Color("#bc80bd"), Color("#6fcf97")]
	for i: int in 4:
		for j: int in 5:
			var fa: float = float(j) * TAU / 5.0
			draw_circle(fpos[i] + Vector2(cos(fa), sin(fa) * 0.5) * 3.0, 1.5, fcol[i])


func _draw_ellipse_fill(center: Vector2, radii: Vector2, color: Color) -> void:
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in 24:
		var a: float = float(i) * TAU / 24.0
		pts.append(center + Vector2(cos(a) * radii.x, sin(a) * radii.y))
	draw_colored_polygon(pts, color)


func _draw_ellipse_outline(center: Vector2, radii: Vector2, color: Color, width: float) -> void:
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in 24:
		var a: float = float(i) * TAU / 24.0
		pts.append(center + Vector2(cos(a) * radii.x, sin(a) * radii.y))
	pts.append(pts[0])
	draw_polyline(pts, color, width)


# ─────────────────────────────────────────────
# GLOW + LABEL
# ─────────────────────────────────────────────
func _draw_selection_glow() -> void:
	var glow_col: Color
	if is_selected:
		glow_col = _accent
	else:
		glow_col = Color(_accent.r, _accent.g, _accent.b, 0.3)

	var center: Vector2 = Vector2.ZERO
	for p: Vector2 in _top_pts:
		center += p
	center /= 4.0
	var expanded: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in _top_pts:
		expanded.append(p + (p - center).normalized() * 3.0)
	expanded.append(expanded[0])
	draw_polyline(expanded, glow_col, 2.0)


func _draw_label() -> void:
	var lbl: String = building_def.get("name", "")
	if lbl.is_empty():
		return
	# Label drawn below the base center (which is at local origin).
	var lx: float = -float(lbl.length()) * 3.5
	var bg_r: Rect2 = Rect2(Vector2(lx - 4.0, 10.0), Vector2(float(lbl.length()) * 7.0 + 8.0, 13.0))
	draw_rect(bg_r, Color(0.0, 0.0, 0.0, 0.6))
	draw_string(ThemeDB.fallback_font, Vector2(lx, 21.0), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color.WHITE)
