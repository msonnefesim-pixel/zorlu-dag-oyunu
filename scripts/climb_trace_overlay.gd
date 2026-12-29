extends Control

var route_indices: Array[int] = []
var tile_nodes: Array = []

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	queue_redraw()

func set_route(route: Array, tiles: Array) -> void:
	route_indices.clear()
	for index in route:
		var safe_index: int = int(index)
		if safe_index >= 0 and safe_index < tiles.size():
			if route_indices.is_empty() or route_indices[route_indices.size() - 1] != safe_index:
				route_indices.append(safe_index)
	tile_nodes = tiles
	queue_redraw()

func _draw() -> void:
	if route_indices.size() < 2:
		return
	var rope_path := PackedVector2Array()
	var anchors := PackedVector2Array()
	for index in route_indices:
		if index >= tile_nodes.size():
			continue
		var tile := tile_nodes[index] as Control
		if not is_instance_valid(tile):
			continue
		anchors.append(tile.position + tile.size * 0.5)
	for segment in range(anchors.size() - 1):
		var start: Vector2 = anchors[segment]
		var finish: Vector2 = anchors[segment + 1]
		var control: Vector2 = (start + finish) * 0.5 + Vector2(0.0, minf(7.0, start.distance_to(finish) * 0.06))
		for sample in range(6):
			var t: float = float(sample) / 5.0
			var inverse: float = 1.0 - t
			var point: Vector2 = inverse * inverse * start + 2.0 * inverse * t * control + t * t * finish
			if rope_path.is_empty() or sample > 0:
				rope_path.append(point)
	if rope_path.size() >= 2:
		draw_polyline(rope_path, Color("#071018", 0.78), 5.8, true)
		draw_polyline(rope_path, Color("#b9a17c", 0.94), 3.1, true)
		draw_polyline(rope_path, Color("#f1dfbd", 0.82), 0.9, true)
	for anchor in anchors:
		draw_circle(anchor, 4.2, Color("#101820", 0.94))
		draw_circle(anchor, 2.7, Color("#b8a17d", 0.98))
		draw_circle(anchor + Vector2(-0.6, -0.7), 0.8, Color("#f6e6c7", 0.92))
