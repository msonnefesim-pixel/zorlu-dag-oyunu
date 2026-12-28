extends Control

const Progression = preload("res://scripts/progression.gd")
const Save = preload("res://scripts/local_save.gd")
const LEVEL_SCENE: PackedScene = preload("res://scenes/level_select.tscn")
const VersionBadge = preload("res://scripts/version_badge.gd")

var completed_levels: Array[int] = []
var mountain_buttons: Array[Button] = []
var current_level_id: int = 0
var animation_time: float = 0.0

var redraw_accumulator: float = 0.0
var unlock_notice: Label

func _process(delta: float) -> void:
	# Animasyon saati her karede ilerler; yalnızca pahalı arka plan çizimi
	# 20 FPS ile sınırlandırılır. Böylece oyun mantığı/testler kare hızından etkilenmez.
	animation_time = fmod(animation_time + delta, TAU)
	redraw_accumulator += delta
	if redraw_accumulator < 0.05:
		return
	redraw_accumulator = fmod(redraw_accumulator, 0.05)
	queue_redraw()

func _ready() -> void:
	_build_screen()
	VersionBadge.add_to(self)

func _draw_safe_polygon(points: PackedVector2Array, tint: Color) -> void:
	# Godot'un CanvasItem katmanına bozuk/çökmüş çokgen göndermeden önce
	# koordinatları, tekrar eden köşeleri ve triangulation sonucunu doğrula.
	if points.size() < 3:
		return
	var clean := PackedVector2Array()
	for point in points:
		if not is_finite(point.x) or not is_finite(point.y):
			return
		if clean.is_empty() or clean[clean.size() - 1].distance_squared_to(point) > 0.0001:
			clean.append(point)
	if clean.size() > 2 and clean[0].distance_squared_to(clean[clean.size() - 1]) <= 0.0001:
		clean.remove_at(clean.size() - 1)
	if clean.size() < 3:
		return
	var area_twice := 0.0
	for i in range(clean.size()):
		var a: Vector2 = clean[i]
		var b: Vector2 = clean[(i + 1) % clean.size()]
		area_twice += a.x * b.y - b.x * a.y
	if absf(area_twice) < 0.01:
		return
	if Geometry2D.triangulate_polygon(clean).is_empty():
		return
	draw_colored_polygon(clean, tint)

