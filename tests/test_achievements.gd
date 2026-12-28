extends SceneTree

const Save = preload("res://scripts/local_save.gd")

func _initialize() -> void:
	call_deferred("_run_checks")

func _texts(screen: Node) -> Array[String]:
	var result: Array[String] = []
	for node in screen.find_children("*", "Label", true, false):
		result.append((node as Label).text)
	return result

func _run_checks() -> void:
	Save.clear_save()
	var scene: PackedScene = load("res://scenes/achievements.tscn")
	assert(scene != null, "Başarımlar ekranı yüklenmeli.")
	var screen := scene.instantiate()
	root.add_child(screen)
	await process_frame
	var texts := _texts(screen)
	var scrolls := screen.find_children("AchievementScroll", "ScrollContainer", true, false)
	assert(scrolls.size() == 1, "Başarım listesi telefonda kaydırılabilir olmalı.")
	assert((scrolls[0] as ScrollContainer).horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED, "Yatay kaydırma kapalı olmalı.")
	assert(texts.has("Açılan başarımlar: 0 / 9"), "Yeni oyuncunun tüm başarımları kilitli olmalı.")
	assert(texts.has("İLK ZİRVE") and texts.has("BUZLARIN EFSANESİ") and texts.has("PUAN AVCISI"), "Başarım listesi tüm hedefleri içermeli.")
	assert(texts.count("ÖDÜL: KİLİTLİ") == 9, "Kilitli başarımların ödülleri açıklanmamalı.")
	assert(texts.has("0/1000"), "Puan başarımı başlangıçta sıfır ilerleme göstermeli.")
	assert(texts.count("GİZLİ BAŞARIM") == 2, "Gizli başarımlar koşulları açılana kadar saklanmalı.")
	assert(not texts.has("UZUN YOLUN USTASI") and not texts.has("DAĞLARIN ÖTESİNDE"), "Gizli başarım adları kilitliyken görünmemeli.")
	screen.queue_free()
	await process_frame

	var completed: Array[int] = []
	for level_id in range(10):
		completed.append(level_id)
	assert(Save.save_game({"completed_levels": completed, "banked_points": 650}), "Başarım test kaydı yazılmalı.")
	screen = scene.instantiate()
	root.add_child(screen)
	await process_frame
	texts = _texts(screen)
	assert(texts.has("Açılan başarımlar: 3 / 9"), "İlk dağ tamamlanınca üç başarım açılmalı.")
	assert(texts.has("KAYALIK DAĞ FATİHİ") and texts.has("AÇILDI"), "İlk dağ başarımı açılmalı.")
	assert(texts.has("ÖDÜL: ZİRVE ÇAYLAĞI") and texts.has("ÖDÜL: KAYALIK DAĞ FATİHİ"), "Açılan başarımların koleksiyon ödülleri gösterilmeli.")
	assert(texts.has("ÖDÜL: KİLİTLİ"), "Henüz açılmayan başarım ödülü gizli kalmalı.")
	assert(texts.has("10/20"), "İkinci dağın başarımı 10/20 ilerleme göstermeli.")
	assert(texts.has("650/1000"), "Puan başarımı biriken puanı doğru göstermeli.")
	screen.queue_free()
	await process_frame

	completed.clear()
	for level_id in range(40):
		completed.append(level_id)
	assert(Save.save_game({"completed_levels": completed.slice(0, 20), "banked_points": 2500}), "İlk gizli başarım test kaydı yazılmalı.")
	screen = scene.instantiate()
	root.add_child(screen)
	await process_frame
	texts = _texts(screen)
	assert(texts.has("Açılan başarımlar: 6 / 9"), "20 seviye ve 2.500 puanda ilk gizli başarım açılmalı.")
	assert(texts.has("UZUN YOLUN USTASI") and not texts.has("DAĞLARIN ÖTESİNDE"), "İlk gizli başarım tek başına açılmalı.")
	screen.queue_free()
	await process_frame

	assert(Save.save_game({"completed_levels": completed, "banked_points": 1200}), "Tamamlanmış oyun test kaydı yazılmalı.")
	screen = scene.instantiate()
	root.add_child(screen)
	await process_frame
	texts = _texts(screen)
	assert(texts.has("Açılan başarımlar: 7 / 9"), "40 seviye ve 1.200 puanda temel başarımlar açılmalı.")
	assert(texts.has("PUAN AVCISI") and texts.has("AÇILDI"), "1.000 puan başarımı açılmalı.")
	screen.queue_free()
	await process_frame

	assert(Save.save_game({"completed_levels": completed, "banked_points": 6000}), "İki gizli başarım test kaydı yazılmalı.")
	screen = scene.instantiate()
	root.add_child(screen)
	await process_frame
	texts = _texts(screen)
	assert(texts.has("Açılan başarımlar: 9 / 9"), "40 seviye ve 6.000 puanda tüm başarımlar açılmalı.")
	assert(texts.has("UZUN YOLUN USTASI") and texts.has("DAĞLARIN ÖTESİNDE"), "İki gizli başarım koşulları sağlanınca görünmeli.")
	Save.clear_save()
	screen.queue_free()
	await process_frame
	print("BAŞARILI: Başarımlar boş, ilk dağ ve 40 seviye kayıtlarıyla doğrulandı.")
	quit(0)
