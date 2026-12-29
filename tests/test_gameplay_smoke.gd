extends SceneTree

const GAME_SCENE: PackedScene = preload("res://scenes/game.tscn")

func _initialize() -> void:
	call_deferred("_run_smoke_test")

func _run_smoke_test() -> void:
	var game := GAME_SCENE.instantiate()
	root.add_child(game)
	await process_frame

	assert(game.get("board_grid") != null, "Oyun tahtası oluşturulmalı.")
	assert(game.get("tile_buttons") is Array, "Tırmanış tutamakları oluşturulmalı.")
	assert(game.get("tile_buttons").size() == 49, "7x7 dağ rotası 49 tutamak içermeli.")
	assert(game.get("climber_actor") != null, "Dağcı karakteri oluşturulmalı.")
	assert(game.get("tutorial_dialog") is AcceptDialog, "İlk kez oynayan kullanıcıya rehber sunulmalı.")
	assert(game.get("help_button") is Button and game.get("help_button").text == "REHBER", "Oyun içinde rehber her zaman erişilebilir olmalı.")
	assert(str(game.get("tutorial_dialog").dialog_text).contains("ALTIN HALKA") and str(game.get("tutorial_dialog").dialog_text).contains("KAMPLAR"), "Rehber tırmanış, mayın ve kontrol noktası kurallarını açıklamalı.")
	assert(game.get("help_button").get_parent().get_child_count() == 4, "Telefon alt çubuğunda dört temel kontrol bulunmalı.")
	assert(game.get("climb_trace_overlay") != null, "Gerçek tırmanış rotası katmanı oluşturulmalı.")
	assert(game.get("climber_actor").size.x >= 128.0 and game.get("climber_actor").size.y >= 174.0, "Dağcı yeni büyük sahne ölçeğinde görünmeli.")
	assert(game.get("climb_trace") is Array and game.get("climb_trace").size() == 1, "Yeni deneme başlangıç tutamağını rota kaydına almalı.")
	assert(int(game.get("climb_streak")) == 0, "Yeni deneme tırmanış serisini sıfırlamalı.")
	game.set("attempt_points", 0)
	game.call("_award_safe_climb_step")
	game.call("_award_safe_climb_step")
	assert(int(game.get("attempt_points")) == 4 and int(game.get("climb_streak")) == 2, "İki güvenli tutamak toplam 4 puan kazandırmalı.")
	game.call("_award_safe_climb_step")
	game.call("_award_safe_climb_step")
	game.call("_award_safe_climb_step")
	assert(int(game.get("attempt_points")) == 13 and int(game.get("best_climb_streak")) == 5, "Beş güvenli adım toplam 13 puan ve yalnızca +3 seri bonusu vermeli.")
	assert(bool(game.get("climber_actor").visible), "Dağcı başlangıçta görünür olmalı.")
	var status_panel = game.get("status_label").get_parent()
	assert(status_panel.get_parent() == game.get("board_grid").get_parent(), "Durum bandı dağ sahnesinin dışında, aynı ekran düzeninde bulunmalı.")
	assert(status_panel.get_index() == game.get("board_grid").get_index() + 1, "Durum bandı dağ sahnesinin hemen altında ve araç çubuğunun üstünde olmalı.")
	assert(status_panel.size.y >= 28.0, "Durum bandı telefonda okunabilir bir yüksekliği korumalı.")
	assert(game.get("climber_actor").z_index > game.get("mountain_decor_overlay").z_index, "Dağcı ön plan dekorunun üzerinde kalmalı.")
	var hold_positions := {}
	for hold in game.get("tile_buttons"):
		assert(hold.size.x >= 44.0 and hold.size.y >= 44.0, "Her kaya tutamağı dokunmatik hedef boyutunu korumalı.")
		hold_positions[Vector2i(roundi(hold.position.x), roundi(hold.position.y))] = true
	assert(hold_positions.size() == 49, "49 tutamak birbirinin üzerine binmeden yerleşmeli.")
	assert(int(game.call("_get_lives_for_level", 0)) == 3, "İlk iki dağ üç can kuralını korumalı.")
	assert(int(game.call("_get_lives_for_level", 20)) == 2, "Son iki dağ iki can kuralını korumalı.")

	game.queue_free()
	await process_frame
	print("BAŞARILI: Y94 dengeli puan ekonomisi ve tırmanış serisi, Y92 rehber, kontroller, 49 tutamak ve can kuralları doğrulandı.")
	quit(0)
