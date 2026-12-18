# ZORLU DAĞ – Geliştirme Yol Haritası

Bu dosya tamamlanan kod ile henüz tasarım/plan aşamasındaki özellikleri birbirinden ayırır.

## Aşama 1 — 7×7 mantık prototipi
- [x] 7×7 temel tahta arayüzü
- [x] Yedi mayın ve ilk başlangıç karesinin güvenli olması
- [x] Sekiz komşu kare ipucu
- [x] Bayrak modu
- [x] İki canlık temel sayaç
- [x] Rastgele harita üreticisi
- [x] Tahmin yapmadan çıkarım yapan ilk mantık çözücüsü
- [x] Otomatik harita testi dosyası
- [ ] Godot üzerinde gerçek derleme ve test sonucu (GitHub Actions iş akışı eklendi; henüz çalıştığı doğrulanmadı)

## Aşama 2 — Doğru parkur ve oyun döngüsü
- [ ] Harita üreticisinin güvenli ve fiziksel olarak yürünebilir rota üretmesi
- [ ] Oyuncunun yalnızca kesin güvenli olduğu kanıtlanan komşu karelere ilerleyebilmesi
- [x] İlk 7×7 bölüm için iki sabit güvenli kamp konumu
- [x] Son kampı checkpoint olarak kaydetme ve cihazda sürümlü yerel kayıt
- [x] İki can bitince son kampta iki canla devam etme ve deneme puanının yarısını kaybetme
- [ ] Kamp/ölüm akışının Godot üzerinde çalıştırılarak doğrulanması
- [ ] İkinci can kaybında son kampta yeniden doğma
- [ ] Yalnızca o denemede kazanılan puanların yarısının kaybı
- [ ] Zirve hedefi ve seviye tamamlama
- [x] Temel cihaz içi kayıt ve kayıt sürümü kontrolü
- [ ] Kayıt bozulması ve sürüm yükseltme senaryolarının cihazda doğrulanması

## Aşama 3 — İçerik ve ilerleme
- [x] Dört dağ ve 40 seviye için ilerleme/kilit açma veri modeli
- [x] Seviye tamamlanınca sıradaki seviyeyi açma ve dağ geçişi mantığı
- [ ] Dağ haritası, kilit açma animasyonu ve görsel seviye seçimi
- [ ] Başarımlar, gizli başarımlar ve ödüller
- [ ] Karakter, kozmetik ve puan mağazası
- [ ] Profil kartı ve yerel istatistikler

## Aşama 4 — Sunum ve Android
- [ ] İzometrik 3B dağ ortamı ve sis
- [ ] Tırmanıcı animasyonları, kamp görselleri ve çevre efektleri
- [ ] Müziksiz ortam sesleri ve ayarları
- [ ] Dokunmatik kontroller, farklı ekran oranları ve erişilebilirlik
- [ ] Android dışa aktarma, imzalama ve cihaz testi
- [ ] Google Play öncesi gizlilik, performans ve çökme kontrolleri

## Değişmez ürün kuralları
- Tek oyunculu ve çevrimdışı.
- Oyun kayıtları cihazda tutulur.
- Ücretli API, sunucu, bulut aboneliği veya zorunlu satın alma yoktur.
- Gerçek para ile oyun içi güç/avantaj satılmaz.
- Godot veya Android derlemesi çalıştırılmadan başarılı olduğu söylenmez.
