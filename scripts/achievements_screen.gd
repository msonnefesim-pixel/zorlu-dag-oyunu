extends Control

const Save = preload("res://scripts/local_save.gd")
const Progression = preload("res://scripts/progression.gd")
const VersionBadge = preload("res://scripts/version_badge.gd")

const ACHIEVEMENTS: Array[Dictionary] = [
	{"id": "first_summit", "reward": "ZİRVE ÇAYLAĞI", "title": "İLK ZİRVE", "description": "İlk seviyeni tamamla.", "required": 1},
	{"id": "five_steps", "reward": "AZİMLİ TIRMANICI", "title": "İSTİKRARLI TIRMANIŞ", "description": "Toplam 5 seviyeyi tamamla.", "required": 5},
	{"id": "rocky_peak", "reward": "KAYALIK DAĞ FATİHİ", "title": "KAYALIK DAĞ FATİHİ", "description": "Kayalık Dağ'daki 10 seviyeyi bitir.", "required": 10},
	{"id": "cliff_peak", "reward": "UÇURUMUN EFENDİSİ", "title": "UÇURUMU AŞAN", "description": "Uçurum Dağı'ndaki 10 seviyeyi bitir.", "required": 20},
	{"id": "snow_peak", "reward": "KAR FIRTINASI", "title": "KARLARIN EFENDİSİ", "description": "Karlı Dağ'daki 10 seviyeyi bitir.", "required": 30},
	{"id": "ice_peak", "reward": "BUZLARIN EFSANESİ", "title": "BUZLARIN EFSANESİ", "description": "Buz Dağı'ndaki 10 seviyeyi bitir.", "required": 40},
	{"id": "point_hunter", "reward": "PUAN USTASI", "title": "PUAN AVCISI", "description": "Biriktirdiğin puanları 1.000'e ulaştır.", "required": 1000, "metric": "points"},
	{"id": "hidden_trail_master", "reward": "GİZLİ PATİKA KAŞİFİ", "title": "UZUN YOLUN USTASI", "description": "20 seviyeyi tamamla ve 2.000 puan biriktir.", "hidden": true, "required_levels": 20, "required_points": 2000},
	{"id": "hidden_legend", "reward": "DAĞLARIN EFSANESİ", "title": "DAĞLARIN ÖTESİNDE", "description": "40 seviyeyi tamamla ve 5.000 puan biriktir.", "hidden": true, "required_levels": 40, "required_points": 5000}
]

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
	layout.add_theme_constant_override("separation", 10)
	margin.add_child(layout)

	var heading := Label.new()
	heading.text = "BAŞARIMLARIM"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 28)
	heading.add_theme_color_override("font_color", Color("#f1f3f5"))
	layout.add_child(heading)

	var data: Dictionary = Save.load_game()
	var completed: Array[int] = []
	for value in data.get("completed_levels", []):
		var level_id := int(value)
		if level_id >= 0 and level_id < Progression.TOTAL_LEVELS and not completed.has(level_id):
			completed.append(level_id)
	var total := completed.size()
	var banked_points := maxi(0, int(data.get("banked_points", 0)))

	var summary := Label.new()
	summary.text = "Açılan başarımlar: %d / %d" % [_count_unlocked(total, banked_points), ACHIEVEMENTS.size()]
	summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	summary.add_theme_font_size_override("font_size", 16)
	summary.add_theme_color_override("font_color", Color("#f0c5ca"))
	layout.add_child(summary)

	var achievement_scroll := ScrollContainer.new()
	achievement_scroll.name = "AchievementScroll"
	achievement_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	achievement_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	achievement_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	layout.add_child(achievement_scroll)

	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 8)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	achievement_scroll.add_child(list)
	for index in range(ACHIEVEMENTS.size()):
		var achievement: Dictionary = ACHIEVEMENTS[index]
		var hidden: bool = bool(achievement.get("hidden", false))
		var required: int = int(achievement.get("required", 1))
		var progress_value: int = banked_points if str(achievement.get("metric", "levels")) == "points" else total
		var unlocked: bool
		if hidden:
			unlocked = total >= int(achievement["required_levels"]) and banked_points >= int(achievement["required_points"])
		else:
			unlocked = progress_value >= required
		var progress_amount: int
		var progress_max: int
		if hidden:
			progress_amount = 1 if unlocked else 0
			progress_max = 1
		else:
			progress_amount = mini(progress_value, required)
			progress_max = required
		var card := PanelContainer.new()
		card.name = "Achievement_" + str(achievement["id"])
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#38252d") if unlocked else Color("#202b36")
		style.border_color = Color("#b94b59") if unlocked else Color("#46515c")
		style.set_border_width_all(1)
		style.set_corner_radius_all(8)
		card.add_theme_stylebox_override("panel", style)
		list.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		card.add_child(row)
		var mark := Label.new()
		mark.text = "★" if unlocked else ("?" if hidden else "◇")
		mark.custom_minimum_size = Vector2(28, 0)
		mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mark.add_theme_font_size_override("font_size", 24)
		mark.add_theme_color_override("font_color", Color("#ffb7bf") if unlocked else Color("#87939e"))
		row.add_child(mark)

		var text_column := VBoxContainer.new()
		text_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(text_column)
		var name_label := Label.new()
		name_label.text = str(achievement["title"]) if (not hidden or unlocked) else "GİZLİ BAŞARIM"
		name_label.add_theme_font_size_override("font_size", 15)
		name_label.add_theme_color_override("font_color", Color("#fff1f2") if unlocked else Color("#c0c8cf"))
		text_column.add_child(name_label)
		var description := Label.new()
		description.text = str(achievement["description"]) if (not hidden or unlocked) else "Koşullarını keşfet ve sürprizi aç."
		description.add_theme_font_size_override("font_size", 12)
		description.add_theme_color_override("font_color", Color("#b7c0c8"))
		text_column.add_child(description)
		var reward_label := Label.new()
		reward_label.name = "Reward_" + str(achievement["id"])
		reward_label.text = "ÖDÜL: " + (str(achievement["reward"]) if unlocked else "KİLİTLİ")
		reward_label.add_theme_font_size_override("font_size", 11)
		reward_label.add_theme_color_override("font_color", Color("#f3c879") if unlocked else Color("#7f8b95"))
		text_column.add_child(reward_label)

		var progress_column := VBoxContainer.new()
		progress_column.custom_minimum_size = Vector2(58, 0)
		progress_column.alignment = BoxContainer.ALIGNMENT_CENTER
		progress_column.add_theme_constant_override("separation", 3)
		row.add_child(progress_column)
		var state := Label.new()
		state.text = "AÇILDI" if unlocked else ("???" if hidden else "%d/%d" % [progress_amount, required])
		state.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		state.add_theme_font_size_override("font_size", 10)
		state.add_theme_color_override("font_color", Color("#ffb7bf") if unlocked else Color("#aeb8c2"))
		progress_column.add_child(state)
		if not hidden or unlocked:
			var progress := ProgressBar.new()
			progress.min_value = 0
			progress.max_value = progress_max
			progress.value = progress_amount
			progress.show_percentage = false
			progress.custom_minimum_size = Vector2(54, 7)
			var track := StyleBoxFlat.new()
			track.bg_color = Color("#111a22")
			track.set_corner_radius_all(3)
			progress.add_theme_stylebox_override("background", track)
			var fill := StyleBoxFlat.new()
			fill.bg_color = Color("#b94b59") if unlocked else Color("#667784")
			fill.set_corner_radius_all(3)
			progress.add_theme_stylebox_override("fill", fill)
			progress_column.add_child(progress)
		if unlocked:
			_animate_unlocked_card(card, index)

	var back := Button.new()
	back.text = "ANA MENÜYE DÖN"
	back.custom_minimum_size = Vector2(0, 44)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main.tscn"))
	layout.add_child(back)

func _animate_unlocked_card(card: Control, order: int) -> void:
	card.pivot_offset = Vector2(0, 0)
	card.modulate = Color(1, 1, 1, 0.78)
	var reveal := create_tween()
	reveal.set_trans(Tween.TRANS_BACK)
	reveal.set_ease(Tween.EASE_OUT)
	reveal.tween_property(card, "modulate", Color.WHITE, 0.32).set_delay(0.045 * float(order))

func _count_unlocked(completed_count: int, banked_points: int) -> int:
	var count := 0
	for achievement in ACHIEVEMENTS:
		if bool(achievement.get("hidden", false)):
			if completed_count >= int(achievement["required_levels"]) and banked_points >= int(achievement["required_points"]):
				count += 1
		else:
			var progress_value := banked_points if str(achievement.get("metric", "levels")) == "points" else completed_count
			if progress_value >= int(achievement["required"]):
				count += 1
	return count
