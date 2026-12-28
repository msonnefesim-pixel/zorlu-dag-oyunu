extends RefCounted
class_name BoardGenerator

const DEFAULT_BOARD_SIZE: int = 7
const DEFAULT_MINE_COUNT: int = 7
const Solver = preload("res://scripts/logic_solver.gd")
const MAX_GENERATION_ATTEMPTS: int = 500

static func get_start_index(board_size: int = DEFAULT_BOARD_SIZE) -> int:
	return (board_size - 1) * board_size + int(board_size / 2)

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

static func get_camp_indices(route: Array[int], level_id: int = 0) -> Array[int]:
	var camps: Array[int] = []
	if route.size() < 6:
		return camps
	# Kamp noktaları bölümden bölüme değişir: erken güvence, geç güvence
	# veya iki kamp arasında daha uzun bir tırmanış. Her ikisi de ana güvenli rotadadır.
	var positions: Array[int] = []
	match posmod(level_id, 3):
		0:
			positions = [1, 4]
		1:
			positions = [2, 5]
		_:
			positions = [1, 5]
	for route_position in positions:
		camps.append(route[route_position])
	return camps

static func get_summit_index(board_size: int = DEFAULT_BOARD_SIZE) -> int:
	return int(board_size / 2)

static func generate(board_size: int = DEFAULT_BOARD_SIZE, mine_count: int = DEFAULT_MINE_COUNT, level_id: int = 0) -> Dictionary:
	var total_cells: int = board_size * board_size
	var start_index: int = get_start_index(board_size)
	if board_size < 5 or mine_count < 1 or mine_count >= total_cells - board_size:
		return {"success": false, "reason": "Geçersiz tahta veya mayın sayısı."}

	for attempt in range(1, MAX_GENERATION_ATTEMPTS + 1):
		var safe_route: Array[int] = get_route_indices(board_size)
		# Yalnızca tırmanış adımları güvenlidir. Komşu kareler özellikle
		# mayın adayı olarak kalır; böylece rota sıfır ipuçlu koridora dönüşmez.
		var route_cells: Dictionary = {}
		for route_cell in safe_route:
			route_cells[int(route_cell)] = true

		var candidates: Array[int] = []
		for cell in range(total_cells):
			if not route_cells.has(cell):
				candidates.append(cell)
		if candidates.size() < mine_count:
			continue

		candidates.shuffle()
		var mines: Array = []
		for cell in range(total_cells):
			mines.append(false)
		for mine_index in range(mine_count):
			mines[candidates[mine_index]] = true
		var has_nonzero_route_clue: bool = false
		for route_cell in safe_route:
			if Solver._count_mines(mines, board_size, int(route_cell)) > 0:
				has_nonzero_route_clue = true
				break
		if not has_nonzero_route_clue:
			# Add a neighboring mine while preserving the total mine count.
			var added_clue: bool = false
			for route_cell in safe_route:
				for neighbor in _neighbors(board_size, int(route_cell)):
					if route_cells.has(neighbor) or bool(mines[neighbor]):
						continue
					var replacement_mine: int = -1
					for mine_index in range(total_cells - 1, -1, -1):
						if bool(mines[mine_index]) and not _is_neighbor_of_route(mine_index, safe_route, board_size):
							replacement_mine = mine_index
							break
					if replacement_mine == -1:
						for mine_index in range(total_cells - 1, -1, -1):
							if bool(mines[mine_index]):
								replacement_mine = mine_index
								break
					if replacement_mine != -1:
						mines[replacement_mine] = false
						mines[neighbor] = true
						added_clue = true
						break
				if added_clue:
					break

		var camp_indices: Array[int] = get_camp_indices(safe_route, level_id)
		var route_clue_values: Dictionary = {}
		for route_cell in safe_route:
			var clue: int = Solver._count_mines(mines, board_size, int(route_cell))
			route_clue_values[clue] = true
		if route_clue_values.size() == 1 and route_clue_values.has(0):
			continue
		# Çözücü yalnızca üretim sırasında kullanılır; oyuncuya rota veya
		# güvenli kare bilgisi gösterilmez. Harita, standart sayı ipuçlarıyla
		# kamp ve zirveye tahminsiz ulaşılabildiğinde kabul edilir.
		if not Solver.is_solvable(mines, board_size, start_index, camp_indices):
			continue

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
		"reason": "Tahminsiz ve güvenli adımlarla çözülebilir harita üretilemedi.",
		"attempts": MAX_GENERATION_ATTEMPTS
	}

static func _is_neighbor_of_route(cell: int, route: Array[int], board_size: int) -> bool:
	for route_cell in route:
		if _neighbors(board_size, int(route_cell)).has(cell):
			return true
	return false

static func _neighbors(board_size: int, cell: int) -> Array[int]:
	var result: Array[int] = []
	var row: int = int(cell / board_size)
	var col: int = cell % board_size
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			if dx == 0 and dy == 0:
				continue
			var next_row: int = row + dy
			var next_col: int = col + dx
			if next_row >= 0 and next_row < board_size and next_col >= 0 and next_col < board_size:
				result.append(next_row * board_size + next_col)
	return result
