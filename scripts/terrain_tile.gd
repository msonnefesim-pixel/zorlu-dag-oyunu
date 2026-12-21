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
	draw_colored_polygon(depth, Color("#101820", 0.9))
	draw_colored_polygon(points, dark)
	var inner := PackedVector2Array([
		Vector2(w * 0.12, h * 0.47), Vector2(w * 0.22, h * 0.21),
		Vector2(w * 0.49, h * 0.13), Vector2(w * 0.78, h * 0.23),
		Vector2(w * 0.87, h * 0.48), Vector2(w * 0.74, h * 0.75),
		Vector2(w * 0.48, h * 0.83), Vector2(w * 0.22, h * 0.73)
	])
	draw_colored_polygon(inner, terrain_color)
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
		var hold_width: float = w * (0.068 + float((tile_seed + hold_index * 3) % 3) * 0.009)
		# Each grip is a raised stone lip with a dark underside, not a flat stripe.
		var lip_shadow := PackedVector2Array([
			hold + Vector2(-hold_width, h * 0.012),
			hold + Vector2(hold_width * 0.82, h * 0.012),
			hold + Vector2(hold_width * 1.08, h * 0.075),
			hold + Vector2(-hold_width * 0.72, h * 0.085)
		])
		var lip_face := PackedVector2Array([
			hold + Vector2(-hold_width, 0),
			hold + Vector2(-hold_width * 0.68, -h * 0.052),
			hold + Vector2(hold_width * 0.62, -h * 0.046),
			hold + Vector2(hold_width, h * 0.012),
			hold + Vector2(hold_width * 0.78, h * 0.052),
			hold + Vector2(-hold_width * 0.82, h * 0.052)
		])
		draw_colored_polygon(lip_shadow, hold_shadow)
		draw_colored_polygon(lip_face, terrain_color.lightened(0.12))
		draw_line(hold + Vector2(-hold_width * 0.68, -h * 0.052), hold + Vector2(hold_width * 0.62, -h * 0.046), hold_tint, 1.8, true)
		draw_line(hold + Vector2(-hold_width * 0.52, h * 0.027), hold + Vector2(hold_width * 0.55, h * 0.027), dark, 1.0, true)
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
