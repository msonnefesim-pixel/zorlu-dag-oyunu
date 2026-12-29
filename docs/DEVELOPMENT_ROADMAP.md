# ZORLU DAĞ – Geliştirme Yol Haritası

Bu dosya, mevcut kodda bulunan özelliklerle henüz planlanan işleri birbirinden ayırır.

## Aşama 1 — 7×7 mantık prototipi
- [x] 7×7 temel tahta arayüzü
- [x] Yedi mayın ve ilk başlangıç karesinin güvenli olması
- [x] Sekiz komşu kare ipucu ve renkli sayı gösterimi
- [x] Bayrak modu ve canlı bayrak sayacı
- [x] Rastgele harita üreticisi
- [x] Tahmin yapmadan çıkarım yapan mantık çözücüsü
- [x] Otomatik harita ve oyun testleri
- [x] Godot 4.4.1 otomatik doğrulama iş akışı

## Aşama 2 — Doğru parkur ve oyun döngüsü
- [x] Her denemede değişen, güvenli ve fiziksel olarak yürünebilir rota
- [x] Oyuncunun yalnızca bir üst sıradaki komşu kareye ilerlemesi
- [x] Sis ve kalıcı keşif sistemi
- [x] İki güvenli kamp konumu ve son kampı kontrol noktası olarak kaydetme
- [x] Dağa göre can kuralı: ilk iki dağ 3, son iki dağ 2 can
- [x] Can bitince son kampta yeniden doğma ve deneme puanının yarısını kaybetme
- [x] Patlamış mayının tekrar can götürmesini engelleme
- [x] Zirve hedefi, puan ödülü ve seviye tamamlama
- [x] Cihaz içi kayıt ve kayıtlı oyunu geri yükleme
- [x] Bozuk kayıtların güvenli reddi ve v1 kayıtlarının v2'ye geriye uyumlu taşınması

## Aşama 3 — İçerik ve ilerleme
- [x] Dört dağ ve 40 seviye için ilerleme/kilit açma veri modeli
- [x] Seviye tamamlanınca sıradaki seviyeyi açma ve dağ geçişi mantığı
- [x] Ana menü, dağ seçimi ve seviye seçimi
- [x] Oyun içi temel rehber
- [x] Temel başarımlar ve dağ tamamlama rozetleri (cihaz içi ilerlemeden türetilir; ayrı sunucu/kayıt gerektirmez)
- [x] İki koşullu gizli başarım; koşullar açılana kadar adları saklanır
- [ ] Başarım açılışlarına özel kozmetik/oyun içi ödül sunumu
- [ ] Karakter, kozmetik ve puan mağazası
- [x] Yerel istatistikler ekranı (tamamlanan seviyeler, dağ ilerlemesi ve biriken puan)

## Aşama 4 — Sunum ve Android
- [ ] Dağ seçimi için izometrik/2.5D dünya ve kilit açma animasyonları
- [x] Kayalık Dağ için katmanlı kaya yüzeyleri, ışıklı ledgeler ve şelale kıyı detayları (Y15 görsel paketi)\n- [ ] Tırmanıcı animasyonları, kamp görselleri ve çevre efektleri
- [ ] Müziksiz ortam sesleri ve ayarları
- [ ] Telefon ekranlarında tam erişilebilirlik ve ölçek ayarları
- [x] Oyun içi temel HUD yazıları ve ana dokunmatik kontroller için büyütülmüş hedef alanları
- [x] Android debug APK otomatik derleme hattı
- [x] Web sürümü otomatik yayın hattı
- [ ] Gerçek Android cihazında son dokunmatik kullanım ve performans testi
- [ ] Google Play üretim imzası, gizlilik ve yayın kontrolleri

## Değişmez ürün kuralları
- Tek oyunculu ve çevrimdışı.
- Oyun kayıtları cihazda tutulur.
- Ücretli API, sunucu, bulut aboneliği veya zorunlu satın alma yoktur.
- Gerçek para ile oyun içi güç/avantaj satılmaz.
- Kozmetik paketler ve geliştirici destek satın alımı ancak oyun tamamlandıktan sonra değerlendirilir.
- Godot veya Android derlemesi çalıştırılmadan başarılı olduğu söylenmez.


## Kamp ve görsel performans iyileştirmesi (Y18)
- [x] Ulaşılmamış kamp işaretleri boşta animasyon işlemi çalıştırmaz.
- [x] Kamp animasyonu yalnızca kontrol noktasına ulaşıldığında etkinleşir.
- [x] Önceki aşamaların yol haritası ve tamamlanma durumu korunur.


## Kurulu web uygulaması güncelleme düzeltmesi (Y19)
- [x] Kurulu PWA açılışında kayıtlı servis çalışanı için güncelleme kontrolü yapılır.
- [x] Yeni servis çalışanı hazır olduğunda beklemeden etkinleştirilir ve sayfa yeni sürümle yeniden yüklenir.
- [x] Güncelleme denetimi başarısız olursa oyun mevcut önbellekle açılmaya devam eder.


## 2.5D dağ haritası görsel paketi (Y20)
- [x] Dört dağ için yükseltilmiş, katmanlı kaya kaideleri ve ön yüz gölgeleri.
- [x] Açık dağ rotalarında kaide üstü ince kızıl yön ışığı.
- [x] Dağ haritası dekoratif animasyon çizimini 20 FPS ile sınırlandırma.
- [x] Dağ kartlarında derinlik, gölge ve okunabilirlik iyileştirmesi.
- [ ] Kilit açma anında gerçek oyun içi animasyon; mevcut paket yalnızca harita sunumunu iyileştirir.


