extends Button

var terrain_color: Color = Color("#46515c")
var mountain_style: int = 0
var tile_seed: int = 0
var climb_target: bool = false
var climb_target_safe: bool = false
var climbed_path: bool = false
var current_position: bool = false
var camp_reached: bool = false
var summit_tile: bool = false
var flag_marker: bool = false
var contact_impact: float = 0.0

func set_climbed_path(value: bool) -> void:
	climbed_path = value
	queue_redraw()

func set_current_position(value: bool) -> void:
	current_position = value
	queue_redraw()

func set_landmark_state(is_camp_reached: bool, is_summit: bool) -> void:
	camp_reached = is_camp_reached
	summit_tile = is_summit
	queue_redraw()

func set_flag_marker(value: bool) -> void:
	flag_marker = value
	queue_redraw()

func play_contact_impact() -> void:
	contact_impact = 1.0
	set_process(true)
	queue_redraw()

func _process(delta: float) -> void:
	if contact_impact <= 0.0:
		set_process(false)
		return
	contact_impact = maxf(0.0, contact_impact - delta * 4.5)
	queue_redraw()

func set_mountain_style(style: int, seed_value: int) -> void:
	mountain_style = clampi(style, 0, 3)
	tile_seed = seed_value
	queue_redraw()

func set_climb_target(value: bool, known_safe: bool = true) -> void:
	climb_target = value
	climb_target_safe = known_safe
	queue_redraw()

func _ready() -> void:
	flat = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())
	add_theme_color_override("font_color", Color("#f7f1e9"))
	add_theme_color_override("font_hover_color", Color("#ffffff"))
	add_theme_color_override("font_pressed_color", Color("#ffffff"))
	add_theme_color_override("font_outline_color", Color("#101820"))
	add_theme_constant_override("outline_size", 3)
	queue_redraw()

func set_terrain_color(value: Color) -> void:
	terrain_color = value
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_ENTER or what == NOTIFICATION_MOUSE_EXIT or what == NOTIFICATION_FOCUS_ENTER or what == NOTIFICATION_FOCUS_EXIT:
		queue_redraw()

