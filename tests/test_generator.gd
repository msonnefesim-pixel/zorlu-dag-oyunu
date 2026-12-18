extends SceneTree

const Generator = preload("res://scripts/board_generator.gd")
const Solver = preload("res://scripts/logic_solver.gd")

func _initialize() -> void:
	var checked: int = 0
	for attempt in range(50):
		var result: Dictionary = Generator.generate(7, 7)
		assert(bool(result.get("success", false)), "7x7 çözülebilir harita üretilemedi.")
		var mines: Array = result["mines"]
		var start_index: int = int(result["start_index"])
		var camps: Array = result["camp_indices"]
		var route: Array = result["safe_route"]
		assert(mines.size() == 49, "Harita 49 kare olmalı.")
		assert(int(result["mine_count"]) == 7, "Haritada tam 7 mayın olmalı.")
		assert(not bool(mines[start_index]), "Başlangıç karesi güvenli olmalı.")
		assert(camps.size() == 2, "İlk bölümde tam iki kamp olmalı.")
		assert(route.size() == 7, "Ana rota yedi kare olmalı.")
		for cell in route:
			assert(not bool(mines[int(cell)]), "Ana tırmanış rotası güvenli olmalı.")
		for camp in camps:
			assert(not bool(mines[int(camp)]), "Kamp karesi güvenli olmalı.")
		assert(Solver.is_solvable(mines, 7, start_index), "Üretilen harita tahminsiz çözülebilir olmalı.")
		checked += 1
	print("BAŞARILI: %d çözülebilir 7x7 harita, 7 mayın, 2 kamp ve güvenli rota kontrol edildi." % checked)
	quit(0)
