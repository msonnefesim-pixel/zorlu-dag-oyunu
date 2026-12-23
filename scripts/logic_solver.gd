extends RefCounted
class_name LogicSolver

# Oyuncunun güvenli adımlarla ilerleyebildiği, tahmin yapmayan doğrulayıcı.
# Arama bütçesi her aday harita için sınırlıdır; çözücü zorlayıcı bir haritada
# üstel sayıda dal deneyerek harita üretimini kilitlemez.

static func is_solvable(mines: Array, board_size: int, start_index: int, required_checkpoints: Array = []) -> bool:
	var total_cells: int = board_size * board_size
	if board_size < 2 or mines.size() != total_cells:
		return false
	if start_index < 0 or start_index >= total_cells or bool(mines[start_index]):
		return false

	var revealed: Array[bool] = []
	var known_safe: Array[bool] = []
	var known_mines: Array[bool] = []
	for i in range(total_cells):
		revealed.append(false)
		known_safe.append(false)
		known_mines.append(false)
	revealed[start_index] = true
	known_safe[start_index] = true

	var search_budget: Array[int] = [2048]
	var visited: Dictionary = {}
	return _search_climb(
		mines, board_size, start_index, revealed, known_safe, known_mines,
		{}, required_checkpoints, 0, search_budget, visited
	)

static func _search_climb(
	mines: Array,
	board_size: int,
	current_position: int,
	revealed: Array[bool],
	known_safe: Array[bool],
	known_mines: Array[bool],
	reached_required: Dictionary,
	required_checkpoints: Array,
	depth: int,
	search_budget: Array[int],
	visited: Dictionary
) -> bool:
	var total_cells: int = board_size * board_size
	if depth >= board_size or search_budget[0] <= 0:
		return false

	var state_key: String = str(current_position) + ":" + str(_bool_array_mask(revealed)) + ":" + str(reached_required)
	if visited.has(state_key):
		return false
	visited[state_key] = true
	search_budget[0] -= 1

	var constraints: Array[Dictionary] = _build_constraints(
		mines, board_size, revealed, known_safe, known_mines
	)
	var deduction_changed: bool = true
	var deduction_pass: int = 0
	while deduction_changed and deduction_pass < total_cells:
		deduction_changed = false
		deduction_pass += 1
		for constraint in constraints:
			var cells: Array = constraint["cells"]
			var remaining: int = int(constraint["mines"])
			if remaining < 0 or remaining > cells.size():
				return false
			if cells.is_empty():
				if remaining != 0:
					return false
				continue
			if remaining == 0:
				for cell in cells:
					if known_mines[cell]:
						return false
					if not known_safe[cell]:
						known_safe[cell] = true
						deduction_changed = true
			elif remaining == cells.size():
				for cell in cells:
					if known_safe[cell]:
						return false
					if not known_mines[cell]:
						known_mines[cell] = true
						deduction_changed = true

		for first_index in range(constraints.size()):
			for second_index in range(first_index + 1, constraints.size()):
				var first_cells: Array = constraints[first_index]["cells"]
				var second_cells: Array = constraints[second_index]["cells"]
				if first_cells.size() == second_cells.size():
					if _is_subset_mask(int(constraints[first_index]["mask"]), int(constraints[second_index]["mask"])) and int(constraints[first_index]["mines"]) != int(constraints[second_index]["mines"]):
						return false
					continue
				var small_cells: Array = first_cells
				var large_cells: Array = second_cells
				var small_mines: int = int(constraints[first_index]["mines"])
				var large_mines: int = int(constraints[second_index]["mines"])
				if first_cells.size() > second_cells.size():
					small_cells = second_cells
					large_cells = first_cells
					small_mines = int(constraints[second_index]["mines"])
					large_mines = int(constraints[first_index]["mines"])
				if _is_subset_mask(int(constraints[first_index if first_cells.size() <= second_cells.size() else second_index]["mask"]), int(constraints[second_index if first_cells.size() <= second_cells.size() else first_index]["mask"])):
					var difference: Array[int] = _difference(large_cells, small_cells)
					var difference_mines: int = large_mines - small_mines
					if difference_mines < 0 or difference_mines > difference.size():
						return false
					if difference_mines == 0:
						for cell in difference:
							if known_mines[cell]:
								return false
							if not known_safe[cell]:
								known_safe[cell] = true
								deduction_changed = true
					elif difference_mines == difference.size():
						for cell in difference:
							if known_safe[cell]:
								return false
							if not known_mines[cell]:
								known_mines[cell] = true
								deduction_changed = true
		if deduction_changed:
			constraints = _build_constraints(
				mines, board_size, revealed, known_safe, known_mines
			)

	var all_checkpoints_reached: bool = true
	for checkpoint in required_checkpoints:
		if not reached_required.has(int(checkpoint)):
			all_checkpoints_reached = false
			break
	var summit_index: int = int(board_size / 2)
	if current_position == summit_index:
		return all_checkpoints_reached

	var next_candidates: Array[int] = []
	for cell in range(total_cells):
		if not known_safe[cell] or revealed[cell]:
			continue
		if not _is_next_climb_step(cell, current_position, board_size):
			continue
		if cell == summit_index and not all_checkpoints_reached:
			continue
		next_candidates.append(cell)

	if next_candidates.is_empty():
		return false

	for checkpoint in required_checkpoints:
		var checkpoint_cell: int = int(checkpoint)
		if next_candidates.has(checkpoint_cell):
			var checkpoint_revealed: Array[bool] = revealed.duplicate()
			var checkpoint_safe: Array[bool] = known_safe.duplicate()
			var checkpoint_mines: Array[bool] = known_mines.duplicate()
			var checkpoint_reached: Dictionary = reached_required.duplicate()
			checkpoint_revealed[checkpoint_cell] = true
			checkpoint_safe[checkpoint_cell] = true
			checkpoint_reached[checkpoint_cell] = true
			if _search_climb(
				mines, board_size, checkpoint_cell, checkpoint_revealed,
				checkpoint_safe, checkpoint_mines, checkpoint_reached,
				required_checkpoints, depth + 1, search_budget, visited
			):
				return true

	for next_cell in next_candidates:
		if required_checkpoints.has(next_cell):
			continue
		var next_revealed: Array[bool] = revealed.duplicate()
		var next_safe: Array[bool] = known_safe.duplicate()
		var next_mines: Array[bool] = known_mines.duplicate()
		var next_reached: Dictionary = reached_required.duplicate()
		next_revealed[next_cell] = true
		next_safe[next_cell] = true
		if _search_climb(
			mines, board_size, next_cell, next_revealed, next_safe,
			next_mines, next_reached, required_checkpoints, depth + 1,
			search_budget, visited
		):
			return true
	return false

