# Rythmo: EKG ritimlerini oyunla öğren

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
2. **RevenueCat**: Entitlement tanımlayıcısı `pro`. Offering `current` olsun ve içinde **Monthly**, **Annual**, **Lifetime** paketleri bulunsun. Android için ayrı bir Google Play uygulaması ekleyip `goog_...` anahtarını `lib/config.dart` > `Cfg.rcGoogle` içine yaz. Boş kalırsa Android'de satın alma kapalıdır.
3. **Mağaza ürünleri**: App Store Connect ve Play Console'da aylık ve yıllık abonelik ile tek seferlik (lifetime) ürünleri oluştur, RevenueCat paketlerine bağla.
4. **Gizlilik politikası**: bir sayfa yayınla, adresini `Cfg.privacyUrl` içine yaz, mağaza formlarına da gir. Reklam, Firebase ve satın alma kullandığın için zorunlu.
5. **AdMob**: iOS ve Android uygulamalarını mağazaya yükledikten sonra AdMob'da mağaza listesine bağla. Avrupa için AdMob > Privacy & messaging bölümünden onay (GDPR) mesajını oluştur ve yayınla; yoksa AB'de reklam gelmez. iOS için aynı yerde izleme (ATT) mesajı da açabilirsin.
6. **iOS**: Apple Developer'da App ID için In-App Purchase yeteneği açık olmalı. Xcode'da takımını seç.
7. **Android imzalama**: release için keystore üret ve `android/app/build.gradle(.kts)` içine bağla (Flutter belgelerindeki "Build and release an Android app").
8. Debug modda reklamlar Google'ın test reklamlarıdır, gerçek kimlikler yalnızca release derlemede kullanılır. Kendi reklamına debug dışında tıklama.

## 3. Pro neleri açar

Ücretsiz: Bölüm 1-3, atlas (şerit, özellikler, ayırt etme ipuçları), "Her Şeyden Biraz" alıştırması, ilk 3 rozet, banner reklam (yalnızca ana sekmelerde, ders sırasında asla), kalpler bitince reklam izleyerek devam, ders sonunda reklamla çift XP.
Pro: tüm bölümler ve final, **"Sahada ne yapılır?"** notları ve vaka soruları (ilaç, şok, pacing), sınırsız kalp, "Şok mu, Değil mi?" turu ve tüm alıştırmalar, zayıf nokta analizi, 15 rozet ve **hiç reklam yok** (banner ve ödüllü reklamlar yüklenmez bile).
Ücretsiz/Pro sınırı: `course.dart` > `kFreeUnits`; saha notu kilidi `screens_atlas.dart` > `FieldPanel`, vaka soruları `course.dart` > `QuizBuilder.scenario`.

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
| `lib/teach.dart` | EKG kâğıdı ve kalp iletim diyagramları |
| `lib/synth.dart`, `strip.dart` | Ritim dalgası üretimi ve monitör şeridi |
| `lib/ads.dart` | AdMob: banner, ödüllü geçiş, onay formu |
| `lib/store.dart` | RevenueCat |
| `lib/cloud.dart` | Firebase: anonim giriş, sıralama |
| `lib/screens_*.dart` | Ekranlar |
| `tool/platform_setup.dart` | Android/iOS ayarlarını yazar |
| `firebase/` | Konsoldan indirdiğin yapılandırma dosyaları (uygulama bunlara ihtiyaç duymaz, anahtarlar `firebase_options.dart` içinde) |

## Uyarı

İçerik eğitim amaçlıdır. Klinik bilgiler yaygın ACLS yaklaşımını özetler; yayından önce hocanla ya da güncel ulusal kılavuzla doğrulat.
