extends Control

# Çadır ve sıcak fener ışığı: tamamen yerel vektör çizimi.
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
	var cx := size.x * 0.5
	var cy := size.y * 0.53
	var tent_top := Vector2(cx, cy - 14.0)
	var tent_left := Vector2(cx - 16.0, cy + 7.0)
	var tent_right := Vector2(cx + 16.0, cy + 7.0)
	# Kamp noktası uzaktan seçilsin diye önce yumuşak bir ışık ve koyu dış siluet.
	if reached:
		draw_circle(Vector2(cx, cy - 1.0), 21.0, Color(1.0, 0.43, 0.16, 0.13))
		draw_arc(Vector2(cx, cy + 5.0), 18.0, PI, TAU, 28, Color("#f0bd79"), 2.4, true)
	else:
		draw_circle(Vector2(cx, cy - 1.0), 18.0, Color(0.55, 0.20, 0.24, 0.10))
	# Zemindeki gölge ve taşlar.
	draw_colored_polygon(PackedVector2Array([
		Vector2(cx - 19.0, cy + 9.0), Vector2(cx - 12.0, cy + 5.0),
		Vector2(cx + 12.0, cy + 5.0), Vector2(cx + 19.0, cy + 9.0),
		Vector2(cx + 11.0, cy + 13.0), Vector2(cx - 11.0, cy + 13.0)
	]), Color("#171c20"))
	var ground_tone := Color("#c8a47b", 0.72) if reached else Color("#87939b", 0.62)
	draw_colored_polygon(PackedVector2Array([
		Vector2(cx - 19.0, cy + 9.0), Vector2(cx - 14.0, cy + 4.0),
		Vector2(cx - 8.0, cy + 9.0), Vector2(cx - 12.0, cy + 13.0)
	]), ground_tone)
	draw_colored_polygon(PackedVector2Array([
		Vector2(cx + 8.0, cy + 9.0), Vector2(cx + 14.0, cy + 4.0),
		Vector2(cx + 19.0, cy + 9.0), Vector2(cx + 12.0, cy + 13.0)
	]), ground_tone.darkened(0.22))
	# Çadırın açık renkli dış kenarı koyu kayalardan ayrılmasını sağlar.
	draw_colored_polygon(PackedVector2Array([tent_left + Vector2(-1.5, 1.0), tent_top + Vector2(0.0, -1.5), tent_right + Vector2(1.5, 1.0)]), Color("#f0d7bd"))
	# Kırmızı ana tente ve aydınlık yan yüzey.
	draw_colored_polygon(PackedVector2Array([tent_left, tent_top, tent_right]), Color("#8f303d"))
	draw_colored_polygon(PackedVector2Array([tent_left, tent_top, Vector2(cx, cy + 7.0)]), Color("#c45159"))
	draw_line(tent_top, Vector2(cx, cy + 7.0), Color("#f5d9c7"), 1.8, true)
	draw_line(tent_left, tent_right, Color("#f0d7bd"), 1.8, true)
	# Belirgin karanlık giriş.
	draw_colored_polygon(PackedVector2Array([
		Vector2(cx - 5.0, cy + 7.0), Vector2(cx, cy - 3.0),
		Vector2(cx + 5.0, cy + 7.0)
	]), Color("#241f25"))
	# Fener direği, büyük sıcak ışık ve parlak merkez.
	var lantern := Vector2(cx + 17.0, cy - 5.0)
	draw_line(lantern + Vector2(0.0, -7.0), lantern + Vector2(0.0, 7.0), Color("#d9c7b4"), 2.0, true)
	draw_circle(lantern, 9.0 if reached else 7.0, Color(1.0, 0.48, 0.12, 0.18 if reached else 0.10))
	draw_rect(Rect2(lantern.x - 3.0, lantern.y - 4.0, 6.0, 9.0), Color("#f1a34e"))
	draw_rect(Rect2(lantern.x - 1.2, lantern.y - 2.5, 2.4, 5.5), Color("#fff0b2"))
	draw_line(lantern + Vector2(-4.0, -5.0), lantern + Vector2(4.0, -5.0), Color("#f2d8b5"), 1.5, true)
