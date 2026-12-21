extends SceneTree

const SnakeEncounter = preload("res://scripts/snake_encounter.gd")
const RockfallEncounter = preload("res://scripts/rockfall_encounter.gd")

func _initialize() -> void:
	await _test_snake_logic()
	await _test_rockfall_logic()
	print("BAŞARILI: Yılan ve kaya düşmesi karşılaşmalarında doğru seçim, başarısız seçim ve çift dokunma koruması doğrulandı.")
	quit(0)

func _test_snake_logic() -> void:
	var orders: Array = [
		[0, 1, 2], [0, 2, 1], [1, 0, 2],
		[1, 2, 0], [2, 0, 1], [2, 1, 0]
	]
	for order in orders:
		var encounter = SnakeEncounter.new()
		encounter.set("lane_order", order.duplicate())
		encounter.set("safe_lane", int(order[2]))
		root.add_child(encounter)
		await process_frame
		for lane in range(3):
			var truths: Array = encounter.call("_claim_truths_for_lane", lane)
			var truth_count: int = 0
			for truth in truths:
				if truth:
					truth_count += 1
			var expected_truth_count: int = 2
			if lane == int(order[2]):
				expected_truth_count = 1
			assert(truth_count == expected_truth_count, "Yılan yazıları her permütasyonda tek güvenli geçidi mantıksal olarak göstermeli.")
		var outcomes: Array[bool] = []
		encounter.resolved.connect(func(success: bool, _message: String) -> void:
			outcomes.append(success)
		)
		encounter.call("_choose", int(order[2]))
		encounter.call("_choose", int(order[0]))
		assert(outcomes.size() == 1 and outcomes[0], "Yılan karşılaşması doğru seçimde yalnızca bir kez başarılı sonuç vermeli.")
		encounter.queue_free()
		await process_frame

	var failed = SnakeEncounter.new()
	failed.set("safe_lane", 2)
	root.add_child(failed)
	await process_frame
	var failed_outcomes: Array[bool] = []
	failed.resolved.connect(func(success: bool, _message: String) -> void:
		failed_outcomes.append(success)
	)
	failed.call("_choose", 0)
	assert(failed_outcomes.size() == 1 and not failed_outcomes[0], "Yanlış yılan geçidi başarısız sonuç vermeli.")
	failed.queue_free()
	await process_frame

func _test_rockfall_logic() -> void:
	for seed_value in range(3):
		var encounter = RockfallEncounter.new()
		encounter.call("set_scenario", seed_value)
		root.add_child(encounter)
		await process_frame
		var safe_lane: int = int(encounter.get("safe_lane"))
		assert(safe_lane == (2 - seed_value), "Kaya düşmesi senaryosu üç güvenli geçidin tamamını üretmeli.")
		var outcomes: Array[bool] = []
		encounter.resolved.connect(func(success: bool, _message: String) -> void:
			outcomes.append(success)
		)
		encounter.call("_choose", safe_lane)
		encounter.call("_choose", (safe_lane + 1) % 3)
		assert(outcomes.size() == 1 and outcomes[0], "Kaya düşmesinde doğru sığınak yalnızca bir kez başarılı sonuç vermeli.")
		encounter.queue_free()
		await process_frame

	var failed = RockfallEncounter.new()
	failed.call("set_scenario", 0)
	root.add_child(failed)
	await process_frame
	var failed_lane: int = (int(failed.get("safe_lane")) + 1) % 3
	var failed_outcomes: Array[bool] = []
	failed.resolved.connect(func(success: bool, _message: String) -> void:
		failed_outcomes.append(success)
	)
	failed.call("_choose", failed_lane)
	assert(failed_outcomes.size() == 1 and not failed_outcomes[0], "Yanlış kaya sığınağı başarısız sonuç vermeli.")
	failed.queue_free()
	await process_frame