func _draw() -> void:
	# Kontrol henüz yerleşim boyutu almadan çizim yapılırsa tüm çokgenler
	# aynı noktaya çöker ve Godot triangulation hatası üretir. İlk gerçek
	# boyut atanıncaya kadar çizimi güvenle ertele.
	if size.x < 2.0 or size.y < 2.0:
		return
	var w := size.x
	var h := size.y
	var centers := [0.14, 0.39, 0.64, 0.89]
	draw_rect(Rect2(Vector2.ZERO, size), Color("#8bd2ee"))
	draw_circle(Vector2(w * 0.86, h * 0.16), h * 0.075, Color("#fff3b9", 0.92))
	draw_circle(Vector2(w * 0.86, h * 0.16), h * 0.105, Color("#fff3b9", 0.22))
	for cloud in [Vector2(w * 0.18, h * 0.17), Vector2(w * 0.54, h * 0.13), Vector2(w * 0.76, h * 0.27)]:
		for puff in range(3):
			draw_circle(cloud + Vector2(float(puff) * w * 0.012, float(puff % 2) * -h * 0.009), h * 0.018, Color("#ffffff", 0.70))

	# Uzak sırtlar: derinlik hissi veren sakin arka plan.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(0, h * 0.55), Vector2(w * 0.13, h * 0.31),
		Vector2(w * 0.27, h * 0.52), Vector2(w * 0.43, h * 0.28),
		Vector2(w * 0.61, h * 0.53), Vector2(w * 0.78, h * 0.34),
		Vector2(w, h * 0.55), Vector2(w, h), Vector2(0, h)
	]), Color("#79a99a"))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(0, h * 0.68), Vector2(w * 0.20, h * 0.48),
		Vector2(w * 0.38, h * 0.66), Vector2(w * 0.58, h * 0.45),
		Vector2(w * 0.77, h * 0.65), Vector2(w, h * 0.47),
		Vector2(w, h), Vector2(0, h)
	]), Color("#5e9a76"))

	# Dağların altında katmanlı kaya kaideleri: harita artık düz bir siluet değil,
	# farklı yüksekliklerde duran küçük 2.5D arazi adaları gibi görünür.
	for i in range(4):
		var pedestal_x: float = w * centers[i]
		var pedestal_y: float = h * 0.675
		var pedestal_w: float = w * 0.105
		var pedestal_color: Color = [Color("#b48a62"), Color("#679578"), Color("#8bb7c9"), Color("#6da7c2")][i]
		_draw_mountain_pedestal(pedestal_x, pedestal_y, pedestal_w, h * 0.052, pedestal_color, i)

	# Dört dağın her biri kendi iklimine uygun renkte çizilir.
	var heights := [0.25, 0.32, 0.29, 0.36]
	var bodies := [Color("#b07d54"), Color("#668b70"), Color("#91b7c8"), Color("#76a9c5")]
	var shadows := [Color("#815b42"), Color("#426b55"), Color("#739eaf"), Color("#4d829f")]
	var snows := [Color("#f7e5c7"), Color("#e8f3e9"), Color("#f2fbff"), Color("#e8f8ff")]
	for i in range(4):
		var mountain_x: float = w * centers[i]
		var mountain_base: float = h * 0.66
		var mountain_height: float = h * heights[i]
		var mountain_width: float = w * 0.17
		_draw_mountain_peak(mountain_x, mountain_base, mountain_height, mountain_width, bodies[i], shadows[i], snows[i])
		_draw_mountain_details(mountain_x, mountain_base, mountain_height, mountain_width, bodies[i], shadows[i], i)
		_draw_mountain_identity(mountain_x, mountain_base, mountain_height, mountain_width, i)
		_draw_scree_slopes(mountain_x, mountain_base, mountain_height, mountain_width, i)

	# Dört zirveyi tek bir keşif rotasına bağlayan dünya haritası patikası.
	# Tamamlanan dağların yolu sıcak ışıkla, kilitli bölgeler soğuk taş tonuyla görünür.
	var expedition_points := PackedVector2Array()
	for i in range(4):
		var px: float = w * centers[i]
		var py: float = h * (0.765 + float(i % 2) * 0.018)
		expedition_points.append(Vector2(px, py))
	for i in range(expedition_points.size() - 1):
		draw_line(expedition_points[i], expedition_points[i + 1], Color("#070d13", 0.88), 8.0, true)
		draw_line(expedition_points[i], expedition_points[i + 1], Color("#aebbc5", 0.24), 3.0, true)
		var segment_unlocked: bool = Progression.is_level_unlocked((i + 1) * Progression.LEVELS_PER_MOUNTAIN, completed_levels)
		if segment_unlocked:
			draw_line(expedition_points[i], expedition_points[i + 1], Color("#d65a64", 0.78), 1.8, true)
	for i in range(expedition_points.size()):
		var point: Vector2 = expedition_points[i]
		var first_level: int = i * Progression.LEVELS_PER_MOUNTAIN
		var unlocked: bool = Progression.is_level_unlocked(first_level, completed_levels)
		var finished: int = Progression.get_mountain_completion_count(completed_levels, i)
		draw_circle(point + Vector2(0, 2), 9.0, Color("#050a10", 0.82))
		draw_circle(point, 6.5, Color("#d85a64", 0.22) if unlocked else Color("#7d8b96", 0.18))
		draw_circle(point, 3.8, Color("#e36a72") if finished == Progression.LEVELS_PER_MOUNTAIN else (Color("#f0c27b") if unlocked else Color("#87939d")))
		draw_circle(point, 1.2, Color("#fff0e6", 0.92))

	# Dağların arasından geçen ince sis şeritleri; parkurların önüne çizilerek görünür kalır.
	for i in range(4):
		var fog_x: float = w * centers[i]
		var fog_y: float = h * (0.49 + float(i % 2) * 0.075)
		var fog_width: float = w * (0.105 + float(i % 2) * 0.012)
		var fog_tint := Color("#c1cbd2", 0.075) if i < 2 else Color("#d5e1e8", 0.095)
		_draw_fog_bank(Vector2(fog_x, fog_y), fog_width, h * 0.022, fog_tint)
	_draw_fog_bank(Vector2(w * 0.50, h * 0.59), w * 0.30, h * 0.018, Color("#b5c2cc", 0.045))

	# Her dağda kamp noktaları ve zirveye çıkan kıvrımlı bir parkur.
	for i in range(4):
		var center_x: float = w * centers[i]
		var base_y: float = h * 0.66
		var peak_y: float = base_y - h * heights[i]
		_draw_climbing_route(center_x, base_y, peak_y, w * 0.17, i)
		_draw_climate_effects(center_x, base_y, h * heights[i], w * 0.17, i)

	# Ufukta hafif bulutlar.
	for cloud in [Vector2(w * 0.28, h * 0.20), Vector2(w * 0.72, h * 0.17)]:
		draw_circle(cloud, w * 0.012, Color("#9eabb5", 0.12))
		draw_circle(cloud + Vector2(w * 0.014, h * 0.004), w * 0.016, Color("#9eabb5", 0.10))

	# Ön planda küçük çam kümeleri; dağ eteklerine ölçek ve derinlik katar.
	for i in range(13):
		var tree_x: float = w * (0.025 + float(i) * 0.079)
		var tree_base: float = h * (0.91 + float(i % 3) * 0.018)
		var tree_height: float = h * (0.045 + float(i % 4) * 0.009)
		var tree_width: float = tree_height * 0.34
		_draw_pine_tree(Vector2(tree_x, tree_base), tree_height, tree_width, i % 2 == 0)

	# Dağ eteklerinde dağınık taş kümeleri.
	for i in range(9):
		var rock_x: float = w * (0.06 + float(i) * 0.108)
		var rock_y: float = h * (0.84 + float(i % 3) * 0.035)
		_draw_foothill_rocks(Vector2(rock_x, rock_y), w * 0.018, h * 0.012, i % 2 == 0)