## Y21 — Dağ haritası doğrulama düzeltmesi
- Y20 dağ kaideleri çiziminde `centers` dizisinin kullanılmadan önce tanımlanması sağlandı; Godot doğrulamasındaki ayrıştırma hatası giderildi.
- Kullanıcıya görünen sürüm Y21 olarak artırıldı.

- Y22: Dağ haritası animasyon saatinin her karede ilerlemesi, görsel yeniden çizimin ise 20 FPS sınırında kalması sağlandı; animasyon zamanlaması çizim sıklığından ayrıldı.


## Y23 — Dağ açılışı, başarı ve kamp sunum paketi
- [x] Yeni açılan dağ için tek seferlik, cihaz kaydına yazılan açılış bildirimi ve kart ortaya çıkış animasyonu.
- [x] Başarım ekranında açılmış başarı kartlarının sıralı, hafif giriş animasyonu.
- [x] Ulaşılmış kampta ateş üstünde hafif duman çevre animasyonu.
- [x] Yeni dağ bildiriminin tekrar tekrar gösterilmemesi için mevcut yerel kayda geriye uyumlu alan eklenmesi.
- [x] Navigasyon doğrulamasına yeni dağ açılış bildirimi ve kayıt kalıcılığı kontrolleri eklenmesi.


## Y26 — Navigasyon test senaryosu izolasyonu
- Y23 dağ açılış testi sonrasında yerel test kaydı sıfırlanarak seviye kilidi testinin bağımsız ve doğru ilerleme verisiyle çalışması sağlandı.
- Oyunun ilerleme/kilit açma mantığı değiştirilmedi; yalnızca birbirini etkileyen otomatik test senaryoları ayrıştırıldı.
- Kullanıcıya görünen sürüm Y26 olarak artırıldı.


## Y27 — Telefon ekranlarında seviye seçimi erişilebilirliği
- Seviye kartları dar/kısa ekranlarda dikey kaydırılabilir bir alana alındı; yatay taşma kapatıldı.
- Geri düğmesinin dokunma yüksekliği 48 piksele çıkarıldı; seviye kartlarının mevcut geniş dokunma alanı korundu.
- Navigasyon testlerine kaydırma davranışı ve dokunma alanı kontrolleri eklendi.
- Kullanıcıya görünen sürüm Y27 olarak artırıldı.


## Y28 — Başarım koleksiyonu ödül sunumu
- Her başarım için benzersiz, oyun içi koleksiyon unvanı tanımlandı.
- Açılan başarımlarda kazanılan unvan gösterilir; kilitli ödüllerin adı sürpriz olarak saklanır.
- Ödül sunumu mevcut cihaz içi ilerlemeden türetilir; yeni kayıt alanı, sunucu veya ücretli servis eklenmez.
- Başarım testleri kilitli ödüllerin gizliliğini ve açılan ödüllerin görünmesini doğrular.


## Y29 — Canlı ve ferah ana menü
- Ana menünün gece/koyu dağ silueti gündüz alp vadisi kompozisyonuyla değiştirildi.
- Katmanlı yeşil dağlar, kar zirveleri, güneş, bulutlar, şelaleler, turkuaz nehir, çam ormanı, kır çiçekleri ve patikadaki dağcı çizimle eklendi.
- Menü metinleri ve dokunmatik düğmeler doğa paletine göre yeniden düzenlendi; oyun akışı ve kayıt sistemi korunur.
- Kullanıcıya görünen sürüm Y29 olarak artırıldı.


## Y30 — Ana menü doğa animasyonları
- Bulutlar yavaşça gökyüzünde kayar; şelale akışında hareketli su parıltıları görünür.
- Nehir yüzeyindeki ışık çizgileri aşağı akış yönünde hareket eder.
- Yeniden çizim yaklaşık 11 FPS ile sınırlandırılarak düşük maliyetli animasyon hedeflenir.
- Navigasyon testi ana menü ambiyans saatinin ilerlediğini doğrular.
- Kullanıcıya görünen sürüm Y30 olarak artırıldı.


## Y31 — Dağ seçimi ekranı renk yenilemesi
- Dağ haritası gece/koyu panel görünümünden aydınlık alp gökyüzü, güneş ve bulutlarla gündüz manzarasına dönüştürüldü.
- Dört dağ; kaya, orman, kar ve buz iklimlerini ayırt eden doğal renklerle yeniden boyandı.
- Açık dağ kartları yeşil, mevcut tırmanış kartı canlı yeşil, kilitli kartlar soluk taş tonlarında gösterilir.
- Başlık, açıklama ve ilerleme metinleri açık arka planda okunabilir kontrasta taşındı; ilerleme ve kilit mantığı değişmedi.
- Kullanıcıya görünen sürüm Y31 olarak artırıldı.


## Y32 — Y31 Godot doğrulama düzeltmesi
- Godot 4.4 statik tip çıkarımının dizi indeksinden Color türünü çıkaramaması düzeltildi; pedestal_color açıkça Color olarak tanımlandı.
- Y31'in dağ renk paleti ve ilerleme mantığı korunur.
- Kullanıcıya görünen sürüm Y32 olarak artırıldı.


