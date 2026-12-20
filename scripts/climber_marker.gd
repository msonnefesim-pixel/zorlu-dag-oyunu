extends Control

# Küçük, tamamen vektör çizimli dağcı işareti.
# Harici görsel veya çevrimiçi kaynak gerektirmez.
var hit_effect_time: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	queue_redraw()

func play_hit_effect() -> void:
	hit_effect_time = 0.65
	set_process(true)
	queue_redraw()

func _process(delta: float) -> void:
	if hit_effect_time <= 0.0:
		set_process(false)
		return
	hit_effect_time = maxf(0.0, hit_effect_time - delta)
	queue_redraw()

func _draw() -> void:
	var cx := size.x * 0.5
	var top := size.y * 0.08
	if hit_effect_time > 0.0:
		var strength: float = hit_effect_time / 0.65
		var pulse: float = 1.0 - strength
		draw_circle(Vector2(cx, size.y * 0.52), 17.0 + pulse * 5.0, Color(0.72, 0.12, 0.17, 0.22 + strength * 0.28))
		var crack_color := Color(0.20, 0.08, 0.10, strength)
		draw_line(Vector2(cx - 15.0, size.y * 0.43), Vector2(cx - 7.0, size.y * 0.52), crack_color, 2.0)
		draw_line(Vector2(cx - 7.0, size.y * 0.52), Vector2(cx - 12.0, size.y * 0.65), crack_color, 2.0)
		draw_line(Vector2(cx + 14.0, size.y * 0.40), Vector2(cx + 5.0, size.y * 0.51), crack_color, 2.0)
		draw_line(Vector2(cx + 5.0, size.y * 0.51), Vector2(cx + 11.0, size.y * 0.64), crack_color, 2.0)
	# Dağcıyı koyu kayalardan ayıran yumuşak açık renk kontur.
	var outline := Color("#d4dce2", 0.88)
	draw_circle(Vector2(cx, top + 18.0), 14.0, Color(0.04, 0.07, 0.10, 0.28))
	# Sırt çantası ve açık kenar çizgisi
	draw_rect(Rect2(cx + 3.0, top + 12.0, 9.0, 13.0), outline)
	draw_rect(Rect2(cx + 4.5, top + 13.0, 6.0, 11.0), Color("#54252b"))
	# Bacaklar: açık kontur koyu botların kayaya karışmasını önler.
	draw_line(Vector2(cx - 2.0, top + 22.0), Vector2(cx - 5.0, top + 30.0), outline, 5.2, true)
	draw_line(Vector2(cx + 2.0, top + 22.0), Vector2(cx + 5.0, top + 30.0), outline, 5.2, true)
	draw_line(Vector2(cx - 2.0, top + 22.0), Vector2(cx - 5.0, top + 30.0), Color("#171c22"), 3.2, true)
	draw_line(Vector2(cx + 2.0, top + 22.0), Vector2(cx + 5.0, top + 30.0), Color("#171c22"), 3.2, true)
	draw_line(Vector2(cx - 5.0, top + 30.0), Vector2(cx - 1.0, top + 30.0), Color("#aab2b9"), 2.0)
	draw_line(Vector2(cx + 4.0, top + 30.0), Vector2(cx + 8.0, top + 30.0), Color("#aab2b9"), 2.0)
	# Gövde ve kollar: kontur, ardından koyu mont.
	draw_rect(Rect2(cx - 5.0, top + 11.0, 11.0, 14.0), outline)
	draw_line(Vector2(cx - 3.0, top + 15.0), Vector2(cx - 7.0, top + 22.0), outline, 5.2, true)
	draw_line(Vector2(cx + 4.0, top + 15.0), Vector2(cx + 7.0, top + 21.0), outline, 5.2, true)
	draw_rect(Rect2(cx - 4.0, top + 12.0, 9.0, 12.0), Color("#252d36"))
	draw_line(Vector2(cx - 3.0, top + 15.0), Vector2(cx - 7.0, top + 22.0), Color("#252d36"), 3.0, true)
	draw_line(Vector2(cx + 4.0, top + 15.0), Vector2(cx + 7.0, top + 21.0), Color("#252d36"), 3.0, true)
	# Kırmızı mont şeridi, küçük işaretin merkezini belirginleştirir.
	draw_line(Vector2(cx, top + 14.0), Vector2(cx, top + 22.0), Color("#e45a64"), 2.6, true)
	# Yüz ve parlak kırmızı kask.
	draw_circle(Vector2(cx, top + 8.5), 5.8, Color("#a92f3c"))
	draw_circle(Vector2(cx, top + 9.5), 3.9, Color("#e0c2a8"))
	draw_arc(Vector2(cx, top + 8.0), 5.5, PI, TAU, 16, Color("#f0787e"), 2.4)
	draw_line(Vector2(cx - 4.5, top + 9.0), Vector2(cx + 4.5, top + 9.0), Color("#f0f2f4"), 1.3, true)
