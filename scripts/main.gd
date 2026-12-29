extends Control

const BOARD_SIZE: int = 7
const BASE_MINE_COUNT: int = 7
var mine_count_current: int = BASE_MINE_COUNT
const Generator = preload("res://scripts/board_generator.gd")
const Save = preload("res://scripts/local_save.gd")
const Progression = preload("res://scripts/progression.gd")
const Backdrop = preload("res://scripts/mountain_backdrop.gd")
const ClimberMarker = preload("res://scripts/climber_marker.gd")
const ClimberActor = preload("res://scripts/climber_actor.gd")
const SnakeEncounter = preload("res://scripts/snake_encounter.gd")
const RockfallEncounter = preload("res://scripts/rockfall_encounter.gd")
const IceCrevasseEncounter = preload("res://scripts/ice_crevasse_encounter.gd")
const TrapBlast = preload("res://scripts/trap_blast.gd")
const CampMarker = preload("res://scripts/camp_marker.gd")
const TerrainTile = preload("res://scripts/terrain_tile.gd")
const ClimbTraceOverlay = preload("res://scripts/climb_trace_overlay.gd")
const MountainBoard = preload("res://scripts/mountain_board.gd")
const MountainDecorOverlay = preload("res://scripts/mountain_decor_overlay.gd")
const VersionBadge = preload("res://scripts/version_badge.gd")
const PREFS_PATH: String = "user://zorlu_dag_preferences.cfg"

var mines: Array[bool] = []
var revealed: Array[bool] = []
var explored: Array[bool] = []
var flagged: Array[bool] = []
var camp_indices: Array[int] = []
var reached_camps: Array[int] = []
var climb_trace: Array[int] = []
var climb_trace_overlay: Control
var player_index: int = -1
var checkpoint_index: int = -1
var summit_index: int = -1
var flag_mode: bool = false
var lives: int = 3
var attempt_points: int = 0
var banked_points: int = 0
var climb_streak: int = 0
var best_climb_streak: int = 0
var game_over: bool = false
var completed_levels: Array[int] = []
var current_level_id: int = 0

var board_grid: Control
var mountain_background: Control
var mountain_decor_overlay: Control
var status_label: Label
var lives_label: Label
var points_label: Label
var flags_label: Label
var level_label: Label
var route_label: Label
var mode_button: Button
var attempt_button: Button
var restart_confirmation: ConfirmationDialog
var tutorial_dialog: AcceptDialog
var help_button: Button
var tile_buttons: Array[Button] = []
var climber_markers: Array[Control] = []
var camp_markers: Array[Control] = []
var climber_actor: Control
var climber_tween: Tween
var actor_target_index: int = -1
var snake_encounter: Control
var snake_encounter_completed: bool = false
var rockfall_encounter: Control
var rockfall_encounter_completed: bool = false
var ice_crevasse_encounter: Control
var ice_crevasse_encounter_completed: bool = false

func _ready() -> void:
	_build_interface()
	VersionBadge.add_to(self)
	if get_tree().has_meta("selected_level_id"):
		var selected_level: int = int(get_tree().get_meta("selected_level_id"))
		get_tree().remove_meta("selected_level_id")
		if not _load_saved_game():
			current_level_id = clampi(selected_level, 0, Progression.TOTAL_LEVELS - 1)
			_new_attempt(false)
		else:
			current_level_id = clampi(selected_level, 0, Progression.TOTAL_LEVELS - 1)
			_new_attempt(false)
	elif not _load_saved_game():
		_new_attempt()
	_show_tutorial(true)

