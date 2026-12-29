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
	assert(game.get("climb_trace_overlay") != null, "Gerçek tırmanış rotası katmanı oluşturulmalı.")
	assert(game.get("climber_actor").size.x >= 128.0 and game.get("climber_actor").size.y >= 174.0, "Dağcı yeni büyük sahne ölçeğinde görünmeli.")
	assert(game.get("climb_trace") is Array and game.get("climb_trace").size() == 1, "Yeni deneme başlangıç tutamağını rota kaydına almalı.")
	assert(bool(game.get("climber_actor").visible), "Dağcı başlangıçta görünür olmalı.")
	assert(game.get("status_label").get_parent().get_parent() == game.get("board_grid"), "Durum bilgisi sahneye gömülü alt HUD üzerinde görünmeli.")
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
	print("BAŞARILI: Y89 sahne HUD katmanı, 49 doğal tutamak, dağcı ve can kuralları doğrulandı.")
	quit(0)
