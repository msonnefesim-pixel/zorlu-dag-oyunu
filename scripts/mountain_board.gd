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
	for child in get_children():
		if child.has_method("set_camera_offset"):
			child.call("set_camera_offset", camera_offset)
	queue_redraw()

func _palette() -> Dictionary:
	match mountain_style:
		0:
			# Lush first mountain: deep forest rock, sunlit mossy faces and a
			# restrained pale summit cap so the peak remains clearly readable.
			return {"rock": Color("#385b43"), "face": Color("#668b59"), "shadow": Color("#172c25"), "ridge": Color("#a9c58a"), "snow": Color("#e0e8d7"), "fog": Color("#aebfc0")}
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
	var base_w: float = clampf(size.x * 0.145, 58.0, 78.0)
	var base_h: float = clampf(size.y * 0.135, 54.0, 66.0)
	var center_x: float = size.x * 0.5
	var start_y: float = size.y * 0.10
	# Give each foothold breathing room so the seven-column puzzle reads as
	# separate rock shelves on the cliff, while the full vertical wall stays visible.
	var horizontal_span: float = size.x * 0.82
	var vertical_span: float = size.y * 0.86
	for i in range(mini(get_child_count(), BOARD_SIZE * BOARD_SIZE)):
		var row: int = int(i / BOARD_SIZE)
		var col: int = i % BOARD_SIZE
		# Kareler artik cetvel gibi siralanmaz: dag yuzeyindeki dogal cikintilara
		# dagilmis tutamaklar gibi saga-sola kirilarak ilerler.
		var row_phase: float = float(row) * 1.13
		var col_phase: float = float(col) * 1.47 + row_phase
		# Y89: her tutamak ayni yatay hatta dizilmez; kaya omurgasi boyunca
		# satir kaymasi ve kademeli cikinti dalgalariyla dogal bir rota olusturur.
		var row_drift: float = sin(row_phase * 0.92) * size.x * 0.045
		var stagger: float = sin(row_phase + float(col) * 0.82) * size.x * 0.078
		var ledge_break: float = cos(col_phase * 0.73) * size.x * 0.045
		var fractured_face: float = sin(float(col) * 1.18 + row_phase * 1.10) * size.x * 0.026
		var x_ratio: float = (float(col) - 3.0) / 3.0
		var y_ratio: float = float(row) / float(BOARD_SIZE - 1)
		var x: float = center_x + x_ratio * horizontal_span * 0.5 + row_drift + stagger + ledge_break + fractured_face
		var y: float = start_y + y_ratio * vertical_span
		y += sin(float(i) * 1.91) * base_h * 0.38
		y += cos(float(col) * 1.67 + float(row) * 0.91) * base_h * 0.20

		var size_variation: float = 0.84 + float((i * 11 + row * 5) % 8) * 0.045
		var tile_w: float = maxf(44.0, base_w * size_variation)
		var tile_h: float = maxf(44.0, base_h * (0.88 + float((i * 7) % 5) * 0.065))
		# Dalgalı rota yatayda tahta dışına taşmasın; dokunma kutusu tamamen içeride kalsın.
		x = clampf(x, tile_w * 0.5, maxf(tile_w * 0.5, size.x - tile_w * 0.5))
		# Merkez, gerçek tutamak yüksekliğinin yarısı kadar içeride kalmalı.
		y = clampf(y, tile_h * 0.5, maxf(tile_h * 0.5, size.y - tile_h * 0.5))
		var tile := get_child(i) as Control
		tile.position = Vector2(x - tile_w * 0.5, y - tile_h * 0.5 + camera_offset)
		tile.size = Vector2(tile_w, tile_h)
		tile.custom_minimum_size = Vector2(tile_w, tile_h)
		tile.add_theme_font_size_override("font_size", int(clampf(tile_h * 0.55, 15.0, 25.0)))


func _get_climbing_route_points(viewport_size: Vector2) -> PackedVector2Array:
	# Fixed rope follows a broken diagonal line up the cliff; it is scenery only.
	return PackedVector2Array([
		Vector2(viewport_size.x * 0.235, viewport_size.y * 0.835),
		Vector2(viewport_size.x * 0.305, viewport_size.y * 0.735),
		Vector2(viewport_size.x * 0.285, viewport_size.y * 0.625),
		Vector2(viewport_size.x * 0.365, viewport_size.y * 0.525),
		Vector2(viewport_size.x * 0.345, viewport_size.y * 0.415),
		Vector2(viewport_size.x * 0.435, viewport_size.y * 0.305),
		Vector2(viewport_size.x * 0.485, viewport_size.y * 0.175)
	])

func _draw_climbing_route_details(w: float, h: float, palette: Dictionary) -> void:
	var route_points: PackedVector2Array = _get_climbing_route_points(Vector2(w, h))
	var rope_dark: Color = Color("#171c20", 0.96)
	var rope_light: Color = Color("#d7b58d", 0.92) if mountain_style < 2 else Color("#d8eaf1", 0.96)
	var metal: Color = Color("#d1d9dc") if mountain_style < 2 else Color("#b8d5e2")
	var metal_shadow: Color = Color("#25323a", 0.98)

	# A thick fixed line with a narrow highlight reads as braided climbing rope.
	draw_polyline(route_points, rope_dark, 6.0, true)
	draw_polyline(route_points, rope_light, 1.35, true)

	# Bolt plates, expansion bolts and small carabiner loops at each station.
	for anchor_index in range(route_points.size()):
		var anchor: Vector2 = route_points[anchor_index]
		var plate := PackedVector2Array([
			anchor + Vector2(-5.0, -3.2), anchor + Vector2(3.8, -4.0),
			anchor + Vector2(6.0, 1.0), anchor + Vector2(1.0, 4.5),
			anchor + Vector2(-5.2, 2.8)
		])
		var plate_shadow := PackedVector2Array()
		for plate_point in plate:
			plate_shadow.append(plate_point + Vector2(1.5, 2.0))
		_draw_safe_polygon(plate_shadow, Color("#05090d", 0.58))
		_draw_safe_polygon(plate, metal_shadow)
		draw_polyline(PackedVector2Array([plate[0], plate[1], plate[2]]), metal, 1.2, true)
		draw_circle(anchor, 1.8, Color("#101820"))
		draw_circle(anchor + Vector2(-0.4, -0.5), 0.8, metal)
		draw_arc(anchor + Vector2(5.0, 2.0), 3.2, -1.1, 2.2, 12, metal, 1.25, true)
		if anchor_index < route_points.size() - 1:
			var next_anchor: Vector2 = route_points[anchor_index + 1]
			var clip_point: Vector2 = anchor.lerp(next_anchor, 0.24) + Vector2(2.5, 1.0)
			draw_arc(clip_point, 3.0, 0.15, TAU - 0.15, 14, rope_light, 1.0, true)

	# A short diagonal via-ferrata ladder is fixed to the exposed right wall.
	var ladder_top := Vector2(w * 0.755, h * 0.565)
	var ladder_bottom := Vector2(w * 0.835, h * 0.805)
	var ladder_left_top := ladder_top + Vector2(-w * 0.026, 0.0)
	var ladder_right_top := ladder_top + Vector2(w * 0.026, 0.0)
	var ladder_left_bottom := ladder_bottom + Vector2(-w * 0.026, 0.0)
	var ladder_right_bottom := ladder_bottom + Vector2(w * 0.026, 0.0)
	draw_line(ladder_left_bottom, ladder_left_top, rope_dark, 5.0, true)
	draw_line(ladder_right_bottom, ladder_right_top, rope_dark, 5.0, true)
	draw_line(ladder_left_bottom + Vector2(-1.0, 0.0), ladder_left_top + Vector2(-1.0, 0.0), rope_light, 1.2, true)
	draw_line(ladder_right_bottom + Vector2(-1.0, 0.0), ladder_right_top + Vector2(-1.0, 0.0), rope_light, 1.2, true)
	for rung_index in range(8):
		var rung_t: float = float(rung_index + 1) / 9.0
		var rung_left: Vector2 = ladder_left_bottom.lerp(ladder_left_top, rung_t)
		var rung_right: Vector2 = ladder_right_bottom.lerp(ladder_right_top, rung_t)
		draw_line(rung_left + Vector2(1.0, 2.0), rung_right + Vector2(1.0, 2.0), metal_shadow, 4.2, true)
		draw_line(rung_left, rung_right, metal, 2.2, true)
		draw_line(rung_left + Vector2(0.0, -0.8), rung_right + Vector2(0.0, -0.8), Color("#f5f8f8", 0.68), 0.8, true)

	# Two anchor stations tie the ladder into the rock.
	for station in [ladder_top, ladder_bottom]:
		draw_circle(station, 6.0, Color("#080e14", 0.72))
		draw_circle(station, 3.8, metal_shadow)
		draw_arc(station, 3.0, 0.0, TAU, 16, metal, 1.35, true)

	# A broad fractured rest ledge gives the lower wall a readable scale cue.
	var ledge_center := Vector2(w * 0.77, h * 0.835)
	_draw_safe_polygon(PackedVector2Array([
		ledge_center + Vector2(-w * 0.105, h * 0.018),
		ledge_center + Vector2(-w * 0.075, -h * 0.022),
		ledge_center + Vector2(-w * 0.018, -h * 0.035),
		ledge_center + Vector2(w * 0.078, -h * 0.012),
		ledge_center + Vector2(w * 0.105, h * 0.025),
		ledge_center + Vector2(w * 0.025, h * 0.045)
	]), palette["shadow"])
	draw_polyline(PackedVector2Array([
		ledge_center + Vector2(-w * 0.075, -h * 0.022),
		ledge_center + Vector2(-w * 0.018, -h * 0.035),
		ledge_center + Vector2(w * 0.078, -h * 0.012)
	]), palette["ridge"], 2.0, true)


func _get_wall_surface_marks(viewport_size: Vector2) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(viewport_size.x * 0.16, viewport_size.y * 0.30),
		Vector2(viewport_size.x * 0.29, viewport_size.y * 0.48),
		Vector2(viewport_size.x * 0.22, viewport_size.y * 0.70),
		Vector2(viewport_size.x * 0.69, viewport_size.y * 0.25),
		Vector2(viewport_size.x * 0.79, viewport_size.y * 0.47),
		Vector2(viewport_size.x * 0.65, viewport_size.y * 0.72),
		Vector2(viewport_size.x * 0.39, viewport_size.y * 0.88),
		Vector2(viewport_size.x * 0.55, viewport_size.y * 0.58)
	])

func _draw_wall_surface_details(w: float, h: float, palette: Dictionary) -> void:
	var marks: PackedVector2Array = _get_wall_surface_marks(Vector2(w, h))
	var deep: Color = palette["shadow"]
	var face: Color = palette["face"]
	var ridge: Color = palette["ridge"]

	# Long broken fissures make the wall read as one continuous cliff face.
	for fissure_index in range(6):
		var x: float = w * (0.12 + float(fissure_index) * 0.145)
		var drift: float = sin(float(fissure_index) * 1.7) * w * 0.025
		var fissure := PackedVector2Array([
			Vector2(x, h * 0.19),
			Vector2(x + drift, h * 0.30),
			Vector2(x - w * 0.018, h * 0.39),
			Vector2(x + w * 0.012, h * 0.51),
			Vector2(x - w * 0.026, h * 0.63),
			Vector2(x - w * 0.012, h * 0.77),
			Vector2(x - w * 0.045, h * 0.91)
		])
		draw_polyline(fissure, Color(deep.r, deep.g, deep.b, 0.46), 2.2, true)
		draw_polyline(fissure + PackedVector2Array([Vector2(2.0, 0.0)]), Color(ridge.r, ridge.g, ridge.b, 0.16), 0.8, true)

	# Broad, broken sediment bands wrap around the cliff rather than forming a grid.
	for band_index in range(5):
		var y: float = h * (0.27 + float(band_index) * 0.145)
		var offset: float = sin(float(band_index) * 2.1) * w * 0.035
		var strata := PackedVector2Array([
			Vector2(w * 0.09, y + h * 0.025),
			Vector2(w * 0.22, y - h * 0.012),
			Vector2(w * 0.36, y + h * 0.008),
			Vector2(w * 0.49, y - h * 0.022 + offset * 0.12),
			Vector2(w * 0.63, y + h * 0.012),
			Vector2(w * 0.78, y - h * 0.018),
			Vector2(w * 0.92, y + h * 0.02)
		])
		draw_polyline(strata, Color(deep.r, deep.g, deep.b, 0.30), 1.8, true)
		draw_polyline(PackedVector2Array([
			strata[1] + Vector2(0.0, -2.0),
			strata[2] + Vector2(0.0, -2.0),
			strata[3] + Vector2(0.0, -2.0)
		]), Color(face.r, face.g, face.b, 0.22), 1.0, true)

	# Rock shelves and angular chips create scale around the climbing holds.
	for mark_index in range(marks.size()):
		var point: Vector2 = marks[mark_index]
		var shelf_width: float = w * (0.035 + float(mark_index % 3) * 0.012)
		var shelf := PackedVector2Array([
			point + Vector2(-shelf_width, h * 0.012),
			point + Vector2(-shelf_width * 0.42, -h * 0.018),
			point + Vector2(shelf_width * 0.35, -h * 0.012),
			point + Vector2(shelf_width, h * 0.022),
			point + Vector2(shelf_width * 0.30, h * 0.035)
		])
		_draw_safe_polygon(shelf, Color(deep.r, deep.g, deep.b, 0.32))
		draw_polyline(PackedVector2Array([shelf[0], shelf[1], shelf[2], shelf[3]]), Color(ridge.r, ridge.g, ridge.b, 0.28), 1.2, true)
		for chip_index in range(3):
			var chip_x: float = point.x + float(chip_index - 1) * shelf_width * 0.65
			var chip_y: float = point.y + float((mark_index + chip_index) % 3) * h * 0.012
			draw_line(Vector2(chip_x, chip_y), Vector2(chip_x + shelf_width * 0.22, chip_y - h * 0.018), Color(deep.r, deep.g, deep.b, 0.44), 1.0, true)

	# First mountain carries sparse moss and hardy alpine shrubs in wall cracks.
	if mountain_style == 0:
		for shrub_index in range(7):
			var shrub_x: float = w * (0.13 + float((shrub_index * 17) % 71) / 100.0)
			var shrub_y: float = h * (0.34 + float((shrub_index * 23) % 49) / 100.0)
			var shrub_base := Vector2(shrub_x, shrub_y)
			draw_line(shrub_base, shrub_base + Vector2(0.0, -h * 0.018), Color("#263d2b", 0.9), 1.3, true)
			for leaf_index in range(3):
				var leaf_dir: float = float(leaf_index - 1)
				draw_line(shrub_base + Vector2(0.0, -h * 0.008), shrub_base + Vector2(leaf_dir * w * 0.012, -h * (0.025 - absf(leaf_dir) * 0.004)), Color("#8ba96a", 0.72), 1.7, true)
			draw_circle(shrub_base + Vector2(0.0, -h * 0.025), 1.3, Color("#a4bd75", 0.55))

	# Snow and ice mountains get long vertical frozen seams and hanging ice lips.
	if mountain_style >= 2:
		for ice_index in range(6):
			var ice_x: float = w * (0.16 + float(ice_index) * 0.135)
			var ice_y: float = h * (0.29 + float(ice_index % 3) * 0.12)
			draw_polyline(PackedVector2Array([
				Vector2(ice_x, ice_y),
				Vector2(ice_x - w * 0.012, ice_y + h * 0.055),
				Vector2(ice_x + w * 0.006, ice_y + h * 0.11)
			]), Color("#dff8ff", 0.34 if mountain_style == 2 else 0.48), 1.5, true)
			draw_line(Vector2(ice_x - 2.0, ice_y + h * 0.10), Vector2(ice_x + 2.0, ice_y + h * 0.115), Color("#f4fdff", 0.42), 1.0, true)


func _get_climbing_hold_centers(viewport_size: Vector2) -> PackedVector2Array:
	# Aynı 7x7 dokunma yerleşimini kullanır; çizim katmanında kare/ızgara
	# çizmeden yalnızca doğal kaya çıkıntıları arasındaki bağlantıları kurar.
	var centers := PackedVector2Array()
	var base_w: float = clampf(viewport_size.x * 0.145, 58.0, 78.0)
	var base_h: float = clampf(viewport_size.y * 0.135, 54.0, 66.0)
	var center_x: float = viewport_size.x * 0.5
	var start_y: float = viewport_size.y * 0.10
	var horizontal_span: float = viewport_size.x * 0.82
	var vertical_span: float = viewport_size.y * 0.86
	for i in range(BOARD_SIZE * BOARD_SIZE):
		var row: int = int(i / BOARD_SIZE)
		var col: int = i % BOARD_SIZE
		var row_phase: float = float(row) * 1.13
		var col_phase: float = float(col) * 1.47 + row_phase
		var row_drift: float = sin(row_phase * 0.92) * viewport_size.x * 0.045
		var stagger: float = sin(row_phase + float(col) * 0.82) * viewport_size.x * 0.078
		var ledge_break: float = cos(col_phase * 0.73) * viewport_size.x * 0.045
		var fractured_face: float = sin(float(col) * 1.18 + row_phase * 1.10) * viewport_size.x * 0.026
		var x_ratio: float = (float(col) - 3.0) / 3.0
		var y_ratio: float = float(row) / float(BOARD_SIZE - 1)
		var x: float = center_x + x_ratio * horizontal_span * 0.5 + row_drift + stagger + ledge_break + fractured_face
		var y: float = start_y + y_ratio * vertical_span
		y += sin(float(i) * 1.91) * base_h * 0.38
		y += cos(float(col) * 1.67 + float(row) * 0.91) * base_h * 0.20
		var size_variation: float = 0.84 + float((i * 11 + row * 5) % 8) * 0.045
		var tile_w: float = maxf(44.0, base_w * size_variation)
		var tile_h: float = maxf(44.0, base_h * (0.88 + float((i * 7) % 5) * 0.065))
		x = clampf(x, tile_w * 0.5, maxf(tile_w * 0.5, viewport_size.x - tile_w * 0.5))
		y = clampf(y, tile_h * 0.5, maxf(tile_h * 0.5, viewport_size.y - tile_h * 0.5))
		centers.append(Vector2(x, y + camera_offset * 0.76))
	return centers


func _get_cliff_bridge_paths(viewport_size: Vector2) -> Array[PackedVector2Array]:
	var centers: PackedVector2Array = _get_climbing_hold_centers(viewport_size)
	var paths: Array[PackedVector2Array] = []
	# Seyrek, şaşırtmalı kaya eşikleri tutamakları tek bir duvar üzerinde
	# birleştirir. Desen mayın/safe rota bilgisi taşımaz.
	for row in range(BOARD_SIZE - 1):
		for col in range(1, BOARD_SIZE - 1):
			if (row + col) % 2 != 0:
				continue
			var from_index: int = row * BOARD_SIZE + col
			var to_col: int = col + (1 if row % 2 == 0 else -1)
			var to_index: int = (row + 1) * BOARD_SIZE + to_col
			var start: Vector2 = centers[from_index]
			var finish: Vector2 = centers[to_index]
			var bend: float = sin(float(row * 7 + col) * 1.31) * viewport_size.x * 0.018
			var direction: float = 1.0 if finish.x >= start.x else -1.0
			paths.append(PackedVector2Array([
				start + Vector2(direction * 8.0, 13.0),
				start.lerp(finish, 0.34) + Vector2(bend, 8.0),
				start.lerp(finish, 0.70) + Vector2(-bend * 0.55, -5.0),
				finish + Vector2(-direction * 8.0, 12.0)
			]))
	return paths



func _draw_overhanging_cliff_shelves(w: float, h: float, palette: Dictionary) -> void:
	# Y67: six projecting rock shelves create clear foreground depth.
	for shelf_index in range(6):
		var band = int(shelf_index / 2)
		var center_x = w * (0.145 + float(band) * 0.355)
		if shelf_index % 2 == 1:
			center_x = w * (0.855 - float(band) * 0.355)
		var center_y = h * (0.43 + float(band) * 0.17 + float(shelf_index % 2) * 0.035)
		var shelf_width = w * 0.085
		var shelf_height = h * 0.032
		var top = PackedVector2Array([
			Vector2(center_x - shelf_width, center_y),
			Vector2(center_x - shelf_width * 0.65, center_y - shelf_height),
			Vector2(center_x + shelf_width * 0.25, center_y - shelf_height * 0.8),
			Vector2(center_x + shelf_width, center_y),
			Vector2(center_x + shelf_width * 0.55, center_y + shelf_height * 0.45),
			Vector2(center_x - shelf_width * 0.55, center_y + shelf_height * 0.4)
		])
		var front = PackedVector2Array([
			top[0], top[5], top[4], top[3],
			top[3] + Vector2(0, shelf_height),
			top[4] + Vector2(0, shelf_height * 0.75),
			top[5] + Vector2(0, shelf_height * 0.65)
		])
		_draw_safe_polygon(front, palette["shadow"])
		_draw_safe_polygon(top, palette["face"])
		draw_polyline(PackedVector2Array([top[1], top[2], top[3]]), palette["ridge"], 2.0, true)
		draw_line(top[5], top[4], Color(palette["shadow"].r, palette["shadow"].g, palette["shadow"].b, 0.75), 1.5, true)
		if mountain_style >= 2:
			draw_line(top[1], top[2], palette["snow"], 2.2, true)
		elif mountain_style == 0:
			draw_line(top[1], top[2], Color("#9ab879", 0.62), 1.8, true)


