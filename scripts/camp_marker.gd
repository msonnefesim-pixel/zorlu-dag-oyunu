extends Control

# Kamp isareti hucredeki ipucu sayisini ortmeden kucuk bir dagci kampi olarak cizilir.
var reached: bool = false
var ambience_time: float = 0.0

func set_reached(value: bool) -> void:
	if reached == value:
		return
	reached = value
	set_process(reached)
	queue_redraw()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	set_process(reached)
	queue_redraw()

func _process(delta: float) -> void:
	ambience_time += delta
	if reached:
		queue_redraw()

func _draw() -> void:
	var scale_factor: float = clampf(minf(size.x, size.y) / 46.0, 0.78, 1.08)
	var center := Vector2(size.x * 0.50, size.y * 0.43)
	var pulse: float = 0.5 + 0.5 * sin(ambience_time * 2.4)

	# Kamp platformu: ulasilan kamp, dag duvarinda belirgin bir dinlenme noktasi olur.
	if reached:
		draw_circle(center + Vector2(0.0, 6.0) * scale_factor, 20.0 * scale_factor, Color("#ffb45c", 0.10 + pulse * 0.07))
		draw_arc(center + Vector2(0.0, 5.0) * scale_factor, 17.0 * scale_factor, 0.12, TAU - 0.12, 32, Color("#f3c47e", 0.76), 1.6 * scale_factor, true)
	# Kucuk kaya platformu ve kamp isigi.
	draw_circle(center + Vector2(1.0, 7.0) * scale_factor, 5.0 * scale_factor, Color("#071017", 0.42))
	draw_circle(center, (10.0 + pulse * 1.2 if reached else 8.5) * scale_factor,
		Color(1.0, 0.55, 0.2, 0.10 + pulse * 0.10) if reached else Color("#17212b", 0.92))

	# Cadir govdesi: iki renkli kanat, koyu giris ve karli cati cizgisi.
	var tent_top := center + Vector2(0.0, -7.0) * scale_factor
	var tent_left := center + Vector2(-8.0, 5.0) * scale_factor
	var tent_right := center + Vector2(8.0, 5.0) * scale_factor
	var tent_door := center + Vector2(0.0, 5.0) * scale_factor
	draw_colored_polygon(PackedVector2Array([tent_left, tent_top, tent_door]), Color("#a83f4c"))
	draw_colored_polygon(PackedVector2Array([tent_top, tent_right, tent_door]), Color("#d16a65"))
	draw_colored_polygon(PackedVector2Array([
		tent_top + Vector2(-1.0, 1.5) * scale_factor,
		tent_top + Vector2(0.0, -1.0) * scale_factor,
		tent_top + Vector2(1.0, 1.5) * scale_factor
	]), Color("#f0d7bd"))
	draw_line(tent_top, tent_left, Color("#f0c5b4"), 1.0 * scale_factor, true)
	draw_line(tent_top, tent_right, Color("#f0c5b4"), 1.0 * scale_factor, true)
	draw_colored_polygon(PackedVector2Array([
		tent_door + Vector2(-2.1, 0.0) * scale_factor,
		tent_door + Vector2(2.1, 0.0) * scale_factor,
		tent_door + Vector2(0.0, -4.2) * scale_factor
	]), Color("#392b30"))

	# Bayrak diregi ve kucuk kirmizi zirve bayragi.
	var pole_base := center + Vector2(10.0, 5.0) * scale_factor
	var pole_top := center + Vector2(10.0, -11.0) * scale_factor
	draw_line(pole_base, pole_top, Color("#d6d0c4"), 1.25 * scale_factor, true)
	draw_colored_polygon(PackedVector2Array([
		pole_top,
		pole_top + Vector2(7.0, 2.2) * scale_factor,
		pole_top + Vector2(0.0, 4.5) * scale_factor
	]), Color("#d45b62") if reached else Color("#aeb8bf"))

	# Kamp noktasina ulasildiginda sicak ates isigi, kivilcimlar ve ince duman belirir.
	if reached:
		var fire_center := center + Vector2(-10.0, 5.0) * scale_factor
		for smoke in range(3):
			var smoke_phase: float = fposmod(ambience_time * 0.55 + float(smoke) * 0.34, 1.0)
			var smoke_pos := fire_center + Vector2(-1.5 + sin(ambience_time * 1.7 + float(smoke)) * 2.2, -5.0 - smoke_phase * 11.0) * scale_factor
			draw_circle(smoke_pos, (1.0 + smoke_phase * 1.4) * scale_factor, Color(0.72, 0.76, 0.78, (1.0 - smoke_phase) * 0.20))
		draw_circle(fire_center, (5.0 + pulse * 1.5) * scale_factor, Color(1.0, 0.48, 0.12, 0.22 + pulse * 0.20))
		draw_colored_polygon(PackedVector2Array([
			fire_center + Vector2(0.0, -4.0 - pulse * 1.5) * scale_factor,
			fire_center + Vector2(-2.5, 2.0) * scale_factor,
			fire_center + Vector2(2.5, 2.0) * scale_factor
		]), Color("#ffbd68"))
		draw_line(fire_center + Vector2(-3.0, 3.0) * scale_factor, fire_center + Vector2(3.0, 3.0) * scale_factor, Color("#d8c5a8"), 1.2 * scale_factor, true)
