extends Control

var mountain_style: int = 0
var ambience_time: float = 0.0
var ambience_redraw_accumulator: float = 0.0

func set_mountain_style(style: int) -> void:
	mountain_style = clampi(style, 0, 3)
	queue_redraw()

func _palette() -> Dictionary:
	match mountain_style:
		0:
			return {"sky": Color("#101a1b"), "glow": Color("#8fbf83", 0.13), "far": Color("#29483b"), "near": Color("#172d26"), "ridge": Color("#9fc18a", 0.16), "peak": Color("#e0e8d7")}
		1:
			return {"sky": Color("#0c121d"), "glow": Color("#6b3448", 0.15), "far": Color("#202b39"), "near": Color("#101925"), "ridge": Color("#8394a8", 0.12), "peak": Color("#b8c5d4")}
		2:
			return {"sky": Color("#101c2b"), "glow": Color("#a8d9ef", 0.14), "far": Color("#344958"), "near": Color("#192b38"), "ridge": Color("#d8edf5", 0.18), "peak": Color("#f0fbff")}
		_:
			return {"sky": Color("#091725"), "glow": Color("#65b8d8", 0.18), "far": Color("#263f52"), "near": Color("#102638"), "ridge": Color("#9eddf2", 0.20), "peak": Color("#e2f8ff")}

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	set_process(true)

func _process(delta: float) -> void:
	ambience_time += delta
	ambience_redraw_accumulator += delta
	if ambience_redraw_accumulator >= 0.08:
		ambience_redraw_accumulator = 0.0
		queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()