func _draw_mountain_identity_details(w: float, h: float, palette: Dictionary) -> void:
	# Four distinct geological/ecological signatures make each mountain readable
	# before the player notices its level label. These marks are scenery only.
	match mountain_style:
		0:
			# Kayalık Dağ: damp moss seams and small alpine fern clusters.
			for seam in range(4):
				var x: float = w * (0.10 + float(seam) * 0.225)
				var y: float = h * (0.34 + float(seam % 2) * 0.19)
				draw_polyline(PackedVector2Array([
					Vector2(x, y), Vector2(x - w * 0.012, y + h * 0.035),
					Vector2(x + w * 0.006, y + h * 0.066)
				]), Color("#294b32", 0.78), 2.4, true)
				for leaf in range(3):
					var leaf_origin := Vector2(x + float(leaf - 1) * 3.0, y + h * 0.065)
					draw_line(leaf_origin, leaf_origin + Vector2(float(leaf - 1) * 3.0, -h * 0.018), Color("#8eae68", 0.88), 1.7, true)
		1:
			# Uçurum Dağı: exposed slate bands, sharp talus scars and dusty ledges.
			for band in range(5):
				var y: float = h * (0.29 + float(band) * 0.125)
				var x: float = w * (0.08 + float(band % 2) * 0.43)
				draw_polyline(PackedVector2Array([
					Vector2(x, y), Vector2(x + w * 0.10, y - h * 0.012),
					Vector2(x + w * 0.19, y + h * 0.006), Vector2(x + w * 0.27, y - h * 0.008)
				]), Color("#c0a58b", 0.34), 2.0, true)
				draw_line(Vector2(x + w * 0.12, y + h * 0.012), Vector2(x + w * 0.17, y + h * 0.035), Color("#111923", 0.48), 1.4, true)
			for shard in range(6):
				var sx: float = w * (0.12 + float(shard) * 0.14)
				var sy: float = h * (0.58 + float(shard % 3) * 0.075)
				draw_line(Vector2(sx, sy), Vector2(sx + w * 0.018, sy + h * 0.025), Color("#d0b69b", 0.30), 1.2, true)
		2:
			# Karlı Dağ: broad wind-loaded snow pillows and drifting cornice streaks.
			for drift in range(5):
				var x: float = w * (0.08 + float(drift) * 0.19)
				var y: float = h * (0.30 + float(drift % 3) * 0.16)
				draw_polyline(PackedVector2Array([
					Vector2(x, y), Vector2(x + w * 0.045, y - h * 0.014),
					Vector2(x + w * 0.105, y - h * 0.010), Vector2(x + w * 0.15, y + h * 0.004)
				]), Color("#effaff", 0.62), 2.5, true)
				draw_polyline(PackedVector2Array([
					Vector2(x + w * 0.025, y + h * 0.012), Vector2(x + w * 0.09, y + h * 0.020)
				]), Color("#7195a8", 0.42), 1.2, true)
		_:
			# Buz Dağı: translucent glacier walls, deep blue crevasses and icicles.
			for vein in range(5):
				var x: float = w * (0.12 + float(vein) * 0.18)
				var y: float = h * (0.25 + float(vein % 2) * 0.14)
				draw_polyline(PackedVector2Array([
					Vector2(x, y), Vector2(x + w * 0.018, y + h * 0.08),
					Vector2(x - w * 0.012, y + h * 0.16), Vector2(x + w * 0.025, y + h * 0.24)
				]), Color("#8eddf4", 0.48), 2.2, true)
				draw_polyline(PackedVector2Array([
					Vector2(x + w * 0.006, y + h * 0.02), Vector2(x + w * 0.035, y + h * 0.11)
				]), Color("#e1faff", 0.42), 1.0, true)
			for icicle in range(7):
				var ix: float = w * (0.08 + float(icicle) * 0.14)
				var iy: float = h * (0.47 + float(icicle % 3) * 0.10)
				draw_colored_polygon(PackedVector2Array([
					Vector2(ix, iy), Vector2(ix + w * 0.012, iy),
					Vector2(ix + w * 0.006, iy + h * 0.035)
				]), Color("#9fe8fa", 0.38))

func _draw_cliff_bridge_network(w: float, h: float, palette: Dictionary) -> void:
	var paths: Array[PackedVector2Array] = _get_cliff_bridge_paths(Vector2(w, h))
	var ledge_dark: Color = palette["shadow"]
	var ledge_base: Color = palette["rock"].lightened(0.12)
	var ledge_lit: Color = palette["ridge"]
	for path_index in range(paths.size()):
		var path: PackedVector2Array = paths[path_index]
		# Derin alt yüz ve kırık üst dudak, aradaki boşlukları tek kaya
		# kütlesine bağlar; kalın kontur veya kare kenarı oluşturmaz.
		draw_polyline(path + PackedVector2Array([Vector2(1.0, 3.0)]), Color(ledge_dark.r, ledge_dark.g, ledge_dark.b, 0.72), 8.0, true)
		draw_polyline(path, Color(ledge_base.r, ledge_base.g, ledge_base.b, 0.82), 5.0, true)
		var highlight := PackedVector2Array([path[0], path[1], path[2]])
		draw_polyline(highlight + PackedVector2Array([Vector2(-1.0, -1.2)]), Color(ledge_lit.r, ledge_lit.g, ledge_lit.b, 0.48), 1.35, true)
		if path_index % 3 == 0:
			var chip: Vector2 = path[1].lerp(path[2], 0.5)
			draw_line(chip, chip + Vector2(-4.0, 5.0), Color(ledge_dark.r, ledge_dark.g, ledge_dark.b, 0.62), 1.4, true)
		_draw_timber_crossing(path, palette, path_index)

func _draw_safe_polygon(points: PackedVector2Array, tint: Color) -> void:
	if points.size() < 3:
		return
	for point in points:
		if not is_finite(point.x) or not is_finite(point.y):
			return
	if Geometry2D.triangulate_polygon(points).is_empty():
		return
	draw_colored_polygon(points, tint)

