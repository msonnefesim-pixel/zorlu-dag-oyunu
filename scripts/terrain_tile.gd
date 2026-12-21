extends Button

var terrain_color: Color = Color("#46515c")
var mountain_style: int = 0
var tile_seed: int = 0
var climb_target: bool = false
var climbed_path: bool = false
var contact_impact: float = 0.0

func set_climbed_path(value: bool) -> void:
	climbed_path = value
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

func set_climb_target(value: bool) -> void:
	climb_target = value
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
	var n: float = float(tile_seed % 5) * 0.018
	var points := PackedVector2Array([
		Vector2(w * 0.08, h * 0.48), Vector2(w * (0.18 + n), h * 0.16),
		Vector2(w * 0.48, h * 0.06), Vector2(w * 0.80, h * 0.17),
		Vector2(w * 0.96, h * 0.48), Vector2(w * 0.79, h * 0.83),
		Vector2(w * 0.48, h * 0.94), Vector2(w * 0.17, h * 0.82)
	])
	var dark := terrain_color.darkened(0.52)
	var lit := terrain_color.lightened(0.22)
	var depth := PackedVector2Array()
	for point in points:
		depth.append(point + Vector2(0, h * 0.13))
	draw_colored_polygon(depth, Color("#101820", 0.72))
	draw_colored_polygon(points, Color(dark.r, dark.g, dark.b, 0.90))
	var inner := PackedVector2Array([
		Vector2(w * 0.12, h * 0.47), Vector2(w * 0.22, h * 0.21),
		Vector2(w * 0.49, h * 0.13), Vector2(w * 0.78, h * 0.23),
		Vector2(w * 0.87, h * 0.48), Vector2(w * 0.74, h * 0.75),
		Vector2(w * 0.48, h * 0.83), Vector2(w * 0.22, h * 0.73)
	])
	draw_colored_polygon(inner, Color(terrain_color.r, terrain_color.g, terrain_color.b, 0.88))
	# Faceted stone planes add broad natural volume to every climbing hold.
	var facet_a: float = 0.22 + float(tile_seed % 4) * 0.035
	var facet_b: float = 0.48 + float((tile_seed * 3) % 4) * 0.025
	var facet_c: float = 0.72 - float((tile_seed * 5) % 3) * 0.025
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.14, h * 0.46), Vector2(w * facet_a, h * 0.22),
		Vector2(w * 0.49, h * 0.14), Vector2(w * facet_b, h * 0.48),
		Vector2(w * 0.40, h * 0.62)
	]), Color(lit.r, lit.g, lit.b, 0.28))
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * facet_b, h * 0.48), Vector2(w * 0.86, h * 0.48),
		Vector2(w * 0.74, h * 0.74), Vector2(w * 0.48, h * 0.82),
		Vector2(w * 0.40, h * 0.62)
	]), Color(dark.r, dark.g, dark.b, 0.24))
	# Fine mineral seams vary by rock seed, keeping the 7x7 logic untouched.
	for seam in range(2):
		var seam_x: float = w * (0.25 + float((tile_seed * 7 + seam * 31) % 42) / 100.0)
		var seam_y: float = h * (0.32 + float((tile_seed * 3 + seam * 19) % 25) / 100.0)
		draw_line(Vector2(seam_x, seam_y), Vector2(seam_x + w * 0.12, seam_y + h * 0.075), Color(lit.r, lit.g, lit.b, 0.20), 1.0, true)
	if mountain_style < 2:
		# Weathered warm cliffs carry subtle mineral and lichen stains.
		var stain_x: float = w * (0.24 + float(tile_seed % 5) * 0.09)
		var stain_y: float = h * (0.28 + float((tile_seed * 3) % 4) * 0.08)
		draw_colored_polygon(PackedVector2Array([
			Vector2(stain_x, stain_y), Vector2(stain_x + w * 0.10, stain_y - h * 0.025),
			Vector2(stain_x + w * 0.16, stain_y + h * 0.018),
			Vector2(stain_x + w * 0.04, stain_y + h * 0.045)
		]), Color("#78805a", 0.16 if mountain_style == 0 else 0.10))
	else:
		# Cold rock catches thin frost along exposed upper facets.
		draw_line(Vector2(w * 0.20, h * 0.24), Vector2(w * 0.43, h * 0.19), Color("#f0fbff", 0.42), 1.3, true)
		draw_line(Vector2(w * 0.57, h * 0.23), Vector2(w * 0.78, h * 0.30), Color("#dff6ff", 0.30), 1.1, true)
	draw_line(Vector2(w * 0.20, h * 0.23), Vector2(w * 0.48, h * 0.13), lit, 1.8, true)
	draw_line(Vector2(w * 0.48, h * 0.13), Vector2(w * 0.77, h * 0.23), lit.darkened(0.12), 1.3, true)
	# Small protruding ledges give the climber visible places to grip and brace boots.
	var hold_tint: Color = terrain_color.lightened(0.34)
	var hold_shadow: Color = terrain_color.darkened(0.62)
	var hold_shift: float = float(tile_seed % 3) * 0.035
	var hold_a := Vector2(w * (0.24 + hold_shift), h * 0.43)
	var hold_b := Vector2(w * (0.72 - hold_shift), h * 0.55)
	var hold_c := Vector2(w * 0.43, h * 0.76)
	var hold_points: Array[Vector2] = [hold_a, hold_b, hold_c]
	for hold_index in range(hold_points.size()):
		var hold: Vector2 = hold_points[hold_index] + Vector2(0.0, contact_impact * 2.4)
		var hold_width: float = w * (0.092 + float((tile_seed + hold_index * 3) % 3) * 0.014)
		# Each grip is a raised stone lip with a dark underside, not a flat stripe.
		var lip_shadow := PackedVector2Array([
			hold + Vector2(-hold_width, h * 0.012),
			hold + Vector2(hold_width * 0.82, h * 0.012),
			hold + Vector2(hold_width * 1.16, h * 0.092),
			hold + Vector2(-hold_width * 0.82, h * 0.102)
		])
		var lip_face := PackedVector2Array([
			hold + Vector2(-hold_width, 0),
			hold + Vector2(-hold_width * 0.68, -h * 0.052),
			hold + Vector2(hold_width * 0.62, -h * 0.046),
			hold + Vector2(hold_width * 1.08, h * 0.016),
			hold + Vector2(hold_width * 0.88, h * 0.064),
			hold + Vector2(-hold_width * 0.90, h * 0.064)
		])
		draw_colored_polygon(lip_shadow, hold_shadow)
		draw_colored_polygon(lip_face, terrain_color.lightened(0.12))
		draw_line(hold + Vector2(-hold_width * 0.68, -h * 0.052), hold + Vector2(hold_width * 0.62, -h * 0.046), hold_tint, 1.8, true)
		draw_line(hold + Vector2(-hold_width * 0.52, h * 0.027), hold + Vector2(hold_width * 0.55, h * 0.027), dark, 1.0, true)
		# Snow or frost clings to the upper lip of exposed handholds in cold zones.
		if mountain_style >= 2:
			var frost_alpha: float = 0.54 if mountain_style == 2 else 0.78
			draw_colored_polygon(PackedVector2Array([
				hold + Vector2(-hold_width * 0.82, -h * 0.004),
				hold + Vector2(-hold_width * 0.58, -h * 0.055),
				hold + Vector2(hold_width * 0.48, -h * 0.049),
				hold + Vector2(hold_width * 0.90, h * 0.004),
				hold + Vector2(hold_width * 0.34, h * 0.012)
			]), Color("#eaf8ff", frost_alpha))
			draw_line(hold + Vector2(-hold_width * 0.48, -h * 0.044), hold + Vector2(hold_width * 0.44, -h * 0.039), Color("#ffffff", frost_alpha * 0.72), 1.0, true)
			if mountain_style == 3 and hold_index != 1:
				var icicle_x: float = hold.x + hold_width * (0.52 if hold_index == 0 else -0.52)
				draw_colored_polygon(PackedVector2Array([
					Vector2(icicle_x - 1.2, hold.y + h * 0.045),
					Vector2(icicle_x + 1.2, hold.y + h * 0.045),
					Vector2(icicle_x, hold.y + h * 0.095)
				]), Color("#a8e6f8", 0.72))
		else:
			# Small lichen cushions grow in sheltered seams on warmer rock.
			var lichen_x: float = hold.x + (-hold_width * 0.58 if hold_index % 2 == 0 else hold_width * 0.48)
			draw_circle(Vector2(lichen_x, hold.y - h * 0.032), 1.5, Color("#8b9869", 0.52 if mountain_style == 0 else 0.30))
	# Natural cracks and mineral flecks; no tile borders or square-cell styling.
	draw_line(Vector2(w * 0.36, h * 0.37), Vector2(w * 0.47, h * 0.53), dark, 1.2, true)
	draw_line(Vector2(w * 0.47, h * 0.53), Vector2(w * 0.41, h * 0.69), dark, 1.0, true)
	draw_circle(Vector2(w * (0.67 + n), h * 0.61), 1.1, lit.darkened(0.15))
	if mountain_style >= 2:
		draw_line(Vector2(w * 0.18, h * 0.25), Vector2(w * 0.46, h * 0.20), Color("#effaff", 0.7), 1.6, true)
	if is_hovered() or has_focus():
		draw_arc(Vector2(w * 0.5, h * 0.49), minf(w, h) * 0.47, 0.08, TAU - 0.08, 28, Color("#f2b0b4", 0.95), 2.0, true)
	if climbed_path:
		draw_circle(Vector2(w * 0.30, h * 0.67), 1.7, Color("#f0c8a8", 0.8))
		draw_circle(Vector2(w * 0.38, h * 0.72), 1.4, Color("#f0c8a8", 0.75))
	if climb_target:
		draw_arc(Vector2(w * 0.5, h * 0.48), minf(w, h) * 0.44, 0.0, TAU, 24, Color("#f1a1a8", 0.95), 2.4, true)