func _draw_mountain_pedestal(center_x: float, base_y: float, half_width: float, depth: float, base_color: Color, mountain_index: int) -> void:
	# Üst yüzey, ön kaya yüzü ve gölge ayrı çizilerek yükseltilmiş platform etkisi verir.
	var top := PackedVector2Array([
		Vector2(center_x - half_width, base_y - depth * 0.22),
		Vector2(center_x - half_width * 0.56, base_y - depth * 0.72),
		Vector2(center_x + half_width * 0.58, base_y - depth * 0.72),
		Vector2(center_x + half_width, base_y - depth * 0.18),
		Vector2(center_x + half_width * 0.72, base_y + depth * 0.16),
		Vector2(center_x - half_width * 0.68, base_y + depth * 0.16)
	])
	var front := PackedVector2Array([
		Vector2(center_x - half_width, base_y - depth * 0.22),
		Vector2(center_x - half_width * 0.68, base_y + depth * 0.16),
		Vector2(center_x + half_width * 0.72, base_y + depth * 0.16),
		Vector2(center_x + half_width, base_y - depth * 0.18),
		Vector2(center_x + half_width * 0.76, base_y + depth * 0.72),
		Vector2(center_x - half_width * 0.48, base_y + depth * 0.72)
	])
	var shadow := Color("#080e14", 0.72)
	_draw_safe_polygon(PackedVector2Array([
		Vector2(center_x - half_width * 0.82, base_y + depth * 0.65),
		Vector2(center_x + half_width * 0.90, base_y + depth * 0.65),
		Vector2(center_x + half_width * 1.18, base_y + depth * 1.05),
		Vector2(center_x - half_width * 1.04, base_y + depth * 1.05)
	]), shadow)
	_draw_safe_polygon(front, base_color.darkened(0.34))
	_draw_safe_polygon(top, base_color.lightened(0.08))
	draw_line(top[1], top[2], Color("#dce5eb", 0.26), 1.4, true)
	draw_line(front[1], front[2], Color("#0b1118", 0.56), 2.0, true)
	for seam in range(3):
		var seam_x: float = center_x - half_width * 0.35 + float(seam) * half_width * 0.36
		draw_line(Vector2(seam_x, base_y + depth * 0.28), Vector2(seam_x - half_width * 0.08, base_y + depth * 0.58), Color("#d5dfe5", 0.16), 1.0, true)
	if Progression.is_level_unlocked(mountain_index * Progression.LEVELS_PER_MOUNTAIN, completed_levels):
		draw_line(Vector2(center_x - half_width * 0.52, base_y - depth * 0.50), Vector2(center_x + half_width * 0.50, base_y - depth * 0.50), Color("#e06b73", 0.34), 1.2, true)

func _draw_scree_slopes(center_x: float, base_y: float, peak_height: float, half_width: float, mountain_index: int) -> void:
	# Yamaç diplerinde biriken küçük taş döküntüleri dağın eteğini doğal gösterir.
	var scree_color := Color("#b7c5cd", 0.48) if mountain_index >= 2 else Color("#a2aab0", 0.42)
	var dark_scree := Color("#263540", 0.62)
	for side in [-1.0, 1.0]:
		var origin := Vector2(center_x + side * half_width * 0.48, base_y - peak_height * 0.16)
		for pebble in range(6):
			var travel: float = float(pebble) / 5.0
			var point := origin + Vector2(side * half_width * (0.10 + travel * 0.30), peak_height * (0.055 + travel * 0.16))
			var radius: float = 1.0 + float((pebble + mountain_index) % 3) * 0.65
			draw_circle(point + Vector2(1.0, 1.0), radius + 0.5, dark_scree)
			draw_circle(point, radius, scree_color)
		var streak_start := origin + Vector2(side * half_width * 0.10, peak_height * 0.08)
		var streak_end := origin + Vector2(side * half_width * 0.38, peak_height * 0.23)
		draw_line(streak_start, streak_end, Color("#d0d9df", 0.18), 1.2, true)

