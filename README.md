# ZORLU DAĞ – TOUGH MOUNTAIN
**YaPaYCiN sunar**

Android ve web için tek oyunculu, çevrimdışı mantık ve keşif oyunu.

## Mevcut oyun özellikleri

- 7×7 tahta ve 7 mayın; ilk kare güvenlidir.
- Sekiz komşudaki mayın sayısı ipucu olarak gösterilir.
- Bayrak modu ve canlı bayrak sayacı.
- Tahmin gerektirmeyen, çözülebilir harita üretimi.
- Her denemede değişen güvenli tırmanış rotası.
- Oyuncu yalnızca bir üst sıradaki komşu kareye ilerler.
- Sis sistemi: oyuncunun çevresindeki alan keşfedilir ve keşif kalıcıdır.
- İki kamp kontrol noktası; kamp ilerlemeyi güvenceye alır.
- Mayına basınca bir can kaybedilir; aynı patlamış mayın tekrar can götürmez.
- Canlar biterse son kampa dönülür, dağın can hakkı yenilenir ve yalnızca o denemenin puanının yarısı kaybedilir.
- Dört dağ ve 40 seviye: Kayalık, Uçurum, Karlı ve Buz Dağı.
- İlk iki dağda 3, son iki dağda 2 can.
- Seviye kilitleri, zirve tamamlama ve sonraki seviyeye geçiş.
- Cihazda tutulan yerel kayıt; tahta, sis, bayraklar, oyuncu konumu, can ve puanlar korunur.
- Ana menü, dağ seçimi, seviye seçimi ve oyun içi rehber.
- Yerel başarımlar ve koşulları tamamlanana kadar gizli tutulan iki özel başarım.
- Eski v1 kayıtlarını kaybetmeden açan v2 kayıt uyumluluğu.
- Yerel istatistikler: tamamlanan seviyeler, dağ ilerlemesi ve biriken puan.
- İlk açılışta oyun rehberi gösterilir; rehbere oyun içinden her zaman ulaşılabilir.
- Web sürümü Chrome üzerinden oynanabilir; Android debug APK otomatik üretilir.

## Geliştirme aşamasında

- İzometrik dağ dünya haritası ve daha zengin dağ ortamları.
- Tırmanıcı ve kamp animasyonları, çevre efektleri.
- Başarım açılışlarına özel kozmetik/oyun içi ödül sunumu.
- Karakter görünümü ve kozmetik sistemi.
- Ses efektleri, ayarlar ve erişilebilirlik.
- Telefon ekranlarında kapsamlı okunabilirlik ve dokunmatik düzen iyileştirmesi.
- Gerçek Android cihazında son performans ve dokunmatik testleri.
- Google Play için üretim imzası, gizlilik ve yayın kontrolleri.

## Kod yapısı

- `project.godot`: Godot ve Android ayarları.
- `scenes/`: Ana menü, dağ/seviye seçimi ve oyun sahneleri.
- `scripts/main.gd`: Oynanabilir 7×7 oyun döngüsü.
- `scripts/board_generator.gd`: Rastgele harita, güvenli rota ve kamp üretimi.
- `scripts/logic_solver.gd`: Mantıksal çözülebilirlik doğrulaması.
- `scripts/local_save.gd`: Cihaz içi yerel kayıt ve eski sürüm uyumluluğu.
- `scripts/progression.gd`: Dört dağ ve 40 seviye ilerleme sistemi.
- `tests/`: Harita, kayıt, sis, gezinme, ilerleme ve oyun döngüsü testleri.
- `docs/DEVELOPMENT_ROADMAP.md`: Geliştirme yol haritası.

## Otomatik kontroller ve test paketleri

[GitHub Actions](https://github.com/msonnefesim-pixel/zorlu-dag-oyunu/actions) sayfasında üç iş akışı bulunur:

1. **Godot validation:** Proje açılışını ve otomatik oyun testlerini çalıştırır.
2. **Android debug APK:** Android test paketini üretir.
3. **Web game deploy:** Web sürümünü GitHub Pages'e yayınlar.

- [Oyunu tarayıcıda aç](https://msonnefesim-pixel.github.io/zorlu-dag-oyunu/)
- [GitHub Actions sonuçları](https://github.com/msonnefesim-pixel/zorlu-dag-oyunu/actions)

Android debug APK test içindir; Google Play'e yüklenmeye hazır üretim paketi değildir.

## Değişmez ürün kuralları

- Tek oyunculu ve çevrimdışı.
- Oyun kayıtları cihazda tutulur.
- Ücretli API, sunucu, bulut aboneliği veya zorunlu satın alma yoktur.
- Gerçek para ile oyun içi güç/avantaj satılmaz.
- Kozmetik/satın alma fikirleri oyunun temel geliştirmesi tamamlandıktan sonra ele alınır.
- Bir derleme veya test çalıştırılmadan başarılı olduğu söylenmez.

## Godot

Godot 4.4.1 ile açılır. Ana sahne: `res://scenes/main.tscn`.
