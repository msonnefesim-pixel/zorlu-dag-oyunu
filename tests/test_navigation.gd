extends SceneTree

const Save = preload("res://scripts/local_save.gd")

func _initialize() -> void:
	call_deferred("_run_navigation_checks")

func _run_navigation_checks() -> void:
	Save.clear_save()
	var mountain_scene: PackedScene = load("res://scenes/mountain_map.tscn")
	assert(mountain_scene != null, "Dağ seçimi sahnesi yüklenmeli.")
	var mountain_screen := mountain_scene.instantiate()
	root.add_child(mountain_screen)
	await process_frame
	var mountain_buttons := mountain_screen.find_children("*", "Button", true, false)
	assert(mountain_buttons.size() == 5, "Dağ ekranında dört dağ ve geri düğmesi olmalı.")
	mountain_screen.queue_free()
	await process_frame

	set_meta("selected_mountain_index", 0)
	var level_scene: PackedScene = load("res://scenes/level_select.tscn")
	assert(level_scene != null, "Seviye seçimi sahnesi yüklenmeli.")
	var level_screen := level_scene.instantiate()
	root.add_child(level_screen)
	await process_frame
	var level_buttons := level_screen.find_children("*", "Button", true, false)
	assert(level_buttons.size() == 11, "Seviye ekranında on seviye ve geri düğmesi olmalı.")
	assert(not (level_buttons[0] as Button).disabled, "İlk seviye yeni oyuncuya açık olmalı.")
	assert((level_buttons[0] as Button).text.contains("3 CAN"), "Kayalık Dağ seviyesi 3 can göstermeli.")
	for index in range(1, 10):
		assert((level_buttons[index] as Button).disabled, "Önceki seviye tamamlanmadan sonraki seviye kilitli olmalı.")
	print("BAŞARILI: Dağ ve seviye seçim ekranları açıldı; 4 dağ ve 10 seviye düğmesi doğrulandı.")
	quit(0)
