extends Control

signal resolved(success: bool, message: String)

const LANE_NAMES: Array[String] = ["SOL", "ORTA", "SAĞ"]
const LANE_ORDERS: Array = [
	[0, 1, 2],
	[0, 2, 1],
	[1, 0, 2],
	[1, 2, 0],
	[2, 0, 1],
	[2, 1, 0]
]

var safe_lane: int = 2
var lane_order: Array = [0, 1, 2]
var resolved_once: bool = false

func set_scenario(seed_value: int) -> void:
	var order_index: int = absi(seed_value * 19 + 5) % LANE_ORDERS.size()
	lane_order = LANE_ORDERS[order_index].duplicate()
	safe_lane = int(lane_order[2])

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 100
	_build_panel()

const SnakeVisual = preload("res://scripts/snake_visual.gd")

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
	panel.custom_minimum_size = Vector2(0, 390)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#111b25")
	panel_style.border_color = Color("#a43f4b")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(14)
	panel_style.content_margin_left = 18
	panel_style.content_margin_right = 18
	panel_style.content_margin_top = 12
	panel_style.content_margin_bottom = 12
	panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 7)
	panel.add_child(content)

	var title := Label.new()
	title.text = "DEV YILAN!  •  GEÇİDİ BUL"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 21)
	title.add_theme_color_override("font_color", Color("#ffb3b8"))
	content.add_child(title)

	var serpent := SnakeVisual.new()
	serpent.custom_minimum_size = Vector2(0, 78)
	serpent.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(serpent)

	var description := Label.new()
	description.text = "Kayalara üç yazı kazınmış. Yalnızca BİRİ doğru. Yazıları karşılaştır ve güvenli geçidi seç."
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.add_theme_font_size_override("font_size", 14)
	description.add_theme_color_override("font_color", Color("#e2e8ed"))
	content.add_child(description)

	var claims := Label.new()
	claims.text = _get_claim_text()
	claims.add_theme_font_size_override("font_size", 14)
	claims.add_theme_color_override("font_color", Color("#f0d9b8"))
	claims.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	claims.custom_minimum_size = Vector2(0, 68)
	content.add_child(claims)

	_add_choice(content, "SOL KAYA YARIĞI", 0)
	_add_choice(content, "ORTA HALAT HATTI", 1)
	_add_choice(content, "SAĞ KAYA ÇIKINTISI", 2)

func _get_claim_text() -> String:
	var first_a: String = LANE_NAMES[int(lane_order[0])]
	var first_b: String = LANE_NAMES[int(lane_order[1])]
	var second_b: String = LANE_NAMES[int(lane_order[1])]
	var second_c: String = LANE_NAMES[int(lane_order[2])]
	var third: String = LANE_NAMES[int(lane_order[0])]
	return "I.  Güvenli geçit %s veya %s.\nII. Güvenli geçit %s veya %s.\nIII. Güvenli geçit %s." % [first_a, first_b, second_b, second_c, third]

func _claim_truths_for_lane(candidate_lane: int) -> Array[bool]:
	return [
		candidate_lane == int(lane_order[0]) or candidate_lane == int(lane_order[1]),
		candidate_lane == int(lane_order[1]) or candidate_lane == int(lane_order[2]),
		candidate_lane == int(lane_order[0])
	]

func _add_choice(parent: VBoxContainer, caption: String, lane: int) -> void:
	var choice := Button.new()
	choice.text = caption
	choice.custom_minimum_size = Vector2(0, 46)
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
	choice.pressed.connect(_choose.bind(lane))
	parent.add_child(choice)

func _choose(lane: int) -> void:
	if resolved_once:
		return
	resolved_once = true
	var success: bool = lane == safe_lane
	var outcome: String = "Yazıları doğru çözdün; güvenli geçitten kayalara tutunarak geçtin!" if success else "Seçtiğin geçit yılanın altında kaldı. Bir can kaybettin."
	resolved.emit(success, outcome)
	queue_free()