func _build_interface() -> void:
	mountain_background = Backdrop.new()
	mountain_background.call("set_mountain_style", Progression.get_mountain_index(current_level_id))
	mountain_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(mountain_background)

	# Oyun alanı artık ekranın tamamını kullanır; sol tarafta dar bir panel yok.
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 4)
	margin.add_theme_constant_override("margin_bottom", 4)
	add_child(margin)

	var screen := VBoxContainer.new()
	screen.add_theme_constant_override("separation", 2)
	margin.add_child(screen)

	# Üst HUD: dağ/seviye bilgisi ve temel istatistikler tek bakışta.
	var header := PanelContainer.new()
	header.custom_minimum_size = Vector2(0, 70)
	var header_style := StyleBoxFlat.new()
	header_style.bg_color = Color("#101923", 0.94)
	header_style.border_color = Color("#71343e", 0.9)
	header_style.set_border_width_all(1)
	header_style.corner_radius_top_left = 10
	header_style.corner_radius_top_right = 10
	header_style.corner_radius_bottom_left = 10
	header_style.corner_radius_bottom_right = 10
	header_style.content_margin_left = 10
	header_style.content_margin_right = 10
	header_style.content_margin_top = 4
	header_style.content_margin_bottom = 4
	header.add_theme_stylebox_override("panel", header_style)
	screen.add_child(header)

	var header_content := VBoxContainer.new()
	header_content.add_theme_constant_override("separation", 2)
	header.add_child(header_content)

	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 8)
	header_content.add_child(title_row)

	var title := Label.new()
	title.text = "ZORLU DAĞ"
	title.add_theme_font_size_override("font_size", 19)
	title.add_theme_color_override("font_color", Color("#f1f3f5"))
	title_row.add_child(title)

	level_label = _make_label(Progression.get_level_display(current_level_id), 15)
	level_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	level_label.add_theme_color_override("font_color", Color("#f0c5c7"))
	title_row.add_child(level_label)

	var stats_row := HBoxContainer.new()
	stats_row.add_theme_constant_override("separation", 10)
	header_content.add_child(stats_row)

	lives_label = _make_label("CAN: 3", 14)
	flags_label = _make_label("İŞARET: 0", 14)
	points_label = _make_label("PUAN: 0", 14)
	for stat in [lives_label, flags_label, points_label]:
		stat.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		stat.add_theme_color_override("font_color", Color("#f0d9d9"))
		stats_row.add_child(stat)

	route_label = _make_label("ZİRVEYE  •  6 SIRA", 13)
	route_label.add_theme_color_override("font_color", Color("#d7dce1"))
	header_content.add_child(route_label)

	board_grid = MountainBoard.new()
	board_grid.call("set_mountain_style", Progression.get_mountain_index(current_level_id))
	_refresh_hazard_ambience()
	board_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board_grid.custom_minimum_size = Vector2(0, 300)
	screen.add_child(board_grid)

	climb_trace_overlay = ClimbTraceOverlay.new()
	climb_trace_overlay.name = "ClimbTraceOverlay"
	climb_trace_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	climb_trace_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	climb_trace_overlay.z_index = 0
	board_grid.add_child(climb_trace_overlay)

	for i in range(BOARD_SIZE * BOARD_SIZE):
		var tile: Button = TerrainTile.new()
		tile.custom_minimum_size = Vector2(90, 52)
		tile.call("set_mountain_style", Progression.get_mountain_index(current_level_id), i)
		tile.add_theme_font_size_override("font_size", 22)
		tile.add_theme_color_override("font_color", Color("#f4f4f4"))
		tile.add_theme_color_override("font_hover_color", Color("#ffffff"))
		tile.pressed.connect(_on_tile_pressed.bind(i))
		board_grid.add_child(tile)
		tile_buttons.append(tile)

		var climber: Control = ClimberMarker.new()
		climber.visible = false
		tile.add_child(climber)
		climber_markers.append(climber)

		var camp_marker: Control = CampMarker.new()
		camp_marker.visible = false
		tile.add_child(camp_marker)
		camp_marker.call("set_reached", false)
		camp_markers.append(camp_marker)

	# Foreground decor sits above the puzzle tiles, while the climber stays above it.
	mountain_decor_overlay = MountainDecorOverlay.new()
	mountain_decor_overlay.name = "MountainDecorOverlay"
	mountain_decor_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mountain_decor_overlay.position = Vector2.ZERO
	mountain_decor_overlay.size = board_grid.size
	mountain_decor_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mountain_decor_overlay.call("set_mountain_style", Progression.get_mountain_index(current_level_id))
	mountain_decor_overlay.z_as_relative = false
	mountain_decor_overlay.z_index = 12
	board_grid.add_child(mountain_decor_overlay)

	# Y91: durum bilgisi artık dağcının ve kaya rotasının üstüne binmeyen
	# bağımsız, ince bir satırda gösterilir.
	var status_panel := PanelContainer.new()
	status_panel.name = "ClimbStatusPanel"
	status_panel.custom_minimum_size = Vector2(0, 32)
	status_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var status_style := StyleBoxFlat.new()
	status_style.bg_color = Color("#101923", 0.88)
	status_style.border_color = Color("#a9bac4", 0.34)
	status_style.set_border_width_all(1)
	status_style.corner_radius_top_left = 7
	status_style.corner_radius_top_right = 7
	status_style.corner_radius_bottom_left = 7
	status_style.corner_radius_bottom_right = 7
	status_style.content_margin_left = 9
	status_style.content_margin_right = 9
	status_style.content_margin_top = 2
	status_style.content_margin_bottom = 2
	status_panel.add_theme_stylebox_override("panel", status_style)
	status_label = _make_label("HEDEF: 2 kampı geç, zirveye ulaş. Sayılar çevredeki tuzakları gösterir; altın halka bilinmeyen tutamaktır.", 11)
	status_label.add_theme_color_override("font_color", Color("#e0e8ec"))
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_panel.add_child(status_label)
	screen.add_child(status_panel)

	# Dağcı artık tek bir karakter olarak taşların üzerinde hareket eder.
	climber_actor = ClimberActor.new()
	climber_actor.name = "ClimberActor"
	climber_actor.custom_minimum_size = Vector2(152, 204)
	climber_actor.size = Vector2(152, 204)
	climber_actor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	climber_actor.z_index = 18
	climber_actor.visible = false
	board_grid.add_child(climber_actor)
	board_grid.resized.connect(_on_board_resized)
	board_grid.call_deferred("_layout_terrain_tiles")
	call_deferred("_sync_climber_actor")

	# Dört ana kontrol: bayrak, yeni deneme, rehber ve menü.
	var toolbar := HBoxContainer.new()
	toolbar.add_theme_constant_override("separation", 5)
	toolbar.custom_minimum_size = Vector2(0, 50)
	screen.add_child(toolbar)

	mode_button = Button.new()
	mode_button.text = "BAYRAK"
	mode_button.custom_minimum_size = Vector2(0, 50)
	mode_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mode_button.add_theme_font_size_override("font_size", 11)
	mode_button.pressed.connect(_toggle_flag_mode)
	toolbar.add_child(mode_button)
	_apply_flag_mode_style()

	attempt_button = Button.new()
	attempt_button.text = "YENİ"
	attempt_button.custom_minimum_size = Vector2(0, 50)
	attempt_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	attempt_button.add_theme_font_size_override("font_size", 11)
	attempt_button.pressed.connect(_request_new_attempt)
	toolbar.add_child(attempt_button)

	help_button = Button.new()
	help_button.text = "REHBER"
	help_button.custom_minimum_size = Vector2(0, 50)
	help_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	help_button.add_theme_font_size_override("font_size", 11)
	help_button.pressed.connect(_show_tutorial)
	toolbar.add_child(help_button)

	var menu_button := Button.new()
	menu_button.text = "MENÜ"
	menu_button.custom_minimum_size = Vector2(0, 50)
	menu_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	menu_button.add_theme_font_size_override("font_size", 11)
	menu_button.pressed.connect(_return_to_menu)
	toolbar.add_child(menu_button)

	tutorial_dialog = AcceptDialog.new()
	tutorial_dialog.title = "İLK TIRMANIŞIN"
	tutorial_dialog.dialog_text = "ZORLU DAĞ'A HOŞ GELDİN!\n\n1. ALTIN HALKA: Sıradaki bilinmeyen kaya tutamağıdır. Dokunarak tırman.\n\n2. SAYILAR: Üzerindeki sayı, çevresindeki sekiz kayada kaç mayın olduğunu gösterir. İpuçlarını karşılaştır.\n\n3. BAYRAK: Şüpheli kayaya bayrak koy; işareti kaldırmadan oraya tırmanamazsın.\n\n4. KAMPLAR: İki kampı da bul. Canların yenilenir ve son kampın kontrol noktan olur.\n\n5. ZİRVE: İki kamp tamamlanınca en üstteki bayrağa ulaş. Mayınlar can götürür; canların biterse son kampına dönersin."
	tutorial_dialog.ok_button_text = "TIRMANIŞA BAŞLA"
	tutorial_dialog.confirmed.connect(_on_tutorial_confirmed)
	add_child(tutorial_dialog)

	restart_confirmation = ConfirmationDialog.new()
	restart_confirmation.title = "Yeni tırmanış"
	restart_confirmation.dialog_text = "Mevcut harita ve bu denemenin puanları kaybolacak. Yeni deneme başlatılsın mı?"
	restart_confirmation.ok_button_text = "YENİDEN BAŞLAT"
	restart_confirmation.cancel_button_text = "VAZGEÇ"
	restart_confirmation.confirmed.connect(_new_attempt)
	add_child(restart_confirmation)

func _show_tutorial(first_run: bool = false) -> void:
	if tutorial_dialog == null:
		return
	if first_run:
		var preferences := ConfigFile.new()
		if preferences.load(PREFS_PATH) == OK and bool(preferences.get_value("tutorial", "seen", false)):
			return
	tutorial_dialog.popup_centered(Vector2i(360, 440))


func _on_tutorial_confirmed() -> void:
	var preferences := ConfigFile.new()
	preferences.load(PREFS_PATH)
	preferences.set_value("tutorial", "seen", true)
	preferences.save(PREFS_PATH)


func _request_new_attempt() -> void:
	if game_over:
		_new_attempt()
		return
	var has_progress: bool = attempt_points > 0 or reached_camps.size() > 0 or player_index != checkpoint_index or lives < _get_lives_for_level(current_level_id) or flagged.has(true)
	if has_progress:
		restart_confirmation.popup_centered()
		return
	_new_attempt()

func _return_to_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _make_label(value: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("#f0f0f0"))
	return label

func _refresh_hazard_ambience() -> void:
	if board_grid == null:
		return
	board_grid.call("set_snake_active", [4, 9, 14, 19].has(current_level_id))
	board_grid.call("set_rockfall_active", [1, 6, 11, 16, 21, 26, 31, 36].has(current_level_id))
	board_grid.call("set_snow_active", current_level_id >= 20)

