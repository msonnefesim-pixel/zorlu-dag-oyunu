extends RefCounted
class_name LocalSave

const SAVE_PATH: String = "user://zorlu_dag_save.cfg"
const SAVE_VERSION: int = 2

static func save_game(data: Dictionary) -> bool:
	var config := ConfigFile.new()
	config.set_value("meta", "version", SAVE_VERSION)
	for key in data.keys():
		config.set_value("game", str(key), data[key])
	return config.save(SAVE_PATH) == OK

static func load_game() -> Dictionary:
	var config := ConfigFile.new()
	var error: Error = config.load(SAVE_PATH)
	if error != OK:
		return {}
	var saved_version: int = int(config.get_value("meta", "version", 0))
	# Version 1 used the same game-data fields. Accept it in place so existing
	# player progress survives this release; the next normal save writes v2.
	if saved_version < 1 or saved_version > SAVE_VERSION:
		return {}
	var result: Dictionary = {}
	for key in config.get_section_keys("game"):
		result[key] = config.get_value("game", key)
	return result

static func clear_save() -> bool:
	var absolute_path: String = ProjectSettings.globalize_path(SAVE_PATH)
	if not FileAccess.file_exists(SAVE_PATH):
		return true
	return DirAccess.remove_absolute(absolute_path) == OK
