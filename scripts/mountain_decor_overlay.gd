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

	# Waterfall follows the right rock face as one broad, irregular cascade.
	# A filled water body keeps it from reading as detached vertical fence bars.
	var water_left: float = w * 0.842
	var water_right: float = w * 0.884
	var water_top: float = h * 0.475
	var water_bottom: float = h * 0.785
	var water_color: Color = Color("#8ed5e8") if mountain_style == 0 else Color("#b9efff")
	draw_colored_polygon(PackedVector2Array([
		Vector2(water_left + w * 0.012, water_top),
		Vector2(water_right, water_top + h * 0.012),
		Vector2(water_right - w * 0.006, water_top + h * 0.075),
		Vector2(water_right - w * 0.018, water_top + h * 0.145),
		Vector2(water_right - w * 0.010, water_top + h * 0.225),
		Vector2(water_right - w * 0.024, water_bottom),
		Vector2(water_left - w * 0.006, water_bottom - h * 0.012),
		Vector2(water_left + w * 0.006, water_top + h * 0.20),
		Vector2(water_left - w * 0.002, water_top + h * 0.09)
	]), Color(water_color.r, water_color.g, water_color.b, 0.68))
	# Soft shaded edge and two broken highlights make the water feel embedded.
	draw_line(Vector2(water_left + w * 0.004, water_top + h * 0.02), Vector2(water_left + w * 0.002, water_bottom - h * 0.018), Color("#477f94", 0.56), 2.4, true)
	for ribbon in range(3):
		var ribbon_x: float = water_left + w * (0.014 + float(ribbon) * 0.011)
		var sway: float = sin(ambience_time * 1.5 + float(ribbon)) * w * 0.002
		draw_line(Vector2(ribbon_x, water_top + h * (0.035 + float(ribbon) * 0.018)), Vector2(ribbon_x + sway, water_bottom - h * (0.025 + float(ribbon) * 0.012)), Color("#e4fbff", 0.72 - float(ribbon) * 0.10), 1.5, true)
	# Small foamy impact at the foot of the cascade.
	for spray in range(5):
		var spray_x: float = water_left + w * 0.006 + float(spray) * w * 0.010
		var spray_y: float = water_bottom + sin(ambience_time * 2.0 + float(spray)) * h * 0.004
		draw_circle(Vector2(spray_x, spray_y), 1.8 + float(spray % 2), Color("#e7fbff", 0.72))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