func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 20.0 or h < 20.0:
		return
	var p := _palette()
	draw_rect(Rect2(Vector2.ZERO, size), Color("#101923"))
	draw_set_transform(Vector2(0.0, camera_offset * 0.24), 0.0, Vector2.ONE)

	# Uzak silsile: ana dagdan ayri, derinlik veren arka plan.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(0, h * 0.40), Vector2(w * 0.13, h * 0.16),
		Vector2(w * 0.25, h * 0.34), Vector2(w * 0.40, h * 0.12),
		Vector2(w * 0.56, h * 0.35), Vector2(w * 0.75, h * 0.13),
		Vector2(w, h * 0.39), Vector2(w, h), Vector2(0, h)
	]), Color("#263746"))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(0, h * 0.57), Vector2(w * 0.17, h * 0.37),
		Vector2(w * 0.31, h * 0.51), Vector2(w * 0.48, h * 0.28),
		Vector2(w * 0.67, h * 0.53), Vector2(w * 0.84, h * 0.32),
		Vector2(w, h * 0.55), Vector2(w, h), Vector2(0, h)
	]), Color("#1a2935"))

	# Zirvenin arka tarafinda ikinci bir sivri kaya tepesi: ana zirveyi
	# daha buyuk gosteren, kademeli ve buzla kapli uzak bir doruk.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.235, h * 0.43), Vector2(w * 0.315, h * 0.285),
		Vector2(w * 0.365, h * 0.205), Vector2(w * 0.405, h * 0.265),
		Vector2(w * 0.445, h * 0.34), Vector2(w * 0.385, h * 0.315),
		Vector2(w * 0.325, h * 0.405)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.62))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.315, h * 0.285), Vector2(w * 0.365, h * 0.205),
		Vector2(w * 0.405, h * 0.265), Vector2(w * 0.375, h * 0.255),
		Vector2(w * 0.355, h * 0.31)
	]), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.82))
	# Zirve bacasinin altinda keskin kaya cikintilari ve dusen tas izleri.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.255, h * 0.425), Vector2(w * 0.305, h * 0.375),
		Vector2(w * 0.345, h * 0.405), Vector2(w * 0.315, h * 0.465),
		Vector2(w * 0.275, h * 0.49)
	]), Color(p["rock"].r, p["rock"].g, p["rock"].b, 0.76))
	for shard in range(5):
		var sx: float = w * (0.275 + float(shard) * 0.027)
		var sy: float = h * (0.455 + float(shard % 3) * 0.025)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(sx, sy), Vector2(sx + w * 0.012, sy + h * 0.008),
			Vector2(sx + w * 0.004, sy + h * 0.026)
		]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.68))

	# Ana dag: tek parca, genis tabanli, dik ve kirik siluet.
	var mountain := PackedVector2Array([
		Vector2(w * 0.055, h), Vector2(w * 0.105, h * 0.82),
		Vector2(w * 0.085, h * 0.68), Vector2(w * 0.17, h * 0.56),
		Vector2(w * 0.205, h * 0.43), Vector2(w * 0.305, h * 0.34),
		Vector2(w * 0.365, h * 0.22), Vector2(w * 0.445, h * 0.13),
		Vector2(w * 0.485, h * 0.045), Vector2(w * 0.515, h * 0.025),
		Vector2(w * 0.555, h * 0.105), Vector2(w * 0.635, h * 0.19),
		Vector2(w * 0.695, h * 0.32), Vector2(w * 0.795, h * 0.40),
		Vector2(w * 0.845, h * 0.56), Vector2(w * 0.94, h * 0.72),
		Vector2(w * 0.985, h)
	])
	_draw_safe_polygon(mountain, p["rock"])

	# Ana dag siluetinin dis kenarina kesintili isik dusur: dik kaya
	# duvarlari arka siradaglardan ayrilir, zirve daha keskin okunur.
	var left_ridge_edge := PackedVector2Array([
		Vector2(w * 0.105, h * 0.82), Vector2(w * 0.085, h * 0.68),
		Vector2(w * 0.17, h * 0.56), Vector2(w * 0.205, h * 0.43),
		Vector2(w * 0.305, h * 0.34), Vector2(w * 0.365, h * 0.22),
		Vector2(w * 0.445, h * 0.13), Vector2(w * 0.485, h * 0.045)
	])
	var right_ridge_edge := PackedVector2Array([
		Vector2(w * 0.515, h * 0.025), Vector2(w * 0.555, h * 0.105),
		Vector2(w * 0.635, h * 0.19), Vector2(w * 0.695, h * 0.32),
		Vector2(w * 0.795, h * 0.40), Vector2(w * 0.845, h * 0.56),
		Vector2(w * 0.94, h * 0.72)
	])
	var ridge_light := Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.38 if mountain_style >= 2 else 0.24)
	draw_polyline(left_ridge_edge, ridge_light, 2.2, true)
	draw_polyline(right_ridge_edge, ridge_light, 2.2, true)
	# Kenarin hemen icindeki koyu bevel, kaya duvarina hacim kazandirir.
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.12, h * 0.81), Vector2(w * 0.105, h * 0.69),
		Vector2(w * 0.19, h * 0.57), Vector2(w * 0.225, h * 0.445),
		Vector2(w * 0.32, h * 0.355), Vector2(w * 0.38, h * 0.235)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.48), 3.0, true)

	# Ana dagin arkasinda iki uzak zirve silueti; kenarlarda derinlik hissi.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(0, h * 0.34), Vector2(w * 0.075, h * 0.22),
		Vector2(w * 0.145, h * 0.30), Vector2(w * 0.205, h * 0.205),
		Vector2(w * 0.285, h * 0.34), Vector2(w * 0.30, h * 0.49),
		Vector2(0, h * 0.55)
	]), Color(p["rock"].r, p["rock"].g, p["rock"].b, 0.24))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.72, h * 0.36), Vector2(w * 0.79, h * 0.245),
		Vector2(w * 0.845, h * 0.31), Vector2(w * 0.91, h * 0.19),
		Vector2(w, h * 0.33), Vector2(w, h * 0.55), Vector2(w * 0.73, h * 0.52)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.30))
	for ridge_mark in range(4):
		var rx: float = w * (0.035 + float(ridge_mark) * 0.055)
		var ry: float = h * (0.32 - float(ridge_mark % 2) * 0.055)
		draw_line(Vector2(rx, ry), Vector2(rx + w * 0.035, ry + h * 0.045), Color(p["fog"].r, p["fog"].g, p["fog"].b, 0.28), 1.8, true)
	# Vadinin kenarlarinda dagilan hafif sis katmanlari.
	for mist in range(3):
		var mist_y: float = h * (0.49 + float(mist) * 0.095)
		var mist_alpha: float = 0.055 + float(mist) * 0.018
		draw_line(Vector2(w * 0.015, mist_y), Vector2(w * 0.245, mist_y - h * 0.012), Color(p["fog"].r, p["fog"].g, p["fog"].b, mist_alpha), 7.0 + float(mist) * 2.0, true)
		draw_line(Vector2(w * 0.755, mist_y - h * 0.018), Vector2(w * 0.985, mist_y), Color(p["fog"].r, p["fog"].g, p["fog"].b, mist_alpha), 7.0 + float(mist) * 2.0, true)

	# Ana zirvede genis, kirik bir kar tacı: doruk uzaktan tek bir kaya
	# ucundan ibaret kalmasin; kar/buzla kapli yuksek bir alp zirvesi gibi okunsun.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.405, h * 0.155), Vector2(w * 0.452, h * 0.115),
		Vector2(w * 0.485, h * 0.045), Vector2(w * 0.515, h * 0.025),
		Vector2(w * 0.548, h * 0.075), Vector2(w * 0.595, h * 0.145),
		Vector2(w * 0.565, h * 0.132), Vector2(w * 0.548, h * 0.166),
		Vector2(w * 0.525, h * 0.128), Vector2(w * 0.505, h * 0.175),
		Vector2(w * 0.482, h * 0.126), Vector2(w * 0.458, h * 0.17),
		Vector2(w * 0.438, h * 0.145)
	]), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.92))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.485, h * 0.045), Vector2(w * 0.515, h * 0.025),
		Vector2(w * 0.555, h * 0.105), Vector2(w * 0.525, h * 0.085),
		Vector2(w * 0.508, h * 0.112), Vector2(w * 0.495, h * 0.082)
	]), Color("#ffffff", 0.62))
	# Thin wind-sculpted cornice shadows add depth beneath the summit snow lip.
	for cornice in range(3):
		var cornice_y: float = h * (0.082 + float(cornice) * 0.012)
		var cornice_x: float = w * (0.455 + float(cornice) * 0.026)
		var cornice_len: float = w * (0.035 + float(cornice % 2) * 0.012)
		draw_polyline(PackedVector2Array([
			Vector2(cornice_x, cornice_y),
			Vector2(cornice_x + cornice_len * 0.42, cornice_y + h * 0.006),
			Vector2(cornice_x + cornice_len, cornice_y + h * 0.002)
		]), Color("#647b82", 0.28 if mountain_style == 0 else 0.34), 1.2, true)
		draw_line(Vector2(cornice_x + cornice_len * 0.12, cornice_y - h * 0.003), Vector2(cornice_x + cornice_len * 0.70, cornice_y - h * 0.004), Color("#ffffff", 0.34), 0.9, true)
	# Fine wind-carved snow ribs and tiny glints make the summit cap feel crisp.
	var snow_glint: float = 0.5 + 0.5 * sin(ambience_time * 1.7)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.425, h * 0.145),
		Vector2(w * 0.455, h * 0.125),
		Vector2(w * 0.482, h * 0.082)
	]), Color("#ffffff", 0.42), 1.6, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.535, h * 0.092),
		Vector2(w * 0.558, h * 0.128),
		Vector2(w * 0.579, h * 0.146)
	]), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.58), 1.4, true)
	draw_circle(Vector2(w * 0.485, h * 0.070), 1.4 + snow_glint * 0.8, Color("#ffffff", 0.28 + snow_glint * 0.34))
	draw_circle(Vector2(w * 0.548, h * 0.112), 1.1 + snow_glint * 0.6, Color("#effbff", 0.22 + snow_glint * 0.30))

	# Devasa orta yamaç yarığı: zirveden aşağı inen geniş, derin bir
	# buzul/kaya vadisi. Dağın yüzeyini yatay desenlerden ayırıp dikey
	# bir uçurum duvarı gibi okutmak için geniş kütleler kullanılır.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.475, h * 0.105), Vector2(w * 0.515, h * 0.075),
		Vector2(w * 0.555, h * 0.17), Vector2(w * 0.585, h * 0.32),
		Vector2(w * 0.555, h * 0.49), Vector2(w * 0.505, h * 0.66),
		Vector2(w * 0.455, h * 0.82), Vector2(w * 0.405, h * 0.96),
		Vector2(w * 0.365, h), Vector2(w * 0.425, h * 0.78),
		Vector2(w * 0.465, h * 0.59), Vector2(w * 0.49, h * 0.39),
		Vector2(w * 0.49, h * 0.23)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.46))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.515, h * 0.12), Vector2(w * 0.548, h * 0.205),
		Vector2(w * 0.565, h * 0.34), Vector2(w * 0.535, h * 0.48),
		Vector2(w * 0.495, h * 0.62), Vector2(w * 0.455, h * 0.76),
		Vector2(w * 0.425, h * 0.87), Vector2(w * 0.465, h * 0.65),
		Vector2(w * 0.505, h * 0.48), Vector2(w * 0.53, h * 0.31)
	]), Color(p["rock"].r, p["rock"].g, p["rock"].b, 0.34))
	# Yarığın kenarındaki keskin sırt, derinlik ve büyük ölçek hissi verir.
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.475, h * 0.16), Vector2(w * 0.465, h * 0.34),
		Vector2(w * 0.435, h * 0.54), Vector2(w * 0.385, h * 0.75),
		Vector2(w * 0.335, h * 0.91)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.52), 3.2, true)

	# Ana dag yuzeyini sade tut: iki buyuk kaya duzlugu ve tek bir
	# capraz golge kullan. Cok sayida ust uste binen facet, ekranda dagi
	# kirik kaya yigini gibi gosteriyordu.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.075, h), Vector2(w * 0.15, h * 0.70),
		Vector2(w * 0.29, h * 0.40), Vector2(w * 0.365, h * 0.22),
		Vector2(w * 0.445, h * 0.13), Vector2(w * 0.405, h * 0.42),
		Vector2(w * 0.32, h * 0.70), Vector2(w * 0.25, h)
	]), Color(p["face"].r, p["face"].g, p["face"].b, 0.72))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.515, h * 0.055), Vector2(w * 0.56, h * 0.13),
		Vector2(w * 0.65, h * 0.23), Vector2(w * 0.72, h * 0.39),
		Vector2(w * 0.83, h * 0.57), Vector2(w * 0.965, h),
		Vector2(w * 0.69, h), Vector2(w * 0.61, h * 0.72),
		Vector2(w * 0.555, h * 0.47)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.66))
	# Sol duzlugun ic kenarinda tek derin yarik; zirveden tabana akar.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.405, h * 0.30), Vector2(w * 0.475, h * 0.16),
		Vector2(w * 0.455, h * 0.48), Vector2(w * 0.385, h * 0.76),
		Vector2(w * 0.335, h * 0.93), Vector2(w * 0.365, h * 0.67)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.52))
	# Isiga bakan tek bir kenar cizgisi, duzlemi okunur kilir.
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.365, h * 0.24), Vector2(w * 0.305, h * 0.43),
		Vector2(w * 0.205, h * 0.66), Vector2(w * 0.15, h * 0.83)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.46), 3.0, true)
	# Subtle sunlit rock facets: broad translucent planes add form without
	# cluttering the climbing route or hiding any puzzle tiles.
	if mountain_style == 0:
		_draw_safe_polygon(PackedVector2Array([
			Vector2(w * 0.19, h * 0.61), Vector2(w * 0.285, h * 0.405),
			Vector2(w * 0.345, h * 0.285), Vector2(w * 0.315, h * 0.48),
			Vector2(w * 0.255, h * 0.665), Vector2(w * 0.205, h * 0.75)
		]), Color("#b6d18c", 0.12))
		_draw_safe_polygon(PackedVector2Array([
			Vector2(w * 0.62, h * 0.29), Vector2(w * 0.70, h * 0.37),
			Vector2(w * 0.79, h * 0.53), Vector2(w * 0.735, h * 0.49),
			Vector2(w * 0.675, h * 0.405)
		]), Color("#a7c985", 0.10))
		for glint in range(6):
			var glint_x: float = w * (0.20 + float(glint) * 0.095)
			var glint_y: float = h * (0.54 + float(glint % 3) * 0.105)
			draw_line(Vector2(glint_x, glint_y), Vector2(glint_x + w * 0.018, glint_y - h * 0.012), Color("#c6d99e", 0.24), 1.1, true)

	# Iki yandaki derin ucurum; merkezdeki dag govdesini one cikarir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(0, h * 0.12), Vector2(w * 0.075, h * 0.20),
		Vector2(w * 0.105, h * 0.39), Vector2(w * 0.075, h * 0.58),
		Vector2(w * 0.13, h * 0.78), Vector2(w * 0.09, h),
		Vector2(0, h)
	]), Color("#050b12", 0.94))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w, h * 0.10), Vector2(w * 0.925, h * 0.20),
		Vector2(w * 0.89, h * 0.39), Vector2(w * 0.94, h * 0.58),
		Vector2(w * 0.87, h * 0.79), Vector2(w * 0.92, h),
		Vector2(w, h)
	]), Color("#050b12", 0.96))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.075, h * 0.20), Vector2(w * 0.105, h * 0.39),
		Vector2(w * 0.075, h * 0.58), Vector2(w * 0.13, h * 0.78)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.62), 3.0, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.925, h * 0.20), Vector2(w * 0.89, h * 0.39),
		Vector2(w * 0.94, h * 0.58), Vector2(w * 0.87, h * 0.79)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.56), 3.0, true)

	# Zirve tacı: ilk dağda bile zirvenin yüksek ve keskin okunması için
	# kaya tepesine oturan geniş kar/buz çıkıntıları.
	if mountain_style < 2:
		_draw_safe_polygon(PackedVector2Array([
			Vector2(w * 0.405, h * 0.19), Vector2(w * 0.455, h * 0.105),
			Vector2(w * 0.485, h * 0.045), Vector2(w * 0.515, h * 0.025),
			Vector2(w * 0.545, h * 0.095), Vector2(w * 0.575, h * 0.16),
			Vector2(w * 0.535, h * 0.135), Vector2(w * 0.505, h * 0.105),
			Vector2(w * 0.475, h * 0.145), Vector2(w * 0.445, h * 0.17)
		]), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.66))
		_draw_safe_polygon(PackedVector2Array([
			Vector2(w * 0.445, h * 0.14), Vector2(w * 0.485, h * 0.055),
			Vector2(w * 0.505, h * 0.09), Vector2(w * 0.485, h * 0.16),
			Vector2(w * 0.455, h * 0.20)
		]), Color("#f0e5d8", 0.52))
	# Kar tacının altındaki koyu yarık, zirve çıkıntısına belirgin hacim verir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.485, h * 0.17), Vector2(w * 0.515, h * 0.12),
		Vector2(w * 0.548, h * 0.19), Vector2(w * 0.535, h * 0.235),
		Vector2(w * 0.505, h * 0.205)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.40))

	# Zirvede kar sirtlari; yalniz soguk daglarda.
	if mountain_style >= 2:
		_draw_safe_polygon(PackedVector2Array([
			Vector2(w * 0.405, h * 0.19), Vector2(w * 0.485, h * 0.045),
			Vector2(w * 0.515, h * 0.025), Vector2(w * 0.555, h * 0.105),
			Vector2(w * 0.59, h * 0.20), Vector2(w * 0.535, h * 0.16),
			Vector2(w * 0.50, h * 0.13), Vector2(w * 0.465, h * 0.17)
		]), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.94))
		draw_line(Vector2(w * 0.49, h * 0.045), Vector2(w * 0.44, h * 0.20), Color("#ffffff", 0.88), 3.0, true)
	else:
		_draw_safe_polygon(PackedVector2Array([
			Vector2(w * 0.445, h * 0.13), Vector2(w * 0.485, h * 0.045),
			Vector2(w * 0.515, h * 0.025), Vector2(w * 0.54, h * 0.11),
			Vector2(w * 0.51, h * 0.085), Vector2(w * 0.49, h * 0.12)
		]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.48))

	# Dag yuzeyinde birkac kisa, egimli kaya cikintisi; paralel serit yok.
	for ledge in range(5):
		var t: float = float(ledge)
		var lx: float = w * (0.20 + fposmod(t * 0.173, 0.55))
		var ly: float = h * (0.37 + t * 0.105)
		var ledge_points := PackedVector2Array([
			Vector2(lx, ly), Vector2(lx + w * 0.055, ly - h * 0.018),
			Vector2(lx + w * 0.105, ly + h * 0.012),
			Vector2(lx + w * 0.082, ly + h * 0.027)
		])
		_draw_safe_polygon(ledge_points, Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.62))
		draw_line(ledge_points[0], ledge_points[2], Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.46), 2.0, true)

	# Yeni kaya katmanlari: ana yamaçta doğal, geniş yüzeyler ve aşınmış sırtlar.
	# Bu dekorlar bulmaca tutamaklarının konumuna veya tıklama alanına dokunmaz.
	for shelf in range(4):
		var t: float = float(shelf)
		var sx: float = w * (0.16 + t * 0.19)
		var sy: float = h * (0.48 + float((shelf * 3) % 4) * 0.105)
		var shelf_points := PackedVector2Array([
			Vector2(sx, sy),
			Vector2(sx + w * 0.075, sy - h * 0.022),
			Vector2(sx + w * 0.13, sy + h * 0.012),
			Vector2(sx + w * 0.105, sy + h * 0.032),
			Vector2(sx + w * 0.025, sy + h * 0.026)
		])
		_draw_safe_polygon(shelf_points, Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.34))
		draw_line(shelf_points[0], shelf_points[2], Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.30), 1.6, true)
		if mountain_style >= 1 and shelf % 2 == 0:
			draw_line(shelf_points[1], shelf_points[2], Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.56), 2.0, true)

	# Rüzgarın taşıdığı ince kar izleri, özellikle yüksek dağlarda yamaçları giydirir.
	for drift in range(6):
		var dx: float = w * (0.18 + float((drift * 17) % 61) / 100.0)
		var dy: float = h * (0.36 + float((drift * 13) % 48) / 100.0)
		var drift_width: float = w * (0.025 + float(drift % 3) * 0.009)
		var drift_color: Color = p["snow"] if mountain_style >= 1 else p["ridge"]
		draw_line(Vector2(dx, dy), Vector2(dx + drift_width, dy - h * 0.012), Color(drift_color.r, drift_color.g, drift_color.b, 0.24), 1.4, true)

	# Yamaç çıkıntılarına oturan doğal kar/buz birikintileri.
	for patch in range(5):
		var px: float = w * (0.19 + float((patch * 23) % 57) / 100.0)
		var py: float = h * (0.43 + float((patch * 17) % 42) / 100.0)
		var pw: float = w * (0.025 + float(patch % 3) * 0.012)
		var snow_tone: Color = p["snow"] if mountain_style >= 1 else Color("#d6c7bb")
		_draw_safe_polygon(PackedVector2Array([
			Vector2(px, py), Vector2(px + pw * 0.38, py - h * 0.009),
			Vector2(px + pw, py + h * 0.004), Vector2(px + pw * 0.72, py + h * 0.012),
			Vector2(px + pw * 0.18, py + h * 0.008)
		]), Color(snow_tone.r, snow_tone.g, snow_tone.b, 0.48 if mountain_style >= 1 else 0.26))
		if mountain_style >= 2:
			draw_line(Vector2(px + pw * 0.18, py + h * 0.004), Vector2(px + pw * 0.72, py + h * 0.008), Color("#f4fdff", 0.68), 1.2, true)

	# Kaya yuzeylerinde dogal asinma catlaklari; rota ve hucre alanlarindan uzak.
	for crack in range(7):
		var cx: float = w * (0.205 + float((crack * 19) % 59) / 100.0)
		var cy: float = h * (0.405 + float((crack * 11) % 43) / 100.0)
		var crack_len: float = h * (0.018 + float(crack % 3) * 0.008)
		var crack_color: Color = p["shadow"] if mountain_style < 2 else Color("#35505f")
		draw_line(Vector2(cx, cy), Vector2(cx - w * 0.009, cy + crack_len * 0.55), Color(crack_color.r, crack_color.g, crack_color.b, 0.30), 1.1, true)
		draw_line(Vector2(cx - w * 0.009, cy + crack_len * 0.55), Vector2(cx + w * 0.004, cy + crack_len), Color(crack_color.r, crack_color.g, crack_color.b, 0.22), 0.9, true)
		if mountain_style >= 2 and crack % 2 == 0:
			draw_line(Vector2(cx + w * 0.002, cy + crack_len * 0.18), Vector2(cx + w * 0.013, cy + crack_len * 0.42), Color("#e7f8ff", 0.42), 1.0, true)

	# Soguk zirvelerde kaya cikintilarinin altinda kucuk buz sarkitlari.
	if mountain_style >= 2:
		for icicle in range(6):
			var ix: float = w * (0.225 + float((icicle * 13) % 53) / 100.0)
			var iy: float = h * (0.455 + float((icicle * 7) % 4) * 0.105)
			var ih: float = h * (0.012 + float(icicle % 3) * 0.006)
			_draw_safe_polygon(PackedVector2Array([
				Vector2(ix, iy), Vector2(ix + w * 0.008, iy + ih * 0.72),
				Vector2(ix + w * 0.014, iy + ih), Vector2(ix + w * 0.019, iy + ih * 0.68),
				Vector2(ix + w * 0.024, iy)
			]), Color("#c9efff", 0.48 if mountain_style == 2 else 0.68))
			draw_line(Vector2(ix + w * 0.010, iy + ih * 0.12), Vector2(ix + w * 0.014, iy + ih * 0.76), Color("#ffffff", 0.72), 1.0, true)

	# Kaya yuzeylerinde katmanli mineral damar izleri; dagin dokusunu zenginlestirir.
	for vein in range(5):
		var vx: float = w * (0.235 + float((vein * 17) % 49) / 100.0)
		var vy: float = h * (0.505 + float((vein * 9) % 4) * 0.092)
		var vw: float = w * (0.018 + float(vein % 2) * 0.012)
		var vein_tone: Color = p["ridge"] if mountain_style < 2 else Color("#a9d7e8")
		draw_line(Vector2(vx, vy), Vector2(vx + vw * 0.42, vy - h * 0.012), Color(vein_tone.r, vein_tone.g, vein_tone.b, 0.30), 1.5, true)
		draw_line(Vector2(vx + vw * 0.42, vy - h * 0.012), Vector2(vx + vw, vy + h * 0.006), Color(vein_tone.r, vein_tone.g, vein_tone.b, 0.22), 1.1, true)
		if mountain_style >= 2 and vein % 2 == 0:
			draw_line(Vector2(vx + vw * 0.25, vy - h * 0.004), Vector2(vx + vw * 0.72, vy + h * 0.002), Color("#effbff", 0.42), 0.9, true)

	# Ilk dagin dis yamaclarinda ekranda rahat secilen cam agaclari ve kaya yosunlari.
	# Buyuk agaclar yalnizca dis kenarlarda kalir; tirmanis rotasini kapatmaz.
	if mountain_style == 0:
		for tree in range(7):
			var left_side: bool = tree % 2 == 0
			var tx: float = w * (0.075 + float(tree / 2) * 0.045) if left_side else w * (0.925 - float(tree / 2) * 0.045)
			var ty: float = h * (0.605 + float(tree % 3) * 0.045)
			var tree_h: float = h * (0.095 + float(tree % 2) * 0.018)
			draw_line(Vector2(tx, ty), Vector2(tx, ty - tree_h * 0.78), Color("#493d32", 0.98), 3.0, true)
			for tier in range(4):
				var tier_y: float = ty - tree_h * (0.22 + float(tier) * 0.19)
				var tier_w: float = w * (0.020 + float(3 - tier) * 0.006)
				_draw_safe_polygon(PackedVector2Array([
					Vector2(tx, tier_y - tree_h * 0.34),
					Vector2(tx - tier_w, tier_y + tree_h * 0.13),
					Vector2(tx + tier_w, tier_y + tree_h * 0.13)
				]), Color("#294b3c", 0.98 - float(tier) * 0.08))
		for moss in range(7):
			var mx: float = w * (0.105 + float((moss * 13) % 77) / 100.0)
			if mx > w * 0.28 and mx < w * 0.72:
				continue
			var my: float = h * (0.625 + float((moss * 9) % 19) / 100.0)
			_draw_safe_polygon(PackedVector2Array([
				Vector2(mx, my), Vector2(mx + w * 0.012, my - h * 0.006),
				Vector2(mx + w * 0.027, my - h * 0.002),
				Vector2(mx + w * 0.021, my + h * 0.006), Vector2(mx + w * 0.005, my + h * 0.005)
			]), Color("#52734c", 0.62))
			draw_line(Vector2(mx + w * 0.006, my), Vector2(mx + w * 0.021, my - h * 0.002), Color("#9ab477", 0.44), 1.0, true)

	# Y71: remove the two long decorative anchor lines that crossed the whole
	# wall and competed with the actual seven-anchor climbing rope. The main
	# rope and right-side via-ferrata ladder remain the only prominent safety lines.

	# Clouds drift in the open valley, away from the central climbing face.
	for cloud in range(3):
		var cloud_w: float = w * 0.18
		var travel: float = fposmod(ambience_time * (4.0 + float(cloud) * 1.5) + float(cloud) * w * 0.39, w + cloud_w * 2.0)
		var cloud_x: float = travel - cloud_w
		var cloud_y: float = h * (0.30 + float(cloud % 2) * 0.22)
		for puff in range(4):
			draw_circle(Vector2(cloud_x + float(puff) * cloud_w * 0.20, cloud_y + sin(ambience_time * 0.55 + float(puff)) * 2.0), 6.0 + float(puff % 2) * 2.5, Color(p["fog"].r, p["fog"].g, p["fog"].b, 0.07))

	_draw_wall_surface_details(w, h, p)
	_draw_grand_cliff_buttresses(w, h, p)
	_draw_vertical_rock_ribs(w, h, p)
	_draw_overhanging_cliff_shelves(w, h, p)
	_draw_mountain_identity_details(w, h, p)
	_draw_cliff_bridge_network(w, h, p)
	_draw_climbing_route_details(w, h, p)
	if snake_active:
		_draw_cliff_serpent(w, h)
	if rockfall_active:
		_draw_rockfall_ambience(w, h)
	_draw_cliff_cave(w, h, p)
	_draw_cave_crystal_glow(w, h)
	# Ilk kayalik dagda ana siluet, zirve, halatlar ve magara yeterli.
	# Ileri dag stillerindeki buzul/kaya dekor katmanlarini ilk seviyede
	# cizme; ust uste binen facet'ler oynanabilir alani boguyordu.
	if mountain_style == 0:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		_draw_wind_particles(w, h)
		for tree_index in range(9):
			var tree_x: float = w * (0.035 + float(tree_index) * 0.115)
			var tree_y: float = h * (0.92 + float(tree_index % 3) * 0.018)
			_draw_safe_polygon(PackedVector2Array([
				Vector2(tree_x, tree_y), Vector2(tree_x - 7.0, tree_y + 18.0), Vector2(tree_x + 7.0, tree_y + 18.0)
			]), Color("#14251f", 0.88))
			_draw_safe_polygon(PackedVector2Array([
				Vector2(tree_x, tree_y + 8.0), Vector2(tree_x - 9.0, tree_y + 23.0), Vector2(tree_x + 9.0, tree_y + 23.0)
			]), Color("#1b3028", 0.92))
		return
	# Zirvenin iki yaninda genis buzul alanlari: ince cizgi degil, dag yuzeyine
	# oturan buyuk kar kitleleri ve asagi dogru kirilan buz oluklari.
	var glacier_tone: Color = p["snow"]
	var glacier_shadow: Color = Color("#8fb6c9") if mountain_style >= 2 else Color("#8d9aa4")
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.405, h * 0.185), Vector2(w * 0.455, h * 0.105),
		Vector2(w * 0.485, h * 0.065), Vector2(w * 0.472, h * 0.205),
		Vector2(w * 0.425, h * 0.335), Vector2(w * 0.365, h * 0.455),
		Vector2(w * 0.335, h * 0.475), Vector2(w * 0.375, h * 0.335)
	]), Color(glacier_tone.r, glacier_tone.g, glacier_tone.b, 0.34))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.535, h * 0.115), Vector2(w * 0.575, h * 0.175),
		Vector2(w * 0.625, h * 0.285), Vector2(w * 0.685, h * 0.405),
		Vector2(w * 0.665, h * 0.435), Vector2(w * 0.595, h * 0.335),
		Vector2(w * 0.555, h * 0.235)
	]), Color(glacier_tone.r, glacier_tone.g, glacier_tone.b, 0.28))
	# Buzulun derin mavi catlaklari buyuk yuzeyin egimini ve kalinligini okutur.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.435, h * 0.235), Vector2(w * 0.455, h * 0.195),
		Vector2(w * 0.425, h * 0.355), Vector2(w * 0.385, h * 0.435),
		Vector2(w * 0.402, h * 0.335)
	]), Color(glacier_shadow.r, glacier_shadow.g, glacier_shadow.b, 0.30))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.565, h * 0.205), Vector2(w * 0.585, h * 0.255),
		Vector2(w * 0.645, h * 0.375), Vector2(w * 0.615, h * 0.345),
		Vector2(w * 0.58, h * 0.275)
	]), Color(glacier_shadow.r, glacier_shadow.g, glacier_shadow.b, 0.26))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.455, h * 0.145), Vector2(w * 0.425, h * 0.255),
		Vector2(w * 0.385, h * 0.365)
	]), Color(glacier_tone.r, glacier_tone.g, glacier_tone.b, 0.56), 2.6, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.565, h * 0.19), Vector2(w * 0.605, h * 0.285),
		Vector2(w * 0.655, h * 0.385)
	]), Color(glacier_tone.r, glacier_tone.g, glacier_tone.b, 0.48), 2.4, true)
	# Zirvenin sag omzundan inen genis serak/buz duvari: parcalanmis
	# buz kuleleri ve derin yariklar, kar alanini tek bir duz leke olmaktan cikarir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.585, h * 0.205), Vector2(w * 0.635, h * 0.255),
		Vector2(w * 0.685, h * 0.355), Vector2(w * 0.735, h * 0.49),
		Vector2(w * 0.695, h * 0.535), Vector2(w * 0.655, h * 0.435),
		Vector2(w * 0.615, h * 0.335)
	]), Color(glacier_tone.r, glacier_tone.g, glacier_tone.b, 0.30))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.625, h * 0.285), Vector2(w * 0.665, h * 0.325),
		Vector2(w * 0.685, h * 0.395), Vector2(w * 0.655, h * 0.425),
		Vector2(w * 0.625, h * 0.375)
	]), Color(glacier_shadow.r, glacier_shadow.g, glacier_shadow.b, 0.42))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.695, h * 0.445), Vector2(w * 0.725, h * 0.475),
		Vector2(w * 0.755, h * 0.555), Vector2(w * 0.715, h * 0.575),
		Vector2(w * 0.685, h * 0.515)
	]), Color(glacier_tone.r, glacier_tone.g, glacier_tone.b, 0.24))
	# Buz kulelerinin altinda koyu yariklar, ustunde keskin isik alan kiriklar.
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.615, h * 0.30), Vector2(w * 0.645, h * 0.365),
		Vector2(w * 0.625, h * 0.415), Vector2(w * 0.665, h * 0.485)
	]), Color(glacier_shadow.r, glacier_shadow.g, glacier_shadow.b, 0.72), 3.4, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.685, h * 0.405), Vector2(w * 0.715, h * 0.465),
		Vector2(w * 0.70, h * 0.52)
	]), Color(glacier_tone.r, glacier_tone.g, glacier_tone.b, 0.66), 2.6, true)
	# Buz duvarinin eteginde kopmus serak bloklari.
	for serac in range(4):
		var sx: float = w * (0.635 + float(serac) * 0.038)
		var sy: float = h * (0.535 + float(serac % 2) * 0.045)
		var sw: float = w * (0.018 + float(serac % 2) * 0.006)
		var sh: float = h * (0.026 + float(serac % 3) * 0.008)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(sx - sw, sy), Vector2(sx - sw * 0.35, sy - sh),
			Vector2(sx + sw * 0.75, sy - sh * 0.72),
			Vector2(sx + sw, sy + sh * 0.18), Vector2(sx - sw * 0.45, sy + sh * 0.42)
		]), Color(glacier_shadow.r, glacier_shadow.g, glacier_shadow.b, 0.62))
		draw_line(Vector2(sx - sw * 0.28, sy - sh * 0.68), Vector2(sx + sw * 0.55, sy - sh * 0.52), Color(glacier_tone.r, glacier_tone.g, glacier_tone.b, 0.62), 1.8, true)

	# Zirve bati yamacinda asili kar cikintisi (cornice): ustte genis
	# kar kapagi, altinda koyu bosluk ve kopmaya hazir disli buz dudagi.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.335, h * 0.245), Vector2(w * 0.375, h * 0.175),
		Vector2(w * 0.425, h * 0.105), Vector2(w * 0.475, h * 0.075),
		Vector2(w * 0.515, h * 0.115), Vector2(w * 0.485, h * 0.175),
		Vector2(w * 0.435, h * 0.205), Vector2(w * 0.385, h * 0.285)
	]), Color(glacier_tone.r, glacier_tone.g, glacier_tone.b, 0.66))
	# Kar cikintisinin alt yuzeyi, zirveye dogru uzanan derin bir golge verir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.355, h * 0.235), Vector2(w * 0.405, h * 0.205),
		Vector2(w * 0.455, h * 0.155), Vector2(w * 0.505, h * 0.145),
		Vector2(w * 0.485, h * 0.205), Vector2(w * 0.435, h * 0.245),
		Vector2(w * 0.385, h * 0.305)
	]), Color(glacier_shadow.r, glacier_shadow.g, glacier_shadow.b, 0.68))
	# Disli buz dudagi ve kar yuzeyindeki kirilma izleri.
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.345, h * 0.235), Vector2(w * 0.385, h * 0.205),
		Vector2(w * 0.425, h * 0.145), Vector2(w * 0.475, h * 0.105),
		Vector2(w * 0.515, h * 0.125)
	]), Color(glacier_tone.lightened(0.22).r, glacier_tone.lightened(0.22).g, glacier_tone.lightened(0.22).b, 0.88), 3.0, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.405, h * 0.215), Vector2(w * 0.395, h * 0.265),
		Vector2(w * 0.375, h * 0.295)
	]), Color(glacier_shadow.r, glacier_shadow.g, glacier_shadow.b, 0.86), 2.8, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.465, h * 0.175), Vector2(w * 0.455, h * 0.225),
		Vector2(w * 0.435, h * 0.255)
	]), Color(glacier_shadow.r, glacier_shadow.g, glacier_shadow.b, 0.78), 2.4, true)
	# Asili kapagin altindan sarkan kisa buz disleri.
	for tooth in range(4):
		var tx: float = w * (0.385 + float(tooth) * 0.031)
		var ty: float = h * (0.255 + float(tooth % 2) * 0.018)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(tx - w * 0.010, ty), Vector2(tx, ty + h * 0.045),
			Vector2(tx + w * 0.012, ty - h * 0.006)
		]), glacier_shadow.lightened(0.18))

	# Orta-sol yüzde devasa kopmuş kaya balkonu: kalın üst tabla,
	# altındaki sert karanlık boşluk ve dışarı taşan kırık kaya dişleri.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.105, h * 0.505), Vector2(w * 0.185, h * 0.455),
		Vector2(w * 0.275, h * 0.465), Vector2(w * 0.345, h * 0.525),
		Vector2(w * 0.315, h * 0.585), Vector2(w * 0.225, h * 0.565),
		Vector2(w * 0.155, h * 0.595), Vector2(w * 0.085, h * 0.565)
	]), p["face"].lightened(0.10))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.115, h * 0.555), Vector2(w * 0.205, h * 0.565),
		Vector2(w * 0.285, h * 0.545), Vector2(w * 0.345, h * 0.525),
		Vector2(w * 0.305, h * 0.635), Vector2(w * 0.235, h * 0.675),
		Vector2(w * 0.155, h * 0.635), Vector2(w * 0.095, h * 0.605)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.78))
	# Balkonun kopmuş ön kenarında iri, düzensiz kaya dişleri.
	for tooth in range(5):
		var tx: float = w * (0.145 + float(tooth) * 0.041)
		var ty: float = h * (0.585 + float(tooth % 2) * 0.018)
		var tw: float = w * (0.018 + float(tooth % 3) * 0.004)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(tx - tw, ty - h * 0.018),
			Vector2(tx + tw, ty - h * 0.012),
			Vector2(tx + tw * 0.18, ty + h * (0.045 + float(tooth % 2) * 0.018))
		]), p["shadow"].darkened(0.08))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.115, h * 0.505), Vector2(w * 0.185, h * 0.475),
		Vector2(w * 0.275, h * 0.485), Vector2(w * 0.335, h * 0.535)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.62), 3.0, true)
	# Balkonun altından aşağı kopan iki iri blok, dikey ölçeği güçlendirir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.185, h * 0.675), Vector2(w * 0.235, h * 0.655),
		Vector2(w * 0.265, h * 0.715), Vector2(w * 0.225, h * 0.765),
		Vector2(w * 0.175, h * 0.735)
	]), p["rock"].darkened(0.18))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.295, h * 0.665), Vector2(w * 0.335, h * 0.645),
		Vector2(w * 0.365, h * 0.695), Vector2(w * 0.335, h * 0.745),
		Vector2(w * 0.285, h * 0.715)
	]), p["shadow"].lightened(0.12))

	# Sol ana duvarda devasa basamakli kaya burnu: tabandan yukselen
	# genis kitle ve altindaki karanlik kesik, dagin olcegini buyutur.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.055, h * 0.91), Vector2(w * 0.115, h * 0.70),
		Vector2(w * 0.19, h * 0.59), Vector2(w * 0.275, h * 0.55),
		Vector2(w * 0.245, h * 0.68), Vector2(w * 0.185, h * 0.79),
		Vector2(w * 0.145, h * 0.96), Vector2(w * 0.055, h * 0.91)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.62))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.115, h * 0.70), Vector2(w * 0.19, h * 0.59),
		Vector2(w * 0.275, h * 0.55), Vector2(w * 0.245, h * 0.68),
		Vector2(w * 0.185, h * 0.79), Vector2(w * 0.145, h * 0.83)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.26))
	# Kaya burnunun altindan tabana dogru acilan yarik.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.235, h * 0.70), Vector2(w * 0.275, h * 0.64),
		Vector2(w * 0.255, h * 0.82), Vector2(w * 0.205, h * 0.98),
		Vector2(w * 0.185, h), Vector2(w * 0.215, h * 0.84)
	]), Color("#070d14", 0.52))
	# Tabanda dag eteğine yığılan iri moloz ve kopmuş kaya blokları.
	for boulder in range(6):
		var bx: float = w * (0.12 + float(boulder) * 0.145)
		var by: float = h * (0.955 + float(boulder % 2) * 0.018)
		var bw: float = w * (0.035 + float(boulder % 3) * 0.009)
		var bh: float = h * (0.025 + float(boulder % 2) * 0.012)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(bx - bw, by), Vector2(bx - bw * 0.48, by - bh),
			Vector2(bx + bw * 0.55, by - bh * 0.82),
			Vector2(bx + bw, by + bh * 0.22), Vector2(bx - bw * 0.35, by + bh * 0.38)
		]), p["shadow"].lightened(0.08))
		draw_line(Vector2(bx - bw * 0.42, by - bh * 0.72), Vector2(bx + bw * 0.45, by - bh * 0.58), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.30), 1.8, true)
	# Orta yarigin tabaninda genis buzul-moloz konisi: zirveden kopup
	# vadi boyunca biriken kar ve kaya kutlesi, dagin tabanini tek duzlem olmaktan cikarir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.355, h * 0.79), Vector2(w * 0.425, h * 0.70),
		Vector2(w * 0.485, h * 0.72), Vector2(w * 0.545, h * 0.79),
		Vector2(w * 0.665, h * 0.96), Vector2(w * 0.705, h),
		Vector2(w * 0.285, h), Vector2(w * 0.325, h * 0.91)
	]), Color(glacier_shadow.r, glacier_shadow.g, glacier_shadow.b, 0.30))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.405, h * 0.83), Vector2(w * 0.465, h * 0.76),
		Vector2(w * 0.515, h * 0.80), Vector2(w * 0.585, h * 0.91),
		Vector2(w * 0.625, h), Vector2(w * 0.365, h),
		Vector2(w * 0.385, h * 0.92)
	]), Color(glacier_tone.r, glacier_tone.g, glacier_tone.b, 0.22))
	# Koninin iki yanindaki kirik moren sirtlari ve derin yariklar.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.325, h * 0.88), Vector2(w * 0.405, h * 0.82),
		Vector2(w * 0.435, h * 0.86), Vector2(w * 0.385, h * 0.96),
		Vector2(w * 0.315, h)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.48))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.535, h * 0.84), Vector2(w * 0.605, h * 0.90),
		Vector2(w * 0.685, h), Vector2(w * 0.595, h),
		Vector2(w * 0.555, h * 0.93)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.42))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.445, h * 0.80), Vector2(w * 0.465, h * 0.88),
		Vector2(w * 0.435, h * 0.97)
	]), Color(glacier_tone.r, glacier_tone.g, glacier_tone.b, 0.52), 2.8, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.555, h * 0.86), Vector2(w * 0.585, h * 0.93),
		Vector2(w * 0.615, h * 0.985)
	]), Color(glacier_shadow.r, glacier_shadow.g, glacier_shadow.b, 0.48), 2.4, true)
	# Sol orta yamacta genis buz sarkiti/serak duvari: tek tek cizgiler
	# yerine buyuk hacimli buz bloklari, aralarinda koyu yariklar.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.055, h * 0.405), Vector2(w * 0.155, h * 0.365),
		Vector2(w * 0.255, h * 0.425), Vector2(w * 0.305, h * 0.545),
		Vector2(w * 0.265, h * 0.685), Vector2(w * 0.175, h * 0.735),
		Vector2(w * 0.105, h * 0.645), Vector2(w * 0.035, h * 0.525)
	]), Color(glacier_tone.r, glacier_tone.g, glacier_tone.b, 0.50))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.155, h * 0.405), Vector2(w * 0.235, h * 0.455),
		Vector2(w * 0.275, h * 0.565), Vector2(w * 0.225, h * 0.665),
		Vector2(w * 0.185, h * 0.625), Vector2(w * 0.205, h * 0.535)
	]), Color(glacier_shadow.r, glacier_shadow.g, glacier_shadow.b, 0.78))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.065, h * 0.465), Vector2(w * 0.125, h * 0.405),
		Vector2(w * 0.165, h * 0.485), Vector2(w * 0.145, h * 0.615),
		Vector2(w * 0.095, h * 0.585)
	]), Color(glacier_tone.lightened(0.20).r, glacier_tone.lightened(0.20).g, glacier_tone.lightened(0.20).b, 0.56))
	# Buz duvarinin kirik dis kenari ve iki derin yarik.
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.055, h * 0.405), Vector2(w * 0.155, h * 0.365),
		Vector2(w * 0.255, h * 0.425), Vector2(w * 0.305, h * 0.545)
	]), Color(glacier_tone.lightened(0.32).r, glacier_tone.lightened(0.32).g, glacier_tone.lightened(0.32).b, 0.74), 3.2, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.155, h * 0.445), Vector2(w * 0.135, h * 0.525),
		Vector2(w * 0.165, h * 0.615), Vector2(w * 0.145, h * 0.685)
	]), Color(glacier_shadow.r, glacier_shadow.g, glacier_shadow.b, 0.92), 4.0, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.245, h * 0.505), Vector2(w * 0.215, h * 0.565),
		Vector2(w * 0.235, h * 0.635)
	]), Color(glacier_shadow.r, glacier_shadow.g, glacier_shadow.b, 0.82), 3.0, true)
	# Duvarin eteginde birikmis kopuk buz bloklari.
	for shard in range(3):
		var sx: float = w * (0.105 + float(shard) * 0.065)
		var sy: float = h * (0.715 + float(shard % 2) * 0.025)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(sx - w * 0.027, sy), Vector2(sx - w * 0.012, sy - h * 0.045),
			Vector2(sx + w * 0.026, sy - h * 0.028), Vector2(sx + w * 0.034, sy + h * 0.012),
			Vector2(sx - w * 0.008, sy + h * 0.026)
		]), glacier_shadow.lightened(0.12))
		draw_line(Vector2(sx - w * 0.010, sy - h * 0.030), Vector2(sx + w * 0.020, sy - h * 0.018), Color(glacier_tone.r, glacier_tone.g, glacier_tone.b, 0.64), 2.0, true)

	# Sol ust yamacta ana zirveye baglanan buyuk kirik kaya cikintisi.
	# Genis ust yuzey ve altindaki keskin golge, dag siluetine ikinci bir
	# belirgin yukseklik katmani kazandirir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.205, h * 0.405), Vector2(w * 0.255, h * 0.325),
		Vector2(w * 0.325, h * 0.265), Vector2(w * 0.405, h * 0.205),
		Vector2(w * 0.445, h * 0.245), Vector2(w * 0.385, h * 0.325),
		Vector2(w * 0.325, h * 0.405), Vector2(w * 0.255, h * 0.455)
	]), p["face"].lightened(0.10))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.255, h * 0.455), Vector2(w * 0.325, h * 0.405),
		Vector2(w * 0.385, h * 0.325), Vector2(w * 0.445, h * 0.245),
		Vector2(w * 0.425, h * 0.365), Vector2(w * 0.365, h * 0.485),
		Vector2(w * 0.285, h * 0.535), Vector2(w * 0.225, h * 0.515)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.70))
	# Ust kenarda kirilmis kar kapagi ve disari uzanan kaya disleri.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.245, h * 0.345), Vector2(w * 0.295, h * 0.285),
		Vector2(w * 0.355, h * 0.245), Vector2(w * 0.405, h * 0.205),
		Vector2(w * 0.385, h * 0.275), Vector2(w * 0.325, h * 0.325),
		Vector2(w * 0.275, h * 0.385)
	]), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.76))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.215, h * 0.405), Vector2(w * 0.275, h * 0.345),
		Vector2(w * 0.335, h * 0.295), Vector2(w * 0.405, h * 0.225)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.66), 3.2, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.305, h * 0.395), Vector2(w * 0.345, h * 0.445),
		Vector2(w * 0.375, h * 0.505)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.88), 4.0, true)
	# Kopmus iki kaya parcasi cikintinin altinda asili kalir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.255, h * 0.515), Vector2(w * 0.305, h * 0.495),
		Vector2(w * 0.325, h * 0.555), Vector2(w * 0.285, h * 0.595),
		Vector2(w * 0.245, h * 0.565)
	]), p["shadow"].lightened(0.08))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.365, h * 0.455), Vector2(w * 0.405, h * 0.435),
		Vector2(w * 0.425, h * 0.495), Vector2(w * 0.385, h * 0.535),
		Vector2(w * 0.345, h * 0.505)
	]), p["rock"].darkened(0.16))

	# Sag orta duvarda yukselen ikinci kaya payandasi: genis omuz,
	# keskin zirve ve tabana dogru acilan koyu yarik ana dagi daha heybetli yapar.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.625, h * 0.565), Vector2(w * 0.665, h * 0.405),
		Vector2(w * 0.715, h * 0.285), Vector2(w * 0.765, h * 0.345),
		Vector2(w * 0.825, h * 0.535), Vector2(w * 0.875, h * 0.705),
		Vector2(w * 0.815, h * 0.675), Vector2(w * 0.755, h * 0.555),
		Vector2(w * 0.695, h * 0.625)
	]), p["face"].lightened(0.06))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.715, h * 0.315), Vector2(w * 0.765, h * 0.345),
		Vector2(w * 0.825, h * 0.535), Vector2(w * 0.875, h * 0.705),
		Vector2(w * 0.835, h * 0.745), Vector2(w * 0.785, h * 0.585),
		Vector2(w * 0.745, h * 0.455)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.72))
	# Payandanin iki yaninda derin, birbirinden ayrilan catlaklar.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.685, h * 0.405), Vector2(w * 0.705, h * 0.365),
		Vector2(w * 0.675, h * 0.535), Vector2(w * 0.635, h * 0.675),
		Vector2(w * 0.645, h * 0.555)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.76))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.715, h * 0.315), Vector2(w * 0.695, h * 0.435),
		Vector2(w * 0.665, h * 0.555), Vector2(w * 0.635, h * 0.655)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.58), 3.0, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.765, h * 0.375), Vector2(w * 0.795, h * 0.495),
		Vector2(w * 0.835, h * 0.625)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.34), 2.4, true)
	# Kopan kaya dilimleri payandanin dibinde birikir.
	for slab in range(3):
		var sx: float = w * (0.665 + float(slab) * 0.075)
		var sy: float = h * (0.695 + float(slab % 2) * 0.035)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(sx - w * 0.026, sy), Vector2(sx - w * 0.008, sy - h * 0.042),
			Vector2(sx + w * 0.030, sy - h * 0.025), Vector2(sx + w * 0.034, sy + h * 0.018),
			Vector2(sx - w * 0.012, sy + h * 0.030)
		]), p["shadow"].lightened(0.12))

	# Sag alt yamaçta disari tasan dev kaya balkonu: ustte aydinlik
	# kirik yuzey, altinda derin golge ve kopmus bloklar ile gercek bir
	# dik duvar/burun etkisi olusturur; bulmaca tutamaklarina dokunmaz.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.675, h * 0.585), Vector2(w * 0.765, h * 0.555),
		Vector2(w * 0.855, h * 0.625), Vector2(w * 0.935, h * 0.765),
		Vector2(w * 0.895, h * 0.805), Vector2(w * 0.805, h * 0.745),
		Vector2(w * 0.735, h * 0.685)
	]), Color(p["face"].r, p["face"].g, p["face"].b, 0.42))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.695, h * 0.665), Vector2(w * 0.775, h * 0.705),
		Vector2(w * 0.865, h * 0.765), Vector2(w * 0.925, h * 0.795),
		Vector2(w * 0.895, h * 0.855), Vector2(w * 0.805, h * 0.825),
		Vector2(w * 0.725, h * 0.765)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.72))
	# Balkonun kirilan on kenari ve duvar boyunca inen derin catlaklar.
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.685, h * 0.595), Vector2(w * 0.765, h * 0.565),
		Vector2(w * 0.855, h * 0.635), Vector2(w * 0.925, h * 0.765)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.62), 3.4, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.795, h * 0.735), Vector2(w * 0.775, h * 0.805),
		Vector2(w * 0.735, h * 0.875)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.84), 4.2, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.865, h * 0.765), Vector2(w * 0.845, h * 0.825),
		Vector2(w * 0.815, h * 0.895)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.76), 3.2, true)
	# Balkonun altina yigilmis iri kopuk kaya parcalari.
	for block in range(4):
		var bx: float = w * (0.755 + float(block) * 0.052)
		var by: float = h * (0.835 + float(block % 2) * 0.035)
		var bw: float = w * (0.022 + float(block % 2) * 0.008)
		var bh: float = h * (0.026 + float(block % 3) * 0.009)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(bx - bw, by), Vector2(bx - bw * 0.42, by - bh),
			Vector2(bx + bw * 0.72, by - bh * 0.68),
			Vector2(bx + bw, by + bh * 0.30), Vector2(bx - bw * 0.35, by + bh * 0.42)
		]), p["shadow"].lightened(0.10))
		draw_line(Vector2(bx - bw * 0.35, by - bh * 0.68), Vector2(bx + bw * 0.52, by - bh * 0.48), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.36), 1.8, true)

	# Zirvenin solundan asagi sarkan genis buzul dili: kaya yuzeyini
	# keserek inen acik buz kutlesi ve koyu yariklari dagin yuksekligini vurgular.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.365, h * 0.205), Vector2(w * 0.425, h * 0.145),
		Vector2(w * 0.465, h * 0.185), Vector2(w * 0.445, h * 0.315),
		Vector2(w * 0.395, h * 0.455), Vector2(w * 0.335, h * 0.575),
		Vector2(w * 0.285, h * 0.615), Vector2(w * 0.315, h * 0.495),
		Vector2(w * 0.345, h * 0.355)
	]), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.42))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.425, h * 0.205), Vector2(w * 0.455, h * 0.235),
		Vector2(w * 0.425, h * 0.365), Vector2(w * 0.375, h * 0.505),
		Vector2(w * 0.325, h * 0.575), Vector2(w * 0.365, h * 0.425),
		Vector2(w * 0.395, h * 0.305)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.28))
	# Buzulun icindeki derin catlaklar tek parca beyaz bir serit olusmasini engeller.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.395, h * 0.285), Vector2(w * 0.412, h * 0.315),
		Vector2(w * 0.385, h * 0.405), Vector2(w * 0.345, h * 0.505),
		Vector2(w * 0.355, h * 0.425), Vector2(w * 0.375, h * 0.345)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.72))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.365, h * 0.225), Vector2(w * 0.345, h * 0.345),
		Vector2(w * 0.315, h * 0.465), Vector2(w * 0.285, h * 0.575)
	]), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.70), 3.0, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.445, h * 0.285), Vector2(w * 0.415, h * 0.395),
		Vector2(w * 0.385, h * 0.485)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.66), 3.4, true)
	# Buzul dilinin altinda kopmus serak bloklari ve dagilmis buz molozu.
	for ice_block in range(3):
		var ix: float = w * (0.285 + float(ice_block) * 0.055)
		var iy: float = h * (0.605 + float(ice_block % 2) * 0.028)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(ix - w * 0.022, iy), Vector2(ix - w * 0.012, iy - h * 0.038),
			Vector2(ix + w * 0.025, iy - h * 0.026), Vector2(ix + w * 0.034, iy + h * 0.012),
			Vector2(ix - w * 0.004, iy + h * 0.027)
		]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.62))
		draw_line(Vector2(ix - w * 0.008, iy - h * 0.025), Vector2(ix + w * 0.018, iy - h * 0.015), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.76), 1.6, true)


	# Sol alt duvarda buyuk moloz yelpazesi: yukaridaki kirik sirtlardan
	# kopup tabana yayilan iri tas kitleleri, dagin olcegini guclendirir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.075, h * 0.815), Vector2(w * 0.165, h * 0.785),
		Vector2(w * 0.255, h * 0.825), Vector2(w * 0.345, h * 0.905),
		Vector2(w * 0.425, h), Vector2(w * 0.105, h),
		Vector2(w * 0.045, h * 0.925)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.50))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.105, h * 0.855), Vector2(w * 0.205, h * 0.815),
		Vector2(w * 0.285, h * 0.875), Vector2(w * 0.355, h * 0.965),
		Vector2(w * 0.295, h), Vector2(w * 0.075, h)
	]), Color(p["rock"].r, p["rock"].g, p["rock"].b, 0.38))
	# Yelpazenin ustunde birbirinden ayrilan iri, keskin kaya bloklari.
	for talus in range(6):
		var tx: float = w * (0.105 + float(talus) * 0.047)
		var ty: float = h * (0.865 + float((talus * 3) % 4) * 0.026)
		var tw: float = w * (0.028 + float(talus % 3) * 0.006)
		var th: float = h * (0.030 + float((talus + 1) % 3) * 0.012)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(tx - tw, ty + th * 0.30),
			Vector2(tx - tw * 0.48, ty - th),
			Vector2(tx + tw * 0.36, ty - th * 0.72),
			Vector2(tx + tw, ty + th * 0.18),
			Vector2(tx + tw * 0.25, ty + th * 0.78)
		]), p["shadow"].lightened(0.13))
		draw_polyline(PackedVector2Array([
			Vector2(tx - tw * 0.48, ty - th * 0.82),
			Vector2(tx + tw * 0.30, ty - th * 0.58),
			Vector2(tx + tw * 0.78, ty + th * 0.12)
		]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.38), 1.8, true)
	# Moloz akintisinin dis kenarinda acik renkli kaya kirigi.
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.085, h * 0.835), Vector2(w * 0.175, h * 0.815),
		Vector2(w * 0.265, h * 0.855), Vector2(w * 0.355, h * 0.945)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.42), 2.8, true)


	# Orta alt duvarda buzulun genisleyen dili ve kirilmis moren yatagi.
	# Acik buz kütlesi koyu kaya yarigindan cikarak tabana dogru yayilir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.405, h * 0.665), Vector2(w * 0.465, h * 0.625),
		Vector2(w * 0.525, h * 0.665), Vector2(w * 0.555, h * 0.765),
		Vector2(w * 0.615, h * 0.885), Vector2(w * 0.655, h),
		Vector2(w * 0.355, h), Vector2(w * 0.385, h * 0.865),
		Vector2(w * 0.425, h * 0.765)
	]), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.30))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.455, h * 0.685), Vector2(w * 0.505, h * 0.705),
		Vector2(w * 0.535, h * 0.815), Vector2(w * 0.585, h * 0.955),
		Vector2(w * 0.535, h), Vector2(w * 0.405, h),
		Vector2(w * 0.435, h * 0.855)
	]), Color("#79a9bd", 0.34) if mountain_style >= 2 else Color("#b9c8d0", 0.22))
	# Buzul boyunca uzanan koyu yariklar, duz beyaz bir serit goruntusunu kirar.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.475, h * 0.705), Vector2(w * 0.493, h * 0.735),
		Vector2(w * 0.465, h * 0.835), Vector2(w * 0.435, h * 0.925),
		Vector2(w * 0.442, h * 0.835)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.76))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.535, h * 0.755), Vector2(w * 0.555, h * 0.835),
		Vector2(w * 0.605, h * 0.955)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.50), 3.0, true)
	# Buzulun ucunda biriken buyuk moren bloklari.
	for moraine in range(5):
		var mx: float = w * (0.385 + float(moraine) * 0.052)
		var my: float = h * (0.925 + float(moraine % 2) * 0.025)
		var mw: float = w * (0.022 + float(moraine % 3) * 0.006)
		var mh: float = h * (0.022 + float((moraine + 1) % 3) * 0.010)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(mx - mw, my + mh * 0.25),
			Vector2(mx - mw * 0.35, my - mh),
			Vector2(mx + mw * 0.72, my - mh * 0.58),
			Vector2(mx + mw, my + mh * 0.38),
			Vector2(mx - mw * 0.18, my + mh * 0.72)
		]), p["shadow"].lightened(0.12))
		draw_line(Vector2(mx - mw * 0.28, my - mh * 0.68), Vector2(mx + mw * 0.58, my - mh * 0.42), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.34), 1.7, true)


	# Orta sag duvarda devasa kopuk kaya cikintisi: genis ust raf,
	# karanlik alt dudak ve asagi sarkan kirik kaya disleri.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.575, h * 0.535), Vector2(w * 0.665, h * 0.505),
		Vector2(w * 0.755, h * 0.545), Vector2(w * 0.825, h * 0.625),
		Vector2(w * 0.785, h * 0.675), Vector2(w * 0.705, h * 0.635),
		Vector2(w * 0.635, h * 0.605)
	]), Color(p["face"].r, p["face"].g, p["face"].b, 0.34))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.595, h * 0.605), Vector2(w * 0.665, h * 0.625),
		Vector2(w * 0.735, h * 0.675), Vector2(w * 0.805, h * 0.655),
		Vector2(w * 0.775, h * 0.725), Vector2(w * 0.705, h * 0.715),
		Vector2(w * 0.635, h * 0.675)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.82))
	# Rafin on yuzundeki keskin kirik ve catlaklar.
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.585, h * 0.545), Vector2(w * 0.665, h * 0.515),
		Vector2(w * 0.755, h * 0.555), Vector2(w * 0.815, h * 0.625)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.58), 3.6, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.685, h * 0.625), Vector2(w * 0.665, h * 0.695),
		Vector2(w * 0.635, h * 0.765)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.92), 3.8, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.755, h * 0.655), Vector2(w * 0.735, h * 0.715),
		Vector2(w * 0.715, h * 0.785)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.82), 3.0, true)
	# Kopma noktasindan asagi dusen buyuk bloklar.
	for hanging_block in range(4):
		var hx: float = w * (0.645 + float(hanging_block) * 0.052)
		var hy: float = h * (0.715 + float(hanging_block % 2) * 0.035)
		var hw: float = w * (0.018 + float(hanging_block % 3) * 0.006)
		var hh: float = h * (0.022 + float((hanging_block + 1) % 3) * 0.009)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(hx - hw, hy - hh * 0.25),
			Vector2(hx - hw * 0.30, hy - hh),
			Vector2(hx + hw * 0.85, hy - hh * 0.55),
			Vector2(hx + hw, hy + hh * 0.55),
			Vector2(hx - hw * 0.42, hy + hh * 0.72)
		]), p["shadow"].lightened(0.10))
		draw_line(Vector2(hx - hw * 0.28, hy - hh * 0.62), Vector2(hx + hw * 0.62, hy - hh * 0.38), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.32), 1.6, true)


	# Sol ust duvarda buyuk catisma izi: karla kapli kirik sirt ve
	# altina dogru acilan koyu, derin bir kaya yarigi.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.115, h * 0.455), Vector2(w * 0.205, h * 0.365),
		Vector2(w * 0.295, h * 0.325), Vector2(w * 0.365, h * 0.255),
		Vector2(w * 0.405, h * 0.285), Vector2(w * 0.335, h * 0.385),
		Vector2(w * 0.255, h * 0.445), Vector2(w * 0.175, h * 0.535)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.62))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.125, h * 0.445), Vector2(w * 0.205, h * 0.365),
		Vector2(w * 0.295, h * 0.325), Vector2(w * 0.365, h * 0.255),
		Vector2(w * 0.345, h * 0.315), Vector2(w * 0.275, h * 0.385),
		Vector2(w * 0.195, h * 0.425), Vector2(w * 0.145, h * 0.485)
	]), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.68))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.205, h * 0.445), Vector2(w * 0.275, h * 0.405),
		Vector2(w * 0.245, h * 0.505), Vector2(w * 0.185, h * 0.555)
	]), Color(p["rock"].r, p["rock"].g, p["rock"].b, 0.78))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.145, h * 0.475), Vector2(w * 0.225, h * 0.405),
		Vector2(w * 0.305, h * 0.365), Vector2(w * 0.365, h * 0.295)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.72), 3.2, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.285, h * 0.405), Vector2(w * 0.265, h * 0.475),
		Vector2(w * 0.225, h * 0.545)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.94), 3.4, true)



	# Merkez govdede one cikan dev kaya payandasi: ana yuzeyden ayrilan
	# genis ucgen omuz, koyu alt kesit ve kisa kar kirigi ile hacim verir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.315, h * 0.365), Vector2(w * 0.405, h * 0.295),
		Vector2(w * 0.505, h * 0.345), Vector2(w * 0.565, h * 0.475),
		Vector2(w * 0.525, h * 0.625), Vector2(w * 0.435, h * 0.715),
		Vector2(w * 0.345, h * 0.665), Vector2(w * 0.285, h * 0.535)
	]), Color(p["face"].r, p["face"].g, p["face"].b, 0.38))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.345, h * 0.665), Vector2(w * 0.435, h * 0.715),
		Vector2(w * 0.525, h * 0.625), Vector2(w * 0.495, h * 0.755),
		Vector2(w * 0.405, h * 0.835), Vector2(w * 0.325, h * 0.785)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.64))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.315, h * 0.365), Vector2(w * 0.405, h * 0.295),
		Vector2(w * 0.505, h * 0.345), Vector2(w * 0.455, h * 0.385),
		Vector2(w * 0.385, h * 0.405)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.32))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.315, h * 0.365), Vector2(w * 0.405, h * 0.295),
		Vector2(w * 0.505, h * 0.345), Vector2(w * 0.565, h * 0.475)
	]), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.62), 3.4, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.385, h * 0.425), Vector2(w * 0.365, h * 0.535),
		Vector2(w * 0.405, h * 0.625), Vector2(w * 0.435, h * 0.715)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.78), 3.2, true)


	# Alt-orta govdeyi ana dag kutlesine baglayan genis kaya omurgasi.
	# Facetler mevcut kaya yuzeyleriyle ust uste binerek parca parca
	# gorunumu azaltir ve zirveden tabana inen agir bir sirt olusturur.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.405, h * 0.285), Vector2(w * 0.505, h * 0.335),
		Vector2(w * 0.565, h * 0.485), Vector2(w * 0.545, h * 0.655),
		Vector2(w * 0.605, h * 0.825), Vector2(w * 0.555, h * 0.985),
		Vector2(w * 0.445, h * 0.955), Vector2(w * 0.395, h * 0.785),
		Vector2(w * 0.425, h * 0.625), Vector2(w * 0.365, h * 0.465)
	]), Color(p["face"].r, p["face"].g, p["face"].b, 0.24))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.505, h * 0.335), Vector2(w * 0.565, h * 0.485),
		Vector2(w * 0.545, h * 0.655), Vector2(w * 0.605, h * 0.825),
		Vector2(w * 0.555, h * 0.985), Vector2(w * 0.515, h * 0.875),
		Vector2(w * 0.525, h * 0.685), Vector2(w * 0.485, h * 0.515)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.30))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.405, h * 0.285), Vector2(w * 0.505, h * 0.335),
		Vector2(w * 0.565, h * 0.485)
	]), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.38), 3.0, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.425, h * 0.625), Vector2(w * 0.395, h * 0.785),
		Vector2(w * 0.445, h * 0.955)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.42), 3.8, true)

	# Sag ust yamacta asili dev serak: buz cikintisi, kar sirtini asarak
	# bosluga tasar ve altinda keskin mavi-gri kirik buz duvarini gosterir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.665, h * 0.235), Vector2(w * 0.735, h * 0.265),
		Vector2(w * 0.805, h * 0.345), Vector2(w * 0.825, h * 0.435),
		Vector2(w * 0.785, h * 0.515), Vector2(w * 0.745, h * 0.455),
		Vector2(w * 0.715, h * 0.375), Vector2(w * 0.675, h * 0.325)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.76))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.665, h * 0.235), Vector2(w * 0.735, h * 0.265),
		Vector2(w * 0.805, h * 0.345), Vector2(w * 0.765, h * 0.355),
		Vector2(w * 0.715, h * 0.315)
	]), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.72))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.715, h * 0.315), Vector2(w * 0.765, h * 0.355),
		Vector2(w * 0.785, h * 0.445), Vector2(w * 0.755, h * 0.495),
		Vector2(w * 0.735, h * 0.425)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.54))
	# Serakin altinda koyu kopma boslugu ve uzun kirik buz disleri.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.705, h * 0.405), Vector2(w * 0.755, h * 0.465),
		Vector2(w * 0.795, h * 0.495), Vector2(w * 0.765, h * 0.535),
		Vector2(w * 0.725, h * 0.485)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.92))
	for shard in range(5):
		var sx: float = w * (0.715 + float(shard) * 0.019)
		var sy: float = h * (0.465 + float(shard % 3) * 0.012)
		var sw: float = w * (0.009 + float(shard % 2) * 0.004)
		var sh: float = h * (0.035 + float((shard * 2) % 3) * 0.014)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(sx - sw, sy), Vector2(sx + sw, sy + h * 0.012),
			Vector2(sx + sw * 0.28, sy + sh), Vector2(sx - sw * 0.58, sy + sh * 0.72)
		]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.72))
		draw_line(Vector2(sx - sw * 0.35, sy + h * 0.008), Vector2(sx, sy + sh * 0.68), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.78), 1.4, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.675, h * 0.255), Vector2(w * 0.735, h * 0.285),
		Vector2(w * 0.785, h * 0.345)
	]), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.82), 3.0, true)


	# Merkezdeki dag yuzunu birlestiren dev dikey kaya duvari.
	# Dusuk alfa, onceki cikintilari silmeden dag kutlesini tek ve agir
	# bir ana yuzey gibi birbirine baglar.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.255, h * 0.405), Vector2(w * 0.365, h * 0.235),
		Vector2(w * 0.485, h * 0.105), Vector2(w * 0.535, h * 0.145),
		Vector2(w * 0.605, h * 0.315), Vector2(w * 0.635, h * 0.535),
		Vector2(w * 0.585, h * 0.755), Vector2(w * 0.515, h * 0.955),
		Vector2(w * 0.405, h), Vector2(w * 0.315, h * 0.825),
		Vector2(w * 0.275, h * 0.625)
	]), Color(p["face"].r, p["face"].g, p["face"].b, 0.13))
	# Tek parca hissini guclendiren genis, kesintili isik sirtlari.
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.365, h * 0.245), Vector2(w * 0.425, h * 0.185),
		Vector2(w * 0.485, h * 0.125), Vector2(w * 0.525, h * 0.205),
		Vector2(w * 0.555, h * 0.345)
	]), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.30), 4.2, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.405, h * 0.465), Vector2(w * 0.385, h * 0.625),
		Vector2(w * 0.345, h * 0.795), Vector2(w * 0.295, h * 0.925)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.48), 5.0, true)


	# Sol orta yamactan tabana inen genis buzul dili.
	# Katmanli buz yuzeyi ve derin yarik, kaya duvarina dogal bir buzul
	# koridoru ekler; mevcut tutamaklar cocuk dugumler olarak ustte kalir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.155, h * 0.405), Vector2(w * 0.235, h * 0.445),
		Vector2(w * 0.315, h * 0.535), Vector2(w * 0.345, h * 0.675),
		Vector2(w * 0.305, h * 0.825), Vector2(w * 0.265, h * 0.955),
		Vector2(w * 0.195, h * 0.925), Vector2(w * 0.225, h * 0.785),
		Vector2(w * 0.205, h * 0.655), Vector2(w * 0.145, h * 0.525)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.22))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.235, h * 0.455), Vector2(w * 0.315, h * 0.535),
		Vector2(w * 0.345, h * 0.675), Vector2(w * 0.305, h * 0.825),
		Vector2(w * 0.265, h * 0.955), Vector2(w * 0.245, h * 0.815),
		Vector2(w * 0.275, h * 0.675), Vector2(w * 0.245, h * 0.565)
	]), Color("#78a9bd", 0.30) if mountain_style < 2 else Color("#9ce8fa", 0.34))
	# Buzulun koyu ana catlagi ve iki yan kolu.
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.215, h * 0.485), Vector2(w * 0.265, h * 0.595),
		Vector2(w * 0.255, h * 0.725), Vector2(w * 0.285, h * 0.835),
		Vector2(w * 0.245, h * 0.925)
	]), Color("#102b3c", 0.78), 4.2, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.285, h * 0.605), Vector2(w * 0.315, h * 0.685),
		Vector2(w * 0.295, h * 0.765)
	]), Color("#d9f5ff", 0.48), 2.0, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.195, h * 0.665), Vector2(w * 0.225, h * 0.735),
		Vector2(w * 0.205, h * 0.815)
	]), Color("#d9f5ff", 0.38), 1.8, true)
	# Kirilmis buz bloklari, buzul dilinin altinda daginik sekilde birikir.
	for ice_block in range(4):
		var bx: float = w * (0.205 + float(ice_block) * 0.038)
		var by: float = h * (0.925 + float(ice_block % 2) * 0.018)
		var bw: float = w * (0.018 + float(ice_block % 2) * 0.006)
		var bh: float = h * (0.018 + float((ice_block + 1) % 3) * 0.008)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(bx - bw, by), Vector2(bx - bw * 0.25, by - bh),
			Vector2(bx + bw, by - bh * 0.30), Vector2(bx + bw * 0.65, by + bh),
			Vector2(bx - bw * 0.55, by + bh * 0.72)
		]), Color("#8fc5d8", 0.58) if mountain_style < 2 else Color("#c8f5ff", 0.68))

	# Zirve tacinin altinda asili kar cikintisi ve dik buz sarkaci.
	# Ust siluete belirgin bir kar basligi, altina da derin bir golge verir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.405, h * 0.135), Vector2(w * 0.455, h * 0.075),
		Vector2(w * 0.515, h * 0.035), Vector2(w * 0.565, h * 0.105),
		Vector2(w * 0.625, h * 0.175), Vector2(w * 0.585, h * 0.165),
		Vector2(w * 0.535, h * 0.115), Vector2(w * 0.495, h * 0.095),
		Vector2(w * 0.455, h * 0.155)
	]), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.82))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.465, h * 0.145), Vector2(w * 0.515, h * 0.105),
		Vector2(w * 0.565, h * 0.155), Vector2(w * 0.595, h * 0.205),
		Vector2(w * 0.545, h * 0.185), Vector2(w * 0.505, h * 0.155)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.54))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.415, h * 0.13), Vector2(w * 0.465, h * 0.085),
		Vector2(w * 0.515, h * 0.055), Vector2(w * 0.565, h * 0.12),
		Vector2(w * 0.615, h * 0.175)
	]), Color(p["snow"].lightened(0.12), 0.92), 3.6, true)
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.535, h * 0.155), Vector2(w * 0.555, h * 0.17),
		Vector2(w * 0.548, h * 0.235), Vector2(w * 0.532, h * 0.205)
	]), Color("#8bc9df", 0.78) if mountain_style >= 2 else Color("#a9bdc8", 0.62))

	# Sag ust duvarda zirveden asagi kivrilarak inen genis kar bacasi.
	# Kar alaninin kenarlari kirik tutulur; ortadaki koyu yarik derin bir
	# buzul oluk hissi verir ve mevcut kaya yuzeylerini yatay seritlere bolmez.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.575, h * 0.205), Vector2(w * 0.625, h * 0.245),
		Vector2(w * 0.675, h * 0.325), Vector2(w * 0.715, h * 0.405),
		Vector2(w * 0.765, h * 0.535), Vector2(w * 0.735, h * 0.565),
		Vector2(w * 0.695, h * 0.485), Vector2(w * 0.655, h * 0.405),
		Vector2(w * 0.615, h * 0.325), Vector2(w * 0.585, h * 0.265)
	]), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.30))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.625, h * 0.275), Vector2(w * 0.655, h * 0.335),
		Vector2(w * 0.685, h * 0.405), Vector2(w * 0.725, h * 0.505),
		Vector2(w * 0.705, h * 0.525), Vector2(w * 0.675, h * 0.455),
		Vector2(w * 0.645, h * 0.375)
	]), Color("#102b3c", 0.62) if mountain_style >= 2 else Color("#101923", 0.58))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.595, h * 0.235), Vector2(w * 0.635, h * 0.295),
		Vector2(w * 0.675, h * 0.385), Vector2(w * 0.715, h * 0.475),
		Vector2(w * 0.745, h * 0.545)
	]), Color(p["snow"].lightened(0.10), 0.58), 3.0, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.645, h * 0.335), Vector2(w * 0.665, h * 0.405),
		Vector2(w * 0.695, h * 0.475)
	]), Color("#d8f3ff", 0.42), 1.8, true)

	# Devasa cikinti yapan kaya burnu: sol-orta duvarda one gelen agir bir
	# kaya kütlesi ve altinda keskin bir dusen golge olusturur.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.115, h * 0.535), Vector2(w * 0.205, h * 0.455),
		Vector2(w * 0.315, h * 0.405), Vector2(w * 0.405, h * 0.445),
		Vector2(w * 0.375, h * 0.535), Vector2(w * 0.295, h * 0.585),
		Vector2(w * 0.205, h * 0.625), Vector2(w * 0.145, h * 0.605)
	]), Color(p["face"].r, p["face"].g, p["face"].b, 0.42))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.145, h * 0.605), Vector2(w * 0.205, h * 0.625),
		Vector2(w * 0.295, h * 0.585), Vector2(w * 0.375, h * 0.535),
		Vector2(w * 0.345, h * 0.655), Vector2(w * 0.265, h * 0.715),
		Vector2(w * 0.175, h * 0.695)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.52))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.135, h * 0.565), Vector2(w * 0.225, h * 0.495),
		Vector2(w * 0.315, h * 0.455), Vector2(w * 0.385, h * 0.465)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.48), 3.4, true)
	# Sag orta duvarda derin, daralan bir yarik: kaya yuzeyini iki buyuk
	# dik duvara ayirir ve tabana dogru kaybolan bir ucurum hissi verir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.705, h * 0.455), Vector2(w * 0.735, h * 0.505),
		Vector2(w * 0.715, h * 0.625), Vector2(w * 0.765, h * 0.755),
		Vector2(w * 0.735, h * 0.925), Vector2(w * 0.695, h),
		Vector2(w * 0.675, h * 0.855), Vector2(w * 0.695, h * 0.715),
		Vector2(w * 0.665, h * 0.585)
	]), Color("#050b12", 0.58))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.695, h * 0.505), Vector2(w * 0.685, h * 0.625),
		Vector2(w * 0.715, h * 0.755), Vector2(w * 0.695, h * 0.895)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.36), 2.5, true)
	# Yarigin yanindaki buyuk kaya plakasi, keskin egimli bir duzlem olarak
	# isik alir; kucuk cizgiler yerine genis bir dag yuzeyi okunur.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.765, h * 0.535), Vector2(w * 0.835, h * 0.625),
		Vector2(w * 0.925, h * 0.805), Vector2(w * 0.965, h * 0.955),
		Vector2(w * 0.865, h * 0.895), Vector2(w * 0.805, h * 0.735)
	]), Color(p["face"].r, p["face"].g, p["face"].b, 0.26))

	# Sag orta duvarda devasa kaya cikintisi ve altinda bosalan ucurum.
	# Bu buyuk kitle, yuzeye yapisik bir cizgi degil, disari tasan agir bir kaya balkonu gibi okunur.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.665, h * 0.585), Vector2(w * 0.755, h * 0.535),
		Vector2(w * 0.865, h * 0.585), Vector2(w * 0.955, h * 0.705),
		Vector2(w * 0.915, h * 0.755), Vector2(w * 0.815, h * 0.705),
		Vector2(w * 0.725, h * 0.675)
	]), Color(p["face"].r, p["face"].g, p["face"].b, 0.48))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.725, h * 0.675), Vector2(w * 0.815, h * 0.705),
		Vector2(w * 0.915, h * 0.755), Vector2(w * 0.955, h * 0.705),
		Vector2(w * 0.925, h * 0.835), Vector2(w * 0.855, h * 0.805),
		Vector2(w * 0.785, h * 0.755), Vector2(w * 0.705, h * 0.735)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.78))
	# Balkonun altindan asagi dusen uzun golge, duvarin derinligini guclendirir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.785, h * 0.755), Vector2(w * 0.855, h * 0.805),
		Vector2(w * 0.925, h * 0.835), Vector2(w * 0.895, h * 0.965),
		Vector2(w * 0.845, h), Vector2(w * 0.805, h * 0.895)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.58))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.675, h * 0.59), Vector2(w * 0.755, h * 0.555),
		Vector2(w * 0.855, h * 0.605), Vector2(w * 0.94, h * 0.705)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.60), 3.8, true)
	# Kopuk kenarda uc kucuk kaya parcasi, cikintinin kirilmis oldugunu gosterir.
	for fragment in range(3):
		var fx: float = w * (0.855 + float(fragment) * 0.028)
		var fy: float = h * (0.79 + float(fragment % 2) * 0.035)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(fx - 5.0, fy), Vector2(fx + 3.0, fy - 7.0),
			Vector2(fx + 8.0, fy + 2.0), Vector2(fx + 1.0, fy + 8.0)
		]), Color(p["rock"].darkened(0.18), 0.92))

	# Zirvenin altinda dev dik kaya bacasi: iki buyuk duvar arasinda
	# asagi dogru daralan bir yarik ve one cikan omuz olusturur.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.405, h * 0.205), Vector2(w * 0.465, h * 0.155),
		Vector2(w * 0.515, h * 0.235), Vector2(w * 0.495, h * 0.405),
		Vector2(w * 0.445, h * 0.575), Vector2(w * 0.385, h * 0.735),
		Vector2(w * 0.325, h * 0.785), Vector2(w * 0.365, h * 0.625),
		Vector2(w * 0.405, h * 0.445)
	]), Color(p["face"].r, p["face"].g, p["face"].b, 0.34))
	# Bacanin sag yuzu isigi keser; sol kenar koyu bir dik yariga doner.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.465, h * 0.155), Vector2(w * 0.515, h * 0.235),
		Vector2(w * 0.495, h * 0.405), Vector2(w * 0.445, h * 0.575),
		Vector2(w * 0.425, h * 0.705), Vector2(w * 0.405, h * 0.565),
		Vector2(w * 0.445, h * 0.395)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.72))
	# Buyuk kaya raflari bacayi keser; dar yatay cizgiler yerine kalin
	# ve kirik kaya cikintilari olarak cizilir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.345, h * 0.485), Vector2(w * 0.405, h * 0.455),
		Vector2(w * 0.475, h * 0.485), Vector2(w * 0.455, h * 0.535),
		Vector2(w * 0.385, h * 0.555), Vector2(w * 0.325, h * 0.535)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.30))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.305, h * 0.705), Vector2(w * 0.375, h * 0.665),
		Vector2(w * 0.435, h * 0.695), Vector2(w * 0.405, h * 0.755),
		Vector2(w * 0.345, h * 0.785), Vector2(w * 0.285, h * 0.765)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.62))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.405, h * 0.225), Vector2(w * 0.425, h * 0.355),
		Vector2(w * 0.395, h * 0.495), Vector2(w * 0.345, h * 0.655),
		Vector2(w * 0.305, h * 0.735)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.46), 3.2, true)
	# Bacanin altinda dagilan molozlar, duvarin buyuklugunu olceklendirir.
	for debris in range(5):
		var dx: float = w * (0.305 + float(debris) * 0.034)
		var dy: float = h * (0.805 + float(debris % 2) * 0.025)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(dx - 6.0, dy + 2.0), Vector2(dx - 1.0, dy - 7.0),
			Vector2(dx + 7.0, dy - 2.0), Vector2(dx + 5.0, dy + 6.0)
		]), Color(p["rock"].darkened(0.22), 0.88))

	# Sol ana duvarda dev dik uçurum plakasi: disari tasan ust dudak,
	# asagi dogru daralan koyu yarik ve genis kaya yuzeyiyle ikinci bir
	# buyuk dag kutlesi olusturur; ince cizgiler yerine hacimli poligonlar.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.075, h * 0.255), Vector2(w * 0.155, h * 0.315),
		Vector2(w * 0.245, h * 0.405), Vector2(w * 0.315, h * 0.525),
		Vector2(w * 0.285, h * 0.635), Vector2(w * 0.215, h * 0.585),
		Vector2(w * 0.145, h * 0.475), Vector2(w * 0.085, h * 0.375)
	]), Color(p["face"].r, p["face"].g, p["face"].b, 0.42))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.155, h * 0.315), Vector2(w * 0.245, h * 0.405),
		Vector2(w * 0.315, h * 0.525), Vector2(w * 0.285, h * 0.635),
		Vector2(w * 0.255, h * 0.765), Vector2(w * 0.225, h * 0.675),
		Vector2(w * 0.235, h * 0.565), Vector2(w * 0.175, h * 0.455)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.74))
	# Ucurumun altinda dagilan genis kaya omzu ve kirilmis cikinti.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.105, h * 0.655), Vector2(w * 0.205, h * 0.625),
		Vector2(w * 0.295, h * 0.685), Vector2(w * 0.345, h * 0.775),
		Vector2(w * 0.275, h * 0.835), Vector2(w * 0.165, h * 0.795),
		Vector2(w * 0.085, h * 0.735)
	]), Color(p["rock"].lightened(0.10).r, p["rock"].lightened(0.10).g, p["rock"].lightened(0.10).b, 0.62))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.165, h * 0.795), Vector2(w * 0.275, h * 0.835),
		Vector2(w * 0.345, h * 0.775), Vector2(w * 0.315, h * 0.905),
		Vector2(w * 0.235, h * 0.965), Vector2(w * 0.135, h * 0.905)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.58))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.085, h * 0.345), Vector2(w * 0.165, h * 0.415),
		Vector2(w * 0.235, h * 0.505), Vector2(w * 0.285, h * 0.595)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.56), 3.8, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.105, h * 0.685), Vector2(w * 0.205, h * 0.675),
		Vector2(w * 0.285, h * 0.725)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.42), 2.8, true)
	# Yarigin icinde kaybolan catlaklar, duvarin derinligini pekistirir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.205, h * 0.455), Vector2(w * 0.225, h * 0.485),
		Vector2(w * 0.195, h * 0.625), Vector2(w * 0.165, h * 0.715),
		Vector2(w * 0.18, h * 0.585)
	]), Color("#050b12", 0.62))

	# Zirvenin sol omzundan asagi tasan dev buz seraci.
	# Buyuk buz kitleleri ve alttaki koyu kopus golgesi, yuksek irtifa
	# buz duvarini kaya yuzeyinden ayirir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.245, h * 0.265), Vector2(w * 0.315, h * 0.205),
		Vector2(w * 0.395, h * 0.165), Vector2(w * 0.455, h * 0.205),
		Vector2(w * 0.425, h * 0.285), Vector2(w * 0.365, h * 0.335),
		Vector2(w * 0.295, h * 0.325)
	]), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.78))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.285, h * 0.325), Vector2(w * 0.365, h * 0.335),
		Vector2(w * 0.425, h * 0.285), Vector2(w * 0.405, h * 0.405),
		Vector2(w * 0.355, h * 0.465), Vector2(w * 0.315, h * 0.425)
	]), Color("#5b879a", 0.78) if mountain_style >= 2 else Color("#526b78", 0.76))
	# Seracin altinda derin kopus boslugu.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.305, h * 0.425), Vector2(w * 0.355, h * 0.465),
		Vector2(w * 0.405, h * 0.405), Vector2(w * 0.435, h * 0.455),
		Vector2(w * 0.385, h * 0.505), Vector2(w * 0.325, h * 0.495)
	]), Color("#071521", 0.88))
	# Sarkit buz bloklari, ayni buyuk kitleye bagli kirik cikintilar.
	for shard in range(5):
		var sx: float = w * (0.315 + float(shard) * 0.021)
		var sy: float = h * (0.405 + float(shard % 2) * 0.025)
		var drop: float = h * (0.035 + float((shard * 3) % 4) * 0.009)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(sx - 5.0, sy), Vector2(sx + 6.0, sy - 2.0),
			Vector2(sx + 2.0, sy + drop), Vector2(sx - 3.0, sy + drop * 0.72)
		]), Color("#a9d8e8", 0.88) if mountain_style >= 2 else Color("#b6cbd2", 0.82))
		draw_line(Vector2(sx - 1.0, sy + 3.0), Vector2(sx, sy + drop * 0.70), Color("#f0fbff", 0.72), 1.4, true)
	# Ust yuzeyde ruzgarla oyulmus iki genis kar katmani.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.265, h * 0.275), Vector2(w * 0.325, h * 0.225),
		Vector2(w * 0.385, h * 0.195), Vector2(w * 0.345, h * 0.255),
		Vector2(w * 0.295, h * 0.295)
	]), Color("#ffffff", 0.42))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.255, h * 0.285), Vector2(w * 0.315, h * 0.235),
		Vector2(w * 0.385, h * 0.195)
	]), Color(p["snow"].lightened(0.18), 0.90), 3.2, true)

	# Sag orta yamacta disari tasan dev kaya balkonu ve altinda gercek bir bosluk.
	# Ust dudak aydinlik, alt yuzey neredeyse siyah tutulur; boylece ince serit
	# yerine dagdan kopmus agir bir kaya cikintisi okunur.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.665, h * 0.555), Vector2(w * 0.735, h * 0.525),
		Vector2(w * 0.815, h * 0.555), Vector2(w * 0.905, h * 0.625),
		Vector2(w * 0.955, h * 0.685), Vector2(w * 0.885, h * 0.705),
		Vector2(w * 0.805, h * 0.665), Vector2(w * 0.735, h * 0.625)
	]), Color(p["face"].r, p["face"].g, p["face"].b, 0.62))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.735, h * 0.625), Vector2(w * 0.805, h * 0.665),
		Vector2(w * 0.885, h * 0.705), Vector2(w * 0.955, h * 0.685),
		Vector2(w * 0.925, h * 0.775), Vector2(w * 0.855, h * 0.805),
		Vector2(w * 0.785, h * 0.755), Vector2(w * 0.715, h * 0.705)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.86))
	# Balkonun altinda keskin karanlik bosluk: ucurum derinligi hissi.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.785, h * 0.755), Vector2(w * 0.855, h * 0.805),
		Vector2(w * 0.925, h * 0.775), Vector2(w * 0.895, h * 0.885),
		Vector2(w * 0.835, h * 0.925), Vector2(w * 0.805, h * 0.855)
	]), Color("#050b12", 0.92))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.675, h * 0.565), Vector2(w * 0.745, h * 0.545),
		Vector2(w * 0.825, h * 0.575), Vector2(w * 0.915, h * 0.645)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.68), 4.2, true)
	# Kopuk balkon kenarindan sarkan ufak taslar, buyuklugu vurgular.
	for chip in range(4):
		var cx: float = w * (0.835 + float(chip) * 0.025)
		var cy: float = h * (0.785 + float(chip % 2) * 0.025)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(cx - 4.0, cy - 2.0), Vector2(cx + 4.0, cy - 5.0),
			Vector2(cx + 6.0, cy + 4.0), Vector2(cx, cy + 8.0)
		]), Color(p["rock"].darkened(0.22), 0.94))

	# Zirvenin saginda bosluga dogru uzanan dev kar cikmasi (cornice).
	# Ustte parlak kar dudagi, altta mavi-gri buz duvari ve derin kopus golgesi.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.515, h * 0.075), Vector2(w * 0.565, h * 0.105),
		Vector2(w * 0.625, h * 0.145), Vector2(w * 0.685, h * 0.205),
		Vector2(w * 0.735, h * 0.275), Vector2(w * 0.695, h * 0.285),
		Vector2(w * 0.635, h * 0.235), Vector2(w * 0.575, h * 0.185),
		Vector2(w * 0.535, h * 0.145)
	]), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.94))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.575, h * 0.185), Vector2(w * 0.635, h * 0.235),
		Vector2(w * 0.695, h * 0.285), Vector2(w * 0.735, h * 0.275),
		Vector2(w * 0.715, h * 0.355), Vector2(w * 0.675, h * 0.395),
		Vector2(w * 0.635, h * 0.325), Vector2(w * 0.595, h * 0.265)
	]), Color("#79a9ba", 0.82) if mountain_style >= 2 else Color("#718895", 0.78))
	# Kar cikmasinin altinda kesintisiz koyu bosluk, cikintiyi havada gosterir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.635, h * 0.325), Vector2(w * 0.675, h * 0.395),
		Vector2(w * 0.715, h * 0.355), Vector2(w * 0.745, h * 0.425),
		Vector2(w * 0.705, h * 0.455), Vector2(w * 0.665, h * 0.425)
	]), Color("#050b12", 0.90))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.525, h * 0.095), Vector2(w * 0.585, h * 0.145),
		Vector2(w * 0.645, h * 0.205), Vector2(w * 0.715, h * 0.265)
	]), Color("#ffffff", 0.88), 3.4, true)
	# Asagi uzanan buz disleri, kar cikmasinin kirilmis kenarini belirginlestirir.
	for tooth in range(4):
		var tx: float = w * (0.655 + float(tooth) * 0.018)
		var ty: float = h * (0.345 + float(tooth % 2) * 0.018)
		var td: float = h * (0.035 + float((tooth * 2) % 3) * 0.012)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(tx - 4.0, ty - 3.0), Vector2(tx + 5.0, ty),
			Vector2(tx + 1.0, ty + td), Vector2(tx - 3.0, ty + td * 0.65)
		]), Color("#a9d8e8", 0.88) if mountain_style >= 2 else Color("#c4d5dc", 0.84))

	# Orta-sol govdede dev dik kaya kulesi: genis bir on yuz, keskin yan duvar
	# ve altinda kopuk karanlik bosluk. Bu kitle ana dag siluetini daha heybetli okutur.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.205, h * 0.465), Vector2(w * 0.285, h * 0.385),
		Vector2(w * 0.365, h * 0.405), Vector2(w * 0.415, h * 0.505),
		Vector2(w * 0.385, h * 0.665), Vector2(w * 0.325, h * 0.805),
		Vector2(w * 0.245, h * 0.855), Vector2(w * 0.185, h * 0.755),
		Vector2(w * 0.165, h * 0.605)
	]), Color(p["face"].r, p["face"].g, p["face"].b, 0.58))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.365, h * 0.405), Vector2(w * 0.415, h * 0.505),
		Vector2(w * 0.385, h * 0.665), Vector2(w * 0.325, h * 0.805),
		Vector2(w * 0.355, h * 0.875), Vector2(w * 0.425, h * 0.735),
		Vector2(w * 0.455, h * 0.555), Vector2(w * 0.415, h * 0.465)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.82))
	# Kule duvarinin alt dudagi ve dikey kopus golgesi.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.185, h * 0.755), Vector2(w * 0.245, h * 0.855),
		Vector2(w * 0.325, h * 0.805), Vector2(w * 0.355, h * 0.875),
		Vector2(w * 0.285, h * 0.945), Vector2(w * 0.205, h * 0.915),
		Vector2(w * 0.145, h * 0.835)
	]), Color("#050b12", 0.90))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.215, h * 0.495), Vector2(w * 0.285, h * 0.435),
		Vector2(w * 0.355, h * 0.455), Vector2(w * 0.395, h * 0.535)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.62), 4.0, true)
	# Yuzeyden kopan buyuk catlak, duvarin yuksekligini kesintisiz asagi tasir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.285, h * 0.505), Vector2(w * 0.305, h * 0.545),
		Vector2(w * 0.275, h * 0.665), Vector2(w * 0.235, h * 0.755),
		Vector2(w * 0.255, h * 0.635)
	]), Color("#07111a", 0.76))

	# Orta-sag govdede buyuk dikey yarilma: kaya duvarini iki agir
	# kitleye ayirir ve aralarinda derin, kesintisiz bir ucurum olusturur.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.555, h * 0.405), Vector2(w * 0.625, h * 0.365),
		Vector2(w * 0.705, h * 0.445), Vector2(w * 0.755, h * 0.585),
		Vector2(w * 0.715, h * 0.735), Vector2(w * 0.665, h * 0.825),
		Vector2(w * 0.605, h * 0.745), Vector2(w * 0.575, h * 0.605)
	]), Color(p["face"].r, p["face"].g, p["face"].b, 0.48))
	# Yarigin ici, ustten alta dogru daralan karanlik bir kaya bacasi.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.625, h * 0.365), Vector2(w * 0.655, h * 0.415),
		Vector2(w * 0.635, h * 0.545), Vector2(w * 0.605, h * 0.685),
		Vector2(w * 0.575, h * 0.785), Vector2(w * 0.585, h * 0.635),
		Vector2(w * 0.605, h * 0.495)
	]), Color("#03080e", 0.94))
	# Yarigin sag dudagi disari tasar; altinda kopuk kaya cikintisi kalir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.655, h * 0.415), Vector2(w * 0.705, h * 0.445),
		Vector2(w * 0.755, h * 0.585), Vector2(w * 0.715, h * 0.735),
		Vector2(w * 0.685, h * 0.665), Vector2(w * 0.705, h * 0.555)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.72))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.565, h * 0.425), Vector2(w * 0.605, h * 0.465),
		Vector2(w * 0.625, h * 0.555), Vector2(w * 0.595, h * 0.685),
		Vector2(w * 0.565, h * 0.755)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.52), 3.2, true)
	# Ucurum tabaninda dagilmis iri taslar, derinlik ve olcek hissi verir.
	for fragment in range(3):
		var fx: float = w * (0.605 + float(fragment) * 0.035)
		var fy: float = h * (0.785 + float(fragment % 2) * 0.035)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(fx - 10.0, fy), Vector2(fx + 2.0, fy - 7.0),
			Vector2(fx + 12.0, fy + 4.0), Vector2(fx + 1.0, fy + 11.0)
		]), Color(p["rock"].darkened(0.30), 0.94))

	# Sol alt balkon artik yatay raf degil: dis kenardan dik inen
	# kocaman bir kaya duvari ve altinda derin, kesintisiz bir ucurum boslugu.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.105, h * 0.665), Vector2(w * 0.175, h * 0.635),
		Vector2(w * 0.255, h * 0.675), Vector2(w * 0.315, h * 0.735),
		Vector2(w * 0.295, h * 0.805), Vector2(w * 0.275, h * 0.885),
		Vector2(w * 0.225, h * 0.865), Vector2(w * 0.195, h * 0.785),
		Vector2(w * 0.125, h * 0.715)
	]), Color(p["face"].r, p["face"].g, p["face"].b, 0.78))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.125, h * 0.715), Vector2(w * 0.195, h * 0.785),
		Vector2(w * 0.225, h * 0.865), Vector2(w * 0.275, h * 0.885),
		Vector2(w * 0.305, h * 0.925), Vector2(w * 0.215, h * 0.945),
		Vector2(w * 0.145, h * 0.845)
	]), Color("#050b12", 0.92))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.115, h * 0.675), Vector2(w * 0.185, h * 0.655),
		Vector2(w * 0.255, h * 0.695), Vector2(w * 0.315, h * 0.735),
		Vector2(w * 0.295, h * 0.805), Vector2(w * 0.275, h * 0.885)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.78), 4.2, true)
	# Balkonun alt yuzundeki kirik kaya dilimleri bosluk etkisini guclendirir.
	for shard in range(4):
		var qx: float = w * (0.175 + float(shard) * 0.027)
		var qy: float = h * (0.795 + float(shard % 2) * 0.022)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(qx - 5.0, qy - 2.0), Vector2(qx + 6.0, qy - 7.0),
			Vector2(qx + 10.0, qy + 5.0), Vector2(qx - 1.0, qy + 8.0)
		]), Color(p["rock"].darkened(0.34), 0.94))

	# Sag alt cikinti da disariya dogru uzanan yatay bir kanat yerine
	# keskin bir dik kaya burnuna ve altinda acilan derin bir duvara donusur.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.695, h * 0.705), Vector2(w * 0.765, h * 0.675),
		Vector2(w * 0.855, h * 0.715), Vector2(w * 0.925, h * 0.775),
		Vector2(w * 0.905, h * 0.845), Vector2(w * 0.865, h * 0.925),
		Vector2(w * 0.805, h * 0.895), Vector2(w * 0.795, h * 0.805),
		Vector2(w * 0.725, h * 0.755)
	]), Color(p["face"].r, p["face"].g, p["face"].b, 0.74))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.725, h * 0.755), Vector2(w * 0.795, h * 0.805),
		Vector2(w * 0.805, h * 0.895), Vector2(w * 0.865, h * 0.925),
		Vector2(w * 0.905, h * 0.945), Vector2(w * 0.815, h * 0.965),
		Vector2(w * 0.755, h * 0.865)
	]), Color("#040a11", 0.94))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.705, h * 0.715), Vector2(w * 0.775, h * 0.695),
		Vector2(w * 0.855, h * 0.735), Vector2(w * 0.925, h * 0.775),
		Vector2(w * 0.905, h * 0.845), Vector2(w * 0.865, h * 0.925)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.72), 4.0, true)
	# Rafin dis kenarinda kucuk buz sarkitlari ve kopuk kaya bloklari.
	for icicle in range(4):
		var ix: float = w * (0.825 + float(icicle) * 0.018)
		var iy: float = h * (0.805 + float(icicle % 2) * 0.012)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(ix - 3.0, iy - 2.0), Vector2(ix + 4.0, iy),
			Vector2(ix + 1.0, iy + h * 0.025), Vector2(ix - 2.0, iy + h * 0.014)
		]), Color("#a9d8e8", 0.86) if mountain_style >= 2 else Color("#c4d5dc", 0.78))

	# Ana duvarda eski bir tırmanış hattı: kaya yüzeyine sabitlenmiş
	# çelik ankrajlar ve gergin emniyet halatı, dağın ölçeğini vurgular.
	var rope_points := PackedVector2Array()
	for anchor in range(7):
		var t: float = float(anchor) / 6.0
		var ax: float = w * lerpf(0.79, 0.61, t) + sin(t * PI * 2.0) * w * 0.012
		var ay: float = h * lerpf(0.18, 0.88, t)
		rope_points.append(Vector2(ax, ay))
		var anchor_dir := Vector2(-0.72, 0.69).normalized()
		draw_line(Vector2(ax, ay) - anchor_dir * 8.0, Vector2(ax, ay) + anchor_dir * 8.0, Color("#111a20", 0.96), 4.0, true)
		draw_circle(Vector2(ax, ay), 4.2, Color("#0b1118", 0.98))
		draw_circle(Vector2(ax - 1.0, ay - 1.0), 1.5, Color("#c5d0d6", 0.88))
	# Halatın koyu gölgesi ve metalik ışığı ayrı çizilerek kablo hissi verilir.
	draw_polyline(rope_points, Color("#070d12", 0.96), 5.2, true)
	draw_polyline(rope_points, Color("#9aa8ae", 0.88), 1.7, true)
	# Bazi ankrajlarda kisa perlon kolonlari ve kilitli karabinalar.
	# Kucuk metal halkalar, emniyet hattinin kaya duvarina baglandigini okunur kilar.
	for clip_index in [1, 3, 5]:
		var cp: Vector2 = rope_points[clip_index]
		var sling_end := cp + Vector2(-7.0, 12.0)
		draw_line(cp + Vector2(-2.0, 2.0), sling_end, Color("#8e3438", 0.96), 3.2, true)
		draw_arc(sling_end + Vector2(0.0, 3.0), 5.0, -PI * 0.82, PI * 0.82, 16, Color("#111a20", 0.98), 3.0, true)
		draw_arc(sling_end + Vector2(0.0, 3.0), 3.2, -PI * 0.82, PI * 0.82, 16, Color("#c5d0d6", 0.96), 1.5, true)
		draw_line(sling_end + Vector2(2.0, 0.0), sling_end + Vector2(5.0, 3.0), Color("#d7e0e4", 0.92), 1.2, true)
	for bolt in range(7):
		var bp: Vector2 = rope_points[bolt]
		draw_circle(bp + Vector2(0.0, 5.0), 2.1, Color("#05090d", 0.82))
	# Halatin yakininda kayaya sabitlenmis kisa metal tirmanis basamaklari.
	# Basamaklar rota hissini guclendirir; bulmaca hucrelerine veya tiklamalara dokunmaz.
	for rung in range(8):
		var rung_t: float = 0.12 + float(rung) * 0.105
		var rung_x: float = w * lerpf(0.79, 0.61, rung_t) + sin(rung_t * PI * 2.0) * w * 0.012
		var rung_y: float = h * lerpf(0.18, 0.88, rung_t)
		var rung_center := Vector2(rung_x + w * 0.022, rung_y + h * 0.006)
		var rung_half: float = w * 0.012
		draw_line(rung_center + Vector2(-rung_half, -h * 0.003), rung_center + Vector2(rung_half, h * 0.003), Color("#080f16", 0.96), 5.0, true)
		draw_line(rung_center + Vector2(-rung_half, -h * 0.004), rung_center + Vector2(rung_half, h * 0.002), Color("#b8c5ca", 0.92), 2.0, true)
		draw_circle(rung_center + Vector2(-rung_half, -h * 0.003), 2.1, Color("#d2dce0", 0.92))
		draw_circle(rung_center + Vector2(rung_half, h * 0.003), 2.1, Color("#d2dce0", 0.92))
	# Halat uzerindeki kucuk surtunme dugumleri ve koruyucu kiliflar,
	# emniyet hattina gercek dagcilik ekipmani ayrintisi kazandirir.
	for rope_detail in [0, 2, 4, 6]:
		var rp: Vector2 = rope_points[rope_detail]
		draw_line(rp + Vector2(-4.0, -3.0), rp + Vector2(4.0, 3.0), Color("#b58b58", 0.96), 2.2, true)
		draw_line(rp + Vector2(-3.0, 3.0), rp + Vector2(3.0, -3.0), Color("#d6b27a", 0.82), 1.3, true)

	# Dogal tirmanis tutamaklari: halatin iki yaninda kaya cikintilari
	# ve ayak basamaklari belirir; oyuncunun gozune yukari giden bir hat sunar.
	for hold in range(12):
		var t: float = (float(hold) + 0.35) / 12.0
		var route_x: float = w * lerpf(0.79, 0.61, t) + sin(t * PI * 2.0) * w * 0.012
		var route_y: float = h * lerpf(0.18, 0.88, t)
		var side: float = -1.0 if hold % 2 == 0 else 1.0
		var hold_center := Vector2(route_x + side * w * 0.018, route_y - h * 0.012)
		var hold_w: float = 5.0 + float(hold % 3) * 1.2
		var hold_h: float = 3.2 + float(hold % 2) * 1.0
		_draw_safe_polygon(PackedVector2Array([
			hold_center + Vector2(-hold_w, hold_h * 0.35),
			hold_center + Vector2(-hold_w * 0.45, -hold_h),
			hold_center + Vector2(hold_w * 0.65, -hold_h * 0.72),
			hold_center + Vector2(hold_w, hold_h * 0.45),
			hold_center + Vector2(hold_w * 0.15, hold_h)
		]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.96))
		draw_line(hold_center + Vector2(-hold_w * 0.45, -hold_h * 0.55), hold_center + Vector2(hold_w * 0.45, -hold_h * 0.42), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.82), 1.5, true)

	# Sag ust duvarda buyuk buz dili: kaya yuzeyinden kopup asagi inen
	# genis buzul parcasi, ince seritler yerine hacimli ve kirik bir kitle olarak cizilir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.665, h * 0.245), Vector2(w * 0.715, h * 0.285),
		Vector2(w * 0.765, h * 0.395), Vector2(w * 0.805, h * 0.525),
		Vector2(w * 0.785, h * 0.625), Vector2(w * 0.745, h * 0.565),
		Vector2(w * 0.725, h * 0.475), Vector2(w * 0.685, h * 0.385)
	]), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.30))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.705, h * 0.295), Vector2(w * 0.745, h * 0.345),
		Vector2(w * 0.775, h * 0.455), Vector2(w * 0.765, h * 0.555),
		Vector2(w * 0.735, h * 0.505), Vector2(w * 0.725, h * 0.415)
	]), Color("#b9e3f0", 0.48) if mountain_style >= 2 else Color("#d8e0e5", 0.26))
	# Buzulun altinda kalan karanlik bosluk, duvarin disari tasan cikintisini belirginlestirir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.755, h * 0.535), Vector2(w * 0.805, h * 0.525),
		Vector2(w * 0.845, h * 0.605), Vector2(w * 0.815, h * 0.635),
		Vector2(w * 0.775, h * 0.595)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.72))
	# Buz yuzeyindeki dogal catlaklar, zirveden asagi dogru kesintili ilerler.
	for crack in range(4):
		var cx: float = w * (0.704 + float(crack) * 0.018)
		var cy: float = h * (0.34 + float(crack % 2) * 0.055)
		draw_polyline(PackedVector2Array([
			Vector2(cx, cy), Vector2(cx + w * 0.012, cy + h * 0.055),
			Vector2(cx + w * 0.006, cy + h * 0.105)
		]), Color("#f1fbff", 0.48 if mountain_style >= 2 else 0.22), 1.5, true)

	# Merkezdeki ana bacaya inen genis cig kulvari: karin tek parca bir
	# yama gibi degil, kayalar arasinda asagi akan dik bir buz-kar vadisi gibi okunmasi.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.425, h * 0.265), Vector2(w * 0.475, h * 0.305),
		Vector2(w * 0.525, h * 0.425), Vector2(w * 0.555, h * 0.575),
		Vector2(w * 0.535, h * 0.735), Vector2(w * 0.505, h * 0.665),
		Vector2(w * 0.485, h * 0.535), Vector2(w * 0.455, h * 0.415)
	]), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.38))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.455, h * 0.315), Vector2(w * 0.485, h * 0.365),
		Vector2(w * 0.515, h * 0.485), Vector2(w * 0.525, h * 0.615),
		Vector2(w * 0.505, h * 0.685), Vector2(w * 0.485, h * 0.575),
		Vector2(w * 0.475, h * 0.455)
	]), Color("#b9d8e5", 0.46) if mountain_style >= 2 else Color("#d5e0e5", 0.30))
	# Kulvarin iki yanindaki koyu kaya dudaklari derinlik ve dik egim hissi verir.
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.425, h * 0.285), Vector2(w * 0.455, h * 0.415),
		Vector2(w * 0.485, h * 0.535), Vector2(w * 0.505, h * 0.665)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.66), 4.2, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.475, h * 0.305), Vector2(w * 0.505, h * 0.425),
		Vector2(w * 0.535, h * 0.575), Vector2(w * 0.515, h * 0.715)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.58), 3.0, true)
	# Kulvar boyunca kopmus buz plakasi ve kucuk kaya cikintilari.
	for slab in range(3):
		var sx: float = w * (0.475 + float(slab) * 0.018)
		var sy: float = h * (0.455 + float(slab) * 0.095)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(sx - 8.0, sy - 3.0), Vector2(sx + 5.0, sy - 8.0),
			Vector2(sx + 13.0, sy + 3.0), Vector2(sx + 1.0, sy + 9.0)
		]), Color("#8eafbd", 0.82) if mountain_style >= 2 else Color("#9baab2", 0.72))

	# Sol ana yamacta disari tasan, yukaridan asagiya kirilan ikinci
	# dik sirt: ana zirvenin tabanini genisletir ve derin vadi hissi verir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.245, h * 0.365), Vector2(w * 0.295, h * 0.405),
		Vector2(w * 0.325, h * 0.535), Vector2(w * 0.295, h * 0.675),
		Vector2(w * 0.335, h * 0.825), Vector2(w * 0.305, h * 0.955),
		Vector2(w * 0.245, h * 0.925), Vector2(w * 0.265, h * 0.765),
		Vector2(w * 0.225, h * 0.615), Vector2(w * 0.255, h * 0.485)
	]), Color(p["rock"].r, p["rock"].g, p["rock"].b, 0.54))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.295, h * 0.415), Vector2(w * 0.315, h * 0.545),
		Vector2(w * 0.285, h * 0.675), Vector2(w * 0.325, h * 0.825),
		Vector2(w * 0.295, h * 0.925), Vector2(w * 0.275, h * 0.765),
		Vector2(w * 0.245, h * 0.615), Vector2(w * 0.275, h * 0.485)
	]), Color("#0a1119", 0.58))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.245, h * 0.375), Vector2(w * 0.275, h * 0.535),
		Vector2(w * 0.245, h * 0.675), Vector2(w * 0.285, h * 0.825),
		Vector2(w * 0.255, h * 0.945)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.58), 3.8, true)

	# Sag ana duvarda zirveden tabana inen dev dikey kaya bacasi.
	# Daralan golge yarigi ve iki keskin sirt, yatay raflar yerine
	# yukseklik hissi veren tek parca bir dag duvari olusturur.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.665, h * 0.245), Vector2(w * 0.715, h * 0.285),
		Vector2(w * 0.755, h * 0.405), Vector2(w * 0.735, h * 0.555),
		Vector2(w * 0.785, h * 0.735), Vector2(w * 0.755, h * 0.915),
		Vector2(w * 0.695, h * 0.965), Vector2(w * 0.715, h * 0.765),
		Vector2(w * 0.675, h * 0.595), Vector2(w * 0.695, h * 0.435)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.38))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.715, h * 0.295), Vector2(w * 0.735, h * 0.415),
		Vector2(w * 0.715, h * 0.565), Vector2(w * 0.755, h * 0.735),
		Vector2(w * 0.725, h * 0.895), Vector2(w * 0.705, h * 0.765),
		Vector2(w * 0.685, h * 0.595), Vector2(w * 0.705, h * 0.435)
	]), Color("#080f17", 0.62))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.665, h * 0.255), Vector2(w * 0.695, h * 0.405),
		Vector2(w * 0.675, h * 0.565), Vector2(w * 0.715, h * 0.745),
		Vector2(w * 0.685, h * 0.925)
	]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.62), 4.0, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.755, h * 0.405), Vector2(w * 0.735, h * 0.555),
		Vector2(w * 0.785, h * 0.735), Vector2(w * 0.755, h * 0.915)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.72), 3.2, true)


	# Zirve altindaki iki genis buzul dili: kar tacini ana yamaclara
	# baglayarak dagin yuksekligini ve soguk alp karakterini guclendirir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.405, h * 0.17), Vector2(w * 0.435, h * 0.205),
		Vector2(w * 0.405, h * 0.315), Vector2(w * 0.365, h * 0.425),
		Vector2(w * 0.335, h * 0.49), Vector2(w * 0.355, h * 0.365),
		Vector2(w * 0.385, h * 0.255)
	]), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.30))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.405, h * 0.205), Vector2(w * 0.385, h * 0.315),
		Vector2(w * 0.355, h * 0.425), Vector2(w * 0.335, h * 0.49)
	]), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.62), 3.2, true)
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.565, h * 0.16), Vector2(w * 0.605, h * 0.225),
		Vector2(w * 0.645, h * 0.345), Vector2(w * 0.675, h * 0.435),
		Vector2(w * 0.635, h * 0.385), Vector2(w * 0.595, h * 0.285)
	]), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.24))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.575, h * 0.19), Vector2(w * 0.615, h * 0.29),
		Vector2(w * 0.655, h * 0.405)
	]), Color(p["snow"].r, p["snow"].g, p["snow"].b, 0.48), 2.6, true)


	# Buyuk kaya duvarlarinda kesintili dikey catlaklar ve kenar isiklari.
	# Ince detaylar ana silueti bozmaz; kaya yuzeyine olcek ve derinlik katar.
	for fissure in range(4):
		var fx: float = w * (0.285 + float(fissure) * 0.115)
		var fy: float = h * (0.47 + float(fissure % 2) * 0.075)
		var drift: float = w * (0.012 if fissure % 2 == 0 else -0.010)
		draw_polyline(PackedVector2Array([
			Vector2(fx, fy), Vector2(fx + drift, fy + h * 0.075),
			Vector2(fx + drift * 0.45, fy + h * 0.145)
		]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.82), 3.0, true)
		draw_polyline(PackedVector2Array([
			Vector2(fx - 3.0, fy + 2.0),
			Vector2(fx + drift - 3.0, fy + h * 0.075)
		]), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.48), 1.4, true)
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.345, h * 0.535), Vector2(w * 0.365, h * 0.575),
		Vector2(w * 0.352, h * 0.625), Vector2(w * 0.332, h * 0.605)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.68))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.615, h * 0.585), Vector2(w * 0.642, h * 0.625),
		Vector2(w * 0.628, h * 0.685), Vector2(w * 0.603, h * 0.655)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.72))

	# Dis kenarlardaki kaya cikmalari, ana duvarin onune dogru tasan
	# raflar gibi cizilir. Altlarindaki koyu oyuklar ucurum derinligini guclendirir.
	_draw_overhanging_cliff_shelves(w, h, p)
	# Y85: recognizable alpine landmarks frame the climbing wall, away from its central route.
	_draw_waterfall_landmark(w, h, p)
	_draw_basecamp_landmark(w, h, p)
	_draw_supply_cache_and_route_flag(w, h, p)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if snow_active:
		_draw_snowfall(w, h)
	_draw_wind_particles(w, h)
	# Ucurum kenarlarinda yavasca kayan ince sis seritleri derinlik katar;
	# merkezdeki oynanabilir tutamaklari kapatmaz.
	for mist in range(4):
		var mist_y: float = h * (0.69 + float(mist) * 0.065)
		var mist_phase: float = fposmod(ambience_time * (8.0 + float(mist) * 2.0) + float(mist) * w * 0.31, w + 150.0)
		var mist_x: float = mist_phase - 75.0
		var mist_width: float = w * (0.13 + float(mist % 2) * 0.045)
		var mist_alpha: float = 0.045 + 0.018 * sin(ambience_time * 0.8 + float(mist))
		var mist_color := Color(p["fog"].r, p["fog"].g, p["fog"].b, mist_alpha)
		draw_line(Vector2(mist_x, mist_y), Vector2(mist_x + mist_width, mist_y - 2.0), mist_color, 5.0 + float(mist % 2) * 2.0, true)
		draw_line(Vector2(mist_x + mist_width * 0.18, mist_y + 5.0), Vector2(mist_x + mist_width * 0.78, mist_y + 3.0), Color(mist_color.r, mist_color.g, mist_color.b, mist_alpha * 0.65), 2.0, true)

	# Yuksek buz daglarinda zirvenin arkasinda hafif kutup isigi dalgalari.
	# Efekt yalniz ileri dag stillerinde gorunur; oynanabilir alanin ustune binmez.
	if mountain_style >= 2:
		for aurora in range(3):
			var aurora_phase: float = ambience_time * (0.22 + float(aurora) * 0.035) + float(aurora) * 1.7
			var aurora_points := PackedVector2Array()
			for segment in range(13):
				var t: float = float(segment) / 12.0
				var ax: float = w * (0.22 + t * 0.56)
				var ay: float = h * (0.105 + float(aurora) * 0.035) + sin(t * PI * 2.0 + aurora_phase) * h * 0.018
				aurora_points.append(Vector2(ax, ay))
			var aurora_alpha: float = 0.075 + 0.025 * sin(aurora_phase)
			var aurora_color: Color = Color("#8ce8dc", aurora_alpha) if mountain_style == 2 else Color("#83cfff", aurora_alpha + 0.025)
			draw_polyline(aurora_points, aurora_color, 7.0 + float(aurora) * 1.5, true)
			draw_polyline(aurora_points, Color(aurora_color.r, aurora_color.g, aurora_color.b, aurora_alpha * 0.55), 2.0, true)

	# Zirvede uzak mesafeden secilen, nabiz gibi parlayan kucuk rota feneri.
	var beacon_center := Vector2(w * 0.515, h * 0.035)
	var beacon_pulse: float = 0.5 + 0.5 * sin(ambience_time * 2.2)
	var beacon_color: Color = Color("#a8e6f8") if mountain_style >= 2 else Color("#ffd39a")
	draw_circle(beacon_center, 5.0 + beacon_pulse * 3.0, Color(beacon_color.r, beacon_color.g, beacon_color.b, 0.07 + beacon_pulse * 0.06))
	draw_circle(beacon_center, 2.0 + beacon_pulse, Color(beacon_color.r, beacon_color.g, beacon_color.b, 0.58 + beacon_pulse * 0.24))
	draw_line(beacon_center + Vector2(-8.0, 0.0), beacon_center + Vector2(8.0, 0.0), Color(beacon_color.r, beacon_color.g, beacon_color.b, 0.18 + beacon_pulse * 0.16), 1.0, true)
	draw_line(beacon_center + Vector2(0.0, -7.0), beacon_center + Vector2(0.0, 7.0), Color(beacon_color.r, beacon_color.g, beacon_color.b, 0.18 + beacon_pulse * 0.16), 1.0, true)
	# Zirve fenerinin cevresinde ince, nefes alan isik huzmeleri.
	for ray in range(8):
		var ray_angle: float = TAU * float(ray) / 8.0 + ambience_time * 0.12
		var ray_inner: Vector2 = beacon_center + Vector2(cos(ray_angle), sin(ray_angle)) * (5.0 + beacon_pulse * 1.5)
		var ray_outer: Vector2 = beacon_center + Vector2(cos(ray_angle), sin(ray_angle)) * (12.0 + beacon_pulse * 4.0)
		draw_line(ray_inner, ray_outer, Color(beacon_color.r, beacon_color.g, beacon_color.b, 0.12 + beacon_pulse * 0.12), 1.0, true)
	# Zirveden asagi cok hafif bir yansima, kar tacini sicak bir pariltiyla ayirir.
	draw_line(Vector2(beacon_center.x, beacon_center.y + 5.0), Vector2(beacon_center.x - w * 0.018, h * 0.115), Color(beacon_color.r, beacon_color.g, beacon_color.b, 0.10 + beacon_pulse * 0.08), 1.2, true)

	# Fine windblown snow drifts around the summit beacon, confined to the upper peak.
	for flake in range(16):
		var flake_seed: float = float(flake)
		var flake_phase: float = fposmod(ambience_time * (0.10 + float(flake % 4) * 0.025) + flake_seed * 0.173, 1.0)
		var flake_x: float = w * (0.435 + float((flake * 17) % 13) * 0.010) + sin(ambience_time * 0.22 + flake_seed) * w * 0.008
		var flake_y: float = h * (0.018 + flake_phase * 0.105)
		var flake_alpha: float = 0.24 + 0.30 * (0.5 + 0.5 * sin(ambience_time * 1.4 + flake_seed))
		draw_circle(Vector2(flake_x, flake_y), 0.7 + float(flake % 3) * 0.28, Color("#f3fbff", flake_alpha))
		draw_line(Vector2(flake_x - 1.0, flake_y), Vector2(flake_x + 1.0, flake_y - 0.6), Color("#e4f6ff", flake_alpha * 0.55), 0.65, true)

	_draw_foreground_depth_frame(w, h, p)

	# Low foreground silhouettes frame the foot of the mountain.
	for i in range(9):
		var tx: float = w * (0.035 + float(i) * 0.115)
		var ty: float = h * (0.92 + float(i % 3) * 0.018)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(tx, ty), Vector2(tx - 7, ty + 18), Vector2(tx + 7, ty + 18)
		]), Color("#14251f", 0.88))
		_draw_safe_polygon(PackedVector2Array([
			Vector2(tx, ty + 8), Vector2(tx - 9, ty + 23), Vector2(tx + 9,
 ty + 23)
		]), Color("#1b3028", 0.92))

