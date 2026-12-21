extends Control

# Kamp işareti hücrenin sol üst köşesinde durur; sayı ipucunu örtmez.
var reached: bool = false

func set_reached(value: bool) -> void:
	if reached == value:
		return
	reached = value
	queue_redraw()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	queue_redraw()

func _draw() -> void:
	var scale_factor: float = clampf(minf(size.x, size.y) / 54.0, 0.55, 0.82)
	var center := Vector2(size.x * 0.17, size.y * 0.27)
	var tint := Color("#f0bd79") if reached else Color("#b7c0c7")
	draw_circle(center, 10.0 * scale_factor, Color("#17212b", 0.86))
	if reached:
		draw_circle(center, 9.0 * scale_factor, Color(1.0, 0.43, 0.16, 0.18))
	var top := center + Vector2(0.0, -5.5 * scale_factor)
	var left := center + Vector2(-6.0, 4.0) * scale_factor
	var right := center + Vector2(6.0, 4.0) * scale_factor
	draw_colored_polygon(PackedVector2Array([left, top, right]), Color("#f0d7bd"))
	draw_colored_polygon(PackedVector2Array([left, top, right]), Color("#963744"))
	draw_line(top, center + Vector2(0.0, 4.0) * scale_factor, tint, 1.2 * scale_factor, true)
	draw_circle(center + Vector2(7.0, -2.0) * scale_factor, 2.0 * scale_factor, Color("#f1a34e") if reached else Color("#9aa7b2"))
