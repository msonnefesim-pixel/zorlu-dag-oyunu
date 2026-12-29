extends SceneTree

const GAME_SCENE: PackedScene = preload("res://scenes/game.tscn")
const Save = preload("res://scripts/local_save.gd")
const Progression = preload("res://scripts/progression.gd")
const SnakeVisual = preload("res://scripts/snake_visual.gd")
const SnakeEncounter = preload("res://scripts/snake_encounter.gd")
const TrapBlast = preload("res://scripts/trap_blast.gd")
const RockfallEncounter = preload("res://scripts/rockfall_encounter.gd")
const IceCrevasseEncounter = preload("res://scripts/ice_crevasse_encounter.gd")

func _initialize() -> void:
	call_deferred("_run_gameplay_checks")

func _run_gameplay_checks() -> void:
	print("OYUN TESTI: can kurallari")
	var rules := GAME_SCENE.instantiate()
	assert(int(rules.call("_get_lives_for_level", 0)) == 3, "Kayalık Dağ 3 can vermeli.")
	assert(int(rules.call("_get_lives_for_level", 10)) == 3, "Uçurum Dağı 3 can vermeli.")
	assert(int(rules.call("_get_lives_for_level", 20)) == 2, "Karlı Dağ 2 can vermeli.")
	assert(int(rules.call("_get_lives_for_level", 30)) == 2, "Buz Dağı 2 can vermeli.")
	rules.free()
	Save.clear_save()
	# Test sahnesi açılırken rastgele harita üretimini çalıştırma.
	# Bu testin amacı oyun döngüsünü doğrulamak; harita üretimi ayrı testte 50 kez sınanıyor.
	var seed_mines := PackedByteArray()
	var seed_revealed := PackedByteArray()
	var seed_explored := PackedByteArray()
	var seed_flagged := PackedByteArray()
	for i in range(49):
		seed_mines.append(1 if i < 7 else 0)
		seed_revealed.append(1 if i == 45 else 0)
		seed_explored.append(1)
		seed_flagged.append(0)
	Save.save_game({
		"board_size": 7,
		"mine_count": 7,
		"mines": seed_mines,
		"revealed": seed_revealed,
		"explored": seed_explored,
		"flagged": seed_flagged,
		"camp_indices": [],
		"reached_camps": [],
		"player_index": 45,
		"checkpoint_index": 45,
		"summit_index": 3,
		"lives": 3,
		"attempt_points": 0,
		"banked_points": 0,
		"game_over": false,
		"current_level_id": 0,
		"completed_levels": []
	})
	print("OYUN TESTI: kayitli oyun sahnesi yukleniyor")
	var game := GAME_SCENE.instantiate()
	root.add_child(game)
	await process_frame

	# Android dikey ekranda tüm kaya tutamakları dokunulabilir boyutta ve tahta sınırları içinde kalmalı.
	var mobile_board: Control = game.get("board_grid")
	var original_board_size: Vector2 = mobile_board.size
	mobile_board.size = Vector2(400.0, 560.0)
	mobile_board.call("_layout_terrain_tiles")
	for tile_index in range(49):
		var touch_tile: Control = game.get("tile_buttons")[tile_index]
		assert(touch_tile.size.x >= 44.0 and touch_tile.size.y >= 44.0, "Telefon dokunma hedefi en az 44x44 olmalı.")
		assert(touch_tile.position.x >= -1.0 and touch_tile.position.x + touch_tile.size.x <= mobile_board.size.x + 1.0, "Kaya tutamağı telefon ekranında yatay taşmamalı.")
		assert(touch_tile.position.y >= -1.0 and touch_tile.position.y + touch_tile.size.y <= mobile_board.size.y + 1.0, "Kaya tutamağı telefon ekranında dikey taşmamalı.")
	mobile_board.size = original_board_size
	mobile_board.call("_layout_terrain_tiles")
	var start: int = int(game.get("player_index"))
	print("OYUN TESTI: yilan karsilasmasi tetikleyicisi")
	var saved_level_for_snake_test: int = int(game.get("current_level_id"))
	game.set("current_level_id", 4)
	assert(bool(game.call("_should_trigger_snake_encounter", 21)), "Beşinci seviyenin orta geçidi yılan karşılaşmasını başlatmalı.")
	game.call("_refresh_hazard_ambience")
	assert(bool(game.get("board_grid").get("snake_active")), "Yılan karşılaşması olan seviyede yamaç yılan görseli etkin olmalı.")
	game.set("current_level_id", 5)
	game.call("_refresh_hazard_ambience")
	assert(not bool(game.get("board_grid").get("snake_active")), "Yılan karşılaşması olmayan seviyede yılan görseli kapalı olmalı.")
	game.set("current_level_id", 4)
	game.set("current_level_id", 9)
	assert(bool(game.call("_should_trigger_snake_encounter", 14)), "Her dağın onuncu seviyesinde ek yılan karşılaşması alt geçitte bulunmalı.")
	game.set("snake_encounter_completed", true)
	assert(not bool(game.call("_should_trigger_snake_encounter", 21)), "Tamamlanan yılan karşılaşması aynı denemede tekrarlanmamalı.")
	game.set("current_level_id", 24)
	assert(not bool(game.call("_should_trigger_snake_encounter", 21)), "Karlı Dağ seviyelerinde yılan karşılaşması bulunmamalı; bu dağın tehlikesi buz çatlağı olmalı.")
	game.set("current_level_id", 34)
	assert(not bool(game.call("_should_trigger_snake_encounter", 21)), "Buz Dağı seviyelerinde yılan karşılaşması bulunmamalı.")
	game.set("snake_encounter_completed", false)
	print("OYUN TESTI: kaya dusmesi karsilasmasi")
	game.set("current_level_id", 1)
	assert(bool(game.call("_should_trigger_rockfall_encounter", 21)), "İkinci seviyenin orta geçidinde kaya düşmesi karşılaşması başlamalı.")
	game.set("current_level_id", 6)
	assert(bool(game.call("_should_trigger_rockfall_encounter", 14)), "Her dağın altıncı seviyesinde ek kaya düşmesi karşılaşması alt geçitte bulunmalı.")
	game.set("rockfall_encounter_completed", true)
	assert(not bool(game.call("_should_trigger_rockfall_encounter", 21)), "Tamamlanan kaya düşmesi aynı denemede tekrarlanmamalı.")
	game.set("rockfall_encounter_completed", false)
	print("OYUN TESTI: buz catlagi karsilasmasi")
	game.set("current_level_id", 22)
	assert(bool(game.call("_should_trigger_ice_crevasse_encounter", 21)), "Karlı Dağ 3. seviyenin orta geçidinde buz çatlağı başlamalı.")
	game.set("current_level_id", 27)
	assert(bool(game.call("_should_trigger_ice_crevasse_encounter", 14)), "Karlı Dağ 8. seviyede ek buz çatlağı alt geçitte bulunmalı.")
	game.set("ice_crevasse_encounter_completed", true)
	assert(not bool(game.call("_should_trigger_ice_crevasse_encounter", 21)), "Tamamlanan buz çatlağı aynı denemede tekrarlanmamalı.")
	game.set("ice_crevasse_encounter_completed", false)
	game.set("current_level_id", 32)
	assert(bool(game.call("_should_trigger_ice_crevasse_encounter", 28)), "Buz Dağı 3. seviyede buz çatlağı üst geçitte bulunmalı.")
	var ice_event := IceCrevasseEncounter.new()
	ice_event.call("set_scenario", 987)
	root.add_child(ice_event)
	await process_frame
	assert(bool(ice_event.is_inside_tree()), "Buz köprüsü bulmacası açılmalı.")
	assert(ice_event.find_children("*", "Button", true, false).size() == 3, "Buz çatlağı üç ayrı köprü seçeneği sunmalı.")
	ice_event.queue_free()
	await process_frame
	game.set("current_level_id", saved_level_for_snake_test)
	var rockfall := RockfallEncounter.new()
	rockfall.call("set_scenario", 1234)
	root.add_child(rockfall)
	await process_frame
	game.set("rockfall_encounter", rockfall)
	game.call("_on_tile_pressed", 38)
	assert(int(game.get("player_index")) == start and not bool(game.get("revealed")[38]), "Kaya düşmesi kararı açıkken oyuncu tahtada başka hamle yapamamalı.")
	game.set("rockfall_encounter", null)
	assert(bool(rockfall.is_inside_tree()), "Kaya düşmesi karşılaşması sahneye eklenebilmeli.")
	var animated_visual_found: bool = false
	for child in rockfall.find_children("*", "Control", true, false):
		if child.get_script() == load("res://scripts/rockfall_visual.gd"):
			animated_visual_found = true
	assert(animated_visual_found, "Kaya düşmesi panelinde animasyonlu kaya görseli bulunmalı.")
	rockfall.queue_free()
	await process_frame
	assert(game.get("climber_actor") != null, "Oyun sahnesinde bağımsız dağcı karakteri bulunmalı.")
	assert(bool(game.get("climber_actor").visible), "Dağcı başlangıç taşında görünmeli.")
	var cliff_scene: Control = game.get("board_grid")
	cliff_scene.call("set_snake_active", true)
	assert(bool(cliff_scene.get("snake_active")), "Yılan bölümlerinde dağ yamacında hareketli yılan görünümü etkinleşmeli.")
	cliff_scene.call("set_snake_active", false)
	cliff_scene.call("set_rockfall_active", true)
	assert(bool(cliff_scene.get("rockfall_active")), "Kaya düşmesi bölümlerinde hareketli kaya tehlikeleri etkinleşmeli.")
	cliff_scene.call("set_rockfall_active", false)
	cliff_scene.call("set_snow_active", true)
	assert(bool(cliff_scene.get("snow_active")), "Karlı ve buzlu dağlarda kar yağışı etkinleşmeli.")
	cliff_scene.call("set_snow_active", false)
	var camera_test_row: int = int(start / 7)
	var hold_before_camera: float = float(game.get("tile_buttons")[start].position.y)
	cliff_scene.call("set_camera_row", camera_test_row - 1)
	var hold_after_camera: float = float(game.get("tile_buttons")[start].position.y)
	assert(hold_after_camera > hold_before_camera, "Dağcı yükseldikçe kamera dünyayı aşağı kaydırmalı.")
	cliff_scene.call("set_camera_row", camera_test_row)
	assert(game.get("climber_actor").size.x >= 58.0 and game.get("climber_actor").size.y >= 72.0, "Dağcı telefon ekranında daha büyük ve okunaklı görünmeli.")
	var hit_actor: Control = game.get("climber_actor")
	hit_actor.call("play_hit_reaction")
	assert(float(hit_actor.get("hit_recoil")) > 0.0, "Tehlike çarpışmasında dağcı geri tepki animasyonu başlatmalı.")
	await process_frame
	assert(float(hit_actor.get("hit_recoil")) < 1.0, "Geri tepki animasyonu zamanla sönümlenmeli.")
	var climber: Control = game.get("climber_actor")
	climber.call("set_climbing", true)
	var climb_animation_before: float = float(climber.get("animation_time"))
	await process_frame
	assert(float(climber.get("animation_time")) > climb_animation_before, "Dağcı tırmanırken kol ve bacak animasyonu ilerlemeli.")
	climber.call("set_climbing", false)
	var snake_visual := SnakeVisual.new()
	snake_visual.size = Vector2(230.0, 100.0)
	root.add_child(snake_visual)
	await process_frame
	assert(bool(snake_visual.is_inside_tree()), "Yılan karşılaşması için animasyonlu görsel sahneye eklenebilmeli.")
	snake_visual.queue_free()
	print("OYUN TESTI: mantikla cozulur yilan bulmacasi")
	var snake_choice := SnakeEncounter.new()
	snake_choice.call("set_scenario", 20261221)
	root.add_child(snake_choice)
	await process_frame
	assert(snake_choice.get("safe_lane") >= 0 and snake_choice.get("safe_lane") <= 2, "Bulmacanın güvenli geçidi üç seçenekten biri olmalı.")
	var snake_visual_found: bool = false
	for child in snake_choice.find_children("*", "Control", true, false):
		if child.get_script() == load("res://scripts/snake_visual.gd"):
			snake_visual_found = true
			assert(not child.get_property_list().any(func(property: Dictionary) -> bool: return str(property.name) == "danger_lane"), "Yılan görseli çözümü veya tehlikeli şeridi bilmemeli.")
	assert(snake_visual_found, "Yılan karşılaşmasında bağımsız animasyonlu görsel bulunmalı.")
	var correct_lane: int = int(snake_choice.get("safe_lane"))
	for candidate_lane in range(3):
		var truths: Array = snake_choice.call("_claim_truths_for_lane", candidate_lane)
		var true_count: int = 0
		for truth in truths:
			if bool(truth):
				true_count += 1
		assert((true_count == 1) == (candidate_lane == correct_lane), "Yalnızca mantıksal güvenli geçit, tam bir doğru yazı koşulunu sağlamalı.")
	var claims_label_found: bool = false
	for child in snake_choice.find_children("*", "Label", true, false):
		if str(child.text).contains("I.") and str(child.text).contains("III."):
			claims_label_found = true
	assert(claims_label_found, "Üç kaya yazısı oyuncuya gösterilmeli.")
	var snake_results: Array[bool] = []
	snake_choice.resolved.connect(func(success: bool, _message: String) -> void: snake_results.append(success))
	snake_choice.call("_choose", correct_lane)
	assert(snake_results.size() == 1 and snake_results[0], "Mantıkla bulunan güvenli geçit can kaybettirmeden geçilmeli.")
	var alternate_snake := SnakeEncounter.new()
	alternate_snake.call("set_scenario", 20261222)
	root.add_child(alternate_snake)
	await process_frame
	var alternate_lane: int = int(alternate_snake.get("safe_lane"))
	assert(alternate_lane >= 0 and alternate_lane <= 2, "Farklı tohumda da güvenli geçit geçerli olmalı.")
	var alternate_truths: Array = alternate_snake.call("_claim_truths_for_lane", alternate_lane)
	var alternate_true_count: int = 0
	for truth in alternate_truths:
		if bool(truth):
			alternate_true_count += 1
	assert(alternate_true_count == 1, "Farklı senaryoda da kaya yazıları mantıksal olarak tutarlı olmalı.")
	var failed_results: Array[bool] = []
	alternate_snake.resolved.connect(func(success: bool, _message: String) -> void: failed_results.append(success))
	alternate_snake.call("_choose", (alternate_lane + 1) % 3)
	assert(failed_results.size() == 1 and not failed_results[0], "Yanlış geçit seçimi can kaybı sonucunu korumalı.")

	print("OYUN TESTI: yilan ve kaya dusmesi basari entegrasyonu")
	game.set("current_level_id", 4)
	game.set("player_index", start)
	game.set("lives", 3)
	game.set("attempt_points", 20)
	game.set("snake_encounter_completed", false)
	game.call("_on_snake_encounter_resolved", true, "Yılan geçidini aştın.", 21)
	assert(int(game.get("player_index")) == 21 and bool(game.get("revealed")[21]), "Yılanı doğru geçince hedef kaya açılmalı ve dağcı ilerlemeli.")
	assert(int(game.get("attempt_points")) == 30, "Yılanı doğru geçmek 10 deneme puanı kazandırmalı.")
	assert(bool(game.get("snake_encounter_completed")), "Başarılı yılan karşılaşması aynı denemede tamamlandı sayılmalı.")

	game.set("current_level_id", 1)
	game.set("player_index", start)
	game.set("lives", 3)
	game.set("attempt_points", 30)
	game.set("rockfall_encounter_completed", false)
	game.call("_on_rockfall_encounter_resolved", true, "Kaya sığınağını buldun.", 38)
	assert(int(game.get("player_index")) == 38 and bool(game.get("revealed")[38]), "Kaya düşmesinden doğru sığınakla çıkınca hedef kaya açılmalı ve dağcı ilerlemeli.")
	assert(int(game.get("attempt_points")) == 40, "Kaya düşmesinden sağ çıkmak 10 deneme puanı kazandırmalı.")
	assert(bool(game.get("rockfall_encounter_completed")), "Başarılı kaya düşmesi aynı denemede tamamlandı sayılmalı.")

	print("OYUN TESTI: yilan ve kaya dusmesi yenilgi entegrasyonu")
	game.set("current_level_id", 4)
	game.set("player_index", start)
	game.set("checkpoint_index", start)
	game.set("lives", 1)
	game.set("attempt_points", 80)
	game.set("snake_encounter_completed", false)
	game.call("_on_snake_encounter_resolved", false, "Yılan geçidi kapattı.", 21)
	assert(int(game.get("player_index")) == start, "Yılan karşılaşmasında son can kaybı oyuncuyu kontrol noktasına döndürmeli.")
	assert(int(game.get("lives")) == 3, "Yılan karşılaşmasından sonra seviye canı yenilenmeli.")
	assert(int(game.get("attempt_points")) == 40, "Yılan yenilgisinde deneme puanının yarısı kalmalı.")
	assert(bool(game.get("snake_encounter_completed")), "Yılan karşılaşması çözüldükten sonra aynı denemede tekrarlanmamalı.")

	game.set("current_level_id", 1)
	game.set("player_index", start)
	game.set("checkpoint_index", start)
	game.set("lives", 1)
	game.set("attempt_points", 60)
	game.set("rockfall_encounter_completed", false)
	game.call("_on_rockfall_encounter_resolved", false, "Kaya geçidi kapattı.", 38)
	assert(int(game.get("player_index")) == start, "Kaya düşmesi karşılaşmasında son can kaybı kontrol noktasına döndürmeli.")
	assert(int(game.get("lives")) == 3, "Kaya düşmesi yenilgisinden sonra seviye canı yenilenmeli.")
	assert(int(game.get("attempt_points")) == 30, "Kaya düşmesi yenilgisinde deneme puanının yarısı kalmalı.")
	assert(bool(game.get("rockfall_encounter_completed")), "Kaya düşmesi karşılaşması çözüldükten sonra aynı denemede tekrarlanmamalı.")
	# Sonraki bayrak ve güvenli adım testleri temiz bir deneme puanıyla başlamalı.
	game.set("attempt_points", 0)
	game.set("lives", 3)
	var blast_effect := TrapBlast.new()
	blast_effect.size = Vector2(90.0, 90.0)
	root.add_child(blast_effect)
	await process_frame
	assert(blast_effect.is_inside_tree(), "Patlayıcı tuzak için kısa süreli patlama efekti oluşturulmalı.")
	assert(float(blast_effect.get("elapsed")) > 0.0, "Patlama parçacıkları animasyonla ilerlemeli.")
	blast_effect.queue_free()
	await process_frame
	var same_column_above: int = start - 7
	var start_tile: Control = game.get("tile_buttons")[start]
	var above_tile: Control = game.get("tile_buttons")[same_column_above]
	assert(absf(start_tile.position.x - above_tile.position.x) > 5.0, "Kaya rafları düz sütunlar gibi değil, dağ yamacında kademeli görünmeli.")
	game.call("_refresh_board")
	var player_clue_text: String = str(game.get("tile_buttons")[start].text)
	var player_clue_count: String = str(game.call("_count_neighbour_mines", start))
	assert(player_clue_text.ends_with(player_clue_count), "Oyuncunun bulunduğu karede de standart komşu mayın sayısı görünmeli.")
	assert(player_clue_text.count(player_clue_count) == 1, "Oyuncu karesinde mayın sayısı yalnızca bir kez görünmeli.")
	var upward := _upward_neighbors(start)
	assert(upward.size() == 3, "Başlangıçtan üç yukarı tırmanış seçeneği olmalı.")
	assert(bool(game.call("_is_adjacent", start, upward[0])), "Bir üst sıradaki çapraz kareye izin verilmeli.")
	assert(not bool(game.call("_is_adjacent", start, start - 1)), "Aynı sırada yana ilerlemeye izin verilmemeli.")
	assert(not bool(game.call("_is_adjacent", start, start + 7)), "Aşağı inmeye izin verilmemeli.")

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

	# Y 75: testler doğrudan mantık fonksiyonlarını çağırır; gerçek zamanlı animasyon beklenmez.
	# Test kilitlenmesini önlemek için önceki görsel tween test düzeneğinde sonlandırılır.
	if game.get("climber_tween") != null and game.get("climber_tween").is_running():
		game.get("climber_tween").kill()
	game.set("climber_tween", null)
	print("OYUN TESTI: bayrak modu")
	# Bayrak modu: aç/kapat, bayrak koy/kaldır ve canı koru.
	var lives_before_flagging: int = int(game.get("lives"))
	game.call("_toggle_flag_mode")
	assert(bool(game.get("flag_mode")), "Bayrak düğmesi modu açmalı.")
	assert(str(game.get("mode_button").text) == "İşaretleme: Açık", "Açık mod düğmede görünmeli.")
	game.call("_on_tile_pressed", upward[0])
	assert(bool(flagged[upward[0]]), "Bayrak modunda seçilen kare işaretlenmeli.")
	var flag_feedback_found: bool = false
	for child in game.get("board_grid").get_children():
		if child is Label and child.text == "+1 İŞARET":
			flag_feedback_found = true
	assert(flag_feedback_found, "Bayrak koyunca kısa bildirim gösterilmeli.")
	assert(int(game.get("lives")) == lives_before_flagging, "Bayrak koymak can kaybettirmemeli.")
	game.call("_toggle_flag_mode")
	game.call("_on_tile_pressed", upward[0])
	assert(str(game.get("status_label").text).contains("işareti kaldır"), "Bayraklı kareye tırmanmadan önce bayrak kaldırılmalı.")
	var blocked_flag_feedback_found: bool = false
	for child in game.get("board_grid").get_children():
		if child is Label and child.text == "İŞARETİ KALDIR":
			blocked_flag_feedback_found = true
	assert(blocked_flag_feedback_found, "Bayraklı kareye tıklanınca belirgin uyarı gösterilmeli.")
	game.call("_toggle_flag_mode")
	game.call("_on_tile_pressed", upward[0])
	assert(not bool(flagged[upward[0]]), "Aynı kareye tekrar basmak bayrağı kaldırmalı.")
	var unflag_feedback_found: bool = false
	for child in game.get("board_grid").get_children():
		if child is Label and child.text == "İŞARET KALDIRILDI":
			unflag_feedback_found = true
	assert(unflag_feedback_found, "Bayrak kaldırınca kısa bildirim gösterilmeli.")
	game.call("_toggle_flag_mode")
	assert(not bool(game.get("flag_mode")), "Bayrak düğmesi modu kapatmalı.")
	assert(str(game.get("mode_button").text) == "İşaretleme: Kapalı", "Kapalı mod düğmede görünmeli.")

	# Güvenli nokta engelleri yalnızca bayrak modunda uygulanır.
	game.call("_toggle_flag_mode")
	# Kamp ve zirve bilinen güvenli noktalardır; bayrak hakkı harcatmamalı.
	var known_camp: int = upward[1]
	camp_indices.append(known_camp)
	game.call("_on_tile_pressed", known_camp)
	assert(not bool(flagged[known_camp]), "Kamp karesine bayrak koyulmamalı.")
	assert(str(game.get("status_label").text).contains("güvenli noktalar"), "Kamp için açıklayıcı uyarı gösterilmeli.")
	camp_indices.clear()
	var saved_summit: int = int(game.get("summit_index"))
	game.set("summit_index", upward[2])
	game.call("_on_tile_pressed", upward[2])
	assert(not bool(flagged[upward[2]]), "Zirve karesine bayrak koyulmamalı.")
	game.set("summit_index", saved_summit)
	game.call("_toggle_flag_mode")

	print("OYUN TESTI: bayrak limiti")
	# Bayrak sayısı mayın sayısını aşmamalı; sayaç koyma/kaldırmada güncellenmeli.
	game.call("_toggle_flag_mode")
	var first_flag_index: int = -1
	var overflow_flag_index: int = -1
	var placed_flags: int = 0
	for i in range(49):
		if i == start or i == int(game.get("summit_index")):
			continue
		if placed_flags < 7:
			game.call("_on_tile_pressed", i)
			assert(bool(flagged[i]), "İlk yedi bayrak yerleştirilebilmeli.")
			if first_flag_index < 0:
				first_flag_index = i
			placed_flags += 1
		else:
			overflow_flag_index = i
			break
	assert(placed_flags == 7 and overflow_flag_index >= 0, "Test yedi bayrak ve bir taşma karesi hazırlamalı.")
	game.call("_on_tile_pressed", overflow_flag_index)
	assert(not bool(flagged[overflow_flag_index]), "Sekizinci bayrak engellenmeli.")
	assert(str(game.get("flags_label").text) == "İşaret: 7/7", "Bayrak sayacı yedi sınırını göstermeli.")
	game.call("_on_tile_pressed", first_flag_index)
	assert(not bool(flagged[first_flag_index]), "Bir bayrak kaldırılabilmeli.")
	assert(str(game.get("flags_label").text) == "İşaret: 6/7", "Bayrak kaldırılınca sayaç azalmalı.")
	game.call("_toggle_flag_mode")
	flagged.fill(false)
	game.call("_refresh_header")
	game.call("_refresh_board")

	print("OYUN TESTI: rota dışı kare uyarısı")
	var distant_explored: int = -1
	for candidate in range(49):
		if explored[candidate] and candidate != start and not game.call("_is_adjacent", start, candidate):
			distant_explored = candidate
			break
	assert(distant_explored >= 0, "Test için görünen ama komşu olmayan kare bulunmalı.")
	game.call("_on_tile_pressed", distant_explored)
	var route_feedback_found: bool = false
	for child in game.get("board_grid").get_children():
		if child is Label and child.text == "ÜST KAYA ÇIKINTISINA TIRMAN":
			route_feedback_found = true
	assert(route_feedback_found, "Rota dışı hamlede görsel yönlendirme gösterilmeli.")

	print("OYUN TESTI: erisilebilir kaya hedefleri")
	game.call("_refresh_board")
	var next_hold: Button = game.get("tile_buttons")[upward[0]]
	assert(bool(next_hold.get("climb_target")), "Erişilebilir bilinmeyen kaya sonraki hamle hedefi olarak gösterilmeli.")
	assert(not bool(next_hold.get("climb_target_safe")), "Bilinmeyen hedef güvenli kaya gibi gösterilmemeli.")
	game.call("_toggle_flag_mode")
	assert(not bool(next_hold.get("climb_target")), "Bayrak modunda tırmanış hedefi vurgusu kapatılmalı.")
	game.call("_toggle_flag_mode")

	print("OYUN TESTI: guvenli adim bildirimi")
	var safe_step: int = upward[0]
	game.call("_on_tile_pressed", safe_step)
	assert(int(game.get("attempt_points")) == 10, "Güvenli adım 10 deneme puanı vermeli.")
	var step_feedback_found: bool = false
	for child in game.get("board_grid").get_children():
		if child is Label and child.text == "+10 PUAN":
			step_feedback_found = true
	assert(step_feedback_found, "Güvenli adım puanı gösterilmeli; ek ipucu metni verilmemeli.")
	assert(bool(game.get("climber_actor").visible), "Dağcı güvenli hamleden sonra da görünür kalmalı.")
	assert(game.get("climber_tween") != null, "Güvenli hamle dağcı hareket animasyonunu başlatmalı.")
	assert(bool(game.get("tile_buttons")[start].get("climbed_path")), "Oyuncunun geride bıraktığı güvenli taş tırmanış izi olarak işaretlenmeli.")
	assert(not bool(game.get("tile_buttons")[safe_step].get("climbed_path")), "Oyuncunun bulunduğu taş henüz geride kalmış rota sayılmamalı.")
	# Sonraki testler doğrudan mantık fonksiyonlarını çağırır; animasyon kilidini temizle.
	if game.get("climber_tween") != null and game.get("climber_tween").is_running():
		game.get("climber_tween").kill()
	game.set("climber_tween", null)
	# Bu görsel test oyuncuyu ilerletti; sonraki mayın senaryosu başlangıç karesinden başlamalı.
	game.set("player_index", start)
	revealed[safe_step] = false
	game.set("attempt_points", 0)
	game.call("_mark_explored_around_player")
	game.call("_refresh_board")

	print("OYUN TESTI: yeniden baslatma onayi")
	# İlerleme varken yeni deneme isteği onay istemeli ve puanları korumalı.
	game.set("attempt_points", 30)
	game.call("_request_new_attempt")
	assert(bool(game.get("restart_confirmation").visible), "İlerleme varken yeniden başlatma onayı açılmalı.")
	assert(int(game.get("attempt_points")) == 30, "Onay verilmeden deneme puanı silinmemeli.")
	game.get("restart_confirmation").hide()

	var first_mine: int = upward[0]
	var second_mine: int = upward[1]
	var third_mine: int = upward[2]
	mines[first_mine] = true
	mines[second_mine] = true
	mines[third_mine] = true
	game.set("player_index", start)
	game.set("checkpoint_index", start)
	game.set("lives", 3)
	game.set("attempt_points", 80)
	game.set("banked_points", 0)
	game.set("game_over", false)

	print("OYUN TESTI: mayin ve can dongusu")
	game.call("_on_tile_pressed", first_mine)
	assert(int(game.get("lives")) == 2, "İlk mayında iki can kalmalı.")
	assert(str(game.get("lives_label").text) == "Can: 2/3", "Bir can kaybında kalan can sayısı doğru gösterilmeli.")
	var life_feedback_found: bool = false
	for child in game.get("board_grid").get_children():
		if child is Label and child.text == "-1 CAN":
			life_feedback_found = true
	assert(life_feedback_found, "Mayına basınca can kaybı kısa süreli gösterilmeli.")
	assert(int(game.get("player_index")) == start, "İlk mayında oyuncu yerinde kalmalı.")
	assert(bool(revealed[first_mine]), "Patlayan mayın tekrar basılmaması için açılmalı.")
	game.call("_on_tile_pressed", first_mine)
	assert(int(game.get("lives")) == 2, "Aynı patlamış mayına tekrar basmak can götürmemeli.")
	game.call("_on_tile_pressed", second_mine)
	assert(int(game.get("lives")) == 1, "Farklı mayında bir can daha kalmalı.")
	game.call("_on_tile_pressed", third_mine)
	assert(int(game.get("lives")) == 3, "Üç ayrı mayın sonrası seviye can sayısı yenilenmeli.")
	assert(int(game.get("player_index")) == start, "Oyuncu son kontrol noktasına dönmeli.")
	assert(int(game.get("attempt_points")) == 40, "Deneme puanının yalnızca yarısı kalmalı.")
	var checkpoint_return_found: bool = false
	for child in game.get("board_grid").get_children():
		if child is Label and child.text == "KONTROL NOKTASI":
			checkpoint_return_found = true
	assert(checkpoint_return_found, "Canlar bitince kontrol noktasına dönüş bildirimi gösterilmeli.")

	print("OYUN TESTI: kamp kontrol noktasi")
	game.set("lives", 1)
	mines[second_mine] = false
	revealed[second_mine] = false
	var camp: int = second_mine
	camp_indices.append(camp)
	game.call("_on_tile_pressed", camp)
	assert(int(game.get("checkpoint_index")) == camp, "Kampa ulaşınca kontrol noktası güncellenmeli.")
	if game.get("climber_tween") != null and game.get("climber_tween").is_running():
		game.get("climber_tween").kill()
	game.set("climber_tween", null)
	assert(int(game.get("lives")) == 3, "İlk kez ulaşılan kamp eksik canları tamamen yenilemeli.")
	assert(str(game.get("status_label").text).contains("2 can yenilendi"), "Kamp can yenilemesini oyuncuya bildirmeli.")
	assert(reached_camps.has(camp), "Ulaşılan kamp kaydedilmeli.")
	assert(int(game.get("banked_points")) == 150, "İlk kamp kalan deneme puanını ve tek seferlik 100 puan bonusunu bankaya aktarmalı.")
	assert(int(game.get("attempt_points")) == 0, "Kamp sonrası deneme puanı sıfırlanmalı.")
	var camp_celebration_found: bool = false
	var camp_board: Control = game.get("board_grid")
	for child in camp_board.get_children():
		if child is Label and child.text == "KAMP GÜVENDE!":
			camp_celebration_found = true
	assert(camp_celebration_found, "İlk kez kampa ulaşınca güvenli kamp kutlaması gösterilmeli.")
	var celebration_count_before_return: int = 0
	for child in camp_board.get_children():
		if child is Label and child.text == "KAMP GÜVENDE! +100":
			celebration_count_before_return += 1
	game.call("_reach_camp", camp)
	var celebration_count_after_return: int = 0
	for child in camp_board.get_children():
		if child is Label and child.text == "KAMP GÜVENDE! +100":
			celebration_count_after_return += 1
	assert(int(game.get("banked_points")) == 150, "Aynı kampa dönmek ikinci kez puan vermemeli.")
	assert(celebration_count_after_return == celebration_count_before_return, "Kampa dönüşte ödül kutlaması tekrarlanmamalı.")
	assert(str(game.get("status_label").text).contains("döndün"), "Kampa dönüş mesajı gösterilmeli.")
	var return_feedback_found: bool = false
	for child in camp_board.get_children():
		if child is Label and child.text == "KONTROL NOKTASI":
			return_feedback_found = true
	assert(return_feedback_found, "Kampa geri dönünce kontrol noktası görsel bildirimi gösterilmeli.")

	print("OYUN TESTI: zirve ve seviye tamamlama")
	# Karşılaşma entegrasyon testleri seviye kimliğini değiştirdi; ana senaryoyu ilk seviyeye döndür.
	game.set("current_level_id", 0)
	game.set("snake_encounter_completed", false)
	game.set("rockfall_encounter_completed", false)
	var summit: int = camp - 7
	assert(summit >= 0 and not bool(mines[summit]), "Kampın bir üst sırasında güvenli zirve test karesi bulunmalı.")
	game.set("summit_index", summit)
	game.set("attempt_points", 25)
	var second_required_camp: int = camp + 1 if camp < 48 else camp - 1
	camp_indices.append(second_required_camp)
	game.call("_on_tile_pressed", summit)
	assert(not bool(game.get("game_over")), "İkinci kampa ulaşılmadan zirve tamamlanmamalı.")
	assert(int(game.get("player_index")) == camp, "İkinci kamp eksikken dağcı zirveye ilerlememeli.")
	assert(str(game.get("status_label").text).contains("iki ara kamp"), "Kapalı zirve iki kamp gereksinimini açıklamalı.")
	reached_camps.append(second_required_camp)
	game.call("_on_tile_pressed", summit)
	assert(bool(game.get("game_over")), "İki kamp da tamamlanınca zirve seviyesi tamamlanmalı.")
	var celebration_found: bool = false
	var board: Control = game.get("board_grid")
	for child in board.get_children():
		if child is Label and child.text == "ZİRVE SENİN!":
			celebration_found = true
	assert(celebration_found, "Zirveye varınca kutlama animasyonu oluşturulmalı.")
	assert(game.get("completed_levels").has(0), "İlk seviye tamamlandı olarak kaydedilmeli.")
	assert(str(game.get("route_label").text).contains("Dağ: 1/10"), "Zirve sonrası dağ ilerlemesi 1/10 görünmeli.")
	assert(str(game.get("route_label").text).contains("Kamp: 2/2"), "Zirve sonrası iki kampın tamamlandığı gösterilmeli.")
	assert(str(game.get("route_label").text).contains("Zirve!"), "Seviye tamamlandığında zirve durumu gösterilmeli.")
	assert(int(game.get("banked_points")) == 685, "Zirve ödülü ve güvenli adım puanı doğru eklenmeli.")
	var next_button: Button = game.get("attempt_button")
	assert(next_button.text == "SONRAKİ SEVİYE", "Zirvede sonraki seviye düğmesi görünmeli.")
	assert(Progression.get_next_unlocked_level(game.get("completed_levels")) == 1, "İlk seviye sonrası ikinci seviye sıradaki olmalı.")

	print("OYUN TESTI: kayit geri yukleme")
	# Kayıt bütünlüğü kontrolü için test tahtasını yedi mayına tamamla.
	# Oyun döngüsü sırasında geçici olarak yalnızca üç mayın kullanılmıştı.
	mines.fill(false)
	for i in range(7):
		mines[i] = true
	# Buz Dağı 1. seviyesinin kaydı ancak önceki 30 seviye tamamlanmışsa geçerli.
	var valid_completed_levels: Array[int] = []
	for level_id in range(30):
		valid_completed_levels.append(level_id)
	game.set("completed_levels", valid_completed_levels)
	game.set("current_level_id", 30)
	game.set("lives", 2)
	game.set("snake_encounter_completed", true)
	game.set("rockfall_encounter_completed", true)
	flagged[0] = true
	explored[0] = false
	game.call("_save_progress")
	print("OYUN TESTI: ikinci oyun sahnesi aciliyor")
	var restored := GAME_SCENE.instantiate()
	root.add_child(restored)
	await process_frame
	assert(int(restored.get("current_level_id")) == 30, "Kayıtlı Buz Dağı seviyesi korunmalı.")
	assert(int(restored.get("lives")) == 2, "Kayıtlı Buz Dağı iki canı korunmalı.")
	assert(str(restored.get("lives_label").text) == "Can: 2/2", "Buz Dağı iki canı Can: 2/2 olarak görünmeli.")
	assert(int(restored.get("player_index")) == summit, "Oyuncunun son konumu korunmalı.")
	assert(int(restored.get("checkpoint_index")) == camp, "Son ulaşılan kamp yeniden açılışta da kontrol noktası kalmalı.")
	assert(restored.get("camp_indices").has(camp), "Haritadaki kamp konumları kayıt sonrası korunmalı.")
	assert(int(restored.get("banked_points")) == 685, "Bankaya aktarılan puan korunmalı.")
	assert(bool(restored.get("flagged")[0]), "Konulan bayrak kayıt sonrası korunmalı.")
	assert(not bool(restored.get("explored")[0]), "Henüz keşfedilmemiş sis alanı korunmalı.")
	assert(restored.get("reached_camps").has(camp), "Ulaşılan kamp bilgisi korunmalı.")
	assert(restored.get("completed_levels").has(0), "Tamamlanan seviye listesi korunmalı.")
	assert(bool(restored.get("snake_encounter_completed")), "Yılan karşılaşmasının tamamlandı bilgisi kayıt sonrası korunmalı.")
	assert(bool(restored.get("rockfall_encounter_completed")), "Kaya düşmesi karşılaşmasının tamamlandı bilgisi kayıt sonrası korunmalı.")
	restored.queue_free()
	await process_frame

	print("BAŞARILI: Can kuralları, mayın, kamp, puanlar, zirve, seviye geçişi ve kayıtlı dağ/can geri yüklemesi doğrulandı.")
	game.queue_free()
	await process_frame
	Save.clear_save()
	quit(0)

func _upward_neighbors(index: int) -> Array[int]:
	var result: Array[int] = []
	var row: int = int(index / 7)
	var col: int = index % 7
	if row <= 0:
		return result
	for dx in range(-1, 2):
		var nc: int = col + dx
		if nc >= 0 and nc < 7:
			result.append((row - 1) * 7 + nc)
	return result


func test_build_version_badge_uses_embedded_version() -> void:
	var source := FileAccess.get_file_as_string("res://scripts/version_badge.gd")
	assert(source.contains('const BUILD_VERSION := "Y 75"'), "Sürüm rozeti güncel sürümü derleme içine sabitlemeli.")
	var version_file := FileAccess.get_file_as_string("res://build_version.txt").strip_edges()
	assert(version_file == "Y 75", "Sürüm dosyası ile derleme içi sürüm aynı olmalı.")