func _draw_mountain_identity(center_x: float, base_y: float, peak_height: float, half_width: float, mountain_index: int) -> void:
	# Her zirveye uzaktan bile ayırt edilebilen kendine özgü arazi biçimi.
	match mountain_index:
		0:
			# Kayalık Dağ: iki yanda çıkıntılı, kırık kaya mahmuzları.
			for side in [-1.0, 1.0]:
				var x: float = center_x + side * half_width * 0.72
				var y: float = base_y - peak_height * (0.24 if side < 0.0 else 0.34)
				var spur := PackedVector2Array([
					Vector2(x - side * half_width * 0.13, y + peak_height * 0.045),
					Vector2(x, y - peak_height * 0.10),
					Vector2(x + side * half_width * 0.16, y - peak_height * 0.015),
					Vector2(x + side * half_width * 0.10, y + peak_height * 0.055)
				])
				_draw_safe_polygon(spur, Color("#687078"))
				draw_line(spur[1], spur[2], Color("#a6afb5", 0.55), 1.5, true)
		1:
			# Uçurum Dağı: koyu, dik yarıklar ve keskin uçurum çizgileri.
			for j in range(3):
				var x: float = center_x + half_width * (-0.42 + float(j) * 0.39)
				var y: float = base_y - peak_height * (0.20 + float(j % 2) * 0.12)
				var drop := PackedVector2Array([
					Vector2(x, y),
					Vector2(x + half_width * 0.055, y + peak_height * 0.19),
					Vector2(x - half_width * 0.015, y + peak_height * 0.28),
					Vector2(x - half_width * 0.075, y + peak_height * 0.10)
				])
				_draw_safe_polygon(drop, Color("#202d38", 0.48))
				draw_line(drop[0], drop[2], Color("#a5b1bb", 0.30), 1.2, true)
		2:
			# Karlı Dağ: yamaçlara yayılan geniş kar rafları.
			for side in [-1.0, 1.0]:
				var x: float = center_x + side * half_width * 0.39
				var y: float = base_y - peak_height * (0.31 if side < 0.0 else 0.43)
				var shelf := PackedVector2Array([
					Vector2(x - half_width * 0.23, y),
					Vector2(x + half_width * 0.12, y - peak_height * 0.035),
					Vector2(x + half_width * 0.27, y + peak_height * 0.025),
					Vector2(x - half_width * 0.08, y + peak_height * 0.045)
				])
				_draw_safe_polygon(shelf, Color("#dce9ef", 0.82))
				draw_line(shelf[0], shelf[1], Color("#f4fbff", 0.72), 1.5, true)
		3:
			# Buz Dağı: açık mavi, uzun ve köşeli buz yüzeyleri.
			for j in range(3):
				var x: float = center_x + half_width * (-0.48 + float(j) * 0.43)
				var y: float = base_y - peak_height * (0.22 + float(j % 2) * 0.16)
				var facet := PackedVector2Array([
					Vector2(x, y - peak_height * 0.12),
					Vector2(x + half_width * 0.12, y + peak_height * 0.025),
					Vector2(x + half_width * 0.035, y + peak_height * 0.16),
					Vector2(x - half_width * 0.065, y + peak_height * 0.055)
				])
				_draw_safe_polygon(facet, Color("#a9d5e8", 0.42) if j % 2 == 0 else Color("#d5f1fb", 0.35))
				draw_line(facet[0], facet[2], Color("#e5f8ff", 0.58), 1.4, true)

func _draw_climate_effects(center_x: float, base_y: float, peak_height: float, half_width: float, mountain_index: int) -> void:
	# Her dağın iklimini anlatan küçük, sabit dekoratif işaretler.
	for i in range(11):
		var side := -1.0 if i % 2 == 0 else 1.0
		var x: float = center_x + side * half_width * (0.62 + float(i % 4) * 0.16)
		var y: float = base_y - peak_height * (0.20 + float((i * 3) % 7) * 0.085)
		var point := Vector2(x, y)
		match mountain_index:
			0:
				# Kayalık Dağ: kuru toz ve ufak taş parçacıkları.
				draw_circle(point, 1.2 + float(i % 3) * 0.45, Color("#b49b7c", 0.30))
				draw_line(point, point + Vector2(side * 5.0, 1.0), Color("#c0a88a", 0.22), 1.0, true)
			1:
				# Uçurum Dağı: yamaç boyunca uzanan rüzgâr izleri.
				draw_line(point, point + Vector2(side * (9.0 + float(i % 3) * 4.0), -2.0), Color("#a9b8c4", 0.22), 1.3, true)
			2:
				# Karlı Dağ: küçük kar taneleri.
				draw_line(point + Vector2(-2, 0), point + Vector2(2, 0), Color("#e6f1f6", 0.58), 1.2, true)
				draw_line(point + Vector2(0, -2), point + Vector2(0, 2), Color("#e6f1f6", 0.48), 1.0, true)
			3:
				# Buz Dağı: keskin buz kristali parıltıları.
				draw_line(point + Vector2(-3, 0), point + Vector2(3, 0), Color("#d9f4ff", 0.48), 1.5, true)
				draw_line(point + Vector2(0, -4), point + Vector2(0, 4), Color("#d9f4ff", 0.40), 1.2, true)
				draw_circle(point, 1.2, Color("#f0fbff", 0.55))

func _draw_fog_bank(center: Vector2, fog_width: float, fog_height: float, tint: Color) -> void:
	# Üst üste binen yumuşak oval katmanlar sis bulutu etkisi verir.
	for puff in range(5):
		var offset_x: float = fog_width * (-0.72 + float(puff) * 0.36)
		var puff_width: float = fog_width * (0.42 if puff % 2 == 0 else 0.34)
		var puff_height: float = fog_height * (0.78 if puff % 2 == 0 else 1.0)
		var points := PackedVector2Array()
		for point_index in range(20):
			var angle: float = TAU * float(point_index) / 20.0
			points.append(center + Vector2(offset_x + cos(angle) * puff_width, sin(angle) * puff_height))
		_draw_safe_polygon(points, tint)

func _draw_pine_tree(base: Vector2, tree_height: float, tree_width: float, lit_side: bool) -> void:
	var trunk_top := base - Vector2(0, tree_height * 0.24)
	draw_line(base, trunk_top, Color("#302f31"), maxf(tree_width * 0.12, 1.0), true)
	for tier in range(3):
		var tier_y: float = base.y - tree_height * (0.30 + float(tier) * 0.23)
		var tier_width: float = tree_width * (1.0 - float(tier) * 0.22)
		var tier_height: float = tree_height * 0.43
		var left := Vector2(base.x - tier_width, tier_y + tier_height)
		var tip := Vector2(base.x, tier_y - tier_height * 0.12)
		var right := Vector2(base.x + tier_width, tier_y + tier_height)
		_draw_safe_polygon(PackedVector2Array([left, tip, right, Vector2(base.x, tier_y + tier_height * 0.62)]), Color("#203b37") if lit_side else Color("#142c2b"))
		draw_line(tip, Vector2(base.x - tier_width * 0.12, tier_y + tier_height * 0.68), Color("#6b8b7c", 0.24), 1.0, true)

