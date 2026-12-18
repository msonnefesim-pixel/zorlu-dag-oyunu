extends Control

const Progression = preload("res://scripts/progression.gd")
const Save = preload("res://scripts/local_save.gd")
const LEVEL_SCENE: PackedScene = preload("res://scenes/level_select.tscn")
const VersionBadge = preload("res://scripts/version_badge.gd")

var completed_levels: Array[int] = []
var mountain_buttons: Array[Button] = []

func _ready() -> void:
	_build_screen()
	VersionBadge.add_to(self)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#0b1017"))
	var w := size.x
	var h := size.y
	for i in range(4):
		var x := w * (0.12 + float(i) * 0.24)
		var base := h * 0.42
		var peak_h := h * (0.18 + float(i % 2) * 0.045)
		var peak := Vector2(x, base - peak_h)
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - w * 0.10, base), peak,
			Vector2(x + w * 0.11, base)
		]), Color("#27333e") if i == 0 else Color(0.20, 0.25, 0.30, 0.45))
		draw_line(peak, peak + Vector2(0, -h * 0.055), Color("#b8c1c8") if i == 0 else Color(0.55, 0.60, 0.65, 0.3), 2.0)
		if i == 0:
			draw_colored_polygon(PackedVector2Array([
				peak + Vector2(1, -h * 0.05),
				peak + Vector2(w * 0.035, -h * 0.04),
				peak + Vector2(1, -h * 0.03)
			]), Color("#c83c49"))

func _build_screen() -> void:
	var data := Save.load_game()
	for value in data.get("completed_levels", []):
		var id := int(value)
		if id >= 0 and id < Progression.TOTAL_LEVELS and not completed_levels.has(id):
			completed_levels.append(id)

	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 7)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, 18)
	add_child(margin)
	margin.add_child(root)

	var heading := Label.new()
	heading.text = "DAĞLARIN ÇAĞRISI"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 28)
	heading.add_theme_color_override("font_color", Color("#f1f3f5"))
	root.add_child(heading)
	var subtitle := Label.new()
	subtitle.text = "Tırmanacağın dağı seç  •  İlk zirve seni bekliyor"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 14)
	subtitle.add_theme_color_override("font_color", Color("#aeb8c2"))
	root.add_child(subtitle)

	var grid := GridContainer.new()
	grid.columns = 4
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 8)
	root.add_child(grid)

	for i in range(Progression.MOUNTAIN_NAMES.size()):
		var first_level := i * Progression.LEVELS_PER_MOUNTAIN
		var unlocked := Progression.is_level_unlocked(first_level, completed_levels)
		var finished := Progression.get_mountain_completion_count(completed_levels, i)
		var button := Button.new()
		button.custom_minimum_size = Vector2(190, 190)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.size_flags_vertical = Control.SIZE_EXPAND_FILL
		button.disabled = not unlocked
		button.text = ("▲\n" if unlocked else "🔒\n") + Progression.MOUNTAIN_NAMES[i] + "\n" + ("%d / 10 SEVİYE" % finished if unlocked else "KİLİTLİ")
		button.add_theme_font_size_override("font_size", 19)
		button.add_theme_color_override("font_color", Color("#f1f3f5") if unlocked else Color("#818b95"))
		button.add_theme_stylebox_override("normal", _card_style(Color("#26323d") if unlocked else Color("#171e26")))
		button.add_theme_stylebox_override("hover", _card_style(Color("#344451")))
		button.add_theme_stylebox_override("pressed", _card_style(Color("#8f303b")))
		if unlocked:
			button.pressed.connect(_open_mountain.bind(i))
		grid.add_child(button)
		mountain_buttons.append(button)

	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(bottom)
	var back := Button.new()
	back.text = "ANA MENÜ"
	back.custom_minimum_size = Vector2(180, 42)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main.tscn"))
	bottom.add_child(back)
	var progress := Label.new()
	progress.text = "GENEL İLERLEME  %d / 40" % completed_levels.size()
	progress.add_theme_color_override("font_color", Color("#c65a60"))
	progress.add_theme_font_size_override("font_size", 14)
	bottom.add_child(progress)

func _open_mountain(index: int) -> void:
	get_tree().set_meta("selected_mountain_index", index)
	get_tree().change_scene_to_packed(LEVEL_SCENE)

func _card_style(fill: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.corner_radius_top_left = 10
	style.corner_radius_top_right = 10
	style.corner_radius_bottom_left = 10
	style.corner_radius_bottom_right = 10
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.border_color = Color("#8f3a45") if fill.r > 0.1 else Color("#3b4650")
	return style