func _draw_foreground_depth_frame(w: float, h: float, p: Dictionary) -> void:
	# Y90: near-camera rock shoulders frame the playable cliff and create
	# a stronger foreground/midground separation without covering the route.
	var left_shadow := Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.94)
	var left_face := Color(p["rock"].r, p["rock"].g, p["rock"].b, 0.96)
	var lit_edge := Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.44)
	var left_shoulder := PackedVector2Array([
		Vector2(0.0, h * 0.59), Vector2(w * 0.045, h * 0.55),
		Vector2(w * 0.092, h * 0.64), Vector2(w * 0.112, h * 0.79),
		Vector2(w * 0.082, h), Vector2(0.0, h)
	])
	_draw_safe_polygon(left_shoulder, left_shadow)
	_draw_safe_polygon(PackedVector2Array([
		Vector2(0.0, h * 0.70), Vector2(w * 0.045, h * 0.64),
		Vector2(w * 0.074, h * 0.75), Vector2(w * 0.052, h * 0.91),
		Vector2(0.0, h * 0.96)
	]), left_face)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.045, h * 0.55), Vector2(w * 0.092, h * 0.64),
		Vector2(w * 0.112, h * 0.79)
	]), lit_edge, 2.0, true)

	var right_shoulder := PackedVector2Array([
		Vector2(w, h * 0.56), Vector2(w * 0.955, h * 0.60),
		Vector2(w * 0.918, h * 0.72), Vector2(w * 0.902, h * 0.86),
		Vector2(w * 0.938, h), Vector2(w, h)
	])
	_draw_safe_polygon(right_shoulder, left_shadow)
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w, h * 0.72), Vector2(w * 0.955, h * 0.69),
		Vector2(w * 0.928, h * 0.81), Vector2(w * 0.952, h * 0.94),
		Vector2(w, h * 0.97)
	]), left_face.darkened(0.12))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.955, h * 0.60), Vector2(w * 0.918, h * 0.72),
		Vector2(w * 0.902, h * 0.86)
	]), lit_edge, 1.8, true)

	# Short fractured seams catch light on the near faces; deterministic
	# placement keeps the scene stable and costs no extra animation work.
	for crack in range(4):
		var y: float = h * (0.68 + float(crack) * 0.065)
		var lx: float = w * (0.025 + float(crack % 2) * 0.018)
		var rx: float = w * (0.975 - float(crack % 2) * 0.018)
		draw_polyline(PackedVector2Array([
			Vector2(lx, y), Vector2(lx + w * 0.012, y + h * 0.022),
			Vector2(lx + w * 0.006, y + h * 0.045)
		]), Color(left_shadow.r, left_shadow.g, left_shadow.b, 0.78), 1.8, true)
		draw_polyline(PackedVector2Array([
			Vector2(rx, y + h * 0.012), Vector2(rx - w * 0.010, y + h * 0.032),
			Vector2(rx - w * 0.004, y + h * 0.052)
		]), Color(left_shadow.r, left_shadow.g, left_shadow.b, 0.78), 1.8, true)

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
	# Yilanin sirtinda yavasca ilerleyen isik, pullarin canli ve parlak okunmasini saglar.
	var scale_glint_index: int = clampi(int(fposmod(ambience_time * 5.5, 43.0)) + 2, 2, 45)
	var scale_glint: Vector2 = body[scale_glint_index]
	var glint_pulse: float = 0.45 + 0.35 * sin(ambience_time * 3.0)
	draw_line(scale_glint + Vector2(-4.0, -2.0), scale_glint + Vector2(4.0, 2.0), Color("#d8efb0", glint_pulse), 2.0, true)
	draw_circle(scale_glint + Vector2(1.0, 0.0), 1.4, Color("#f0f8d2", glint_pulse * 0.8))
	# The head turns toward the climbing wall; jaw, nostril and slit pupil remain visible.
	var head: Vector2 = body[body.size() - 1]
	head.x -= 8.0
	head.x += sin(ambience_time * 1.8) * 3.0
	head.y += sin(ambience_time * 2.1) * 3.0
	draw_circle(head + Vector2(4.0, 3.0), 20.0, Color("#05090d", 0.98))
	draw_ellipse(head + Vector2(2.0, 0.0), Vector2(18.0, 13.0), skin.darkened(0.10))
	_draw_safe_polygon(PackedVector2Array([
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
	for i in range(24):
		var angle: float = TAU * float(i) / 24.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	_draw_safe_polygon(points, color)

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
		# Kaya yere yaklastiginda kisa bir toz halkasi ve etrafa sicrayan ufak parcalar.
		if phase > 0.78:
			var impact_phase: float = (phase - 0.78) / 0.22
			var ring_radius: float = 5.0 + impact_phase * 15.0
			var ring_alpha: float = (1.0 - impact_phase) * 0.34
			draw_arc(Vector2(x, h * 0.94), ring_radius, PI * 1.08, PI * 1.92, 18, Color("#c8b5a3", ring_alpha), 1.4, true)
			for spray in range(4):
				var spray_side: float = -1.0 if spray % 2 == 0 else 1.0
				var spray_offset: float = float(spray / 2) * 7.0 + impact_phase * 8.0
				var spray_pos := Vector2(x + spray_side * spray_offset, h * 0.94 - impact_phase * (5.0 + float(spray % 2) * 4.0))
				draw_circle(spray_pos, 1.0 + (1.0 - impact_phase) * 0.7, Color("#c9b4a1", ring_alpha * 1.25))


func _draw_snowfall(w: float, h: float) -> void:
	for i in range(32):
		var speed: float = 8.0 + float(i % 5) * 3.0
		var drift: float = sin(ambience_time * 0.7 + float(i) * 0.9) * 10.0
		var x: float = fposmod(float(i) * 71.0 + ambience_time * speed + drift, w)
		var y: float = fposmod(float(i) * 43.0 + ambience_time * (speed * 1.35), h)
		var length: float = 2.0 + float(i % 3) * 1.4
		draw_line(Vector2(x, y), Vector2(x - 1.8, y + length), Color("#e5f4fb", 0.42 + float(i % 3) * 0.08), 1.0, true)


func _draw_wind_particles(w: float, h: float) -> void:
	# Y68: each mountain gets its own moving weather language and particles.
	var wind_strength: float = [18.0, 27.0, 38.0, 52.0][mountain_style]
	var gust: float = 0.72 + 0.28 * sin(ambience_time * 0.9)
	for i in range(22):
		var speed: float = wind_strength * (0.65 + float(i % 5) * 0.16) * gust
		var travel: float = fposmod(float(i) * 53.0 + ambience_time * speed, w + 36.0)
		var x: float = travel - 18.0
		var y: float = fposmod(float(i) * 37.0 + ambience_time * (7.0 + float(i % 4) * 2.0), h)
		var streak: float = 3.0 + float(i % 4) * (1.4 if mountain_style < 2 else 2.2)
		var drift: float = -streak * (0.45 + gust * 0.55)
		match mountain_style:
			0:
				# Kayalık Dağ: warm pollen and tiny wind-tossed leaves.
				var leaf_angle: float = sin(ambience_time * 1.3 + float(i)) * 0.55
				var leaf := Vector2(x, y)
				draw_line(leaf + Vector2(-2.2, 0.0).rotated(leaf_angle), leaf + Vector2(2.2, 0.0).rotated(leaf_angle), Color("#829b58", 0.62), 1.0, true)
				draw_circle(leaf + Vector2(0.8, -0.7), 0.75, Color("#e3c58b", 0.42))
			1:
				# Uçurum Dağı: angular slate grit and fast dusty streaks.
				var grit := PackedVector2Array([
					Vector2(x - 1.8, y - 0.8), Vector2(x + 1.4, y - 1.2),
					Vector2(x + 2.2, y + 0.5), Vector2(x - 0.8, y + 1.4)
				])
				_draw_safe_polygon(grit, Color("#c1b2a2", 0.42))
				draw_line(Vector2(x - 4.0, y - 1.0), Vector2(x + drift * 1.5, y + 1.0), Color("#d0bda8", 0.24), 1.0, true)
			2:
				# Karlı Dağ: soft snow streaks and occasional six-point flakes.
				draw_line(Vector2(x, y), Vector2(x + drift, y + streak), Color("#e8f7ff", 0.52), 1.15, true)
				if i % 4 == 0:
					draw_line(Vector2(x - 2.0, y), Vector2(x + 2.0, y), Color("#ffffff", 0.68), 0.8, true)
					draw_line(Vector2(x, y - 2.0), Vector2(x, y + 2.0), Color("#ffffff", 0.68), 0.8, true)
			_:
				# Buz Dağı: sharp blue ice splinters with a bright moving glint.
				var shard := PackedVector2Array([
					Vector2(x, y - 3.0), Vector2(x + 1.6, y),
					Vector2(x, y + 3.0), Vector2(x - 1.6, y)
				])
				_draw_safe_polygon(shard, Color("#8edcf2", 0.52))
				draw_line(Vector2(x, y - 2.0), Vector2(x, y + 2.0), Color("#e4fbff", 0.78), 0.8, true)
				draw_line(Vector2(x - 4.0, y + 1.0), Vector2(x + drift, y + 2.0), Color("#9bdcf0", 0.26), 1.0, true)

	# A moving summit plume changes material with the mountain climate.
	var plume_phase: float = fposmod(ambience_time * (0.34 + gust * 0.12), 1.0)
	var plume_origin := Vector2(w * 0.515, h * 0.052)
	var plume_alpha: float = 0.16 + 0.12 * sin(ambience_time * 1.7)
	for particle in range(9):
		var progress: float = fposmod(plume_phase + float(particle) / 9.0, 1.0)
		var plume_x: float = plume_origin.x + progress * w * 0.115
		var plume_y: float = plume_origin.y - progress * h * 0.045 + sin(progress * PI * 2.0 + float(particle)) * h * 0.009
		var plume_size: float = 1.0 + float(particle % 3) * 0.55
		var plume_color: Color
		match mountain_style:
			0:
				plume_color = Color("#d8c28b", plume_alpha * (1.0 - progress * 0.45))
			1:
				plume_color = Color("#b9a897", plume_alpha * 0.82 * (1.0 - progress * 0.45))
			2:
				plume_color = Color("#e8f7ff", plume_alpha * (1.0 - progress * 0.45))
			_:
				plume_color = Color("#a8e6f8", plume_alpha * 1.15 * (1.0 - progress * 0.45))
		draw_circle(Vector2(plume_x, plume_y), plume_size, plume_color)


func _draw_cave_crystal_glow(w: float, h: float) -> void:
	# Magaranin derininde nabiz gibi parlayan buz kristalleri; giris siluetini kapatmaz.
	var mouth := Vector2(w * 0.105, h * 0.705)
	var pulse: float = 0.5 + 0.5 * sin(ambience_time * 1.35)
	var crystal_color: Color = Color("#83d9ed") if mountain_style >= 2 else Color("#9bc8d1")
	for crystal in range(3):
		var side: float = float(crystal - 1)
		var crystal_pos := mouth + Vector2(side * 10.0, 7.0 + float(crystal % 2) * 5.0)
		var glow_alpha: float = 0.07 + pulse * 0.08
		draw_circle(crystal_pos, (4.0 + pulse * 1.8) * (1.0 if mountain_style < 2 else 1.15), Color(crystal_color.r, crystal_color.g, crystal_color.b, glow_alpha))
		_draw_safe_polygon(PackedVector2Array([
			crystal_pos + Vector2(-2.0, 2.0), crystal_pos + Vector2(0.0, -5.0 - pulse * 1.2),
			crystal_pos + Vector2(2.0, 2.0), crystal_pos + Vector2(0.0, 4.0)
		]), Color(crystal_color.r, crystal_color.g, crystal_color.b, 0.42 + pulse * 0.18))
		draw_line(crystal_pos + Vector2(0.0, -3.0), crystal_pos + Vector2(0.0, 1.0), Color("#e7fbff", 0.5 + pulse * 0.25), 0.8, true)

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
			_draw_safe_polygon(PackedVector2Array([
				Vector2(ix - half_width, base_y),
				Vector2(ix + half_width, base_y),
				Vector2(ix, base_y + drop)
			]), Color("#75c5df", 0.88))
			draw_line(Vector2(ix - half_width * 0.35, base_y + 2.0), Vector2(ix, base_y + drop * 0.78), Color("#e5faff", 0.72), 0.9, true)
	else:
		draw_line(mouth + Vector2(-outer.x * 0.68, -outer.y * 0.72), mouth + Vector2(-outer.x * 0.22, -outer.y * 0.84), Color("#71805a", 0.82), 2.2, true)



func _draw_grand_cliff_buttresses(w: float, h: float, palette: Dictionary) -> void:
	# Y69: broad, continuous rock buttresses give the mountain a massive,
	# readable cliff structure instead of a collection of small decorative marks.
	var shadow: Color = palette["shadow"]
	var face: Color = palette["face"]
	var ridge: Color = palette["ridge"]
	var left_spine := PackedVector2Array([
		Vector2(w * 0.055, h * 0.98), Vector2(w * 0.105, h * 0.79),
		Vector2(w * 0.155, h * 0.68), Vector2(w * 0.185, h * 0.53),
		Vector2(w * 0.255, h * 0.43), Vector2(w * 0.305, h * 0.36),
		Vector2(w * 0.325, h * 0.49), Vector2(w * 0.275, h * 0.62),
		Vector2(w * 0.245, h * 0.78), Vector2(w * 0.19, h * 0.91)
	])
	_draw_safe_polygon(left_spine, Color(shadow.r, shadow.g, shadow.b, 0.58))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.105, h * 0.79), Vector2(w * 0.155, h * 0.68),
		Vector2(w * 0.185, h * 0.53), Vector2(w * 0.255, h * 0.43),
		Vector2(w * 0.275, h * 0.62), Vector2(w * 0.245, h * 0.78),
		Vector2(w * 0.19, h * 0.91)
	]), Color(face.r, face.g, face.b, 0.30))
	var right_spine := PackedVector2Array([
		Vector2(w * 0.805, h * 0.96), Vector2(w * 0.765, h * 0.82),
		Vector2(w * 0.735, h * 0.67), Vector2(w * 0.685, h * 0.56),
		Vector2(w * 0.705, h * 0.43), Vector2(w * 0.785, h * 0.49),
		Vector2(w * 0.835, h * 0.62), Vector2(w * 0.885, h * 0.76),
		Vector2(w * 0.945, h * 0.94)
	])
	_draw_safe_polygon(right_spine, Color(shadow.r, shadow.g, shadow.b, 0.54))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.785, h * 0.49), Vector2(w * 0.835, h * 0.62),
		Vector2(w * 0.885, h * 0.76), Vector2(w * 0.845, h * 0.79),
		Vector2(w * 0.795, h * 0.66), Vector2(w * 0.755, h * 0.55)
	]), Color(face.r, face.g, face.b, 0.26))
	# Long broken ledges run across each buttress, with lit upper edges and
	# deep undersides; they stop short of the central climbing route.
	for ledge_index in range(4):
		var y: float = h * (0.53 + float(ledge_index) * 0.105)
		var left_x: float = w * (0.105 + float(ledge_index % 2) * 0.035)
		var left_end: float = w * (0.285 - float(ledge_index % 2) * 0.025)
		var right_start: float = w * (0.715 + float(ledge_index % 2) * 0.025)
		var right_end: float = w * (0.895 - float(ledge_index % 2) * 0.035)
		for side in range(2):
			var x1: float = left_x if side == 0 else right_start
			var x2: float = left_end if side == 0 else right_end
			var bend: float = h * (0.012 if ledge_index % 2 == 0 else -0.009)
			var ledge := PackedVector2Array([
				Vector2(x1, y + bend), Vector2(x1 + (x2 - x1) * 0.34, y - h * 0.022),
				Vector2(x1 + (x2 - x1) * 0.72, y - h * 0.012),
				Vector2(x2, y + h * 0.018), Vector2(x2 - w * 0.012, y + h * 0.043),
				Vector2(x1 + w * 0.012, y + h * 0.035)
			])
			_draw_safe_polygon(ledge, Color(shadow.r, shadow.g, shadow.b, 0.62))
			draw_polyline(PackedVector2Array([ledge[0], ledge[1], ledge[2], ledge[3]]), Color(ridge.r, ridge.g, ridge.b, 0.42), 1.8, true)
			if mountain_style >= 2:
				draw_line(ledge[1], ledge[2], Color(palette["snow"].r, palette["snow"].g, palette["snow"].b, 0.58), 2.0, true)
			elif mountain_style == 0:
				draw_line(ledge[1], ledge[2], Color("#9fbd78", 0.52), 1.5, true)

