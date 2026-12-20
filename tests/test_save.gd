extends SceneTree

const Save = preload("res://scripts/local_save.gd")

func _initialize() -> void:
	var payload: Dictionary = {
		"player_index": 31,
		"attempt_points": 120,
		"mines": PackedByteArray([0, 1, 0, 1]),
		"reached_camps": [31, 17]
	}
	assert(Save.save_game(payload), "Yerel kayıt yazılamadı.")
	var loaded: Dictionary = Save.load_game()
	assert(not loaded.is_empty(), "Yerel kayıt geri okunamadı.")
	assert(int(loaded.get("player_index", -1)) == 31, "Oyuncu konumu korunmadı.")
	assert(int(loaded.get("attempt_points", -1)) == 120, "Deneme puanı korunmadı.")
	assert(loaded.get("mines", PackedByteArray()) == payload["mines"], "Mayın haritası korunmadı.")
	assert(loaded.get("reached_camps", []) == payload["reached_camps"], "Kamp kayıtları korunmadı.")
	# Gelecek veya eski kayıt sürümleri sessizce reddedilmeli.
	var unsupported := ConfigFile.new()
	unsupported.set_value("meta", "version", 999)
	assert(unsupported.save(Save.SAVE_PATH) == OK, "Uyumsuz sürüm test kaydı yazılamadı.")
	assert(Save.load_game().is_empty(), "Desteklenmeyen kayıt sürümü yüklenmemeli.")
	# Bozuk yapılandırma dosyası oyunu çökertmeden boş kayıt olarak ele alınmalı.
	var broken := FileAccess.open(Save.SAVE_PATH, FileAccess.WRITE)
	assert(broken != null, "Bozuk kayıt test dosyası açılamadı.")
	broken.store_string("[meta\\nversion=not-a-number\\n[game")
	broken.close()
	assert(Save.load_game().is_empty(), "Bozuk kayıt dosyası boş sonuçla güvenli biçimde reddedilmeli.")
	assert(Save.clear_save(), "Test kaydı temizlenemedi.")
	print("BAŞARILI: Yerel kayıt yazma, okuma ve temizleme test edildi.")
	quit(0)
