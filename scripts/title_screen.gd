extends Control

const MOUNTAIN_SCENE: PackedScene = preload("res://scenes/mountain_map.tscn")
const VersionBadge = preload("res://scripts/version_badge.gd")

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_menu()
	VersionBadge.add_to(self)

func _draw() -> void:
	var s := size
	draw_rect(Rect2(Vector2.ZERO, s), Color("#0b1017"))
	for i in range(18):
		var x := fmod(float(i * 173 + 41), maxf(s.x, 1.0))
		var y := fmod(float(i * 71 + 29), maxf(s.y * 0.72, 1.0))
		draw_circle(Vector2(x, y), 1.2 if i % 3 == 0 else 0.7, Color(0.72, 0.79, 0.86, 0.32))
	var w := s.x
	var h := s.y
	# Sinematik bordo zirve halesi ve dag yuzeyine dusen ince isik huzmeleri.
	var halo_center := Vector2(w * 0.76, h * 0.34)
	for halo in range(7, 0, -1):
		var halo_radius: float = float(halo) * minf(w, h) * 0.045
		draw_circle(halo_center, halo_radius, Color(0.72, 0.12, 0.22, 0.018))
	for beam in range(4):
		var beam_x: float = w * (0.62 + float(beam) * 0.09)
		draw_line(halo_center, Vector2(beam_x, h * 0.88), Color(0.82, 0.25, 0.32, 0.055), 2.0, true)
	# Katmanli dag sisi, zirve siluetini kapatmadan derinlik verir.
	for mist in range(6):
		var mist_y: float = h * (0.62 + float(mist) * 0.055)
		var mist_shift: float = sin(float(mist) * 1.7) * w * 0.035
		draw_line(Vector2(w * 0.38 + mist_shift, mist_y), Vector2(w * 1.02, mist_y - h * 0.035), Color(0.76, 0.83, 0.9, 0.055), 13.0, true)
	var back := PackedVector2Array([
		Vector2(w * 0.37, h), Vector2(w * 0.58, h * 0.38),
		Vector2(w * 0.67, h * 0.54), Vector2(w * 0.78, h * 0.25),
		Vector2(w, h * 0.67), Vector2(w, h), Vector2(w * 0.37, h)
	])
	draw_colored_polygon(back, Color("#202b36"))
	var front := PackedVector2Array([
		Vector2(w * 0.48, h), Vector2(w * 0.73, h * 0.34),
		Vector2(w * 0.81, h * 0.49), Vector2(w * 0.91, h * 0.39),
		Vector2(w, h * 0.58), Vector2(w, h), Vector2(w * 0.48, h)
	])
	draw_colored_polygon(front, Color("#34404b"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.73, h * 0.34), Vector2(w * 0.69, h * 0.47),
		Vector2(w * 0.76, h * 0.43), Vector2(w * 0.81, h * 0.49)
	]), Color("#aeb8c0"))
	var peak := Vector2(w * 0.73, h * 0.34)
	draw_line(peak, peak + Vector2(0, -h * 0.105), Color("#d7dce1"), 3.0)
	draw_colored_polygon(PackedVector2Array([
		peak + Vector2(1, -h * 0.10), peak + Vector2(w * 0.055, -h * 0.085),
		peak + Vector2(1, -h * 0.065)
	]), Color("#c83c49"))

	# A visible climbing route gives the title screen a sense of journey.
	var route := [
		Vector2(w * 0.88, h * 0.91),
		Vector2(w * 0.84, h * 0.80),
		Vector2(w * 0.89, h * 0.70),
		Vector2(w * 0.83, h * 0.60),
		Vector2(w * 0.86, h * 0.53),
		Vector2(w * 0.78, h * 0.43),
		peak
	]
	for i in range(route.size() - 1):
		draw_line(route[i], route[i + 1], Color("#171e26"), 7.0, true)
		draw_line(route[i], route[i + 1], Color("#b94752"), 3.0, true)
	var climber := Vector2(w * 0.83, h * 0.60)
	draw_circle(climber + Vector2(0, 5), 7.0, Color(0, 0, 0, 0.35))
	draw_circle(climber, 5.0, Color("#d15b65"))
	draw_arc(climber, 8.0, PI, TAU, 18, Color("#e5e9ed"), 2.0)

	for i in range(5):
		var y := h * (0.73 + float(i) * 0.055)
		draw_line(Vector2(w * 0.46, y), Vector2(w, y - h * 0.025), Color(0.66, 0.72, 0.78, 0.045), 18.0)

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()

