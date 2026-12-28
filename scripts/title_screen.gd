extends Control

const MOUNTAIN_SCENE: PackedScene = preload("res://scenes/mountain_map.tscn")
const VersionBadge = preload("res://scripts/version_badge.gd")

var ambience_time: float = 0.0
var ambience_redraw_accumulator: float = 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_menu()
	VersionBadge.add_to(self)
	set_process(true)

func _process(delta: float) -> void:
	ambience_time += delta
	ambience_redraw_accumulator += delta
	if ambience_redraw_accumulator >= 0.09:
		ambience_redraw_accumulator = 0.0
		queue_redraw()

func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 20.0 or h < 20.0:
		return

	# A bright alpine morning: layered blue sky, warm sunlight and distant peaks.
	draw_rect(Rect2(Vector2.ZERO, size), Color("#8bd2ee"))
	draw_circle(Vector2(w * 0.83, h * 0.19), h * 0.115, Color("#fff2b5", 0.42))
	draw_circle(Vector2(w * 0.83, h * 0.19), h * 0.075, Color("#fff5c8"))
	for cloud in range(4):
		var cx: float = fposmod(w * (0.10 + float(cloud) * 0.22) + ambience_time * (3.0 + float(cloud % 2) * 1.2), w + h * 0.16) - h * 0.08
		var cy: float = h * (0.16 + float(cloud % 2) * 0.10)
		var cloud_color := Color("#ffffff", 0.72)
		draw_circle(Vector2(cx, cy), h * 0.035, cloud_color)
		draw_circle(Vector2(cx + h * 0.035, cy - h * 0.012), h * 0.043, cloud_color)
		draw_circle(Vector2(cx + h * 0.078, cy), h * 0.032, cloud_color)
		draw_rect(Rect2(cx - h * 0.005, cy, h * 0.09, h * 0.025), cloud_color)

	# Far alpine chain, with sunlit snow caps.
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, h * 0.66), Vector2(w * 0.13, h * 0.34), Vector2(w * 0.23, h * 0.52),
		Vector2(w * 0.37, h * 0.23), Vector2(w * 0.51, h * 0.55), Vector2(w * 0.68, h * 0.29),
		Vector2(w * 0.83, h * 0.56), Vector2(w, h * 0.36), Vector2(w, h), Vector2(0, h)
	]), Color("#7eaf9d"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.37, h * 0.23), Vector2(w * 0.325, h * 0.39), Vector2(w * 0.37, h * 0.355),
		Vector2(w * 0.405, h * 0.40), Vector2(w * 0.44, h * 0.39)
	]), Color("#f7fff0"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.68, h * 0.29), Vector2(w * 0.635, h * 0.43), Vector2(w * 0.68, h * 0.405),
		Vector2(w * 0.72, h * 0.45), Vector2(w * 0.755, h * 0.43)
	]), Color("#f4fff1"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.23, h * 0.52), Vector2(w * 0.37, h * 0.23), Vector2(w * 0.33, h * 0.50),
		Vector2(w * 0.28, h * 0.58)
	]), Color("#5f9486", 0.72))

	# Rolling green foothills and sunny meadows.
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, h * 0.60), Vector2(w * 0.20, h * 0.49), Vector2(w * 0.39, h * 0.62),
		Vector2(w * 0.58, h * 0.47), Vector2(w * 0.78, h * 0.62), Vector2(w, h * 0.48),
		Vector2(w, h), Vector2(0, h)
	]), Color("#70b978"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, h * 0.76), Vector2(w * 0.22, h * 0.62), Vector2(w * 0.43, h * 0.73),
		Vector2(w * 0.67, h * 0.60), Vector2(w, h * 0.72), Vector2(w, h), Vector2(0, h)
	]), Color("#3d9b62"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.53, h), Vector2(w * 0.62, h * 0.77), Vector2(w * 0.70, h * 0.70),
		Vector2(w * 0.79, h * 0.80), Vector2(w * 0.90, h), 
	]), Color("#8acb70", 0.82))

	# Two bright waterfalls descend from the high rocks into the valley.
	for fall in range(2):
		var fx: float = w * (0.72 + float(fall) * 0.105)
		var top_y: float = h * (0.43 + float(fall) * 0.045)
		var bottom_y: float = h * (0.72 + float(fall) * 0.035)
		draw_line(Vector2(fx, top_y), Vector2(fx - w * 0.018, bottom_y), Color("#e7fbff", 0.92), maxf(3.0, w * 0.003), true)
		draw_line(Vector2(fx + w * 0.008, top_y + h * 0.02), Vector2(fx - w * 0.006, bottom_y - h * 0.015), Color("#8de7f5", 0.85), maxf(2.0, w * 0.0018), true)
		for stream in range(5):
			var stream_phase: float = fposmod(ambience_time * (0.18 + float(stream) * 0.025) + float(stream) * 0.19, 1.0)
			var stream_y: float = lerpf(top_y, bottom_y, stream_phase)
			var stream_x: float = lerpf(fx, fx - w * 0.018, stream_phase)
			draw_circle(Vector2(stream_x, stream_y), maxf(1.2, w * 0.0015), Color("#ffffff", 0.82))
		draw_circle(Vector2(fx - w * 0.018, bottom_y), h * 0.022, Color("#d9fbff", 0.7))

	# A winding turquoise river leads the eye through the valley.
	var river := PackedVector2Array([
		Vector2(w * 0.79, h), Vector2(w * 0.75, h * 0.88), Vector2(w * 0.68, h * 0.82),
		Vector2(w * 0.70, h * 0.75), Vector2(w * 0.64, h * 0.70), Vector2(w * 0.66, h * 0.66),
		Vector2(w * 0.62, h * 0.63), Vector2(w * 0.67, h * 0.62), Vector2(w * 0.72, h * 0.69),
		Vector2(w * 0.70, h * 0.76), Vector2(w * 0.77, h * 0.83), Vector2(w * 0.82, h)
	])
	draw_colored_polygon(river, Color("#38c4d5"))
	draw_polyline(PackedVector2Array([
		Vector2(w * 0.785, h), Vector2(w * 0.745, h * 0.88), Vector2(w * 0.675, h * 0.82),
		Vector2(w * 0.695, h * 0.75), Vector2(w * 0.65, h * 0.70)
	]), Color("#c8fbff", 0.8), 2.2, true)
	# Short highlights slide downstream to make the river visibly flow.
	for ripple in range(12):
		var phase: float = fposmod(ambience_time * (0.12 + float(ripple % 3) * 0.025) + float(ripple) * 0.083, 1.0)
		var river_x: float = lerpf(w * 0.64, w * 0.79, phase)
		var river_y: float = lerpf(h * 0.70, h * 0.98, phase)
		var ripple_width: float = w * (0.008 + float(ripple % 3) * 0.003)
		draw_line(Vector2(river_x, river_y), Vector2(river_x + ripple_width, river_y - h * 0.004), Color("#e4ffff", 0.62), 1.5, true)

	# Pine forests frame the valley; small trunks and layered boughs add warmth.
	for tree in range(34):
		var tx: float = w * (0.015 + float(tree) * 0.029)
		var base_y: float = h * (0.88 + float(tree % 4) * 0.025)
		var tree_h: float = h * (0.075 + float((tree * 7) % 5) * 0.012)
		var tw: float = tree_h * 0.42
		var shade: Color = Color("#176348") if tree % 3 == 0 else Color("#237b50")
		draw_rect(Rect2(tx - tw * 0.045, base_y - tree_h * 0.16, tw * 0.09, tree_h * 0.19), Color("#805b3e"))
		for tier in range(3):
			var yy: float = base_y - tree_h * (0.38 + float(tier) * 0.25)
			var half: float = tw * (0.72 - float(tier) * 0.12)
			draw_colored_polygon(PackedVector2Array([
				Vector2(tx, yy - tree_h * 0.34), Vector2(tx - half, yy + tree_h * 0.13),
				Vector2(tx + half, yy + tree_h * 0.13)
			]), shade.lightened(float(tier) * 0.055))

	# A clear zig-zag trail and a tiny backpack climber on the right-hand slope.
	var trail := PackedVector2Array([
		Vector2(w * 0.91, h * 0.91), Vector2(w * 0.85, h * 0.81),
		Vector2(w * 0.89, h * 0.72), Vector2(w * 0.82, h * 0.64),
		Vector2(w * 0.85, h * 0.55), Vector2(w * 0.77, h * 0.47)
	])
	draw_polyline(trail, Color("#e8d29a", 0.95), 5.0, true)
	var climber := Vector2(w * 0.85, h * 0.55)
	draw_line(climber + Vector2(-4, 10), climber + Vector2(-9, 23), Color("#294e54"), 5.0, true)
	draw_line(climber + Vector2(-4, 10), climber + Vector2(5, 22), Color("#294e54"), 5.0, true)
	draw_line(climber + Vector2(-4, 4), climber + Vector2(7, 13), Color("#d85d42"), 7.0, true)
	draw_rect(Rect2(climber + Vector2(4, 4), Vector2(8, 12)), Color("#e9a33d"))
	draw_circle(climber + Vector2(-4, -3), 5.5, Color("#f1c49b"))
	draw_arc(climber + Vector2(-4, -4), 7.0, PI, TAU, 16, Color("#31515a"), 3.0)
	draw_line(climber + Vector2(-7, 2), climber + Vector2(-13, 12), Color("#294e54"), 4.0, true)

	# Wildflowers and sunlit grass in the foreground.
	for flower in range(42):
		var fx: float = w * (0.02 + float((flower * 17) % 95) / 100.0)
		var fy: float = h * (0.90 + float((flower * 11) % 9) * 0.011)
		var petal: Color = [Color("#fff1a8"), Color("#ffb7b1"), Color("#f6f8e8"), Color("#e7a8e8")][flower % 4]
		draw_line(Vector2(fx, fy + 3), Vector2(fx - 1, fy - 5), Color("#286b45"), 1.2)
		draw_circle(Vector2(fx, fy - 6), 2.1, petal)

	# Gentle translucent green wash at the left keeps menu text legible without
	# turning the whole scene into a dark panel.
	draw_rect(Rect2(0, 0, w * 0.58, h), Color("#123d38", 0.24))

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()

