extends Control

const BOARD_SIZE: int = 7
const TILE_WIDTH: float = 56.0
const TILE_HEIGHT: float = 46.0
const STEP_X: float = 60.0
const STEP_Y: float = 50.0

var ambience_time: float = 0.0
var mountain_style: int = 0

func set_mountain_style(style: int) -> void:
	mountain_style = clampi(style, 0, 3)
	queue_redraw()

func _palette() -> Dictionary:
	match mountain_style:
		0:
			return {"base": Color("#3a3030"), "face": Color("#a35e48", 0.28), "shadow": Color("#1b1518", 0.48), "glow": Color("#d47b59", 0.08), "snow": Color("#d7c4b0", 0.26), "cloud": Color(0.86, 0.72, 0.65, 0.055), "ridge": Color("#c18a70", 0.18), "rock": Color("#c18a70", 0.24)}
		1:
			return {"base": Color("#26313c"), "face": Color("#8494a5", 0.24), "shadow": Color("#0c141e", 0.55), "glow": Color("#9aaec5", 0.07), "snow": Color("#cbd7e1", 0.22), "cloud": Color(0.72, 0.80, 0.89, 0.055), "ridge": Color("#9baaba", 0.17), "rock": Color("#8c9aaa", 0.22)}
		2:
			return {"base": Color("#405767"), "face": Color("#c5e0eb", 0.30), "shadow": Color("#172b3b", 0.42), "glow": Color("#c4efff", 0.11), "snow": Color("#f0fbff", 0.62), "cloud": Color(0.86, 0.94, 1.0, 0.075), "ridge": Color("#d9f2fb", 0.24), "rock": Color("#d7edf5", 0.32)}
		_:
			return {"base": Color("#203f52"), "face": Color("#82c6df", 0.28), "shadow": Color("#071b2b", 0.58), "glow": Color("#71d5f5", 0.12), "snow": Color("#e3faff", 0.72), "cloud": Color(0.66, 0.88, 1.0, 0.08), "ridge": Color("#a8e6f8", 0.24), "rock": Color("#8bd4ed", 0.34)}
var redraw_accumulator: float = 0.0
const AMBIENCE_REDRAW_INTERVAL: float = 1.0 / 15.0

func _ready() -> void:
	clip_contents = false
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
	# Her sıra dağ yamacında farklı bir kaya rafına oturur; düz satranç tahtası görünümü kırılır.
	var tile_width: float = clampf((size.x - 72.0) / 8.1, 48.0, 108.0)
	var tile_height: float = clampf((size.y - 20.0) / 7.35, 27.0, 48.0)
	var step_x: float = tile_width * 1.06
	var step_y: float = tile_height * 1.10
	var row_sway: float = tile_width * 0.34
	var total_width: float = tile_width + step_x * float(BOARD_SIZE - 1) + row_sway * 2.0
	var total_height: float = tile_height + step_y * float(BOARD_SIZE - 1)
	var start_x: float = maxf(0.0, (size.x - total_width) * 0.5 + row_sway)
	var start_y: float = maxf(0.0, (size.y - total_height) * 0.5)
	for i in range(mini(get_child_count(), BOARD_SIZE * BOARD_SIZE)):
		var row: int = int(i / BOARD_SIZE)
		var col: int = i % BOARD_SIZE
		var sway: float = sin(float(row) * PI * 0.5) * row_sway
		var rise: float = sin(float(col) * 0.72 + float(row) * 0.38) * tile_height * 0.035
		var tile := get_child(i) as Control
		tile.position = Vector2(start_x + float(col) * step_x + sway, start_y + float(row) * step_y + rise)
		tile.size = Vector2(tile_width, tile_height)
		tile.custom_minimum_size = Vector2(tile_width, tile_height)
		tile.add_theme_font_size_override("font_size", int(clampf(tile_height * 0.60, 18.0, 27.0)))

