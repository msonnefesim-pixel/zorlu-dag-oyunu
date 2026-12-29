extends Control

var route_indices: Array[int] = []
var tile_nodes: Array = []
var anchor_cache: Array[Vector2] = []
var rope_time: float = 0.0
var redraw_accumulator: float = 0.0
const ROPE_REDRAW_INTERVAL: float = 1.0 / 30.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	set_process(true)
	queue_redraw()

func set_route(route: Array, tiles: Array) -> void:
	route_indices.clear()
	for index in route:
		var safe_index: int = int(index)
		if safe_index == -1:
			if not route_indices.is_empty() and route_indices[route_indices.size() - 1] != -1:
				route_indices.append(-1)
		elif safe_index >= 0 and safe_index < tiles.size():
			if route_indices.is_empty() or route_indices[route_indices.size() - 1] != safe_index:
				route_indices.append(safe_index)
	tile_nodes = tiles
	anchor_cache.clear()
	queue_redraw()

func _process(delta: float) -> void:
	rope_time = fmod(rope_time + delta, TAU * 8.0)
	redraw_accumulator += delta
	if redraw_accumulator < ROPE_REDRAW_INTERVAL:
		return
	redraw_accumulator = fmod(redraw_accumulator, ROPE_REDRAW_INTERVAL)
	var current := _get_anchor_positions()
	if current.size() != anchor_cache.size():
		anchor_cache = current
		queue_redraw()
		return
	for i in range(current.size()):
		if current[i].distance_to(anchor_cache[i]) > 0.35:
			anchor_cache = current
			queue_redraw()
			return
	# Subtle cable vibration remains visible even when the camera is still.
	queue_redraw()

func _get_anchor_positions() -> Array[Vector2]:
	var result: Array[Vector2] = []
	for index in route_indices:
		if index == -1:
			result.append(Vector2(-1.0, -1.0))
		elif index >= 0 and index < tile_nodes.size():
			var tile := tile_nodes[index] as Control
			if is_instance_valid(tile):
				result.append(tile.position + tile.size * 0.5)
	return result

func _draw() -> void:
	var anchors := _get_anchor_positions()
	var segment := PackedVector2Array()
	var segment_id: int = 0
	for anchor in anchors:
		if anchor.x < 0.0:
			_draw_rope_segment(segment, segment_id)
			segment = PackedVector2Array()
			segment_id += 1
		else:
			segment.append(anchor)
	_draw_rope_segment(segment, segment_id)

func _draw_rope_segment(anchors: PackedVector2Array, segment_id: int) -> void:
	if anchors.size() < 2:
		return
	var rope_path := PackedVector2Array()
	for part in range(anchors.size() - 1):
		var start: Vector2 = anchors[part]
		var finish: Vector2 = anchors[part + 1]
		var length: float = start.distance_to(finish)
		var sag: float = sin(rope_time * 1.7 + float(segment_id) * 0.8 + float(part) * 0.55) * 1.1
		var control: Vector2 = (start + finish) * 0.5 + Vector2(0.0, minf(7.0, length * 0.06) + sag)
		for sample in range(6):
			var t: float = float(sample) / 5.0
			var inverse: float = 1.0 - t
			var point: Vector2 = inverse * inverse * start + 2.0 * inverse * t * control + t * t * finish
			if rope_path.is_empty() or sample > 0:
				rope_path.append(point)
	if rope_path.size() >= 2:
		draw_polyline(rope_path, Color("#071018", 0.80), 5.8, true)
		draw_polyline(rope_path, Color("#b9a17c", 0.96), 3.1, true)
		draw_polyline(rope_path, Color("#f1dfbd", 0.82), 0.9, true)
	for anchor in anchors:
		draw_circle(anchor, 4.2, Color("#101820", 0.96))
		draw_circle(anchor, 2.7, Color("#b8a17d", 1.0))
		draw_circle(anchor + Vector2(-0.6, -0.7), 0.8, Color("#f6e6c7", 0.94))
