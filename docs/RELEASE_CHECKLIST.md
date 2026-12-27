# ZORLU DAĞ — Sonlandırma ve yayın kontrol listesi

Bu liste, otomatik derleme başarısı ile gerçek cihaz/yayın hazır oluşunu birbirinden ayırır.

## Otomatik kontroller
- [ ] Godot doğrulama iş akışının tamamı başarılı.
- [ ] Android debug APK iş akışı başarılı ve APK artefaktı indirilebilir.
- [ ] Web dağıtımı başarılı ve yayınlanan oyun açılıyor.
- [ ] Kayıt yazma/okuma, eski kayıt uyumluluğu ve bozuk kayıt testleri başarılı.
- [ ] Harita üretimi, mantık çözücü, hareket, sis, ilerleme ve karşılaşma testleri başarılı.

## Gerçek Android cihazında
- [ ] Temiz kurulumda oyun açılır; ana menü ve bütün ekranlar taşma yapmaz.
- [ ] 7×7 tutamaklar küçük ekranda rahatça seçilir; işaretleme düğmesi kolay kullanılır.
- [ ] Dikey/yatay yön davranışı hedeflenen telefon düzeniyle uyumludur.
- [ ] Uygulama arka plana alınıp geri açıldığında kayıtlı tırmanış korunur.
- [ ] Ekranlar arası geçişte donma, siyah ekran veya beklenmeyen kapanma olmaz.
- [ ] Uzun oyun oturumunda animasyonlar akıcı kalır ve cihaz aşırı ısınmaz.
- [ ] Ses/ titreşim izinleri ve sessiz kullanım beklentisi doğrulanır.

## Yayın öncesi
- [ ] Nihai uygulama adı, simge, ekran görüntüleri ve mağaza açıklaması hazırlanır.
- [ ] Paket kimliği ve sürüm numarası son kez kontrol edilir.
- [ ] Google Play için güvenli imzalama anahtarı oluşturulur ve yedeklenir.
- [ ] Gizlilik beyanı ve veri güvenliği formu gerçek uygulama davranışıyla eşleştirilir.
- [ ] Hedef API seviyesi, içerik derecelendirmesi ve mağaza zorunlulukları kontrol edilir.
- [ ] Üretim imzalı AAB oluşturulur ve Play Console test kanalında denenir.

## Yayın kapısı
Debug APK veya Web dağıtımının başarılı olması, tek başına Google Play yayına hazır olunduğu anlamına gelmez. Gerçek cihaz kontrolleri ve üretim imzalı AAB doğrulanmadan yayın hazır olduğu söylenmez.


## Mobil kullanım iyileştirmesi (Y13)
- [x] Oyun içi can, bayrak ve puan metinleri büyütüldü.
- [x] Tırmanış alanı karelerinin dokunma yüksekliği artırıldı.
- [x] İşaretleme, yeni deneme ve menü düğmelerinin yüksekliği artırıldı.
- [ ] Farklı Android ekran oranlarında gerçek cihaz dokunmatik testi yapılmalı.


## Görsel paket (Y15)
- [x] Ana kaya yüzeyine düşük opaklıklı derinlik katmanları ve kırık ışık kenarları eklendi.
- [x] Şelale çevresine kaya omuzları ve su havuzu kıyı taşları eklendi.
- [ ] Görsel düzen gerçek Android ekranında doğrulanmalı.


## Kamp ve görsel performans iyileştirmesi (Y18)
- [x] Ulaşılmamış kamp işaretlerinde gereksiz işlem döngüsü kapatıldı.
- [ ] Kamp ateşi animasyonu webde ve gerçek Android cihazında kontrol edilmeli.
