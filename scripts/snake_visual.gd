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
	var sway: float = sin(motion_time * 1.8) * 3.0 * s
	# Shadow beneath the heavy coils.
	draw_ellipse(origin + Vector2(0, 22.0 * s), Vector2(86.0, 13.0) * s, Color(0.0, 0.0, 0.0, 0.30))
	# Thick coiled body, layered to give the serpent volume.
	var coil := PackedVector2Array([
		origin + Vector2(-88, 14) * s, origin + Vector2(-82, -9) * s,
		origin + Vector2(-54, -23) * s, origin + Vector2(-18, -16) * s,
		origin + Vector2(5, 4) * s, origin + Vector2(39, 12) * s,
		origin + Vector2(73, -3) * s, origin + Vector2(81, -24) * s
	])
	draw_polyline(coil, Color("#17251f"), 19.0 * s, true)
	draw_polyline(coil, Color("#657d43"), 13.0 * s, true)
	draw_polyline(coil, Color("#9eae61", 0.92), 3.2 * s, true)
	# Raised neck and head sway as the creature watches the climber.
	var facing: float = -1.0 if danger_lane == 0 else 1.0
	var head_x: float = [-86.0, 0.0, 91.0][danger_lane]
	var neck_base := origin + Vector2(head_x * 0.82, -12) * s
	var neck_mid := origin + Vector2(head_x + sway * facing, -40) * s
	var head := origin + Vector2(head_x + sway * facing, -54) * s
	draw_line(neck_base, neck_mid, Color("#17251f"), 17.0 * s, true)
	draw_line(neck_base, neck_mid, Color("#718747"), 12.0 * s, true)
	draw_line(neck_base + Vector2(-2, -3) * s, neck_mid + Vector2(-2, -2) * s, Color("#b4bd70", 0.72), 2.0 * s, true)
	draw_ellipse(head, Vector2(17, 11) * s, Color("#263b2a"))
	draw_ellipse(head + Vector2(-1, -2) * s, Vector2(14, 8) * s, Color("#81964b"))
	# Scales and brow ridge.
	for i in range(5):
		draw_arc(origin + Vector2(38 + float(i) * 8, -6) * s, 5.0 * s, 0.2, 2.7, 12, Color("#c2c77d", 0.62), 1.0 * s)
	draw_line(head + Vector2(-7 * facing, -5) * s, head + Vector2(7 * facing, -7) * s, Color("#29351e"), 3.0 * s, true)
	# Eyes and slit pupils.
	draw_circle(head + Vector2(5 * facing, -4) * s, 3.2 * s, Color("#f2c35e"))
	draw_line(head + Vector2(5 * facing, -6) * s, head + Vector2(5 * facing, -2) * s, Color("#151914"), 1.5 * s, true)
	draw_circle(head + Vector2(14 * facing, 1) * s, 1.5 * s, Color("#d9d6a2"))
	# Forked tongue flicks in and out.
	if sin(motion_time * 5.0) > 0.35:
		var tongue_start := head + Vector2(15 * facing, 5) * s
		var tongue_end := tongue_start + Vector2(15 * facing, 3) * s
		draw_line(tongue_start, tongue_end, Color("#d65a64"), 1.8 * s, true)
		draw_line(tongue_end, tongue_end + Vector2(5 * facing, -3) * s, Color("#d65a64"), 1.1 * s, true)
		draw_line(tongue_end, tongue_end + Vector2(5 * facing, 3) * s, Color("#d65a64"), 1.1 * s, true)

func draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(25):
		var angle := TAU * float(i) / 24.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(points, color)
