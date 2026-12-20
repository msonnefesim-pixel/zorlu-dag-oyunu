extends SceneTree

const GAME_SCENE: PackedScene = preload("res://scenes/game.tscn")
const Save = preload("res://scripts/local_save.gd")
const Progression = preload("res://scripts/progression.gd")

func _initialize() -> void:
	call_deferred("_run_gameplay_checks")

func _run_gameplay_checks() -> void:
	var rules := GAME_SCENE.instantiate()
	assert(int(rules.call("_get_lives_for_level", 0)) == 3, "Kayalık Dağ 3 can vermeli.")
	assert(int(rules.call("_get_lives_for_level", 10)) == 3, "Uçurum Dağı 3 can vermeli.")
	assert(int(rules.call("_get_lives_for_level", 20)) == 2, "Karlı Dağ 2 can vermeli.")
	assert(int(rules.call("_get_lives_for_level", 30)) == 2, "Buz Dağı 2 can vermeli.")
	rules.free()
	Save.clear_save()
	var game := GAME_SCENE.instantiate()
	root.add_child(game)
	await process_frame

	var start: int = int(game.get("player_index"))
	var adjacent := _neighbors(start)
	assert(adjacent.size() >= 4, "Başlangıç karesinde en az dört komşu olmalı.")

	var mines: Array = game.get("mines")
	var revealed: Array = game.get("revealed")
	var explored: Array = game.get("explored")
	var flagged: Array = game.get("flagged")
	mines.clear()
	revealed.clear()
	explored.clear()
	flagged.clear()
	for i in range(49):
		mines.append(false)
		revealed.append(i == start)
		explored.append(true)
		flagged.append(false)

	var camp_indices: Array = game.get("camp_indices")
	var reached_camps: Array = game.get("reached_camps")
	camp_indices.clear()
	reached_camps.clear()

	var first_mine: int = adjacent[0]
	var second_mine: int = adjacent[1]
	var third_mine: int = adjacent[2]
	mines[first_mine] = true
	mines[second_mine] = true
	mines[third_mine] = true
	game.set("player_index", start)
	game.set("checkpoint_index", start)
	game.set("lives", 3)
	game.set("attempt_points", 80)
	game.set("banked_points", 0)
	game.set("game_over", false)

	game.call("_on_tile_pressed", first_mine)
	assert(int(game.get("lives")) == 2, "İlk mayında iki can kalmalı.")
	assert(int(game.get("player_index")) == start, "İlk mayında oyuncu yerinde kalmalı.")

	game.call("_on_tile_pressed", second_mine)
	assert(int(game.get("lives")) == 1, "İkinci mayında bir can kalmalı.")
	game.call("_on_tile_pressed", third_mine)
	assert(int(game.get("lives")) == 3, "Üç can bitince seviye can sayısı yenilenmeli.")
	assert(int(game.get("player_index")) == start, "Oyuncu son kontrol noktasına dönmeli.")
	assert(int(game.get("attempt_points")) == 40, "Deneme puanının yalnızca yarısı kalmalı.")

	var camp: int = adjacent[3]
	camp_indices.append(camp)
	game.call("_on_tile_pressed", camp)
	assert(int(game.get("checkpoint_index")) == camp, "Kampa ulaşınca kontrol noktası güncellenmeli.")
	assert(reached_camps.has(camp), "Ulaşılan kamp kaydedilmeli.")
	assert(int(game.get("banked_points")) == 150, "Kamp, kalan deneme puanını ve 100 puan ödülünü bankaya aktarmalı.")
	assert(int(game.get("attempt_points")) == 0, "Kamp sonrası deneme puanı sıfırlanmalı.")

	var summit: int = -1
	for candidate in _neighbors(camp):
		if candidate != start and candidate != camp and not bool(mines[candidate]):
			summit = candidate
			break
	assert(summit >= 0, "Kamp çevresinde güvenli zirve test karesi bulunmalı.")
	game.set("summit_index", summit)
	game.set("attempt_points", 25)
	game.call("_on_tile_pressed", summit)
	assert(bool(game.get("game_over")), "Zirveye ulaşınca seviye tamamlanmalı.")
	assert(game.get("completed_levels").has(0), "İlk seviye tamamlandı olarak kaydedilmeli.")
	assert(int(game.get("banked_points")) == 685, "Zirve ödülü ve güvenli adım puanı doğru eklenmeli.")
	var next_button: Button = game.get("attempt_button")
	assert(next_button.text == "SONRAKİ SEVİYE", "Zirvede sonraki seviye düğmesi görünmeli.")
	assert(Progression.get_next_unlocked_level(game.get("completed_levels")) == 1, "İlk seviye sonrası ikinci seviye sıradaki olmalı.")

	game.set("current_level_id", 30)
	game.set("lives", 2)
	game.call("_save_progress")
	var restored := GAME_SCENE.instantiate()
	root.add_child(restored)
	await process_frame
	assert(int(restored.get("current_level_id")) == 30, "Kayıtlı Buz Dağı seviyesi korunmalı.")
	assert(int(restored.get("lives")) == 2, "Kayıtlı Buz Dağı iki canı korunmalı.")
	restored.queue_free()
	await process_frame

	print("BAŞARILI: Can kuralları, mayın, kamp, puanlar, zirve, seviye geçişi ve kayıtlı dağ/can geri yüklemesi doğrulandı.")
	game.queue_free()
	await process_frame
	Save.clear_save()
	quit(0)

func _neighbors(index: int) -> Array[int]:
	var result: Array[int] = []
	var row: int = int(index / 7)
	var col: int = index % 7
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			if dx == 0 and dy == 0:
				continue
			var nr: int = row + dy
			var nc: int = col + dx
			if nr >= 0 and nr < 7 and nc >= 0 and nc < 7:
				result.append(nr * 7 + nc)
	return result