func _draw_vertical_rock_ribs(w: float, h: float, palette: Dictionary) -> void:
	# Y66: broad, broken rock ribs add a strong 3D cliff structure behind
	# the climbing holds. They are scenery only and never encode safe routes.
	var shadow: Color = palette["shadow"]
	var face: Color = palette["face"]
	var ridge: Color = palette["ridge"]
	for rib in range(7):
		var base_x: float = w * (0.105 + float(rib) * 0.132)
		var drift: float = sin(float(rib) * 1.73) * w * 0.018
		var points := PackedVector2Array([
			Vector2(base_x + drift, h * 0.18),
			Vector2(base_x - w * 0.018, h * 0.29),
			Vector2(base_x + w * 0.012, h * 0.405),
			Vector2(base_x - w * 0.024, h * 0.535),
			Vector2(base_x + w * 0.008, h * 0.675),
			Vector2(base_x - w * 0.016, h * 0.82),
			Vector2(base_x - w * 0.045, h * 0.96)
		])
		var width: float = w * (0.018 + float(rib % 3) * 0.006)
		var facet := PackedVector2Array([
			points[0] + Vector2(-width, 0.0),
			points[1] + Vector2(-width * 0.72, 0.0),
			points[2] + Vector2(-width, 0.0),
			points[3] + Vector2(-width * 0.68, 0.0),
			points[4] + Vector2(-width, 0.0),
			points[5] + Vector2(-width * 0.72, 0.0),
			points[6] + Vector2(-width * 0.35, 0.0),
			points[6] + Vector2(width * 0.9, 0.0),
			points[5] + Vector2(width * 0.45, 0.0),
			points[4] + Vector2(width * 0.72, 0.0),
			points[3] + Vector2(width * 0.45, 0.0),
			points[2] + Vector2(width * 0.70, 0.0),
			points[1] + Vector2(width * 0.45, 0.0),
			points[0] + Vector2(width * 0.65, 0.0)
		])
		_draw_safe_polygon(facet, Color(shadow.r, shadow.g, shadow.b, 0.22))
		draw_polyline(points, Color(shadow.r, shadow.g, shadow.b, 0.52), maxf(2.0, w * 0.006), true)
		var lit_points := PackedVector2Array()
		for point in points:
			lit_points.append(point + Vector2(-width * 0.38, -1.0))
		draw_polyline(lit_points, Color(face.r, face.g, face.b, 0.30), maxf(1.0, w * 0.0025), true)
		if rib % 2 == 0:
			var shelf_y: float = h * (0.39 + float(rib % 3) * 0.16)
			var shelf_x: float = base_x + drift
			draw_polyline(PackedVector2Array([
				Vector2(shelf_x - width * 1.2, shelf_y),
				Vector2(shelf_x - width * 0.35, shelf_y - h * 0.012),
				Vector2(shelf_x + width * 1.25, shelf_y + h * 0.006)
			]), Color(ridge.r, ridge.g, ridge.b, 0.26), maxf(1.0, w * 0.002), true)
	# A few wide, interrupted strata connect the ribs into one continuous wall.
	for band in range(4):
		var y: float = h * (0.31 + float(band) * 0.17)
		var offset: float = sin(float(band) * 1.9) * w * 0.025
		var strata := PackedVector2Array([
			Vector2(w * 0.09, y), Vector2(w * 0.27, y + h * 0.018),
			Vector2(w * 0.43, y - h * 0.009), Vector2(w * 0.61, y + h * 0.021),
			Vector2(w * 0.79, y - h * 0.012), Vector2(w * 0.94, y + h * 0.014)
		])
		strata = strata + PackedVector2Array([Vector2(offset, 0.0)])
		draw_polyline(strata, Color(shadow.r, shadow.g, shadow.b, 0.24), maxf(1.0, w * 0.003), true)