func _draw_cliff_facet(points: PackedVector2Array, tint: Color) -> void:
	if points.size() < 3:
		return
	_draw_safe_polygon(points, tint)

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
	var w := size.x
	var h := size.y
	var palette := _palette()
	draw_rect(Rect2(Vector2.ZERO, size), palette["sky"])
	draw_circle(Vector2(w * 0.78, h * 0.34), h * 0.48, palette["glow"])
	# Uzak gökyüzünde dağın mevsimine göre değişen yumuşak ışık.
	draw_circle(Vector2(w * 0.78, h * 0.34), h * 0.19, Color(palette["peak"].r, palette["peak"].g, palette["peak"].b, 0.035))
	# Faint dawn rays spread from the valley glow across the distant green ridges.
	if mountain_style == 0:
		for ray in range(2):
			var ray_start_x: float = w * (0.72 + float(ray) * 0.045)
			var ray_end_x: float = w * (0.10 + float(ray) * 0.20)
			var ray_alpha: float = 0.010 if ray % 2 == 0 else 0.007
			_draw_safe_polygon(PackedVector2Array([
				Vector2(ray_start_x, h * 0.20),
				Vector2(ray_start_x + w * 0.025, h * 0.20),
				Vector2(ray_end_x + w * 0.075, h * 0.67),
				Vector2(ray_end_x, h * 0.67)
			]), Color("#d8edc7", ray_alpha))
		# A soft green horizon glow separates the forest silhouette from the sky.
		draw_circle(Vector2(w * 0.50, h * 0.61), w * 0.34, Color("#a9cf91", 0.035))
	# Broad, translucent alpine cloud bands soften the sky and add distance.
	# The clouds remain above the ridge line and never cover the playable mountain.
	for cloud in range(5):
		var cloud_x: float = w * (0.08 + float(cloud) * 0.205) + sin(ambience_time * 0.035 + float(cloud) * 0.9) * w * 0.012
		var cloud_y: float = h * (0.20 + float(cloud % 3) * 0.085)
		var cloud_width: float = w * (0.075 + float(cloud % 2) * 0.025)
		var cloud_tint: Color = Color("#b8d0bd", 0.055) if mountain_style == 0 else Color("#c5d6e2", 0.045)
		draw_circle(Vector2(cloud_x, cloud_y), cloud_width, cloud_tint)
		draw_circle(Vector2(cloud_x + cloud_width * 0.62, cloud_y + h * 0.008), cloud_width * 0.72, cloud_tint)
		draw_circle(Vector2(cloud_x - cloud_width * 0.58, cloud_y + h * 0.012), cloud_width * 0.64, cloud_tint)
		draw_line(Vector2(cloud_x - cloud_width * 0.72, cloud_y + h * 0.025), Vector2(cloud_x + cloud_width * 1.12, cloud_y + h * 0.025), Color(cloud_tint.r, cloud_tint.g, cloud_tint.b, 0.7), 1.2, true)
	# Tiny distant birds cross the open sky in loose alpine formations.
	for bird in range(4):
		var bird_x: float = fposmod(w * (0.25 + float(bird) * 0.105) + ambience_time * (2.0 + float(bird % 2) * 0.7), w * 0.92)
		var bird_y: float = h * (0.285 + float(bird % 2) * 0.045)
		var wing: float = w * 0.009
		var bird_color: Color = Color("#d8e5d2", 0.58) if mountain_style == 0 else Color("#d7e3ee", 0.50)
		draw_polyline(PackedVector2Array([
			Vector2(bird_x - wing, bird_y), Vector2(bird_x, bird_y - h * 0.006),
			Vector2(bird_x + wing, bird_y)
		]), bird_color, 1.1, true)

	# A low alpine sunrise adds a clear focal light behind the distant peaks.
	# Layered translucent halos keep it atmospheric rather than a flat bright disc.
	var sun_center := Vector2(w * 0.79, h * 0.335)
	var sun_color: Color = Color("#f0d8a2") if mountain_style == 0 else Color("#d5e2ef")
	draw_circle(sun_center, h * 0.105, Color(sun_color.r, sun_color.g, sun_color.b, 0.025))
	draw_circle(sun_center, h * 0.068, Color(sun_color.r, sun_color.g, sun_color.b, 0.045))
	draw_circle(sun_center, h * 0.032, Color(sun_color.r, sun_color.g, sun_color.b, 0.11))
	# A slim crescent-like rim suggests the sun through high mountain haze.
	draw_arc(sun_center, h * 0.040, PI * 1.08, PI * 1.92, 32, Color(sun_color.r, sun_color.g, sun_color.b, 0.24), 1.5, true)
	# Fine high-altitude cloud wisps catch the same warm light.
	for wisp in range(4):
		var wisp_x: float = w * (0.57 + float(wisp) * 0.075)
		var wisp_y: float = h * (0.245 + float(wisp % 2) * 0.035)
		var wisp_len: float = w * (0.045 + float(wisp % 3) * 0.012)
		draw_line(Vector2(wisp_x, wisp_y), Vector2(wisp_x + wisp_len, wisp_y - h * 0.004), Color(sun_color.r, sun_color.g, sun_color.b, 0.12), 1.3, true)

	# Slow, translucent sunbeams shift behind the distant ridgelines.
	# They stay in the sky layer, so the playable cliff remains unobscured.
	var beam_cycle: float = 0.5 + 0.5 * sin(ambience_time * 0.075)
	var beam_tint: Color = Color("#f3e5bd") if mountain_style == 0 else Color("#d8e8f3")
	for beam in range(2):
		var beam_phase: float = sin(ambience_time * 0.045 + float(beam) * 1.25)
		var beam_top_x: float = w * (0.70 + float(beam) * 0.035) + beam_phase * w * 0.012
		var beam_bottom_x: float = w * (0.38 + float(beam) * 0.105) + beam_phase * w * 0.025
		var beam_width: float = w * (0.018 + float(beam % 2) * 0.012)
		var beam_alpha: float = (0.004 + beam_cycle * 0.005) if mountain_style == 0 else (0.003 + beam_cycle * 0.004)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(beam_top_x, h * 0.205),
			Vector2(beam_top_x + beam_width, h * 0.205),
			Vector2(beam_bottom_x + beam_width * 1.8, h * 0.565),
			Vector2(beam_bottom_x, h * 0.565)
		]), Color(beam_tint.r, beam_tint.g, beam_tint.b, beam_alpha))

	for i in range(24):
		var x := fmod(float(i * 149 + 31), maxf(w, 1.0))
		var y := fmod(float(i * 83 + 17), maxf(h * 0.60, 1.0))
		draw_circle(Vector2(x, y), 1.0 if i % 4 == 0 else 0.55, Color(0.75, 0.82, 0.89, 0.28))
	var far := PackedVector2Array([
		Vector2(0, h * 0.76), Vector2(w * 0.12, h * 0.48),
		Vector2(w * 0.23, h * 0.65), Vector2(w * 0.40, h * 0.37),
		Vector2(w * 0.54, h * 0.67), Vector2(w * 0.72, h * 0.42),
		Vector2(w * 0.88, h * 0.66), Vector2(w, h * 0.51),
		Vector2(w, h), Vector2(0, h)
	])
	_draw_safe_polygon(far, palette["far"])
	# Uzak siluetin arkasina keskin alp zirveleri ekle; katmanlar dagi daha
	# genis ve yuksek gosterirken oynanabilir kaya duvarini kapatmaz.
	var peak_left := PackedVector2Array([
		Vector2(w * 0.055, h * 0.57), Vector2(w * 0.17, h * 0.245),
		Vector2(w * 0.285, h * 0.57), Vector2(w * 0.23, h * 0.52),
		Vector2(w * 0.17, h * 0.555), Vector2(w * 0.12, h * 0.50)
	])
	var peak_center := PackedVector2Array([
		Vector2(w * 0.30, h * 0.56), Vector2(w * 0.485, h * 0.12),
		Vector2(w * 0.665, h * 0.57), Vector2(w * 0.585, h * 0.49),
		Vector2(w * 0.49, h * 0.535), Vector2(w * 0.405, h * 0.48)
	])
	var peak_right := PackedVector2Array([
		Vector2(w * 0.65, h * 0.58), Vector2(w * 0.79, h * 0.265),
		Vector2(w * 0.94, h * 0.58), Vector2(w * 0.87, h * 0.51),
		Vector2(w * 0.79, h * 0.55), Vector2(w * 0.72, h * 0.50)
	])
	var peak_tone: Color = palette["far"].lightened(0.16)
	_draw_safe_polygon(peak_left, peak_tone)
	_draw_safe_polygon(peak_center, palette["far"].lightened(0.24))
	_draw_safe_polygon(peak_right, peak_tone.darkened(0.08))
	# Zirvelerin golgeli yuzleri derinlik verir; kar cizgileri soguk daglarda belirginlesir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.17, h * 0.245), Vector2(w * 0.285, h * 0.57),
		Vector2(w * 0.205, h * 0.49), Vector2(w * 0.17, h * 0.555)
	]), palette["near"].lightened(0.10))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.485, h * 0.12), Vector2(w * 0.665, h * 0.57),
		Vector2(w * 0.565, h * 0.49), Vector2(w * 0.49, h * 0.535)
	]), palette["near"].lightened(0.12))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(w * 0.79, h * 0.265), Vector2(w * 0.94, h * 0.58),
		Vector2(w * 0.865, h * 0.50), Vector2(w * 0.79, h * 0.55)
	]), palette["near"].lightened(0.08))
	if mountain_style >= 2:
		var snow_tone: Color = palette["peak"]
		_draw_safe_polygon(PackedVector2Array([
			Vector2(w * 0.17, h * 0.245), Vector2(w * 0.135, h * 0.355),
			Vector2(w * 0.17, h * 0.33), Vector2(w * 0.195, h * 0.36),
			Vector2(w * 0.215, h * 0.32)
		]), snow_tone)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(w * 0.485, h * 0.12), Vector2(w * 0.435, h * 0.275),
			Vector2(w * 0.485, h * 0.235), Vector2(w * 0.525, h * 0.28),
			Vector2(w * 0.555, h * 0.255)
		]), snow_tone)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(w * 0.79, h * 0.265), Vector2(w * 0.75, h * 0.36),
			Vector2(w * 0.79, h * 0.335), Vector2(w * 0.825, h * 0.37),
			Vector2(w * 0.85, h * 0.345)
		]), snow_tone)
		draw_line(Vector2(w * 0.135, h * 0.36), Vector2(w * 0.17, h * 0.33), Color("#ffffff", 0.58), 1.8, true)
		draw_line(Vector2(w * 0.44, h * 0.28), Vector2(w * 0.485, h * 0.235), Color("#ffffff", 0.62), 2.0, true)
		draw_line(Vector2(w * 0.755, h * 0.365), Vector2(w * 0.79, h * 0.335), Color("#ffffff", 0.55), 1.7, true)
	# Uzak zirvelerin onune binen buz oluklari ve kaya sirtlari,
	# ana dagin arkasinda buyuk bir alp siradag silueti olusturur.
	var left_gully := PackedVector2Array([
		Vector2(w * 0.17, h * 0.30), Vector2(w * 0.205, h * 0.49),
		Vector2(w * 0.255, h * 0.59), Vector2(w * 0.225, h * 0.56),
		Vector2(w * 0.185, h * 0.43)
	])
	var center_gully := PackedVector2Array([
		Vector2(w * 0.485, h * 0.16), Vector2(w * 0.535, h * 0.35),
		Vector2(w * 0.615, h * 0.57), Vector2(w * 0.565, h * 0.51),
		Vector2(w * 0.515, h * 0.36)
	])
	var right_gully := PackedVector2Array([
		Vector2(w * 0.79, h * 0.30), Vector2(w * 0.835, h * 0.46),
		Vector2(w * 0.91, h * 0.58), Vector2(w * 0.86, h * 0.53),
		Vector2(w * 0.815, h * 0.42)
	])
	_draw_safe_polygon(left_gully, palette["near"].lightened(0.08))
	_draw_safe_polygon(center_gully, palette["near"].lightened(0.12))
	_draw_safe_polygon(right_gully, palette["near"].lightened(0.06))
	# Sirtlarin aydinlik kar kenarlari, uzaklik katmanlarini birbirinden ayirir.
	var ridge_alpha: float = 0.52 if mountain_style >= 2 else 0.24
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.145, h * 0.36), Vector2(w * 0.17, h * 0.33),
		Vector2(w * 0.205, h * 0.49), Vector2(w * 0.255, h * 0.59)
	]), Color(palette["peak"].r, palette["peak"].g, palette["peak"].b, ridge_alpha), 2.0, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.445, h * 0.28), Vector2(w * 0.485, h * 0.235),
		Vector2(w * 0.535, h * 0.35), Vector2(w * 0.615, h * 0.57)
	]), Color(palette["peak"].r, palette["peak"].g, palette["peak"].b, ridge_alpha), 2.4, true)
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.755, h * 0.365), Vector2(w * 0.79, h * 0.335),
		Vector2(w * 0.835, h * 0.46), Vector2(w * 0.91, h * 0.58)
	]), Color(palette["peak"].r, palette["peak"].g, palette["peak"].b, ridge_alpha), 1.9, true)
	# Yuksek yamaclardan asagi inen ince buzul catlaklari.
	for fissure in range(6):
		var fx: float = w * (0.30 + float(fissure) * 0.075)
		var fy: float = h * (0.49 + float(fissure % 2) * 0.035)
		draw_polyline(PackedVector2Array([
			Vector2(fx, fy), Vector2(fx + w * 0.012, fy + h * 0.035),
			Vector2(fx + w * 0.008, fy + h * 0.075)
		]), Color(palette["peak"].r, palette["peak"].g, palette["peak"].b, 0.20), 1.2, true)
	# Moving cloud shadows glide across the distant alpine faces.
	# Their low opacity adds changing depth without touching the playable mountain.
	var shadow_tone: Color = Color("#101d20", 0.075) if mountain_style == 0 else Color("#091522", 0.095)
	for shadow_band in range(3):
		var shadow_phase: float = sin(ambience_time * 0.055 + float(shadow_band) * 1.7)
		var shadow_x: float = w * (0.12 + float(shadow_band) * 0.29) + shadow_phase * w * 0.045
		var shadow_y: float = h * (0.405 + float(shadow_band % 2) * 0.075)
		var shadow_width: float = w * (0.105 + float(shadow_band % 2) * 0.035)
		var shadow_height: float = h * (0.018 + float(shadow_band % 2) * 0.008)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(shadow_x, shadow_y),
			Vector2(shadow_x + shadow_width * 0.34, shadow_y - shadow_height * 0.42),
			Vector2(shadow_x + shadow_width, shadow_y + shadow_height * 0.18),
			Vector2(shadow_x + shadow_width * 0.72, shadow_y + shadow_height),
			Vector2(shadow_x + shadow_width * 0.18, shadow_y + shadow_height * 0.72)
		]), shadow_tone)
	# Thin sunlit edges shimmer gently as the high cloud cover moves.
	var ridge_glint_alpha: float = 0.12 + 0.035 * (0.5 + 0.5 * sin(ambience_time * 0.16))
	for glint in range(3):
		var glint_x: float = w * (0.17 + float(glint) * 0.155)
		var glint_y: float = h * (0.345 + float(glint % 2) * 0.055)
		draw_line(Vector2(glint_x, glint_y), Vector2(glint_x + w * 0.035, glint_y + h * 0.012), Color(palette["peak"].r, palette["peak"].g, palette["peak"].b, ridge_glint_alpha), 1.1, true)

	# Kis ve buz temalarinda ruzgar, uzak zirvelerin karini ince spindrift bulutlariyla tasir.
	# Bu efekt yalnizca arka plan daglarinda kalir; tirmanis rotasina dokunmaz.
	if mountain_style >= 2:
		var spindrift_tone: Color = Color("#e7f5fb", 0.15) if mountain_style == 2 else Color("#b9e8f7", 0.19)
		for plume in range(3):
			var plume_phase: float = fposmod(ambience_time * (0.018 + float(plume) * 0.004) + float(plume) * 0.31, 1.0)
			var plume_origin_x: float = w * (0.17 + float(plume) * 0.31)
			var plume_origin_y: float = h * (0.245 if plume == 0 else (0.12 if plume == 1 else 0.265))
			var plume_length: float = w * (0.055 + float(plume % 2) * 0.025)
			var plume_lift: float = h * (0.012 + 0.008 * sin(ambience_time * 0.11 + float(plume)))
			var plume_x: float = plume_origin_x + plume_phase * w * 0.018
			draw_polyline(PackedVector2Array([
				Vector2(plume_x, plume_origin_y),
				Vector2(plume_x + plume_length * 0.38, plume_origin_y - plume_lift),
				Vector2(plume_x + plume_length, plume_origin_y - plume_lift * 0.72)
			]), spindrift_tone, 2.0, true)
			draw_line(Vector2(plume_x + plume_length * 0.16, plume_origin_y + h * 0.006), Vector2(plume_x + plume_length * 0.78, plume_origin_y - plume_lift * 0.28), Color(spindrift_tone.r, spindrift_tone.g, spindrift_tone.b, 0.55), 1.0, true)

	var near := PackedVector2Array([
		Vector2(0, h * 0.86), Vector2(w * 0.17, h * 0.67),
		Vector2(w * 0.31, h * 0.78), Vector2(w * 0.49, h * 0.58),
		Vector2(w * 0.65, h * 0.80), Vector2(w * 0.82, h * 0.61),
		Vector2(w, h * 0.77), Vector2(w, h), Vector2(0, h)
	])
	_draw_safe_polygon(near, palette["near"])
	# Layered alpine cliff facets: broad planes add readable depth behind the climbing grid.
	var face_light: Color = Color("#b1ca8b", 0.12) if mountain_style == 0 else Color("#c5d9e5", 0.10)
	var face_shadow: Color = Color("#081b19", 0.22) if mountain_style == 0 else Color("#071522", 0.24)
	var face_mid: Color = Color("#73956b", 0.10) if mountain_style == 0 else Color("#91aab9", 0.09)
	_draw_cliff_facet(PackedVector2Array([
		Vector2(w * 0.02, h * 0.88), Vector2(w * 0.17, h * 0.67),
		Vector2(w * 0.28, h * 0.77), Vector2(w * 0.20, h * 0.96)
	]), face_light)
	_draw_cliff_facet(PackedVector2Array([
		Vector2(w * 0.30, h * 0.80), Vector2(w * 0.49, h * 0.58),
		Vector2(w * 0.59, h * 0.76), Vector2(w * 0.48, h * 0.98)
	]), face_shadow)
	_draw_cliff_facet(PackedVector2Array([
		Vector2(w * 0.64, h * 0.80), Vector2(w * 0.82, h * 0.61),
		Vector2(w * 0.98, h * 0.79), Vector2(w * 0.91, h * 0.97)
	]), face_mid)
	# Broken sunlit ledges and narrow cracks make the foreground rock less flat.
	for ledge in range(4):
		var ledge_x: float = w * (0.08 + float(ledge) * 0.235)
		var ledge_y: float = h * (0.79 + float(ledge % 2) * 0.055)
		draw_polyline(PackedVector2Array([
			Vector2(ledge_x, ledge_y), Vector2(ledge_x + w * 0.045, ledge_y - h * 0.018),
			Vector2(ledge_x + w * 0.092, ledge_y - h * 0.006)
		]), face_light, 2.0, true)
		draw_line(Vector2(ledge_x + w * 0.052, ledge_y + h * 0.012), Vector2(ledge_x + w * 0.071, ledge_y + h * 0.044), face_shadow, 1.2, true)
	# On plandaki paralel yatay seritleri kaldir; dag etegini kirik,
	# capraz kaya sirtlariyla kurarak katmanli ama duz cizgili olmayan
	# bir alp yamaci gorunumu ver.
	for i in range(5):
		var x0: float = w * (float(i) * 0.19 - 0.04)
		var y0: float = h * (0.79 + float(i % 2) * 0.035)
		var ridge_points := PackedVector2Array([
			Vector2(x0, y0 + h * 0.075),
			Vector2(x0 + w * 0.075, y0 + h * 0.025),
			Vector2(x0 + w * 0.145, y0 - h * 0.018),
			Vector2(x0 + w * 0.205, y0 + h * 0.012)
		])
		draw_polyline(ridge_points, palette["ridge"], 5.5, true)
	for i in range(10):
		var x := w * (0.035 + float(i) * 0.105)
		var base := h * (0.88 + float(i % 3) * 0.025)
		var tree_h := h * (0.055 + float(i % 4) * 0.012)
		var forest_tone: Color = Color("#102d25") if mountain_style == 0 else Color("#0a1219")
		_draw_safe_polygon(PackedVector2Array([
			Vector2(x, base - tree_h),
			Vector2(x - tree_h * 0.32, base - tree_h * 0.34),
			Vector2(x - tree_h * 0.15, base - tree_h * 0.34),
			Vector2(x - tree_h * 0.42, base),
			Vector2(x + tree_h * 0.42, base),
			Vector2(x + tree_h * 0.15, base - tree_h * 0.34),
			Vector2(x + tree_h * 0.32, base - tree_h * 0.34)
		]), forest_tone)
	# Layered pine clusters vary in height and density along the distant valley floor.
	# This creates a continuous forest edge instead of a row of identical silhouettes.
	for grove in range(18):
		var grove_x: float = w * (0.025 + float(grove) * 0.055)
		var grove_base: float = h * (0.885 + float(grove % 4) * 0.018)
		var grove_height: float = h * (0.045 + float((grove * 3) % 5) * 0.012)
		var grove_width: float = grove_height * (0.30 + float(grove % 3) * 0.045)
		var grove_color: Color = Color("#0d2922", 0.82) if mountain_style == 0 else Color("#0b1520", 0.78)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(grove_x, grove_base - grove_height),
			Vector2(grove_x - grove_width * 0.30, grove_base - grove_height * 0.43),
			Vector2(grove_x - grove_width * 0.14, grove_base - grove_height * 0.43),
			Vector2(grove_x - grove_width * 0.48, grove_base),
			Vector2(grove_x + grove_width * 0.48, grove_base),
			Vector2(grove_x + grove_width * 0.14, grove_base - grove_height * 0.43),
			Vector2(grove_x + grove_width * 0.30, grove_base - grove_height * 0.43)
		]), grove_color)
	# Valley mist slowly drifts across the forest floor in overlapping translucent layers.
	for drift in range(6):
		var drift_phase: float = fposmod(ambience_time * (0.018 + float(drift % 3) * 0.006) + float(drift) * 0.19, 1.0)
		var drift_x: float = fposmod(float(drift) * w * 0.19 + drift_phase * w * 0.72, w * 1.12) - w * 0.06
		var drift_y: float = h * (0.755 + float(drift % 3) * 0.034)
		var drift_width: float = w * (0.045 + float(drift % 2) * 0.018)
		var drift_alpha: float = 0.025 + 0.018 * (0.5 + 0.5 * sin(ambience_time * 0.12 + float(drift)))
		var drift_color: Color = Color("#d8e7cf", drift_alpha) if mountain_style == 0 else Color("#d5e3ec", drift_alpha * 0.85)
		draw_circle(Vector2(drift_x, drift_y), drift_width, drift_color)
		draw_circle(Vector2(drift_x + drift_width * 0.72, drift_y - h * 0.006), drift_width * 0.72, drift_color)
	# Long, low mist ribbons sit in front of the distant tree line.
	for ribbon in range(4):
		var ribbon_y: float = h * (0.765 + float(ribbon) * 0.035)
		var ribbon_x: float = w * (0.10 + float(ribbon % 2) * 0.22)
		var ribbon_width: float = w * (0.18 + float(ribbon % 2) * 0.04)
		var mist_tint: Color = Color("#c8d9c2", 0.035) if mountain_style == 0 else Color("#c8d7e3", 0.03)
		draw_line(Vector2(ribbon_x, ribbon_y), Vector2(ribbon_x + ribbon_width, ribbon_y - h * 0.006), mist_tint, h * 0.012, true)

	# Low valley mist creates depth between the distant green forest and cliff.
	if mountain_style == 0:
		for mist in range(5):
			var mist_x: float = w * (0.12 + float(mist) * 0.18)
			var mist_y: float = h * (0.735 + float(mist % 2) * 0.045)
			draw_circle(Vector2(mist_x, mist_y), w * 0.055, Color("#b7d0b0", 0.045))
			draw_circle(Vector2(mist_x + w * 0.028, mist_y + h * 0.012), w * 0.038, Color("#d2e2c9", 0.035))
