extends Button

var terrain_color := Color("#46515c")

var mountain_style: int = 0
var tile_seed: int = 0
var climb_target: bool = false
var climbed_path: bool = false

func set_climbed_path(value: bool) -> void:
	if climbed_path == value:
		return
	climbed_path = value
	queue_redraw()

func set_mountain_style(style: int, seed_value: int) -> void:
	mountain_style = clampi(style, 0, 3)
	tile_seed = seed_value
	queue_redraw()

func set_climb_target(value: bool) -> void:
	if climb_target == value:
		return
	climb_target = value
	queue_redraw()

func _ready() -> void:
	flat = true
	add_theme_stylebox_override("normal", _empty_style())
	add_theme_stylebox_override("hover", _empty_style())
	add_theme_stylebox_override("pressed", _empty_style())
	add_theme_stylebox_override("focus", _empty_style())
	add_theme_stylebox_override("disabled", _empty_style())
	queue_redraw()

func set_terrain_color(value: Color) -> void:
	terrain_color = value
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_ENTER or what == NOTIFICATION_MOUSE_EXIT or what == NOTIFICATION_FOCUS_ENTER or what == NOTIFICATION_FOCUS_EXIT:
		queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 4.0 or h < 4.0:
		return
	# Düz kare yerine, kenarları kırılmış doğal kaya plakası.
	var points := PackedVector2Array([
		Vector2(w * 0.13, 1.5),
		Vector2(w * 0.78, 0.8),
		Vector2(w - 1.5, h * 0.19),
		Vector2(w - 0.8, h * 0.77),
		Vector2(w * 0.78, h - 1.2),
		Vector2(w * 0.17, h - 0.8),
		Vector2(1.2, h * 0.72),
		Vector2(0.8, h * 0.23)
	])
	var shadow := terrain_color.darkened(0.48)
	var highlight := terrain_color.lightened(0.22)
	# Kaya plakalarının alt yüzü: zeminden hafifçe yükselmiş görünür.
	var depth_points := PackedVector2Array()
	for point in points:
		depth_points.append(point + Vector2(0.0, 3.2))
	draw_colored_polygon(depth_points, shadow.darkened(0.18))
	draw_colored_polygon(points, shadow)
	var inner := PackedVector2Array([
		Vector2(w * 0.15, h * 0.10),
		Vector2(w * 0.76, h * 0.075),
		Vector2(w * 0.91, h * 0.24),
		Vector2(w * 0.91, h * 0.72),
		Vector2(w * 0.75, h * 0.89),
		Vector2(w * 0.19, h * 0.91),
		Vector2(w * 0.09, h * 0.70),
		Vector2(w * 0.08, h * 0.25)
	])
	draw_colored_polygon(inner, terrain_color)
	draw_line(Vector2(w * 0.16, h * 0.13), Vector2(w * 0.72, h * 0.10), highlight, 1.3, true)
	draw_line(Vector2(w * 0.10, h * 0.28), Vector2(w * 0.10, h * 0.66), highlight.darkened(0.2), 1.0, true)
	# İnce doğal kaya damarları.
	draw_line(Vector2(w * 0.30, h * 0.34), Vector2(w * 0.42, h * 0.48), shadow, 1.0, true)
	draw_line(Vector2(w * 0.42, h * 0.48), Vector2(w * 0.36, h * 0.64), shadow, 1.0, true)
	draw_line(Vector2(w * 0.42, h * 0.48), Vector2(w * 0.57, h * 0.53), shadow, 1.0, true)
	draw_line(points[0], points[1], highlight.lightened(0.08), 1.0, true)

	# Dokunulan veya klavyeyle odaklanan taş, çevresindeki ince ışıkla belirginleşir.
	if is_hovered() or has_focus():
		var focus_color := Color("#f0a0a0", 0.92) if mountain_style < 2 else Color("#d9f3ff", 0.95)
		draw_polyline(PackedVector2Array([
			points[0], points[1], points[2], points[3],
			points[4], points[5], points[6], points[7], points[0]
		]), focus_color, 2.0, true)
	elif button_pressed:
		draw_polyline(PackedVector2Array([
			points[0], points[1], points[2], points[3],
			points[4], points[5], points[6], points[7], points[0]
		]), Color("#d4dce2", 0.48), 1.2, true)

	if climbed_path:
		var trail_color := Color("#e88b91", 0.72) if mountain_style < 2 else Color("#b9e8f5", 0.82)
		draw_polyline(PackedVector2Array([
			points[0], points[1], points[2], points[3],
			points[4], points[5], points[6], points[7], points[0]
		]), trail_color, 1.8, true)
		# Küçük ayak izleri yalnızca gerçekten geçilmiş güvenli taşlarda görünür.
		var first_step := Vector2(w * 0.34, h * 0.70)
		var second_step := Vector2(w * 0.50, h * 0.79)
		draw_circle(first_step, 1.8, trail_color)
		draw_circle(first_step + Vector2(1.2, -1.0), 0.8, trail_color)
		draw_circle(second_step, 1.8, trail_color)
		draw_circle(second_step + Vector2(1.2, -1.0), 0.8, trail_color)

	if climb_target:
		var target_color := Color("#ff9aa5", 0.95) if mountain_style < 2 else Color("#c9f2ff", 0.98)
		draw_polyline(PackedVector2Array([
			points[0], points[1], points[2], points[3],
			points[4], points[5], points[6], points[7], points[0]
		]), target_color, 2.4, true)
		draw_circle(Vector2(w * 0.5, h * 0.5), 2.2, target_color)

	_draw_surface_detail(w, h)