func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	var palette := _palette()
	if w < 20.0 or h < 20.0:
		return
	# Taşların arkasında yükselen, katmanlı dağ yamacı.
	var mountain := PackedVector2Array([
		Vector2(w * 0.04, h * 0.94),
		Vector2(w * 0.13, h * 0.76),
		Vector2(w * 0.22, h * 0.70),
		Vector2(w * 0.31, h * 0.48),
		Vector2(w * 0.43, h * 0.39),
		Vector2(w * 0.51, h * 0.12),
		Vector2(w * 0.59, h * 0.38),
		Vector2(w * 0.72, h * 0.50),
		Vector2(w * 0.81, h * 0.72),
		Vector2(w * 0.96, h * 0.94)
	])
	draw_colored_polygon(mountain, Color(palette["base"].r, palette["base"].g, palette["base"].b, 0.92))
	# Sol ve sağ yamaç yüzleri, yükselti hissi verir.
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.04, h * 0.94), Vector2(w * 0.31, h * 0.48),
		Vector2(w * 0.51, h * 0.12), Vector2(w * 0.40, h * 0.76),
		Vector2(w * 0.22, h * 0.91)
	]), palette["face"])
	# Zirve kayasi: ust siradaki taslarin arkasinda kalan karli tepe isigi.
	var summit_center := Vector2(w * 0.51, h * 0.14)
	draw_circle(summit_center, minf(w, h) * 0.105, palette["glow"])
	draw_circle(summit_center, minf(w, h) * 0.072, Color(palette["snow"].r, palette["snow"].g, palette["snow"].b, 0.075))
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.435, h * 0.285), Vector2(w * 0.485, h * 0.105),
		Vector2(w * 0.515, h * 0.155), Vector2(w * 0.548, h * 0.105),
		Vector2(w * 0.59, h * 0.30), Vector2(w * 0.535, h * 0.255),
		Vector2(w * 0.49, h * 0.275)
	]), palette["snow"])
	draw_line(Vector2(w * 0.485, h * 0.105), Vector2(w * 0.515, h * 0.155), Color(palette["snow"].r, palette["snow"].g, palette["snow"].b, 0.48), 1.4, true)
	draw_line(Vector2(w * 0.515, h * 0.155), Vector2(w * 0.548, h * 0.105), Color(palette["snow"].r, palette["snow"].g, palette["snow"].b, 0.38), 1.2, true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.51, h * 0.12), Vector2(w * 0.72, h * 0.50),
		Vector2(w * 0.96, h * 0.94), Vector2(w * 0.70, h * 0.82),
		Vector2(w * 0.58, h * 0.54)
	]), palette["shadow"])
	# Yamaç boyunca ağır ağır kayan ince sis bulutları; oyun alanına derinlik katar.
	for cloud_index in range(3):
		var cloud_y: float = h * (0.31 + float(cloud_index) * 0.19)
		var cloud_width: float = w * (0.17 + float(cloud_index % 2) * 0.06)
		var travel: float = fposmod(ambience_time * (7.0 + float(cloud_index) * 2.2) + float(cloud_index) * w * 0.39, w + cloud_width * 2.0)
		var cloud_x: float = travel - cloud_width
		var cloud_alpha: float = 0.055 if cloud_index == 1 else 0.038
		for puff in range(5):
			var puff_x: float = cloud_x + float(puff) * cloud_width * 0.19
			var puff_y: float = cloud_y + sin(ambience_time * 0.42 + float(puff) * 0.8 + float(cloud_index)) * 2.5
			draw_circle(Vector2(puff_x, puff_y), 5.0 + float(puff % 3) * 2.0, Color(palette["cloud"].r, palette["cloud"].g, palette["cloud"].b, cloud_alpha))
	# Uzak yamaçta rüzgârın taşıdığı ince sis çizgileri.
	for streak in range(4):
		var streak_y: float = h * (0.27 + float(streak) * 0.14)
		var drift: float = fposmod(ambience_time * 13.0 + float(streak) * w * 0.31, w + 70.0) - 35.0
		draw_line(Vector2(drift, streak_y), Vector2(drift + 24.0, streak_y - 1.5), Color(palette["cloud"].r, palette["cloud"].g, palette["cloud"].b, 0.10), 1.2, true)
	# Her sıra, uçurum yüzüne oyulmuş ayrı ve kırık bir kaya rafı gibi görünür.
	for row in range(BOARD_SIZE):
		var y: float = h * 0.16 + float(row) * h * 0.112
		var inset: float = 0.075 + float(abs(3 - row)) * 0.016
		var wave: float = sin(float(row) * 1.7) * w * 0.018
		var left_x: float = w * inset + wave
		var right_x: float = w * (1.0 - inset) + wave * 0.45
		var shelf := PackedVector2Array([
			Vector2(left_x, y + 7.0), Vector2(left_x + w * 0.12, y + 2.0),
			Vector2(w * 0.39 + wave, y + 5.0), Vector2(w * 0.55 + wave * 0.3, y - 2.0),
			Vector2(right_x, y + 1.0), Vector2(right_x - w * 0.035, y + 13.0),
			Vector2(w * 0.60 + wave, y + 18.0), Vector2(left_x + w * 0.04, y + 16.0)
		])
		draw_colored_polygon(shelf, Color(palette["shadow"].r, palette["shadow"].g, palette["shadow"].b, 0.62))
		draw_polyline(PackedVector2Array([
			Vector2(left_x, y + 7.0), Vector2(left_x + w * 0.12, y + 2.0),
			Vector2(w * 0.39 + wave, y + 5.0), Vector2(w * 0.55 + wave * 0.3, y - 2.0),
			Vector2(right_x, y + 1.0)
		]), palette["ridge"], 2.8, true)
		# Rafın altındaki dikey yarıklar, yükseklik ve derinlik hissini artırır.
		for crack in range(3):
			var crack_x: float = left_x + w * (0.20 + float(crack) * 0.22) + wave * 0.25
			draw_line(Vector2(crack_x, y + 13.0), Vector2(crack_x - w * 0.012, y + 25.0 + float((row + crack) % 3) * 4.0), Color(palette["shadow"].r, palette["shadow"].g, palette["shadow"].b, 0.52), 2.0, true)
	# Yamaçtaki küçük kaya çıkıntıları.
	for i in range(10):
		var x: float = w * (0.08 + float((i * 29) % 83) / 100.0)
		var y: float = h * (0.20 + float((i * 17) % 67) / 100.0)
		draw_colored_polygon(PackedVector2Array([
			Vector2(x, y + 3.0), Vector2(x + 5.0, y - 2.0),
			Vector2(x + 10.0, y + 2.0), Vector2(x + 4.0, y + 5.0)
		]), palette["rock"])
