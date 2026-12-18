extends RefCounted
class_name LogicSolver

# Basit ve deterministik Minesweeper çıkarım motoru.
# Tahmin yapmaz: yalnızca sayı eşitliklerinden kesin güvenli/mayınlı kareleri çıkarır.

static func is_solvable(mines: Array, board_size: int, start_index: int) -> bool:
	var total_cells: int = board_size * board_size
	if mines.size() != total_cells or start_index < 0 or start_index >= total_cells:
		return false
	if bool(mines[start_index]):
		return false

	var revealed: Array = []
	var flagged: Array = []
	for i in range(total_cells):
		revealed.append(false)
		flagged.append(false)
	revealed[start_index] = true

	var changed: bool = true
	var safety_counter: int = 0
	while changed and safety_counter < total_cells * 4:
		changed = false
		safety_counter += 1

		for cell in range(total_cells):
			if not revealed[cell]:
				continue

			var clue: int = _count_mines(mines, board_size, cell)
			var hidden_neighbors: Array[int] = []
			var flagged_neighbors: int = 0

			for neighbor in _neighbors(board_size, cell):
				if flagged[neighbor]:
					flagged_neighbors += 1
				elif not revealed[neighbor]:
					hidden_neighbors.append(neighbor)

			if hidden_neighbors.is_empty():
				continue

			if flagged_neighbors == clue:
				for safe_cell in hidden_neighbors:
					revealed[safe_cell] = true
					changed = true
			elif flagged_neighbors + hidden_neighbors.size() == clue:
				for mine_cell in hidden_neighbors:
					flagged[mine_cell] = true
					changed = true

	var all_classified: bool = true
	for i in range(total_cells):
		if bool(mines[i]):
			if not flagged[i]:
				all_classified = false
				break
		elif not revealed[i]:
			all_classified = false
			break
	return all_classified

static func _count_mines(mines: Array, board_size: int, cell: int) -> int:
	var count: int = 0
	for neighbor in _neighbors(board_size, cell):
		if bool(mines[neighbor]):
			count += 1
	return count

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