## Y46 — Android dokunmatik oynanabilirlik paketi
- [x] Kaya tutamaklarının dokunma hedefleri en az 44×44 mantıksal piksel olacak şekilde büyütüldü.
- [x] Dar telefon ekranlarında kaya dizilimi yatay taşmayı önleyecek biçimde yeniden dengelendi.
- [x] Oyun testine 400×560 telefon görünümünde 49 tutamağın boyut ve ekran sınırı kontrolleri eklendi.
- Oyun mantığı, mayın yerleşimi, kayıt biçimi ve seviye ilerlemesi değiştirilmedi.


## Y47 — Karşılaşma rotası çeşitliliği paketi
- [x] Yılan, kaya düşmesi ve buz çatlağı karşılaşmaları artık her bölümde aynı sırada tetiklenmez.
- [x] Özel karşılaşmalar bölüm kimliğine göre 3 farklı geçitten birinde çıkar; karşılaşmanın güvenli rota üzerindeki konumu değişir.
- [x] Oyun testleri farklı dağ ve bölüm örneklerinde alt/orta/üst geçit tetiklerini doğrular.
- [x] Mayın sayısı, can, puan, kayıt yapısı ve ücretli/ücretsiz ekonomi değiştirilmedi.


## Y48 — Dağlara özgü tehlike kimliği
- [x] Yılan karşılaşmaları Kayalık Dağ ve Uçurum Dağı ile sınırlandırıldı.
- [x] Karlı Dağ ve Buz Dağı kendi buz çatlağı karşılaşmalarını korur; kaya düşmesi dört dağda da ortak çevresel tehlikedir.
- [x] Yamaç yılanı görseli yalnızca yılan karşılaşması bulunan seviyelerde etkinleşir.
- [x] Oyun testleri soğuk dağlarda yılan karşılaşmasının tetiklenmediğini doğrular.
- [x] Mayın üretimi, puan dengesi, can, seviye kayıtları ve ilerleme kilitleri değiştirilmedi.


## Y49 — Bölüme göre kamp ve kontrol noktası rotası
- [x] Kamp yerleri artık bölüm kimliğine göre üç farklı güvenli rota düzeni kullanır.
- [x] Erken güvence, daha yukarıda başlayan kamp ve geniş aralıklı kamp düzenleri dönüşümlü uygulanır.
- [x] Her kamp ana güvenli rota üzerinde kalır; mevcut mantık çözücü yeni kamp yerleşimini de doğrular.
- [x] Oyun testleri üç düzeni, döngüyü ve kısa rota sınırını doğrular.
- [x] Can, puan, mayın sayısı, kayıt şeması ve dağ kilitleri değiştirilmedi.


## Y50 — Yakın çevre sis perdesi ve tırmanış odağı
- [x] Dağcı yalnızca hemen çevresindeki 3×3 kaya alanını keşfeder; uzaktaki ızgara hücreleri görünmez kalır.
- [x] Her adımda sis yeni yakın çevreye açılır; mayın mantığı ve 7×7 mantıksal harita korunur.
- [x] Sis testleri başlangıç görünürlüğünü ve ilerledikçe keşif alanının genişlemesini doğrular.
- [x] Bu paket görsel dönüşümün ilk basamağıdır; nihai 2.5D tırmanış sahnesi tamamlandı anlamına gelmez.


## Y51 — Kayaya gömülü küçük tırmanış tutamakları
- [x] Kaya plakalarının çizim ölçeği küçültülerek büyük hücre/kare hissi azaltıldı.
- [x] Dokunma alanları korunurken görsel tutamaklar dağ yüzeyinde daha doğal ve aralıklı görünür.
- [x] Mevcut dağ arka planı, sis, mayın ipuçları ve tırmanış hareketi korunur.
- [x] Bu, referans görsellere geçişin ara görsel kalıbıdır; nihai sahne dönüşümü değildir.


## Y52 — Daha belirgin el tutuşu ve yukarı çekiş
- [x] Tırmanış sırasında kolların sırayla daha yükseğe uzanması güçlendirildi.
- [x] Gövde çekişi ve diz/ayak kaldırma hareketi belirginleştirildi.
- [x] Değişiklik yalnızca karakter animasyonudur; rota, mayın, can ve kayıt sistemleri aynı kalır.


## Y53 — Kamp ve zirve odak noktaları
- [x] Ulaşılan kampta daha geniş sıcak ışık halkası ve belirgin dinlenme platformu çizilir.
- [x] Kamp ateşinin ışığı güçlendirilir; çadır ve duman animasyonu korunur.
- [x] Zirve tutamağına yaklaşırken sıcak ışık tacı görünür.
- [x] Kamp checkpoint, puan bankalama ve zirve kilidi kuralları değiştirilmez.


## Y54 — Sürüm etiketi güvenilirliği
- [x] Görünür sürüm etiketi derleme içine gömülü sürüm değerini kullanır; eski metin dosyası sürümü geriye çekemez.
- [x] Test, uygulama içi sürüm ile build_version.txt değerinin aynı olduğunu doğrular.


## Y55 — Tırmanış rotasını görünür kılma
- [x] Kaya tutamaklarının ekrandaki boyutu ve aralarındaki yatay yayılım artırıldı.
- [x] Tutamakların koyu gövde ve açık kenar kontrastı güçlendirildi; rota küçük dekor ayrıntılarının arasında kaybolmaz.
- [x] 7×7 mantıksal indeksler, mayınlar, keşif, dokunma ve kayıt sistemi korunur.


