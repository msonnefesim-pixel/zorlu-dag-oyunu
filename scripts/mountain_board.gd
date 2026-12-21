extends Control

const BOARD_SIZE: int = 7

var ambience_time: float = 0.0
var mountain_style: int = 0
var snake_active: bool = false
var rockfall_active: bool = false
var snow_active: bool = false
var camera_row: int = BOARD_SIZE - 1
var camera_offset: float = 0.0
var camera_tween: Tween
var redraw_accumulator: float = 0.0
const AMBIENCE_REDRAW_INTERVAL: float = 1.0 / 20.0

func set_mountain_style(style: int) -> void:
	mountain_style = clampi(style, 0, 3)
	queue_redraw()

func set_snake_active(value: bool) -> void:
	snake_active = value
	queue_redraw()

func set_rockfall_active(value: bool) -> void:
	rockfall_active = value
	queue_redraw()

func set_snow_active(value: bool) -> void:
	snow_active = value
	queue_redraw()

func get_camera_offset() -> float:
	return camera_offset

func set_camera_row(player_row: int) -> void:
	var target_row: int = clampi(player_row, 0, BOARD_SIZE - 1)
	# _animate_climber_move kamera hedefini önceden ayarlar. Aynı hedefle
	# gelen _refresh_board çağrısı devam eden yumuşak kamera tween'ini kesmemeli.
	if target_row == camera_row:
		return
	camera_row = target_row
	var step_y: float = size.y * 0.126
	var target_offset: float = float(BOARD_SIZE - 1 - target_row) * step_y * 0.45
	if camera_tween != null and camera_tween.is_running():
		camera_tween.kill()
	_set_camera_offset(target_offset)

func animate_camera_to_row(player_row: int, duration: float) -> float:
	camera_row = clampi(player_row, 0, BOARD_SIZE - 1)
	var step_y: float = size.y * 0.126
	var target_offset: float = float(BOARD_SIZE - 1 - camera_row) * step_y * 0.45
	if camera_tween != null and camera_tween.is_running():
		camera_tween.kill()
	camera_tween = create_tween()
	camera_tween.set_trans(Tween.TRANS_CUBIC)
	camera_tween.set_ease(Tween.EASE_IN_OUT)
	camera_tween.tween_method(Callable(self, "_set_camera_offset"), camera_offset, target_offset, duration)
	return target_offset

func _set_camera_offset(value: float) -> void:
	camera_offset = value
	_layout_terrain_tiles()
	queue_redraw()

func _palette() -> Dictionary:
	match mountain_style:
		0:
			return {"rock": Color("#6f5147"), "face": Color("#9c6b56"), "shadow": Color("#171d25"), "ridge": Color("#c28b70"), "snow": Color("#d6c7bb"), "fog": Color("#b7c3cb")}
		1:
			return {"rock": Color("#46515e"), "face": Color("#7c8794"), "shadow": Color("#101923"), "ridge": Color("#aeb9c3"), "snow": Color("#d5e0e8"), "fog": Color("#c3d0d9")}
		2:
			return {"rock": Color("#627c8b"), "face": Color("#9ebbc8"), "shadow": Color("#172b3b"), "ridge": Color("#d7edf5"), "snow": Color("#f1fbff"), "fog": Color("#dcecf2")}
		_:
			return {"rock": Color("#34566b"), "face": Color("#77b5cd"), "shadow": Color("#071b2b"), "ridge": Color("#a8e6f8"), "snow": Color("#e8faff"), "fog": Color("#c8e9f4")}

func _ready() -> void:
	clip_contents = true
	set_process(true)
	queue_redraw()

func _process(delta: float) -> void:
	ambience_time = fmod(ambience_time + delta, 120.0)
	redraw_accumulator += delta
	if redraw_accumulator >= AMBIENCE_REDRAW_INTERVAL:
		redraw_accumulator = fmod(redraw_accumulator, AMBIENCE_REDRAW_INTERVAL)
		queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_layout_terrain_tiles()

func _layout_terrain_tiles() -> void:
	# Arrange climbing holds like a broken natural cliff face, not horizontal
	# rows. Logical indices remain unchanged for the Minesweeper solver.
	var base_w: float = clampf(size.x * 0.062, 34.0, 56.0)
	var base_h: float = clampf(size.y * 0.095, 30.0, 44.0)
	var center_x: float = size.x * 0.5
	var start_y: float = size.y * 0.055
	# Give each foothold breathing room so the seven-column puzzle reads as
	# separate rock shelves on the cliff, while the full vertical wall stays visible.
	var horizontal_span: float = size.x * 0.84
	var vertical_span: float = size.y * 0.89
	for i in range(mini(get_child_count(), BOARD_SIZE * BOARD_SIZE)):
		var row: int = int(i / BOARD_SIZE)
		var col: int = i % BOARD_SIZE
		# Kareler artik cetvel gibi siralanmaz: dag yuzeyindeki dogal cikintilara
		# dagilmis tutamaklar gibi saga-sola kirilarak ilerler.
		var row_phase: float = float(row) * 1.13
		var col_phase: float = float(col) * 1.47 + row_phase
		var stagger: float = sin(row_phase + float(col) * 0.82) * size.x * 0.095
		var ledge_break: float = cos(col_phase * 0.73) * size.x * 0.045
		var x_ratio: float = (float(col) - 3.0) / 3.0
		var y_ratio: float = float(row) / float(BOARD_SIZE - 1)
		var x: float = center_x + x_ratio * horizontal_span * 0.5 + stagger + ledge_break
		var y: float = start_y + y_ratio * vertical_span
		y += sin(float(i) * 1.91) * base_h * 0.34
		y += cos(float(col) * 1.67 + float(row) * 0.91) * base_h * 0.16
		var size_variation: float = 0.84 + float((i * 11 + row * 5) % 8) * 0.045
		var tile_w: float = base_w * size_variation
		var tile_h: float = base_h * (0.88 + float((i * 7) % 5) * 0.065)
		var tile := get_child(i) as Control
		tile.position = Vector2(x - tile_w * 0.5, y - tile_h * 0.5 + camera_offset)
		tile.size = Vector2(tile_w, tile_h)
		tile.custom_minimum_size = Vector2(tile_w, tile_h)
		tile.add_theme_font_size_override("font_size", int(clampf(tile_h * 0.55, 15.0, 25.0)))

