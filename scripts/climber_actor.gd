extends Control

var climbing: bool = false
var animation_time: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)
	queue_redraw()

func set_climbing(value: bool) -> void:
	if climbing == value:
		return
	climbing = value
	set_process(climbing)
	queue_redraw()

func _process(delta: float) -> void:
	animation_time += delta * 10.0
	queue_redraw()

func _draw() -> void:
	var s: float = clampf(minf(size.x, size.y) / 48.0, 0.72, 1.0)
	var center := Vector2(size.x * 0.5, size.y * 0.56)
	var swing: float = sin(animation_time) * 3.0 * s if climbing else 0.0
	# Contact shadow makes the climber sit on the rock rather than float above it.
	draw_circle(center + Vector2(0.0, 15.0 * s), 5.0 * s, Color("#080d12", 0.22))
	# Climbing rope, kept subtle so it never resembles a suggested route.
	draw_line(center + Vector2(2.0 * s, -5.0 * s), center + Vector2(9.0 * s, -22.0 * s), Color("#d6c5a9", 0.72), 1.5 * s, true)
	# Backpack.
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-8.0, -6.0) * s, center + Vector2(-13.0, -3.0) * s,
		center + Vector2(-12.0, 6.0) * s, center + Vector2(-6.0, 8.0) * s,
		center + Vector2(-4.0, -3.0) * s
	]), Color("#293d49"))
	draw_circle(center + Vector2(-8.0, 0.0) * s, 2.0 * s, Color("#a64a53"))
	# Legs and boots swing in opposite directions while climbing.
	draw_line(center + Vector2(-1.0, 5.0) * s, center + Vector2(-5.0 + swing, 12.0) * s, Color("#d8dce0"), 3.2 * s, true)
	draw_line(center + Vector2(2.0, 5.0) * s, center + Vector2(6.0 - swing, 11.0) * s, Color("#d8dce0"), 3.2 * s, true)
	draw_line(center + Vector2(-5.0 + swing, 12.0) * s, center + Vector2(-8.0 + swing, 13.0) * s, Color("#222b34"), 3.0 * s, true)
	draw_line(center + Vector2(6.0 - swing, 11.0) * s, center + Vector2(9.0 - swing, 12.0) * s, Color("#222b34"), 3.0 * s, true)
	# Jacket and harness.
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-5.0, -8.0) * s, center + Vector2(5.0, -8.0) * s,
		center + Vector2(6.0, 4.0) * s, center + Vector2(-5.0, 4.0) * s
	]), Color("#a83f4c"))
	draw_line(center + Vector2(-4.0, -2.0) * s, center + Vector2(4.0, 3.0) * s, Color("#f0d9c9"), 1.3 * s, true)
	draw_line(center + Vector2(4.0, -2.0) * s, center + Vector2(-4.0, 3.0) * s, Color("#f0d9c9"), 1.3 * s, true)
	# Arms reach alternately for the next hold.
	draw_line(center + Vector2(-4.0, -6.0) * s, center + Vector2(-10.0 - swing, -12.0) * s, Color("#e2c4ae"), 2.8 * s, true)
	draw_line(center + Vector2(4.0, -6.0) * s, center + Vector2(10.0 + swing, -13.0) * s, Color("#e2c4ae"), 2.8 * s, true)
	draw_circle(center + Vector2(-10.0 - swing, -12.0) * s, 1.7 * s, Color("#e2c4ae"))
	draw_circle(center + Vector2(10.0 + swing, -13.0 * s), 1.7 * s, Color("#e2c4ae"))
	# Head and helmet.
	draw_circle(center + Vector2(0.0, -13.0) * s, 4.0 * s, Color("#d9ad91"))
	draw_arc(center + Vector2(0.0, -14.0) * s, 4.2 * s, PI, TAU, 16, Color("#f0c5a5"), 2.1 * s)
	draw_line(center + Vector2(-4.0, -14.0) * s, center + Vector2(4.0, -14.0) * s, Color("#d5dbe0"), 1.5 * s, true)