## Y56 — Telefon ekranı kaya tutamağı sınır düzeltmesi
- [x] Düzensiz rota yerleşiminde tutamak merkezleri tahta yüksekliği içinde sınırlandırılır.
- [x] 400×560 telefon görünümü için dikey taşma kontrolü korunur.
- [x] Görünür sürüm etiketi Y56 ile eşitlenir.


## Y57 — Kaya tutamağı dikey sınırının kesin hesabı
- [x] Tutamak merkezinin dikey konumu, taban boyutu yerine değişken gerçek tutamak yüksekliğinin yarısıyla sınırlandırılır.
- [x] 400×560 mobil görünüm testinde alt/üst taşma önlenir.
- [x] Sürüm etiketi Y57 olarak güncellenir.


## Y58 — Sürüm kontrol testinin güncellenmesi
- [x] Oyun döngüsü testindeki gömülü sürüm beklentisi Y58 ile eşitlendi.
- [x] Testin sonunda eski Y54 değerini arayan sabit kontrol kaldırıldı.


## Y59 — Godot mobil yatay taşma hatası
- [x] Godot tam oyun testinde yakalanan yatay taşma, her kaya tutamağının gerçek genişliğine göre sınırlandırılarak giderildi.
- [x] Mobil 400×560 testindeki 49 tutamağın yatay ve dikey sınır kontrolleri korunur.
- [x] Sürüm etiketi Y59 olarak eşitlendi.


## Y60 — Sabit emniyet hattı ve via ferrata sahne paketi
- [x] Kaya duvarına yedi ankrajlı, çift dokulu sabit tırmanış halatı eklendi.
- [x] Sağ yamaçta metal basamaklı via ferrata merdiveni ve iki sabit istasyon çizildi.
- [x] Alt yamaçta geniş, kırık dinlenme çıkıntısı oluşturuldu.
- [x] Halat ve ankrajların mobil sahne sınırları içinde kaldığını doğrulayan hareket testi eklendi.
- [x] 7×7 mantıksal harita, mayınlar, canlar, puanlar, kayıtlar ve dokunma alanları değiştirilmedi.
- [x] Görünür sürüm, test beklentisi ve build_version.txt Y60 olarak eşitlendi.


## Y61 — Sürekli kaya duvarı ve doğal tutamak paketi
- [x] Dağ yüzeyine dikey çatlaklar, kırık kaya katmanları ve ışık alan raf çizgileri eklendi.
- [x] Kayalık Dağ'a seyrek alp çalısı/yosun, Karlı ve Buz Dağı'na uzun buz damarları eklendi.
- [x] Kare/plaka görünümü veren büyük tutamak yüzeyi kaldırıldı; kaya çıkıntıları ayrı el/ayak temas noktaları olarak çizilir.
- [x] Mantıksal 7×7 dokunma alanları korunurken görünen kaya yüzeyi sürekli duvarla bütünleşir.
- [x] Mobil sahne sınırı ve tutamak noktası testleri eklendi.
- [x] Sürüm etiketi, test ve build_version.txt Y61 olarak eşitlendi.


## Y62 — Bütünleşik kaya tutamakları ve doğal tırmanış eşikleri
- [x] Dağcı tutamaklarının mevcut 7×7 mantığını koruyarak aralarında şaşırtmalı, kırık kaya eşikleri çizilmesi.
- [x] Görsel bağlantıların mayın/güvenli rota bilgisi taşımaması; yalnızca dağ yüzeyini bütünleştirmesi.
- [x] 400×560 telefon sahnesinde tüm bağlantı noktalarının tahta sınırında kaldığını doğrulayan hareket testleri.
- [x] Y62 sürüm etiketi ve derleme sürümünün eşitlenmesi.


## Y63 — Dağcı kaya teması ve emniyet bağlantısı
- [x] Dağcının iki elinin arkasına ayrı, kırık kaya tutamakları çizilerek el-kaya teması görünür hâle getirilir.
- [x] Botların altında küçük kaya basamakları ve temas gölgeleri eklenir.
- [x] Emniyet kemerinden kaya ankrajına uzanan çift dokulu güvenlik ipi ve metal ankraj plakası eklenir.
- [x] Dağcı çizim ölçeği kontrollü artırılır; mevcut hareket eğrisi ve oyun hedefleri korunur.
- [x] Sürüm etiketi, test ve build_version.txt Y63 olarak eşitlenir.


## Y64 — Dört dağın görsel kimliği
- [x] Kayalık Dağ'a nemli yosun damarları ve küçük alp eğreltileri eklenir.
- [x] Uçurum Dağı'na açık arduvaz katmanları, kaya döküntüsü izleri ve tozlu raf çizgileri eklenir.
- [x] Karlı Dağ'a rüzgârla şekillenmiş kar yastıkları ve kar sırtı izleri eklenir.
- [x] Buz Dağı'na mavi buzul damarları ve yarı saydam buz sarkıtları eklenir.
- [x] Dört ayrı görsel kimliğin varlığı otomatik hareket testinde doğrulanır.
- [x] Sürüm etiketi, test ve build_version.txt Y64 olarak eşitlenir.


## Y65 — Kaya rafina kurulu kamp sahnesi
- [x] Kamp isareti, yalnizca bir cadir simgesi yerine kaya platformuna oturan kucuk bir dagci kampina donusturuldu.
- [x] Cadira hacimli yan yuz, dikis, giris, gergi ipleri ve kaziklar eklendi.
- [x] Erzak sandigi, katlanmis mat, kamp feneri, sancak ve tas cairn eklendi.
- [x] Kontrol noktasina ulasildiginda ates isigi, duman ve ates animasyonu korunup yeni kamp kompozisyonuna tasindi.
- [x] Kamp gorseli yalnizca dekoratiftir; checkpoint, puan, can, mayin, 7×7 mantik ve kayit sistemi degismez.
- [x] Sürüm etiketi, test ve build_version.txt Y65 olarak eşitlendi.