static func _build_constraints(
	mines: Array,
	board_size: int,
	revealed: Array[bool],
	known_safe: Array[bool],
	known_mines: Array[bool]
) -> Array[Dictionary]:
	var constraints: Array[Dictionary] = []
	for cell in range(revealed.size()):
		if not revealed[cell]:
			continue
		var unknown: Array[int] = []
		var flagged_count: int = 0
		for neighbor in _neighbors(board_size, cell):
			if known_mines[neighbor]:
				flagged_count += 1
			elif not known_safe[neighbor] and not revealed[neighbor]:
				unknown.append(neighbor)
		var required: int = _count_mines(mines, board_size, cell) - flagged_count
		# Tutarsız sayı denklemleri de çözücüye iletilir; sessizce atlanmaz.
		constraints.append({"cells": unknown, "mask": _cells_mask(unknown), "mines": required})
	return constraints

static func _cells_mask(cells: Array) -> int:
	var mask: int = 0
	for cell in cells:
		mask |= (1 << int(cell))
	return mask

static func _bool_array_mask(values: Array[bool]) -> int:
	var mask: int = 0
	for index in range(values.size()):
		if values[index]:
			mask |= (1 << index)
	return mask

static func _is_subset_mask(small_mask: int, large_mask: int) -> bool:
	return (small_mask & large_mask) == small_mask

static func _difference(large: Array, small: Array) -> Array[int]:
	var result: Array[int] = []
	for value in large:
		if not small.has(value):
			result.append(int(value))
	return result

static func _is_next_climb_step(cell: int, current_position: int, board_size: int) -> bool:
	var from_row: int = int(current_position / board_size)
	var from_col: int = current_position % board_size
	var to_row: int = int(cell / board_size)
	var to_col: int = cell % board_size
	return from_row - to_row == 1 and abs(from_col - to_col) <= 1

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
