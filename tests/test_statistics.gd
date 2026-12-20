extends SceneTree

const Save = preload("res://scripts/local_save.gd")

func _initialize() -> void:
	call_deferred("_run_checks")

func _run_checks() -> void:
	Save.clear_save()
	var scene: PackedScene = load("res://scenes/statistics.tscn")
	assert(scene != null, "İstatistik ekranı sahnesi yüklenmeli.")
	var screen := scene.instantiate()
	root.add_child(screen)
	await process_frame
	var labels := screen.find_children("*", "Label", true, false)
	var texts: Array[String] = []
	for node in labels:
		texts.append((node as Label).text)
	assert(texts.has("İSTATİSTİKLERİM"), "İstatistik başlığı görünmeli.")
	assert(texts.has("0 / 40"), "Yeni kayıtta tamamlanan seviye sıfır görünmeli.")
	assert(texts.has("0 / 4"), "Yeni kayıtta tamamlanan dağ sıfır görünmeli.")
	assert(texts.has("Kayalık Dağ") and texts.has("Uçurum Dağı") and texts.has("Karlı Dağ") and texts.has("Buz Dağı"), "Dört dağın ilerleme satırı görünmeli.")
	screen.queue_free()
	await process_frame

	var completed: Array[int] = []
	for level_id in range(12):
		completed.append(level_id)
	assert(Save.save_game({"completed_levels": completed, "banked_points": 1350, "current_level_id": 12}), "Örnek istatistik kaydı yazılmalı.")
	screen = scene.instantiate()
	root.add_child(screen)
	await process_frame
	labels = screen.find_children("*", "Label", true, false)
	texts.clear()
	for node in labels:
		texts.append((node as Label).text)
	assert(texts.has("12 / 40"), "Tamamlanan seviye sayısı kayıttan okunmalı.")
	assert(texts.has("1350"), "Biriken puan kayıttan okunmalı.")
	assert(texts.has("1 / 4"), "Tamamlanan dağ sayısı hesaplanmalı.")
	assert(texts.has("10/10") and texts.has("2/10"), "Dağ ilerlemeleri doğru gösterilmeli.")
	Save.clear_save()
	print("BAŞARILI: İstatistik ekranı boş ve ilerlemeli yerel kayıtlarla doğrulandı.")
	quit(0)