func _draw_foothill_rocks(center: Vector2, rock_width: float, rock_height: float, lighter: bool) -> void:
	var rock := Color("#596873") if lighter else Color("#303f4a")
	_draw_safe_polygon(PackedVector2Array([
		center + Vector2(-rock_width, rock_height * 0.35),
		center + Vector2(-rock_width * 0.35, -rock_height),
		center + Vector2(rock_width * 0.55, -rock_height * 0.72),
		center + Vector2(rock_width, rock_height * 0.30),
		center + Vector2(rock_width * 0.12, rock_height * 0.68)
	]), rock)
	draw_line(center + Vector2(-rock_width * 0.28, -rock_height * 0.72), center + Vector2(rock_width * 0.35, -rock_height * 0.54), Color("#c2cbd1", 0.22), 1.0, true)

func _draw_climbing_route(center_x: float, base_y: float, peak_y: float, half_width: float, mountain_index: int) -> void:
	var height := base_y - peak_y
	var route := PackedVector2Array([
		Vector2(center_x - half_width * 0.78, base_y - height * 0.08),
		Vector2(center_x - half_width * 0.34, base_y - height * 0.27),
		Vector2(center_x + half_width * 0.12, base_y - height * 0.40),
		Vector2(center_x - half_width * 0.05, base_y - height * 0.59),
		Vector2(center_x + half_width * 0.36, base_y - height * 0.76),
		Vector2(center_x, peak_y)
	])
	var mountain_first_level: int = mountain_index * Progression.LEVELS_PER_MOUNTAIN
	var mountain_completed: int = Progression.get_mountain_completion_count(completed_levels, mountain_index)
	var mountain_unlocked: bool = Progression.is_level_unlocked(mountain_first_level, completed_levels)
	var route_color := Color("#d45a63") if mountain_completed == Progression.LEVELS_PER_MOUNTAIN else (Color("#b94752") if mountain_unlocked else Color("#8997a3", 0.72))
	for i in range(route.size() - 1):
		if mountain_unlocked:
			# Açık rotanın çevresindeki nefes alan kızıl hale, haritaya canlılık katar.
			var route_pulse: float = 0.10 + (sin(animation_time * 2.0) + 1.0) * 0.035
			draw_line(route[i], route[i + 1], Color("#d94b56", route_pulse), 10.0, true)
		draw_line(route[i], route[i + 1], Color("#101923", 0.9), 6.0, true)
		draw_line(route[i], route[i + 1], route_color, 2.8, true)
	var completed_on_mountain: int = Progression.get_mountain_completion_count(completed_levels, mountain_index)
	for i in range(1, route.size() - 1, 2):
		var camp := route[i]
		var camp_unlocked: bool = completed_on_mountain >= (3 if i == 1 else 6)
		draw_circle(camp + Vector2(0, 3), 6.0, Color("#101923", 0.7))
		if camp_unlocked:
			draw_circle(camp, 8.0, Color("#e45a62", 0.18))
			draw_circle(camp, 4.8, Color("#d75b62"))
		else:
			draw_circle(camp, 4.0, Color("#d16a62") if mountain_index == 0 else Color("#aab6bf"))
		draw_circle(camp, 1.5, Color("#fff0df") if camp_unlocked else Color("#f0d7c8"))
	# Her seviyenin küçük düğümü parkurda görünür; tamamlananlar daha aydınlıktır.
	for level_number in range(Progression.LEVELS_PER_MOUNTAIN):
		var level_id: int = mountain_index * Progression.LEVELS_PER_MOUNTAIN + level_number
		var level_position: Vector2 = _route_position(route, float(level_number) / float(Progression.LEVELS_PER_MOUNTAIN - 1))
		var is_completed: bool = completed_levels.has(level_id)
		var is_next_target: bool = level_id == Progression.get_next_unlocked_level(completed_levels)
		if is_next_target:
			var target_pulse: float = (sin(animation_time * 2.8) + 1.0) * 0.5
			draw_circle(level_position, 8.0 + target_pulse * 4.0, Color("#d94b56", 0.12 + target_pulse * 0.16))
			draw_circle(level_position, 5.5 + target_pulse * 1.2, Color("#e65b66"))
			draw_circle(level_position, 2.0, Color("#fff0ef"))
		else:
			draw_circle(level_position, 4.0, Color("#101923", 0.9))
			draw_circle(level_position, 2.5, Color("#e28a83") if is_completed else Color("#8d9aa5", 0.82))
	# Zirve işareti: uzaktan seçilen yumuşak ışık halesi ve kısa ışınlar.
	var summit_glow := Color("#e6edf2", 0.11) if mountain_index >= 2 else Color("#d98b83", 0.10)
	draw_circle(Vector2(center_x, peak_y - 2.0), 15.0, summit_glow)
	draw_circle(Vector2(center_x, peak_y - 2.0), 8.0, summit_glow.lightened(0.12))
	for ray in range(8):
		var angle: float = TAU * float(ray) / 8.0
		var ray_start := Vector2(center_x, peak_y - 2.0) + Vector2(cos(angle), sin(angle)) * 10.0
		var ray_end := Vector2(center_x, peak_y - 2.0) + Vector2(cos(angle), sin(angle)) * 17.0
		draw_line(ray_start, ray_end, Color("#e5edf2", 0.22), 1.0, true)
	# Kayıtlı tırmanışın konumu, seçili dağın parkuru üzerinde küçük bir işaretle gösterilir.
	if int(current_level_id / Progression.LEVELS_PER_MOUNTAIN) == mountain_index:
		var progress: float = float(current_level_id % Progression.LEVELS_PER_MOUNTAIN) / float(Progression.LEVELS_PER_MOUNTAIN - 1)
		var route_position: Vector2 = _route_position(route, progress)
		draw_circle(route_position, 9.0, Color("#0b1118", 0.82))
		draw_circle(route_position, 6.5, Color("#d94b56"))
		draw_circle(route_position + Vector2(-1.8, -1.8), 2.0, Color("#ffe5e4", 0.95))
	var flag_pole_top := Vector2(center_x, peak_y - 13.0)
	draw_line(Vector2(center_x, peak_y), flag_pole_top, Color("#d5dce1"), 2.0)
	_draw_safe_polygon(PackedVector2Array([
		flag_pole_top,
		flag_pole_top + Vector2(15, 5),
		flag_pole_top + Vector2(0, 10)
	]), Color("#c83c49") if mountain_index == 0 else Color("#9aa7b2"))

