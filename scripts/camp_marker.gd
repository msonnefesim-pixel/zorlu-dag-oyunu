extends Control

# Kamp isareti, kaya rafina kurulmus kucuk ama okunakli bir dagci kampidir.
var reached: bool = false
var ambience_time: float = 0.0

func set_reached(value: bool) -> void:
	if reached == value:
		return
	reached = value
	set_process(reached)
	queue_redraw()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	set_process(reached)
	queue_redraw()

func _process(delta: float) -> void:
	ambience_time += delta
	if reached:
		queue_redraw()

func _draw() -> void:
	var s: float = clampf(minf(size.x, size.y) / 46.0, 0.78, 1.08)
	var c := Vector2(size.x * 0.50, size.y * 0.43)
	var pulse: float = 0.5 + 0.5 * sin(ambience_time * 2.4)
	var stone_dark := Color("#101820", 0.78)
	var stone_mid := Color("#53616a", 0.96)
	var stone_lit := Color("#9aa6a3", 0.82)

	# Kaya rafina oturan duzensiz platform ve on yuz golgesi.
	draw_ellipse(c + Vector2(0.0, 9.0) * s, Vector2(20.0, 6.0) * s, Color("#050b10", 0.58))
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(-19.0, 5.0) * s, c + Vector2(-13.0, -1.0) * s,
		c + Vector2(7.0, -3.0) * s, c + Vector2(19.0, 3.0) * s,
		c + Vector2(13.0, 9.0) * s, c + Vector2(-12.0, 10.0) * s
	]), Color("#26343b", 0.96))
	draw_polyline(PackedVector2Array([
		c + Vector2(-13.0, 0.0) * s, c + Vector2(5.0, -2.0) * s,
		c + Vector2(17.0, 3.0) * s
	]), stone_lit, 1.1 * s, true)
	for rock in range(4):
		var rx: float = c.x + float(rock - 2) * 7.0 * s
		var ry: float = c.y + (7.0 if rock % 2 == 0 else 9.0) * s
		draw_colored_polygon(PackedVector2Array([
			Vector2(rx - 3.0 * s, ry), Vector2(rx - 1.0 * s, ry - 3.0 * s),
			Vector2(rx + 3.0 * s, ry - 2.0 * s), Vector2(rx + 4.0 * s, ry + 1.0 * s)
		]), stone_mid if rock % 2 == 0 else stone_dark)

	# Cadir: uc boyutlu yan yuz, dikis hatlari, giris ve gergi ipleri.
	var apex := c + Vector2(0.0, -9.0) * s
	var left := c + Vector2(-9.0, 5.0) * s
	var right := c + Vector2(9.0, 5.0) * s
	var rear := c + Vector2(2.0, 7.0) * s
	draw_colored_polygon(PackedVector2Array([left, apex, rear, c + Vector2(-3.0, 7.0) * s]), Color("#873744"))
	draw_colored_polygon(PackedVector2Array([apex, right, rear]), Color("#d16a65"))
	draw_colored_polygon(PackedVector2Array([
		apex + Vector2(0.0, 1.0) * s, right + Vector2(-1.0, -1.0) * s,
		rear + Vector2(-1.0, -1.0) * s
	]), Color("#e99a83"))
	draw_line(apex, left, Color("#f0c5b4"), 1.0 * s, true)
	draw_line(apex, right, Color("#f5d5c3"), 1.0 * s, true)
	draw_line(apex + Vector2(0.0, 2.0) * s, rear + Vector2(0.0, -1.0) * s, Color("#f5d5c3", 0.72), 0.7 * s, true)
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(-1.7, 5.0) * s, c + Vector2(2.5, 5.0) * s,
		c + Vector2(1.2, 0.0) * s
	]), Color("#30252b"))
	draw_line(left + Vector2(-1.0, 0.0) * s, c + Vector2(-15.0, 8.0) * s, Color("#d7c4a9", 0.82), 0.75 * s, true)
	draw_line(right + Vector2(1.0, 0.0) * s, c + Vector2(16.0, 8.0) * s, Color("#d7c4a9", 0.82), 0.75 * s, true)
	draw_circle(c + Vector2(-15.0, 8.0) * s, 1.1 * s, Color("#b6a58d"))
	draw_circle(c + Vector2(16.0, 8.0) * s, 1.1 * s, Color("#b6a58d"))

	# Sag tarafta erzak sandigi, katlanmis mat ve metal kilit.
	var crate := c + Vector2(14.0, 5.0) * s
	draw_colored_polygon(PackedVector2Array([
		crate + Vector2(-3.5, -2.5) * s, crate + Vector2(2.5, -3.5) * s,
		crate + Vector2(4.0, 2.0) * s, crate + Vector2(-2.0, 3.0) * s
	]), Color("#684a32"))
	draw_line(crate + Vector2(-2.0, -1.7) * s, crate + Vector2(2.8, -2.4) * s, Color("#d3a36b"), 1.0 * s, true)
	draw_line(crate + Vector2(0.0, -1.0) * s, crate + Vector2(1.0, 2.0) * s, Color("#302820"), 0.8 * s, true)
	draw_circle(crate + Vector2(-6.0, 5.0) * s, 2.2 * s, Color("#b97848"))
	draw_arc(crate + Vector2(-6.0, 5.0) * s, 2.0 * s, 0.0, TAU, 16, Color("#e4b17c"), 0.8 * s, true)

	# Solda kamp feneri ve sicak isik.
	var lantern := c + Vector2(-15.0, 2.0) * s
	draw_line(lantern + Vector2(0.0, -3.0) * s, lantern + Vector2(0.0, -5.0) * s, Color("#c6d0cf"), 0.8 * s, true)
	draw_rect(Rect2(lantern + Vector2(-1.8, -2.5) * s, Vector2(3.6, 5.0) * s), Color("#26343a"))
	draw_rect(Rect2(lantern + Vector2(-1.0, -1.5) * s, Vector2(2.0, 3.0) * s), Color("#ffc66e"))
	if reached:
		draw_circle(lantern, 7.0 * s, Color("#ffb45c", 0.12 + pulse * 0.08))
		draw_circle(lantern, 2.8 * s, Color("#ffc66e", 0.18 + pulse * 0.18))

	# Kamp diregi, kucuk sancak ve tas cairn.
	var pole_base := c + Vector2(10.0, 4.0) * s
	var pole_top := c + Vector2(10.0, -13.0) * s
	draw_line(pole_base, pole_top, Color("#d6d0c4"), 1.1 * s, true)
	draw_colored_polygon(PackedVector2Array([
		pole_top, pole_top + Vector2(6.0, 2.0) * s,
		pole_top + Vector2(0.0, 4.0) * s
	]), Color("#d45b62") if reached else Color("#aeb8bf"))
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(-12.0, -1.0) * s, c + Vector2(-9.0, -4.0) * s,
		c + Vector2(-5.0, -1.0) * s
	]), Color("#7e8a8c"))
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(-11.0, -4.0) * s, c + Vector2(-8.0, -7.0) * s,
		c + Vector2(-5.0, -4.0) * s
	]), Color("#b2b9b2"))

	# Kontrol noktasina ulasilinca ates, duman ve kivilcim animasyonu acilir.
	if reached:
		var fire := c + Vector2(-10.0, 7.0) * s
		for smoke in range(3):
			var phase: float = fposmod(ambience_time * 0.55 + float(smoke) * 0.34, 1.0)
			var smoke_pos := fire + Vector2(sin(ambience_time * 1.7 + float(smoke)) * 2.0, -5.0 - phase * 11.0) * s
			draw_circle(smoke_pos, (1.0 + phase * 1.2) * s, Color(0.78, 0.82, 0.84, (1.0 - phase) * 0.22))
		draw_circle(fire, (5.0 + pulse * 1.2) * s, Color(1.0, 0.48, 0.12, 0.20 + pulse * 0.18))
		draw_colored_polygon(PackedVector2Array([
			fire + Vector2(0.0, -4.0 - pulse) * s,
			fire + Vector2(-2.4, 2.0) * s, fire + Vector2(2.4, 2.0) * s
		]), Color("#ffbd68"))
		draw_line(fire + Vector2(-3.0, 3.0) * s, fire + Vector2(3.0, 3.0) * s, Color("#d8c5a8"), 1.0 * s, true)

func draw_ellipse(center: Vector2, radii: Vector2, tint: Color) -> void:
	var points := PackedVector2Array()
	for i in range(24):
		var angle: float = TAU * float(i) / 24.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(points, tint)
