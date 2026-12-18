extends Control

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(Vector2.ZERO, size), Color("#0b1119"))
	var glow := Color(0.48, 0.13, 0.19, 0.10)
	draw_circle(Vector2(w * 0.78, h * 0.34), h * 0.48, glow)
	for i in range(24):
		var x := fmod(float(i * 149 + 31), maxf(w, 1.0))
		var y := fmod(float(i * 83 + 17), maxf(h * 0.60, 1.0))
		draw_circle(Vector2(x, y), 1.0 if i % 4 == 0 else 0.55, Color(0.75, 0.82, 0.89, 0.28))
	var far := PackedVector2Array([
		Vector2(0, h * 0.76), Vector2(w * 0.12, h * 0.48),
		Vector2(w * 0.23, h * 0.65), Vector2(w * 0.40, h * 0.37),
		Vector2(w * 0.54, h * 0.67), Vector2(w * 0.72, h * 0.42),
		Vector2(w * 0.88, h * 0.66), Vector2(w, h * 0.51),
		Vector2(w, h), Vector2(0, h)
	])
	draw_colored_polygon(far, Color("#1b2732"))
	var near := PackedVector2Array([
		Vector2(0, h * 0.86), Vector2(w * 0.17, h * 0.67),
		Vector2(w * 0.31, h * 0.78), Vector2(w * 0.49, h * 0.58),
		Vector2(w * 0.65, h * 0.80), Vector2(w * 0.82, h * 0.61),
		Vector2(w, h * 0.77), Vector2(w, h), Vector2(0, h)
	])
	draw_colored_polygon(near, Color("#111a23"))
	for i in range(5):
		var y := h * (0.73 + float(i) * 0.045)
		draw_line(Vector2(0, y), Vector2(w, y - h * 0.035), Color(0.72, 0.79, 0.85, 0.035), 17.0)
	for i in range(10):
		var x := w * (0.035 + float(i) * 0.105)
		var base := h * (0.88 + float(i % 3) * 0.025)
		var tree_h := h * (0.055 + float(i % 4) * 0.012)
		draw_colored_polygon(PackedVector2Array([
			Vector2(x, base - tree_h),
			Vector2(x - tree_h * 0.32, base - tree_h * 0.34),
			Vector2(x - tree_h * 0.15, base - tree_h * 0.34),
			Vector2(x - tree_h * 0.42, base),
			Vector2(x + tree_h * 0.42, base),
			Vector2(x + tree_h * 0.15, base - tree_h * 0.34),
			Vector2(x + tree_h * 0.32, base - tree_h * 0.34)
		]), Color("#0a1219"))