func _draw_waterfall_landmark(w: float, h: float, p: Dictionary) -> void:
	# A deep cleft and a falling ribbon of water anchor the right-hand cliff edge.
	var cleft := PackedVector2Array([
		Vector2(w * 0.865, h * 0.425), Vector2(w * 0.955, h * 0.455),
		Vector2(w * 0.985, h * 0.835), Vector2(w * 0.905, h * 0.875),
		Vector2(w * 0.875, h * 0.695), Vector2(w * 0.845, h * 0.545)
	])
	_draw_safe_polygon(cleft, Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.92))
	var water := PackedVector2Array([
		Vector2(w * 0.895, h * 0.465), Vector2(w * 0.928, h * 0.475),
		Vector2(w * 0.944, h * 0.605), Vector2(w * 0.958, h * 0.735),
		Vector2(w * 0.935, h * 0.815), Vector2(w * 0.902, h * 0.785),
		Vector2(w * 0.913, h * 0.675), Vector2(w * 0.887, h * 0.565)
	])
	_draw_safe_polygon(water, Color("#4a9dbb", 0.88) if mountain_style < 2 else Color("#7acde8", 0.92))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.902, h * 0.48), Vector2(w * 0.916, h * 0.49),
		Vector2(w * 0.925, h * 0.625), Vector2(w * 0.929, h * 0.765),
		Vector2(w * 0.914, h * 0.79), Vector2(w * 0.911, h * 0.64)
	]), Color("#c4f3ff", 0.44))
	var flow: float = fposmod(ambience_time * 0.42, 1.0)
	for stream in range(5):
		var sx: float = w * (0.895 + float(stream) * 0.011)
		var start_y: float = h * (0.50 + float((stream * 3) % 4) * 0.025)
		var end_y: float = h * (0.72 + flow * 0.10)
		draw_line(Vector2(sx, start_y), Vector2(sx + sin(ambience_time * 1.8 + float(stream)) * 2.0, end_y), Color("#e5fbff", 0.46 + float(stream % 2) * 0.18), 1.0 + float(stream % 2) * 0.5, true)
	# Whitewater and a small turquoise basin at the foot of the fall.
	var pool_center := Vector2(w * 0.93, h * 0.835)
	draw_ellipse(pool_center, Vector2(w * 0.055, h * 0.018), Color("#173c4b", 0.82))
	for ripple in range(3):
		var pulse: float = 0.5 + 0.5 * sin(ambience_time * 2.0 + float(ripple) * 1.8)
		draw_arc(pool_center + Vector2(0.0, float(ripple) * 1.5), w * (0.018 + pulse * 0.008), 0.12, PI - 0.12, 18, Color("#b7efff", 0.24 + pulse * 0.20), 1.2, true)
	for rock in range(4):
		var rx: float = w * (0.87 + float(rock) * 0.025)
		var ry: float = h * (0.85 + float(rock % 2) * 0.018)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(rx - 7.0, ry + 3.0), Vector2(rx - 3.0, ry - 5.0),
			Vector2(rx + 5.0, ry - 4.0), Vector2(rx + 9.0, ry + 4.0),
			Vector2(rx + 1.0, ry + 7.0)
		]), p["shadow"].lightened(0.18))
		draw_line(Vector2(rx - 3.0, ry - 3.0), Vector2(rx + 4.0, ry - 2.0), Color(p["ridge"].r, p["ridge"].g, p["ridge"].b, 0.56), 1.2, true)


