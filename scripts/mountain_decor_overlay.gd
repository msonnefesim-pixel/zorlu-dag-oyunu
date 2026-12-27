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

	# A broad, bright cascade with a visible lip, multiple water ribbons and spray.
	var water_x: float = w * 0.925
	var water_top: float = h * 0.47
	var water_bottom: float = h * 0.80
	var water_color: Color = Color("#9bd8e8") if mountain_style == 0 else Color("#b9efff")
	draw_colored_polygon(PackedVector2Array([
		Vector2(water_x - w * 0.014, water_top),
		Vector2(water_x + w * 0.012, water_top + h * 0.008),
		Vector2(water_x + w * 0.006, water_bottom),
		Vector2(water_x - w * 0.040, water_bottom),
		Vector2(water_x - w * 0.030, water_top + h * 0.025)
	]), Color(water_color.r, water_color.g, water_color.b, 0.32))
	draw_line(Vector2(water_x - w * 0.026, water_top), Vector2(water_x + w * 0.012, water_top + h * 0.006), Color("#e8fbff", 0.92), 3.0, true)
	for ribbon in range(5):
		var ribbon_x: float = water_x - w * 0.026 + float(ribbon) * w * 0.008
		var sway: float = sin(ambience_time * 1.7 + float(ribbon) * 0.8) * w * 0.002
		draw_line(Vector2(ribbon_x, water_top + h * 0.012), Vector2(ribbon_x + sway, water_bottom - h * 0.012), Color(water_color.r, water_color.g, water_color.b, 0.94), 2.0 if ribbon == 2 else 1.3, true)
	for spray in range(5):
		var spray_x: float = water_x - w * 0.018 + float(spray) * w * 0.009
		draw_circle(Vector2(spray_x, water_bottom + sin(ambience_time * 2.0 + float(spray)) * h * 0.004), 1.8 + float(spray % 2), Color("#dff8ff", 0.72))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
