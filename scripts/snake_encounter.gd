extends Control

signal resolved(success: bool, message: String)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 100
	_build_panel()

const SnakeVisual = preload("res://scripts/snake_visual.gd")

func _build_panel() -> void:
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.015, 0.025, 0.04, 0.88)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.add_theme_constant_override("margin_left", 18)
	center.add_theme_constant_override("margin_right", 18)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(0, 330)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#111b25")
	panel_style.border_color = Color("#a43f4b")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(14)
	panel_style.content_margin_left = 18
	panel_style.content_margin_right = 18
	panel_style.content_margin_top = 16
	panel_style.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 10)
	panel.add_child(content)

	var title := Label.new()
	title.text = "DEV YILAN!  •  HAYATTA KAL"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 21)
	title.add_theme_color_override("font_color", Color("#ffb3b8"))
	content.add_child(title)

	var serpent := SnakeVisual.new()
	serpent.custom_minimum_size = Vector2(0, 94)
	serpent.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(serpent)

	var description := Label.new()
	description.text = "Dev yılan dar geçidi kapatmış. Başının hareketini, çevredeki kaya çıkıntılarını ve halatının tutunabileceği yerleri incele. Hangi karar seni kurtaracak?"
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.add_theme_font_size_override("font_size", 15)
	description.add_theme_color_override("font_color", Color("#e2e8ed"))
	content.add_child(description)

	_add_choice(content, "1  •  Yanından hızla koş", false, "Yılan ani hareketini fark etti! Saldırıdan son anda kaçtın ama bir can kaybettin.")
	_add_choice(content, "2  •  Başını izle, sağ yarıktan geç", true, "Yılan diğer tarafa dönerken yarıktan geçtin. Soğukkanlı kararın seni kurtardı!")
	_add_choice(content, "3  •  Halatı çatlak kayaya bağla", false, "Çatlak kaya tutunmadı. Sertçe geri çekildin ve bir can kaybettin.")

func _add_choice(parent: VBoxContainer, caption: String, success: bool, outcome: String) -> void:
	var choice := Button.new()
	choice.text = caption
	choice.custom_minimum_size = Vector2(0, 52)
	choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choice.add_theme_font_size_override("font_size", 14)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#273541")
	normal.border_color = Color("#687987")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(8)
	normal.content_margin_left = 10
	normal.content_margin_right = 10
	choice.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#71313b")
	choice.add_theme_stylebox_override("hover", hover)
	choice.pressed.connect(_choose.bind(success, outcome))
	parent.add_child(choice)

func _choose(success: bool, outcome: String) -> void:
	resolved.emit(success, outcome)
	queue_free()