func _draw_basecamp_landmark(w: float, h: float, p: Dictionary) -> void:
	# A small expedition tent, supply pack and warm lantern make the lower-left
	# ledge feel like a place the climber can actually rest at.
	var ground_y: float = h * 0.885
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.025, ground_y + h * 0.025), Vector2(w * 0.055, ground_y - h * 0.018),
		Vector2(w * 0.19, ground_y - h * 0.025), Vector2(w * 0.235, ground_y + h * 0.018),
		Vector2(w * 0.20, ground_y + h * 0.045), Vector2(w * 0.06, ground_y + h * 0.045)
	]), Color(p["shadow"].r, p["shadow"].g, p["shadow"].b, 0.76))
	var tent := PackedVector2Array([
		Vector2(w * 0.055, ground_y), Vector2(w * 0.105, ground_y - h * 0.075),
		Vector2(w * 0.17, ground_y), Vector2(w * 0.145, ground_y + h * 0.012),
		Vector2(w * 0.075, ground_y + h * 0.012)
	])
	_draw_safe_polygon(tent, Color("#bd6737"))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.105, ground_y - h * 0.075), Vector2(w * 0.17, ground_y),
		Vector2(w * 0.145, ground_y + h * 0.012), Vector2(w * 0.105, ground_y + h * 0.012)
	]), Color("#713d2d"))
	draw_line(Vector2(w * 0.105, ground_y - h * 0.069), Vector2(w * 0.105, ground_y + h * 0.008), Color("#f3c58b", 0.9), 1.4, true)
	draw_line(Vector2(w * 0.061, ground_y + h * 0.002), Vector2(w * 0.17, ground_y + h * 0.002), Color("#e9b77e", 0.82), 1.5, true)
	# Warm camp lantern and a gently flickering fire glow.
	var lantern := Vector2(w * 0.205, ground_y - h * 0.025)
	var flicker: float = 0.5 + 0.5 * sin(ambience_time * 5.0)
	draw_circle(lantern, 5.0 + flicker * 2.0, Color("#ffc36f", 0.10 + flicker * 0.10))
	draw_rect(Rect2(lantern + Vector2(-2.2, -4.0), Vector2(4.4, 7.0)), Color("#25313a"))
	draw_rect(Rect2(lantern + Vector2(-1.1, -2.6), Vector2(2.2, 4.2)), Color("#ffd28a", 0.94))
	draw_line(lantern + Vector2(0.0, -5.0), lantern + Vector2(0.0, -8.0), Color("#c4b18e"), 1.1, true)
	# A compact pack beside the shelter.
	var pack := Rect2(Vector2(w * 0.035, ground_y + h * 0.012), Vector2(w * 0.025, h * 0.035))
	draw_rect(pack, Color("#263b43"))
	draw_rect(Rect2(pack.position + Vector2(2.0, 2.0), Vector2(pack.size.x - 4.0, pack.size.y * 0.30)), Color("#c17a43"))
	draw_line(Vector2(pack.position.x + pack.size.x * 0.5, pack.position.y + 2.0), Vector2(pack.position.x + pack.size.x * 0.5, pack.position.y + pack.size.y - 2.0), Color("#d8c49e"), 1.0, true)



