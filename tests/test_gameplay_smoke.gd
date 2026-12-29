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
	assert(game.get("climber_actor").size.x >= 118.0 and game.get("climber_actor").size.y >= 164.0, "Dağcı yeni büyük sahne ölçeğinde görünmeli.")
	assert(game.get("climb_trace") is Array and game.get("climb_trace").size() == 1, "Yeni deneme başlangıç tutamağını rota kaydına almalı.")
	assert(bool(game.get("climber_actor").visible), "Dağcı başlangıçta görünür olmalı.")
	assert(int(game.call("_get_lives_for_level", 0)) == 3, "İlk iki dağ üç can kuralını korumalı.")
	assert(int(game.call("_get_lives_for_level", 20)) == 2, "Son iki dağ iki can kuralını korumalı.")

	game.queue_free()
	await process_frame
	print("BAŞARILI: Oyun sahnesi, 49 tırmanış tutamağı, dağcı ve can kuralları doğrulandı.")
	quit(0)
