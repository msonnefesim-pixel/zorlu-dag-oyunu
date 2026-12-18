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
		assert(mines.size() == 49, "Harita 49 kare olmalı.")
		assert(int(result["mine_count"]) == 7, "Haritada tam 7 mayın olmalı.")
		assert(not bool(mines[start_index]), "Başlangıç karesi güvenli olmalı.")
		assert(Solver.is_solvable(mines, 7, start_index), "Üretilen harita tahminsiz çözülebilir olmalı.")
		checked += 1
	print("BAŞARILI: %d çözülebilir 7x7 harita kontrol edildi." % checked)
	quit(0)