func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 20.0 or h < 20.0:
		return
	var p := _palette()
	draw_rect(Rect2(Vector2.ZERO, size), Color("#101923"))
	draw_set_transform(Vector2(0.0, camera_offset * 0.24), 0.0, Vector2.ONE)
	# Distant mountain range and a deep valley establish a wide outdoor scene.
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, h * 0.36), Vector2(w * 0.12, h * 0.13), Vector2(w * 0.25, h * 0.31),
		Vector2(w * 0.39, h * 0.08), Vector2(w * 0.56, h * 0.32), Vector2(w * 0.73, h * 0.11),
		Vector2(w, h * 0.35), Vector2(w, h), Vector2(0, h)
	]), Color("#263746"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, h * 0.56), Vector2(w * 0.17, h * 0.34), Vector2(w * 0.31, h * 0.49),
		Vector2(w * 0.47, h * 0.25), Vector2(w * 0.66, h * 0.51), Vector2(w * 0.83, h * 0.29),
		Vector2(w, h * 0.53), Vector2(w, h), Vector2(0, h)
	]), Color("#1b2a36"))
	# The foreground is a single towering cliff face, not a flat board.
	var cliff := PackedVector2Array([
		Vector2(w * 0.06, h), Vector2(w * 0.13, h * 0.79), Vector2(w * 0.09, h * 0.64),
		Vector2(w * 0.22, h * 0.49), Vector2(w * 0.20, h * 0.34), Vector2(w * 0.37, h * 0.22),
		Vector2(w * 0.47, h * 0.04), Vector2(w * 0.57, h * 0.20), Vector2(w * 0.75, h * 0.29),
		Vector2(w * 0.82, h * 0.47), Vector2(w * 0.96, h * 0.65), Vector2(w, h)
	])
	draw_colored_polygon(cliff, p["rock"])
	# ANA DAG GOVDESI: genis, kesintisiz ve belirgin kaya duvari.
	# Saydam bir leke yerine uc buyuk, opak kaya duzlugu kullanilir.
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.075, h), Vector2(w * 0.14, h * 0.72),
		Vector2(w * 0.12, h * 0.57), Vector2(w * 0.29, h * 0.39),
		Vector2(w * 0.405, h * 0.19), Vector2(w * 0.47, h * 0.045),
		Vector2(w * 0.50, h * 0.10), Vector2(w * 0.43, h * 0.48),
		Vector2(w * 0.37, h * 0.72), Vector2(w * 0.42, h)
	]), p["face"].lightened(0.10))
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.50, h * 0.10), Vector2(w * 0.57, h * 0.21),
		Vector2(w * 0.73, h * 0.31), Vector2(w * 0.84, h * 0.52),
		Vector2(w * 0.94, h * 0.78), Vector2(w * 0.97, h),
		Vector2(w * 0.58, h), Vector2(w * 0.61, h * 0.72),
		Vector2(w * 0.55, h * 0.49), Vector2(w * 0.50, h * 0.10)
	]), p["rock"].darkened(0.16))
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.405, h * 0.19), Vector2(w * 0.47, h * 0.045),
		Vector2(w * 0.50, h * 0.10), Vector2(w * 0.43, h * 0.48),
		Vector2(w * 0.37, h * 0.72), Vector2(w * 0.29, h * 0.39)
	]), p["ridge"].darkened(0.12))
	# Buyuk dag duzlugu: ekrani kaplayan tek bir duvar degil, zirveden
	# tabana inen uc okunakli kaya parcasi ve aralarinda derin yariklar.
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.16, h * 0.98), Vector2(w * 0.22, h * 0.70),
		Vector2(w * 0.19, h * 0.56), Vector2(w * 0.34, h * 0.39),
		Vector2(w * 0.43, h * 0.22), Vector2(w * 0.47, h * 0.10),
		Vector2(w * 0.40, h * 0.51), Vector2(w * 0.34, h * 0.76),
		Vector2(w * 0.38, h * 0.98)
	]), Color(p["face"].r, p["face"].g, p["face"].b, 0.72))
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.51, h * 0.13), Vector2(w * 0.60, h * 0.29),
		Vector2(w * 0.78, h * 0.40), Vector2(w * 0.88, h * 0.65),
		Vector2(w * 0.96, h * 0.98), Vector2(w * 0.63, h * 0.98),
		Vector2(w * 0.67, h * 0.73), Vector2(w * 0.57, h * 0.48)
	]), Color(p["rock"].r, p["rock"].g, p["rock"].b, 0.78))
	# Kaya duvarinin keskin omuzlari ve derin catlaklari.
	draw_line(Vector2(w * 0.22, h * 0.57), Vector2(w * 0.34, h * 0.43), p["ridge"].lightened(0.08), w * 0.009, true)
	draw_line(Vector2(w * 0.34, h * 0.43), Vector2(w * 0.43, h * 0.22), p["ridge"].lightened(0.08), w * 0.007, true)
	draw_line(Vector2(w * 0.61, h * 0.31), Vector2(w * 0.76, h * 0.43), p["shadow"].darkened(0.08), w * 0.018, true)
	# Isik alan zirve omzu ve derin kaya kirigi.
	draw_line(Vector2(w * 0.47, h * 0.06), Vector2(w * 0.39, h * 0.40), p["ridge"].lightened(0.18), w * 0.012, true)
	draw_line(Vector2(w * 0.58, h * 0.25), Vector2(w * 0.77, h * 0.61), p["shadow"].darkened(0.10), w * 0.025, true)
	# Buyuk kaya omuzlari ve derin yariklar, dag yuzeyini bolumlere ayirir.
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.12, h * 0.56), Vector2(w * 0.28, h * 0.42), Vector2(w * 0.39, h * 0.47),
		Vector2(w * 0.31, h * 0.55), Vector2(w * 0.18, h * 0.66)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.22))
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.60, h * 0.37), Vector2(w * 0.77, h * 0.43), Vector2(w * 0.88, h * 0.59),
		Vector2(w * 0.75, h * 0.55), Vector2(w * 0.66, h * 0.48)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.20))
	draw_line(Vector2(w * 0.34, h * 0.48), Vector2(w * 0.28, h * 0.82), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.72), w * 0.018, true)
	draw_line(Vector2(w * 0.68, h * 0.49), Vector2(w * 0.77, h * 0.88), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.68), w * 0.022, true)
	# Massive side buttresses frame the playable cliff and make the wall feel taller.
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, h * 0.18), Vector2(w * 0.075, h * 0.11), Vector2(w * 0.145, h * 0.30),
		Vector2(w * 0.105, h * 0.54), Vector2(w * 0.16, h * 0.77), Vector2(w * 0.09, h), Vector2(0, h)
	]), p["shadow"].lightened(0.08))
	draw_colored_polygon(PackedVector2Array([
		Vector2(w, h * 0.12), Vector2(w * 0.925, h * 0.20), Vector2(w * 0.875, h * 0.39),
		Vector2(w * 0.93, h * 0.61), Vector2(w * 0.88, h * 0.83), Vector2(w * 0.96, h), Vector2(w, h)
	]), p["shadow"].lightened(0.05))
	# Jagged overhangs bite into both sides of the cliff, framing the climb.
	# Their lit lips and dark undersides create a stronger sense of vertical depth.
	for shelf in range(4):
		var side: float = -1.0 if shelf % 2 == 0 else 1.0
		var y: float = h * (0.25 + float(shelf) * 0.17)
		var x: float = w * (0.045 if side < 0.0 else 0.955)
		var reach: float = w * (0.075 + float(shelf % 3) * 0.018)
		var ledge := PackedVector2Array([
			Vector2(x, y - h * 0.018),
			Vector2(x + side * reach * 0.42, y - h * 0.032),
			Vector2(x + side * reach, y + h * 0.012),
			Vector2(x + side * reach * 0.72, y + h * 0.036),
			Vector2(x + side * reach * 0.18, y + h * 0.021)
		])
		draw_colored_polygon(ledge, p["shadow"].lightened(0.10))
		draw_line(ledge[0], ledge[2], Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.52), 2.2, true)
		draw_line(ledge[2], ledge[3], Color("#080e14", 0.82), 3.0, true)
		# Small fractured teeth hang beneath the overhang, not on puzzle holds.
		for tooth in range(3):
			var tx: float = x + side * reach * (0.34 + float(tooth) * 0.22)
			var ty: float = y + h * 0.024
			var tooth_h: float = h * (0.012 + float((tooth + shelf) % 3) * 0.006)
			draw_colored_polygon(PackedVector2Array([
				Vector2(tx - 2.5, ty), Vector2(tx + 2.5, ty),
				Vector2(tx + side * 0.6, ty + tooth_h)
			]), p["shadow"].darkened(0.18))
	# Tall exposed ribs catch light along the edges of the mountain wall.
	for rib in range(4):
		var rib_y: float = h * (0.24 + float(rib) * 0.17)
		var left_x: float = w * (0.055 + float(rib % 2) * 0.025)
		var right_x: float = w * (0.945 - float(rib % 2) * 0.025)
		draw_line(Vector2(left_x, rib_y), Vector2(left_x + w * 0.025, rib_y + h * 0.12), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.34), 2.4, true)
		draw_line(Vector2(right_x, rib_y), Vector2(right_x - w * 0.024, rib_y + h * 0.13), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.28), 2.2, true)
	# Broad fractured shelves on the outer wall add strong scale cues.
	for ledge in range(3):
		var ledge_y: float = h * (0.43 + float(ledge) * 0.19)
		var ledge_w: float = w * (0.075 + float(ledge % 2) * 0.018)
		draw_colored_polygon(PackedVector2Array([
			Vector2(0, ledge_y), Vector2(ledge_w * 0.62, ledge_y - h * 0.018),
			Vector2(ledge_w, ledge_y + h * 0.012), Vector2(ledge_w * 0.82, ledge_y + h * 0.045),
			Vector2(0, ledge_y + h * 0.036)
		]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.72))
		draw_colored_polygon(PackedVector2Array([
			Vector2(w, ledge_y + h * 0.015), Vector2(w - ledge_w * 0.82, ledge_y + h * 0.025),
			Vector2(w - ledge_w, ledge_y - h * 0.012), Vector2(w - ledge_w * 0.54, ledge_y - h * 0.022),
			Vector2(w, ledge_y - h * 0.005)
		]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.68))
	# Cold biomes leave visible snow crowns on the high side ridges.
	if mountain_style >= 2:
		# Snow crowns use layered strokes instead of narrow concave polygons;
		# this avoids renderer triangulation failures on small mobile viewports.
		draw_line(Vector2(0, h * 0.18), Vector2(w * 0.075, h * 0.11), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.82), 5.0, true)
		draw_line(Vector2(w * 0.075, h * 0.11), Vector2(w * 0.115, h * 0.20), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.78), 4.0, true)
		draw_line(Vector2(w, h * 0.12), Vector2(w * 0.925, h * 0.20), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.76), 5.0, true)
		draw_line(Vector2(w * 0.925, h * 0.20), Vector2(w * 0.895, h * 0.28), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.72), 3.5, true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.48, h * 0.05), Vector2(w * 0.57, h * 0.20), Vector2(w * 0.75, h * 0.29),
		Vector2(w * 0.82, h * 0.47), Vector2(w * 0.96, h * 0.65), Vector2(w, h),
		Vector2(w * 0.67, h), Vector2(w * 0.63, h * 0.61), Vector2(w * 0.56, h * 0.39)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.62))
	# Deep cliff cuts are drawn as layered strokes to avoid invalid polygon meshes.
	draw_line(Vector2(w * 0.025, h * 0.30), Vector2(w * 0.12, h), Color("#080f17", 0.82), w * 0.045, true)
	draw_line(Vector2(w * 0.975, h * 0.28), Vector2(w * 0.90, h), Color("#080f17", 0.86), w * 0.045, true)
	draw_line(Vector2(w * 0.035, h * 0.34), Vector2(w * 0.17, h * 0.94), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.82), w * 0.035, true)
	draw_line(Vector2(w * 0.965, h * 0.33), Vector2(w * 0.87, h * 0.94), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.82), w * 0.035, true)
	for cut in range(5):
		var cut_y: float = h * (0.39 + float(cut) * 0.105)
		draw_line(Vector2(w * 0.105, cut_y), Vector2(w * (0.14 + float(cut % 2) * 0.018), cut_y + h * 0.045), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.42), 2.2, true)
		draw_line(Vector2(w * 0.91, cut_y + h * 0.025), Vector2(w * (0.865 - float(cut % 2) * 0.014), cut_y + h * 0.075), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.34), 2.0, true)
	# Narrow hanging traverse ropes on the exposed cliff edges.
	draw_line(Vector2(w * 0.105, h * 0.29), Vector2(w * 0.17, h * 0.88), Color("#10171e", 0.88), 4.0, true)
	draw_line(Vector2(w * 0.105, h * 0.29), Vector2(w * 0.17, h * 0.88), Color("#c4a17e", 0.78), 1.2, true)
	draw_line(Vector2(w * 0.895, h * 0.27), Vector2(w * 0.84, h * 0.86), Color("#10171e", 0.88), 4.0, true)
	draw_line(Vector2(w * 0.895, h * 0.27), Vector2(w * 0.84, h * 0.86), Color("#c4a17e", 0.72), 1.2, true)
	# Broken strata, deep fissures and loose rock give the wall scale.
	for i in range(15):
		var x: float = w * (0.06 + float((i * 37) % 88) / 100.0)
		var y: float = h * (0.18 + float((i * 23) % 73) / 100.0)
		var length: float = w * (0.035 + float(i % 4) * 0.012)
		draw_line(Vector2(x, y), Vector2(x + length, y - h * 0.018), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.16), 1.4, true)
		draw_line(Vector2(x + length * 0.35, y), Vector2(x + length * 0.28, y + h * 0.045), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.40), 2.0, true)
	# Broad broken shelves cast layered shadows across the cliff face.
	for shelf in range(6):
		var shelf_x: float = w * (0.12 + float((shelf * 29) % 72) / 100.0)
		var shelf_y: float = h * (0.29 + float((shelf * 17) % 58) / 100.0)
		var shelf_width: float = w * (0.10 + float(shelf % 3) * 0.025)
		var shelf_points := PackedVector2Array([
			Vector2(shelf_x, shelf_y),
			Vector2(shelf_x + shelf_width * 0.22, shelf_y - h * 0.012),
			Vector2(shelf_x + shelf_width, shelf_y + h * 0.008),
			Vector2(shelf_x + shelf_width * 0.82, shelf_y + h * 0.035),
			Vector2(shelf_x + shelf_width * 0.12, shelf_y + h * 0.026)
		])
		draw_colored_polygon(shelf_points, Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.48))
		draw_line(Vector2(shelf_x + shelf_width * 0.08, shelf_y), Vector2(shelf_x + shelf_width * 0.78, shelf_y + h * 0.006), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.24), 1.6, true)
	# Branching fractures break up the large rock planes without marking a route.
	for crack in range(7):
		var crack_x: float = w * (0.13 + float((crack * 31) % 75) / 100.0)
		var crack_y: float = h * (0.27 + float((crack * 19) % 56) / 100.0)
		var crack_drop: float = h * (0.035 + float(crack % 3) * 0.012)
		var crack_mid := Vector2(crack_x - w * 0.012, crack_y + crack_drop * 0.48)
		draw_line(Vector2(crack_x, crack_y), crack_mid, Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.52), 1.7, true)
		draw_line(crack_mid, Vector2(crack_x + w * 0.008, crack_y + crack_drop), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.42), 1.3, true)
		draw_line(crack_mid, crack_mid + Vector2(-w * 0.018, crack_drop * 0.18), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.34), 1.0, true)
	# Snow shelf near the summit changes with the mountain.
	if mountain_style >= 2:
		draw_colored_polygon(PackedVector2Array([
			Vector2(w * 0.36, h * 0.26), Vector2(w * 0.46, h * 0.07), Vector2(w * 0.49, h * 0.13),
			Vector2(w * 0.54, h * 0.08), Vector2(w * 0.63, h * 0.27), Vector2(w * 0.54, h * 0.23),
			Vector2(w * 0.47, h * 0.29)
		]), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.82))
	# Buz daginda sol dis duvara tutunan genis, catlakli bir buz seli.
	# Akis katmanlari dekoratif arka plandadir; tirmanis taslarini ve rotayi kapatmaz.
	if mountain_style == 3:
		var ice_top: float = h * 0.285
		var ice_bottom: float = h * 0.635
		for stream in range(3):
			var sx: float = w * (0.055 + float(stream) * 0.026)
			var sway: float = sin(ambience_time * 0.42 + float(stream) * 1.4) * w * 0.004
			var width: float = w * (0.012 + float(stream % 2) * 0.006)
			var top := Vector2(sx + sway, ice_top + float(stream) * h * 0.018)
			var bottom := Vector2(sx - sway * 0.6, ice_bottom - float(stream) * h * 0.025)
			draw_line(top, bottom, Color("#286b89", 0.34), width * 2.8, true)
			draw_line(top + Vector2(-width * 0.28, 0.0), bottom + Vector2(-width * 0.2, 0.0), Color("#8bd8ed", 0.58), width * 0.72, true)
			draw_line(top + Vector2(width * 0.30, h * 0.035), bottom + Vector2(width * 0.18, -h * 0.025), Color("#e1faff", 0.46), width * 0.38, true)
		# Buz selinin yuzeyindeki catlaklar ve kopmus mavi buz cikintilari.
		for fracture in range(7):
			var fx: float = w * (0.045 + float((fracture * 17) % 9) * 0.012)
			var fy: float = h * (0.34 + float(fracture) * 0.041)
			draw_line(Vector2(fx, fy), Vector2(fx + w * 0.012, fy + h * 0.018), Color("#d7f7ff", 0.58), 1.4, true)
			draw_line(Vector2(fx + w * 0.012, fy + h * 0.018), Vector2(fx + w * 0.006, fy + h * 0.031), Color("#69b9d5", 0.62), 1.1, true)
		# Buz selinin onunde keskin, yari saydam buz levhalari ve derinlik golgeleri.
		for slab in range(4):
			var slab_x: float = w * (0.038 + float(slab) * 0.025)
			var slab_y: float = h * (0.43 + float(slab % 2) * 0.052)
			var slab_w: float = w * (0.012 + float(slab % 3) * 0.004)
			var slab_h: float = h * (0.075 + float(slab % 2) * 0.025)
			var shimmer: float = 0.5 + 0.5 * sin(ambience_time * 1.1 + float(slab) * 1.7)
			draw_colored_polygon(PackedVector2Array([
				Vector2(slab_x, slab_y), Vector2(slab_x + slab_w * 0.42, slab_y - slab_h * 0.12),
				Vector2(slab_x + slab_w, slab_y + slab_h * 0.72),
				Vector2(slab_x + slab_w * 0.28, slab_y + slab_h),
				Vector2(slab_x - slab_w * 0.18, slab_y + slab_h * 0.34)
			]), Color(0.20, 0.56, 0.72, 0.22 + shimmer * 0.12))
			draw_line(Vector2(slab_x + slab_w * 0.18, slab_y + slab_h * 0.12), Vector2(slab_x + slab_w * 0.58, slab_y + slab_h * 0.78), Color(0.78, 0.94, 1.0, 0.48 + shimmer * 0.18), 1.3, true)
		# Mavi buz kiriklari akisin dibinde birikir; merkezdeki oynanabilir alan acik kalir.
		for shard in range(6):
			var shard_x: float = w * (0.035 + float(shard) * 0.018)
			var shard_y: float = h * (0.625 + float(shard % 3) * 0.012)
			var shard_h: float = h * (0.018 + float(shard % 3) * 0.008)
			draw_colored_polygon(PackedVector2Array([
				Vector2(shard_x, shard_y + shard_h),
				Vector2(shard_x + w * 0.009, shard_y),
				Vector2(shard_x + w * 0.018, shard_y + shard_h * 0.72),
				Vector2(shard_x + w * 0.006, shard_y + shard_h * 1.18)
			]), Color("#78c9e4", 0.68))
			draw_line(Vector2(shard_x + w * 0.009, shard_y + shard_h * 0.08), Vector2(shard_x + w * 0.006, shard_y + shard_h), Color("#e4fbff", 0.72), 1.0, true)
	# Kayalik duvarin catlaklarinda yosun, bodur dag bitkileri ve buz izleri.
	for patch in range(10):
		var px: float = w * (0.10 + float((patch * 29) % 78) / 100.0)
		var py: float = h * (0.36 + float((patch * 17) % 49) / 100.0)
		var spread: float = w * (0.010 + float(patch % 3) * 0.004)
		if mountain_style < 2:
			var scrub := Color("#33483a", 0.76) if patch % 2 == 0 else Color("#536044", 0.62)
			draw_colored_polygon(PackedVector2Array([
				Vector2(px - spread, py + h * 0.012),
				Vector2(px - spread * 0.35, py - h * 0.012),
				Vector2(px, py - h * 0.004),
				Vector2(px + spread * 0.45, py - h * 0.019),
				Vector2(px + spread, py + h * 0.014)
			]), scrub)
			draw_line(Vector2(px - spread * 0.6, py + h * 0.008), Vector2(px + spread * 0.65, py + h * 0.01), Color("#829078", 0.42), 1.0, true)
		else:
			var ice_alpha: float = 0.26 if mountain_style == 2 else 0.42
			draw_line(Vector2(px, py - h * 0.018), Vector2(px - spread * 0.3, py + h * 0.035), Color(p["snow"].r, p["snow"].g, p["snow"].b, ice_alpha), 2.0, true)
			draw_line(Vector2(px + spread * 0.4, py - h * 0.008), Vector2(px + spread * 0.18, py + h * 0.026), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, ice_alpha * 0.8), 1.2, true)
	# Buz daglarinda kaya cikintilarinin altinda kisa buz sarkitlari.
	if mountain_style >= 2:
		for icicle in range(8):
			var ix: float = w * (0.13 + float((icicle * 37) % 74) / 100.0)
			var iy: float = h * (0.31 + float((icicle * 13) % 52) / 100.0)
			var iw: float = 2.0 + float(icicle % 3)
			var ih: float = h * (0.012 + float(icicle % 4) * 0.004)
			draw_colored_polygon(PackedVector2Array([
				Vector2(ix - iw, iy), Vector2(ix + iw, iy),
				Vector2(ix + 0.4, iy + ih), Vector2(ix - 0.4, iy + ih * 0.72)
			]), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.48))
	# Karli ve buzlu bolumlerde raflarin ustunde biriken kar ve buz kabugu.
	if mountain_style >= 2:
		for cap in range(6):
			var cap_x: float = w * (0.14 + float((cap * 29) % 70) / 100.0)
			var cap_y: float = h * (0.31 + float((cap * 17) % 55) / 100.0)
			var cap_width: float = w * (0.035 + float(cap % 3) * 0.012)
			var cap_alpha: float = 0.56 if mountain_style == 2 else 0.78
			draw_colored_polygon(PackedVector2Array([
				Vector2(cap_x - cap_width, cap_y),
				Vector2(cap_x - cap_width * 0.48, cap_y - h * 0.012),
				Vector2(cap_x + cap_width * 0.62, cap_y - h * 0.009),
				Vector2(cap_x + cap_width, cap_y + h * 0.006),
				Vector2(cap_x + cap_width * 0.24, cap_y + h * 0.009)
			]), Color(p["snow"].r, p["snow"].g, p["snow"].b, cap_alpha))
			if mountain_style == 3:
				draw_line(Vector2(cap_x - cap_width * 0.55, cap_y + h * 0.012), Vector2(cap_x + cap_width * 0.72, cap_y + h * 0.014), Color("#8dd8f0", 0.58), 1.4, true)
	# Ucurum diplerinde biriken tas yiginlari, tirmanis alaninin kenarlarinda kalir.
	for pile in range(5):
		var side_x: float = w * (0.035 if pile % 2 == 0 else 0.965)
		var pile_y: float = h * (0.78 + float(pile % 3) * 0.055)
		var radius: float = w * (0.018 + float(pile % 3) * 0.006)
		var boulder := Vector2(side_x + (w * 0.018 if pile % 2 == 0 else -w * 0.018), pile_y)
		draw_colored_polygon(PackedVector2Array([
			boulder + Vector2(-radius, radius * 0.25),
			boulder + Vector2(-radius * 0.62, -radius * 0.58),
			boulder + Vector2(radius * 0.12, -radius),
			boulder + Vector2(radius * 0.82, -radius * 0.36),
			boulder + Vector2(radius, radius * 0.42),
			boulder + Vector2(radius * 0.28, radius * 0.72)
		]), p["shadow"].lightened(0.12))
		draw_line(boulder + Vector2(-radius * 0.55, -radius * 0.42), boulder + Vector2(radius * 0.08, -radius * 0.78), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.38), 1.5, true)
	# Climbing ropes hang naturally from visible bolted anchor stations.
	# Hardware is decorative scenery and never marks a safe puzzle route.
	for rope in range(3):
		var anchor_x: float = w * (0.18 + float(rope) * 0.31)
		var anchor_y: float = h * (0.23 + float(rope % 2) * 0.17)
		var anchor := Vector2(anchor_x, anchor_y)
		var rope_end := Vector2(anchor_x + w * 0.035, h * 0.94)
		# Dark steel base plate, two bolts and a bright metal hanger.
		draw_colored_polygon(PackedVector2Array([
			anchor + Vector2(-6.0, -3.0), anchor + Vector2(5.0, -4.0),
			anchor + Vector2(7.0, 3.0), anchor + Vector2(-4.0, 5.0)
		]), Color("#111a22", 0.96))
		draw_circle(anchor + Vector2(-3.0, 0.0), 1.25, Color("#d0d9dc"))
		draw_circle(anchor + Vector2(3.0, -1.0), 1.25, Color("#d0d9dc"))
		draw_arc(anchor + Vector2(0.0, 4.0), 4.0, PI, TAU, 16, Color("#aebdc5"), 1.8, true)
		draw_line(anchor + Vector2(0.0, 4.0), rope_end, Color("#161b20", 0.92), 3.8, true)
		draw_line(anchor + Vector2(-1.0, 4.0), rope_end + Vector2(-1.0, 0.0), Color("#d0ad83", 0.82), 1.25, true)
	# Slow cloud banks drift across the open valley.
	for cloud in range(3):
		var cloud_w: float = w * 0.22
		var travel: float = fposmod(ambience_time * (5.0 + float(cloud) * 2.0) + float(cloud) * w * 0.37, w + cloud_w * 2.0)
		var cloud_x: float = travel - cloud_w
		var cloud_y: float = h * (0.31 + float(cloud % 2) * 0.20)
		for puff in range(5):
			draw_circle(Vector2(cloud_x + float(puff) * cloud_w * 0.18, cloud_y + sin(ambience_time * 0.6 + float(puff)) * 2.0), 7.0 + float(puff % 2) * 3.0, Color(p["fog"].r, p["fog"].g, p["fog"].b, 0.08))
	# THE GREAT DROP: two sheer, near-black ravines frame a tall central peak.
	# This high-contrast foreground silhouette makes the mountain read as a
	# towering vertical wall instead of a flat puzzle surface.
	var left_drop := PackedVector2Array([
		Vector2(0, h * 0.10), Vector2(w * 0.075, h * 0.16),
		Vector2(w * 0.115, h * 0.34), Vector2(w * 0.075, h * 0.49),
		Vector2(w * 0.145, h * 0.68), Vector2(w * 0.105, h * 0.86),
		Vector2(w * 0.18, h), Vector2(0, h)
	])
	var right_drop := PackedVector2Array([
		Vector2(w, h * 0.08), Vector2(w * 0.925, h * 0.16),
		Vector2(w * 0.89, h * 0.34), Vector2(w * 0.94, h * 0.51),
		Vector2(w * 0.875, h * 0.69), Vector2(w * 0.92, h * 0.87),
		Vector2(w * 0.82, h), Vector2(w, h)
	])
	draw_colored_polygon(left_drop, Color("#050b12", 0.90))
	draw_colored_polygon(right_drop, Color("#050b12", 0.92))
	# Bright fractured lips show exactly where the rock ends and the abyss begins.
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.075, h * 0.16), Vector2(w * 0.115, h * 0.34),
		Vector2(w * 0.075, h * 0.49), Vector2(w * 0.145, h * 0.68),
		Vector2(w * 0.105, h * 0.86)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.78), 3.2, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.925, h * 0.16), Vector2(w * 0.89, h * 0.34),
		Vector2(w * 0.94, h * 0.51), Vector2(w * 0.875, h * 0.69),
		Vector2(w * 0.92, h * 0.87)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.68), 3.0, true)
	# Solid, broad central mountain mass, clearly visible at phone size.
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.13, h), Vector2(w * 0.22, h * 0.76),
		Vector2(w * 0.29, h * 0.56), Vector2(w * 0.37, h * 0.34),
		Vector2(w * 0.45, h * 0.12), Vector2(w * 0.50, h * 0.025),
		Vector2(w * 0.57, h * 0.22), Vector2(w * 0.66, h * 0.43),
		Vector2(w * 0.77, h * 0.68), Vector2(w * 0.88, h),
		Vector2(w * 0.13, h)
	]), Color(p["face"].r, p["face"].g, p["face"].b, 0.88))
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.13, h), Vector2(w * 0.22, h * 0.76),
		Vector2(w * 0.29, h * 0.56), Vector2(w * 0.37, h * 0.34),
		Vector2(w * 0.45, h * 0.12), Vector2(w * 0.48, h * 0.23),
		Vector2(w * 0.39, h * 0.56), Vector2(w * 0.34, h)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.34))
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.50, h * 0.025), Vector2(w * 0.57, h * 0.22),
		Vector2(w * 0.66, h * 0.43), Vector2(w * 0.77, h * 0.68),
		Vector2(w * 0.88, h), Vector2(w * 0.58, h),
		Vector2(w * 0.59, h * 0.65), Vector2(w * 0.53, h * 0.36)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.50))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.22, h * 0.76), Vector2(w * 0.29, h * 0.56),
		Vector2(w * 0.37, h * 0.34), Vector2(w * 0.45, h * 0.12),
		Vector2(w * 0.50, h * 0.025), Vector2(w * 0.57, h * 0.22),
		Vector2(w * 0.66, h * 0.43), Vector2(w * 0.77, h * 0.68)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.92), 5.0, true)
	# Deep vertical fracture scars across the huge rock face.
	for scar in range(4):
		var scar_x: float = w * (0.30 + float(scar) * 0.12)
		var scar_y: float = h * (0.42 + float(scar % 2) * 0.12)
		draw_line(Vector2(scar_x, scar_y), Vector2(scar_x - w * 0.035, scar_y + h * 0.19), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.58), 3.2, true)
		draw_line(Vector2(scar_x + 2.0, scar_y + 2.0), Vector2(scar_x - w * 0.032, scar_y + h * 0.18), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.30), 1.4, true)
	# Two enormous shadowed drop-offs carve the playable wall away from the
	# surrounding void. Their jagged lips make the mountain read as a sheer
	# vertical face instead of a collection of floating climbing marks.
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, h * 0.16), Vector2(w * 0.105, h * 0.24),
		Vector2(w * 0.17, h * 0.43), Vector2(w * 0.125, h * 0.59),
		Vector2(w * 0.19, h * 0.78), Vector2(w * 0.13, h),
		Vector2(0, h)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.94))
	draw_colored_polygon(PackedVector2Array([
		Vector2(w, h * 0.12), Vector2(w * 0.91, h * 0.23),
		Vector2(w * 0.84, h * 0.42), Vector2(w * 0.90, h * 0.60),
		Vector2(w * 0.82, h * 0.79), Vector2(w * 0.88, h),
		Vector2(w, h)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.96))
	# Broken cliff rims catch light above the dark precipices.
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.105, h * 0.24), Vector2(w * 0.17, h * 0.43),
		Vector2(w * 0.125, h * 0.59), Vector2(w * 0.19, h * 0.78)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.82), 4.2, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.91, h * 0.23), Vector2(w * 0.84, h * 0.42),
		Vector2(w * 0.90, h * 0.60), Vector2(w * 0.82, h * 0.79)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.72), 3.8, true)
	# Broad fractured shelves cross the wall at different heights.
	for shelf in range(3):
		var sy: float = h * (0.38 + float(shelf) * 0.22)
		var sx: float = w * (0.27 + float(shelf % 2) * 0.13)
		draw_polyline(PackedVector2Array([
			Vector2(sx, sy), Vector2(sx + w * 0.12, sy - h * 0.025),
			Vector2(sx + w * 0.24, sy + h * 0.018), Vector2(sx + w * 0.31, sy + h * 0.055)
		]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.62), 5.0, true)
		draw_line(Vector2(sx, sy - h * 0.006), Vector2(sx + w * 0.24, sy + h * 0.012), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.54), 2.0, true)
	if mountain_style >= 2:
		draw_colored_polygon(PackedVector2Array([
			Vector2(w * 0.405, h * 0.34), Vector2(w * 0.50, h * 0.025),
			Vector2(w * 0.59, h * 0.30), Vector2(w * 0.54, h * 0.24),
			Vector2(w * 0.50, h * 0.14), Vector2(w * 0.46, h * 0.25)
		]), Color("#f2fbff", 0.92))
		draw_line(Vector2(w * 0.50, h * 0.04), Vector2(w * 0.62, h * 0.34), Color("#ffffff", 0.88), 3.0, true)
	if snake_active:
		_draw_cliff_serpent(w, h)
	if rockfall_active:
		_draw_rockfall_ambience(w, h)
	_draw_cliff_cave(w, h, p)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if snow_active:
		_draw_snowfall(w, h)
	_draw_wind_particles(w, h)
	# Foreground fragments and pine silhouettes make the cliff feel inhabited.
	for i in range(11):
		var tx: float = w * (0.025 + float(i) * 0.094)
		var ty: float = h * (0.91 + float(i % 3) * 0.025)
		draw_colored_polygon(PackedVector2Array([
			Vector2(tx, ty), Vector2(tx - 7, ty + 18), Vector2(tx + 7, ty + 18)
		]), Color("#14251f", 0.92))
		draw_colored_polygon(PackedVector2Array([
			Vector2(tx, ty + 8), Vector2(tx - 9, ty + 23), Vector2(tx + 9, ty + 23)
		]), Color("#1b3028", 0.95))

