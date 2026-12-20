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
	# Zemindeki kamp gölgesi
	draw_colored_polygon(PackedVector2Array([Vector2(cx - 14.0, cy + 8.0), Vector2(cx - 9.0, cy + 5.0), Vector2(cx + 10.0, cy + 5.0), Vector2(cx + 14.0, cy + 8.0), Vector2(cx + 9.0, cy + 12.0), Vector2(cx - 9.0, cy + 12.0)]), Color("#171c20"))
	# Ulaşılan kampta taş halkası ve daha parlak ışık
	if reached:
		draw_arc(Vector2(cx, cy + 5.0), 15.0, PI, TAU, 24, Color("#d9a46b"), 1.8)
		draw_circle(Vector2(cx + 13.0, cy - 4.0), 9.0, Color(1.0, 0.48, 0.18, 0.13))
	# Kamp çevresindeki doğal zemin: taşlar ve kısa, soğuk tonlu kaya çizgileri.
	var ground_tone := Color("#b8a28a", 0.46) if reached else Color("#65717a", 0.42)
	draw_colored_polygon(PackedVector2Array([
		Vector2(cx - 18.0, cy + 9.0), Vector2(cx - 13.0, cy + 5.0),
		Vector2(cx - 8.0, cy + 8.0), Vector2(cx - 11.0, cy + 12.0)
	]), ground_tone)
	draw_colored_polygon(PackedVector2Array([
		Vector2(cx + 7.0, cy + 9.0), Vector2(cx + 12.0, cy + 5.0),
		Vector2(cx + 18.0, cy + 8.0), Vector2(cx + 13.0, cy + 12.0)
	]), ground_tone.darkened(0.18))
	draw_line(Vector2(cx - 17.0, cy + 3.0), Vector2(cx - 12.0, cy + 1.0), ground_tone.lightened(0.18), 1.0, true)
	draw_line(Vector2(cx + 8.0, cy + 2.0), Vector2(cx + 16.0, cy + 4.0), ground_tone.lightened(0.12), 1.0, true)
	# Çadır gövdesi
	var tent := PackedVector2Array([
		Vector2(cx - 13.0, cy + 7.0),
		Vector2(cx, cy - 10.0),
		Vector2(cx + 13.0, cy + 7.0)
	])
	draw_colored_polygon(tent, Color("#9b3d46"))
	draw_line(Vector2(cx, cy - 10.0), Vector2(cx, cy + 7.0), Color("#e4b8a0"), 1.5)
	draw_line(Vector2(cx - 13.0, cy + 7.0), Vector2(cx + 13.0, cy + 7.0), Color("#d7c4ad"), 1.5)
	# Çadır girişi
	draw_colored_polygon(PackedVector2Array([
		Vector2(cx - 4.0, cy + 7.0),
		Vector2(cx, cy - 1.0),
		Vector2(cx + 4.0, cy + 7.0)
	]), Color("#342b2b"))
	# Fener ve yumuşak ışık halesi
	draw_circle(Vector2(cx + 13.0, cy - 4.0), 6.0, Color(1.0, 0.62, 0.32, 0.28 if reached else 0.16))
	draw_line(Vector2(cx + 13.0, cy - 9.0), Vector2(cx + 13.0, cy - 7.0), Color("#d7c4ad"), 1.4)
	draw_rect(Rect2(cx + 10.5, cy - 7.0, 5.0, 8.0), Color("#d99a55"))
	draw_line(Vector2(cx + 13.0, cy - 5.0), Vector2(cx + 13.0, cy - 1.0), Color("#ffe0a0"), 1.2)
