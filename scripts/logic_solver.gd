extends RefCounted
class_name LogicSolver

# Oyuncunun güvenli adımlarla ilerleyebildiği, tahmin yapmayan doğrulayıcı.
# Yalnızca kesin çıkarımları kullanır; simülasyonda da yalnızca mevcut konumun
# komşusu olan kanıtlanmış güvenli kareye ilerler.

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

	var current_position: int = start_index
	var reached_required: Dictionary = {}
	var iteration: int = 0
	while iteration < total_cells * 3:
		iteration += 1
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
				if cells.is_empty():
					continue
				if remaining == 0:
					for cell in cells:
						if not known_safe[cell]:
							known_safe[cell] = true
							deduction_changed = true
				elif remaining == cells.size():
					for cell in cells:
						if not known_mines[cell]:
							known_mines[cell] = true
							deduction_changed = true

			for first_index in range(constraints.size()):
				for second_index in range(constraints.size()):
					if first_index == second_index:
						continue
					var first_cells: Array = constraints[first_index]["cells"]
					var second_cells: Array = constraints[second_index]["cells"]
					if first_cells.size() >= second_cells.size():
						continue
					if _is_subset(first_cells, second_cells):
						var difference: Array[int] = _difference(second_cells, first_cells)
						var difference_mines: int = int(constraints[second_index]["mines"]) - int(constraints[first_index]["mines"])
						if difference_mines == 0:
							for cell in difference:
								if not known_safe[cell]:
									known_safe[cell] = true
									deduction_changed = true
						elif difference_mines == difference.size():
							for cell in difference:
								if not known_mines[cell]:
									known_mines[cell] = true
									deduction_changed = true

			if deduction_changed:
				constraints = _build_constraints(
					mines, board_size, revealed, known_safe, known_mines
				)

		# Yalnızca oyuncunun mevcut konumundan bir üst sıraya atabileceği
		# komşu kareler erişilebilir kabul edilir; uzaktaki güvenli kareler
		# oyuncunun yerine geçerek doğrulamayı yanıltamaz.
		var all_checkpoints_reached: bool = true
		for checkpoint in required_checkpoints:
			if not reached_required.has(int(checkpoint)):
				all_checkpoints_reached = false
				break
		var next_safe: int = -1
		for cell in range(total_cells):
			if not known_safe[cell] or revealed[cell] or not _is_next_climb_step(cell, current_position, board_size):
				continue
			if cell == int(board_size / 2) and not all_checkpoints_reached:
				continue
			next_safe = cell
			break

		if next_safe == -1:
			return current_position == int(board_size / 2) and all_checkpoints_reached

		if bool(mines[next_safe]):
			return false
		revealed[next_safe] = true
		current_position = next_safe
		if required_checkpoints.has(next_safe):
			reached_required[next_safe] = true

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
		if not unknown.is_empty() and required >= 0 and required <= unknown.size():
			constraints.append({"cells": unknown, "mines": required})
	return constraints

static func _is_subset(small: Array, large: Array) -> bool:
	for value in small:
		if not large.has(value):
			return false
	return true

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