func _draw_supply_cache_and_route_flag(w: float, h: float, p: Dictionary) -> void:
	# A weathered supply chest sits on a narrow shelf at the outer right edge.
	# Its silhouette stays outside the central 7x7 interaction field.
	var chest_center := Vector2(w * 0.805, h * 0.845)
	_draw_safe_polygon(PackedVector2Array([
		chest_center + Vector2(-w * 0.038, h * 0.012),
		chest_center + Vector2(-w * 0.030, -h * 0.030),
		chest_center + Vector2(w * 0.030, -h * 0.030),
		chest_center + Vector2(w * 0.039, h * 0.012),
		chest_center + Vector2(w * 0.028, h * 0.035),
		chest_center + Vector2(-w * 0.028, h * 0.035)
	]), Color("#101820", 0.72))
	_draw_safe_polygon(PackedVector2Array([
		chest_center + Vector2(-w * 0.034, -h * 0.028),
		chest_center + Vector2(w * 0.034, -h * 0.028),
		chest_center + Vector2(w * 0.032, h * 0.018),
		chest_center + Vector2(-w * 0.032, h * 0.018)
	]), Color("#80502f"))
	draw_rect(Rect2(chest_center + Vector2(-w * 0.032, -h * 0.006), Vector2(w * 0.064, h * 0.026)), Color("#a66c3b"))
	draw_line(chest_center + Vector2(-w * 0.032, -h * 0.006), chest_center + Vector2(w * 0.032, -h * 0.006), Color("#e1b36f", 0.86), 2.0, true)
	draw_rect(Rect2(chest_center + Vector2(-w * 0.005, -h * 0.012), Vector2(w * 0.010, h * 0.025)), Color("#d7b56e"))
	draw_circle(chest_center + Vector2(0.0, h * 0.002), 1.7, Color("#28313a"))
	for band_x in [-0.026, 0.026]:
		draw_line(chest_center + Vector2(w * band_x, -h * 0.026), chest_center + Vector2(w * band_x, h * 0.022), Color("#d6b477", 0.82), 1.5, true)
	# A small wind-caught route pennant marks a bridge landing on the left.
	var pole_base := Vector2(w * 0.205, h * 0.555)
	var pole_top := pole_base + Vector2(0.0, -h * 0.095)
	draw_line(pole_base + Vector2(1.5, 1.0), pole_top + Vector2(1.5, 1.0), Color("#080e14", 0.70), 3.2, true)
	draw_line(pole_base, pole_top, Color("#c4cbd0"), 1.8, true)
	var flutter: float = sin(ambience_time * 2.6) * w * 0.009
	var flag_tint: Color = Color("#c65c43") if mountain_style < 2 else Color("#e2f3f8")
	_draw_safe_polygon(PackedVector2Array([
		pole_top, pole_top + Vector2(w * 0.060, h * 0.012 + flutter),
		pole_top + Vector2(w * 0.046, h * 0.043 + flutter * 0.5),
		pole_top + Vector2(0.0, h * 0.034)
	]), flag_tint)
	draw_line(pole_top + Vector2(2.0, h * 0.008), pole_top + Vector2(w * 0.052, h * 0.018 + flutter), Color("#fff0d9", 0.64), 1.0, true)
	draw_circle(pole_base, 3.0, p["shadow"].lightened(0.22))



func _draw_timber_crossing(path: PackedVector2Array, palette: Dictionary, crossing_index: int) -> void:
	# Short timber treads sit on the existing rock ledges; they are visual
	# stepping bridges, not new movement targets or changes to the 7x7 route.
	if path.size() < 2:
		return
	var start: Vector2 = path[0]
	var finish: Vector2 = path[path.size() - 1]
	var axis: Vector2 = (finish - start).normalized()
	var across: Vector2 = Vector2(-axis.y, axis.x)
	var bridge_width: float = 15.0
	var tread_count: int = 5
	# Dark understructure and two side stringers anchor the boards to the cliff.
	var left_start: Vector2 = start + across * bridge_width
	var left_end: Vector2 = finish + across * bridge_width
	var right_start: Vector2 = start - across * bridge_width
	var right_end: Vector2 = finish - across * bridge_width
	draw_line(left_start + Vector2(0.0, 4.0), left_end + Vector2(0.0, 4.0), Color("#10171c", 0.88), 4.0, true)
	draw_line(right_start + Vector2(0.0, 4.0), right_end + Vector2(0.0, 4.0), Color("#10171c", 0.88), 4.0, true)
	draw_line(left_start, left_end, Color("#65432e", 0.96), 2.4, true)
	draw_line(right_start, right_end, Color("#65432e", 0.96), 2.4, true)
	for tread in range(tread_count):
		var t: float = (float(tread) + 0.5) / float(tread_count)
		var center: Vector2 = start.lerp(finish, t)
		var half: float = bridge_width * (0.88 if tread % 2 == 0 else 0.78)
		var board_points := PackedVector2Array([
			center - across * half + Vector2(0.0, -2.0),
			center + across * half + Vector2(0.0, -2.0),
			center + across * half + Vector2(0.0, 3.0),
			center - across * half + Vector2(0.0, 3.0)
		])
		_draw_safe_polygon(board_points, Color("#8b5d39") if tread % 2 == 0 else Color("#a87545"))
		draw_line(board_points[0], board_points[1], Color("#e2b77b", 0.84), 1.15, true)
		draw_line(board_points[3], board_points[2], Color("#402c22", 0.88), 1.0, true)
		for nail_side in [-1.0, 1.0]:
			var nail: Vector2 = center + across * half * 0.72 * nail_side
			draw_circle(nail, 1.05, Color("#d7c29a", 0.96))
	# Rope handrails rise on short posts, with a visible dip between supports.
	for side in [-1.0, 1.0]:
		var rail_start: Vector2 = start + across * bridge_width * side + Vector2(0.0, -7.0)
		var rail_end: Vector2 = finish + across * bridge_width * side + Vector2(0.0, -7.0)
		for post in range(3):
			var t: float = float(post) / 2.0
			var foot: Vector2 = rail_start.lerp(rail_end, t)
			var top: Vector2 = foot + Vector2(0.0, -8.0)
			draw_line(foot, top, Color("#30251e", 0.96), 2.2, true)
			draw_circle(top, 1.8, Color("#d2b17d", 0.98))
		var rope_path := PackedVector2Array([
			rail_start,
			rail_start.lerp(rail_end, 0.5) + Vector2(0.0, 2.0),
			rail_end
		])
		draw_polyline(rope_path, Color("#171b1c", 0.90), 3.1, true)
		draw_polyline(rope_path, Color("#c6a06b", 0.94), 1.5, true)
	# Short fixed ladders connect selected timber crossings to the next rock shelf.
	# Their side rails are bolted into the cliff; rungs follow the slope.
	if crossing_index % 3 == 1:
		var ladder_base: Vector2 = finish + Vector2(-across.x * bridge_width * 0.68, 7.0)
		var ladder_top: Vector2 = ladder_base + Vector2(-axis.x * 19.0, -22.0)
		var ladder_side: Vector2 = across * 5.2
		draw_line(ladder_base - ladder_side + Vector2(0.0, 2.0), ladder_top - ladder_side, Color("#151b20", 0.92), 5.0, true)
		draw_line(ladder_base + ladder_side + Vector2(0.0, 2.0), ladder_top + ladder_side, Color("#151b20", 0.92), 5.0, true)
		draw_line(ladder_base - ladder_side, ladder_top - ladder_side, Color("#9a7048", 0.98), 2.4, true)
		draw_line(ladder_base + ladder_side, ladder_top + ladder_side, Color("#9a7048", 0.98), 2.4, true)
		for rung in range(4):
			var rung_t: float = float(rung + 1) / 5.0
			var rung_center: Vector2 = ladder_base.lerp(ladder_top, rung_t)
			draw_line(rung_center - ladder_side * 0.92, rung_center + ladder_side * 0.92, Color("#d0a16a", 0.98), 2.0, true)
			draw_circle(rung_center - ladder_side * 0.92, 1.0, Color("#e6c18b"))
			draw_circle(rung_center + ladder_side * 0.92, 1.0, Color("#e6c18b"))
	# Occasional bridge lantern/reflector marks the crossing without UI text.
	if crossing_index % 3 == 0:
		var marker: Vector2 = start.lerp(finish, 0.5) + across * (bridge_width + 5.0) + Vector2(0.0, -9.0)
		draw_circle(marker, 3.4, Color("#ffc875", 0.16))
		draw_circle(marker, 1.4, Color("#f4cf8b", 0.90))