func _build_menu() -> void:
	var panel := VBoxContainer.new()
	panel.anchor_left = 0.055
	panel.anchor_top = 0.075
	panel.anchor_right = 0.57
	panel.anchor_bottom = 0.94
	panel.add_theme_constant_override("separation", 10)
	panel.add_theme_constant_override("alignment", BoxContainer.ALIGNMENT_CENTER)
	add_child(panel)

	var brand := Label.new()
	brand.text = "YaPaYCiN SUNAR"
	brand.add_theme_font_size_override("font_size", 15)
	brand.add_theme_color_override("font_color", Color("#fff0bd"))
	brand.add_theme_color_override("font_shadow_color", Color(0.05, 0.20, 0.14, 0.8))
	brand.add_theme_constant_override("shadow_offset_x", 1)
	brand.add_theme_constant_override("shadow_offset_y", 2)
	panel.add_child(brand)

	var title := Label.new()
	title.text = "ZORLU DAĞ"
	title.add_theme_font_size_override("font_size", 38)
	title.add_theme_color_override("font_color", Color("#ffffff"))
	title.add_theme_color_override("font_shadow_color", Color(0.04, 0.18, 0.14, 0.9))
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 3)
	panel.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "DOĞANIN KALBİNDE BİR MACERA"
	subtitle.add_theme_font_size_override("font_size", 17)
	subtitle.add_theme_color_override("font_color", Color("#e4fff0"))
	panel.add_child(subtitle)

	var rule := ColorRect.new()
	rule.color = Color("#f4d17d")
	rule.custom_minimum_size = Vector2(0, 3)
	panel.add_child(rule)

	var gap := Control.new()
	gap.custom_minimum_size.y = 12
	panel.add_child(gap)

	var intro := Label.new()
	intro.text = "Yeşil vadiler, coşkun sular ve karlı zirveler…\nBüyük tırmanış seni bekliyor!"
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro.add_theme_font_size_override("font_size", 18)
	intro.add_theme_color_override("font_color", Color("#ffffff"))
	intro.add_theme_color_override("font_shadow_color", Color(0.02, 0.14, 0.12, 0.9))
	intro.add_theme_constant_override("shadow_offset_x", 1)
	intro.add_theme_constant_override("shadow_offset_y", 2)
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
	normal.bg_color = Color("#278b55")
	normal.corner_radius_top_left = 13
	normal.corner_radius_top_right = 13
	normal.corner_radius_bottom_left = 13
	normal.corner_radius_bottom_right = 13
	normal.border_color = Color("#b8efaa")
	normal.set_border_width_all(2)
	normal.shadow_color = Color(0.02, 0.16, 0.10, 0.38)
	normal.shadow_size = 8
	normal.shadow_offset = Vector2(0, 3)
	normal.content_margin_left = 16.0
	normal.content_margin_right = 16.0
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#36a968")
	hover.shadow_size = 12
	start.add_theme_stylebox_override("normal", normal)
	start.add_theme_stylebox_override("hover", hover)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("#176b43")
	start.add_theme_stylebox_override("pressed", pressed)
	start.add_theme_stylebox_override("focus", hover)
	start.add_theme_color_override("font_hover_color", Color.WHITE)
	start.add_theme_color_override("font_color", Color.WHITE)
	start.pressed.connect(_start_climb)
	panel.add_child(start)

	var how_to := Button.new()
	how_to.text = "NASIL OYNANIR?"
	how_to.custom_minimum_size = Vector2(0, 46)
	how_to.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_secondary_button(how_to)
	how_to.add_theme_font_size_override("font_size", 17)
	how_to.pressed.connect(_show_how_to_play)
	panel.add_child(how_to)

	var stats := Button.new()
	stats.text = "İSTATİSTİKLERİM"
	stats.custom_minimum_size = Vector2(0, 46)
	stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_secondary_button(stats)
	stats.add_theme_font_size_override("font_size", 17)
	stats.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/statistics.tscn"))
	panel.add_child(stats)

	var achievements := Button.new()
	achievements.text = "BAŞARIMLARIM"
	achievements.custom_minimum_size = Vector2(0, 46)
	achievements.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_secondary_button(achievements)
	achievements.add_theme_font_size_override("font_size", 17)
	achievements.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/achievements.tscn"))
	panel.add_child(achievements)

	var foot := Label.new()
	foot.text = "4 DAĞ  •  40 SEVİYE  •  ÇEVRİMDIŞI"
	foot.add_theme_font_size_override("font_size", 12)
	foot.add_theme_color_override("font_color", Color("#efffe9"))
	panel.add_child(foot)


