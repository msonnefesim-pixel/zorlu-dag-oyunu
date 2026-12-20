extends Control

const Save = preload("res://scripts/local_save.gd")
const Progression = preload("res://scripts/progression.gd")
const VersionBadge = preload("res://scripts/version_badge.gd")

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_screen()
	VersionBadge.add_to(self)

func _build_screen() -> void:
	var background := Control.new()
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.set_script(load("res://scripts/mountain_backdrop.gd"))
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, 22)
	add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	margin.add_child(layout)

	var heading := Label.new()
	heading.text = "İSTATİSTİKLERİM"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 28)
	heading.add_theme_color_override("font_color", Color("#f1f3f5"))
	layout.add_child(heading)

	var subtitle := Label.new()
	subtitle.text = "Tırmanış yolculuğunun özeti"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 14)
	subtitle.add_theme_color_override("font_color", Color("#aeb8c2"))
	layout.add_child(subtitle)

	var data: Dictionary = Save.load_game()
	var completed: Array[int] = []
	for value in data.get("completed_levels", []):
		var level_id := int(value)
		if level_id >= 0 and level_id < Progression.TOTAL_LEVELS and not completed.has(level_id):
			completed.append(level_id)
	var score := maxi(0, int(data.get("banked_points", 0)))
	var current_level := clampi(int(data.get("current_level_id", 0)), 0, Progression.TOTAL_LEVELS - 1)

	var summary := GridContainer.new()
	summary.columns = 2
	summary.size_flags_vertical = Control.SIZE_EXPAND_FILL
	summary.add_theme_constant_override("h_separation", 12)
	summary.add_theme_constant_override("v_separation", 12)
	layout.add_child(summary)
	_add_stat_card(summary, "TAMAMLANAN SEVİYE", "%d / 40" % completed.size())
	_add_stat_card(summary, "BİRİKEN PUAN", str(score))
	_add_stat_card(summary, "TAMAMLANAN DAĞ", "%d / 4" % _count_completed_mountains(completed))
	_add_stat_card(summary, "MEVCUT HEDEF", "Seviye %d" % (current_level + 1))

	var mountain_heading := Label.new()
	mountain_heading.text = "DAĞLARDAKİ İLERLEMEN"
	mountain_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mountain_heading.add_theme_font_size_override("font_size", 17)
	mountain_heading.add_theme_color_override("font_color", Color("#f0c5ca"))
	layout.add_child(mountain_heading)

	var mountain_list := VBoxContainer.new()
	mountain_list.add_theme_constant_override("separation", 7)
	layout.add_child(mountain_list)
	for index in range(Progression.MOUNTAIN_NAMES.size()):
		var count := Progression.get_mountain_completion_count(completed, index)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		mountain_list.add_child(row)
		var name_label := Label.new()
		name_label.text = Progression.MOUNTAIN_NAMES[index]
		name_label.custom_minimum_size = Vector2(130, 0)
		name_label.add_theme_font_size_override("font_size", 13)
		name_label.add_theme_color_override("font_color", Color("#e1e6eb"))
		row.add_child(name_label)
		var progress := ProgressBar.new()
		progress.min_value = 0
		progress.max_value = Progression.LEVELS_PER_MOUNTAIN
		progress.value = count
		progress.show_percentage = false
		progress.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		progress.custom_minimum_size = Vector2(0, 15)
		var track := StyleBoxFlat.new()
		track.bg_color = Color("#27333d")
		track.set_corner_radius_all(5)
		progress.add_theme_stylebox_override("background", track)
		var fill := StyleBoxFlat.new()
		fill.bg_color = Color("#b84452")
		fill.set_corner_radius_all(5)
		progress.add_theme_stylebox_override("fill", fill)
		row.add_child(progress)
		var count_label := Label.new()
		count_label.text = "%d/10" % count
		count_label.custom_minimum_size = Vector2(42, 0)
		count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		count_label.add_theme_font_size_override("font_size", 13)
		count_label.add_theme_color_override("font_color", Color("#f0c5ca"))
		row.add_child(count_label)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(spacer)

	var back := Button.new()
	back.text = "ANA MENÜYE DÖN"
	back.custom_minimum_size = Vector2(0, 46)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main.tscn"))
	layout.add_child(back)

func _add_stat_card(parent: GridContainer, heading_text: String, value_text: String) -> void:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(0, 70)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#202b36")
	style.border_color = Color("#7e3a45")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	card.add_theme_stylebox_override("panel", style)
	parent.add_child(card)
	var content := VBoxContainer.new()
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 2)
	card.add_child(content)
	var heading := Label.new()
	heading.text = heading_text
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 11)
	heading.add_theme_color_override("font_color", Color("#aeb8c2"))
	content.add_child(heading)
	var value := Label.new()
	value.text = value_text
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	value.add_theme_font_size_override("font_size", 21)
	value.add_theme_color_override("font_color", Color("#fff1f2"))
	content.add_child(value)

func _count_completed_mountains(completed: Array) -> int:
	var total := 0
	for index in range(Progression.MOUNTAIN_NAMES.size()):
		if Progression.get_mountain_completion_count(completed, index) == Progression.LEVELS_PER_MOUNTAIN:
			total += 1
	return total
