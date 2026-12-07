# Rhythmo: EKG ritimlerini oyunla öğren

Maskot **Pulsi**. Türkçe ve İngilizce (cihaz Türkçeyse Türkçe, değilse İngilizce; Profil > Dil'den değişir). Öğretici sayfalar, 23 ritim, canlı monitör şeritleri, quizler, sesler, müzik, XP/seri, haftalık ve tüm zamanlar sıralaması, rozetler, reklamlar ve Pro üyelik.

## 1. Kurulum

Zip yalnızca bizim yazdığımız dosyaları içerir. `android/` ve `ios/` klasörlerini Flutter üretir, `tool/platform_setup.dart` içine AdMob kimliklerini, uygulama adını ve izinleri yazar.

```
Windows:   kur.bat
Mac/Linux: ./kur.sh
```

Sonra `flutter run`. Paket adı / bundle id: `com.grkmcomert.rythmo`. Android'de `minSdk` 23, iOS'ta hedef 13.0 yapılır.

`pubspec.yaml` sürümleri tutmazsa: `flutter pub upgrade --major-versions`.

## 2. Yayından önce yapılacaklar (kod yapamaz, sen yapacaksın)

1. **Firebase konsolu**: Authentication > Sign-in method > **Anonymous** aç. Firestore Database oluştur, `firestore.rules` içeriğini Rules sekmesine yapıştırıp Publish et. Kurallar olmadan sıralama çalışmaz (varsayılan kurallar ya her şeyi açar ya her şeyi kapatır).
2. **RevenueCat**: Entitlement tanımlayıcısı `ritmo_pro`. **Current** offering içinde `$rc_weekly` → `rythmo.weekly`, `$rc_monthly` → `rythmo.monthly`, `$rc_annual` → `rythmo.yearly` paketleri olmalı ve üç ürün de `ritmo_pro` entitlement'ına bağlanmalı. Fiyatlar ve ürün kimlikleri koda yazılmaz, SDK'dan gelir. Android için ayrı bir Google Play uygulaması ekleyip `goog_...` anahtarını `lib/config.dart` > `Cfg.rcGoogle` içine yaz. Boş kalırsa Android'de satın alma kapalıdır.
3. **Mağaza ürünleri**: App Store Connect'te "Rhythmo Pro" abonelik grubu ve üç ürün hazır (adlar ve açıklamalar TR/EN girildi). Kalan: her ürüne fiyat, inceleme ekran görüntüsü ve inceleme notu.
4. **Gizlilik politikası ve destek**: https://grkmcomert.github.io/rythmo/privacy.html ve https://grkmcomert.github.io/rythmo/ (kaynak: `grkmcomert.github.io` deposu, `rythmo/` klasörü). `Cfg.privacyUrl` ayarlı.
5. **AdMob**: iOS ve Android uygulamalarını mağazaya yükledikten sonra AdMob'da mağaza listesine bağla. Avrupa için AdMob > Privacy & messaging bölümünden onay (GDPR) mesajını oluştur ve yayınla; yoksa AB'de reklam gelmez. iOS için aynı yerde izleme (ATT) mesajı da açabilirsin.
6. **iOS**: Apple Developer'da App ID için In-App Purchase yeteneği açık olmalı. Xcode'da takımını seç.
7. **Android imzalama**: release için keystore üret ve `android/app/build.gradle(.kts)` içine bağla (Flutter belgelerindeki "Build and release an Android app").
8. Debug modda reklamlar Google'ın test reklamlarıdır, gerçek kimlikler yalnızca release derlemede kullanılır. Kendi reklamına debug dışında tıklama.

## 3. Pro neleri açar

Ücretsiz: Bölüm 1-3, atlas (şerit, özellikler, ayırt etme ipuçları), "Her Şeyden Biraz" alıştırması, ilk 3 rozet, banner reklam (yalnızca ana sekmelerde, ders sırasında asla), kalpler bitince reklam izleyerek devam, ders sonunda reklamla çift XP.
Pro: tüm bölümler ve final, **"Sahada ne yapılır?"** notları ve vaka soruları (ilaç, şok, pacing), sınırsız kalp, "Şok mu, Değil mi?" turu ve tüm alıştırmalar, zayıf nokta analizi, **Vaka Antrenmanları** (7 vaka: kalp durması, şoklanamayan arrest, torsades, dar ve geniş QRS'li taşikardi, hızlı atriyal fibrilasyon, tam blok; Usta Sınavı bölümünde finalden önce ders olarak, Alıştırma'da tekrar için), **Sınav Modu** (20 soru, 12 dakika, %80 geçer), **Cep Kartı**, 15 rozet ve **hiç reklam yok** (banner ve ödüllü reklamlar yüklenmez bile). Pro üyede bozulan seri reklamsız kurtarılır.
Ücretsiz/Pro sınırı: `course.dart` > `kFreeUnits` (2: Temeller + Sinüs Ritimleri; Pro ipuçları `proHintsVisible` ile ücretsiz bölümler bitene kadar gizlenir); saha notu kilidi `screens_atlas.dart` > `FieldPanel`, vaka soruları `course.dart` > `QuizBuilder.scenario`.

Elde tutma (`lib/extras.dart`): günün ritmi (tarihten türeyen tek soru, paylaşılabilir sonuç), hata defteri (yanlış ritim 1, 3, 7, 14 gün aralıkla tekrar sorulur), seri kurtarma (dün kaçırılan gün; ücretsizde reklamla, haftada bir), 60 saniye sonucunda arkadaşa meydan okuma, en zayıf ritmin adıyla kişisel hatırlatma. Profil > Resüsitasyon protokolü: AHA ya da ERC; kalp durması ilaç zamanlaması iki kılavuza göre de gösterilir.

Oyun döngüsü: kombo, sandık, günlük görevler ve lig kuralları `lib/game.dart`; ekranları (sandık, görev listesi, kutlama, 60 saniye modu, lig kartı) `lib/screens_game.dart`; kalıcı sayaçlar (seri koruma, altın kalp, rekorlar, lig, görev ilerlemesi) `lib/state.dart`.

İçerik testleri: `flutter test` (TR/EN eşleşmesi, her sorunun geçerliliği, sentezlenen şeritlerin anlatılan hızlara uyması).

## 4. Sıralama nasıl çalışır

İlk açılışta kullanıcı adı sorulur (2-16 karakter, küfür filtresi var). Anonim Firebase girişiyle `users/{uid}` (tüm zamanlar) ve `weeks/{ISO hafta}/users/{uid}` (haftalık) belgelerine XP yazılır. Kurallar yalnızca kendi belgesine yazmaya ve XP'nin azalmamasına izin verir. Bu hileyi tamamen engellemez: kötü niyetli biri istemciyi değiştirip yüksek XP yazabilir. Ciddi bir yarışma yapacaksan sunucu tarafı doğrulama (Cloud Functions) gerekir.

## 5. Dosya haritası

| Dosya | Ne yapar |
|---|---|
| `lib/main.dart` | Başlangıç: ilerleme, dil, ses; ağ servisleri arka planda |
| `lib/config.dart` | Tüm anahtarlar ve reklam kimlikleri |
| `lib/l10n.dart` | `t('Türkçe', 'English')` yardımcısı ve dil durumu |
| `lib/rhythms.dart`, `rhythms_en.dart` | Ritim içerikleri (TR / EN) |
| `lib/course.dart` | Bölümler, dersler, öğretici sayfalar, soru üretici |
| `lib/rhythm_deep.dart` | Her ritim için "Nasıl oluşur?", "Neden olur?", "Hastada ne görürsün?" ders sayfaları (Türkçe; İngilizcesi `rhythm_deep_en.dart`, diğer diller `assets/i18n` çevirileriyle) |
| `lib/sources.dart` | Kılavuz künyeleri; atlas kartındaki "Bilgi doğruluğu" bölümü ve etiketleri buradan beslenir |
| `lib/teach.dart` | EKG kâğıdı ve kalp iletim diyagramları |
| `lib/synth.dart`, `strip.dart` | Ritim dalgası üretimi ve monitör şeridi |
| `lib/ads.dart` | AdMob: banner, ödüllü geçiş, onay formu |
| `lib/store.dart` | RevenueCat: tek merkez, `ritmo_pro`, satın alma ve geri yükleme |
| `lib/reminders.dart`, `notif_text.dart` | Hatırlatma ve geri dönüş bildirimleri, dile göre metinler |
| `lib/cloud.dart` | Firebase: anonim giriş, sıralama |
| `lib/screens_*.dart` | Ekranlar |
| `tool/platform_setup.dart` | Android/iOS ayarlarını yazar |
| `firebase/` | Konsoldan indirdiğin yapılandırma dosyaları (uygulama bunlara ihtiyaç duymaz, anahtarlar `firebase_options.dart` içinde) |


## 6. iOS derleme (GitHub Actions)

`.github/workflows/ios-release.yml`: GitHub > Actions > **iOS IPA** > Run workflow. İmzalama Codemagic'teki gibi App Store Connect API anahtarıyla otomatik yapılır (`codemagic-cli-tools`): dağıtım sertifikası ve App Store profili yoksa oluşturulur. Derleme numarası TestFlight'taki son numaranın bir fazlasıdır. IPA, çalıştırmanın **Artifacts** bölümüne konur; "TestFlight'a yükle" açıksa doğrudan App Store Connect'e de yüklenir.

Repository secret'ları (Settings > Secrets and variables > Actions):

| Secret | Değer |
|---|---|
| `APP_STORE_CONNECT_ISSUER_ID` | App Store Connect > Users and Access > Integrations > Issuer ID |
| `APP_STORE_CONNECT_KEY_IDENTIFIER` | API anahtarının Key ID'si (`AuthKey_<KEY_ID>.p8`) |
| `APP_STORE_CONNECT_PRIVATE_KEY` | `.p8` dosyasının tüm içeriği |
| `CERTIFICATE_PRIVATE_KEY` | Dağıtım sertifikasının RSA özel anahtarı: `openssl genrsa -traditional 2048` çıktısı. Kaybetme; değişirse yeni sertifika oluşturulur. |

### Mağaza sayfası (metinler ve ekran görüntüleri)

`.github/workflows/app-store-listing.yml`: GitHub > Actions > **App Store mağaza sayfası** > Run workflow. 23 mağaza yerelinde `fastlane/metadata/<yerel>/*.txt` metinlerini ve `fastlane/screenshots/<yerel>/` ekran görüntülerini App Store Connect’e yükler: `1.jpg`–`9.jpg` iPhone 6,9" (1290×2796), `ipad_1.jpg`–`ipad_9.jpg` iPad 13" (2048×2732). Uygulama iPad’i desteklediği için iPad seti zorunludur. Apple Silicon Mac’ler iPad setini gösterir. Aynı dosyalar fastlane ile de yüklenebilir: `fastlane ios listing` (`fastlane/Fastfile`). Mevcut görselleri bu dosyalarla değiştirir. Aynı API anahtarı secret’larını kullanır. `info` ad ve alt başlığı, `text` açıklama ve diğer metinleri, `shots` görselleri günceller. `check` yerel dosyaları denetler. Alan boş bırakılırsa önce yerel denetim yapılır, ardından `info`, `text` ve `shots` çalışır. İncelemeye gönderim App Store Connect’ten başlatılır.

`flutter test tool/screenshots_test.dart` komutu `build/screenshots/<yerel>/` altında `1.png`–`9.png` dosyalarını üretir. Latin alfabesi dışındaki ekranlar için `lib/theme.dart` içindeki Noto yazı tiplerini `build/fonts/` altına koy. `--dart-define=DEVICE=ipad` ile aynı ekranlar iPad düzeninde (`lib/tablet.dart`) `ipad_1.png`–`ipad_9.png` olarak üretilir. `powershell -File tool/screenshots_export.ps1` hepsini JPEG’e çevirip `fastlane/screenshots/<yerel>/` altına koyar. Dördüncü görsel saha notlarını, beşinci görsel vaka antrenmanını gösterir. Vaka ekranı, vaka antrenmanlarının desteklendiği dillerde yerel dilde çekilir.

## 6b. Shorebird (mağazaya gitmeden kod güncellemesi)

1. Bir kez `shorebird_kur.bat` çalıştır: CLI'yı kurar, Shorebird hesabına girer, `shorebird init` ile `shorebird.yaml` oluşturup `pubspec.yaml` assets'e ekler ve CI anahtarı için konsolu açar. `shorebird.yaml` ile `pubspec.yaml` değişikliğini commit'le.
2. Konsolda oluşturduğun servis hesabı anahtarını Codemagic'e koy: Global variables, grup `shorebird`, değişken `SHOREBIRD_TOKEN`, Secure.
3. Mağaza sürümünü artık **Rhythmo - iOS Shorebird sürümü** iş akışıyla derle. Yama yalnızca bu şekilde yayınlanan sürümlere ulaşır.
4. Hata düzeltmesini **Rhythmo - iOS Shorebird yaması** ile gönder (`RELEASE_VERSION`: boşsa `latest`).
5. Yama yalnızca Dart kodunu taşır. `assets/i18n` çevirileri, ses, ikon, yerel (iOS) ayar ya da paket sürümü değiştiyse yama durur; o zaman yeni mağaza sürümü gerekir.

## 7. Günlük hatırlatma

`lib/reminders.dart`: her gün 19:00'da yerel bildirim, kullanıcının uygulama dilinde (18 dil; metinler `lib/notif_text.dart`). Seri tehlikedeyse 21:30'da "son şans" bildirimi, pazar günleri lig hatırlatması, uygulama açılmazsa 2., 5., 10., 21. ve 30. günde geri dönüş bildirimleri. O gün ders bitirildiyse o günün bildirimi atlanır; her açılışta ve dil değişince yeniden kurulur. İzin ilk dersten sonra istenir; Profil > Ayarlar'dan kapatılabilir. Android ayarları (izin, alıcılar, desugaring, ikon) `tool/platform_setup.dart` tarafından yazılır.

## Atlasta bilgi doğruluğu

Her ritim kartında "Bilgi doğruluğu" bölümü, kartın hangi kısmının (ölçütler, ayırt etme ipuçları, sahada ne yapılır, şok) hangi kılavuza dayandığını gösterir. Etiketler `lib/sources.dart` içindeki `kRhythmSources` tablosundan gelir. Yeni kılavuz eklerken `kSources` ve `kSourceShort` içine aynı anahtarla ekle (`test/deep_test.dart` eşleşmeyi denetler). Bir hekim ya da sağlık çalışanı içeriği gözden geçirdiğinde adını `Cfg.clinicalReview` içine yaz: atlas kartında "Klinik gözden geçirme" satırı ancak o zaman görünür.

## Uyarı

İçerik eğitim amaçlıdır. Klinik bilgiler yaygın ACLS yaklaşımını özetler; yayından önce hocanla ya da güncel ulusal kılavuzla doğrulat.