func _style_secondary_button(button: Button) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#174e50", 0.92)
	normal.border_color = Color("#b2dfc0")
	normal.set_border_width_all(1)
	normal.corner_radius_top_left = 11
	normal.corner_radius_top_right = 11
	normal.corner_radius_bottom_left = 11
	normal.corner_radius_bottom_right = 11
	normal.content_margin_left = 14.0
	normal.content_margin_right = 14.0
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#24716a")
	hover.border_color = Color("#fff0bd")
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("#123c43")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", hover)
	button.add_theme_color_override("font_color", Color("#f4fff7"))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color("#fff0bd"))

func _show_how_to_play() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "DAĞ MACERASI REHBERİ"
	dialog.dialog_text = "• Dik dağ yamacında kaya çıkıntılarına tutunarak zirveye tırman. Başlangıç noktan güvenlidir.\n\n• Yalnızca erişebildiğin üst kaya tutamaklarına ilerleyebilirsin. Kayalardaki sayılar çevredeki gizli patlayıcı tuzakları gösterir.\n\n• İşaretleme moduyla şüphelendiğin tuzakları işaretle. Sisleri aşmak için yaklaştıkça çevren açılır.\n\n• Dağ kampları kontrol noktandır. Canların biterse son kampa dönersin; deneme puanının yarısını kaybedersin.\n\n• Zirveye ulaş, seviyeyi tamamla ve sonraki dağı aç!"
	add_child(dialog)
	dialog.popup_centered(Vector2i(500, 360))

func _start_climb() -> void:
	get_tree().change_scene_to_packed(MOUNTAIN_SCENE)
