extends Control

var animation_time: float = 0.0
var safe_lane: int = 1

func set_scenario(seed_value: int) -> void:
	safe_lane = abs(seed_value * 17 + 11) % 3
	queue_redraw()

func _ready() -> void:
	set_process(true)

func _process(delta: float) -> void:
	animation_time = fmod(animation_time + delta, 8.0)
	queue_redraw()

func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	var lane_gap: float = w / 3.0
	for lane in range(3):
		var x: float = (float(lane) + 0.5) * lane_gap
		draw_line(Vector2(x, 5), Vector2(x, h - 7), Color("#8c9aa4", 0.35), 3.0, true)
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 13, h - 8), Vector2(x - 6, h - 23),
			Vector2(x + 9, h - 20), Vector2(x + 15, h - 8)
		]), Color("#69747d", 0.7))
		if lane != safe_lane:
			var phase: float = fposmod(animation_time * 1.1 + float(lane) * 1.6, 2.7) / 2.7
			var rock_y: float = 14.0 + phase * (h - 52.0)
			var rock_center := Vector2(x + sin(animation_time * 2.1 + float(lane)) * 4.0, rock_y)
			draw_circle(rock_center + Vector2(2, 4), 15.0, Color("#080d12", 0.65))
			draw_circle(rock_center, 14.0, Color("#7d7771"))
			draw_arc(rock_center, 11.0, 0.3, 2.7, 14, Color("#c3b6a8"), 2.0, true)
			draw_line(rock_center + Vector2(-4, -4), rock_center + Vector2(3, 2), Color("#353b40"), 2.0, true)
	for fragment in range(9):
		var x: float = fposmod(float(fragment) * 37.0 + animation_time * 21.0, w)
		var y: float = h - 5.0 + sin(animation_time * 3.0 + float(fragment)) * 3.0
		draw_circle(Vector2(x, y), 1.4 + float(fragment % 3) * 0.6, Color("#c4a78d", 0.55))
