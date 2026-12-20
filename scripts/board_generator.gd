extends RefCounted
class_name BoardGenerator

const DEFAULT_BOARD_SIZE: int = 7
const DEFAULT_MINE_COUNT: int = 7
const MAX_GENERATION_ATTEMPTS: int = 240
const Solver = preload("res://scripts/logic_solver.gd")

static func get_start_index(board_size: int = DEFAULT_BOARD_SIZE) -> int:
	return (board_size - 1) * board_size + int(board_size / 2)

# Her haritada aynı başlangıç ve zirve korunur; aradaki güvenli rota değişir.
# Her adım bir üst sıraya ve en fazla bir sütun yana ilerler.
static func get_route_indices(board_size: int = DEFAULT_BOARD_SIZE) -> Array[int]:
	var center_col: int = int(board_size / 2)
	var current_col: int = center_col
	var route: Array[int] = [get_start_index(board_size)]
	for row in range(board_size - 1, 0, -1):
		var next_row: int = row - 1
		var options: Array[int] = []
		for delta in [-1, 0, 1]:
			var candidate_col: int = current_col + delta
			if candidate_col < 0 or candidate_col >= board_size:
				continue
			if abs(center_col - candidate_col) > next_row:
				continue
			options.append(candidate_col)
		options.shuffle()
		current_col = int(options[0])
		route.append(next_row * board_size + current_col)
	return route

static func get_camp_indices(route: Array[int]) -> Array[int]:
	var camps: Array[int] = []
	if route.size() >= 5:
		camps.append(route[int(route.size() / 3)])
		camps.append(route[int(route.size() * 2 / 3)])
	return camps

static func get_summit_index(board_size: int = DEFAULT_BOARD_SIZE) -> int:
	return int(board_size / 2)

static func generate(board_size: int = DEFAULT_BOARD_SIZE, mine_count: int = DEFAULT_MINE_COUNT) -> Dictionary:
	var total_cells: int = board_size * board_size
	var start_index: int = get_start_index(board_size)
	if board_size < 5 or mine_count < 1 or mine_count >= total_cells - board_size:
		return {"success": false, "reason": "Geçersiz tahta veya mayın sayısı."}

	for attempt in range(1, MAX_GENERATION_ATTEMPTS + 1):
		var safe_route: Array[int] = get_route_indices(board_size)
		var safe_set: Dictionary = {}
		for cell in safe_route:
			safe_set[cell] = true

		var candidates: Array[int] = []
		var straight_lane_cells: Array[int] = []
		var center_col: int = int(board_size / 2)
		# Başlangıç ve zirve arasındaki düz merkez koridoru en az iki mayınla
		# kesilir; böylece oyuncu yalnızca dümdüz çıkarak seviyeyi bitiremez.
		for row in range(1, board_size - 1):
			var lane_cell: int = row * board_size + center_col
			if not safe_set.has(lane_cell):
				straight_lane_cells.append(lane_cell)
		for cell in range(total_cells):
			if not safe_set.has(cell):
				candidates.append(cell)
		if mine_count > candidates.size():
			return {"success": false, "reason": "Mayın sayısı güvenli rota için fazla."}
		if straight_lane_cells.size() < 2:
			continue

		# Merkez koridorundaki iki mayını rastgele dağılımdan sonra
		# kontrol edip adayı çöpe atmak yerine baştan yerleştiriyoruz.
		# Böylece her deneme gerçekten solver'a gönderilebilecek bir adaydır.
		candidates.shuffle()
		straight_lane_cells.shuffle()
		var mines: Array = []
		for cell in range(total_cells):
			mines.append(false)
		mines[straight_lane_cells[0]] = true
		mines[straight_lane_cells[1]] = true
		var placed_mines: int = 2
		for candidate in candidates:
			if placed_mines >= mine_count:
				break
			if not bool(mines[candidate]):
				mines[candidate] = true
				placed_mines += 1
		if placed_mines != mine_count:
			continue

		var camp_indices: Array[int] = get_camp_indices(safe_route)
		if Solver.is_solvable(mines, board_size, start_index, camp_indices):
			return {
				"success": true,
				"mines": mines,
				"start_index": start_index,
				"camp_indices": camp_indices,
				"summit_index": get_summit_index(board_size),
				"safe_route": safe_route,
				"attempts": attempt,
				"board_size": board_size,
				"mine_count": mine_count
			}

	return {
		"success": false,
		"reason": "Tahminsiz ve güvenli adımlarla çözülebilir harita bulunamadı.",
		"attempts": MAX_GENERATION_ATTEMPTS
	}