func _new_attempt(advance_if_completed: bool = true) -> void:
	if advance_if_completed and completed_levels.has(current_level_id):
		var next_level: int = Progression.get_next_unlocked_level(completed_levels)
		if next_level >= 0:
			current_level_id = next_level
	level_label.text = "YaPaYCiN sunar  |  " + Progression.get_level_display(current_level_id)
	mountain_background.call("set_mountain_style", Progression.get_mountain_index(current_level_id))
	board_grid.call("set_mountain_style", Progression.get_mountain_index(current_level_id))
	_refresh_hazard_ambience()
	if mountain_decor_overlay != null:
		mountain_decor_overlay.call("set_mountain_style", Progression.get_mountain_index(current_level_id))
	for i in range(tile_buttons.size()):
		tile_buttons[i].call("set_mountain_style", Progression.get_mountain_index(current_level_id), i)
	var level_mine_count: int = _get_mine_count_for_level(current_level_id)
	var generated: Dictionary = Generator.generate(BOARD_SIZE, level_mine_count, current_level_id)
	if not bool(generated.get("success", false)):
		status_label.text = "Çözülebilir rota üretilemedi. Yeniden deneyebilirsin."
		return

	mine_count_current = level_mine_count
	mines.clear()
	revealed.clear()
	explored.clear()
	flagged.clear()
	camp_indices.clear()
	reached_camps.clear()
	climb_trace.clear()
	var generated_mines: Array = generated["mines"]
	for i in range(BOARD_SIZE * BOARD_SIZE):
		mines.append(bool(generated_mines[i]))
		revealed.append(false)
		explored.append(false)
		flagged.append(false)

	for camp in generated["camp_indices"]:
		camp_indices.append(int(camp))
	player_index = int(generated["start_index"])
	checkpoint_index = player_index
	climb_trace.append(player_index)
	summit_index = int(generated["summit_index"])
	revealed[player_index] = true
	_mark_explored_around_player()
	flag_mode = false
	lives = _get_lives_for_level(current_level_id)
	attempt_points = 0
	climb_streak = 0
	best_climb_streak = 0
	game_over = false
	snake_encounter_completed = false
	rockfall_encounter_completed = false
	ice_crevasse_encounter_completed = false
	status_label.text = "Altın halkalı kayaya dokunarak tırman. Sayılar çevredeki mayınları gösterir."
	mode_button.text = "İşaretleme: Kapalı"
	_apply_flag_mode_style()
	_refresh_header()
	_refresh_board()
	_save_progress()

func _toggle_flag_mode() -> void:
	if game_over:
		return
	flag_mode = not flag_mode
	mode_button.text = "BAYRAK: AÇIK" if flag_mode else "BAYRAK"
	_apply_flag_mode_style()
	_refresh_board()
	status_label.text = "İşaretleme modu." if flag_mode else "Tırmanış moduna döndün."


