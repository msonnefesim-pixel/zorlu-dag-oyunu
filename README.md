# ZORLU DAĞ – TOUGH MOUNTAIN
**YaPaYCiN sunar**

Android için tek oyunculu, çevrimdışı mantık ve keşif oyunu.

## Tasarım hedefleri
- Dört dağ, toplam 40 seviye.
- İlk prototip: 7×7 kare, 7 mayın.
- İlk başlangıç karesi güvenlidir.
- Sekiz komşu karedeki mayın sayısı ipucu verir.
- Oyuncu yalnızca bulunduğu karenin sekiz komşusuna ilerleyebilir.
- Bayrak modu, iki can ve puan sistemi.
- Her denemede yeni harita; mantık motorunun tahmin yapmadan çözebildiği haritalar kabul edilir.
- Oyun cihaz üzerinde çalışacak; çevrimiçi servis veya ücretli API kullanılmayacak.

## Kod yapısı
- `project.godot`: Godot proje ayarları.
- `scenes/main.tscn`: Ana oyun sahnesi.
- `scripts/main.gd`: İlk oynanabilir 7×7 arayüz prototipi.
- `scripts/board_generator.gd`: Rastgele mayın haritası üretimi ve çözülebilir harita seçimi.
- `scripts/logic_solver.gd`: Kesin çıkarımlarla çalışan, tahmin yapmayan mantık çözücüsü.
- `tests/test_generator.gd`: Harita üreticisi için otomatik test.

## Mevcut prototip sınırları
Bu henüz nihai oyun değildir. Kamp/checkpoint ve can kaybı kuralları, sis ve görüş alanı, gerçek tırmanış rotası, kalıcı kayıt, 3B dağ dünyası, sesler ve Android APK dışa aktarma sonraki aşamalardır. Godot editöründe veya CI üzerinde derleme/test sonucu alınmadan prototipin hatasız olduğu iddia edilmez.

## Godot
Godot 4.x ile açılacak proje. Ana sahne: `res://scenes/main.tscn`.
