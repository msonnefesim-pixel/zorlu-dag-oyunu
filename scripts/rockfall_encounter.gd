extends Control

signal resolved(success: bool, message: String)

const RockfallVisual = preload("res://scripts/rockfall_visual.gd")

var safe_lane: int = 1
var resolved_once: bool = false

func set_scenario(seed_value: int) -> void:
	safe_lane = abs(seed_value * 17 + 11) % 3

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 100
	_build_panel()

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

	var scene := RockfallVisual.new()
	scene.custom_minimum_size = Vector2(0, 112)
	scene.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scene.set_safe_lane(safe_lane)
	content.add_child(scene)

	var description := Label.new()
	description.text = "Yukarıdan kopan kayalar üç geçide doğru yuvarlanıyor. Hareketlerini izle ve sığınacağın çıkıntıyı seç."
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.add_theme_font_size_override("font_size", 14)
	description.add_theme_color_override("font_color", Color("#e2e8ed"))
	content.add_child(description)

	_add_choice(content, "SOL KAYA ÇIKINTISI", 0)
	_add_choice(content, "ORTADAKİ DAR YARIK", 1)
	_add_choice(content, "SAĞ KAYA ÇIKINTISI", 2)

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
	if resolved_once:
		return
	resolved_once = true
	var success: bool = lane == safe_lane
	var outcome: String = "Kayaların hareketini doğru okudun ve yarığın içinde sığındın!" if success else "Yuvarlanan kaya sığınağını parçaladı. Bir can kaybettin."
	resolved.emit(success, outcome)
	queue_free()
