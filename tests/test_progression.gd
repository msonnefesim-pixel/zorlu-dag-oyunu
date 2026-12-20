extends SceneTree

const Progression = preload("res://scripts/progression.gd")

func _initialize() -> void:
	var completed: Array[int] = []
	assert(Progression.TOTAL_LEVELS == 40, "Toplam 40 seviye olmalı.")
	assert(Progression.MOUNTAIN_NAMES.size() == 4, "Dört dağ olmalı.")
	assert(Progression.get_lives_for_mountain(0) == 3, "Kayalık Dağ 3 can vermeli.")
	assert(Progression.get_lives_for_mountain(1) == 3, "Uçurum Dağı 3 can vermeli.")
	assert(Progression.get_lives_for_mountain(2) == 2, "Karlı Dağ 2 can vermeli.")
	assert(Progression.get_lives_for_mountain(3) == 2, "Buz Dağı 2 can vermeli.")
	assert(Progression.get_lives_for_mountain(-1) == 0, "Geçersiz dağ can vermemeli.")
	assert(Progression.get_lives_for_mountain(4) == 0, "Olmayan dağ can vermemeli.")
	assert(Progression.get_lives_for_level(0) == 3, "İlk seviye 3 can vermeli.")
	assert(Progression.get_lives_for_level(9) == 3, "İlk dağın son seviyesi 3 can vermeli.")
	assert(Progression.get_lives_for_level(10) == 3, "İkinci dağın ilk seviyesi 3 can vermeli.")
	assert(Progression.get_lives_for_level(19) == 3, "İkinci dağın son seviyesi 3 can vermeli.")
	assert(Progression.get_lives_for_level(20) == 2, "Üçüncü dağın ilk seviyesi 2 can vermeli.")
	assert(Progression.get_lives_for_level(30) == 2, "Dördüncü dağın ilk seviyesi 2 can vermeli.")
	assert(Progression.get_lives_for_level(39) == 2, "Son seviye 2 can vermeli.")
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
	assert(Progression.get_mountain_completion_count(completed, 0) == 10, "İlk dağın ilerlemesi 10/10 olmalı.")
	assert(Progression.get_mountain_completion_count([], 2) == 0, "Yeni dağın ilerlemesi sıfır olmalı.")
	assert(Progression.get_mountain_completion_count(completed, 3) == 10, "Son dağda 10 seviye tamamlanmalı.")
	print("BAŞARILI: 4 dağ, 40 seviye, kilit açma ve tamamlanma sırası test edildi.")
	quit(0)
