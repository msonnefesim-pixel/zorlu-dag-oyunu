extends RefCounted

static func add_to(root: Control) -> void:
	const BUILD_VERSION := "Y 54"
	var version_text := BUILD_VERSION
	if FileAccess.file_exists("res://build_version.txt"):
		var saved_version := FileAccess.get_file_as_string("res://build_version.txt").strip_edges()
		if saved_version == BUILD_VERSION:
			version_text = saved_version

	var panel := PanelContainer.new()
	panel.name = "BuildVersionBadge"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.z_index = 100
	panel.offset_left = 12
	panel.offset_top = 8
	panel.offset_right = 88
	panel.offset_bottom = 34

	var style := StyleBoxFlat.new()
	style.bg_color = Color("#171d25", 0.92)
	style.border_color = Color("#b74350")
	style.set_border_width_all(1)
	style.corner_radius_top_left = 5
	style.corner_radius_top_right = 5
	style.corner_radius_bottom_left = 5
	style.corner_radius_bottom_right = 5
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 3
	style.content_margin_bottom = 3
	panel.add_theme_stylebox_override("panel", style)

	var label := Label.new()
	label.text = version_text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", Color("#f4f4f4"))
	panel.add_child(label)
	root.add_child(panel)
