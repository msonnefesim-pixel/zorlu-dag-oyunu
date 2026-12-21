extends Control

# Dağcı simgesi hücrenin köşesinde kalır; mayın sayısını kapatmaz.
var hit_effect_time: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	queue_redraw()

func play_hit_effect() -> void:
	hit_effect_time = 0.65
	set_process(true)
	queue_redraw()

func _process(delta: float) -> void:
	if hit_effect_time <= 0.0:
		set_process(false)
		return
	hit_effect_time = maxf(0.0, hit_effect_time - delta)
	queue_redraw()

func _draw() -> void:
	var scale_factor: float = clampf(minf(size.x, size.y) / 48.0, 0.62, 0.92)
	var center := Vector2(size.x * 0.83, size.y * 0.25)
	var head := center + Vector2(0.0, -4.5 * scale_factor)
	if hit_effect_time > 0.0:
		var strength: float = hit_effect_time / 0.65
		draw_circle(center, 12.0 * scale_factor, Color(0.72, 0.12, 0.17, 0.18 + strength * 0.25))
	# Koyu rozet, dağcıyı taş dokusundan ayırır.
	draw_circle(center, 9.0 * scale_factor, Color("#17212b", 0.92))
	draw_circle(center, 7.5 * scale_factor, Color("#9b303d"))
	draw_line(center + Vector2(-2.0, 2.0) * scale_factor, center + Vector2(-4.0, 6.0) * scale_factor, Color("#f0e7e4"), 2.0 * scale_factor, true)
	draw_line(center + Vector2(2.0, 2.0) * scale_factor, center + Vector2(4.0, 6.0) * scale_factor, Color("#f0e7e4"), 2.0 * scale_factor, true)
	draw_line(center + Vector2(0.0, -1.0) * scale_factor, center + Vector2(0.0, 4.0) * scale_factor, Color("#f3d9d3"), 3.2 * scale_factor, true)
	draw_line(center + Vector2(-1.0, 0.0) * scale_factor, center + Vector2(-4.0, 3.0) * scale_factor, Color("#f3d9d3"), 2.2 * scale_factor, true)
	draw_line(center + Vector2(1.0, 0.0) * scale_factor, center + Vector2(4.0, 2.5) * scale_factor, Color("#f3d9d3"), 2.2 * scale_factor, true)
	draw_circle(head, 2.8 * scale_factor, Color("#e6c3a8"))
	draw_arc(head + Vector2(0.0, -0.8 * scale_factor), 3.0 * scale_factor, PI, TAU, 12, Color("#ff9ca2"), 1.5 * scale_factor)