func _route_position(route: PackedVector2Array, progress: float) -> Vector2:
	if route.size() < 2:
		return Vector2.ZERO
	var scaled: float = clampf(progress, 0.0, 1.0) * float(route.size() - 1)
	var segment: int = mini(int(floor(scaled)), route.size() - 2)
	return route[segment].lerp(route[segment + 1], scaled - float(segment))

func _draw_mountain_details(center_x: float, base_y: float, peak_height: float, half_width: float, body: Color, shadow: Color, mountain_index: int) -> void:
	# Yamaçlara oturan kaya rafları, dağ siluetini daha doğal ve katmanlı gösterir.
	var ledge_left := Vector2(center_x - half_width * 0.68, base_y - peak_height * 0.29)
	var ledge_right := Vector2(center_x + half_width * 0.55, base_y - peak_height * 0.38)
	_draw_safe_polygon(PackedVector2Array([
		ledge_left,
		ledge_left + Vector2(half_width * 0.34, -peak_height * 0.055),
		ledge_left + Vector2(half_width * 0.43, peak_height * 0.005),
		ledge_left + Vector2(half_width * 0.12, peak_height * 0.035)
	]), body.lightened(0.12))
	_draw_safe_polygon(PackedVector2Array([
		ledge_right,
		ledge_right + Vector2(half_width * 0.30, peak_height * 0.045),
		ledge_right + Vector2(half_width * 0.39, peak_height * 0.09),
		ledge_right + Vector2(half_width * 0.08, peak_height * 0.075)
	]), shadow.lightened(0.12))
	# Dağ eteklerindeki iri taşlar; soğuk dağlarda buzlu, diğerlerinde koyu kaya.
	var stone_color := Color("#8195a2") if mountain_index >= 2 else Color("#65717a")
	for side in [-1.0, 1.0]:
		var stone_x: float = center_x + side * half_width * 0.78
		var stone_y: float = base_y - peak_height * 0.035
		var stone_w: float = half_width * 0.11
		var stone_h: float = peak_height * 0.035
		_draw_safe_polygon(PackedVector2Array([
			Vector2(stone_x - stone_w, stone_y),
			Vector2(stone_x - stone_w * 0.35, stone_y - stone_h),
			Vector2(stone_x + stone_w * 0.55, stone_y - stone_h * 0.72),
			Vector2(stone_x + stone_w, stone_y),
			Vector2(stone_x, stone_y + stone_h * 0.18)
		]), stone_color)
		draw_line(Vector2(stone_x - stone_w * 0.25, stone_y - stone_h * 0.72), Vector2(stone_x + stone_w * 0.48, stone_y - stone_h * 0.52), Color("#c2cbd1", 0.28), 1.2, true)

