extends SceneTree

const Progression = preload("res://scripts/progression.gd")

func _initialize() -> void:
	var completed: Array[int] = []
	assert(Progression.TOTAL_LEVELS == 40, "Toplam 40 seviye olmalı.")
	assert(Progression.MOUNTAIN_NAMES.size() == 4, "Dört dağ olmalı.")
	assert(Progression.is_level_unlocked(0, completed), "İlk seviye açık olmalı.")
	assert(not Progression.is_level_unlocked(1, completed), "İkinci seviye kilitli olmalı.")

	completed = Progression.complete_level(completed, 0)
	assert(completed.has(0), "İlk seviye tamamlandı olarak kaydedilmeli.")
	assert(Progression.is_level_unlocked(1, completed), "İlk seviye sonrası ikinci seviye açılmalı.")
	assert(Progression.get_next_unlocked_level(completed) == 1, "Sıradaki seviye 2 olmalı.")

	for level_id in range(1, 10):
		completed = Progression.complete_level(completed, level_id)
	assert(Progression.get_mountain_completion_count(completed, 0) == 10, "İlk dağda 10 seviye tamamlanmalı.")
	assert(Progression.is_level_unlocked(10, completed), "İlk dağ tamamlanınca ikinci dağ açılmalı.")
	assert(Progression.get_level_display(10) == "Uçurum Dağı • SEVİYE 1", "İkinci dağın ilk seviyesi doğru adlandırılmalı.")

	for level_id in range(10, Progression.TOTAL_LEVELS):
		completed = Progression.complete_level(completed, level_id)
	assert(completed.size() == 40, "Tüm 40 seviye kaydedilmeli.")
	assert(Progression.get_next_unlocked_level(completed) == -1, "Tüm seviyeler bitince sıradaki seviye olmamalı.")
	assert(Progression.get_mountain_completion_count(completed, 3) == 10, "Son dağda 10 seviye tamamlanmalı.")
	print("BAŞARILI: 4 dağ, 40 seviye, kilit açma ve tamamlanma sırası test edildi.")
	quit(0)
