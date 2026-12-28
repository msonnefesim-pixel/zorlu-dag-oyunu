extends Control

var mountain_style: int = 0
var camera_offset: float = 0.0
var ambience_time: float = 0.0
var ambience_redraw_accumulator: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	queue_redraw()

func set_mountain_style(style: int) -> void:
	mountain_style = clampi(style, 0, 3)
	queue_redraw()

func set_camera_offset(value: float) -> void:
	camera_offset = value
	queue_redraw()

func _process(delta: float) -> void:
	ambience_time = fmod(ambience_time + delta, 60.0)
	ambience_redraw_accumulator += delta
	# Scenic particles and pennants are subtle; cap this layer at ~12.5 redraws/sec.
	# Gameplay controls and climber animation remain independently responsive.
	if ambience_redraw_accumulator >= 0.08:
		ambience_redraw_accumulator = 0.0
		queue_redraw()

func draw_ellipse(cx: float, cy: float, rx: float, ry: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(16):
		var angle: float = TAU * float(i) / 16.0
		points.append(Vector2(cx + cos(angle) * rx, cy + sin(angle) * ry))
	_draw_safe_polygon(points, color)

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
	draw_set_transform(Vector2(0.0, camera_offset * 0.24), 0.0, Vector2.ONE)

	# Trees are drawn in a dedicated foreground decoration layer, above the
	# puzzle buttons but confined to the outer cliff margins.
	if mountain_style == 0:
		for tree_index in range(7):
			var left_side: bool = tree_index % 2 == 0
			var tree_x: float = w * (0.055 + float(tree_index / 2) * 0.047) if left_side else w * (0.945 - float(tree_index / 2) * 0.047)
			var tree_y: float = h * (0.82 + float(tree_index % 3) * 0.035)
			var tree_h: float = h * (0.125 + float(tree_index % 2) * 0.018)
			var trunk_top := Vector2(tree_x, tree_y - tree_h * 0.78)
			draw_line(Vector2(tree_x, tree_y), trunk_top, Color("#493d32", 0.98), 3.0, true)
			for tier in range(4):
				var tier_y: float = tree_y - tree_h * (0.22 + float(tier) * 0.19)
				var tier_w: float = w * (0.018 + float(3 - tier) * 0.006)
				_draw_safe_polygon(PackedVector2Array([
					Vector2(tree_x, tier_y - tree_h * 0.34),
					Vector2(tree_x - tier_w, tier_y + tree_h * 0.13),
					Vector2(tree_x + tier_w, tier_y + tree_h * 0.13)
				]), Color("#18392e", 0.98 - float(tier) * 0.07))
				draw_line(Vector2(tree_x, tier_y - tree_h * 0.22), Vector2(tree_x - tier_w * 0.42, tier_y + tree_h * 0.07), Color("#527b58", 0.62), 1.2, true)
				draw_line(Vector2(tree_x, tier_y - tree_h * 0.22), Vector2(tree_x + tier_w * 0.42, tier_y + tree_h * 0.07), Color("#527b58", 0.62), 1.2, true)

	# Low alpine shrubs and grass tufts soften the transition between forest and rock.
	# They stay on the outer margins, clear of the puzzle route and mine markers.
	if mountain_style == 0:
		for bush in range(8):
			var bush_left: bool = bush % 2 == 0
			var bush_x: float = w * (0.035 + float(bush / 2) * 0.025) if bush_left else w * (0.965 - float(bush / 2) * 0.025)
			var bush_y: float = h * (0.865 + float(bush % 3) * 0.025)
			var bush_w: float = w * (0.020 + float(bush % 2) * 0.006)
			_draw_safe_polygon(PackedVector2Array([
				Vector2(bush_x - bush_w, bush_y + h * 0.010),
				Vector2(bush_x - bush_w * 0.78, bush_y - h * 0.006),
				Vector2(bush_x - bush_w * 0.28, bush_y - h * 0.018),
				Vector2(bush_x + bush_w * 0.12, bush_y - h * 0.026),
				Vector2(bush_x + bush_w, bush_y - h * 0.006),
				Vector2(bush_x + bush_w * 0.78, bush_y + h * 0.014)
			]), Color("#315d3d", 0.96))
			draw_line(Vector2(bush_x - bush_w * 0.55, bush_y), Vector2(bush_x - bush_w * 0.08, bush_y - h * 0.012), Color("#82a96b", 0.76), 1.4, true)
			draw_line(Vector2(bush_x + bush_w * 0.10, bush_y - h * 0.004), Vector2(bush_x + bush_w * 0.62, bush_y - h * 0.016), Color("#9abd7a", 0.68), 1.2, true)
		for tuft in range(12):
			var tuft_left: bool = tuft % 2 == 0
			var tuft_x: float = w * (0.025 + float(tuft / 2) * 0.018) if tuft_left else w * (0.975 - float(tuft / 2) * 0.018)
			var tuft_y: float = h * (0.91 + float(tuft % 3) * 0.012)
			var tuft_color: Color = Color("#789d61", 0.82) if tuft % 2 == 0 else Color("#a4bb78", 0.74)
			draw_line(Vector2(tuft_x, tuft_y), Vector2(tuft_x - w * 0.006, tuft_y - h * 0.018), tuft_color, 1.5, true)
			draw_line(Vector2(tuft_x, tuft_y), Vector2(tuft_x + w * 0.006, tuft_y - h * 0.021), tuft_color, 1.5, true)

	# Small alpine wildflowers and moss cushions add scale and life to the lower slopes.
	# Keep these accents sparse and outside the playable center corridor.
	if mountain_style == 0:
		for flower in range(10):
			var flower_left: bool = flower % 2 == 0
			var flower_x: float = w * (0.045 + float(flower / 2) * 0.017) if flower_left else w * (0.955 - float(flower / 2) * 0.017)
			var flower_y: float = h * (0.855 + float(flower % 3) * 0.025)
			var petal_color: Color = Color("#e8dcae", 0.88) if flower % 2 == 0 else Color("#d8e7d0", 0.86)
			draw_line(Vector2(flower_x, flower_y + h * 0.008), Vector2(flower_x, flower_y - h * 0.006), Color("#668d54", 0.92), 1.0, true)
			draw_circle(Vector2(flower_x, flower_y - h * 0.008), 2.0, petal_color)
			draw_circle(Vector2(flower_x - 2.0, flower_y - h * 0.010), 1.2, petal_color)
			draw_circle(Vector2(flower_x + 2.0, flower_y - h * 0.010), 1.2, petal_color)
		for moss_patch in range(9):
			var patch_left: bool = moss_patch % 2 == 0
			var patch_x: float = w * (0.025 + float(moss_patch / 2) * 0.021) if patch_left else w * (0.975 - float(moss_patch / 2) * 0.021)
			var patch_y: float = h * (0.79 + float(moss_patch % 3) * 0.047)
			_draw_safe_polygon(PackedVector2Array([
				Vector2(patch_x - w * 0.010, patch_y),
				Vector2(patch_x - w * 0.006, patch_y - h * 0.009),
				Vector2(patch_x + w * 0.004, patch_y - h * 0.012),
				Vector2(patch_x + w * 0.012, patch_y - h * 0.003),
				Vector2(patch_x + w * 0.006, patch_y + h * 0.004)
			]), Color("#527a4b", 0.72))

	# Weathered boulders and thin sunlit grass seams make the lower cliff feel less flat.
	# All stones stay tucked against the outer edges, away from the climbing route.
	for rock in range(10):
		var rock_left: bool = rock % 2 == 0
		var rock_x: float = w * (0.035 + float(rock / 2) * 0.022) if rock_left else w * (0.965 - float(rock / 2) * 0.022)
		var rock_y: float = h * (0.735 + float(rock % 4) * 0.043)
		var rock_w: float = w * (0.010 + float(rock % 3) * 0.003)
		var rock_h: float = h * (0.010 + float(rock % 2) * 0.006)
		var stone := PackedVector2Array([
			Vector2(rock_x - rock_w, rock_y + rock_h * 0.35),
			Vector2(rock_x - rock_w * 0.72, rock_y - rock_h * 0.42),
			Vector2(rock_x - rock_w * 0.12, rock_y - rock_h),
			Vector2(rock_x + rock_w * 0.66, rock_y - rock_h * 0.54),
			Vector2(rock_x + rock_w, rock_y + rock_h * 0.38),
			Vector2(rock_x + rock_w * 0.18, rock_y + rock_h * 0.72)
		])
		var stone_color: Color = Color("#263f35", 0.96) if mountain_style == 0 else Color("#344653", 0.94)
		_draw_safe_polygon(stone, stone_color)
		draw_line(Vector2(rock_x - rock_w * 0.58, rock_y - rock_h * 0.30), Vector2(rock_x - rock_w * 0.10, rock_y - rock_h * 0.82), Color("#9ab58a", 0.48) if mountain_style == 0 else Color("#a9c6d4", 0.40), 1.2, true)
		if rock % 3 == 0:
			draw_line(Vector2(rock_x + rock_w * 0.12, rock_y - rock_h * 0.05), Vector2(rock_x + rock_w * 0.58, rock_y + rock_h * 0.25), Color("#101f1d", 0.72), 1.0, true)

	# Soft sunlight catches the upper edges of the lower-slope rocks.
	# Small, irregular grass tufts break up the stone-to-forest transition.
	if mountain_style == 0:
		for grass in range(14):
			var grass_left: bool = grass % 2 == 0
			var grass_x: float = w * (0.035 + float(grass / 2) * 0.014) if grass_left else w * (0.965 - float(grass / 2) * 0.014)
			var grass_y: float = h * (0.755 + float(grass % 4) * 0.044)
			var lean: float = -1.0 if grass % 3 == 0 else 1.0
			var grass_base := Vector2(grass_x, grass_y)
			var grass_tint: Color = Color("#789d61", 0.82) if grass % 2 == 0 else Color("#a3b978", 0.74)
			for blade in range(3):
				var blade_start := grass_base + Vector2(float(blade - 1) * 2.0, 0.0)
				var blade_tip := blade_start + Vector2(lean * (3.0 + float(blade) * 1.2), -h * (0.010 + float((grass + blade) % 3) * 0.003))
				draw_line(blade_start, blade_tip, grass_tint, 1.2, true)
			if grass % 4 == 0:
				draw_circle(grass_base + Vector2(lean * 5.0, -h * 0.008), 1.2, Color("#d9d49b", 0.82))

	# Fern-like alpine plants grow in sheltered cracks along the green cliff margins.
	# Their fine fronds add detail without crossing the playable center.
	if mountain_style == 0:
		for fern in range(8):
			var fern_left: bool = fern % 2 == 0
			var fern_x: float = w * (0.045 + float(fern / 2) * 0.025) if fern_left else w * (0.955 - float(fern / 2) * 0.025)
			var fern_y: float = h * (0.705 + float(fern % 3) * 0.052)
			var fern_scale: float = 0.72 + float(fern % 3) * 0.16
			var stem_end := Vector2(fern_x, fern_y - h * 0.020 * fern_scale)
			draw_line(Vector2(fern_x, fern_y), stem_end, Color("#527a49", 0.90), 1.2, true)
			for frond in range(4):
				var t: float = float(frond + 1) / 5.0
				var stem_point: Vector2 = Vector2(fern_x, fern_y).lerp(stem_end, t)
				var side: float = -1.0 if frond % 2 == 0 else 1.0
				var leaf_end := stem_point + Vector2(side * w * 0.010 * fern_scale, -h * 0.004 * fern_scale)
				draw_line(stem_point, leaf_end, Color("#7fa66a", 0.88), 1.5, true)
				draw_line(leaf_end, leaf_end + Vector2(-side * w * 0.003, -h * 0.003), Color("#a8c584", 0.72), 0.9, true)

	# Fine lichen flecks settle into shaded cracks on the exposed green rock.
	# Their restrained warm/cool tones create close-up texture without visual clutter.
	if mountain_style == 0:
		for lichen in range(18):
			var lichen_left: bool = lichen % 2 == 0
			var lichen_x: float = w * (0.028 + float(lichen / 2) * 0.012) if lichen_left else w * (0.972 - float(lichen / 2) * 0.012)
			var lichen_y: float = h * (0.665 + float((lichen * 3) % 9) * 0.027)
			var lichen_size: float = 1.0 + float(lichen % 3) * 0.55
			var lichen_color: Color = Color("#a2ad70", 0.66) if lichen % 3 == 0 else Color("#6f9870", 0.62)
			draw_circle(Vector2(lichen_x, lichen_y), lichen_size, lichen_color)
			if lichen % 4 == 0:
				draw_circle(Vector2(lichen_x + 2.0, lichen_y - 1.0), lichen_size * 0.58, Color("#c3bd83", 0.48))

	# A few tiny alpine blossoms brighten sheltered ledges above the forest line.
	# Petals are deliberately small and sparse so the mountain remains the focus.
	if mountain_style == 0:
		for bloom in range(9):
			var bloom_left: bool = bloom % 2 == 0
			var bloom_x: float = w * (0.055 + float(bloom / 2) * 0.022) if bloom_left else w * (0.945 - float(bloom / 2) * 0.022)
			var bloom_y: float = h * (0.675 + float((bloom * 2) % 5) * 0.039)
			var bloom_center := Vector2(bloom_x, bloom_y)
			var petal: Color = Color("#f0dfb5", 0.88) if bloom % 2 == 0 else Color("#d8e7d5", 0.86)
			draw_line(bloom_center + Vector2(0.0, 5.0), bloom_center + Vector2(0.0, 1.0), Color("#668d54", 0.90), 1.0, true)
			for petal_index in range(4):
				var angle: float = TAU * float(petal_index) / 4.0
				draw_circle(bloom_center + Vector2(cos(angle) * 2.4, sin(angle) * 2.4), 1.5, petal)
			draw_circle(bloom_center, 1.0, Color("#d3ad62", 0.92))

	# A few pale granite chips and warm mineral flecks catch light on the exposed lower cliffs.
	# Keep the pattern sparse and restricted to the outer margins.
	for mineral in range(16):
		var mineral_left: bool = mineral % 2 == 0
		var mineral_x: float = w * (0.032 + float(mineral / 2) * 0.013) if mineral_left else w * (0.968 - float(mineral / 2) * 0.013)
		var mineral_y: float = h * (0.625 + float((mineral * 5) % 11) * 0.026)
		var fleck_size: float = 1.0 + float(mineral % 3) * 0.65
		var fleck_color: Color = Color("#c3b99a", 0.56) if mineral % 3 == 0 else Color("#a7b58b", 0.48)
		draw_line(Vector2(mineral_x - fleck_size, mineral_y), Vector2(mineral_x + fleck_size * 1.4, mineral_y - fleck_size * 0.55), fleck_color, 1.0, true)
		if mineral % 4 == 0:
			draw_circle(Vector2(mineral_x + 2.0, mineral_y + 1.0), fleck_size * 0.55, Color("#e0d7bd", 0.50))

	# Integrated lower-slope scenery pass: layered rock shelves, rooted shrubs,
	# and a few larger alpine plants make the foreground read as one landscape.
	# All forms stay in the side margins so the 7x7 route remains unobstructed.
	for shelf in range(6):
		var shelf_left: bool = shelf % 2 == 0
		var shelf_x: float = w * (0.025 + float(shelf / 2) * 0.030) if shelf_left else w * (0.975 - float(shelf / 2) * 0.030)
		var shelf_y: float = h * (0.605 + float(shelf % 3) * 0.092)
		var shelf_w: float = w * (0.030 + float(shelf % 2) * 0.012)
		var shelf_h: float = h * (0.012 + float(shelf % 3) * 0.004)
		var shelf_shape := PackedVector2Array([
			Vector2(shelf_x - shelf_w, shelf_y + shelf_h * 0.35),
			Vector2(shelf_x - shelf_w * 0.62, shelf_y - shelf_h * 0.50),
			Vector2(shelf_x - shelf_w * 0.12, shelf_y - shelf_h),
			Vector2(shelf_x + shelf_w * 0.56, shelf_y - shelf_h * 0.42),
			Vector2(shelf_x + shelf_w, shelf_y + shelf_h * 0.45),
			Vector2(shelf_x + shelf_w * 0.20, shelf_y + shelf_h * 0.82)
		])
		var shelf_base: Color = Color("#263f35", 0.96) if mountain_style == 0 else Color("#263847", 0.94)
		var shelf_lit: Color = Color("#819b70", 0.58) if mountain_style == 0 else Color("#91aebe", 0.48)
		_draw_safe_polygon(shelf_shape, shelf_base)
		draw_line(Vector2(shelf_x - shelf_w * 0.62, shelf_y - shelf_h * 0.50), Vector2(shelf_x - shelf_w * 0.12, shelf_y - shelf_h), shelf_lit, 1.6, true)
		draw_line(Vector2(shelf_x - shelf_w * 0.12, shelf_y - shelf_h), Vector2(shelf_x + shelf_w * 0.56, shelf_y - shelf_h * 0.42), shelf_lit.darkened(0.12), 1.2, true)
		if shelf % 2 == 0:
			for pebble in range(3):
				var pebble_pos := Vector2(shelf_x + float(pebble - 1) * shelf_w * 0.34, shelf_y + shelf_h * 0.24)
				draw_circle(pebble_pos, 1.4 + float(pebble % 2), Color("#a6b49a", 0.55))

	# Fuller clumps of alpine groundcover soften the transition into the forest.
	for clump in range(10):
		var clump_left: bool = clump % 2 == 0
		var clump_x: float = w * (0.035 + float(clump / 2) * 0.020) if clump_left else w * (0.965 - float(clump / 2) * 0.020)
		var clump_y: float = h * (0.835 + float(clump % 4) * 0.026)
		var clump_w: float = w * (0.012 + float(clump % 3) * 0.004)
		var clump_color: Color = Color("#315c3c", 0.94) if mountain_style == 0 else Color("#344b58", 0.88)
		for tuft in range(3):
			var tuft_x: float = clump_x + float(tuft - 1) * clump_w * 0.58
			var tuft_h: float = h * (0.012 + float((clump + tuft) % 3) * 0.004)
			_draw_safe_polygon(PackedVector2Array([
				Vector2(tuft_x - clump_w * 0.52, clump_y),
				Vector2(tuft_x - clump_w * 0.18, clump_y - tuft_h * 0.70),
				Vector2(tuft_x, clump_y - tuft_h),
				Vector2(tuft_x + clump_w * 0.16, clump_y - tuft_h * 0.56),
				Vector2(tuft_x + clump_w * 0.54, clump_y)
			]), clump_color.lightened(float(tuft) * 0.08))
		if clump % 3 == 0:
			draw_circle(Vector2(clump_x, clump_y - h * 0.006), 1.5, Color("#b7c18b", 0.78) if mountain_style == 0 else Color("#a9c6d4", 0.64))

	# Sun catches a handful of wet stone edges close to the waterfall basin.
	if mountain_style == 0:
		for wet_stone in range(5):
			var wet_x: float = w * (0.735 + float(wet_stone) * 0.022)
			var wet_y: float = h * (0.755 + float(wet_stone % 2) * 0.018)
			draw_line(Vector2(wet_x, wet_y), Vector2(wet_x + w * 0.009, wet_y - h * 0.004), Color("#b5d9bd", 0.62), 1.4, true)
			draw_circle(Vector2(wet_x + w * 0.004, wet_y + h * 0.004), 1.2, Color("#5a9b9b", 0.58))

	# Broad alpine waterfall embedded in the right-hand green cliff.
	# A filled, curved water sheet replaces the thin fence-like appearance.
	var water_left: float = w * 0.755
	var water_right: float = w * 0.845
	var water_top: float = h * 0.425
	var water_bottom: float = h * 0.765
	var water_color: Color = Color("#72c9dc") if mountain_style == 0 else Color("#a9e8f6")
	var water_sway: float = sin(ambience_time * 0.72) * w * 0.004
	var cascade := PackedVector2Array([
		Vector2(water_left + w * 0.018, water_top),
		Vector2(water_right - w * 0.008, water_top + h * 0.012),
		Vector2(water_right + water_sway, water_top + h * 0.075),
		Vector2(water_right - w * 0.018 + water_sway, water_top + h * 0.135),
		Vector2(water_right - w * 0.006, water_top + h * 0.205),
		Vector2(water_right - w * 0.026, water_top + h * 0.275),
		Vector2(water_right - w * 0.012, water_bottom),
		Vector2(water_left - w * 0.018, water_bottom - h * 0.006),
		Vector2(water_left + w * 0.002, water_top + h * 0.265),
		Vector2(water_left - w * 0.012, water_top + h * 0.185),
		Vector2(water_left + w * 0.008, water_top + h * 0.105)
	])
	_draw_safe_polygon(cascade, Color(water_color.r, water_color.g, water_color.b, 0.90))
	# Natural rock shoulders frame the cascade and visually anchor it to the cliff.
	var bank_dark: Color = Color("#1b352e", 0.94) if mountain_style == 0 else Color("#263d4b", 0.92)
	var bank_lit: Color = Color("#8ca77a", 0.66) if mountain_style == 0 else Color("#a8c7d6", 0.58)
	_draw_safe_polygon(PackedVector2Array([
		Vector2(water_left - w * 0.025, water_top + h * 0.035),
		Vector2(water_left + w * 0.005, water_top - h * 0.018),
		Vector2(water_left + w * 0.018, water_top + h * 0.012),
		Vector2(water_left + w * 0.004, water_top + h * 0.095),
		Vector2(water_left - w * 0.030, water_top + h * 0.115)
	]), bank_dark)
	draw_polyline(PackedVector2Array([
		Vector2(water_left - w * 0.022, water_top + h * 0.045),
		Vector2(water_left - w * 0.004, water_top + h * 0.008),
		Vector2(water_left + w * 0.012, water_top + h * 0.020)
	]), bank_lit, 2.0, true)
	_draw_safe_polygon(PackedVector2Array([
		Vector2(water_right - w * 0.012, water_top + h * 0.018),
		Vector2(water_right + w * 0.020, water_top + h * 0.045),
		Vector2(water_right + w * 0.032, water_top + h * 0.145),
		Vector2(water_right + w * 0.008, water_top + h * 0.185),
		Vector2(water_right - w * 0.012, water_top + h * 0.120)
	]), bank_dark)
	draw_polyline(PackedVector2Array([
		Vector2(water_right + w * 0.014, water_top + h * 0.060),
		Vector2(water_right + w * 0.024, water_top + h * 0.105),
		Vector2(water_right + w * 0.010, water_top + h * 0.155)
	]), bank_lit, 1.7, true)
	# Deep turquoise edge and bright broken crest tie the water to the rock.
	draw_polyline(PackedVector2Array([
		Vector2(water_left + w * 0.014, water_top + h * 0.008),
		Vector2(water_left + w * 0.004, water_top + h * 0.12),
		Vector2(water_left + w * 0.015, water_top + h * 0.235),
		Vector2(water_left + w * 0.004, water_bottom - h * 0.012)
	]), Color("#367f91", 0.82), 3.2, true)
	draw_line(Vector2(water_left + w * 0.016, water_top), Vector2(water_right - w * 0.010, water_top + h * 0.012), Color("#e6fbff", 0.88), 2.6, true)
	# A shaded central current and long broken ribbons make the cascade read as flowing water.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(water_left + w * 0.034, water_top + h * 0.018),
		Vector2(water_left + w * 0.052, water_top + h * 0.030),
		Vector2(water_left + w * 0.061, water_bottom - h * 0.018),
		Vector2(water_left + w * 0.040, water_bottom - h * 0.008)
	]), Color("#287b91", 0.34))
	for stream in range(6):
		var stream_x: float = water_left + w * (0.012 + float(stream) * 0.012)
		var sway: float = sin(ambience_time * 1.7 + float(stream) * 0.82) * w * 0.004
		var phase: float = sin(ambience_time * 1.15 + float(stream) * 0.7)
		var stream_color: Color = Color("#f0fdff", 0.78) if stream % 2 == 0 else Color("#d4f5fb", 0.58)
		draw_polyline(PackedVector2Array([
			Vector2(stream_x, water_top + h * 0.025),
			Vector2(stream_x + sway, water_top + h * 0.105),
			Vector2(stream_x - sway * 0.45, water_top + h * 0.195),
			Vector2(stream_x + sway * 0.7 + phase * w * 0.002, water_bottom - h * 0.018)
		]), stream_color, 1.4 if stream % 2 == 0 else 1.0, true)
	# A wider natural plunge pool with a soft turquoise center and moving foam.
	_draw_safe_polygon(PackedVector2Array([
		Vector2(water_left - w * 0.030, water_bottom - h * 0.006),
		Vector2(water_left - w * 0.012, water_bottom - h * 0.030),
		Vector2(water_left + w * 0.028, water_bottom - h * 0.034),
		Vector2(water_right + w * 0.030, water_bottom - h * 0.012),
		Vector2(water_right + w * 0.018, water_bottom + h * 0.020),
		Vector2(water_left + w * 0.006, water_bottom + h * 0.026)
	]), Color("#3f91a6", 0.78))
	# Foreground stones and reflected light give the plunge pool a clear shoreline.
	for pool_stone in range(7):
		var stone_t: float = float(pool_stone) / 6.0
		var stone_x: float = lerpf(water_left - w * 0.018, water_right + w * 0.020, stone_t)
		var stone_y: float = water_bottom + h * (0.018 + float(pool_stone % 2) * 0.010)
		var stone_w: float = w * (0.006 + float(pool_stone % 3) * 0.002)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(stone_x - stone_w, stone_y), Vector2(stone_x - stone_w * 0.55, stone_y - h * 0.010),
			Vector2(stone_x + stone_w * 0.52, stone_y - h * 0.008), Vector2(stone_x + stone_w, stone_y + h * 0.003),
			Vector2(stone_x, stone_y + h * 0.006)
		]), bank_dark)
		draw_line(Vector2(stone_x - stone_w * 0.45, stone_y - h * 0.006), Vector2(stone_x + stone_w * 0.32, stone_y - h * 0.007), bank_lit, 1.0, true)
	draw_arc(Vector2((water_left + water_right) * 0.5, water_bottom + h * 0.004), w * 0.043, 0.12, 3.02, 24, Color("#dffaff", 0.72), 1.8, true)
	for foam in range(8):
		var foam_x: float = water_left - w * 0.018 + float(foam) * w * 0.012
		var foam_y: float = water_bottom + sin(ambience_time * 3.0 + float(foam) * 0.8) * h * 0.006
		draw_circle(Vector2(foam_x, foam_y), 1.6 + float(foam % 3) * 0.6, Color("#effcff", 0.84))
	# Fine waterfall mist drifts sideways above the plunge pool in soft, changing veils.
	for veil in range(3):
		var veil_phase: float = fposmod(ambience_time * (0.10 + float(veil) * 0.025) + float(veil) * 0.31, 1.0)
		var veil_x: float = water_left + w * (0.012 + veil_phase * 0.11)
		var veil_y: float = water_bottom - h * (0.018 + float(veil) * 0.012) - sin(veil_phase * PI) * h * 0.025
		var veil_alpha: float = 0.045 + sin(veil_phase * PI) * 0.055
		var veil_color: Color = Color("#dffaff", veil_alpha)
		draw_circle(Vector2(veil_x, veil_y), w * 0.010, veil_color)
		draw_circle(Vector2(veil_x + w * 0.012, veil_y - h * 0.008), w * 0.007, Color("#eafcff", veil_alpha * 0.72))
		draw_line(Vector2(veil_x - w * 0.008, veil_y + h * 0.006), Vector2(veil_x + w * 0.018, veil_y + h * 0.002), Color("#dffaff", veil_alpha * 0.9), 1.2, true)
	# Tiny spray droplets rise and fall around the impact point.
	for drop in range(4):
		var drop_phase: float = fposmod(ambience_time * 0.65 + float(drop) * 0.25, 1.0)
		var drop_x: float = water_left + w * (0.012 + float(drop) * 0.014)
		var drop_y: float = water_bottom - h * (0.018 + sin(drop_phase * PI) * 0.035)
		draw_circle(Vector2(drop_x, drop_y), 1.2, Color("#dffaff", 0.74))

	# The plunge pool feeds a narrow alpine stream along the outer right margin.
	# Its curved banks, shallow stones and moving highlights make the waterfall
	# feel connected to the surrounding landscape rather than ending abruptly.
	if mountain_style == 0:
		var stream_start := Vector2(water_right + w * 0.006, water_bottom + h * 0.012)
		var stream_end := Vector2(w * 0.985, h * 0.965)
		var stream_mid := Vector2(w * 0.925, h * 0.865)
		_draw_safe_polygon(PackedVector2Array([
			stream_start + Vector2(-w * 0.010, 0.0),
			Vector2(w * 0.875, h * 0.815),
			Vector2(w * 0.905, h * 0.855),
			Vector2(w * 0.945, h * 0.915),
			stream_end + Vector2(0.0, h * 0.008),
			stream_end + Vector2(-w * 0.035, h * 0.004),
			Vector2(w * 0.915, h * 0.895),
			Vector2(w * 0.885, h * 0.845),
			stream_start + Vector2(w * 0.008, h * 0.010)
		]), Color("#347f91", 0.78))
		draw_polyline(PackedVector2Array([
			stream_start, Vector2(w * 0.885, h * 0.825), stream_mid, stream_end
		]), Color("#9fe1e4", 0.62), 2.0, true)
		for ripple in range(6):
			var ripple_t: float = fposmod(ambience_time * 0.22 + float(ripple) * 0.17, 1.0)
			var ripple_pos: Vector2 = stream_start.lerp(stream_end, ripple_t)
			var ripple_width: float = w * (0.008 + float(ripple % 3) * 0.003)
			draw_line(ripple_pos + Vector2(-ripple_width, 0.0), ripple_pos + Vector2(ripple_width, -h * 0.003), Color("#e1fbf5", 0.55), 1.3, true)
		for bank_rock in range(5):
			var bank_x: float = w * (0.875 + float(bank_rock) * 0.022)
			var bank_y: float = h * (0.825 + float(bank_rock) * 0.028)
			_draw_safe_polygon(PackedVector2Array([
				Vector2(bank_x - w * 0.009, bank_y + h * 0.006),
				Vector2(bank_x - w * 0.006, bank_y - h * 0.008),
				Vector2(bank_x + w * 0.006, bank_y - h * 0.006),
				Vector2(bank_x + w * 0.010, bank_y + h * 0.005)
			]), Color("#29483d", 0.94))
			draw_line(Vector2(bank_x - w * 0.004, bank_y - h * 0.005), Vector2(bank_x + w * 0.004, bank_y - h * 0.006), Color("#91ad7b", 0.62), 1.2, true)
	# Dis sol etekte kucuk bir dagci mola noktasi: cadir, fener ve tas sinir.
	# Kamp yalnizca dekoratif katmandadir; bulmaca hucrelerine girmez.
	var camp_center := Vector2(w * 0.125, h * 0.925)
	var tent_base: float = camp_center.y
	var tent_width: float = w * 0.075
	var tent_height: float = h * 0.055
	_draw_safe_polygon(PackedVector2Array([
		Vector2(camp_center.x - tent_width * 0.58, tent_base),
		Vector2(camp_center.x - tent_width * 0.12, tent_base - tent_height * 0.92),
		Vector2(camp_center.x + tent_width * 0.58, tent_base)
	]), Color("#a94e2c", 0.98))
	_draw_safe_polygon(PackedVector2Array([
		Vector2(camp_center.x - tent_width * 0.12, tent_base - tent_height * 0.92),
		Vector2(camp_center.x + tent_width * 0.58, tent_base),
		Vector2(camp_center.x + tent_width * 0.10, tent_base)
	]), Color("#e0a34c", 0.98))
	draw_line(Vector2(camp_center.x - tent_width * 0.12, tent_base - tent_height * 0.92), Vector2(camp_center.x - tent_width * 0.12, tent_base), Color("#f4d49a", 0.86), 1.4, true)
	_draw_safe_polygon(PackedVector2Array([
		Vector2(camp_center.x - tent_width * 0.10, tent_base),
		Vector2(camp_center.x + tent_width * 0.08, tent_base - tent_height * 0.43),
		Vector2(camp_center.x + tent_width * 0.23, tent_base)
	]), Color("#3b2520", 0.96))
	var lantern_pos := camp_center + Vector2(tent_width * 0.82, -tent_height * 0.42)
	draw_circle(lantern_pos, 6.0, Color("#ffc66e", 0.12))
	draw_circle(lantern_pos, 2.2, Color("#ffd58a", 0.94))
	draw_line(lantern_pos + Vector2(0.0, -7.0), lantern_pos + Vector2(0.0, 5.0), Color("#b9c4c5", 0.88), 1.3, true)
	for camp_stone in range(5):
		var stone_x: float = camp_center.x - tent_width * 0.60 + float(camp_stone) * tent_width * 0.30
		var stone_y: float = tent_base + h * 0.004
		draw_circle(Vector2(stone_x, stone_y), 2.0 + float(camp_stone % 2), Color("#35463c", 0.96))

	# Small summit-route cairns and weathered trail markers enrich the outer cliff margins.
	# They remain outside the 7x7 puzzle corridor and never encode a safe route.
	for cairn in range(3):
		var cairn_left: bool = cairn % 2 == 0
		var cairn_x: float = w * (0.075 + float(cairn) * 0.018) if cairn_left else w * (0.925 - float(cairn) * 0.018)
		var cairn_y: float = h * (0.575 + float(cairn) * 0.105)
		var cairn_scale: float = 0.72 + float(cairn % 2) * 0.18
		for stone_layer in range(3):
			var layer_w: float = w * (0.018 - float(stone_layer) * 0.003) * cairn_scale
			var layer_h: float = h * (0.010 - float(stone_layer) * 0.0015) * cairn_scale
			var layer_y: float = cairn_y - float(stone_layer) * layer_h * 1.45
			_draw_safe_polygon(PackedVector2Array([
				Vector2(cairn_x - layer_w, layer_y + layer_h * 0.20),
				Vector2(cairn_x - layer_w * 0.68, layer_y - layer_h * 0.52),
				Vector2(cairn_x + layer_w * 0.48, layer_y - layer_h * 0.62),
				Vector2(cairn_x + layer_w, layer_y + layer_h * 0.18),
				Vector2(cairn_x + layer_w * 0.18, layer_y + layer_h * 0.52)
			]), Color("#263b34", 0.96) if mountain_style == 0 else Color("#344653", 0.94))
			draw_line(Vector2(cairn_x - layer_w * 0.58, layer_y - layer_h * 0.35), Vector2(cairn_x + layer_w * 0.35, layer_y - layer_h * 0.48), Color("#b6c5ad", 0.62), 1.1, true)
	# A pair of small red-and-ivory trail blazes on the exposed side rock.
	for blaze in range(2):
		var blaze_x: float = w * (0.105 if blaze == 0 else 0.895)
		var blaze_y: float = h * (0.535 + float(blaze) * 0.155)
		draw_line(Vector2(blaze_x, blaze_y + h * 0.018), Vector2(blaze_x, blaze_y - h * 0.012), Color("#18251f", 0.92), 3.2, true)
		_draw_safe_polygon(PackedVector2Array([
			Vector2(blaze_x - w * 0.009, blaze_y - h * 0.012),
			Vector2(blaze_x + w * 0.009, blaze_y - h * 0.012),
			Vector2(blaze_x + w * 0.007, blaze_y + h * 0.004),
			Vector2(blaze_x - w * 0.007, blaze_y + h * 0.004)
		]), Color("#e8dfc7", 0.94))
		draw_line(Vector2(blaze_x - w * 0.006, blaze_y - h * 0.004), Vector2(blaze_x + w * 0.006, blaze_y - h * 0.004), Color("#a94b4b", 0.96), 2.2, true)

	# Rich alpine cliff-edge groundcover: layered moss pads, hardy grass and tiny flowers.
	# All clusters stay on the outer margins, clear of the climbing grid.
	for patch in range(8):
		var patch_left: bool = patch % 2 == 0
		var patch_x: float = w * (0.035 + float(patch / 2) * 0.018) if patch_left else w * (0.965 - float(patch / 2) * 0.018)
		var patch_y: float = h * (0.49 + float((patch * 3) % 5) * 0.075)
		var patch_scale: float = 0.72 + float(patch % 3) * 0.16
		var moss_tint: Color = Color("#527b4b", 0.82) if mountain_style == 0 else Color("#71818a", 0.68)
		draw_ellipse(patch_x, patch_y, w * 0.016 * patch_scale, h * 0.006 * patch_scale, moss_tint)
		for blade in range(4):
			var blade_x: float = patch_x + w * (float(blade) - 1.5) * 0.004 * patch_scale
			var blade_h: float = h * (0.012 + float((blade + patch) % 3) * 0.004) * patch_scale
			var blade_dir: float = -1.0 if (blade + patch) % 2 == 0 else 1.0
			draw_line(Vector2(blade_x, patch_y), Vector2(blade_x + blade_dir * w * 0.004, patch_y - blade_h), Color("#9ebd75", 0.76) if mountain_style == 0 else Color("#b5c5ca", 0.58), 1.1, true)
		if patch % 3 == 0:
			var bloom_center := Vector2(patch_x + w * 0.006, patch_y - h * 0.008)
			draw_line(bloom_center + Vector2(0.0, h * 0.008), bloom_center + Vector2(0.0, h * 0.018), Color("#6c8954", 0.9), 1.0, true)
			for petal in range(5):
				var petal_angle: float = TAU * float(petal) / 5.0
				draw_circle(bloom_center + Vector2(cos(petal_angle), sin(petal_angle)) * 2.0, 1.0, Color("#f0dfb8", 0.92))
			draw_circle(bloom_center, 0.9, Color("#d3a65d", 0.98))

	# Weathered safety-rope sections frame the outer climbing approach.
	# They are scenic boundary details only, not a suggested route or safe-tile hint.
	for rail_side in range(2):
		var rail_x: float = w * (0.055 if rail_side == 0 else 0.945)
		var rail_top: float = h * 0.485
		var rail_bottom: float = h * 0.715
		var rail_points := PackedVector2Array()
		for post in range(5):
			var post_t: float = float(post) / 4.0
			var post_x: float = rail_x + sin(post_t * PI * 1.4 + float(rail_side)) * w * 0.012
			var post_y: float = lerpf(rail_top, rail_bottom, post_t)
			rail_points.append(Vector2(post_x, post_y - h * 0.018))
			# Dark iron foot and weathered timber/metal upright.
			draw_line(Vector2(post_x, post_y + h * 0.012), Vector2(post_x, post_y - h * 0.025), Color("#18231f", 0.98), 4.2, true)
			draw_line(Vector2(post_x - 1.0, post_y + h * 0.006), Vector2(post_x - 1.0, post_y - h * 0.022), Color("#8b9a83", 0.82), 1.2, true)
			draw_circle(Vector2(post_x, post_y - h * 0.025), 2.6, Color("#c3c9b7", 0.94))
			draw_circle(Vector2(post_x, post_y - h * 0.025), 1.0, Color("#39443e", 0.98))
		draw_polyline(rail_points, Color("#171d20", 0.94), 4.0, false)
		draw_polyline(rail_points + PackedVector2Array([Vector2(0.0, -1.2)]), Color("#d2b18a", 0.82), 1.5, false)
		# Short hanging rope tails and bright knots make the boundary hardware legible.
		for knot in range(4):
			var knot_pos: Vector2 = rail_points[knot + 1].lerp(rail_points[knot], 0.28)
			draw_circle(knot_pos, 2.2, Color("#d8c29d", 0.96))
			draw_line(knot_pos, knot_pos + Vector2(0.0, h * 0.014), Color("#b99a77", 0.88), 1.4, true)
	# Small reflective route pennants sit on the outer posts, away from the puzzle cells.
	for pennant in range(2):
		var pennant_x: float = w * (0.055 if pennant == 0 else 0.945)
		var pennant_y: float = h * 0.515
		var pennant_dir: float = 1.0 if pennant == 0 else -1.0
		draw_line(Vector2(pennant_x, pennant_y + h * 0.012), Vector2(pennant_x, pennant_y - h * 0.055), Color("#26302c", 0.98), 2.0, true)
		var pennant_wave: float = sin(ambience_time * 2.25 + float(pennant) * 0.8) * w * 0.006
		_draw_safe_polygon(PackedVector2Array([
			Vector2(pennant_x, pennant_y - h * 0.052),
			Vector2(pennant_x + pennant_dir * w * 0.034 + pennant_wave, pennant_y - h * 0.043),
			Vector2(pennant_x + pennant_dir * w * 0.024 + pennant_wave * 0.72, pennant_y - h * 0.020),
			Vector2(pennant_x, pennant_y - h * 0.028)
		]), Color("#a9474b", 0.96))
		draw_line(Vector2(pennant_x, pennant_y - h * 0.052), Vector2(pennant_x + pennant_dir * w * 0.027 + pennant_wave * 0.85, pennant_y - h * 0.043), Color("#f0d9c0", 0.78), 1.0, true)

	# High-altitude crosswind carries fine snow across the exposed outer margins.
	# The central 7x7 climbing route stays clear and readable.
	var gust_strength: float = 0.5 + 0.5 * sin(ambience_time * 0.62)
	for stream in range(5):
		var stream_phase: float = fposmod(ambience_time * (0.045 + float(stream % 3) * 0.012) + float(stream) * 0.21, 1.0)
		var stream_x: float = w * (0.08 + stream_phase * 0.80)
		var stream_y: float = h * (0.105 + float(stream % 3) * 0.032)
		var stream_length: float = w * (0.022 + float(stream % 2) * 0.012)
		var stream_alpha: float = (0.07 + gust_strength * 0.09) if mountain_style >= 2 else (0.035 + gust_strength * 0.055)
		draw_polyline(PackedVector2Array([
			Vector2(stream_x, stream_y),
			Vector2(stream_x + stream_length * 0.55, stream_y - h * 0.004),
			Vector2(stream_x + stream_length, stream_y + h * 0.002)
		]), Color("#eaf7fb", stream_alpha), 1.0 + gust_strength * 0.45, true)
	for flake in range(18):
		var flake_phase: float = fposmod(ambience_time * (0.07 + float(flake % 4) * 0.018) + float(flake) * 0.137, 1.0)
		var flake_x: float = w * (0.035 if flake % 2 == 0 else 0.965) + sin(ambience_time * 0.55 + float(flake)) * w * 0.012
		var flake_y: float = h * (0.20 + flake_phase * 0.48)
		var flake_alpha: float = (0.16 + gust_strength * 0.20) if mountain_style >= 2 else (0.09 + gust_strength * 0.12)
		draw_circle(Vector2(flake_x, flake_y), 0.65 + float(flake % 3) * 0.22, Color("#edf8fb", flake_alpha))
		draw_line(Vector2(flake_x - w * 0.003, flake_y), Vector2(flake_x + w * 0.003, flake_y - h * 0.003), Color("#edf8fb", flake_alpha * 0.55), 0.7, true)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
