extends Control

const Progression = preload("res://scripts/progression.gd")
const Save = preload("res://scripts/local_save.gd")
const GAME_SCENE: PackedScene = preload("res://scenes/game.tscn")
const VersionBadge = preload("res://scripts/version_badge.gd")

var mountain_index: int = 0
var completed_levels: Array[int] = []

func _ready() -> void:
	if get_tree().has_meta("selected_mountain_index"):
		mountain_index = int(get_tree().get_meta("selected_mountain_index"))
		get_tree().remove_meta("selected_mountain_index")
	mountain_index = clampi(mountain_index, 0, Progression.MOUNTAIN_NAMES.size() - 1)
	var data := Save.load_game()
	for value in data.get("completed_levels", []):
		var id := int(value)
		if id >= 0 and id < Progression.TOTAL_LEVELS and not completed_levels.has(id):
			completed_levels.append(id)
	_build_screen()
	VersionBadge.add_to(self)

func _build_screen() -> void:
	draw_background()
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, 20)
	add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	margin.add_child(root)

	var heading := Label.new()
	heading.text = Progression.MOUNTAIN_NAMES[mountain_index].to_upper()
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 28)
	heading.add_theme_color_override("font_color", Color("#f1f3f5"))
	root.add_child(heading)
	var subtitle := Label.new()
	subtitle.text = "Tırmanış rotanı seç  •  Bu dağda her denemede %d canın var" % _get_lives_for_mountain(mountain_index)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 13)
	subtitle.add_theme_color_override("font_color", Color("#aeb8c2"))
	root.add_child(subtitle)

	var grid := GridContainer.new()
	var screen_width: float = get_viewport_rect().size.x
	grid.columns = 2 if screen_width < 560.0 else (3 if screen_width < 900.0 else 5)
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)

	var next_level_id := Progression.get_next_unlocked_level(completed_levels)
	var mountain_done := Progression.get_mountain_completion_count(completed_levels, mountain_index)
	var progress_header := Label.new()
	progress_header.text = "DAĞ İLERLEMESİ  %d / 10" % mountain_done
	progress_header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	progress_header.add_theme_font_size_override("font_size", 17)
	progress_header.add_theme_color_override("font_color", Color("#f0c5ca"))
	root.add_child(progress_header)
	var progress_track := ProgressBar.new()
	progress_track.min_value = 0
	progress_track.max_value = Progression.LEVELS_PER_MOUNTAIN
	progress_track.value = mountain_done
	progress_track.show_percentage = false
	progress_track.custom_minimum_size = Vector2(0, 10)
	var track_style := StyleBoxFlat.new()
	track_style.bg_color = Color("#27333d")
	track_style.corner_radius_top_left = 5
	track_style.corner_radius_top_right = 5
	track_style.corner_radius_bottom_left = 5
	track_style.corner_radius_bottom_right = 5
	progress_track.add_theme_stylebox_override("background", track_style)
	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = Color("#b84452")
	fill_style.corner_radius_top_left = 5
	fill_style.corner_radius_top_right = 5
	fill_style.corner_radius_bottom_left = 5
	fill_style.corner_radius_bottom_right = 5
	progress_track.add_theme_stylebox_override("fill", fill_style)
	progress_track.add_theme_stylebox_override("background", track_style)
	root.add_child(progress_track)
	var progress_caption := Label.new()
	progress_caption.text = "ZİRVEYE DOĞRU  •  %d%%" % int(round(float(mountain_done) / float(Progression.LEVELS_PER_MOUNTAIN) * 100.0))
	progress_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	progress_caption.add_theme_font_size_override("font_size", 11)
	progress_caption.add_theme_color_override("font_color", Color("#9faab4"))
	root.add_child(progress_caption)
	root.add_child(grid)
	for level_number in range(1, Progression.LEVELS_PER_MOUNTAIN + 1):
		var level_id := Progression.get_level_id(mountain_index, level_number)
		var unlocked := Progression.is_level_unlocked(level_id, completed_levels)
		var done := completed_levels.has(level_id)
		var is_next_target := level_id == next_level_id
		var button := Button.new()
		button.custom_minimum_size = Vector2(0, 112)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.size_flags_vertical = Control.SIZE_EXPAND_FILL
		button.disabled = not unlocked
		var symbol := "✓" if done else (str(level_number) if unlocked else "🔒")
		var state := "TAMAMLANDI" if done else ("SIRADAKİ HEDEF" if is_next_target else ("TIRMAN" if unlocked else "KİLİTLİ"))
		button.text = symbol + "\nSEVİYE " + str(level_number) + "\n" + state + "\n♥ %d CAN" % _get_lives_for_mountain(mountain_index)
		var card_font_size := 13 if screen_width < 560.0 else (14 if screen_width < 900.0 else 16)
		button.add_theme_font_size_override("font_size", card_font_size)
		button.add_theme_color_override("font_color", Color("#fff1f2") if is_next_target else (Color("#f1f3f5") if unlocked else Color("#79838d")))
		var normal_fill := Color("#9b3544") if is_next_target else (Color("#71313a") if done else (Color("#263640") if unlocked else Color("#171e26")))
		button.add_theme_stylebox_override("normal", _button_style(normal_fill, is_next_target, done))
		button.add_theme_stylebox_override("hover", _button_style(Color("#ad4653"), is_next_target, done))
		button.add_theme_stylebox_override("pressed", _button_style(Color("#bd4a57"), is_next_target, done))
		button.add_theme_stylebox_override("focus", _button_style(Color("#9f414d"), is_next_target, done))
		if unlocked:
			button.pressed.connect(_start_level.bind(level_id))
		grid.add_child(button)

	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(bottom)
	var back := Button.new()
	back.text = "DAĞLARA DÖN"
	back.custom_minimum_size = Vector2(180, 42)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/mountain_map.tscn"))
	bottom.add_child(back)


func _get_lives_for_mountain(index: int) -> int:
	return Progression.get_lives_for_mountain(index)

func draw_background() -> void:
	var background := Control.new()
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.set_script(load("res://scripts/mountain_backdrop.gd"))
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

func _start_level(level_id: int) -> void:
	get_tree().set_meta("selected_level_id", level_id)
	get_tree().change_scene_to_packed(GAME_SCENE)

func _button_style(fill: Color, is_target: bool = false, is_done: bool = false) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.corner_radius_top_left = 10
	style.corner_radius_top_right = 10
	style.corner_radius_bottom_left = 10
	style.corner_radius_bottom_right = 10
	var border_width := 2 if is_target else 1
	style.border_width_left = border_width
	style.border_width_top = border_width
	style.border_width_right = border_width
	style.border_width_bottom = border_width
	style.border_color = Color("#ff9aa1") if is_target else (Color("#789b8c") if is_done else Color("#a84b55"))
	if is_target:
		style.shadow_color = Color("#d94b56", 0.42)
		style.shadow_size = 8
		style.shadow_offset = Vector2(0, 2)
	elif is_done:
		style.shadow_color = Color("#172d2a", 0.55)
		style.shadow_size = 3
	return style