func _build_menu() -> void:
	var panel := VBoxContainer.new()
	panel.anchor_left = 0.055
	panel.anchor_top = 0.10
	panel.anchor_right = 0.68
	panel.anchor_bottom = 0.90
	panel.add_theme_constant_override("separation", 12)
	panel.add_theme_constant_override("alignment", BoxContainer.ALIGNMENT_CENTER)
	add_child(panel)

	var brand := Label.new()
	brand.text = "YaPaYCiN SUNAR"
	brand.add_theme_font_size_override("font_size", 15)
	brand.add_theme_color_override("font_color", Color("#d05a63"))
	brand.add_theme_color_override("font_shadow_color", Color(0.75, 0.12, 0.2, 0.72))
	brand.add_theme_constant_override("shadow_offset_x", 1)
	brand.add_theme_constant_override("shadow_offset_y", 2)
	panel.add_child(brand)

	var title := Label.new()
	title.text = "ZORLU DAĞ"
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", Color("#f1f3f5"))
	title.add_theme_color_override("font_shadow_color", Color(0.78, 0.12, 0.2, 0.68))
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 3)
	panel.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "TOUGH MOUNTAIN"
	subtitle.add_theme_font_size_override("font_size", 18)
	subtitle.add_theme_color_override("font_color", Color("#aeb8c2"))
	panel.add_child(subtitle)

	var rule := ColorRect.new()
	rule.color = Color("#87343e")
	rule.custom_minimum_size = Vector2(0, 2)
	panel.add_child(rule)

	var gap := Control.new()
	gap.custom_minimum_size.y = 22
	panel.add_child(gap)

	var intro := Label.new()
	intro.text = "Sislerin ardındaki zirve seni bekliyor.\nHer adım bir karar. Her rota yeni bir sınav."
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro.add_theme_font_size_override("font_size", 17)
	intro.add_theme_color_override("font_color", Color("#c3cbd2"))
	panel.add_child(intro)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_child(spacer)

	var start := Button.new()
	start.text = "TIRMANIŞA BAŞLA"
	start.custom_minimum_size = Vector2(0, 58)
	start.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start.add_theme_font_size_override("font_size", 20)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#8f303b")
	normal.corner_radius_top_left = 8
	normal.corner_radius_top_right = 8
	normal.corner_radius_bottom_left = 8
	normal.corner_radius_bottom_right = 8
	normal.border_color = Color("#d15b65")
	normal.set_border_width_all(1)
	normal.shadow_color = Color(0.72, 0.10, 0.18, 0.42)
	normal.shadow_size = 9
	normal.shadow_offset = Vector2(0, 3)
	normal.content_margin_left = 16.0
	normal.content_margin_right = 16.0
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#aa3946")
	hover.shadow_color = Color(0.95, 0.18, 0.28, 0.62)
	hover.shadow_size = 14
	start.add_theme_stylebox_override("normal", normal)
	start.add_theme_stylebox_override("hover", hover)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("#67232d")
	start.add_theme_stylebox_override("pressed", pressed)
	start.add_theme_stylebox_override("focus", hover)
	start.add_theme_color_override("font_hover_color", Color.WHITE)
	start.add_theme_color_override("font_color", Color.WHITE)
	start.pressed.connect(_start_climb)
	panel.add_child(start)

	var how_to := Button.new()
	how_to.text = "NASIL OYNANIR?"
	how_to.custom_minimum_size = Vector2(0, 44)
	how_to.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_secondary_button(how_to)
	how_to.add_theme_font_size_override("font_size", 17)
	how_to.pressed.connect(_show_how_to_play)
	panel.add_child(how_to)

	var stats := Button.new()
	stats.text = "İSTATİSTİKLERİM"
	stats.custom_minimum_size = Vector2(0, 44)
	stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_secondary_button(stats)
	stats.add_theme_font_size_override("font_size", 17)
	stats.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/statistics.tscn"))
	panel.add_child(stats)

	var achievements := Button.new()
	achievements.text = "BAŞARIMLARIM"
	achievements.custom_minimum_size = Vector2(0, 44)
	achievements.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_secondary_button(achievements)
	achievements.add_theme_font_size_override("font_size", 17)
	achievements.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/achievements.tscn"))
	panel.add_child(achievements)

	var foot := Label.new()
	foot.text = "4 DAĞ  •  40 SEVİYE  •  ÇEVRİMDIŞI"
	foot.add_theme_font_size_override("font_size", 12)
	foot.add_theme_color_override("font_color", Color("#8d99a5"))
	panel.add_child(foot)


func _style_secondary_button(button: Button) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.055, 0.075, 0.095, 0.92)
	normal.border_color = Color("#596571")
	normal.set_border_width_all(1)
	normal.corner_radius_top_left = 7
	normal.corner_radius_top_right = 7
	normal.corner_radius_bottom_left = 7
	normal.corner_radius_bottom_right = 7
	normal.content_margin_left = 14.0
	normal.content_margin_right = 14.0
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#28323d")
	hover.border_color = Color("#c34b58")
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("#111820")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", hover)
	button.add_theme_color_override("font_color", Color("#e5e9ed"))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color("#d15b65"))

func _show_how_to_play() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "TIRMANIŞ REHBERİ"
	dialog.dialog_text = "• Dik dağ yamacında kaya çıkıntılarına tutunarak zirveye tırman. Başlangıç noktan güvenlidir.\n\n• Yalnızca erişebildiğin üst kaya tutamaklarına ilerleyebilirsin. Kayalardaki sayılar çevredeki gizli patlayıcı tuzakları gösterir.\n\n• İşaretleme moduyla şüphelendiğin tuzakları işaretle. Sisleri aşmak için yaklaştıkça çevren açılır.\n\n• Dağ kampları kontrol noktandır. Canların biterse son kampa dönersin; deneme puanının yarısını kaybedersin.\n\n• Zirveye ulaş, seviyeyi tamamla ve sonraki dağı aç!"
	add_child(dialog)
	dialog.popup_centered(Vector2i(500, 360))

func _start_climb() -> void:
	get_tree().change_scene_to_packed(MOUNTAIN_SCENE)