func _draw_mountain_peak(center_x: float, base_y: float, peak_height: float, half_width: float, body: Color, shadow: Color, snow: Color) -> void:
	var peak := Vector2(center_x, base_y - peak_height)
	var left := Vector2(center_x - half_width, base_y)
	var right := Vector2(center_x + half_width, base_y)
	# Işık alan sol yüz ve gölgede kalan sağ yüz, zirveye hacim kazandırır.
	_draw_safe_polygon(PackedVector2Array([
		left, peak, Vector2(center_x, base_y)
	]), body.lightened(0.10))
	_draw_safe_polygon(PackedVector2Array([
		peak, right, Vector2(center_x, base_y)
	]), shadow.darkened(0.04))
	# Büyük kaya yüzeyleri: üçgenler dağa izometrik/fasetli bir görünüm verir.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(center_x - half_width * 0.82, base_y - peak_height * 0.22),
		Vector2(center_x - half_width * 0.18, base_y - peak_height * 0.48),
		Vector2(center_x - half_width * 0.04, base_y - peak_height * 0.12),
		Vector2(center_x - half_width * 0.54, base_y - peak_height * 0.06)
	]), body.lightened(0.18))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(center_x + half_width * 0.12, base_y - peak_height * 0.43),
		Vector2(center_x + half_width * 0.82, base_y - peak_height * 0.18),
		Vector2(center_x + half_width * 0.50, base_y - peak_height * 0.06),
		Vector2(center_x + half_width * 0.02, base_y - peak_height * 0.16)
	]), shadow.lightened(0.10))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(center_x - half_width * 0.64, base_y - peak_height * 0.36),
		Vector2(center_x - half_width * 0.30, base_y - peak_height * 0.42),
		Vector2(center_x - half_width * 0.20, base_y - peak_height * 0.27)
	]), body.lightened(0.22))
	# Kar başlığını üçgen yüzeylere ayır: her parça basit ve güvenli çizilir.
	var left_snow := Vector2(center_x - half_width * 0.20, base_y - peak_height * 0.56)
	var snow_notch := Vector2(center_x - half_width * 0.04, base_y - peak_height * 0.62)
	var snow_center := Vector2(center_x + half_width * 0.02, base_y - peak_height * 0.48)
	var right_snow := Vector2(center_x + half_width * 0.31, base_y - peak_height * 0.36)
	_draw_safe_polygon(PackedVector2Array([peak, left_snow, snow_center]), snow)
	_draw_safe_polygon(PackedVector2Array([left_snow, snow_notch, snow_center]), snow.lightened(0.08))
	_draw_safe_polygon(PackedVector2Array([peak, snow_center, right_snow]), snow)
	_draw_safe_polygon(PackedVector2Array([peak, left_snow, snow_notch]), snow.lightened(0.12))
	# İnce kaya çatlakları ve sırt çizgileri.
	draw_line(peak, Vector2(center_x - half_width * 0.42, base_y - peak_height * 0.12), Color("#d5dce1", 0.34), 2.0, true)
	draw_line(Vector2(center_x - half_width * 0.54, base_y - peak_height * 0.06), Vector2(center_x - half_width * 0.18, base_y - peak_height * 0.48), Color("#101923", 0.28), 1.5, true)
	draw_line(Vector2(center_x + half_width * 0.12, base_y - peak_height * 0.43), Vector2(center_x + half_width * 0.50, base_y - peak_height * 0.06), Color("#101923", 0.30), 1.5, true)

func _build_screen() -> void:
	var data := Save.load_game()
	current_level_id = clampi(int(data.get("current_level_id", 0)), 0, Progression.TOTAL_LEVELS - 1)
	completed_levels = Progression.sanitize_completed_levels(data.get("completed_levels", []))

	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 7)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, 18)
	add_child(margin)
	margin.add_child(root)

	var heading := Label.new()
	heading.text = "DAĞLARIN ÇAĞRISI"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 28)
	heading.add_theme_color_override("font_color", Color("#164b3b"))
	root.add_child(heading)
	var subtitle := Label.new()
	subtitle.text = "Tırmanacağın dağı seç  •  İlk zirve seni bekliyor"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 14)
	subtitle.add_theme_color_override("font_color", Color("#285e56"))
	root.add_child(subtitle)

	var grid := GridContainer.new()
	var screen_width: float = get_viewport_rect().size.x
	grid.columns = 2 if screen_width < 900.0 else 4
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 8)
	root.add_child(grid)

	unlock_notice = Label.new()
	unlock_notice.name = "MountainUnlockNotice"
	unlock_notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	unlock_notice.add_theme_font_size_override("font_size", 14)
	unlock_notice.add_theme_color_override("font_color", Color("#fff1b7"))
	unlock_notice.visible = false
	root.add_child(unlock_notice)

	var mountain_status := Label.new()
	mountain_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mountain_status.add_theme_font_size_override("font_size", 12)
	mountain_status.add_theme_color_override("font_color", Color("#aeb8c2"))
	root.add_child(mountain_status)

	for i in range(Progression.MOUNTAIN_NAMES.size()):
		var first_level := i * Progression.LEVELS_PER_MOUNTAIN
		var unlocked := Progression.is_level_unlocked(first_level, completed_levels)
		var finished := Progression.get_mountain_completion_count(completed_levels, i)
		var is_current := int(current_level_id / Progression.LEVELS_PER_MOUNTAIN) == i and finished < Progression.LEVELS_PER_MOUNTAIN
		var button := Button.new()
		button.custom_minimum_size = Vector2(0, 168 if screen_width < 560.0 else 190)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.size_flags_vertical = Control.SIZE_EXPAND_FILL
		button.disabled = not unlocked
		var mountain_state := "TIRMANIŞIN BURADA" if is_current else ("ZİRVE TAMAMLANDI" if finished == Progression.LEVELS_PER_MOUNTAIN else ("%d / 10 SEVİYE" % finished if unlocked else "KİLİTLİ"))
		button.text = ("▲\n" if unlocked else "🔒\n") + Progression.MOUNTAIN_NAMES[i] + "\n" + mountain_state
		button.add_theme_font_size_override("font_size", 16 if screen_width < 560.0 else 19)
		button.add_theme_color_override("font_color", Color("#f1f3f5") if unlocked else Color("#818b95"))
		var card_fill := Color("#238b59") if is_current else (Color("#d8f0d7") if unlocked else Color("#78918b"))
		button.add_theme_stylebox_override("normal", _card_style(card_fill))
		button.add_theme_stylebox_override("hover", _card_style(Color("#3ba96d")))
		button.add_theme_stylebox_override("pressed", _card_style(Color("#176b48")))
		if unlocked:
			button.pressed.connect(_open_mountain.bind(i))
		grid.add_child(button)
		mountain_buttons.append(button)

	var unlocked_count := 0
	var completed_mountains := 0
	for i in range(Progression.MOUNTAIN_NAMES.size()):
		if Progression.is_level_unlocked(i * Progression.LEVELS_PER_MOUNTAIN, completed_levels):
			unlocked_count += 1
		if Progression.get_mountain_completion_count(completed_levels, i) == Progression.LEVELS_PER_MOUNTAIN:
			completed_mountains += 1
	mountain_status.text = "AÇIK DAĞ: %d / 4   •   TAMAMLANAN ZİRVE: %d / 4" % [unlocked_count, completed_mountains]

	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(bottom)
	var back := Button.new()
	back.text = "ANA MENÜ"
	back.custom_minimum_size = Vector2(180, 42)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main.tscn"))
	bottom.add_child(back)
	var progress := Label.new()
	var total_progress := int(round(float(completed_levels.size()) / float(Progression.TOTAL_LEVELS) * 100.0))
	progress.text = "GENEL İLERLEME  %d / 40  •  %d%%" % [completed_levels.size(), total_progress]
	progress.add_theme_color_override("font_color", Color("#fff2bf"))
	progress.add_theme_font_size_override("font_size", 13)
	bottom.add_child(progress)
	_animate_new_mountain_unlocks(data)

