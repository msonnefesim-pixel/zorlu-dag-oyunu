extends Control

var mountain_style: int = 0
var camera_offset: float = 0.0
var ambience_time: float = 0.0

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
	queue_redraw()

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
				draw_colored_polygon(PackedVector2Array([
					Vector2(tree_x, tier_y - tree_h * 0.34),
					Vector2(tree_x - tier_w, tier_y + tree_h * 0.13),
					Vector2(tree_x + tier_w, tier_y + tree_h * 0.13)
				]), Color("#18392e", 0.98 - float(tier) * 0.07))
				draw_line(Vector2(tree_x, tier_y - tree_h * 0.22), Vector2(tree_x - tier_w * 0.42, tier_y + tree_h * 0.07), Color("#527b58", 0.62), 1.2, true)
				draw_line(Vector2(tree_x, tier_y - tree_h * 0.22), Vector2(tree_x + tier_w * 0.42, tier_y + tree_h * 0.07), Color("#527b58", 0.62), 1.2, true)

	# A real cascade attached to the right shoulder of the mountain.
	# Its filled silhouette, irregular edges and moving foam make the water read
	# as flowing water rather than a row of detached vertical strokes.
	var water_left: float = w * 0.785
	var water_right: float = w * 0.823
	var water_top: float = h * 0.435
	var water_bottom: float = h * 0.755
	var water_color: Color = Color("#73c7dc") if mountain_style == 0 else Color("#a9e8f6")
	draw_colored_polygon(PackedVector2Array([
		Vector2(water_left + w * 0.010, water_top),
		Vector2(water_right + w * 0.004, water_top + h * 0.012),
		Vector2(water_right - w * 0.003, water_top + h * 0.060),
		Vector2(water_right - w * 0.014, water_top + h * 0.105),
		Vector2(water_right - w * 0.008, water_top + h * 0.165),
		Vector2(water_right - w * 0.020, water_top + h * 0.225),
		Vector2(water_right - w * 0.014, water_bottom - h * 0.012),
		Vector2(water_left - w * 0.006, water_bottom),
		Vector2(water_left + w * 0.004, water_top + h * 0.205),
		Vector2(water_left - w * 0.002, water_top + h * 0.115)
	]), Color(water_color.r, water_color.g, water_color.b, 0.82))
	# Dark wet-rock edge anchors the cascade to the slope.
	draw_polyline(PackedVector2Array([
		Vector2(water_left + w * 0.008, water_top - h * 0.006),
		Vector2(water_left + w * 0.002, water_top + h * 0.12),
		Vector2(water_left + w * 0.010, water_top + h * 0.24),
		Vector2(water_left + w * 0.004, water_bottom)
	]), Color("#254d42", 0.78), 3.0, true)
	# Moving white ribbons travel down the cascade at different speeds.
	for stream in range(4):
		var stream_x: float = water_left + w * (0.010 + float(stream) * 0.007)
		var travel: float = fposmod(ambience_time * (0.22 + float(stream) * 0.035) + float(stream) * 0.23, 1.0)
		var stream_y: float = water_top + h * 0.025 + travel * h * 0.245
		var stream_sway: float = sin(ambience_time * 2.0 + float(stream)) * w * 0.003
		draw_line(Vector2(stream_x, stream_y), Vector2(stream_x + stream_sway, stream_y + h * 0.035), Color("#e8fbff", 0.84), 1.7 if stream == 1 else 1.2, true)
	# Natural splash pool at the foot of the fall, shaped as a shallow oval.
	draw_colored_polygon(PackedVector2Array([
		Vector2(water_left - w * 0.022, water_bottom - h * 0.004),
		Vector2(water_left - w * 0.006, water_bottom - h * 0.022),
		Vector2(water_left + w * 0.025, water_bottom - h * 0.020),
		Vector2(water_right + w * 0.020, water_bottom - h * 0.006),
		Vector2(water_right + w * 0.010, water_bottom + h * 0.018),
		Vector2(water_left + w * 0.006, water_bottom + h * 0.022)
	]), Color("#4e9bb0", 0.62))
	for foam in range(5):
		var foam_x: float = water_left - w * 0.008 + float(foam) * w * 0.012
		var foam_y: float = water_bottom + sin(ambience_time * 2.8 + float(foam)) * h * 0.004
		draw_circle(Vector2(foam_x, foam_y), 1.5 + float(foam % 2), Color("#e9fbff", 0.82))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