## Y66 — Derin kaya omurgasi ve kesintili kaya katmanlari
- [x] Dag duvarinin arkasina yedi genis, kirik kaya omurgasi eklendi; golge ve isik yuzleriyle kaya hacmi guclendirildi.
- [x] Omurgalari birbirine baglayan dort genis, kesintili jeolojik tabaka eklendi; dag yuzeyi tek parca kaya duvari gibi okunur.
- [x] Dört dağın mevcut renk paleti kullanilir; Kayalık, Uçurum, Karlı ve Buz dağlarının kimliği korunur.
- [x] Yeni çizimler yalnızca dekoratiftir; 7×7 mantık, mayınlar, güvenli rota, dokunma hedefleri, can/puan, kamplar ve cihaz kayıtları değişmez.
- [x] Sürüm etiketi, otomatik test beklentileri ve build_version.txt Y66 olarak eşitlendi.


## Y67 — Ön planda çıkıntılı kaya rafları
- [x] Dağın iki dış yamacına altı adet hacimli, öne taşan kaya rafı eklendi; üst yüzey, karanlık ön yüz ve temas çatlakları ayrı katmanlarda çizilir.
- [x] Orta tırmanış koridoru açık bırakılır; yeni raflar güvenli rota veya mayın bilgisi taşımaz.
- [x] Karlı ve Buz Dağı'nda rafların üst dudaklarında kar/buz vurgusu, Kayalık Dağ'da yosunlu ışık kenarı kullanılır.
- [x] 7×7 mantık, dokunma hedefleri, can/puan, kamplar ve cihaz kayıtları korunur.
- [x] Sürüm etiketi, otomatik test beklentileri ve build_version.txt Y67 olarak eşitlenir.


## Y68 — Dört dağa özgü hareketli hava ve parçacıklar
- [x] Kayalık Dağ'da sıcak polen ve rüzgârda dönen küçük yapraklar.
- [x] Uçurum Dağı'nda keskin arduvaz kırıntıları ve hızlı toz izleri.
- [x] Karlı Dağ'da yumuşak kar çizgileri ve altı kollu kar taneleri.
- [x] Buz Dağı'nda mavi buz kristali parçaları ve hareketli ışık parıltıları.
- [x] Zirve rüzgâr bulutu, her dağın iklimine uygun parçacık rengine dönüştürüldü.
- [x] Otomatik testler dört ayrı hava efektinin kaynakta bulunduğunu doğrular.
- [x] 7×7 mantık, mayınlar, güvenli rota, dokunma hedefleri, can/puan, kamplar ve cihaz kayıtları değiştirilmedi.
- [x] Sürüm etiketi, test beklentileri ve build_version.txt Y68 olarak eşitlendi.

- **Y69:** Added broad, faceted cliff buttresses and long broken ledges along both sides of the main wall to strengthen the mountain's continuous rock-face silhouette. Decorative only; climbing logic, mines, touch targets, checkpoints, and saves unchanged.

- **Y70:** Added a visible climbing harness over the climber's parka, padded leg loops, belay loop and clipped carabiners. Added a source-level movement test for the new climbing equipment. Decorative only; movement, safety tether, lives, route logic and saves unchanged.

- **Y71:** Removed two long decorative anchor ropes that crossed the climbing wall and competed with the main safety line. The seven-anchor route rope and via-ferrata ladder remain; a movement-source check guards against reintroducing the redundant lines. Gameplay and saves unchanged.

- **Y72:** Added restrained reflective safety bands to the climber's sleeves, lower legs, backpack and chest line so the character remains readable against dark cliff surfaces. Added a movement-source assertion for the reflective equipment. Decorative only; movement, collisions, route logic, lives and saves unchanged.


## Y73 — Gerçek elden ele tırmanış ritmi
- [x] Dağcı adım animasyonu yük aktarımı, iki uzanma vuruşu ve üst tutamağa yerleşme ritmine dönüştürüldü.
- [x] Kamera tırmanış adımını daha seri takip eder; geri dönüşte kontrollü süre korunur.
- [x] Diyagonal hareketlerde gövde salınımı ve duvardan ayrılma/yeniden temas hissi güçlendirildi.
- [x] Hareket testleri yeni çekiş ritmini, kamera akışını ve sürüm eşitliğini doğrular.
- [x] 7×7 mantık, mayınlar, güvenli rota, dokunma alanları, can/puan, kamplar ve yerel kayıt biçimi değiştirilmedi.


## Y74 — Tırmanış adımı giriş kilidi
- [x] Dağcı ve kamera mevcut tutamağa yerleşmeden yeni kaya dokunuşları kabul edilmez.
- [x] Hızlı/üst üste dokunuşların devam eden karakter ve kamera tween'ini kesmesi engellenir.
- [x] Hareket testi, dokunma kilidinin yalnızca aktif tırmanış sırasında çalıştığını kaynak üzerinden doğrular.
- [x] Mayın, rota, can, puan, kamp, zirve, kayıt biçimi ve çevrimdışı çalışma değiştirilmedi.
- [x] Görünür sürüm, test beklentileri ve build_version.txt Y74 olarak eşitlendi.


