# Rhythmo yeniden çalışma raporu

## A · Başlangıç ve ölçüm

`main@9db8518` temel alındı. Önceki turdaki iki derleme hatası, ders karşılaştırması bağlantısı, kısa kaynak etiketleri ve eski Atlas testi düzeltildi. Atlas testi dört sekmenin içeriğini ve taşma olmadığını denetliyor. Ders testinin tam ritim adları ve şok rehberi kontrolleri geçiyor. [İlk onarım](https://github.com/grkmcomert/Rythmo/commit/ecb553f)

| Doğrulama | Başlangıç | A onarımı sonrası |
| --- | --- | --- |
| Flutter paketleri | Başarılı | Başarılı |
| Flutter analizi | 2 hata, 4 uyarı, 32 bilgi | 0 hata, 0 uyarı, 32 bilgi |
| Flutter testleri | 35 geçen sonuç, 4 başarısız olay | 68 test geçti |
| Geçici dil kataloğu | — | 960 anahtar, 16 dilin her birinde 41 eksik |

Flutter 3.50.1 varsayılan analizinde kullanım ömrü bilgileri görünür. `flutter analyze --no-fatal-infos` hata ve uyarıları ayrı değerlendirir. Kısaltmaların ve çeviri bulgularının dil bazındaki sayıları `REWORK_INVENTORY.md` içinde. Ekran tasarımının denetim ölçütleri `DESIGN_PRINCIPLES.md` içinde.

## B · Tam adların uygulamaya bağlanması

34 İngilizce ders başlığı tam ad sözlüğüyle eşleştirildi ve `Rhythm.abbr` kaldırıldı. Paylaşılan bileşen ritim adlarını Atlas kartında, öğretim başlığında, seçeneklerde, sonuçlarda ve zayıf noktalarda satıra sığacak biçimde gösterir. İngilizce arayüz tek ad gösterir. Türkçe, Almanca ve Arapça ayrı ayrı sınandı. Şıklar karıştığında veya tekrar sorulduğunda doğru ritim kimliği korunur.

Yeni kaynak anahtarı bulunan 61 metin, dil dosyasında yeni değer yoksa önceki anahtardaki çeviriyi okumayı sürdürür. Bu uyumluluk eşlemesi geçicidir. `flutter test test/no_abbreviations_test.dart` kaynak ve dil dosyalarındaki kısaltmaları normal test paketinde denetliyor.

Faz B sonunda 77 Flutter testi geçti ve `lib/` ile 16 dil dosyasında kısaltma sayacı sıfır. 320 dp ve 1,5 metin ölçeğinde uzun ritim seçeneği, yanlış cevap geri bildirimi ve Devam düğmesi sınandı. Flutter analizinde 0 hata, 0 uyarı ve 34 kullanım ömrü bilgisi var. İngilizceyle aynı metin, katı yer tutucu farkı ve güncel kaynağa göre eksik çeviri sayaçları F kapsamında açık.

### Arapça tam adlar

Arapça dil varlığı ve karşılık gelen çalışma metinlerinde 79 girdi gözden geçirildi. Ritim adları açıldı. Arapça denetimi 0 kısaltma, 0 eksik kayıt, İngilizceyle aynı kalan 2 kayıt ve katı denetime göre 5 yer tutucu farkı bildiriyor. Yayımlanan varlık, süregelen `i18n_validate.dart --final` kontrolünde 0 hata ve 0 uyarı veriyor. Eski çalışma dosyalarının bölüm anahtarları yeni katalogla F aşamasında eşitlenecek.

### Almanca tam adlar

Almanca dil varlığı ve karşılık gelen çalışma metinlerinde 75 girdi gözden geçirildi. Almancaya özgü klinik kısaltmalar da kapsandığında denetim 0 kısaltma, 0 eksik, İngilizceyle aynı kalan 12 kayıt ve 0 yer tutucu farkı bildiriyor. Yayımlanan Almanca varlıkta `i18n_validate.dart --final` 0 hata ve Wenckebach özel adından gelen 1 uyarı veriyor.

### İspanyolca tam adlar

İspanyolca dil varlığı ve karşılık gelen çalışma metinlerinde 88 girdi güncellendi. Yayımlanan varlıkta `i18n_validate.dart --final` 0 hata, birebir aynı kalan iki ad için 2 uyarı veriyor. Tam ritim adları için yerel kısaltmalar da denetim kapsamına eklendi.

### Fransızca tam adlar

Fransızca dil varlığı ve karşılık gelen çalışma metinlerinde 75 girdi güncellendi. Yerel kısaltmalar dahil tarama sıfır bulgu verdi. `flutter build web --release` önceki dil kontrol noktasında başarıyla tamamlandı.

### İtalyanca tam adlar

İtalyanca dil varlığı ve karşılık gelen çalışma metinlerinde 90 girdi güncellendi. Yerel kısaltmalar da taranıyor. Saha ve vaka metinlerinin kapsamlı anadil ve klinik incelemesi açık.

### Brezilya Portekizcesinde tam adlar

Brezilya Portekizcesi dil varlığı ve karşılık gelen çalışma metinlerinde 80 girdi güncellendi. Yerel tekil ve çoğul kısaltmalar tam adlarla değiştirildi. Terminoloji denetimi bu dil için sıfır kısaltma bildirdi.

### Japonca tam adlar

Japonca dil varlığı ve karşılık gelen çalışma metinlerinde 76 girdi güncellendi. Sözcüklere bitişik yazılan kısaltmalar da kontrol edildi. Kısaltma ve yer tutucu sayaçları sıfır. `i18n_validate.dart --final` 0 hata, 0 uyarı verdi.

### Korece tam adlar

Korece dil varlığı ve karşılık gelen çalışma metinlerinde 76 girdi güncellendi. Tam adların ekleri de gözden geçirildi. Kısaltma ve yer tutucu sayaçları sıfır. `i18n_validate.dart --final` 0 hata, 0 uyarı verdi.

### Geleneksel Çince tam adlar

Geleneksel Çince dil varlığı ve karşılık gelen çalışma metinlerinde 76 girdi güncellendi. Kısaltma ve yer tutucu sayaçları sıfır. `i18n_validate.dart --final` 0 hata ve kaynakla aynı yazılan iki ilaç-ölçü girdisi için 2 uyarı verdi.

### Basitleştirilmiş Çince tam adlar

Basitleştirilmiş Çince dil varlığı ve karşılık gelen çalışma metinlerinde 83 girdi güncellendi. Çince kısa adlar ve tam adın içinde geçen karakter dizileri ayrı denetleniyor. `i18n_validate.dart --final` 0 hata, 0 uyarı verdi.

### Hintçe tam adlar

Hintçe dil varlığı ve karşılık gelen çalışma metinlerinde 88 girdi güncellendi. Kısaltma ve yer tutucu sayaçları sıfır. `i18n_validate.dart --final` 0 hata, 0 uyarı verdi.

### Endonezce, Hollandaca ve İsveççede tam adlar

Endonezce 88, Hollandaca 76 ve İsveççe 76 girdi güncellendi. Her dil ayrı commit'te kaydedildi. Üç dilde kısaltma ve yer tutucu farkı yok. `i18n_validate.dart --final` her dilde 0 hata verdi. Kalan uyarılar İngilizceyle aynı yazılan özel adlar ve ilaç-ölçü girdileriyle ilgili.

### Lehçe ve Rusçada tam adlar

Lehçe 79 ve Rusça 92 girdi güncellendi. İki dilin kısaltma ve yer tutucu sayaçları sıfır. Eski yayımlanan katalog üzerinde her iki dil de `i18n_validate.dart --final` denetimini 0 hata ve 0 uyarıyla geçti. Bu işlemlerle `lib/` ve 16 dil varlığında kısaltma sayacı sıfıra ulaştı.

## C · Türkçe kaynak metinler

TDK yazımı ve ortak terimler `i18n/glossary_tr.md` içinde. 34 ritmin öğretim ve vaka metni ritim başına ayrı commit ile gözden geçirildi. Öğretimde, geri bildirimde, boş durumlarda, bildirimlerde ve Pro akışında kısa cümleler kullanıldı. Türkçe mağaza açıklaması ile ilgili görsel altyazısı, Türkçe Atlas'ın 34 ritmini ve örnek şeritlerin niteliğini yansıtıyor. Mağaza metinleri depoda kaldı.

`hunspell` çalıştırılabilir dosyası ortamda yoktu. Türkçe kaynak taraması ve Flutter doğrulaması 77 geçen test, sıfır ritim kısaltması, 0 analiz hatası, 0 uyarı ve 34 kullanım ömrü bilgisi ile tamamlandı. Rastgele şık sırasına bağlı dar ekran testi, ekranda gerçekten dokunulabilen şıkkı seçecek şekilde onarıldı.

## D · Dersler ve etkileşimler

34 Türkçe ritim dersi giriş, şeritte uygulama, beş okuma ölçütü, mekanizma, ayırıcı karşılaştırma, nedenler, hasta bulguları ve saha vakası içeriyor. Önceki 14 vaka korundu. 20 yeni kurmaca vaka gözleme ve öyküye odaklandı. EKG şeridindeki üç seçim alanı temiz referans atımı kullanır. Ölçümde işaretlerin aralığı 25 mm/sn çizime bağlandı. Beş okuma adımı dokunarak sıralanır. Maskotta 12 doğru ve 12 yanlış yanıt tepkisi var. Kaçırılan soru ders sonunda bir kez döner ve konuma bağlı şerit bölgeleri dışındaki şıklar yer değiştirir.

Kullanıcı geri bildirimi üzerine öğretim metnini kelime sayısına göre sonraki ekrana taşıyan kural kaldırıldı. Bir başlığın maddeleri, şeması ve tabloları artık aynı kaydırılabilir ekranda kalır. EKG kâğıdı dersinin üç maddesi 320 dp genişlikte, 1,5 yazı ölçeğinde sınandı. 45 kelime ve üç madde hedefi uzun mevcut içeriklerde kaynak anlamı korunarak elle çalışılacak. 5–8 dakika hedefi gerçek kullanıcılarla henüz ölçülmedi.

Beş okuma adımı ve saha adımları numaralı olarak aynı başlık altında durur. Kaydırırken bölüm başlığı görünür ve dalga örnekleri kendi şeridinin altında açıklanır. Yeni soru üstten açılır ve uzun doğru cevap serilerinde XP ile kombo göstergeleri ayrı satırda kalır. 320 dp genişlik ve 1,5 yazı ölçeğinde Sinüs Sınavı ve Büyük Final son sorudan yıldız kaydına kadar sınandı. 382 öğretim bölümü üzerinde yapılan boşluk temelli ölçümde üçten fazla madde içeren bölüm sayısı Türkçe için 151'den 72'ye, İngilizce için 131'den 52'ye indi. 45 kelimeyi aşan bölüm sayısı Türkçede 72, İngilizcede 81. Ölçüm, numaralı adımları kelime toplamına ve kaynak notlarını bölüm içeriğine dahil eder.

119 Flutter testi geçti. Türkçe, İngilizce, Arapça ve Almanca 375 dp genişlikte ve 1,5 metin ölçeğinde taşma denetiminden geçti. Türkçe 34 ritimde 10–12 öğretim bölümü, 15–18 ilk tur sorusu ve 5–7 etkileşim türü ölçüldü. İngilizce ve diğer dillerdeki genişletilmiş ritim içeriği F aşamasında açılacak.

| Ritim | Bölüm | Soru | Etkileşim türü |
| --- | ---: | ---: | ---: |
| Normal Sinüs Ritmi | 10 | 16 | 7 |
| Sinüs Bradikardisi | 10 | 16 | 7 |
| Sinüs Taşikardisi | 10 | 16 | 7 |
| Sinüs Aritmisi | 10 | 16 | 7 |
| Sinüs Durması (Duraklaması) | 11 | 17 | 7 |
| Prematüre Atriyal Kontraksiyon | 10 | 16 | 7 |
| Gezgin Atriyal Pacemaker | 10 | 16 | 7 |
| Multifokal Atriyal Taşikardi | 10 | 16 | 7 |
| Atriyal Taşikardi | 11 | 17 | 7 |
| Atriyal Fibrilasyon | 12 | 18 | 7 |
| Atriyal Flutter | 12 | 18 | 7 |
| Supraventriküler Taşikardi | 11 | 17 | 7 |
| Junctional (Nodal) Ritim | 11 | 17 | 7 |
| Prematüre Junctional Kontraksiyon | 11 | 17 | 7 |
| Akselere Junctional Ritim | 11 | 17 | 7 |
| Prematüre Ventriküler Kontraksiyon | 11 | 17 | 7 |
| Ventriküler Bigemini | 10 | 16 | 7 |
| Ventriküler Trigemini | 10 | 16 | 7 |
| Kısa Ventriküler Taşikardi Salvosu | 11 | 17 | 7 |
| İdyoventriküler Ritim | 10 | 16 | 7 |
| Akselere İdyoventriküler Ritim | 10 | 16 | 7 |
| Ventriküler Taşikardi | 12 | 18 | 7 |
| Polimorfik Ventriküler Taşikardi | 11 | 17 | 7 |
| Torsades de Pointes | 12 | 18 | 7 |
| Ventriküler Fibrilasyon | 12 | 18 | 7 |
| Asistoli | 11 | 17 | 7 |
| Nabızsız Elektriksel Aktivite | 12 | 15 | 5 |
| Ağonal Ritim | 11 | 17 | 7 |
| 1. Derece AV Blok | 10 | 16 | 7 |
| 2. Derece AV Blok Mobitz 1 (Wenckebach) | 10 | 16 | 7 |
| 2. Derece AV Blok Mobitz 2 | 10 | 16 | 7 |
| 2:1 AV Blok | 11 | 17 | 7 |
| 3. Derece (Tam) AV Blok | 11 | 17 | 7 |
| Pacemaker Ritmi | 11 | 17 | 7 |

## Rhythmo adı

Giriş animasyonu, karşılama ekranı, uygulama içi ad, Android ve iOS etiketleri, web başlığı ve ikonları ile Fastlane mağaza metinleri aynı yazımı kullanıyor. Başlığın 30 karakter sınırına uyması için Hollanda mağazası başlığı `Rhythmo: Leer spelend ECG` oldu. 23 Fastlane başlığı mağaza kaynak dosyasıyla karşılaştırıldı. Klinik bilgilendirme satırının 16 canlı dildeki çevirisi yeni kaynak anahtarına taşındı. 320 dp genişlikte ve 1,5 yazı ölçeğinde açılış, karşılama ve ana ekran doğrulandı.

## F · İngilizce kaynak kontrol noktası

İngilizce ders yolunda ve Atlas'ta 34 ritim açıldı. Bunların tümünde mekanizma, hasta bulguları, hatırlama notu, saha notu ve ayırıcı uyarı var. 15 ritimde şekil varyantları, 11 ritimde beş ortak şok rehberinden biri gösteriliyor. Türkçe ve İngilizce temel dersler aynı beş ek uygulama sayfasını kullanıyor. Önceki sürümden gelen İngilizce ve Türkçe kayıtlar yeni derslere erişebiliyor. Bu dersler tamamlanana kadar eski kullanıcıların sınav sorularına eklenmiyor. İngilizce açılışından önce var olan 16 çeviri, 23 ritimlik yolu kullanmaya devam ediyor.

Yeni katalog 1.936 anahtar içeriyor. Önceki 922 anahtarlık yayımlanmış katalog, çeviriler tamamlanana kadar uygulama varlıklarıyla birlikte ayrı doğrulanıyor. Genişletilmiş kaynakta 16 dilin her birinde 829 doğrudan ve 61 eski anahtar eşleşmesi var. Dil başına 1.046 anahtar eksik. 131 uygulama testi başarılı.

İngilizce ve Türkçe şok rehberi, yetişkin algoritmasındaki bifazik başlangıç değerlerine göre güncellendi. Maddeler cihaz ve kurum protokolüne başvurmayı belirtir. Klinik editörün yeni İngilizce saha notlarını ve güncellenen Türkçe atriyal fibrilasyon, atriyal flutter ve supraventriküler taşikardi öğretimini incelemesi gerekiyor. [AHA 2025 elektriksel kardiyoversiyon algoritması](https://cpr.heart.org/-/media/CPR-Files/CPR-Guidelines-Files/2025-Algorithms/Algorithm-ACLS-Electrical-Cardioversion-250514.pdf#page=1)

### Almanca

1.046 yeni Almanca çeviri eklendi ve 61 önceki çeviri güncel anahtara taşındı. Aynı kalan sekiz etiket yerelleştirildi. Almanca 34 ritim ve bütün yeni temel ders sayfalarını açıyor. Katalogdaki 1.936 anahtarın eksik, yer tutucu, kısaltma ve izin listesi dışı İngilizce tekrar sayacı sıfır. 30 rastgele örnek İngilizceye geri çevrilip karşılaştırıldı. Almanca taşma denetimi 320, 360 ve 430 dp'de hem 1,0 hem 1,5 yazı ölçeğinde geçti. Atlas'ın dört sekmesi Almanca doğrulandı ve 140 Flutter testi geçti. Bağımsız anadil ve klinik incelemeleri açık. [Almanca örnek incelemesi](i18n/work/de/REWORK_REVIEW.md)

Tarayıcı denemesinde mevcut yerelleştirme hatası ortaya çıktı. JavaScript'in sayı hassasiyeti çeviri anahtarını değiştiriyor ve dosya yüklense bile metin İngilizceye dönüyordu. Yerel uygulama, web ve çeviri araçları aynı anahtar hesabını paylaşıyor. Dört yayımlanmış anahtarın yerel Dart ve derlenmiş JavaScript çıktıları eşleşti. Gerçek tarayıcıda Almanca karşılama, ana menü, 34 ritimlik Atlas, Sinuspause kartı ve mekanizma sekmesi açıldı. 141 Flutter testi geçti.

### İspanyolca

1.046 yeni İspanyolca çeviri eklendi ve 61 önceki çeviri güncel anahtara taşındı. İngilizceyle aynı kalan dört ölçüt yerelleştirildi. 34 ritim ile yeni temel ders sayfaları, vaka soruları ve dört Atlas sekmesi erişilebilir. 1.936 katalog anahtarında eksik, yer tutucu, kısaltma ve izin listesi dışı İngilizce tekrar sayacı sıfır. 30 örnek geri çevrildi. Taşma denetimi 320, 360 ve 430 dp'de 1,0 ve 1,5 yazı ölçeğiyle geçti. Almanca ve İspanyolca soru üretimi, eski kullanıcı ilerlemesi ve dört Atlas sekmesi dahil 154 Flutter testi geçti. Bağımsız anadil ve klinik incelemeleri açık. [İspanyolca örnek incelemesi](i18n/work/es/REWORK_REVIEW.md)

### Fransızca

1.046 yeni Fransızca çeviri eklendi. 61 önceki çeviri güncel anahtara taşındı. Aynı kalan 14 etiket ve yanıt yerelleştirildi. Ölçüm ve birimden oluşan ifadeler izin listesinde korunuyor. 34 ritim, genişletilmiş temel dersler ve dört Atlas sekmesi erişilebilir. 1.936 katalog anahtarında eksik, yer tutucu, kısaltma ve izin listesi dışı İngilizce tekrar sayacı sıfır. 30 örnek geri çevrildi. Altı ekran ve ölçek birleşiminde taşma görülmedi. Fransızca soru üretimi, eski kullanıcı ilerlemesi ve dört Atlas sekmesi dahil 165 Flutter testi geçti. Bağımsız anadil ve klinik incelemeleri açık. [Fransızca örnek incelemesi](i18n/work/fr/REWORK_REVIEW.md)

### İtalyanca

1.046 yeni İtalyanca çeviri eklendi ve 61 eski çeviri güncel anahtara taşındı. Önceki katalogdaki bir yer tutucu farkı düzeltildi. 34 ritim, yeni temel dersler ve dört Atlas sekmesi erişilebilir. 1.936 katalog anahtarında eksik, yer tutucu, kısaltma ve izin listesi dışı İngilizce tekrar sayacı sıfır. 30 örnek geri çevrildi. Altı ekran ve yazı ölçeği birleşiminde taşma görülmedi. Kayıt uyumluluğu sınaması mevcut 18 uygulama dilinin tamamında çalışıyor. 198 Flutter testi geçti. Bağımsız anadil ve klinik incelemeleri açık. [İtalyanca örnek incelemesi](i18n/work/it/REWORK_REVIEW.md)

### Arapça

1.046 yeni Arapça çeviri eklendi ve 61 eski çeviri güncel anahtara taşındı. Önceki katalogdaki beş sayılı metin, sayının her durumda gösterilmesi için düzeltildi. 34 ritim, yeni temel dersler ve dört Atlas sekmesi erişilebilir. 1.936 katalog anahtarında eksik, yer tutucu, kısaltma ve izin listesi dışı İngilizce tekrar sayacı sıfır. 30 örnek geri çevrildi. Sağdan sola altı ekran ve yazı ölçeği birleşiminde taşma görülmedi. 207 Flutter testi geçti. Bağımsız anadil ve klinik incelemeleri açık. [Arapça örnek incelemesi](i18n/work/ar/REWORK_REVIEW.md)

### Hintçe

1.046 yeni Hintçe çeviri eklendi ve 61 eski çeviri güncel anahtara taşındı. 34 ritim, yeni temel dersler ve dört Atlas sekmesi erişilebilir. 1.936 katalog anahtarında eksik, yer tutucu, kısaltma ve izin listesi dışı İngilizce tekrar sayacı sıfır. 30 örnek geri çevrildi. Altı ekran ve yazı ölçeği birleşiminde taşma görülmedi. 216 Flutter testi geçti. Bağımsız anadil ve klinik incelemeleri açık. [Hintçe örnek incelemesi](i18n/work/hi/REWORK_REVIEW.md)

### Endonezce

1.046 yeni Endonezce çeviri eklendi ve 61 eski çeviri güncel anahtara taşındı. Önceki katalogda İngilizceyle aynı bırakılmış 11 girdi yerelleştirildi. 34 ritim, yeni temel dersler ve dört Atlas sekmesi erişilebilir. 1.936 katalog anahtarında eksik, yer tutucu, kısaltma ve izin listesi dışı İngilizce tekrar sayacı sıfır. Doğrulayıcı, yerleşik ritim adı Torsades de Pointes için bir bilgi uyarısı verir. 30 örnek geri çevrildi. Altı ekran ve yazı ölçeği birleşiminde taşma görülmedi. 225 Flutter testi geçti. Bağımsız anadil ve klinik incelemeleri açık. [Endonezce örnek incelemesi](i18n/work/id/REWORK_REVIEW.md)

### Japonca

1.046 yeni Japonca çeviri eklendi ve 61 eski çeviri güncel anahtara taşındı. Önceki katalogda İngilizce kalan bir onay düğmesi yerelleştirildi. 34 ritim, yeni temel dersler ve dört Atlas sekmesi erişilebilir. 1.936 katalog anahtarında eksik, yer tutucu, kısaltma ve izin listesi dışı İngilizce tekrar sayacı sıfır. 30 örnek geri çevrildi. Altı ekran ve yazı ölçeği birleşiminde taşma görülmedi. 234 Flutter testi geçti. Bağımsız anadil ve klinik incelemeleri açık. [Japonca örnek incelemesi](i18n/work/ja/REWORK_REVIEW.md)

### Korece

1.046 yeni Korece çeviri eklendi ve 61 eski çeviri güncel anahtara taşındı. 34 ritim, yeni temel dersler ve dört Atlas sekmesi erişilebilir. 1.936 katalog anahtarında eksik, yer tutucu, kısaltma ve izin listesi dışı İngilizce tekrar sayacı sıfır. 30 örnek geri çevrildi. Altı ekran ve yazı ölçeği birleşiminde taşma görülmedi. 243 Flutter testi geçti. Bağımsız anadil ve klinik incelemeleri açık. [Korece örnek incelemesi](i18n/work/ko/REWORK_REVIEW.md)

### Hollandaca

1.046 yeni Hollandaca çeviri eklendi, 61 eski çeviri güncel anahtara taşındı ve İngilizce kalan 14 metin yerelleştirildi. 34 ritim, yeni temel dersler ve dört Atlas sekmesi erişilebilir. 1.936 katalog anahtarında eksik, yer tutucu, kısaltma ve izin listesi dışı İngilizce tekrar sayacı sıfır. 30 örnek geri çevrildi. Altı ekran ve yazı ölçeği birleşiminde taşma görülmedi. 252 Flutter testi geçti. Bağımsız anadil ve klinik incelemeleri açık. [Hollandaca örnek incelemesi](i18n/work/nl/REWORK_REVIEW.md)

### Lehçe

1.046 yeni Lehçe çeviri eklendi, 61 eski çeviri güncel anahtara taşındı ve İngilizce kalan üç arayüz metni yerelleştirildi. 34 ritim, yeni temel dersler ve dört Atlas sekmesi erişilebilir. 1.936 katalog anahtarında eksik, yer tutucu, kısaltma ve izin listesi dışı İngilizce tekrar sayacı sıfır. 30 örnek geri çevrildi. Altı ekran ve yazı ölçeği birleşiminde taşma görülmedi. 261 Flutter testi geçti. Bağımsız anadil ve klinik incelemeleri açık. [Lehçe örnek incelemesi](i18n/work/pl/REWORK_REVIEW.md)

### Brezilya Portekizcesi

1.046 yeni Brezilya Portekizcesi çevirisi eklendi, 61 eski çeviri güncel anahtara taşındı ve İngilizce kalan üç metin yerelleştirildi. 34 ritim, yeni temel dersler ve dört Atlas sekmesi erişilebilir. 1.936 anahtarda eksik, yer tutucu, kısaltma ve izin listesi dışı İngilizce tekrar sayacı sıfır. Eski doğrulayıcının tek uyarısı izin listesindeki Torsades de Pointes adıdır. 30 örnek geri çevrildi. Altı ekran ve yazı ölçeği birleşiminde taşma görülmedi. 270 Flutter testi geçti. Bağımsız anadil ve klinik incelemeleri açık. [Brezilya Portekizcesi örnek incelemesi](i18n/work/pt-BR/REWORK_REVIEW.md)

### Rusça

1.046 yeni Rusça çeviri eklendi, 61 eski çeviri güncel anahtara taşındı ve İngilizce kalan bir dil etiketi yerelleştirildi. 34 ritim, yeni temel dersler ve dört Atlas sekmesi erişilebilir. 1.936 anahtarda eksik, yer tutucu, kısaltma ve izin listesi dışı İngilizce tekrar sayacı sıfır. 30 örnek geri çevrildi. Altı ekran ve yazı ölçeği birleşiminde taşma görülmedi. 283 Flutter testi geçti. Bağımsız anadil ve klinik incelemeleri açık. [Rusça örnek incelemesi](i18n/work/ru/REWORK_REVIEW.md)

### İsveççe

1.046 yeni İsveççe çeviri eklendi, 61 eski çeviri güncel anahtara taşındı ve İngilizce kalan dokuz etiket yerelleştirildi. 34 ritim, yeni temel dersler ve dört Atlas sekmesi erişilebilir. 1.936 anahtarda eksik, yer tutucu, kısaltma ve izin listesi dışı İngilizce tekrar sayacı sıfır. 30 örnek geri çevrildi. Altı ekran ve yazı ölçeği birleşiminde taşma görülmedi. 292 Flutter testi geçti. Bağımsız anadil ve klinik incelemeleri açık. [İsveççe örnek incelemesi](i18n/work/sv/REWORK_REVIEW.md)

### Basitleştirilmiş Çince

1.046 yeni Basitleştirilmiş Çince çeviri eklendi, 61 eski çeviri güncel anahtara taşındı ve İngilizce kalan bir dil etiketi yerelleştirildi. 34 ritim, yeni temel dersler ve dört Atlas sekmesi erişilebilir. 1.936 anahtarda eksik, yer tutucu, kısaltma ve izin listesi dışı İngilizce tekrar sayacı sıfır. 30 örnek geri çevrildi. Altı ekran ve yazı ölçeği birleşiminde taşma görülmedi. 301 Flutter testi geçti. Bağımsız anadil ve klinik incelemeleri açık. [Basitleştirilmiş Çince örnek incelemesi](i18n/work/zh-Hans/REWORK_REVIEW.md)

### Geleneksel Çince

1.046 yeni Geleneksel Çince çeviri eklendi, 61 eski çeviri güncel anahtara taşındı ve beş ilaç etiketi yerelleştirildi. İlk taslağın ardından Tayvan klinik terminolojisi uygulandı, 198 satır yeniden yazıldı ve 1.046 satırın sayı dizileri kaynak taslakla doğrulandı. 34 ritim, yeni temel dersler ve dört Atlas sekmesi erişilebilir. 1.936 anahtarda eksik, yer tutucu, kısaltma ve izin listesi dışı İngilizce tekrar sayacı sıfır. 30 örnek geri çevrildi. Altı ekran ve yazı ölçeği birleşiminde taşma görülmedi. 310 Flutter testi geçti. Bağımsız anadil ve klinik incelemeleri açık. [Geleneksel Çince örnek incelemesi](i18n/work/zh-Hant/REWORK_REVIEW.md)

16 çeviri dilinde güncel katalogdaki 30.976 dil ve metin eşleşmesinin tamamı mevcut. Katalogdaki 1.936 Türkçe ve 1.936 İngilizce kaynak alanının tamamı dolu.

## E · Ekranlar ve erişilebilirlik

Aralıklar, köşe yarıçapları ve 200 ms geçişler tema üzerinden paylaşılıyor. Ana öğrenme yolunun gövdesi ile alt gezinmenin yerleşimi eski sürümle aynı. Atlas ve ders başlıklarında metin dar ekran için satıra sarılıyor. Tarayıcıda yeni Atlas listesi ve normal sinüs ritmi kartı açıldı, hareketli şerit durduruldu.

Ücretsiz hesaplar Atlas'taki beş sinüs ritminin tüm kart sekmelerini açabilir. Diğer ritimler listede ad ve şerit önizlemesiyle görünür. Ücretsiz hesap bu kartlardan birine dokunduğunda Pro teklifi açılır. Üyelik etkinleşince teklif kapatıldığında seçilen karta geçilir. Ders içine yerleştirilen ritim referansları kendi öğretim akışlarından açılır.

| Ekran | Önceki görünüm ve değişiklik |
| --- | --- |
| Ders kapağı | Kalın gölgeli simge yerine hafif renkli simge. Soru sayısı açılan dersle eşleşiyor. |
| Açılış | Büyük yazıda marka birkaç satıra taşabiliyordu. Aynı animasyonda marka genişliğe sığıyor. |
| İlk karşılama | Marka ve dil düğmesi daha dar yerleşime uyuyor. |
| Alıştırmalar | Maskot ve yedi renkli kutuların yerinde tek başlık ve benzer çalışma satırları var. |
| Ders akışı | Ortak aralıklar kullanılıyor. Hareketi azaltma ayarı geçişe ve yanıt flaşına uygulanıyor. |
| Öğretim | Bir konunun metni, şeridi ve tablosu aynı kaydırılabilir bölümde kalıyor. |
| Soru ve seçenekler | Ağır kart gölgelerinin yerini odaklanabilir seçimler ve daha ince kenarlar aldı. |
| Ders geri bildirimi | Gerekçe kaydırılabiliyor. İlerleme düğmesi sabit kalıyor. |
| Ders sonucu ve yeni rozetler | Daha küçük maskot, daha kısa yıldız geçişi ve görünür sonuç başlığı kullanılıyor. |
| Ders başarısızlığı | Küçük ekranda içerik kaydırılabiliyor ve tekrar düğmesi sabit. |
| Atlas ritim listesi | Dar alanlarda şerit tam genişliğe taşınıyor. Ad her zaman okunaklı. |
| Atlas koleksiyonu | Soluk kartlar yerine görünür şerit, sayısal ilerleme ve açık koleksiyon durumu var. |
| Ritim kartı ve dört sekme | Şerit ve sekmeler başlığın hemen altında. Dar görünümde sekmeler iki sıraya geçiyor. |
| Ritim detay rotası | Tanınan geri dönüş düğmesi ve kart başlığı kullanılıyor. |
| Ritim tanıtımı | İkinci karşılama konuşması kaldırıldı. Öğrenci doğrudan ritmin kartını görüyor. |
| Kaynaklar | Kaynak satırlarında uzun başlık ve künyeler sarılıyor. Liste başlığı klavyeyle açılabiliyor. |
| Şerit karşılaştırması | Geniş alanda iki şerit yan yana. Dar alanda ikisi tam genişlikte alt alta. |
| Rozetler | Üçlü ızgaranın yerinde, uzun adları kesmeyen bir liste var. |
| Zayıf noktalar | Başlık satırı ve uzun ritim adları kullanılabilir genişliği paylaşıyor. |
| Profil | Daha küçük maskot ve daha hafif ayar kartları var. Rozet başlığı ve üyelik etiketi sarılıyor. |
| Dil seçimi | Dil düğmesi odağı destekliyor. Arama alanında kalıcı etiket var. |
| Ad seçimi | Alan etiketi girişte görünür kalıyor ve hata kontrastı iyileşti. |
| Sıralama | Hafta ve tüm zamanlar seçenekleri seçili durumu bildiriyor. Kendi sıran ayrı kartta. |
| Günlük görevler | Kalan süre ve sandık durumu görünür. Azaltılmış harekette sandık çağrısı sabit. |
| 60 saniye turu | Süre metni kesilmiyor. Puan ve kalan süre görsel odağı taşıyor. |
| Bildirim ve ödüller | Geçiş 200 ms. Hareketi azaltma etkinse konfeti kapalı. |
| Üyelik | Planlar ve fiyatlar aynı sıra ve işlevde. Pro onayı küçük ekranda kaydırılabiliyor. |

127 Flutter testi geçti. Türkçe, İngilizce, Arapça ve Almancada 320, 360 ve 430 dp genişlikler, 1,0 ve 1,5 yazı ölçeğiyle taşma denetiminden geçti. Atlas'ın dört sekmesi altı ekran ve yazı kombinasyonunda ayrıca açıldı. Web önizleme üretim derlemesi başarılı.

## G · Son doğrulama

| Denetim | Sonuç |
| --- | --- |
| Flutter testleri | 314 geçti |
| Yerleşim | 18 dil × 6 boyut/ölçek birleşimi. 108 denetimde taşma yok. |
| Çeviri ve ritim kısaltmaları | 16 dilde eksik, yer tutucu farkı, izin dışı İngilizce tekrar ve kısaltma sayıları sıfır. Dart kaynağında ritim kısaltması sıfır. |
| Katalog | Yeniden üretimde 1.936 anahtar ve bölüm eşleşti. |
| Varsayılan Flutter analizi | 0 hata, 0 uyarı, 38 kullanım ömrü bildirimi. Varsayılan komut bu yüzden 1 dönüyor. |

Normal ve ücretsiz hesap web derlemeleri açıldı. Türkçe ilk karşılama, Arapça temel ders ve soru geri bildirimi, İngilizce dil geçişi ve dört Atlas sekmesi ile Almanca arayüz doğrulandı. Ayrı yerel test kayıtlarıyla Normal Sinüs Ritmi dersinde şerit sorusu yanıtlandı, Sinüs Sınavı ve 16 soruluk Büyük Final ders yolundan açıldı. Her iki sınavın bitişi ve yıldız yazımı Flutter testinde doğrulandı. Ücretsiz önizlemede Sinüs Durması kartının saha notları açıldı ve ilk atriyal karta dokununca Pro teklifi geldi. Tarayıcı önizlemesinde mağaza işlemleri devre dışı.

Eski ders ve rozet kimlikleriyle ücretsiz ve Pro kayıtlar 18 dilde sınandı. Önceden öğrenilmemiş yeni ritimler eski kayıtların sınavlarına dahil edilmedi. Çeviri varlıkları güncel katalogla birleştirildi. Bir anahtarı eksik deneme dosyası mevcut çeviriyi değiştirmeden durdu. Eski parçalı çeviri paketinin de yeni dosyaların üzerine yazmadığı doğrulandı.

Kararların özeti `REWORK_QUESTIONS.md` dosyasında. Hallmark ilkeleri Flutter ekranlarına uyarlandı. Ana menü ve ilerleme yoluna ait mevcut yapı ile kayıt anahtarları korundu. Flutter 3.50.1'in yerel paket çözümlemesi dalın kilit dosyasına alınmadı. Analiz bildirimlerinin 37'si Material ve yerelleştirme taşımasına, biri reklam SDK'sına ait. Son iki doğrulama konusu gerçek kullanıcılarla ders süresi ve bağımsız içerik incelemeleridir.

## Klinik inceleme gerekenler

- Polimorfik ventriküler taşikardi ve Torsades de Pointes saha rehberindeki değişiklikleri klinik editör, özellikle devam eden atak ile kendiliğinden biten atak ayrımı ve Türkçe vaka seçenekleri için doğrulamalı. Başlangıç onarımı mevcut doz ve enerji değerlerine dokunmadı. [AHA 2025 yetişkin ileri yaşam desteği, bölüm 16](https://cpr.heart.org/en/resuscitation-science/cpr-and-ecc-guidelines/adult-advanced-life-support)
- Türkçe derin içerik, önceki saha notları ve şok enerjisi satırlarının kaynaklarla kapsamlı karşılaştırması son klinik inceleme listesinde açık.
- Normal sinüs ritmini diğer tüm ritimlerin çıkış noktası gibi gösteren hafıza cümlesi, sinüs duraklaması ile sinüs durmasının birlikte adlandırılması ve daha eski kardiyoversiyon enerji aralıkları için klinik editör kararı gerekli. Türkçe üslup turunda bu iddialar korundu.

- Kurmaca değerlendirme vakaları ve ritim girişleri klinik editör tarafından incelenmeli. Yeni vaka kimlikleri `nsr`, `sinTachy`, `sinArr`, `pac`, `wap`, `mat`, `at`, `flutter`, `junctional`, `pjc`, `accJunc`, `pvc`, `bigeminy`, `trigeminy`, `nsvt`, `idio`, `av1`, `mobitz1`, `mobitz2` ve `paced`. [AHA 2025 yetişkin ileri yaşam desteği](https://cpr.heart.org/en/resuscitation-science/cpr-and-ecc-guidelines/adult-advanced-life-support) · [ACC/AHA/HRS bradikardi ve iletim kılavuzu](https://www.acc.org/Guidelines/Guidelines/2018/11/05/06/18/Bradycardia-and-Cardiac-Conduction-Delay)

## Anadil incelemesi gerekenler

Türkçe ve İngilizce kaynak metinleri ile `ar`, `de`, `es`, `fr`, `hi`, `id`, `it`, `ja`, `ko`, `nl`, `pl`, `pt-BR`, `ru`, `sv`, `zh-Hans` ve `zh-Hant` canlı çevirilerinin yeni kapsamını bağımsız anadil okuyucuları henüz incelemedi.
