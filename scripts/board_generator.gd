extends RefCounted
class_name BoardGenerator

const DEFAULT_BOARD_SIZE: int = 7
const DEFAULT_MINE_COUNT: int = 7
const MAX_GENERATION_ATTEMPTS: int = 2500
const Solver = preload("res://scripts/logic_solver.gd")

# Başlangıç karesi alt sıranın ortasındadır.
static func get_start_index(board_size: int = DEFAULT_BOARD_SIZE) -> int:
	return (board_size - 1) * board_size + int(board_size / 2)

# Her denemede yeni rastgele dağılım üretir.
# Yalnızca LogicSolver tarafından tahminsiz çözülebilen haritaları kabul eder.
static func generate(board_size: int = DEFAULT_BOARD_SIZE, mine_count: int = DEFAULT_MINE_COUNT) -> Dictionary:
	var total_cells: int = board_size * board_size
	var start_index: int = get_start_index(board_size)
	if board_size < 3 or mine_count < 1 or mine_count >= total_cells:
		return {"success": false, "reason": "Geçersiz tahta veya mayın sayısı."}

	var candidates: Array[int] = []
	for cell in range(total_cells):
		if cell != start_index:
			candidates.append(cell)

	for attempt in range(1, MAX_GENERATION_ATTEMPTS + 1):
		candidates.shuffle()
		var mines: Array = []
		for cell in range(total_cells):
			mines.append(false)
		for mine_index in range(mine_count):
			mines[candidates[mine_index]] = true

		if Solver.is_solvable(mines, board_size, start_index):
			return {
				"success": true,
				"mines": mines,
				"start_index": start_index,
				"attempts": attempt,
				"board_size": board_size,
				"mine_count": mine_count
			}

	return {
		"success": false,
		"reason": "Tahminsiz çözülebilir harita bulunamadı.",
		"attempts": MAX_GENERATION_ATTEMPTS
	}