## Y75 — Tutunma, ağırlık aktarımı ve ayak itişi
- [x] Her tırmanış adımında el tutuşu, gövde ağırlık aktarımı ve karşı botun itişi aynı ilerleme eğrisine bağlandı.
- [x] Dağcı yeni el tutamağını kilitlerken gövdesi kayaya yaklaşır; ardından ayak itişiyle yükselir.
- [x] Adım tamamlandığında görsel kuvvetler nötrlenir; karakter bekleme pozuna temiz döner.
- [x] Hareket testleri kuvvet aralıklarını, tırmanış sonu sıfırlamasını ve Y75 sürümünü doğrular.
- [x] 7×7 rota, mayınlar, can/puan, kamplar, zirve, kayıt şeması ve çevrimdışı çalışma değiştirilmedi.


## Y76 — Kaya yüzeyinde el ve bot teması
- [x] Eldivenlerin kaya tutamağına yük bindirdiği basınç yayı, temas çizgisi ve ince tebeşir parçacıkları eklendi.
- [x] Bot burunlarının kaya çıkıntısına bastığı gölge ve kenar vurgusu, ayak itişiyle eşzamanlı çalışır.
- [x] Hareket testleri el kilidi ve bot itişinin adımın dört evresindeki değerlerini doğrular.
- [x] Görsel temas katmanı dekoratiftir; rota, çarpışma, mayın, can, puan, kamp, kayıt ve çevrimdışı oyun değişmez.
- [x] Görünür sürüm ve test beklentileri Y76 olarak eşitlendi.


## Y77 — Dağ sahnesinde görsel sadeleştirme
- [x] Oynanabilir tırmanış koridorunun iki yanındaki dikkat dağıtan sınır halatları, düğümleri ve flamalar kaldırıldı.
- [x] Gökyüzündeki dekoratif ışık huzmeleri belirgin biçimde azaltıldı; dağ silueti ve kaya yüzeyi ana odak olarak bırakıldı.
- [x] Görsel sadeleştirme mayın ipuçlarını, tutamakları, kamp/zirve işaretlerini, oyun mantığını ve kayıtları değiştirmez.
- [x] Hareket testi, dış sınır halatlarının ve flamaların kaldırıldığını doğrular; sürüm Y77 olarak eşitlendi.


## Y78 — Kask feneri ve kaya yüzeyi ışık etkileşimi
- [x] Dağcının kask feneri, iki yumuşak ışık katmanı ve kayaya düşen küçük parlak noktayla daha hacimli görünür.
- [x] Işık nabzı korunur; hareket, rota, tutamaklar, mayınlar, can/puan, kamplar ve kayıtlar değişmez.
- [x] Hareket testi ışık konisi, ışık kenarı ve kaya yüzeyi aydınlık noktasının çizim kodunda bulunduğunu doğrular.
- [x] Görünür sürüm ve build_version.txt Y78 olarak eşitlendi.


## Y79 — Dinamik emniyet ipi ve yük aktarımı
- [x] Dağcının emniyet ipi, rüzgâr salınımına ve tırmanış sırasındaki yük aktarımına göre hafifçe yön değiştirir.
- [x] Yük arttıkça ip sarkması azalır; gevşek ve gergin anlar görsel olarak ayırt edilir.
- [x] İp üzerindeki küçük metalik ışık vurgusu gerilimle birlikte belirginleşir.
- [x] Hareket testi ip gerilimi, sarkma ve ışık vurgusu katmanlarının bulunduğunu doğrular.
- [x] Değişiklik dekoratiftir; tutunma rotası, mayınlar, can/puan, kamplar, kayıtlar ve çevrimdışı çalışma değişmez.
- [x] Görünür sürüm, test beklentileri ve build_version.txt Y79 olarak eşitlendi.


## Y80 — Oynanabilir dağ yüzeyini öne çıkaran sahne dönüşümü
- [x] İlk dağın sağ yamacındaki büyük, parlak şelale dekoru kaldırıldı; yerine dar kenar bölgesinde koyu kaya omurgası, üç geniş doğal raf ve aşınma çatlakları eklendi.
- [x] Dağcı ve tırmanış rotasıyla yarışan geniş çapraz güneş huzmeleri kaldırıldı; arka plan ışığı yumuşak ortam parıltısına indirildi.
- [x] Yeni kaya çıkıntıları yalnızca dekoratif kenar katmanındadır; 7×7 oynanabilir alan, güvenli rota, mayınlar, tutamaklar, kamplar ve kayıtlar değişmez.
- [x] Hareket testi şelalenin kaldırıldığını, yeni kaya raflarının ve sadeleştirilmiş ışık katmanının bulunduğunu doğrular.
- [x] Görünür sürüm, test beklentileri ve build_version.txt Y80 olarak eşitlendi.


## Y81 — Gerçek tırmanış izi ve emniyet halatı
- [x] Oyuncunun gerçekten bastığı güvenli tutamaklar sırasıyla kaydedilir; yeni denemede iz başlangıç tutamağından başlar.
- [x] Dağ sahnesinde, basılan tutamakları birbirine bağlayan gölgeli emniyet halatı ve metal ankraj noktaları görünür.
- [x] Tırmanış izi yerel kayıt dosyasına eklenir; eski kayıtlarda alan yoksa mevcut oyuncu konumundan güvenli biçimde başlatılır.
- [x] Halat katmanı tutamakların arkasında çizilir; tıklama alanlarına, mayın mantığına, güvenli rotaya veya kamera hareketine müdahale etmez.
- [x] Oyun açılış testi rota katmanını ve başlangıç izini doğrular; hareket testi halat/ankraj çizimini denetler.


