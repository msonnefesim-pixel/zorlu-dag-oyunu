extends Button

var terrain_color := Color("#46515c")

func _ready() -> void:
	flat = true
	add_theme_stylebox_override("normal", _empty_style())
	add_theme_stylebox_override("hover", _empty_style())
	add_theme_stylebox_override("pressed", _empty_style())
	add_theme_stylebox_override("focus", _empty_style())
	add_theme_stylebox_override("disabled", _empty_style())
	queue_redraw()

func set_terrain_color(value: Color) -> void:
	terrain_color = value
	queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 4.0 or h < 4.0:
		return
	# Düz kare yerine, kenarları kırılmış doğal kaya plakası.
	var points := PackedVector2Array([
		Vector2(w * 0.13, 1.5),
		Vector2(w * 0.78, 0.8),
		Vector2(w - 1.5, h * 0.19),
		Vector2(w - 0.8, h * 0.77),
		Vector2(w * 0.78, h - 1.2),
		Vector2(w * 0.17, h - 0.8),
		Vector2(1.2, h * 0.72),
		Vector2(0.8, h * 0.23)
	])
	var shadow := terrain_color.darkened(0.48)
	var highlight := terrain_color.lightened(0.22)
	draw_colored_polygon(points, shadow)
	var inner := PackedVector2Array([
		Vector2(w * 0.15, h * 0.10),
		Vector2(w * 0.76, h * 0.075),
		Vector2(w * 0.91, h * 0.24),
		Vector2(w * 0.91, h * 0.72),
		Vector2(w * 0.75, h * 0.89),
		Vector2(w * 0.19, h * 0.91),
		Vector2(w * 0.09, h * 0.70),
		Vector2(w * 0.08, h * 0.25)
	])
	draw_colored_polygon(inner, terrain_color)
	draw_line(Vector2(w * 0.16, h * 0.13), Vector2(w * 0.72, h * 0.10), highlight, 1.3, true)
	draw_line(Vector2(w * 0.10, h * 0.28), Vector2(w * 0.10, h * 0.66), highlight.darkened(0.2), 1.0, true)
	# İnce doğal kaya damarları.
	draw_line(Vector2(w * 0.30, h * 0.34), Vector2(w * 0.42, h * 0.48), shadow, 1.0, true)
	draw_line(Vector2(w * 0.42, h * 0.48), Vector2(w * 0.36, h * 0.64), shadow, 1.0, true)
	draw_line(Vector2(w * 0.42, h * 0.48), Vector2(w * 0.57, h * 0.53), shadow, 1.0, true)
	draw_line(points[0], points[1], highlight.lightened(0.08), 1.0, true)

func _empty_style() -> StyleBoxEmpty:
	return StyleBoxEmpty.new()
