extends SceneTree

const GAME_SCENE: PackedScene = preload("res://scenes/game.tscn")
const Save = preload("res://scripts/local_save.gd")

func _initialize() -> void:
	call_deferred("_run_fog_checks")

func _run_fog_checks() -> void:
	var checks_passed := true
	Save.clear_save()
	var game := GAME_SCENE.instantiate()
	root.add_child(game)
	await process_frame

	var explored: Array = game.get("explored")
	var player_index: int = int(game.get("player_index"))
	assert(explored.size() == 49, "Sis keşif dizisi 49 kare olmalı.")
	var player_row: int = int(player_index / 7)
	var player_col: int = player_index % 7
	var visible_count := 0
	for i in range(49):
		var row: int = int(i / 7)
		var col: int = i % 7
		var expected_visible: bool = abs(row - player_row) <= 2 and abs(col - player_col) <= 2
		if bool(explored[i]) != expected_visible:
			push_error("Başlangıçta yalnızca iki karelik sis alanı keşfedilmeli.")
			checks_passed = false
		if bool(game.get("tile_buttons")[i].visible) != expected_visible:
			push_error("Sis arkasındaki kaya tutamakları görünmemeli.")
			checks_passed = false
		if bool(explored[i]):
			visible_count += 1

	var mines: Array = game.get("mines")
	var next_safe := -1
	for i in range(49):
		if i != player_index and not bool(mines[i]):
			var row: int = int(i / 7)
			var col: int = i % 7
			if abs(row - player_row) <= 1 and abs(col - player_col) <= 1:
				next_safe = i
				break
	if next_safe < 0:
		push_error("Başlangıç çevresinde en az bir güvenli komşu kare olmalı.")
		checks_passed = false
		game.queue_free()
		Save.clear_save()
		quit(1)
		return
	game.call("_on_tile_pressed", next_safe)
	await process_frame

	var explored_after: Array = game.get("explored")
	var after_count := 0
	for value in explored_after:
		if bool(value):
			after_count += 1
	if after_count <= visible_count:
		push_error("Dağcı ilerleyince sis alanı genişlemeli.")
		checks_passed = false

	var saved: Dictionary = Save.load_game()
	if not saved.has("explored"):
		push_error("Sis keşfi yerel kayda yazılmalı.")
		checks_passed = false
	elif not (saved["explored"] is PackedByteArray and saved["explored"].size() == 49):
		push_error("49 karelik sis verisi kaydedilmeli.")
		checks_passed = false
	if checks_passed:
		print("BAŞARILI: İki karelik sis alanı, hareketle genişleme ve yerel kayıt doğrulandı.")
	game.queue_free()
	await process_frame
	Save.clear_save()
	quit(0 if checks_passed else 1)