func _draw_cliff_serpent(w: float, h: float) -> void:
	# The serpent clings to the exposed right-hand wall, leaving the central
	# climbing puzzle readable while making the encounter visible in the scene.
	var body := PackedVector2Array()
	for i in range(49):
		var t: float = float(i) / 48.0
		var x: float = w * (0.925 + sin(t * TAU * 1.65 + ambience_time * 0.48) * 0.043)
		var y: float = h * (0.19 + t * 0.64)
		x += cos(t * TAU * 3.3 - ambience_time * 0.62) * w * 0.012
		body.append(Vector2(x, y))
	# Deep shadow, layered scales and a pale dorsal ridge give the body volume.
	draw_polyline(body, Color("#05090d", 0.98), 29.0, true)
	var skin := Color("#668b58") if mountain_style < 2 else Color("#78aab2")
	draw_polyline(body, skin.darkened(0.42), 24.0, true)
	draw_polyline(body, skin.darkened(0.12), 19.0, true)
	draw_polyline(body, skin, 13.0, true)
	draw_polyline(body, Color("#c0c98b", 0.88), 3.0, true)
	for i in range(2, 47, 2):
		var point: Vector2 = body[i]
		draw_line(point + Vector2(-5.0, -3.0), point + Vector2(4.0, 4.0), Color("#263c2d", 0.92), 2.0, true)
		draw_line(point + Vector2(-2.0, -4.0), point + Vector2(5.0, 1.0), Color("#9fb879", 0.48), 1.0, true)
	# The head turns toward the climbing wall; jaw, nostril and slit pupil remain visible.
	var head: Vector2 = body[body.size() - 1]
	head.x -= 8.0
	head.x += sin(ambience_time * 1.8) * 3.0
	head.y += sin(ambience_time * 2.1) * 3.0
	draw_circle(head + Vector2(4.0, 3.0), 20.0, Color("#05090d", 0.98))
	draw_ellipse(head + Vector2(2.0, 0.0), Vector2(18.0, 13.0), skin.darkened(0.10))
	draw_colored_polygon(PackedVector2Array([
		head + Vector2(-10.0, 1.0), head + Vector2(5.0, -8.0),
		head + Vector2(21.0, -2.0), head + Vector2(17.0, 8.0),
		head + Vector2(1.0, 11.0), head + Vector2(-8.0, 7.0)
	]), skin.lightened(0.14))
	draw_line(head + Vector2(3.0, 8.0), head + Vector2(18.0, 10.0), skin.darkened(0.38), 2.0, true)
	draw_circle(head + Vector2(10.0, -6.0), 3.1, Color("#f4d98b"))
	draw_line(head + Vector2(11.0, -8.0), head + Vector2(11.0, -3.0), Color("#101719"), 1.5, true)
	draw_circle(head + Vector2(18.0, 1.0), 1.2, Color("#101719"))
	# Forked tongue flickers from the snout.
	var tongue_y: float = 8.0 + sin(ambience_time * 8.0) * 3.0
	draw_line(head + Vector2(17.0, 7.0), head + Vector2(30.0, tongue_y), Color("#e35b62"), 2.0, true)
	draw_line(head + Vector2(30.0, tongue_y), head + Vector2(36.0, tongue_y - 5.0), Color("#e35b62"), 1.4, true)
	draw_line(head + Vector2(30.0, tongue_y), head + Vector2(36.0, tongue_y + 5.0), Color("#e35b62"), 1.4, true)

func draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(25):
		var angle: float = TAU * float(i) / 24.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(points, color)

func _draw_rockfall_ambience(w: float, h: float) -> void:
	for i in range(3):
		var phase: float = fposmod(ambience_time * (0.72 + float(i) * 0.13) + float(i) * 1.25, 4.2) / 4.2
		var side: float = -1.0 if i % 2 == 0 else 1.0
		var x: float = w * (0.07 if side < 0.0 else 0.93) + sin(ambience_time * 1.4 + float(i)) * w * 0.012
		var y: float = h * (0.18 + phase * 0.74)
		var center := Vector2(x, y)
		draw_line(center + Vector2(-side * 5.0, -18.0), center + Vector2(-side * 2.0, -4.0), Color("#c9b4a1", 0.28), 2.0, true)
		draw_circle(center + Vector2(2.0, 3.0), 8.5, Color("#0b1118", 0.55))
		draw_circle(center, 7.0, Color("#77736e", 0.86))
		draw_arc(center + Vector2(-1.0, -1.0), 5.0, 0.4, 2.5, 10, Color("#c0b4a7", 0.55), 1.2, true)
		for fragment in range(3):
			var dust := center + Vector2(float(fragment - 1) * 9.0, 12.0 + float(fragment) * 4.0)
			draw_circle(dust, 1.4, Color("#c1a38a", 0.42))


