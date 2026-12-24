extends Control

signal resolved(success: bool, message: String)

const BRIDGE_NAMES: Array[String] = ["SOL BUZ KÖPRÜSÜ", "ORTA BUZ KÖPRÜSÜ", "SAĞ BUZ KÖPRÜSÜ"]
const BRIDGE_ORDERS: Array = [
	[0, 1, 2], [0, 2, 1], [1, 0, 2],
	[1, 2, 0], [2, 0, 1], [2, 1, 0]
]

var safe_bridge: int = 2
var bridge_order: Array = [0, 1, 2]
var resolved_once: bool = false

func set_scenario(seed_value: int) -> void:
	bridge_order = BRIDGE_ORDERS[absi(seed_value * 29 + 7) % BRIDGE_ORDERS.size()].duplicate()
	safe_bridge = int(bridge_order[2])

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 100
	_build_panel()

func _build_panel() -> void:
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.015, 0.025, 0.04, 0.92)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.add_theme_constant_override("margin_left", 18)
	center.add_theme_constant_override("margin_right", 18)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(0, 370)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#102431")
	style.border_color = Color("#65b9d0")
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 9)
	panel.add_child(content)

	var title := Label.new()
	title.text = "BUZ ÇATLAĞI  •  KÖPRÜYÜ SEÇ"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 21)
	title.add_theme_color_override("font_color", Color("#b9efff"))
	content.add_child(title)

	var illustration := Control.new()
	illustration.custom_minimum_size = Vector2(0, 82)
	illustration.draw.connect(func():
		var w: float = illustration.size.x
		var h: float = illustration.size.y
		for lane in range(3):
			var x: float = w * (float(lane) + 0.5) / 3.0
			var tint := Color("#8ad9ed") if lane == safe_bridge else Color("#4c7181")
			illustration.draw_colored_polygon(PackedVector2Array([
				Vector2(x - 34, h * 0.82), Vector2(x - 24, h * 0.22),
				Vector2(x + 22, h * 0.28), Vector2(x + 34, h * 0.82)
			]), tint)
			illustration.draw_line(Vector2(x - 20, h * 0.36), Vector2(x + 20, h * 0.68), Color("#e4fbff", 0.8), 2.0, true)
			if lane != safe_bridge:
				illustration.draw_line(Vector2(x - 25, h * 0.42), Vector2(x + 23, h * 0.62), Color("#102431"), 3.0, true)
	)
	content.add_child(illustration)

	var description := Label.new()
	description.text = "Üç buz köprüsünden yalnızca biri sağlam. Yazılardaki ifadeleri karşılaştır; sadece BİR ifade doğru."
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.add_theme_font_size_override("font_size", 14)
	description.add_theme_color_override("font_color", Color("#e0edf2"))
	content.add_child(description)

	var clues := Label.new()
	clues.text = _get_clue_text()
	clues.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	clues.custom_minimum_size = Vector2(0, 66)
	clues.add_theme_font_size_override("font_size", 14)
	clues.add_theme_color_override("font_color", Color("#c8e9f2"))
	content.add_child(clues)

	for lane in range(3):
		var choice := Button.new()
		choice.text = BRIDGE_NAMES[lane]
		choice.custom_minimum_size = Vector2(0, 44)
		choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		choice.add_theme_font_size_override("font_size", 14)
		var normal := StyleBoxFlat.new()
		normal.bg_color = Color("#233c4a")
		normal.border_color = Color("#6795a7")
		normal.set_border_width_all(1)
		normal.set_corner_radius_all(8)
		choice.add_theme_stylebox_override("normal", normal)
		var hover := normal.duplicate() as StyleBoxFlat
		hover.bg_color = Color("#315c6d")
		choice.add_theme_stylebox_override("hover", hover)
		choice.pressed.connect(_choose.bind(lane))
		content.add_child(choice)

func _get_clue_text() -> String:
	var a: String = BRIDGE_NAMES[int(bridge_order[0])]
	var b: String = BRIDGE_NAMES[int(bridge_order[1])]
	var c: String = BRIDGE_NAMES[int(bridge_order[2])]
	return "I. Sağlam köprü %s veya %s.\nII. Sağlam köprü %s veya %s.\nIII. Sağlam köprü %s." % [a, b, b, c, a]

func _choose(lane: int) -> void:
	if resolved_once:
		return
	resolved_once = true
	var success: bool = lane == safe_bridge
	var outcome := "Çatlakları doğru okudun! Sağlam buz köprüsünden geçtin." if success else "Buz köprüsü kırıldı! Bir can kaybettin."
	resolved.emit(success, outcome)
	queue_free()
