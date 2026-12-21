extends Control

signal resolved(success: bool, message: String)

var animation_time: float = 0.0
var safe_lane: int = 1

func set_scenario(seed_value: int) -> void:
	safe_lane = abs(seed_value * 17 + 11) % 3
	queue_redraw()

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 100
	set_process(true)
	_build_panel()

func _process(delta: float) -> void:
	animation_time = fmod(animation_time + delta, 8.0)
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	var scene_width: float = minf(size.x - 42.0, 390.0)
	var top: float = center.y - 148.0
	var lane_gap: float = scene_width / 3.0
	for lane in range(3):
		var x: float = center.x - lane_gap + (float(lane) + 0.5) * lane_gap
		draw_line(Vector2(x, top + 10.0), Vector2(x, top + 112.0), Color("#8c9aa4", 0.35), 3.0, true)
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 13, top + 111), Vector2(x - 6, top + 96),
			Vector2(x + 9, top + 99), Vector2(x + 15, top + 112)
		]), Color("#69747d", 0.7))
		if lane != safe_lane:
			var phase: float = fposmod(animation_time * 1.1 + float(lane) * 1.6, 2.7) / 2.7
			var rock_y: float = top + 20.0 + phase * 78.0
			var rock_center := Vector2(x + sin(animation_time * 2.1 + float(lane)) * 4.0, rock_y)
			draw_circle(rock_center + Vector2(2, 4), 15.0, Color("#080d12", 0.65))
			draw_circle(rock_center, 14.0, Color("#7d7771"))
			draw_arc(rock_center, 11.0, 0.3, 2.7, 14, Color("#c3b6a8"), 2.0, true)
			draw_line(rock_center + Vector2(-4, -4), rock_center + Vector2(3, 2), Color("#353b40"), 2.0, true)
	# Dust and small fragments tumble below the moving boulders.
	for fragment in range(9):
		var x: float = center.x - scene_width * 0.43 + fposmod(float(fragment) * 37.0 + animation_time * 21.0, scene_width * 0.86)
		var y: float = top + 112.0 + sin(animation_time * 3.0 + float(fragment)) * 5.0
		draw_circle(Vector2(x, y), 1.4 + float(fragment % 3) * 0.6, Color("#c4a78d", 0.55))

func _build_panel() -> void:
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.015, 0.025, 0.04, 0.90)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.add_theme_constant_override("margin_left", 18)
	center.add_theme_constant_override("margin_right", 18)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(0, 350)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#111b25")
	style.border_color = Color("#a45a43")
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 13
	style.content_margin_bottom = 13
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 7)
	panel.add_child(content)

	var title := Label.new()
	title.text = "KAYA DÜŞMESİ!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 21)
	title.add_theme_color_override("font_color", Color("#ffc09f"))
	content.add_child(title)

	var scene := Control.new()
	scene.custom_minimum_size = Vector2(0, 118)
	scene.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(scene)
	scene.draw.connect(_draw_scene.bind(scene))

	var description := Label.new()
	description.text = "Yukarıdan kopan kayalar üç geçide doğru yuvarlanıyor. Hareketlerini izle ve sığınacağın çıkıntıyı seç."
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.add_theme_font_size_override("font_size", 14)
	description.add_theme_color_override("font_color", Color("#e2e8ed"))
	content.add_child(description)

	_add_choice(content, "SOL KAYA ÇIKINTISI", 0)
	_add_choice(content, "ORTADAKİ DAR YARIK", 1)
	_add_choice(content, "SAĞ KAYA ÇIKINTISI", 2)

func _draw_scene(_control: Control) -> void:
	pass

func _add_choice(parent: VBoxContainer, caption: String, lane: int) -> void:
	var choice := Button.new()
	choice.text = caption
	choice.custom_minimum_size = Vector2(0, 43)
	choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choice.add_theme_font_size_override("font_size", 14)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#273541")
	normal.border_color = Color("#687987")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(8)
	choice.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#71313b")
	choice.add_theme_stylebox_override("hover", hover)
	choice.pressed.connect(_choose.bind(lane))
	parent.add_child(choice)

func _choose(lane: int) -> void:
	var success: bool = lane == safe_lane
	var outcome: String = "Kayaların hareketini doğru okudun ve yarığın içinde sığındın!" if success else "Yuvarlanan kaya sığınağını parçaladı. Bir can kaybettin."
	resolved.emit(success, outcome)
	queue_free()