func _draw_snowfall(w: float, h: float) -> void:
	for i in range(32):
		var speed: float = 8.0 + float(i % 5) * 3.0
		var drift: float = sin(ambience_time * 0.7 + float(i) * 0.9) * 10.0
		var x: float = fposmod(float(i) * 71.0 + ambience_time * speed + drift, w)
		var y: float = fposmod(float(i) * 43.0 + ambience_time * (speed * 1.35), h)
		var length: float = 2.0 + float(i % 3) * 1.4
		draw_line(Vector2(x, y), Vector2(x - 1.8, y + length), Color("#e5f4fb", 0.42 + float(i % 3) * 0.08), 1.0, true)


func _draw_wind_particles(w: float, h: float) -> void:
	# Wind direction and strength shift with the mountain's climate.
	var wind_strength: float = [18.0, 27.0, 38.0, 52.0][mountain_style]
	var gust: float = 0.72 + 0.28 * sin(ambience_time * 0.9)
	var particle_color: Color = Color("#c9a17c", 0.34) if mountain_style == 0 else Color("#b8c7d2", 0.30)
	if mountain_style == 2:
		particle_color = Color("#e8f7ff", 0.48)
	elif mountain_style == 3:
		particle_color = Color("#a8e6f8", 0.58)
	for i in range(22):
		var speed: float = wind_strength * (0.65 + float(i % 5) * 0.16) * gust
		var travel: float = fposmod(float(i) * 53.0 + ambience_time * speed, w + 36.0)
		var x: float = travel - 18.0
		var y: float = fposmod(float(i) * 37.0 + ambience_time * (7.0 + float(i % 4) * 2.0), h)
		var streak: float = 3.0 + float(i % 4) * (1.4 if mountain_style < 2 else 2.2)
		var drift: float = -streak * (0.45 + gust * 0.55)
		if mountain_style == 0:
			draw_circle(Vector2(x, y), 1.0 + float(i % 2) * 0.45, particle_color)
		else:
			draw_line(Vector2(x, y), Vector2(x + drift, y + streak * 0.18), particle_color, 1.0 if mountain_style < 3 else 1.4, true)

