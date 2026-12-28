extends SceneTree

const Generator = preload("res://scripts/board_generator.gd")
const Solver = preload("res://scripts/logic_solver.gd")

func _initialize() -> void:
	# Geçersiz ayarlar kontrollü biçimde reddedilmeli; test akışı çökmemeli.
	var invalid_cases: Array[Dictionary] = [
		{"board_size": 4, "mine_count": 7},
		{"board_size": 7, "mine_count": 0},
		{"board_size": 7, "mine_count": 42}
	]
	for invalid_case in invalid_cases:
		var rejected: Dictionary = Generator.generate(int(invalid_case["board_size"]), int(invalid_case["mine_count"]))
		assert(not bool(rejected.get("success", false)), "Geçersiz tahta ayarı reddedilmeli.")
		assert(not str(rejected.get("reason", "")).is_empty(), "Geçersiz ayar için açıklayıcı hata nedeni dönmeli.")
	print("BAŞARILI: Geçersiz harita ayarları güvenli biçimde reddedildi.")
	var sample_route: Array[int] = [45, 38, 31, 24, 17, 10, 3]
	assert(Generator.get_camp_indices(sample_route, 0) == [38, 17], "İlk kamp düzeni erken güvence ve daha geç ikinci kamp sunmalı.")
	assert(Generator.get_camp_indices(sample_route, 1) == [31, 10], "Sonraki kamp düzeni daha yukarıda başlamalı.")
	assert(Generator.get_camp_indices(sample_route, 2) == [38, 10], "Üçüncü kamp düzeni iki kampı daha geniş aralıkla yerleştirmeli.")
	assert(Generator.get_camp_indices(sample_route, 3) == [38, 17], "Kamp düzeni üç bölümde bir döngüyle tekrarlanmalı.")
	assert(Generator.get_camp_indices([45, 38, 31, 24, 17], 0).is_empty(), "Kısa rotada geçersiz kamp noktaları üretilmemeli.")
	var checked: int = 0
	# Birkaç bağımsız harita üreterek rastlantısal üretim kararlılığı da sınanır.
	var route_signatures: Dictionary = {}
	for attempt in range(3):
		var result: Dictionary = Generator.generate(7, 7)
		if not bool(result.get("success", false)):
			push_error("7x7 harita üretilemedi: %s (deneme: %s)" % [str(result.get("reason", "bilinmeyen neden")), str(result.get("attempts", 0))])
			quit(1)
			return
		var mines: Array = result["mines"]
		var start_index: int = int(result["start_index"])
		var camps: Array = result["camp_indices"]
		var route: Array = result["safe_route"]
		assert(mines.size() == 49, "Harita 49 kare olmalı.")
		assert(int(result["mine_count"]) == 7, "Haritada tam 7 mayın olmalı.")
		var actual_mine_count: int = 0
		for is_mine in mines:
			if bool(is_mine):
				actual_mine_count += 1
		assert(actual_mine_count == 7, "Mayın dizisinde gerçekten tam 7 mayın bulunmalı.")
		assert(int(result.get("attempts", 0)) >= 1 and int(result.get("attempts", 0)) <= 500, "Üretim deneme sayısı sınır içinde olmalı.")
		assert(not bool(mines[start_index]), "Başlangıç karesi güvenli olmalı.")
		assert(not bool(mines[int(result["summit_index"])]), "Zirve karesi güvenli olmalı.")
		assert(camps.size() == 2, "İlk bölümde tam iki kamp olmalı.")
		assert(route.size() == 7, "Ana rota yedi kare olmalı.")
		assert(int(route[0]) == start_index, "Rota başlangıç karesinden başlamalı.")
		assert(int(route[route.size() - 1]) == int(result["summit_index"]), "Rota zirvede bitmeli.")
		var unique_route_cells: Dictionary = {}
		for route_index in range(route.size()):
			var cell: int = int(route[route_index])
			assert(cell >= 0 and cell < 49, "Rota hücreleri tahta sınırları içinde olmalı.")
			assert(not unique_route_cells.has(cell), "Ana rota aynı kareyi iki kez kullanmamalı.")
			unique_route_cells[cell] = true
			assert(not bool(mines[cell]), "Ana tırmanış rotası güvenli olmalı.")
			if route_index > 0:
				var previous: int = int(route[route_index - 1])
				var row_gap: int = abs(int(previous / 7) - int(cell / 7))
				var col_gap: int = abs((previous % 7) - (cell % 7))
				assert(row_gap == 1 and col_gap <= 1, "Rota kareleri komşu olmalı.")
		assert(int(camps[0]) != int(camps[1]), "İki kamp farklı karelerde olmalı.")
		for camp in camps:
			assert(route.has(int(camp)), "Kamp ana rota üzerinde olmalı.")
			assert(not bool(mines[int(camp)]), "Kamp karesi güvenli olmalı.")
		# Rota güvenli kalmalı ancak çevresi mayınlardan arındırılmamalı.
		# Böylece standart komşu sayı ipuçları gerçek karar vermeyi gerektirir.
		var route_clue_values: Dictionary = {}
		for route_cell in route:
			var clue: int = Solver._count_mines(mines, 7, int(route_cell))
			route_clue_values[clue] = true
		assert(route_clue_values.size() > 1 or not route_clue_values.has(0), "Rota tek tip sıfır ipuçlu koridora dönüşmemeli.")
		assert(Solver.is_solvable(mines, 7, start_index, camps), "Üretilen harita standart sayı mantığıyla tahminsiz çözülebilmeli.")
		route_signatures[str(route)] = true
		checked += 1
	# Tek harita uretim kontrolunden bagimsiz olarak rota cesitliligini sinariz.
	var generated_route_shapes: Dictionary = {}
	for route_attempt in range(20):
		generated_route_shapes[str(Generator.get_route_indices(7))] = true
	assert(generated_route_shapes.size() > 1, "Farkli rota cagrilarinda rota sekli degismeli.")
	assert(route_signatures.size() >= 1, "En az bir geçerli rota şekli kaydedilmeli.")
	print("BASARILI: %d harita, 7 mayin, 2 kamp, sifir ipucli guvenli rota ve degisken rota sekilleri kontrol edildi. Rota cesidi: %d" % [checked, generated_route_shapes.size()])
	quit(0)