func _animate_new_mountain_unlocks(data: Dictionary) -> void:
	var seen: Array = data.get("seen_mountain_unlocks", [])
	var newly_unlocked: Array[int] = []
	for index in range(1, Progression.MOUNTAIN_NAMES.size()):
		var first_level: int = index * Progression.LEVELS_PER_MOUNTAIN
		var previous_finished: int = Progression.get_mountain_completion_count(completed_levels, index - 1)
		if previous_finished == Progression.LEVELS_PER_MOUNTAIN and Progression.is_level_unlocked(first_level, completed_levels) and not seen.has(index):
			newly_unlocked.append(index)
			seen.append(index)
	if newly_unlocked.is_empty():
		return
	data["seen_mountain_unlocks"] = seen
	Save.save_game(data)
	var unlocked_name: String = Progression.MOUNTAIN_NAMES[newly_unlocked[0]]
	unlock_notice.text = "✦ YENİ DAĞ AÇILDI: " + unlocked_name.to_upper() + " ✦"
	unlock_notice.visible = true
	unlock_notice.modulate = Color(1, 1, 1, 0)
	var notice_tween := create_tween()
	notice_tween.tween_property(unlock_notice, "modulate:a", 1.0, 0.35)
	for index in newly_unlocked:
		if index < mountain_buttons.size():
			var button: Button = mountain_buttons[index]
			button.pivot_offset = button.size * 0.5
			button.scale = Vector2(0.86, 0.86)
			button.modulate = Color(1, 1, 1, 0.72)
			var reveal := create_tween()
			reveal.set_trans(Tween.TRANS_BACK)
			reveal.set_ease(Tween.EASE_OUT)
			var delay: float = 0.12 * float(index - newly_unlocked[0])
			reveal.parallel().tween_property(button, "scale", Vector2.ONE, 0.48).set_delay(delay)
			reveal.parallel().tween_property(button, "modulate", Color.WHITE, 0.48).set_delay(delay)

func _open_mountain(index: int) -> void:
	get_tree().set_meta("selected_mountain_index", index)
	get_tree().change_scene_to_packed(LEVEL_SCENE)

func _card_style(fill: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	# Yarı saydam kartlar dağ siluetlerini tamamen kapatmaz; harita arkada okunur kalır.
	style.bg_color = Color(fill.r, fill.g, fill.b, 0.84)
	style.corner_radius_top_left = 10
	style.corner_radius_top_right = 10
	style.corner_radius_bottom_left = 10
	style.corner_radius_bottom_right = 10
	var highlighted := fill.g < 0.25 and fill.r > 0.3
	style.border_width_left = 2 if highlighted else 1
	style.border_width_top = 2 if highlighted else 1
	style.border_width_right = 2 if highlighted else 1
	style.border_width_bottom = 2 if highlighted else 1
	style.border_color = Color("#fff0b0") if highlighted else (Color("#4d9b70") if fill.g > 0.5 else Color("#b6d7ce"))
	style.shadow_color = Color("#05090e", 0.48)
	style.shadow_size = 7 if highlighted else 4
	style.shadow_offset = Vector2(0, 3)
	style.content_margin_left = 9.0
	style.content_margin_right = 9.0
	style.content_margin_top = 9.0
	style.content_margin_bottom = 9.0
	return style