func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 8.0 or h < 8.0:
		return
	# Kaya cizimini butonun merkezine dogru %14 kucult: dokunma alani
	# ayni kalir, fakat arka plandaki dag duvari daha genis gorunur.
	# Tutamaklar artik buyuk kare plakalar gibi degil, dag yuzeyine
	# gomulu kucuk kaya cikintilari gibi gorunur. Butonun dokunma alani
	# ayni kalir; yalnizca cizilen kaya izi kuculur.
	draw_set_transform(Vector2(w * 0.15, h * 0.15), 0.0, Vector2(0.70, 0.70))
	var seed_offset: float = float(tile_seed % 5) * 0.025
	var dark := terrain_color.darkened(0.58)
	var lit := terrain_color.lightened(0.30)

	# Her hucre artik buyuk bir kaya plakasi degil; ana dag yuzeyine
	# oturan kucuk bir tutamak ve altindaki dogal golgedir.
	var core := PackedVector2Array([
		Vector2(w * (0.23 + seed_offset), h * 0.43),
		Vector2(w * 0.34, h * 0.22),
		Vector2(w * 0.57, h * 0.17),
		Vector2(w * 0.77, h * 0.34),
		Vector2(w * 0.73, h * 0.62),
		Vector2(w * 0.51, h * 0.72),
		Vector2(w * 0.29, h * 0.63)
	])
	var core_shadow := PackedVector2Array()
	for point in core:
		core_shadow.append(point + Vector2(0.0, h * 0.10))
	_draw_validated_polygon(core_shadow, Color("#050a10", 0.58))
	# Tutamak plakasi arka dagdan net ayrilsin: koyu govde, belirgin
	# dis kontur ve isiga bakan ust yuzey. Butonun dokunma alani degismez.
	_draw_validated_polygon(core, Color(dark.r, dark.g, dark.b, 0.78))
	draw_polyline(core, Color("#111a22", 0.94), 1.8, true)
	# Alt kenardaki ince soguk yansima, tutamagi ana kaya yuzeyinden ayirir.
	draw_polyline(PackedVector2Array([Vector2(w * 0.29, h * 0.63), Vector2(w * 0.51, h * 0.72), Vector2(w * 0.73, h * 0.62)]), Color("#b6c6d0", 0.22), 1.0, true)
	_draw_validated_polygon(PackedVector2Array([
		Vector2(w * 0.28, h * 0.42), Vector2(w * 0.38, h * 0.26),
		Vector2(w * 0.57, h * 0.21), Vector2(w * 0.69, h * 0.36),
		Vector2(w * 0.51, h * 0.49), Vector2(w * 0.34, h * 0.57)
	]), Color(lit.r, lit.g, lit.b, 0.34))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.28, h * 0.42), Vector2(w * 0.38, h * 0.26),
		Vector2(w * 0.57, h * 0.21), Vector2(w * 0.69, h * 0.36)
	]), Color("#e4c4a8", 0.52), 1.2, true)

	# Extra chipped ledge planes give each foothold a more physical, climbable profile.
	_draw_validated_polygon(PackedVector2Array([
		Vector2(w * 0.34, h * 0.29), Vector2(w * 0.48, h * 0.20),
		Vector2(w * 0.66, h * 0.31), Vector2(w * 0.59, h * 0.38),
		Vector2(w * 0.43, h * 0.36)
	]), Color(lit.r, lit.g, lit.b, 0.22))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.30, h * 0.61), Vector2(w * 0.43, h * 0.68),
		Vector2(w * 0.60, h * 0.66), Vector2(w * 0.72, h * 0.57)
	]), Color("#0b141b", 0.58), 1.1, true)
	# Tiny steel piton heads and worn grip scratches make the rock holds readable.
	for bolt in range(2):
		var bolt_pos := Vector2(w * (0.39 + float(bolt) * 0.22), h * (0.405 + float(bolt % 2) * 0.035))
		draw_circle(bolt_pos + Vector2(0.0, 1.0), 2.2, Color("#111a21", 0.82))
		draw_circle(bolt_pos, 1.7, Color("#aebdc4", 0.92))
		draw_circle(bolt_pos + Vector2(-0.45, -0.45), 0.55, Color("#f1f4e9", 0.96))
		draw_line(bolt_pos + Vector2(-1.0, 0.0), bolt_pos + Vector2(1.0, 0.0), Color("#52616a", 0.92), 0.7, true)
	for scratch in range(3):
		var scratch_x: float = w * (0.36 + float((tile_seed + scratch * 5) % 19) * 0.012)
		var scratch_y: float = h * (0.54 + float(scratch % 2) * 0.035)
		draw_line(Vector2(scratch_x, scratch_y), Vector2(scratch_x + w * 0.035, scratch_y - h * 0.012), Color("#d6c3a9", 0.32), 0.9, true)
	# A short lower-face shadow anchors the hold to the cliff instead of making it float.
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.25, h * 0.67), Vector2(w * 0.48, h * 0.75),
		Vector2(w * 0.72, h * 0.65), Vector2(w * 0.65, h * 0.72),
		Vector2(w * 0.46, h * 0.80), Vector2(w * 0.31, h * 0.73)
	]), Color(dark.r, dark.g, dark.b, 0.22))

	# A clearer warm-lit rim separates each handhold from the mountain face.
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.28, h * 0.42), Vector2(w * 0.38, h * 0.26),
		Vector2(w * 0.57, h * 0.21), Vector2(w * 0.69, h * 0.36)
	]), Color("#d5e0bd", 0.42), 1.8, true)
	# Fine ledge strata and tiny grit give the foothold a carved-rock finish.
	for stratum in range(2):
		var stratum_y: float = h * (0.535 + float(stratum) * 0.045)
		draw_line(Vector2(w * (0.34 + float(stratum) * 0.025), stratum_y), Vector2(w * (0.47 + float(stratum) * 0.035), stratum_y + h * 0.012), Color("#c2cbb4", 0.24), 0.9, true)
	for grit in range(5):
		var grit_x: float = w * (0.31 + float((tile_seed * 7 + grit * 9) % 38) / 100.0)
		var grit_y: float = h * (0.30 + float((tile_seed * 3 + grit * 11) % 42) / 100.0)
		draw_circle(Vector2(grit_x, grit_y), 0.65 + float(grit % 2) * 0.35, Color("#d8d1bd", 0.38))

	# Tohuma bagli mineral benekleri her kaya tutamagina kucuk farklilik katar.
	for fleck in range(4):
		var fleck_x: float = w * (0.34 + float((tile_seed * 3 + fleck * 7) % 29) / 100.0)
		var fleck_y: float = h * (0.34 + float((tile_seed + fleck * 5) % 23) / 100.0)
		draw_circle(Vector2(fleck_x, fleck_y), 0.8 + float(fleck % 2) * 0.45, Color("#d4c1ad", 0.24))

	# Iki kisa kaya kirigi, hucre siniri cizmeden tutunma hissi verir.
	var crack_x: float = w * (0.42 + seed_offset)
	draw_line(Vector2(crack_x, h * 0.30), Vector2(crack_x - w * 0.07, h * 0.49), Color(dark.r, dark.g, dark.b, 0.55), 1.0, true)
	draw_line(Vector2(crack_x - w * 0.07, h * 0.49), Vector2(crack_x + w * 0.015, h * 0.62), Color(dark.r, dark.g, dark.b, 0.48), 0.9, true)

	# Uc farkli boyutta cikinti: dagcinin el ve bot tutunma noktasi.
	var hold_tint: Color = terrain_color.lightened(0.38)
	var hold_shadow: Color = terrain_color.darkened(0.72)
	var hold_shift: float = float(tile_seed % 3) * 0.025
	var holds: Array[Vector2] = [
		Vector2(w * (0.27 + hold_shift), h * 0.62),
		Vector2(w * (0.69 - hold_shift), h * 0.57),
		Vector2(w * 0.48, h * 0.78)
	]
	for i in range(holds.size()):
		var point: Vector2 = holds[i] + Vector2(0.0, contact_impact * 1.8)
		var half_width: float = w * (0.085 + float((tile_seed + i) % 2) * 0.018)
		var lip := PackedVector2Array([
			point + Vector2(-half_width, h * 0.018),
			point + Vector2(-half_width * 0.62, -h * 0.035),
			point + Vector2(half_width * 0.60, -h * 0.032),
			point + Vector2(half_width, h * 0.018),
			point + Vector2(half_width * 0.72, h * 0.075),
			point + Vector2(-half_width * 0.78, h * 0.075)
		])
		var underside := PackedVector2Array([
			point + Vector2(-half_width, h * 0.018),
			point + Vector2(half_width, h * 0.018),
			point + Vector2(half_width * 1.10, h * 0.10),
			point + Vector2(-half_width * 0.78, h * 0.10)
		])
		_draw_validated_polygon(underside, hold_shadow)
		_draw_validated_polygon(lip, terrain_color.darkened(0.20))
		draw_line(point + Vector2(-half_width * 0.62, -h * 0.035), point + Vector2(half_width * 0.60, -h * 0.032), hold_tint, 1.5, true)
		if mountain_style >= 2:
			var frost_alpha: float = 0.48 if mountain_style == 2 else 0.70
			draw_line(point + Vector2(-half_width * 0.52, -h * 0.026), point + Vector2(half_width * 0.48, -h * 0.024), Color("#effaff", frost_alpha), 1.0, true)
		else:
			draw_circle(point + Vector2(-half_width * 0.35, -h * 0.025), 1.2, Color("#8b9869", 0.38))

	# Tutamak kenarlarinda kucuk mineral yansimalari: her kaya tohumuna gore dagilir.
	for glint in range(3):
		var glint_x: float = w * (0.36 + float((tile_seed * 5 + glint * 11) % 25) / 100.0)
		var glint_y: float = h * (0.39 + float((tile_seed * 2 + glint * 7) % 18) / 100.0)
		draw_line(Vector2(glint_x, glint_y), Vector2(glint_x + w * 0.035, glint_y - h * 0.025), Color("#f1d8bd", 0.28), 0.8, true)

	# Yuksek bolgelerde tutamaklarin altina dusen soguk golge derinlik hissini artirir.
	if mountain_style >= 2:
		var ice_shadow := PackedVector2Array([
			Vector2(w * 0.30, h * 0.66), Vector2(w * 0.50, h * 0.75),
			Vector2(w * 0.70, h * 0.63), Vector2(w * 0.63, h * 0.72),
			Vector2(w * 0.48, h * 0.80), Vector2(w * 0.35, h * 0.73)
		])
		_draw_validated_polygon(ice_shadow, Color("#102b3b", 0.22 if mountain_style == 2 else 0.34))

	# Kayalarin ust kenarlarinda, bolgeye gore degisen ince kar/buz birikimi.
	# Her tutamak ayni gorunmesin diye konumlar hucre tohumundan turetilir.
	if mountain_style >= 1:
		var frost_tint: Color = Color("#d9e8ef", 0.30) if mountain_style == 1 else Color("#e8f8ff", 0.58)
		var frost_shift: float = float(tile_seed % 4) * 0.035
		# Kar kaplamasinin dis siniri basit ve saat yonunde bir poligon
		# olarak cizilir; icteki kirik hat ayri bir cizgiye tasinir.
		_draw_validated_polygon(PackedVector2Array([
			Vector2(w * (0.31 + frost_shift), h * 0.285),
			Vector2(w * 0.39, h * 0.235),
			Vector2(w * (0.54 + frost_shift * 0.4), h * 0.225),
			Vector2(w * 0.62, h * 0.285),
			Vector2(w * 0.40, h * 0.285)
		]), frost_tint)
		draw_line(Vector2(w * 0.62, h * 0.285), Vector2(w * 0.52, h * 0.265), Color(frost_tint.r, frost_tint.g, frost_tint.b, 0.72), 0.8, true)
		if mountain_style >= 2 and tile_seed % 3 != 1:
			var ice_glint: Color = Color("#f4fcff", 0.66) if mountain_style == 3 else Color("#d9f2fb", 0.48)
			draw_polyline(PackedVector2Array([
				Vector2(w * (0.35 + frost_shift), h * 0.31),
				Vector2(w * 0.43, h * 0.275),
				Vector2(w * 0.52, h * 0.285)
			]), ice_glint, 1.2, true)
		if mountain_style == 3 and tile_seed % 4 == 0:
			_draw_validated_polygon(PackedVector2Array([
				Vector2(w * 0.67, h * 0.57), Vector2(w * 0.75, h * 0.59),
				Vector2(w * 0.72, h * 0.68), Vector2(w * 0.65, h * 0.65)
			]), Color("#8bd5ee", 0.34))

	# Yuksek daglarda kar tutan ust kenarlara, kaya dokusunu kapatmayan ince buz pariltilari ekle.
	if mountain_style >= 2 and tile_seed % 2 == 0:
		var ridge_glint := Color("#d9f5ff", 0.42 if mountain_style == 2 else 0.58)
		draw_line(Vector2(w * 0.33, h * 0.36), Vector2(w * 0.43, h * 0.32), ridge_glint, 1.0, true)
		draw_line(Vector2(w * 0.57, h * 0.31), Vector2(w * 0.66, h * 0.37), ridge_glint, 1.0, true)

	# Daha once gecilen tutamaklar, kucuk bot izleri ve kesik rota cizgisiyle isaretlenir.
	if climbed_path:
		draw_line(Vector2(w * 0.30, h * 0.68), Vector2(w * 0.38, h * 0.72), Color("#f0c8a8", 0.46), 1.3, true)
		draw_circle(Vector2(w * 0.30, h * 0.68), 2.0, Color("#f0c8a8", 0.92))
		draw_circle(Vector2(w * 0.38, h * 0.72), 1.6, Color("#f0c8a8", 0.82))

	# Gecilmis rotada botun kayaya surtunme izleri; rota hissini guclendirir.
	if climbed_path:
		for scuff in range(3):
			var scuff_x: float = w * (0.43 + float(scuff) * 0.045)
			var scuff_y: float = h * (0.57 + float(scuff % 2) * 0.025)
			draw_line(Vector2(scuff_x, scuff_y), Vector2(scuff_x + w * 0.025, scuff_y + h * 0.012), Color("#f4d8c0", 0.38), 1.0, true)

	# Kamp ve zirve, normal tutamaklardan farkli bir rozetle okunur.
	if camp_reached:
		var camp_center := Vector2(w * 0.50, h * 0.48)
		draw_circle(camp_center, minf(w, h) * 0.30, Color("#18251f", 0.88))
		draw_arc(camp_center, minf(w, h) * 0.36, 0.0, TAU, 28, Color("#f2c078", 0.98), 2.8, true)
		draw_line(camp_center + Vector2(-w * 0.12, h * 0.10), camp_center + Vector2(0.0, -h * 0.13), Color("#f7e5c3", 0.98), 2.2, true)
		draw_line(camp_center + Vector2(0.0, -h * 0.13), camp_center + Vector2(w * 0.12, h * 0.10), Color("#f7e5c3", 0.98), 2.2, true)
		draw_line(camp_center + Vector2(w * 0.12, h * 0.10), camp_center + Vector2(-w * 0.12, h * 0.10), Color("#f7e5c3", 0.98), 2.2, true)
	if summit_tile:
		var summit_center := Vector2(w * 0.50, h * 0.48)
		# Zirveye yaklasildigini gosteren sicak isik ve kaya tacı.
		draw_circle(summit_center, minf(w, h) * 0.43, Color("#ffbd72", 0.12))
		draw_arc(summit_center, minf(w, h) * 0.47, -PI * 0.92, PI * 0.92, 36, Color("#ffe0a1", 0.66), 1.8, true)
		draw_circle(summit_center, minf(w, h) * 0.32, Color("#32171d", 0.94))
		draw_arc(summit_center, minf(w, h) * 0.39, 0.0, TAU, 32, Color("#ffcf75", 1.0), 3.2, true)
		draw_line(summit_center + Vector2(0.0, h * 0.13), summit_center + Vector2(0.0, -h * 0.15), Color("#fff1d1", 1.0), 2.4, true)
		draw_line(summit_center + Vector2(0.0, -h * 0.14), summit_center + Vector2(w * 0.14, -h * 0.07), Color("#fff1d1", 1.0), 2.4, true)
		draw_line(summit_center + Vector2(w * 0.14, -h * 0.07), summit_center + Vector2(0.0, 0.0), Color("#fff1d1", 1.0), 2.4, true)

	# Tehlikeli kayanin cevresindeki ince catlaklar patlamanin kaya yuzeyine etkisini gosterir.
	if text == "✹":
		for fracture in range(6):
			var fracture_angle: float = TAU * float(fracture) / 6.0 + float(tile_seed % 5) * 0.11
			var fracture_start := Vector2(w * 0.50, h * 0.47) + Vector2(cos(fracture_angle), sin(fracture_angle)) * minf(w, h) * 0.29
			var fracture_end := fracture_start + Vector2(cos(fracture_angle + 0.18), sin(fracture_angle + 0.18)) * minf(w, h) * 0.09
			draw_line(fracture_start, fracture_end, Color("#ffb18b", 0.68), 1.2, true)

	# Patlamis mayin, isaret bayragindan ayri bir tehlike amblemiyle belirginlesir.
	if text == "✹":
		var blast_center := Vector2(w * 0.50, h * 0.47)
		var blast_radius: float = minf(w, h) * 0.27
		var blast_points := PackedVector2Array()
		for spike in range(16):
			var angle: float = TAU * float(spike) / 16.0 - PI * 0.5
			var radius: float = blast_radius if spike % 2 == 0 else blast_radius * 0.62
			blast_points.append(blast_center + Vector2(cos(angle), sin(angle)) * radius)
		_draw_validated_polygon(blast_points, Color("#35151c", 0.96))
		draw_polyline(blast_points, Color("#ff9b75", 1.0), 2.4, true)
		draw_circle(blast_center, blast_radius * 0.30, Color("#ffd1a3", 1.0))

	# Isaretlenmis supheli kaya, zirve bayragindan farkli kucuk bir sancakla gosterilir.
	if flag_marker:
		var flag_center := Vector2(w * 0.50, h * 0.47)
		draw_circle(flag_center, minf(w, h) * 0.25, Color("#18232c", 0.94))
		draw_arc(flag_center, minf(w, h) * 0.31, 0.0, TAU, 28, Color("#ff8585", 0.98), 2.5, true)
		draw_line(flag_center + Vector2(-w * 0.09, h * 0.14), flag_center + Vector2(-w * 0.09, -h * 0.15), Color("#fff0dc", 1.0), 2.2, true)
		_draw_validated_polygon(PackedVector2Array([flag_center + Vector2(-w * 0.08, -h * 0.14), flag_center + Vector2(w * 0.13, -h * 0.08), flag_center + Vector2(-w * 0.08, -h * 0.01)]), Color("#ff7777", 1.0))

	# Uzerinde durulan kaya, diger ipuclarindan bagimsiz sicak bir pariltiyla vurgulanir.
	if current_position:
		var footing_center := Vector2(w * 0.50, h * 0.48)
		draw_circle(footing_center, minf(w, h) * 0.43, Color("#f0a45f", 0.10))
		draw_arc(footing_center, minf(w, h) * 0.45, -PI * 0.88, PI * 0.88, 32, Color("#ffd18a", 0.76), 1.5, true)

	# Oyuncunun mevcut konumu, secilebilir hedeflerden farkli olarak
	# cift halkali kirmizi-altin bir isaretle daima ayirt edilir.
	if current_position:
		# Oyuncunun bastigi kaya uzerinde ezilmis kar ve bot tabani izi.
		var boot_mark := Vector2(w * 0.50, h * 0.48)
		draw_ellipse(boot_mark + Vector2(-w * 0.10, h * 0.10), Vector2(w * 0.075, h * 0.035), Color("#d8e5e9", 0.20))
		draw_ellipse(boot_mark + Vector2(w * 0.10, h * 0.10), Vector2(w * 0.075, h * 0.035), Color("#d8e5e9", 0.20))
		for snow_spark in range(4):
			var spark_angle: float = TAU * float(snow_spark) / 4.0 + float(tile_seed % 7) * 0.08
			var spark_pos := boot_mark + Vector2(cos(spark_angle) * w * 0.34, sin(spark_angle) * h * 0.32)
			draw_line(spark_pos + Vector2(-1.5, 0.0), spark_pos + Vector2(1.5, 0.0), Color("#fff0c8", 0.68), 0.8, true)
			draw_line(spark_pos + Vector2(0.0, -1.5), spark_pos + Vector2(0.0, 1.5), Color("#fff0c8", 0.68), 0.8, true)
		var marker_center := Vector2(w * 0.50, h * 0.48)
		draw_circle(marker_center, minf(w, h) * 0.19, Color("#0b1118", 0.92))
		draw_arc(marker_center, minf(w, h) * 0.34, 0.0, TAU, 32, Color("#f2c078", 0.98), 3.0, true)
		draw_arc(marker_center, minf(w, h) * 0.25, 0.0, TAU, 32, Color("#d94a52", 0.98), 2.2, true)
		draw_circle(marker_center, minf(w, h) * 0.075, Color("#f2c078", 0.96))

	# Kesfedilmis guvenli taslarin sifir komsuluk ipucu daha okunakli bir isaret alir.
	if text == "0" and not current_position:
		var clear_center := Vector2(w * 0.50, h * 0.48)
		draw_arc(clear_center, minf(w, h) * 0.31, 0.0, TAU, 28, Color("#9fe7d0", 0.82), 1.8, true)
		draw_circle(clear_center, 2.0, Color("#d8fff0", 0.96))

	# Secim halkasi yalnizca kullanici hucreye geldiginde belirir.
	if is_hovered() or has_focus():
		draw_arc(Vector2(w * 0.5, h * 0.49), minf(w, h) * 0.43, 0.08, TAU - 0.08, 24, Color("#f2b0b4", 0.92), 1.8, true)
		draw_arc(Vector2(w * 0.5, h * 0.49), minf(w, h) * 0.36, PI * 0.12, PI * 0.88, 16, Color("#fff0e8", 0.46), 1.0, true)
	if climb_target:
		# Altin: siradaki bilinmeyen tutamak. Mint: daha once guvenli oldugu gorulmus tutamak.
		var target_color: Color = Color("#8fe0bd", 0.98) if climb_target_safe else Color("#ffd477", 0.98)
		var target_core: Color = Color("#c8ffe5", 0.92) if climb_target_safe else Color("#fff0bd", 0.96)
		draw_arc(Vector2(w * 0.5, h * 0.49), minf(w, h) * 0.40, 0.0, TAU, 24, target_color, 2.8, true)
		draw_circle(Vector2(w * 0.5, h * 0.49), 2.5, target_core)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
func draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	# Polygon noktalarında ilk noktayı ikinci kez ekleme; kapalı şekil
	# draw_colored_polygon tarafından zaten kapatılır. Yinelenen uç nokta
	# Godot'un triangulation uyarılarına yol açabiliyor.
	for i in range(24):
		var angle: float = TAU * float(i) / 24.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	_draw_validated_polygon(points, color)


func _draw_validated_polygon(points: PackedVector2Array, color: Color) -> void:
	var triangles: PackedInt32Array = Geometry2D.triangulate_polygon(points)
	if triangles.is_empty():
		push_error("TERRAIN_TILE invalid polygon: %s" % [points])
		return
	draw_colored_polygon(points, color)
