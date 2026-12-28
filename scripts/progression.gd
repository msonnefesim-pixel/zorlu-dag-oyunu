extends RefCounted
class_name MountainProgression

const LEVELS_PER_MOUNTAIN: int = 10
const MOUNTAIN_NAMES: Array[String] = [
	"Kayalık Dağ",
	"Uçurum Dağı",
	"Karlı Dağ",
	"Buz Dağı"
]
const TOTAL_LEVELS: int = 40


static func get_lives_for_mountain(mountain_index: int) -> int:
	if mountain_index < 0 or mountain_index >= MOUNTAIN_NAMES.size():
		return 0
	return 3 if mountain_index <= 1 else 2

static func get_lives_for_level(level_id: int) -> int:
	return get_lives_for_mountain(get_mountain_index(level_id))

static func get_level_id(mountain_index: int, level_number: int) -> int:
	if mountain_index < 0 or mountain_index >= MOUNTAIN_NAMES.size():
		return -1
	if level_number < 1 or level_number > LEVELS_PER_MOUNTAIN:
		return -1
	return mountain_index * LEVELS_PER_MOUNTAIN + level_number - 1

static func get_mountain_index(level_id: int) -> int:
	if level_id < 0 or level_id >= TOTAL_LEVELS:
		return -1
	return int(level_id / LEVELS_PER_MOUNTAIN)

static func get_level_number(level_id: int) -> int:
	if get_mountain_index(level_id) < 0:
		return -1
	return level_id % LEVELS_PER_MOUNTAIN + 1

static func get_level_display(level_id: int) -> String:
	var mountain_index: int = get_mountain_index(level_id)
	if mountain_index < 0:
		return "Bilinmeyen seviye"
	return "%s • SEVİYE %d" % [MOUNTAIN_NAMES[mountain_index], get_level_number(level_id)]

static func is_level_unlocked(level_id: int, completed_levels: Array) -> bool:
	if level_id < 0 or level_id >= TOTAL_LEVELS:
		return false
	# A level is available only when every earlier level is completed.
	# This keeps malformed or externally modified saves from skipping ahead.
	for previous_level in range(level_id):
		if not completed_levels.has(previous_level):
			return false
	return true

static func sanitize_completed_levels(completed_levels: Array) -> Array[int]:
	var valid_ids: Array[int] = []
	for completed in completed_levels:
		var value: int = int(completed)
		if value >= 0 and value < TOTAL_LEVELS and not valid_ids.has(value):
			valid_ids.append(value)
	valid_ids.sort()

	# Keep only a continuous, legitimately unlocked progression chain.
	var result: Array[int] = []
	for value in valid_ids:
		if value == 0 or result.has(value - 1):
			result.append(value)
	return result

static func complete_level(completed_levels: Array, level_id: int) -> Array[int]:
	var result := sanitize_completed_levels(completed_levels)
	if is_level_unlocked(level_id, result) and not result.has(level_id):
		result.append(level_id)
	result.sort()
	return result

static func get_next_unlocked_level(completed_levels: Array) -> int:
	for level_id in range(TOTAL_LEVELS):
		if is_level_unlocked(level_id, completed_levels) and not completed_levels.has(level_id):
			return level_id
	return -1

static func get_mountain_completion_bonus(level_id: int) -> int:
	if get_level_number(level_id) == LEVELS_PER_MOUNTAIN:
		return 250
	return 0

static func get_mountain_completion_count(completed_levels: Array, mountain_index: int) -> int:
	if mountain_index < 0 or mountain_index >= MOUNTAIN_NAMES.size():
		return 0
	var total: int = 0
	var first_id: int = mountain_index * LEVELS_PER_MOUNTAIN
	for level_id in range(first_id, first_id + LEVELS_PER_MOUNTAIN):
		if completed_levels.has(level_id):
			total += 1
	return total
