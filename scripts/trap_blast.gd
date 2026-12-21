extends Control

var elapsed: float = 0.0
const DURATION: float = 0.72

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)
	queue_redraw()

func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()
	if elapsed >= DURATION:
		queue_free()

func _draw() -> void:
	var center := size * 0.5
	var progress: float = clampf(elapsed / DURATION, 0.0, 1.0)
	var fade: float = 1.0 - progress
	var radius: float = 8.0 + progress * 34.0
	# Expanding hot ring and a darker shockwave.
	draw_arc(center, radius, 0.0, TAU, 36, Color("#ffb05a", fade * 0.88), 3.0 * fade, true)
	draw_arc(center, radius * 0.72, 0.0, TAU, 32, Color("#a93636", fade * 0.7), 2.0 * fade, true)
	draw_circle(center, maxf(1.0, 17.0 * (1.0 - progress)), Color("#f07a3f", fade * 0.62))
	# Sparks shoot away from the trapped ledge.
	for i in range(12):
		var angle: float = TAU * float(i) / 12.0 + elapsed * 1.8
		var travel: float = 10.0 + progress * (25.0 + float(i % 4) * 5.0)
		var direction := Vector2(cos(angle), sin(angle))
		var start := center + direction * travel * 0.42
		var finish := center + direction * travel
		draw_line(start, finish, Color("#ffd18a", fade), 2.0 * fade, true)
		draw_circle(finish, maxf(0.7, 2.2 * fade), Color("#ff8b4c", fade))
	# Dust clouds lift from the rock surface after the blast.
	for i in range(6):
		var drift := Vector2(sin(elapsed * 3.0 + float(i)) * 8.0, -progress * (12.0 + float(i % 3) * 6.0))
		var cloud_center := center + Vector2(float(i - 3) * 7.0, 4.0) + drift
		var cloud_radius: float = (3.0 + float(i % 3) * 2.0) * fade
		draw_circle(cloud_center, cloud_radius, Color("#a7a09a", fade * 0.38))