## Y82 — Hareketli kamera ile senkron emniyet halatı
- [x] Halat ankrajları kamera kayarken 30 FPS sınırında güncellenir; halat kaya noktalarından kopmaz.
- [x] Halatta çok hafif gerilim titreşimi ve doğal sarkma hareketi bulunur.
- [x] Can bitip son kampa dönüldüğünde rota kaydına kesinti işareti eklenir; halat ekranda dağ boyunca gerçek dışı düz çizgi çizmez.
- [x] Kesinti işaretleri kayıt dosyasına yazılır ve eski kayıtlar için geriye dönük uyumluluk korunur.
- [x] Hareket testleri kamera senkronunu, halat hareketini ve rota kesintilerini doğrular.
- [x] Görünür sürüm ve build_version.txt Y82 olarak eşitlendi.


## Y83 — Oynanış sahnesinde dağcı ve kaya tutamaklarını büyütme
- [x] Dağcı karakterinin oyun alanındaki çizim alanı yaklaşık %40–60 büyütüldü; ekranda ana odak hâline getirildi.
- [x] El ve ayak tutamakları daha geniş, kalın kaya çıkıntıları olarak yeniden oranlandı; üst dudak ve alt gölge derinliği artırıldı.
- [x] 7×7 mantıksal rota, dokunma alanları, mayınlar, kamplar, puan ve kayıt sistemi değişmeden bırakıldı.
- [x] Godot açılış testi dağcı boyutunu, hareket testi kaya tutamaklarının yeni oranlarını doğrular.
- [x] Görünür sürüm ve build_version.txt Y83 olarak eşitlendi.


## Y84 — Dağcı siluetini sahnede daha okunur hâle getirme
- [x] Dağcı çizim ölçeğinin üst sınırı 2.42'den 2.72'ye çıkarıldı; gövde, ekipman ve uzuvlar birlikte büyür.
- [x] Oyun alanındaki karakter yerleşim alanı mobil ve geniş ekran için yeniden oranlandı.
- [x] Hareket testi çizim ölçeğini, açılış testi yeni karakter alanını doğrular.
- [x] Mayın rotası, tıklama alanları, hareket eğrisi, kayıt ve puanlama kuralları değiştirilmedi.
- [x] Görünür sürüm ve build_version.txt Y84 olarak eşitlendi.


## Y85 — Dağın yaşayan çevresi: şelale ve ana kamp
- [x] Ana kaya duvarının sağ yamacına katmanlı, akış çizgileri ve su havzasıyla animasyonlu şelale eklendi.
- [x] Sol alt kaya sahanlığına çadır, ekipman çantası ve titreşen sıcak kamp feneri yerleştirildi.
- [x] Çevre öğeleri merkezdeki 7×7 tırmanış rotasının ve dokunma hedeflerinin dışında tutuldu.
- [x] Hareket testi şelale ve kamp çizim katmanlarının varlığını denetler.
- [x] Oyun kuralları, mayınlar, canlar, kayıt, kamera ve rota sistemi değiştirilmedi.
- [x] Görünür sürüm ve build_version.txt Y85 olarak eşitlendi.


## Y86 — Rota işaretleri ve erzak sandığı
- [x] Sağ kenardaki güvenli kaya sahanlığına metal kuşaklı, kilitli erzak sandığı eklendi.
- [x] Sol köprü inişine rüzgârda hafifçe dalgalanan rota bayrağı eklendi.
- [x] Bayrak renkleri dört dağın iklimine uyum sağlar; ana tırmanış alanı ve 49 dokunma hedefi dışında kalır.
- [x] Hareket testi sandık ve bayrak çizim katmanlarını doğrular.
- [x] Oyun kuralları, mayınlar, canlar, kayıt ve kamera sistemi değiştirilmedi.


## Y87 — Ahşap kaya geçitleri ve halat korkuluklar
- [x] Mevcut kaya eşiklerinin üzerine beşer ahşap basamaklı dar geçitler çizildi.
- [x] Geçitlere yan kiriş, metal çivi başları, kısa dikmeler ve sarkmalı halat korkuluklar eklendi.
- [x] Geçitler mevcut dekoratif kaya köprü yollarını izler; yeni tıklama hedefi veya farklı güvenli rota oluşturmaz.
- [x] Hareket testi ahşap basamakları ve halat korkuluk çizimini doğrular.
- [x] Mayın, can, puan, kayıt, kamera ve 7×7 oyun mantığı değişmedi.
- [x] Görünür sürüm ve build_version.txt Y87 olarak eşitlendi.


## Y88 — Ahşap geçitlerden kaya sahanlıklarına merdiven bağlantıları
- [x] Belirli ahşap geçitlerin bitişlerine kayaya ankrajlı kısa merdivenler eklendi.
- [x] Merdivenlerde iki taşıyıcı yan kiriş, dört basamak ve metal bağlantı başları çizilir.
- [x] Merdivenler yalnızca mevcut dekoratif geçitlerde görünür; oyun rotası, 49 dokunma hedefi veya mayın mantığı değişmez.
- [x] Hareket testi merdiven bağlantılarının çizim katmanını doğrular.
- [x] Görünür sürüm ve build_version.txt Y88 olarak eşitlendi.


