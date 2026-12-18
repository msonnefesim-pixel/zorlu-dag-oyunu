# ZORLU DAĞ – TOUGH MOUNTAIN
**YaPaYCiN sunar**

Android için tek oyunculu, çevrimdışı mantık ve keşif oyunu.

## Proje durumu

Bu depo, oyunun erken oynanabilir 7×7 prototipini ve temel ilerleme motorunu içerir. Godot 4.4.1 ile otomatik doğrulama çalışır. Android debug APK üretim hattı kurulmuştur; son başarılı paket Actions içindeki **ZORLU-DAG-Android-Debug** artifact'idir.

## Şu anda kodda bulunanlar

- 7×7 tahta ve 7 mayın.
- İlk kare güvenli.
- Sekiz komşudaki mayın sayısı ipucu.
- Bayrak modu; yanlış bayrağa ceza yok.
- Tahmin yapmadan çözülebilen harita doğrulaması.
- Her yeni denemede farklı güvenli ana rota.
- İlk bölüm için iki güvenli kamp ve zirve noktası.
- İki can; iki can bitince son kamp noktasına dönüş.
- Yalnızca mevcut denemede kazanılan puanın yarısı kaybedilir.
- Cihazda sürümlü yerel kayıt; harita, sis keşfi ve oyuncu konumu korunur.
- Oyuncunun çevresindeki iki karelik keşif alanı; keşfedilen bölgeler kalıcı olarak açık kalır.
- Dört dağ / 40 seviye ilerleme modeli ve seviye kilidi açma.
- Ana menüden dört dağ seçimine, oradan 10 seviyelik dağ rotasına geçiş.
- Tamamlanan seviyeler yeniden oynanabilir; kilitli dağ ve seviyeler seçilemez.
- Yatay telefon ekranlarına uyarlanmış 7×7 prototip arayüzü.

## Henüz yapılacaklar

- İzometrik 3B dağ dünya haritası ve görsel rota/harita sanat çalışması.
- Gerçek tırmanıcı ve kamp animasyonları.
- İzometrik 3B dağ ortamı.
- Başarımlar, gizli başarımlar, karakter ve kozmetik sistemi.
- Ses efektleri, ayarlar ve erişilebilirlik.
- Gerçek Android cihazında dokunmatik kullanım ve performans testi.
- Google Play için üretim imzası, gizlilik ve yayın kontrolleri.

## Kod yapısı

- `project.godot`: Godot ve Android ayarları.
- `scenes/main.tscn`: Ana oyun sahnesi.
- `scripts/main.gd`: Oynanabilir 7×7 prototip ve oyun döngüsü.
- `scripts/board_generator.gd`: Rastgele harita, değişken güvenli rota ve kamp üretimi.
- `scripts/logic_solver.gd`: Kesin çıkarımlarla çalışan mantık çözücüsü.
- `scripts/local_save.gd`: Cihaz içi yerel kayıt.
- `scripts/progression.gd`: Dört dağ ve 40 seviye ilerleme/kilit sistemi.
- `tests/`: Harita, kayıt ve ilerleme otomatik testleri.
- `docs/DEVELOPMENT_ROADMAP.md`: Tam geliştirme yol haritası.

## Otomatik kontroller ve Android test paketi

[GitHub Actions](https://github.com/msonnefesim-pixel/zorlu-dag-oyunu/actions) sayfasında:

1. **Godot validation** iş akışı; proje açılışını, 7×7 harita testlerini, yerel kayıt testlerini, 40 seviye ilerleme testlerini ve ana sahnenin açılmasını kontrol eder.
2. **Android debug APK** iş akışı; Android test APK'sını üretir.
3. **Web game deploy** iş akışı; Godot Web sürümünü üretir ve GitHub Pages'e yayınlar. Chrome üzerinden açılabilir; PWA kurulumu desteklenir.
4. Başarılı Android iş akışında **Artifacts** bölümünden `ZORLU-DAG-Android-Debug` paketini indir.

Bu debug APK yalnızca test içindir; Google Play'e yüklenmeye hazır üretim paketi değildir.

## Değişmez ürün kuralları

- Tek oyunculu ve çevrimdışı.
- Oyun kayıtları cihazda tutulur.
- Ücretli API, sunucu, bulut aboneliği veya zorunlu satın alma yoktur.
- Gerçek para ile oyun içi güç/avantaj satılmaz.
- Bir derleme veya test çalıştırılmadan başarılı olduğu söylenmez.

## Godot

Godot 4.4.1 ile açılacak proje. Ana sahne: `res://scenes/main.tscn`.