func _draw_surface_detail(w: float, h: float) -> void:
	# Küçük ayrıntılar her taşta farklı ama sabit kalır; kayıt yüklenince görünüm değişmez.
	var seed := tile_seed * 37 + 11
	var pebble_x := w * (0.22 + float(seed % 53) / 100.0)
	var pebble_y := h * (0.24 + float((seed * 3) % 41) / 100.0)
	match mountain_style:
		0:
			# Kuru kayalık zemin: ufak taş taneleri ve çatlaklar.
			draw_circle(Vector2(pebble_x, pebble_y), 1.1, Color("#d0b18a", 0.58))
			draw_circle(Vector2(w * 0.72, h * 0.70), 0.8, Color("#d0b18a", 0.42))
			draw_line(Vector2(w * 0.58, h * 0.28), Vector2(w * 0.66, h * 0.39), Color("#202b32", 0.45), 1.0, true)
		1:
			# Uçurum kayası: bir kenarda koyu düşüş gölgesi.
			draw_colored_polygon(PackedVector2Array([
				Vector2(w * 0.70, h * 0.12), Vector2(w * 0.91, h * 0.20),
				Vector2(w * 0.88, h * 0.84), Vector2(w * 0.75, h * 0.72)
			]), Color("#17232d", 0.38))
			draw_line(Vector2(w * 0.73, h * 0.25), Vector2(w * 0.79, h * 0.63), Color("#b2c0c9", 0.35), 1.0, true)
		2:
			# Karlı zemin: taşın üst kenarında ince kar birikintisi.
			draw_colored_polygon(PackedVector2Array([
				Vector2(w * 0.15, h * 0.15), Vector2(w * 0.48, h * 0.11),
				Vector2(w * 0.72, h * 0.15), Vector2(w * 0.84, h * 0.22),
				Vector2(w * 0.55, h * 0.20), Vector2(w * 0.25, h * 0.23)
			]), Color("#e8f3f7", 0.78))
			draw_circle(Vector2(pebble_x, pebble_y), 0.9, Color("#f4fbff", 0.72))
		3:
			# Buz zemini: soğuk kristal çizgileri.
			draw_line(Vector2(w * 0.24, h * 0.26), Vector2(w * 0.38, h * 0.42), Color("#d9f5ff", 0.72), 1.2, true)
			draw_line(Vector2(w * 0.38, h * 0.42), Vector2(w * 0.34, h * 0.59), Color("#d9f5ff", 0.58), 1.0, true)
			draw_circle(Vector2(pebble_x, pebble_y), 1.0, Color("#eafaff", 0.68))

func _empty_style() -> StyleBoxEmpty:
	return StyleBoxEmpty.new()
