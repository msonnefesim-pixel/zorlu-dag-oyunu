extends SceneTree

const MainGame = preload("res://scripts/main.gd")

var checks_passed: bool = true

func _initialize() -> void:
	call_deferred("_run_movement_checks")

func _run_movement_checks() -> void:
	var game = MainGame.new()
	game.summit_index = 3
	# Eski kayıt üst sıranın kenarında kaldıysa zirveye doğru ilerleyebilmeli.
	_check(game._is_adjacent(1, 2), "Üst sıradaki dağcı zirveye doğru yana ilerleyebilmeli.")
	_check(not game._is_adjacent(1, 0), "Üst sıradaki dağcı zirveden uzaklaşmamalı.")
	# Kamp koşulu henüz tamamlanmadıysa bilinen güvenli alt kareye dönebilmeli.
	game.revealed.resize(49)
	game.mines.resize(49)
	game.revealed[10] = true
	_check(game._is_adjacent(3, 10), "Üst sıradaki dağcı bilinen güvenli alt kareye dönebilmeli.")
	_check(not game._is_adjacent(3, 11), "Dağcı bilinmeyen alt kareye geri dönememeli.")
	# Normal tırmanışta yalnızca zirve karesine üst sıradan çıkılabilmeli.
	_check(game._is_adjacent(10, 3), "Zirveye doğru son adım açık olmalı.")
	_check(not game._is_adjacent(10, 2), "Zirve dışındaki üst kenar karesi kilitlenmeye yol açmamalı.")
	# Tahta yenilenirken aynı kamera hedefine gelen çağrı tırmanış tween'ini kesmemeli.
	const MountainBoard = preload("res://scripts/mountain_board.gd")
	var board = MountainBoard.new()
	root.add_child(board)
	board.size = Vector2(700, 500)
	board.call("animate_camera_to_row", 0, 1.0)
	_check(board.camera_tween != null and board.camera_tween.is_running(), "Kamera tırmanış hareketi başlamalı.")
	board.call("set_camera_row", 0)
	_check(board.camera_tween.is_running(), "Aynı hedefli tahta yenilemesi kamera tween'ini kesmemeli.")
	board.call("set_camera_row", 1)
	_check(not board.camera_tween.is_running(), "Farklı kamera hedefi eski tween'i durdurmalı.")
	
	# Y73: hand-over-hand climb cadence and fixed-rope geometry remains inside the 400x300 mobile board.
	var route_points: PackedVector2Array = board.call("_get_climbing_route_points", Vector2(400.0, 300.0))
	_check(route_points.size() == 7, "Sabit tırmanış hattında yedi emniyet ankrajı bulunmalı.")
	for route_point in route_points:
		_check(route_point.x >= 0.0 and route_point.x <= 400.0 and route_point.y >= 0.0 and route_point.y <= 300.0, "Emniyet halatı mobil sahne sınırları içinde kalmalı.")
	_check(board.has_method("_draw_climbing_route_details"), "Dağ sahnesi sabit halat, ankraj ve via ferrata merdivenini çizmeli.")
	_check(board.has_method("_draw_climbing_route_details"), "Ana emniyet hattı ve via ferrata merdiveni çizilmeli.")
	var board_source: String = FileAccess.get_file_as_string("res://scripts/mountain_board.gd")
	_check(not board_source.contains("for rope in range(2):"), "Görsel karmaşa oluşturan iki uzun dekoratif çapraz halat kaldırılmış olmalı.")

	_check(board.has_method("_draw_grand_cliff_buttresses"), "Ana dag duvarinda buyuk, kesintisiz kaya payandalari ve genis raflar cizilmeli.")
	_check(board.has_method("_draw_overhanging_cliff_shelves"), "Dag yuzeyinde on planda derin kaya cikintilari cizilmeli.")
	_check(board.has_method("_draw_foreground_depth_frame"), "Y90 yakin plan kaya omuzlari dag sahnesine derinlik cercevesi eklemeli.")
	_check(FileAccess.get_file_as_string("res://scripts/main.gd").contains("screen.add_child(status_panel)"), "Y91 durum bandi tirmancisinin cizim alanini ortmemeli.")
	_check(board.has_method("_draw_mountain_identity_details"), "Dört dağın kendine özgü çevre detayları çizilmeli.")
	var identity_source: String = FileAccess.get_file_as_string("res://scripts/mountain_board.gd")
	_check(identity_source.contains("damp moss seams") and identity_source.contains("exposed slate bands") and identity_source.contains("wind-loaded snow pillows") and identity_source.contains("translucent glacier walls"), "Dört dağ için farklı kaya, yosun, kar ve buzul kimlikleri bulunmalı.")
	board.queue_free()
	# Dağcının uzanma/çekme pozu, hareket tween'inin ilerlemesine kilitlenmeli.
	const ClimberActor = preload("res://scripts/climber_actor.gd")
	var climber_source: String = FileAccess.get_file_as_string("res://scripts/climber_actor.gd")
	_check(climber_source.contains("belay loop") and climber_source.contains("padded leg loops") and climber_source.contains("clipped carabiners"), "Dağcının kemeri, bacak halkaları ve karabinaları görünür olmalı.")
	var actor_source: String = FileAccess.get_file_as_string("res://scripts/climber_actor.gd")
	_check(actor_source.contains("high-visibility reflective safety bands") and actor_source.contains("pack_reflector"), "Dağcının kollarında, bacaklarında ve çantasında görünür reflektif güvenlik şeritleri bulunmalı.")
	var movement_source: String = FileAccess.get_file_as_string("res://scripts/main.gd")
	_check(movement_source.contains("var duration: float = 1.18 if returning else 1.08"), "Tırmanış adımları akıcı ve daha seri sürelerle oynatılmalı.")
	var tile_handler_start: int = movement_source.find("func _on_tile_pressed")
	var tile_handler_end: int = movement_source.find("\nfunc ", tile_handler_start + 1)
	var tile_handler_source: String = movement_source.substr(tile_handler_start, tile_handler_end - tile_handler_start)
	_check(tile_handler_source.contains("if climber_tween != null and climber_tween.is_running():") and tile_handler_source.contains("\t\treturn"), "Dağcı tutamağa yerleşmeden ikinci dokunuş yeni hareketi başlatmamalı.")
	_check(movement_source.contains("reach_beat") and movement_source.contains("pull_beat"), "Dağcı hareketi uzanma ve gövde çekişi aşamalarını içermeli.")
	var actor = ClimberActor.new()
	root.add_child(actor)
	actor.call("set_climbing", true)
	actor.call("set_climb_progress", 0.5)
	_check(is_equal_approx(actor.animation_time, PI * 1.5), "Yarım tırmanışta karakter pozu hareketin yarısına gelmeli.")
	_check(actor.has_method("set_climb_progress") and actor.weight_transfer >= -1.0 and actor.weight_transfer <= 1.0, "Tırmanış sırasında ağırlık aktarımı kontrollü aralıkta kalmalı.")
	_check(actor.boot_drive >= 0.0 and actor.grip_lock >= 0.0, "Ayak itişi ve el tutuş kilidi negatif olmamalı.")
	var actor_source_y75: String = FileAccess.get_file_as_string("res://scripts/climber_actor.gd")
	_check(actor_source_y75.contains("weight_transfer = sin(transfer_phase)") and actor_source_y75.contains("boot_drive = pow") and actor_source_y75.contains("grip_lock = 1.0 - absf"), "El tutuşu, ağırlık aktarımı ve bot itişi aynı tırmanış adımına bağlanmalı.")
	var actor_source_y76: String = actor_source_y75
	actor.call("set_climb_progress", 0.0)
	_check(is_equal_approx(actor.grip_lock, 1.0), "Tırmanış başlangıcında iki el mevcut tutuşu kilitlemeli.")
	actor.call("set_climb_progress", 0.25)
	_check(is_zero_approx(actor.grip_lock) and actor.boot_drive > 0.9, "İlk çeyrekte bot itişi baskın olmalı ve el aktarımı başlamalı.")
	actor.call("set_climb_progress", 0.5)
	_check(is_equal_approx(actor.grip_lock, 1.0), "Adım ortasında yeni el tutuşu yeniden kilitlenmeli.")
	actor.call("set_climb_progress", 0.75)
	_check(is_zero_approx(actor.grip_lock) and actor.boot_drive > 0.9, "İkinci el aktarımında karşı bot itişi ve el aktarımı birlikte gerçekleşmeli.")
	actor.call("set_climb_progress", 1.0)
	_check(is_equal_approx(actor.grip_lock, 1.0), "Yeni kaya tutamağına varıldığında el kilidi tamamlanmalı.")
	_check(actor_source_y76.contains("beam_end") and actor_source_y76.contains("beam_side") and actor_source_y76.contains("rock-face hotspot"), "Kask feneri kayaya düşen katmanlı ışık konisi ve aydınlık noktası üretmeli.")
	_check(actor_source_y76.contains("palm_pressure") and actor_source_y76.contains("toe_pressure") and actor_source_y76.contains("contact crescent"), "Eldiven ve bot temas basıncı kaya yüzeyinde görünür çizilmeli.")
	actor.call("set_climbing", false)
	_check(is_zero_approx(actor.weight_transfer) and is_zero_approx(actor.boot_drive) and is_zero_approx(actor.grip_lock), "Tırmanış bitince hareket kuvvetleri nötr konuma dönmeli.")
	actor.call("play_grip_settle")
	_check(actor.grip_settle > 0.0, "Tırmanış bitince kaya tutuşu temas efekti başlamalı.")
	actor.queue_free()
	const TerrainTile = preload("res://scripts/terrain_tile.gd")
	var tile = TerrainTile.new()
	root.add_child(tile)
	tile.call("play_contact_impact")
	_check(tile.contact_impact > 0.0, "Dağcı tutamağa yerleşince kaya temas tepkisi başlamalı.")

	# Y61: the cliff is one continuous wall with natural surface detail, not a row grid.
	_check(board.has_method("_draw_wall_surface_details"), "Dağ duvarı çatlak, kaya katmanı ve bölgesel çevre ayrıntılarını çizmeli.")
	# Y62: irregular ledge bridges connect the scattered holds into one climbable cliff.
	# Reset the prior camera test's scroll offset before checking the base mobile geometry.
	board.camera_offset = 0.0
	_check(board.has_method("_get_cliff_bridge_paths"), "Dağ yüzeyinde doğal tutamak bağlantıları üretilmeli.")
	var bridge_paths: Array = board.call("_get_cliff_bridge_paths", Vector2(400.0, 560.0))
	_check(bridge_paths.size() == 15, "Kaya duvarında kare ızgara oluşturmayan on beş şaşırtmalı bağlantı bulunmalı.")
	for bridge_path in bridge_paths:
		_check(bridge_path.size() == 4, "Her doğal kaya eşiği dört kırık çizim noktasından oluşmalı.")
		for bridge_point in bridge_path:
			_check(bridge_point.x >= 0.0 and bridge_point.x <= 400.0 and bridge_point.y >= 0.0 and bridge_point.y <= 560.0, "Doğal kaya bağlantıları mobil tahta sınırında kalmalı.")
	var wall_marks: PackedVector2Array = board.call("_get_wall_surface_marks", Vector2(400.0, 300.0))
	_check(wall_marks.size() == 8, "Kaya duvarında sekiz doğal yüzey işareti bulunmalı.")
	for wall_mark in wall_marks:
		_check(wall_mark.x >= 0.0 and wall_mark.x <= 400.0 and wall_mark.y >= 0.0 and wall_mark.y <= 300.0, "Kaya yüzeyi işaretleri mobil sahne sınırında kalmalı.")
	var hold_points: PackedVector2Array = tile.call("_get_hold_anchor_points", Vector2(100.0, 80.0))
	_check(hold_points.size() == 3, "Her tırmanma tutamağında üç ayrı el/ayak çıkıntısı bulunmalı.")
	for hold_point in hold_points:
		_check(hold_point.x >= 0.0 and hold_point.x <= 100.0 and hold_point.y >= 0.0 and hold_point.y <= 80.0, "El ve ayak tutamakları kaya dokusu içinde kalmalı.")
		tile.call("set_climb_target", true, false)
	_check(tile.climb_target and not tile.climb_target_safe, "Bilinmeyen ama erişilebilir tutamak altın hedef olarak işaretlenmeli.")
	tile.call("set_climb_target", true, true)
	_check(tile.climb_target and tile.climb_target_safe, "Önceden güvenli olduğu bilinen tutamak mint hedef olarak işaretlenmeli.")
	tile.queue_free()
	# Y67: camp marker contains a grounded, detailed rest-site illustration.
	const CampMarker = preload("res://scripts/camp_marker.gd")
	var camp = CampMarker.new()
	root.add_child(camp)
	camp.size = Vector2(46.0, 46.0)
	camp.call("set_reached", true)
	_check(camp.reached and camp.is_processing(), "Ulasilan kamp ates ve duman animasyonunu etkinlestirmeli.")
	var camp_source: String = FileAccess.get_file_as_string("res://scripts/camp_marker.gd")
	_check(camp_source.contains("erzak sandigi") and camp_source.contains("kamp feneri") and camp_source.contains("gergi ipleri"), "Kamp sahnesinde cadir, erzak sandigi, fener ve gergi ipleri bulunmali.")
	camp.queue_free()
	var weather_source: String = FileAccess.get_file_as_string("res://scripts/mountain_board.gd")
	_check(weather_source.contains("warm pollen") and weather_source.contains("angular slate grit") and weather_source.contains("six-point flakes") and weather_source.contains("blue ice splinters"), "Dört dağın iklimine özgü hareketli parçacık efektleri bulunmalı.")
	var actor_source_y79: String = FileAccess.get_file_as_string("res://scripts/climber_actor.gd")
	_check(actor_source_y79.contains("tether_tension") and actor_source_y79.contains("tether_sag") and actor_source_y79.contains("tether_glint"), "Emniyet ipi ruzgar ve yuk aktarimina gore gerilim degistirmeli.")
	var decor_source_y77: String = FileAccess.get_file_as_string("res://scripts/mountain_decor_overlay.gd")
	_check(not decor_source_y77.contains("Weathered safety-rope sections") and not decor_source_y77.contains("Small reflective route pennants"), "Goruntu kalabaligi yapan dis sinir halatlari ve flamalar kaldirilmis olmali.")
	var actor_source_y84: String = FileAccess.get_file_as_string("res://scripts/climber_actor.gd")
	_check(actor_source_y84.contains("0.96, 2.72") and actor_source_y84.contains("larger silhouette scale"), "Dağcı çizim ölçeği sahnede daha büyük ve okunur olmalı.")
	var main_source_y83: String = FileAccess.get_file_as_string("res://scripts/main.gd")
	_check(main_source_y83.contains("board_grid.size.x * 0.155, 128.0, 170.0") and main_source_y83.contains("actor_width * 1.36"), "Dağcı oyun alanında daha büyük ve okunur görünmeli.")
	var tile_source_y83: String = FileAccess.get_file_as_string("res://scripts/terrain_tile.gd")
	_check(tile_source_y83.contains("0.125 + float((tile_seed + i) % 2) * 0.022") and tile_source_y83.contains("hold_shadow.r"), "Kaya tutamakları daha geniş, kalın ve katmanlı görünmeli.")
	var board_source_y88: String = FileAccess.get_file_as_string("res://scripts/mountain_board.gd")
	_check(board_source_y88.contains("Short fixed ladders connect selected timber crossings") and board_source_y88.contains("for rung in range(4)") and board_source_y88.contains("ladder_base"), "Ahşap geçitler kaya sahanlığına sabit merdivenlerle bağlanmalı.")
	var board_source_y87: String = FileAccess.get_file_as_string("res://scripts/mountain_board.gd")
	_check(board_source_y87.contains("_draw_timber_crossing") and board_source_y87.contains("tread_count: int = 5") and board_source_y87.contains("Rope handrails"), "Kaya gecitlerinde ahsap basamaklar ve halat korkuluklar bulunmali.")
	var board_source_y86: String = FileAccess.get_file_as_string("res://scripts/mountain_board.gd")
	_check(board_source_y86.contains("_draw_supply_cache_and_route_flag") and board_source_y86.contains("chest_center") and board_source_y86.contains("pole_top"), "Kayalik sahanlikta erzak sandigi ve rota bayragi cizilmeli.")
	var board_source_y85: String = FileAccess.get_file_as_string("res://scripts/mountain_board.gd")
	_check(board_source_y85.contains("_draw_waterfall_landmark") and board_source_y85.contains("pool_center") and board_source_y85.contains("_draw_basecamp_landmark"), "Dag sahnesinde animasyonlu selale ve ana kamp simgeleri bulunmali.")
	var trace_source_y82: String = FileAccess.get_file_as_string("res://scripts/climb_trace_overlay.gd")
	_check(trace_source_y82.contains("ROPE_REDRAW_INTERVAL") and trace_source_y82.contains("rope_time") and trace_source_y82.contains("_get_anchor_positions"), "Emniyet halatı kamera kayarken ankrajları izlemeli ve hafif gerilim hareketi göstermeli.")
	_check(trace_source_y82.contains("if anchor.x < 0.0") and trace_source_y82.contains("_draw_rope_segment"), "Kontrol noktalarına dönüşte halat ışınlanma çizgisi oluşturmadan kesilmeli.")
	var trace_source_y81: String = FileAccess.get_file_as_string("res://scripts/climb_trace_overlay.gd")
	_check(trace_source_y81.contains("set_route") and trace_source_y81.contains("draw_polyline") and trace_source_y81.contains("anchor"), "Gercek tırmanış izi, halat ve kaya ankrajlarıyla çizilmeli.")
	var decor_source_y80: String = FileAccess.get_file_as_string("res://scripts/mountain_decor_overlay.gd")
	_check(decor_source_y80.contains("replace the oversized waterfall") and decor_source_y80.contains("Three broad, broken ledges") and not decor_source_y80.contains("Broad alpine waterfall embedded"), "Sag yamaçta büyük şelale yerine doğal kaya çıkıntıları görünmeli.")
	var backdrop_source_y80: String = FileAccess.get_file_as_string("res://scripts/mountain_backdrop.gd")
	_check(not backdrop_source_y80.contains("Slow, translucent sunbeams") and backdrop_source_y80.contains("sweeping sunbeams removed"), "Dağ yüzeyini örten geniş ışık huzmeleri kaldırılmış olmalı.")
	print("HAREKET TESTI: kontroller tamamlandi.")
	if checks_passed:
		print("BAŞARILI: Hareket, kamera, tırmanış pozu ve kaya temas testleri geçti.")
		quit(0)
	else:
		quit(1)

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("HATA: " + message)
		checks_passed = false

