extends Control

# Küçük, tamamen vektör çizimli dağcı işareti.
# Harici görsel veya çevrimiçi kaynak gerektirmez.
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	queue_redraw()

func _draw() -> void:
	var cx := size.x * 0.5
	var top := size.y * 0.08
	# Sırt çantası
	draw_rounded_rect(Rect2(cx + 4.0, top + 13.0, 7.0, 11.0), 2.0, Color("#54252b"))
	# Bacaklar ve botlar
	draw_line(Vector2(cx - 2.0, top + 22.0), Vector2(cx - 5.0, top + 30.0), Color("#171c22"), 3.2)
	draw_line(Vector2(cx + 2.0, top + 22.0), Vector2(cx + 5.0, top + 30.0), Color("#171c22"), 3.2)
	draw_line(Vector2(cx - 5.0, top + 30.0), Vector2(cx - 1.0, top + 30.0), Color("#aab2b9"), 2.0)
	draw_line(Vector2(cx + 4.0, top + 30.0), Vector2(cx + 8.0, top + 30.0), Color("#aab2b9"), 2.0)
	# Gövde ve kollar
	draw_rounded_rect(Rect2(cx - 4.0, top + 12.0, 9.0, 12.0), 3.0, Color("#252d36"))
	draw_line(Vector2(cx - 3.0, top + 15.0), Vector2(cx - 7.0, top + 22.0), Color("#252d36"), 3.0)
	draw_line(Vector2(cx + 4.0, top + 15.0), Vector2(cx + 7.0, top + 21.0), Color("#252d36"), 3.0)
	# Kırmızı mont detayı
	draw_line(Vector2(cx, top + 14.0), Vector2(cx, top + 22.0), Color("#b83e49"), 2.0)
	# Baş ve kırmızı dağcı kaskı
	draw_circle(Vector2(cx, top + 8.5), 5.0, Color("#d6b9a0"))
	draw_arc(Vector2(cx, top + 8.0), 5.3, PI, TAU, 16, Color("#b83e49"), 3.0)
	draw_line(Vector2(cx - 4.5, top + 9.0), Vector2(cx + 4.5, top + 9.0), Color("#e5e8eb"), 1.2)
