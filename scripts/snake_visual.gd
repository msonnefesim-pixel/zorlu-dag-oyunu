extends Control

var motion_time: float = 0.0
var danger_lane: int = 2

func set_danger_lane(value: int) -> void:
	danger_lane = clampi(value, 0, 2)
	queue_redraw()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)

func _process(delta: float) -> void:
	motion_time += delta
	queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 20.0 or h < 20.0:
		return
	var s: float = minf(w / 230.0, h / 100.0)
	var origin := Vector2(w * 0.5, h * 0.58)
	var pulse_x: float = [-58.0, 0.0, 58.0][danger_lane]
	# The serpent stays coiled across all three ledges. A slow muscular
	# contraction travels through its body; no head or arrow points at a lane.
	draw_ellipse(origin + Vector2(0, 22.0 * s), Vector2(86.0, 13.0) * s, Color(0.0, 0.0, 0.0, 0.30))
	var body := PackedVector2Array()
	for i in range(41):
		var t: float = float(i) / 40.0
		var x: float = lerpf(-88.0, 88.0, t)
		var pulse_distance: float = absf(x - pulse_x)
		var pulse: float = exp(-pulse_distance * pulse_distance / 520.0)
		var travelling: float = sin(motion_time * 2.0 - t * TAU * 1.25) * 3.0
		var y: float = 7.0 + travelling - pulse * (8.0 + 2.0 * sin(motion_time * 1.4))
		body.append(origin + Vector2(x, y) * s)
	draw_polyline(body, Color("#17251f"), 21.0 * s, true)
	draw_polyline(body, Color("#657d43"), 15.0 * s, true)
	draw_polyline(body, Color("#9eae61", 0.92), 3.2 * s, true)
	# Repeating scale marks make the moving contraction readable without
	# explicitly identifying which ledge is dangerous.
	for i in range(2, 39, 3):
		var point: Vector2 = body[i]
		draw_arc(point + Vector2(0, -2.0 * s), 4.2 * s, 0.15, 2.8, 12, Color("#c2c77d", 0.62), 1.0 * s)
	# Head remains centered and watches the climber; it does not reveal the answer.
	var head := origin + Vector2(0, -28.0 + sin(motion_time * 1.8) * 2.0) * s
	draw_line(origin + Vector2(0, -2) * s, head + Vector2(0, 8) * s, Color("#17251f"), 17.0 * s, true)
	draw_line(origin + Vector2(0, -2) * s, head + Vector2(0, 8) * s, Color("#718747"), 12.0 * s, true)
	draw_ellipse(head, Vector2(18, 12) * s, Color("#263b2a"))
	draw_ellipse(head + Vector2(-1, -2) * s, Vector2(14, 8) * s, Color("#81964b"))
	draw_line(head + Vector2(-8, -6) * s, head + Vector2(8, -6) * s, Color("#29351e"), 3.0 * s, true)
	draw_circle(head + Vector2(-5, -3) * s, 3.0 * s, Color("#f2c35e"))
	draw_circle(head + Vector2(-5, -3) * s, 1.2 * s, Color("#151914"))
	draw_circle(head + Vector2(7, -3) * s, 3.0 * s, Color("#f2c35e"))
	draw_circle(head + Vector2(7, -3) * s, 1.2 * s, Color("#151914"))
	if sin(motion_time * 5.0) > 0.35:
		var tongue_start := head + Vector2(0, 9) * s
		var tongue_end := tongue_start + Vector2(0, 12) * s
		draw_line(tongue_start, tongue_end, Color("#d65a64"), 1.8 * s, true)
		draw_line(tongue_end, tongue_end + Vector2(-4, 4) * s, Color("#d65a64"), 1.1 * s, true)
		draw_line(tongue_end, tongue_end + Vector2(4, 4) * s, Color("#d65a64"), 1.1 * s, true)

func draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(25):
		var angle := TAU * float(i) / 24.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(points, color)