func _draw_cliff_cave(w: float, h: float, palette: Dictionary) -> void:
	# A deep cave mouth cut into the outer cliff; its shape stays away from
	# the puzzle holds so it reads as scenery rather than a selectable tile.
	var mouth := Vector2(w * 0.105, h * 0.705)
	var outer := Vector2(w * 0.092, h * 0.105)
	var inner := Vector2(w * 0.071, h * 0.082)
	draw_ellipse(mouth + Vector2(0, 5), outer * Vector2(1.12, 1.12), Color(palette["shadow"].r, palette["shadow"].g, palette["shadow"].b, 0.92))
	draw_ellipse(mouth, outer, palette["ridge"].darkened(0.30))
	draw_ellipse(mouth + Vector2(0, 3), inner, Color("#05090e", 0.98))
	draw_ellipse(mouth + Vector2(0, h * 0.035), inner * Vector2(0.72, 0.35), Color("#18232b", 0.95))
	draw_arc(mouth + Vector2(0, -2), outer.x * 0.92, PI, TAU, 28, palette["ridge"].lightened(0.18), 3.2, true)
	draw_arc(mouth + Vector2(0, 1), inner.x * 1.02, PI, TAU, 24, Color("#0a1118"), 2.0, true)
	# Broken stones frame the cave entrance and give it a readable scale.
	for stone in range(5):
		var side: float = -1.0 if stone % 2 == 0 else 1.0
		var offset := Vector2(side * (outer.x * (0.78 + float(stone % 3) * 0.13)), outer.y * (0.30 + float(stone % 2) * 0.42))
		var radius: float = 2.5 + float(stone % 3) * 1.2
		draw_circle(mouth + offset, radius, palette["shadow"].lightened(0.16))
		draw_circle(mouth + offset + Vector2(-1, -1), radius * 0.42, palette["ridge"].darkened(0.12))
	if mountain_style >= 2:
		draw_line(mouth + Vector2(-outer.x * 0.72, -outer.y * 0.78), mouth + Vector2(-outer.x * 0.28, -outer.y * 0.91), palette["snow"], 3.0, true)
		draw_line(mouth + Vector2(outer.x * 0.18, -outer.y * 0.92), mouth + Vector2(outer.x * 0.70, -outer.y * 0.74), palette["snow"], 2.4, true)
		# Deep blue icicles hang from the cave lip in the two frozen mountains.
		for icicle in range(5):
			var ix: float = mouth.x - outer.x * 0.62 + float(icicle) * outer.x * 0.29
			var base_y: float = mouth.y - outer.y * (0.70 + float(icicle % 2) * 0.10)
			var drop: float = outer.y * (0.20 + float((icicle * 3) % 4) * 0.075)
			var half_width: float = 1.4 + float(icicle % 2) * 0.7
			draw_colored_polygon(PackedVector2Array([
				Vector2(ix - half_width, base_y),
				Vector2(ix + half_width, base_y),
				Vector2(ix, base_y + drop)
			]), Color("#75c5df", 0.88))
			draw_line(Vector2(ix - half_width * 0.35, base_y + 2.0), Vector2(ix, base_y + drop * 0.78), Color("#e5faff", 0.72), 0.9, true)
	else:
		draw_line(mouth + Vector2(-outer.x * 0.68, -outer.y * 0.72), mouth + Vector2(-outer.x * 0.22, -outer.y * 0.84), Color("#71805a", 0.82), 2.2, true)