## Y89 — Ana tırmanış sahnesini bütünleştirme
- [x] Üst HUD sıkıştırıldı; durum mesajı kaya duvarının alt kenarına taşınarak oynanabilir tırmanış alanı büyütüldü.
- [x] 49 tutamağın yerleşimi satır kayması, kaya kırığı ve dikey düzensizlikle daha doğal bir uçurum rotasına dönüştürüldü.
- [x] Köprü, ankraj halatları, merdiven, şelale ve ana kamp mevcut dağ duvarı kompozisyonunda korunarak tek sahne içinde birleştirildi.
- [x] 7×7 mantık, 49 hedef, mayınlar, güvenli rota, kamplar, canlar, puanlar ve yerel kayıt yapısı değiştirilmedi.
- [x] Çevrimdışı çalışma ve mevcut PWA servis çalışanı güncelleme mekanizması korundu.
- [ ] Godot, Android APK ve Web dağıtım testleri tamamlanacak; kurulu Chrome PWA'da Y89 ayrıca doğrulanacak.
- [x] Görünür sürüm ve build_version.txt Y89 olarak eşitlendi.


## Y90 — Yakın plan kaya derinliği ve tırmanış odağı
- [x] Dağ sahnesinin iki alt yanına yakın kamera kaya omuzları eklendi; aydınlık üst dudaklar, koyu ön yüzler ve kısa kırık damarlarıyla ön plan/orta plan ayrımı güçlendirildi.
- [x] Yeni kaya kütleleri 7×7 oynanabilir tırmanış koridorunun dışında tutuldu; kamp, erzak sandığı ve rota işaretleri korunur.
- [x] Alt durum bandı telefonda daha az dikey alan kaplayacak şekilde inceltildi.
- [x] Yeni kaya derinliği katmanının varlığı hareket testine eklendi.
- [x] Mayınlar, güvenli rota, 49 dokunma hedefi, can, puan, kamplar, kayıt biçimi ve çevrimdışı çalışma değiştirilmedi.
- [x] Görünür sürüm, test beklentileri ve build_version.txt Y90 olarak eşitlendi.


## Y91 — Tırmanış sahnesinde kesintisiz görünürlük
- [x] Durum mesajı dağ sahnesinin üstünden kaldırılarak dağ yüzeyinin hemen altındaki bağımsız, ince bir bilgi satırına taşındı.
- [x] Dağcı, bot temasları, 49 kaya tutamağı ve gerçek tırmanış izi artık durum bandının arkasında kalmaz.
- [x] Mobil ekranda okunabilir durum metni ve araç çubuğuyla görsel hiyerarşi korunur.
- [x] Açılış testi durum satırının dağ sahnesi dışında ve araç çubuğunun üstünde olduğunu doğrular.
- [x] 7×7 oyun mantığı, mayınlar, güvenli rota, canlar, puan, kamplar, yerel kayıt ve çevrimdışı çalışma değiştirilmedi.
- [x] Görünür sürüm, test beklentileri ve build_version.txt Y91 olarak eşitlendi.

## Y92 — İlk kez oynayanlar için gerçek oyun başlangıcı
- [x] İlk kez açılan oyunda tırmanış, sayı ipuçları, bayrak, iki kamp ve zirve kuralları açıklanır.
- [x] Oyun içinden her zaman açılabilen bir rehber düğmesi eklendi.
- [x] Dört ana dokunmatik kontrol kısa etiketlerle aynı alt çubukta toplandı: Bayrak, Yeni, Rehber, Menü.
- [x] Rehberin görüldüğü bilgisi yalnızca cihazda saklanır; çevrimdışı çalışır ve mevcut oyun kaydını değiştirmez.
- [x] Açılış testi rehberin, temel kontrollerin ve oyun hedefi açıklamalarının varlığını doğrular.
- [x] Mayın üretimi, güvenli rota, can, puan, kamp, zirve, seviye ilerlemesi ve mevcut kayıt yapısı korunur.
- [x] Görünür sürüm ve web servis çalışanı işareti Y92 olarak eşitlendi.


## Y93 — Güvenli tırmanış serisi ve ustalık puanları
- [x] Her güvenli kaya tutamağına ulaşmak 10 temel puan kazandırır; art arda üç güvenli adımda +15 seri bonusu verilir.
- [x] Aktif seri HUD üzerinde gösterilir; mayına basmak veya kampa varmak seriyi sonlandırır.
- [x] En iyi seri mevcut deneme boyunca takip edilir; yeni denemede sıfırlanır. Kayıt şeması ve çevrimdışı çalışma değişmez.
- [x] Oyun açılış testinde seri artışı, üçlü bonus, yeni deneme sıfırlaması ve HUD görünürlüğü doğrulanır.
- [x] Görünür sürüm ve build_version.txt Y93 olarak eşitlenir.


## Y94 — Mağaza ekonomisi için dengeli puan kazanımı
- [x] Güvenli kaya tutamağı ödülü 10 puandan 2 puana düşürüldü; her beş güvenli adımda yalnızca +3 seri bonusu verilir.
- [x] İlk kamp bonusu 100 puandan 10 puana, zirve tamamlama ödülü 500 puandan 25 puana indirildi.
- [x] Kazanılmış puanlar ve mevcut yerel kayıt alanları korunur; Google Play Billing veya ücretli servis eklenmez.
- [x] Otomatik oynanış testi iki adımın 4 puan, beş adımın toplam 13 puan verdiğini doğrular.
- [x] Görünür sürüm, test beklentileri ve build_version.txt Y94 olarak eşitlendi.