func _apply_flag_mode_style() -> void:
	var fill := Color("#963744") if flag_mode else Color("#263640")
	var hover := Color("#b24755") if flag_mode else Color("#354956")
	for state in ["normal", "hover", "pressed", "focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = fill if state != "hover" else hover
		style.corner_radius_top_left = 8
		style.corner_radius_top_right = 8
		style.corner_radius_bottom_left = 8
		style.corner_radius_bottom_right = 8
		style.border_width_left = 2 if flag_mode else 1
		style.border_width_top = 2 if flag_mode else 1
		style.border_width_right = 2 if flag_mode else 1
		style.border_width_bottom = 2 if flag_mode else 1
		style.border_color = Color("#f0a0a5") if flag_mode else Color("#60717e")
		mode_button.add_theme_stylebox_override(state, style)
	mode_button.add_theme_color_override("font_color", Color("#fff1f2") if flag_mode else Color("#e5ebef"))


func _on_tile_pressed(index: int) -> void:
	if game_over:
		return
	if snake_encounter != null and is_instance_valid(snake_encounter):
		return
	if rockfall_encounter != null and is_instance_valid(rockfall_encounter):
		return
	if ice_crevasse_encounter != null and is_instance_valid(ice_crevasse_encounter):
		return
	# Y74: finish the current handhold transfer before accepting another touch.
	# This prevents rapid taps from interrupting the climber/camera tween mid-step.
	if climber_tween != null and climber_tween.is_running():
		return

	if revealed[index]:
		if mines[index]:
			status_label.text = "Bu patlayıcı tuzak zaten etkisiz hale geldi."
			return
		if not flag_mode and _is_adjacent(player_index, index):
			var previous_player_index: int = player_index
			player_index = index
			_animate_climber_move(previous_player_index, player_index)
			_mark_explored_around_player()
			status_label.text = "Kayaya tutundun ve bir basamak yükseldin."
			_refresh_board()
			_save_progress()
		return

	if not explored[index]:
		status_label.text = "Yoğun sisin ardındaki kayalıklara henüz ulaşamıyorsun."
		return

	if flag_mode:
		if camp_indices.has(index) or index == summit_index:
			status_label.text = "Kamp ve zirve güvenli noktalar; işaret koyamazsın."
			return
		if not flagged[index]:
			var current_flag_count: int = 0
			for is_flagged in flagged:
				if is_flagged:
					current_flag_count += 1
			if current_flag_count >= mine_count_current:
				status_label.text = "En fazla %d işaret koyabilirsin." % mine_count_current
				return
		flagged[index] = not flagged[index]
		_play_flag_feedback(flagged[index])
		_refresh_header()
		_save_progress()
		_refresh_board()
		return

	if not _is_adjacent(player_index, index):
		status_label.text = "Yalnızca erişebildiğin üst kaya çıkıntısına tutunabilirsin."
		_play_route_block_feedback()
		return

	if flagged[index]:
		status_label.text = "Önce bu kaya çıkıntısındaki işareti kaldır."
		_play_flag_block_feedback()
		return

	if index == summit_index and reached_camps.size() < camp_indices.size():
		status_label.text = "Zirve yolu kapalı! Önce iki ara kampın ikisine de ulaşmalısın."
		return

	if mines[index]:
		climb_streak = 0
		revealed[index] = true
		_play_trap_blast(index)
		_play_climber_hit_reaction()
		if player_index >= 0 and player_index < climber_markers.size():
			climber_markers[player_index].call("play_hit_effect")
		lives -= 1
		_play_life_loss_feedback()
		if lives <= 0:
			attempt_points = int(floor(float(attempt_points) * 0.5))
			var fallen_from_index: int = player_index
			player_index = checkpoint_index
			_animate_climber_move(fallen_from_index, player_index, true)
			_mark_explored_around_player()
			lives = _get_lives_for_level(current_level_id)
			status_label.text = "Canların tükendi! Son kampına döndün. Bu denemenin puanının yarısı kaybedildi."
			_play_checkpoint_return_feedback()
		else:
			status_label.text = "Gizli patlayıcı tuzak! Bir can kaybettin."
	else:
		if _should_trigger_rockfall_encounter(index):
			_show_rockfall_encounter(index)
			return
		if _should_trigger_ice_crevasse_encounter(index):
			_show_ice_crevasse_encounter(index)
			return
		if _should_trigger_snake_encounter(index):
			_show_snake_encounter(index)
			return
		var previous_player_index: int = player_index
		revealed[index] = true
		player_index = index
		_animate_climber_move(previous_player_index, player_index)
		_mark_explored_around_player()
		_award_safe_climb_step()
		var clue: int = _count_neighbour_mines(index)
		if camp_indices.has(index):
			_reach_camp(index)
		elif index == summit_index:
			banked_points += attempt_points + 500
			attempt_points = 0
			game_over = true
			completed_levels = Progression.complete_level(completed_levels, current_level_id)
			var next_level: int = Progression.get_next_unlocked_level(completed_levels)
			if next_level >= 0:
				status_label.text = "ZİRVE SENİN! +500 puan. Sonraki: %s" % Progression.get_level_display(next_level)
			else:
				status_label.text = "DAĞLARIN EFSANESİ! 40 seviyenin tamamı bitti. +500 puan!"
			_play_summit_celebration()
		else:
			status_label.text = "Sağlam bir tutamak buldun. Tırmanış sürüyor."
			_play_step_celebration(clue)

	_refresh_header()
	_refresh_board()
	_save_progress()

func _get_encounter_row(level_id: int) -> int:
	# Özel karşılaşmalar her bölümde aynı noktada çıkmasın; dağ rotası
	# seviyeye göre alt, orta veya üst geçitte farklılaşsın.
	return 2 + posmod(level_id, 3)

func _should_trigger_rockfall_encounter(target_index: int) -> bool:
	var encounter_levels: Array[int] = [1, 6, 11, 16, 21, 26, 31, 36]
	return encounter_levels.has(current_level_id) and int(target_index / BOARD_SIZE) == _get_encounter_row(current_level_id) and not rockfall_encounter_completed

func _show_rockfall_encounter(target_index: int) -> void:
	rockfall_encounter = RockfallEncounter.new()
	rockfall_encounter.call("set_scenario", current_level_id * 97 + target_index * 13 + attempt_points)
	rockfall_encounter.connect("resolved", Callable(self, "_on_rockfall_encounter_resolved").bind(target_index))
	add_child(rockfall_encounter)
	status_label.text = "Yukarıdan kaya kopuyor! Geçitleri dikkatle izle."

func _on_rockfall_encounter_resolved(success: bool, outcome: String, target_index: int) -> void:
	rockfall_encounter = null
	rockfall_encounter_completed = true
	status_label.text = outcome
	if success:
		var previous_player_index: int = player_index
		revealed[target_index] = true
		player_index = target_index
		_animate_climber_move(previous_player_index, player_index)
		_mark_explored_around_player()
		_award_safe_climb_step()
		if camp_indices.has(target_index):
			_reach_camp(target_index)
		else:
			_play_step_celebration(_count_neighbour_mines(target_index))
	else:
		_play_climber_hit_reaction()
		lives -= 1
		_play_life_loss_feedback()
		if lives <= 0:
			attempt_points = int(floor(float(attempt_points) * 0.5))
			var fallen_from_index: int = player_index
			player_index = checkpoint_index
			_animate_climber_move(fallen_from_index, player_index, true)
			_mark_explored_around_player()
			lives = _get_lives_for_level(current_level_id)
			status_label.text += " Son kampına geri döndün; deneme puanının yarısı kaybedildi."
			_play_checkpoint_return_feedback()
	_refresh_header()
	_refresh_board()
	_save_progress()

func _should_trigger_ice_crevasse_encounter(target_index: int) -> bool:
	# Karlı ve buzlu dağların orta geçidinde çatlak buz bulmacası.
	var encounter_levels: Array[int] = [22, 27, 32, 37]
	return encounter_levels.has(current_level_id) and int(target_index / BOARD_SIZE) == _get_encounter_row(current_level_id) and not ice_crevasse_encounter_completed

func _show_ice_crevasse_encounter(target_index: int) -> void:
	ice_crevasse_encounter = IceCrevasseEncounter.new()
	ice_crevasse_encounter.call("set_scenario", current_level_id * 131 + target_index * 23 + attempt_points)
	ice_crevasse_encounter.connect("resolved", Callable(self, "_on_ice_crevasse_encounter_resolved").bind(target_index))
	add_child(ice_crevasse_encounter)
	status_label.text = "Buz çatladı! Güvenli buz köprüsünü mantıkla bul."

func _on_ice_crevasse_encounter_resolved(success: bool, outcome: String, target_index: int) -> void:
	ice_crevasse_encounter = null
	ice_crevasse_encounter_completed = true
	status_label.text = outcome
	if success:
		var previous_player_index: int = player_index
		revealed[target_index] = true
		player_index = target_index
		_animate_climber_move(previous_player_index, player_index)
		_mark_explored_around_player()
		_award_safe_climb_step()
		if camp_indices.has(target_index):
			_reach_camp(target_index)
		else:
			_play_step_celebration(_count_neighbour_mines(target_index))
	else:
		_play_climber_hit_reaction()
		lives -= 1
		_play_life_loss_feedback()
		if lives <= 0:
			attempt_points = int(floor(float(attempt_points) * 0.5))
			var fallen_from_index: int = player_index
			player_index = checkpoint_index
			_animate_climber_move(fallen_from_index, player_index, true)
			_mark_explored_around_player()
			lives = _get_lives_for_level(current_level_id)
			status_label.text += " Son kampına geri döndün; deneme puanının yarısı kaybedildi."
			_play_checkpoint_return_feedback()
	_refresh_header()
	_refresh_board()
	_save_progress()

func _should_trigger_snake_encounter(target_index: int) -> bool:
	var encounter_levels: Array[int] = [4, 9, 14, 19]
	return encounter_levels.has(current_level_id) and int(target_index / BOARD_SIZE) == _get_encounter_row(current_level_id) and not snake_encounter_completed

func _show_snake_encounter(target_index: int) -> void:
	snake_encounter = SnakeEncounter.new()
	snake_encounter.call("set_scenario", current_level_id * 113 + target_index * 17 + attempt_points)
	snake_encounter.connect("resolved", Callable(self, "_on_snake_encounter_resolved").bind(target_index))
	add_child(snake_encounter)
	status_label.text = "Önünde dev bir yılan var. Kararını dikkatle ver!"

func _on_snake_encounter_resolved(success: bool, outcome: String, target_index: int) -> void:
	snake_encounter = null
	snake_encounter_completed = true
	status_label.text = outcome
	if success:
		var previous_player_index: int = player_index
		revealed[target_index] = true
		player_index = target_index
		_animate_climber_move(previous_player_index, player_index)
		_mark_explored_around_player()
		_award_safe_climb_step()
		if camp_indices.has(target_index):
			_reach_camp(target_index)
		else:
			_play_step_celebration(_count_neighbour_mines(target_index))
	else:
		_play_climber_hit_reaction()
		lives -= 1
		_play_life_loss_feedback()
		if lives <= 0:
			attempt_points = int(floor(float(attempt_points) * 0.5))
			var fallen_from_index: int = player_index
			player_index = checkpoint_index
			_animate_climber_move(fallen_from_index, player_index, true)
			_mark_explored_around_player()
			lives = _get_lives_for_level(current_level_id)
			status_label.text += " Son kampına geri döndün; deneme puanının yarısı kaybedildi."
			_play_checkpoint_return_feedback()
	_refresh_header()
	_refresh_board()
	_save_progress()

func _play_climber_hit_reaction() -> void:
	if climber_actor != null and is_instance_valid(climber_actor):
		climber_actor.call("play_hit_reaction")

func _play_trap_blast(index: int) -> void:
	if index < 0 or index >= tile_buttons.size():
		return
	var blast := TrapBlast.new()
	blast.size = Vector2(90.0, 90.0)
	blast.custom_minimum_size = blast.size
	blast.position = _tile_center(index) - blast.size * 0.5
	blast.z_index = 24
	blast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_grid.add_child(blast)

func _play_summit_celebration() -> void:
	var celebration := Label.new()
	celebration.text = "ZİRVE SENİN!"
	celebration.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	celebration.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	celebration.custom_minimum_size = Vector2(270.0, 52.0)
	celebration.size = Vector2(270.0, 52.0)
	celebration.position = (board_grid.size - celebration.size) * 0.5
	celebration.add_theme_font_size_override("font_size", 25)
	celebration.add_theme_color_override("font_color", Color("#fff1e8"))
	celebration.add_theme_color_override("font_shadow_color", Color("#8f2635"))
	celebration.add_theme_constant_override("shadow_offset_x", 2)
	celebration.add_theme_constant_override("shadow_offset_y", 3)
	celebration.z_index = 20
	celebration.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_grid.add_child(celebration)
	celebration.pivot_offset = celebration.size * 0.5
	celebration.scale = Vector2(0.72, 0.72)
	celebration.modulate = Color(1.0, 1.0, 1.0, 0.0)
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(celebration, "modulate:a", 1.0, 0.22)
	tween.parallel().tween_property(celebration, "scale", Vector2(1.12, 1.12), 0.32)
	tween.tween_property(celebration, "scale", Vector2.ONE, 0.16)
	tween.tween_interval(0.9)
	tween.tween_property(celebration, "modulate:a", 0.0, 0.38)
	tween.tween_callback(celebration.queue_free)


func _play_life_loss_feedback() -> void:
	var feedback := Label.new()
	feedback.text = "-1 CAN"
	feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	feedback.custom_minimum_size = Vector2(180.0, 42.0)
	feedback.size = Vector2(180.0, 42.0)
	feedback.position = Vector2((board_grid.size.x - 180.0) * 0.5, 54.0)
	feedback.add_theme_font_size_override("font_size", 22)
	feedback.add_theme_color_override("font_color", Color("#ffb4b4"))
	feedback.add_theme_color_override("font_shadow_color", Color("#541c27"))
	feedback.add_theme_constant_override("shadow_offset_x", 2)
	feedback.add_theme_constant_override("shadow_offset_y", 2)
	feedback.z_index = 21
	feedback.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_grid.add_child(feedback)
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(feedback, "position:y", 34.0, 0.65)
	tween.parallel().tween_property(feedback, "modulate:a", 0.0, 0.65)
	tween.tween_callback(feedback.queue_free)


func _play_flag_feedback(placed: bool) -> void:
	var feedback := Label.new()
	feedback.text = "+1 İŞARET" if placed else "İŞARET KALDIRILDI"
	feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	feedback.custom_minimum_size = Vector2(270.0, 38.0)
	feedback.size = Vector2(230.0, 38.0)
	feedback.position = Vector2((board_grid.size.x - 270.0) * 0.5, 12.0)
	feedback.add_theme_font_size_override("font_size", 18)
	feedback.add_theme_color_override("font_color", Color("#ffc0c8") if placed else Color("#d7e0e7"))
	feedback.add_theme_color_override("font_shadow_color", Color("#321d26"))
	feedback.add_theme_constant_override("shadow_offset_x", 1)
	feedback.add_theme_constant_override("shadow_offset_y", 2)
	feedback.z_index = 20
	feedback.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_grid.add_child(feedback)
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(feedback, "position:y", -6.0, 0.55)
	tween.parallel().tween_property(feedback, "modulate:a", 0.0, 0.55)
	tween.tween_callback(feedback.queue_free)


func _play_route_block_feedback() -> void:
	var feedback := Label.new()
	feedback.text = "ÜST KAYA ÇIKINTISINA TIRMAN"
	feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	feedback.custom_minimum_size = Vector2(270.0, 38.0)
	feedback.size = Vector2(270.0, 38.0)
	feedback.position = Vector2((board_grid.size.x - 270.0) * 0.5, 48.0)
	feedback.add_theme_font_size_override("font_size", 16)
	feedback.add_theme_color_override("font_color", Color("#ffb9c1"))
	feedback.add_theme_color_override("font_shadow_color", Color("#421d28"))
	feedback.add_theme_constant_override("shadow_offset_x", 1)
	feedback.add_theme_constant_override("shadow_offset_y", 2)
	feedback.z_index = 21
	feedback.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_grid.add_child(feedback)
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(feedback, "position:y", 28.0, 0.6)
	tween.parallel().tween_property(feedback, "modulate:a", 0.0, 0.6)
	tween.tween_callback(feedback.queue_free)

func _play_flag_block_feedback() -> void:
	var feedback := Label.new()
	feedback.text = "İŞARETİ KALDIR"
	feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	feedback.custom_minimum_size = Vector2(250.0, 38.0)
	feedback.size = Vector2(250.0, 38.0)
	feedback.position = Vector2((board_grid.size.x - 250.0) * 0.5, 48.0)
	feedback.add_theme_font_size_override("font_size", 17)
	feedback.add_theme_color_override("font_color", Color("#ffb9c1"))
	feedback.add_theme_color_override("font_shadow_color", Color("#421d28"))
	feedback.add_theme_constant_override("shadow_offset_x", 1)
	feedback.add_theme_constant_override("shadow_offset_y", 2)
	feedback.z_index = 21
	feedback.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_grid.add_child(feedback)
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(feedback, "position:y", 28.0, 0.6)
	tween.parallel().tween_property(feedback, "modulate:a", 0.0, 0.6)
	tween.tween_callback(feedback.queue_free)


func _play_step_celebration(clue: int) -> void:
	var feedback := Label.new()
	feedback.text = "+10 PUAN"
	feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	feedback.custom_minimum_size = Vector2(230.0, 38.0)
	feedback.size = Vector2(230.0, 38.0)
	feedback.position = Vector2((board_grid.size.x - 230.0) * 0.5, 12.0)
	feedback.add_theme_font_size_override("font_size", 17)
	feedback.add_theme_color_override("font_color", Color("#d9f0e3"))
	feedback.add_theme_color_override("font_shadow_color", Color("#172b28"))
	feedback.add_theme_constant_override("shadow_offset_x", 1)
	feedback.add_theme_constant_override("shadow_offset_y", 2)
	feedback.z_index = 19
	feedback.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_grid.add_child(feedback)
	var tween := create_tween()
	tween.tween_property(feedback, "position:y", -8.0, 0.55)
	tween.parallel().tween_property(feedback, "modulate:a", 0.0, 0.55)
	tween.tween_callback(feedback.queue_free)


func _play_camp_celebration() -> void:
	var celebration := Label.new()
	celebration.text = "KAMP GÜVENDE!"
	celebration.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	celebration.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	celebration.custom_minimum_size = Vector2(270.0, 48.0)
	celebration.size = Vector2(270.0, 48.0)
	celebration.position = (board_grid.size - celebration.size) * 0.5
	celebration.add_theme_font_size_override("font_size", 20)
	celebration.add_theme_color_override("font_color", Color("#ffe8c7"))
	celebration.add_theme_color_override("font_shadow_color", Color("#71313a"))
	celebration.add_theme_constant_override("shadow_offset_x", 2)
	celebration.add_theme_constant_override("shadow_offset_y", 2)
	celebration.z_index = 20
	celebration.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_grid.add_child(celebration)
	celebration.pivot_offset = celebration.size * 0.5
	celebration.scale = Vector2(0.78, 0.78)
	celebration.modulate = Color(1.0, 1.0, 1.0, 0.0)
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(celebration, "modulate:a", 1.0, 0.2)
	tween.parallel().tween_property(celebration, "scale", Vector2(1.08, 1.08), 0.28)
	tween.tween_property(celebration, "scale", Vector2.ONE, 0.14)
	tween.tween_interval(0.65)
	tween.tween_property(celebration, "modulate:a", 0.0, 0.32)
	tween.tween_callback(celebration.queue_free)


func _play_checkpoint_return_feedback() -> void:
	var label := Label.new()
	label.text = "KONTROL NOKTASI"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.custom_minimum_size = Vector2(250.0, 42.0)
	label.size = Vector2(250.0, 42.0)
	label.position = (board_grid.size - label.size) * 0.5
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", Color("#f2d8c8"))
	label.add_theme_color_override("font_shadow_color", Color("#351d20"))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.z_index = 20
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_grid.add_child(label)
	var tween := create_tween()
	tween.tween_property(label, "modulate:a", 1.0, 0.12)
	tween.tween_interval(0.55)
	tween.tween_property(label, "modulate:a", 0.0, 0.3)
	tween.tween_callback(label.queue_free)


func _award_safe_climb_step() -> void:
	climb_streak += 1
	best_climb_streak = maxi(best_climb_streak, climb_streak)
	attempt_points += 10
	if climb_streak % 3 == 0:
		attempt_points += 15
		status_label.text = "ÜÇLÜ TIRMANIŞ SERİSİ! +15 bonus puan. Güvenli tutamak zincirini sürdür."

func _reach_camp(index: int) -> void:
	checkpoint_index = index
	climb_streak = 0
	if not reached_camps.has(index):
		var first_camp_bonus: int = 100 if reached_camps.is_empty() else 0
		reached_camps.append(index)
		banked_points += attempt_points + first_camp_bonus
		attempt_points = 0
		var previous_lives: int = lives
		lives = _get_lives_for_level(current_level_id)
		var restored_lives: int = lives - previous_lives
		var reward_text: String = "+%d puan" % first_camp_bonus if first_camp_bonus > 0 else "puan bonusu yok"
		status_label.text = "KAMPA ULAŞTIN! %s. %d can yenilendi; tırmanışın güvenceye alındı." % [reward_text, restored_lives] if restored_lives > 0 else "KAMPA ULAŞTIN! %s. İlerlemen güvenceye alındı." % reward_text
		_play_camp_celebration()
	else:
		status_label.text = "Kamp noktasına döndün. Burası yeni kontrol noktan."
		_play_checkpoint_return_feedback()

func _is_adjacent(from_index: int, to_index: int) -> bool:
	if from_index < 0 or from_index >= BOARD_SIZE * BOARD_SIZE or to_index < 0 or to_index >= BOARD_SIZE * BOARD_SIZE:
		return false
	var from_row: int = int(from_index / BOARD_SIZE)
	var from_col: int = from_index % BOARD_SIZE
	var to_row: int = int(to_index / BOARD_SIZE)
	var to_col: int = to_index % BOARD_SIZE
	# Zirvenin yanındaki üst sıra karelerine girilerek oyuncunun kenarda
	# kilitlenmesini önle. Eski kayıtlar için üst sırada zirveye doğru
	# yana ilerleme ve bilinen güvenli zemine geri çekilme desteği ver.
	if from_row == 0:
		if to_row == 0:
			return abs(to_col - from_col) == 1 and abs(to_col - int(BOARD_SIZE / 2)) < abs(from_col - int(BOARD_SIZE / 2))
		if to_row == 1:
			return abs(to_col - from_col) <= 1 and revealed[to_index] and not mines[to_index]
		return false
	return from_row - to_row == 1 and abs(from_col - to_col) <= 1 and (to_row > 0 or to_index == summit_index)

func _mark_explored_around_player() -> void:
	if player_index < 0 or player_index >= BOARD_SIZE * BOARD_SIZE:
		return
	var row: int = int(player_index / BOARD_SIZE)
	var col: int = player_index % BOARD_SIZE
	# Sis yalnizca dagcinin yakin cevresini acsin; tum 7x7 alan
	# ayni anda gorunerek ekrani bir mayin tahtasina cevirmesin.
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var nr: int = row + dy
			var nc: int = col + dx
			if nr >= 0 and nr < BOARD_SIZE and nc >= 0 and nc < BOARD_SIZE:
				explored[nr * BOARD_SIZE + nc] = true

func _count_neighbour_mines(index: int) -> int:
	var row: int = int(index / BOARD_SIZE)
	var col: int = index % BOARD_SIZE
	var total: int = 0
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			if dx == 0 and dy == 0:
				continue
			var nr: int = row + dy
			var nc: int = col + dx
			if nr >= 0 and nr < BOARD_SIZE and nc >= 0 and nc < BOARD_SIZE:
				if mines[nr * BOARD_SIZE + nc]:
					total += 1
	return total

func _get_mine_count_for_level(level_id: int) -> int:
	var mountain_index: int = Progression.get_mountain_index(level_id)
	var level_number: int = Progression.get_level_number(level_id)
	return clampi(BASE_MINE_COUNT + 1 + mountain_index + int((level_number - 1) / 5), BASE_MINE_COUNT + 1, 12)

func _get_lives_for_level(level_id: int) -> int:
	return Progression.get_lives_for_level(level_id)

func _refresh_header() -> void:
	if summit_index >= 0 and player_index >= 0:
		var player_row: int = int(player_index / BOARD_SIZE)
		var summit_row: int = int(summit_index / BOARD_SIZE)
		var rows_left: int = maxi(0, player_row - summit_row)
		var climb_steps: int = clampi((BOARD_SIZE - 1) - rows_left, 0, BOARD_SIZE - 1)
		var summit_text := "Zirve!" if game_over else "Tırmanış: %d/%d" % [climb_steps, BOARD_SIZE - 1]
		var mountain_index: int = Progression.get_mountain_index(current_level_id)
		var mountain_progress: int = Progression.get_mountain_completion_count(completed_levels, mountain_index)
		var camp_progress: int = reached_camps.size()
		route_label.text = "%s  •  Kamp: %d/%d  •  Dağ: %d/10" % [summit_text, camp_progress, camp_indices.size(), mountain_progress]
	var maximum_lives: int = _get_lives_for_level(current_level_id)
	lives_label.text = "Can: %d/%d" % [lives, maximum_lives]
	var flag_count: int = 0
	for is_flagged in flagged:
		if is_flagged:
			flag_count += 1
	flags_label.text = "İşaret: %d/%d" % [flag_count, mine_count_current]
	points_label.text = "Puan: %d" % (banked_points + attempt_points)
	if climb_streak >= 2:
		route_label.text += "  •  Seri x%d" % climb_streak
	if game_over:
		attempt_button.text = "SONRAKİ SEVİYE" if Progression.get_next_unlocked_level(completed_levels) >= 0 else "TEKRAR TIRMAN"
	else:
		attempt_button.text = "YENİ DENEME"

func _refresh_board() -> void:
	if player_index >= 0:
		board_grid.call("set_camera_row", int(player_index / BOARD_SIZE))
	if climb_trace_overlay != null:
		climb_trace_overlay.call("set_route", climb_trace, tile_buttons)
	for i in range(tile_buttons.size()):
		var tile: Button = tile_buttons[i]
		tile.visible = explored[i] or revealed[i] or flagged[i]
		tile.call("set_climbed_path", revealed[i] and not mines[i] and i != player_index)
		tile.call("set_current_position", i == player_index and revealed[i] and not mines[i])
		tile.call("set_landmark_state", camp_indices.has(i) and reached_camps.has(i), i == summit_index)
		tile.call("set_flag_marker", flagged[i] and not revealed[i] and i != summit_index)
		var reachable_hold: bool = not flag_mode and i != player_index and explored[i] and _is_adjacent(player_index, i)
		if flagged[i] or (revealed[i] and mines[i]):
			reachable_hold = false
		if i == summit_index and reached_camps.size() < camp_indices.size():
			reachable_hold = false
		var known_safe_hold: bool = revealed[i] and not mines[i]
		tile.call("set_climb_target", reachable_hold, known_safe_hold)
		tile.disabled = game_over or not explored[i]
		if revealed[i]:
			if mines[i]:
				tile.text = "✹"
				climber_markers[i].visible = false
				camp_markers[i].visible = false
				tile.modulate = Color("#ff7777")
				tile.add_theme_color_override("font_color", Color("#ffffff"))
				tile.call("set_terrain_color", Color("#642d35"))
				continue
			var clue: String = str(_count_neighbour_mines(i))
			if i == summit_index:
				clue = "⚑ " + clue
			# Oyuncunun bulunduğu kare de standart komşu mayın sayısını
			# göstermeli; çözücü ile oyuncunun gördüğü bilgiler aynı olmalı.
			tile.text = clue
			climber_markers[i].visible = false
			camp_markers[i].visible = camp_indices.has(i) and i != player_index
			camp_markers[i].call("set_reached", reached_camps.has(i))
			tile.modulate = Color("#9aa5ae")
			tile.add_theme_color_override("font_color", _clue_color(_count_neighbour_mines(i)))
			tile.call("set_terrain_color", Color("#bdc7cd"))
			if i == player_index:
				tile.call("set_terrain_color", Color("#a84b52"))
				tile.add_theme_color_override("font_color", Color("#ffffff"))
		elif camp_indices.has(i) and explored[i]:
			climber_markers[i].visible = false
			camp_markers[i].visible = true
			camp_markers[i].call("set_reached", reached_camps.has(i))
			tile.text = ""
			tile.modulate = Color("#d3b58a")
			tile.add_theme_color_override("font_color", Color("#352c22"))
			tile.call("set_terrain_color", Color("#8d7557"))
		elif i == summit_index and explored[i]:
			climber_markers[i].visible = false
			camp_markers[i].visible = false
			tile.text = "⚑"
			tile.modulate = Color("#ff9292")
			tile.add_theme_color_override("font_color", Color("#ffffff"))
			tile.call("set_terrain_color", Color("#71313a"))
		elif flagged[i] and explored[i]:
			climber_markers[i].visible = false
			tile.text = "⚑"
			tile.modulate = Color("#ff7777")
			tile.call("set_terrain_color", Color("#642d35"))
		elif explored[i]:
			climber_markers[i].visible = false
			camp_markers[i].visible = false
			tile.text = ""
			tile.modulate = Color("#aab4bd")
			tile.add_theme_color_override("font_color", Color("#d1d7dc"))
			tile.call("set_terrain_color", Color("#46515c"))
		else:
			climber_markers[i].visible = false
			camp_markers[i].visible = false
			tile.text = ""
			tile.modulate = Color("#58616b")
			tile.call("set_terrain_color", Color("#151d26"))
	_sync_climber_actor()

func _on_board_resized() -> void:
	if mountain_decor_overlay != null and is_instance_valid(mountain_decor_overlay):
		mountain_decor_overlay.position = Vector2.ZERO
		mountain_decor_overlay.size = board_grid.size
		mountain_decor_overlay.queue_redraw()
	if climber_actor != null and is_instance_valid(climber_actor):
		var actor_width: float = clampf(board_grid.size.x * 0.155, 128.0, 170.0)
		var actor_height: float = clampf(actor_width * 1.36, 174.0, 232.0)
		var actor_size := Vector2(actor_width, actor_height)
		climber_actor.custom_minimum_size = actor_size
		climber_actor.size = actor_size
	call_deferred("_sync_climber_actor")

func _tile_center(index: int) -> Vector2:
	if index < 0 or index >= tile_buttons.size():
		return Vector2.ZERO
	var tile: Control = tile_buttons[index]
	return tile.position + tile.size * 0.5

func _sync_climber_actor() -> void:
	if climber_actor == null or player_index < 0 or player_index >= tile_buttons.size():
		return
	if climber_tween != null and climber_tween.is_running():
		return
	var center: Vector2 = _tile_center(player_index)
	climber_actor.position = _climber_top_left(center)
	climber_actor.rotation = 0.0
	climber_actor.scale = Vector2.ONE
	climber_actor.visible = true
	actor_target_index = player_index
	climber_actor.call("set_climbing", false)

func _climber_top_left(center: Vector2) -> Vector2:
	return center - Vector2(climber_actor.size.x * 0.5, climber_actor.size.y * 0.82)

func _animate_climber_move(from_index: int, to_index: int, returning: bool = false) -> void:
	if climber_actor == null or from_index < 0 or to_index < 0:
		return
	if from_index >= tile_buttons.size() or to_index >= tile_buttons.size():
		return
	if climber_tween != null and climber_tween.is_running():
		climber_tween.kill()
	var camera_start_offset: float = float(board_grid.call("get_camera_offset"))
	var start: Vector2 = _tile_center(from_index)
	# Y73: faster, deliberate hand-over-hand movement instead of a long hop.
	var duration: float = 1.18 if returning else 1.08
	var camera_target_offset: float = float(board_grid.call("animate_camera_to_row", int(to_index / BOARD_SIZE), duration))
	var finish: Vector2 = _tile_center(to_index) + Vector2(0.0, camera_target_offset - camera_start_offset)
	if returning and (climb_trace.is_empty() or climb_trace[climb_trace.size() - 1] != -1):
		climb_trace.append(-1)
	if climb_trace.is_empty() or climb_trace[climb_trace.size() - 1] != to_index:
		climb_trace.append(to_index)
	if climb_trace_overlay != null:
		climb_trace_overlay.call("set_route", climb_trace, tile_buttons)
	climber_actor.position = _climber_top_left(start)
	climber_actor.visible = true
	climber_actor.call("set_climbing", true)
	# The climber first leans away from the wall, reaches upward, then pulls
	# inward onto the next hold. This keeps the puzzle destination unchanged.
	var travel: Vector2 = finish - start
	var lift: float = -maxf(30.0, absf(travel.y) * (0.58 if returning else 0.56))
	var lateral_sway: float = travel.x * 0.20
	var control: Vector2 = (start + finish) * 0.5 + Vector2(lateral_sway, lift)
	climber_tween = create_tween()
	climber_tween.set_trans(Tween.TRANS_CUBIC)
	climber_tween.set_ease(Tween.EASE_IN_OUT)
	# Give the reach-and-pull movement enough screen time to read as climbing,
	# rather than a quick hop between two logical puzzle holds.
	climber_tween.tween_method(Callable(self, "_update_climber_arc").bind(start, control, finish, camera_start_offset), 0.0, 1.0, duration)
	climber_tween.finished.connect(Callable(self, "_on_climber_tween_finished").bind(to_index))
func _update_climber_arc(progress: float, start: Vector2, control: Vector2, finish: Vector2, camera_start_offset: float) -> void:
	if climber_actor == null:
		return
	var inverse: float = 1.0 - progress
	climber_actor.call("set_climb_progress", progress)
	var center: Vector2 = inverse * inverse * start + 2.0 * inverse * progress * control + progress * progress * finish
	# Two distinct reach beats create a pull-up rhythm instead of a single hop.
	# The torso moves off the wall while reaching, then settles inward on contact.
	var travel: Vector2 = finish - start
	var reach_beat: float = absf(sin(progress * TAU))
	var pull_beat: float = sin(progress * PI)
	var grip_sway: float = sin(progress * PI) * sin(progress * TAU) * minf(10.0, absf(travel.x) * 0.14 + 4.0)
	var wall_clearance: float = pull_beat * 4.0 + reach_beat * 1.8
	center += Vector2(grip_sway, -wall_clearance)
	center.y += float(board_grid.call("get_camera_offset")) - camera_start_offset
	climber_actor.position = _climber_top_left(center)
	climber_actor.rotation = sin(progress * PI) * 0.11 - grip_sway * 0.002

func _on_climber_tween_finished(target_index: int) -> void:
	climber_tween = null
	actor_target_index = target_index
	if target_index >= 0 and target_index < tile_buttons.size():
		tile_buttons[target_index].call("play_contact_impact")
	if climber_actor != null:
		climber_actor.call("set_climbing", false)
		climber_actor.call("play_grip_settle")
		_sync_climber_actor()

func _save_progress() -> void:
	if mines.size() != BOARD_SIZE * BOARD_SIZE:
		return
	var mine_bytes := PackedByteArray()
	var revealed_bytes := PackedByteArray()
	var flagged_bytes := PackedByteArray()
	var explored_bytes := PackedByteArray()
	for i in range(mines.size()):
		mine_bytes.append(1 if mines[i] else 0)
		revealed_bytes.append(1 if revealed[i] else 0)
		flagged_bytes.append(1 if flagged[i] else 0)
		explored_bytes.append(1 if explored[i] else 0)
	Save.save_game({
		"board_size": BOARD_SIZE,
		"mine_count": mine_count_current,
		"mines": mine_bytes,
		"revealed": revealed_bytes,
		"explored": explored_bytes,
		"flagged": flagged_bytes,
		"camp_indices": camp_indices,
		"reached_camps": reached_camps,
		"climb_trace": climb_trace,
		"player_index": player_index,
		"checkpoint_index": checkpoint_index,
		"summit_index": summit_index,
		"lives": lives,
		"attempt_points": attempt_points,
		"banked_points": banked_points,
		"game_over": game_over,
		"snake_encounter_completed": snake_encounter_completed,
		"rockfall_encounter_completed": rockfall_encounter_completed,
		"ice_crevasse_encounter_completed": ice_crevasse_encounter_completed,
		"current_level_id": current_level_id,
		"completed_levels": completed_levels
	})

func _load_saved_game() -> bool:
	var data: Dictionary = Save.load_game()
	if data.is_empty() or int(data.get("board_size", 0)) != BOARD_SIZE:
		return false
	var saved_mines = data.get("mines", PackedByteArray())
	var saved_revealed = data.get("revealed", PackedByteArray())
	var saved_flagged = data.get("flagged", PackedByteArray())
	var saved_explored = data.get("explored", PackedByteArray())
	if not (saved_mines is PackedByteArray) or not (saved_revealed is PackedByteArray) or not (saved_flagged is PackedByteArray):
		return false
	if saved_mines.size() != BOARD_SIZE * BOARD_SIZE or saved_revealed.size() != BOARD_SIZE * BOARD_SIZE or saved_flagged.size() != BOARD_SIZE * BOARD_SIZE:
		return false
	var saved_mine_count: int = int(data.get("mine_count", BASE_MINE_COUNT))
	if saved_mine_count < BASE_MINE_COUNT or saved_mine_count > 12 or saved_mines.count(1) != saved_mine_count:
		return false
	mine_count_current = saved_mine_count

	mines.clear()
	revealed.clear()
	explored.clear()
	flagged.clear()
	for i in range(BOARD_SIZE * BOARD_SIZE):
		mines.append(saved_mines[i] == 1)
		revealed.append(saved_revealed[i] == 1)
		flagged.append(saved_flagged[i] == 1)
		explored.append(saved_explored is PackedByteArray and saved_explored.size() == BOARD_SIZE * BOARD_SIZE and saved_explored[i] == 1)

	camp_indices.clear()
	reached_camps.clear()
	for camp in data.get("camp_indices", []):
		camp_indices.append(int(camp))
	for camp in data.get("reached_camps", []):
		reached_camps.append(int(camp))
	climb_trace.clear()
	for trace_index in data.get("climb_trace", []):
		var safe_trace_index: int = int(trace_index)
		if safe_trace_index == -1:
			if not climb_trace.is_empty() and climb_trace[climb_trace.size() - 1] != -1:
				climb_trace.append(-1)
		elif safe_trace_index >= 0 and safe_trace_index < BOARD_SIZE * BOARD_SIZE and revealed[safe_trace_index] and not mines[safe_trace_index]:
			if climb_trace.is_empty() or climb_trace[climb_trace.size() - 1] != safe_trace_index:
				climb_trace.append(safe_trace_index)

	var saved_level_id: int = int(data.get("current_level_id", 0))
	if saved_level_id < 0 or saved_level_id >= Progression.TOTAL_LEVELS:
		return false
	var safe_completed_levels: Array[int] = Progression.sanitize_completed_levels(data.get("completed_levels", []))
	if not Progression.is_level_unlocked(saved_level_id, safe_completed_levels):
		return false
	current_level_id = saved_level_id
	player_index = int(data.get("player_index", -1))
	checkpoint_index = int(data.get("checkpoint_index", -1))
	summit_index = int(data.get("summit_index", -1))
	var level_lives: int = _get_lives_for_level(current_level_id)
	lives = clampi(int(data.get("lives", level_lives)), 1, level_lives)
	attempt_points = maxi(0, int(data.get("attempt_points", 0)))
	banked_points = maxi(0, int(data.get("banked_points", 0)))
	game_over = bool(data.get("game_over", false))
	snake_encounter_completed = bool(data.get("snake_encounter_completed", false))
	rockfall_encounter_completed = bool(data.get("rockfall_encounter_completed", false))
	ice_crevasse_encounter_completed = bool(data.get("ice_crevasse_encounter_completed", false))
	completed_levels = safe_completed_levels
	if player_index < 0 or player_index >= BOARD_SIZE * BOARD_SIZE or checkpoint_index < 0 or checkpoint_index >= BOARD_SIZE * BOARD_SIZE or summit_index < 0 or summit_index >= BOARD_SIZE * BOARD_SIZE:
		return false
	if climb_trace.is_empty():
		climb_trace.append(player_index)
	if not explored.has(true):
		_mark_explored_around_player()
	flag_mode = false
	level_label.text = "YaPaYCiN sunar  |  " + Progression.get_level_display(current_level_id)
	mountain_background.call("set_mountain_style", Progression.get_mountain_index(current_level_id))
	if mountain_decor_overlay != null:
		mountain_decor_overlay.call("set_mountain_style", Progression.get_mountain_index(current_level_id))
	for i in range(tile_buttons.size()):
		tile_buttons[i].call("set_mountain_style", Progression.get_mountain_index(current_level_id), i)
	mode_button.text = "BAYRAK"
	status_label.text = "Kayıtlı tırmanışın geri yüklendi."
	_refresh_header()
	_refresh_board()
	return true

func _clue_color(count: int) -> Color:
	match count:
		0:
			return Color("#52606d")
		1:
			return Color("#1769aa")
		2:
			return Color("#147d64")
		3:
			return Color("#b85c20")
		_:
			return Color("#a32636")
