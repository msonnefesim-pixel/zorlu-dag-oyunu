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
- [ ] Godot üzerinde gerçek derleme ve test sonucu

## Aşama 2 — Doğru parkur ve oyun döngüsü
- [ ] Harita üreticisinin güvenli ve fiziksel olarak yürünebilir rota üretmesi
- [ ] Oyuncunun yalnızca kesin güvenli olduğu kanıtlanan komşu karelere ilerleyebilmesi
- [ ] İki kamp, kamp kaydı ve checkpoint'ten devam
- [ ] İkinci can kaybında son kampta yeniden doğma
- [ ] Yalnızca o denemede kazanılan puanların yarısının kaybı
- [ ] Zirve hedefi ve seviye tamamlama
- [ ] Cihazda kalıcı kayıt ve kayıt bozulmasına karşı güvenlik

## Aşama 3 — İçerik ve ilerleme
- [ ] Dört dağ ve 40 seviye
- [ ] Dağ haritası, kilit açma ve seviye seçimi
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
