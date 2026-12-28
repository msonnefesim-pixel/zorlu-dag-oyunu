extends SceneTree

const Save = preload("res://scripts/local_save.gd")
const Progression = preload("res://scripts/progression.gd")

func _initialize() -> void:
	call_deferred("_run_navigation_checks")

func _expect(condition: bool, message: String) -> bool:
	if not condition:
		push_error("NAVIGATION TEST FAILED: " + message)
		quit(1)
		return false
	return true

func _run_navigation_checks() -> void:
	var title_scene: PackedScene = load("res://scenes/main.tscn")
	if not _expect(title_scene != null, "Canlı doğa ana menüsü sahnesi yüklenmeli."):
		return
	var title_screen := title_scene.instantiate()
	root.add_child(title_screen)
	await process_frame
	var title_initial_time: float = title_screen.ambience_time
	await create_timer(0.20).timeout
	if not _expect(title_screen.ambience_time > title_initial_time, "Ana menü bulut ve su ambiyansı zamanla ilerlemeli."):
		return
	title_screen.queue_free()
	await process_frame

	Save.clear_save()
	if not _expect(Save.save_game({
		"completed_levels": [0, 0, 5, 20, -3, 99],
		"current_level_id": 20
	}), "Bozuk ilerleme senaryosu için test kaydı yazılamadı."):
		return
	var mountain_scene: PackedScene = load("res://scenes/mountain_map.tscn")
	if not _expect(mountain_scene != null, "Dağ seçimi sahnesi yüklenmeli."):
		return
	var mountain_screen := mountain_scene.instantiate()
	root.add_child(mountain_screen)
	await process_frame
	var initial_animation_time: float = mountain_screen.animation_time
	await process_frame
	if not _expect(mountain_screen.animation_time > initial_animation_time, "Dağ haritasının canlı rota animasyonu ilerlemeli."):
		return
	var mountain_buttons := mountain_screen.find_children("*", "Button", true, false)
	if not _expect(mountain_buttons.size() == 5, "Dağ ekranında dört dağ ve geri düğmesi olmalı."):
		return
	if not _expect(not (mountain_buttons[0] as Button).disabled, "İlk dağ kayıt temizliğinden sonra açık kalmalı."):
		return
	if not _expect((mountain_buttons[1] as Button).disabled, "Atlanmış seviyeler ikinci dağı erken açmamalı."):
		return
	mountain_screen.queue_free()
	await process_frame

	var completed_first_mountain: Array[int] = []
	for level_id in range(Progression.LEVELS_PER_MOUNTAIN):
		completed_first_mountain.append(level_id)
	if not _expect(Save.save_game({"completed_levels": completed_first_mountain, "current_level_id": 10, "banked_points": 500}), "Dağ açılış animasyonu test kaydı yazılamadı."):
		return
	mountain_screen = mountain_scene.instantiate()
	root.add_child(mountain_screen)
	await process_frame
	mountain_buttons = mountain_screen.find_children("*", "Button", true, false)
	if not _expect(not (mountain_buttons[1] as Button).disabled, "İlk dağ tamamlanınca ikinci dağ açılmalı."):
		return
	var unlock_notices := mountain_screen.find_children("MountainUnlockNotice", "Label", true, false)
	if not _expect(unlock_notices.size() == 1 and (unlock_notices[0] as Label).text.contains("UÇURUM DAĞI"), "Yeni dağ açılış bildirimi görünmeli."):
		return
	var saved_unlocks: Array = Save.load_game().get("seen_mountain_unlocks", [])
	if not _expect(saved_unlocks.has(1), "Dağ açılış bildirimi tekrar gösterilmemesi için kaydedilmeli."):
		return
	mountain_screen.queue_free()
	await process_frame

	# Dağ açılış senaryosunun kayıt verisini sonraki seviye kilidi testinden ayır.
	# Aksi halde ilk dağın 10 seviyesi tamamlanmış kaldığından 2–10. seviyeler
	# doğru biçimde açık olur ve test yanlışlıkla hata verir.
	if not _expect(Save.save_game({"completed_levels": [0], "current_level_id": 1}), "Seviye kilidi test kaydı yazılamadı."):
		return
	set_meta("selected_mountain_index", 0)
	var level_scene: PackedScene = load("res://scenes/level_select.tscn")
	if not _expect(level_scene != null, "Seviye seçimi sahnesi yüklenmeli."):
		return
	var level_screen := level_scene.instantiate()
	root.add_child(level_screen)
	await process_frame
	var level_buttons := level_screen.find_children("*", "Button", true, false)
	if not _expect(level_buttons.size() == 11, "Seviye ekranında on seviye ve geri düğmesi olmalı."):
		return
	if not _expect(not (level_buttons[0] as Button).disabled, "İlk seviye yeni oyuncuya açık olmalı."):
		return
	if not _expect((level_buttons[0] as Button).text.contains("3 CAN"), "Kayalık Dağ seviyesi 3 can göstermeli."):
		return
	if not _expect(not (level_buttons[1] as Button).disabled, "Tamamlanmış ilk seviye ikinci seviyeyi açmalı."):
		return
	for index in range(2, 10):
		if not _expect((level_buttons[index] as Button).disabled, "Önceki seviye tamamlanmadan sonraki seviye kilitli olmalı."):
			return
	print("BAŞARILI: Dağ ve seviye ekranları, bozuk ilerleme kaydıyla güvenli açıldı.")
	if not _expect(Save.clear_save(), "Navigasyon testi kaydı temizlenemedi."):
		return
	quit(0)
