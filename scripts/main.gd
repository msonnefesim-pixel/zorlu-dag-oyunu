extends Control

const BOARD_SIZE: int = 7
const MINE_COUNT: int = 7

var mines: Array[bool] = []
var revealed: Array[bool] = []
var flagged: Array[bool] = []
var first_move: bool = true
var flag_mode: bool = false
var lives: int = 2
var points: int = 0
var game_over: bool = false

var board_grid: GridContainer
var status_label: Label
var lives_label: Label
var points_label: Label
var mode_button: Button
var tile_buttons: Array[Button] = []

func _ready() -> void:
	_build_interface()
	_new_attempt()

func _build_interface() -> void:
	var background := ColorRect.new()
	background.color = Color("#10151c")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	margin.add_child(layout)

	var title := Label.new()
	title.text = "ZORLU DAĞ  •  TOUGH MOUNTAIN"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 25)
	title.add_theme_color_override("font_color", Color("#f1f3f5"))
	layout.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "YaPaYCiN sunar  |  KAYALIK DAĞ • SEVİYE 1"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 14)
	subtitle.add_theme_color_override("font_color", Color("#c65a60"))
	layout.add_child(subtitle)

	var info := HBoxContainer.new()
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.add_theme_constant_override("separation", 28)
	layout.add_child(info)

	status_label = _make_label("İlk güvenli adımını seç.", 16)
	info.add_child(status_label)
	lives_label = _make_label("Can: 2", 16)
	info.add_child(lives_label)
	points_label = _make_label("Puan: 0", 16)
	info.add_child(points_label)

	board_grid = GridContainer.new()
	board_grid.columns = BOARD_SIZE
	board_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	board_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board_grid.add_theme_constant_override("h_separation", 5)
	board_grid.add_theme_constant_override("v_separation", 5)
	layout.add_child(board_grid)

	for i in range(BOARD_SIZE * BOARD_SIZE):
		var tile := Button.new()
		tile.custom_minimum_size = Vector2(54, 48)
		tile.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		tile.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		tile.add_theme_font_size_override("font_size", 19)
		tile.add_theme_color_override("font_color", Color("#f4f4f4"))
		tile.add_theme_color_override("font_hover_color", Color("#ffffff"))
		tile.pressed.connect(_on_tile_pressed.bind(i))
		board_grid.add_child(tile)
		tile_buttons.append(tile)

	var controls := HBoxContainer.new()
	controls.alignment = BoxContainer.ALIGNMENT_CENTER
	controls.add_theme_constant_override("separation", 12)
	layout.add_child(controls)

	mode_button = Button.new()
	mode_button.text = "Bayrak: Kapalı"
	mode_button.custom_minimum_size = Vector2(170, 46)
	mode_button.pressed.connect(_toggle_flag_mode)
	controls.add_child(mode_button)

	var restart_button := Button.new()
	restart_button.text = "Yeni Deneme"
	restart_button.custom_minimum_size = Vector2(170, 46)
	restart_button.pressed.connect(_new_attempt)
	controls.add_child(restart_button)

	var note := Label.new()
	note.text = "Komşu 8 karedeki mayın sayısı, açılan güvenli karede görünür."
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_font_size_override("font_size", 12)
	note.add_theme_color_override("font_color", Color("#aab2bd"))
	layout.add_child(note)

func _make_label(value: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("#f0f0f0"))
	return label

func _new_attempt() -> void:
	mines.clear()
	revealed.clear()
	flagged.clear()
	for i in range(BOARD_SIZE * BOARD_SIZE):
		mines.append(false)
		revealed.append(false)
		flagged.append(false)
	first_move = true
	flag_mode = false
	lives = 2
	points = 0
	game_over = false
	status_label.text = "İlk güvenli adımını seç."
	_refresh_header()
	_refresh_board()

func _toggle_flag_mode() -> void:
	if game_over:
		return
	flag_mode = not flag_mode
	mode_button.text = "Bayrak: " + ("Açık" if flag_mode else "Kapalı")

func _on_tile_pressed(index: int) -> void:
	if game_over or revealed[index]:
		return
	if flag_mode:
		flagged[index] = not flagged[index]
		_refresh_board()
		return
	if flagged[index]:
		status_label.text = "Önce bayrağı kaldır."
		return
	if first_move:
		_generate_mines(index)
		first_move = false
	if mines[index]:
		lives -= 1
		if lives <= 0:
			game_over = true
			status_label.text = "Tırmanış sona erdi. Yeni deneme başlatabilirsin."
		else:
			status_label.text = "Mayın! Bir can kaybettin. Dikkatli ilerle."
	else:
		revealed[index] = true
		points += 10
		var clue := _count_neighbour_mines(index)
		status_label.text = "Güvenli kare! Komşu mayın sayısı: %d" % clue
	_refresh_header()
	_refresh_board()

func _generate_mines(safe_index: int) -> void:
	var candidates: Array[int] = []
	for i in range(BOARD_SIZE * BOARD_SIZE):
		if i != safe_index:
			candidates.append(i)
	candidates.shuffle()
	for i in range(MINE_COUNT):
		mines[candidates[i]] = true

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

func _refresh_header() -> void:
	lives_label.text = "Can: %d" % lives
	points_label.text = "Puan: %d" % points

func _refresh_board() -> void:
	for i in range(tile_buttons.size()):
		var tile: Button = tile_buttons[i]
		tile.disabled = game_over or revealed[i]
		if revealed[i]:
			tile.text = str(_count_neighbour_mines(i))
			tile.modulate = Color("#9aa5ae")
			tile.add_theme_color_override("font_color", Color("#17202a"))
			tile.add_theme_stylebox_override("normal", _tile_style(Color("#bdc7cd")))
		elif flagged[i]:
			tile.text = "⚑"
			tile.modulate = Color("#ff7777")
			tile.add_theme_stylebox_override("normal", _tile_style(Color("#642d35")))
		else:
			tile.text = ""
			tile.modulate = Color.WHITE
			tile.add_theme_stylebox_override("normal", _tile_style(Color("#343e49")))

func _tile_style(fill: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.corner_radius_top_left = 5
	style.corner_radius_top_right = 5
	style.corner_radius_bottom_left = 5
	style.corner_radius_bottom_right = 5
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.border_color = Color("#596572")
	return style
