# Rhythmo: yeni oturum devir promptu

Aşağıdaki metni yeni bir Claude Code oturumunun ilk mesajı olarak yapıştır. Çalışma klasörü olarak
`C:\Users\gkmcn\OneDrive\Masaüstü\GitHub\Rhythmo` seçili olsun.

---

Rhythmo (EKG ritimlerini oyunla öğreten Flutter uygulaması, bundle id `com.grkmcomert.rythmo`) üzerinde kaldığımız yerden devam et.
Proje: `C:\Users\gkmcn\OneDrive\Masaüstü\GitHub\Rhythmo`. Flutter/Dart: `C:\Users\gkmcn\dev\flutter\bin` (`flutter`, `dart`).
Önce `README.md` ve `i18n/TRANSLATING.md` oku. Türkçe, sade ve kısa yaz. Çalışma sırasında bana soru sorma, ama harcamaya dikkat et (aşağıda).

## Çalışma kuralları (kullanıcının tercihleri)
- Maliyet: Claude kotası kıt. Büyük çeviri işlerini Claude ile yapma, ajan/Workflow başlatma. Çeviri ChatGPT akışıyla (aşağıda) kullanıcı tarafından yapılır.
- Gemini API: ücretsiz anahtarlar proje başına kotalı ve günlük doldu. Kotayı aşmak için yeni proje/hesap açma (Google şartları yasaklıyor), ücretli projeyi (Tier 1) kullanma.
- Kullanıcıdan gelen anahtarlar sohbette göründü: işin sonunda yenilemesini hatırlat. Anahtar dosyası depo dışında (`...\scratchpad\gemini_keys.txt`), asla commit etme.
- İncelenmemiş (REVIEWED işareti olmayan) çeviri uygulamaya ve mağazaya girmez. Bu kural `tool/i18n_apply.dart` içinde mekanik olarak uygulanır.
- Pro ipuçları (PRO etiketi, kilit, paywall) ücretsiz bölümler (Temeller + Sinüs Ritimleri, `kFreeUnits = 2`) bitene kadar gizli kalır (`proHintsVisible`, `lib/course.dart`).
- Sosyal medya/okul metinlerinde `**` ve abartılı dil yok, düz ve sade yaz.
- App Store Connect için `gencoyuncugorkem` hesabını değil diğer hesabı kullan. Chrome'da giriş kullanıcı tarafından yapılmış olmalı (parola girme). "İncelemeye gönder"e basmadan önce kullanıcıdan açıkça onay al.

## Araç notları (Windows)
- Python/Node yok: betikleri Dart ile yaz. Bash aracında içinde kesme işareti olan heredoc bozulur: dosyaları Write aracıyla yaz.
- Klasör yolundaki "ü" yüzünden `flutter analyze` çöker: `lib test assets pubspec.yaml pubspec.lock analysis_options.yaml` dosyalarını Türkçe karakter içermeyen bir klasöre kopyalayıp orada çalıştır (önceki sonuç: yeni hata yok).
- Testler: `flutter test` (33 test, tümü geçiyor). Dil/taşma testi: `flutter test tool/i18n_overflow_test.dart --dart-define=LANGS=ja,ko`.
- FFmpeg kurulu (winget): `%LOCALAPPDATA%\Microsoft\WinGet\Packages\Gyan.FFmpeg_*\ffmpeg-*\bin\ffmpeg.exe`.
- Uzun işleri `run_in_background` ile çalıştır; `sleep` zincirleri engelli.

## Şu anki durum
Yapılanlar (hepsi commit EDİLMEDİ, sürüm `1.1.0+1`, son commit 1.0.3):
- Pro sınırı, atlasta VF/VT/Torsades yanında şimşek simgesi (`kShockableIds`, `lib/rhythms.dart`, `ShockBolt` `lib/screens_atlas.dart`), "Zararsız" etiketi sinüs ritimlerinde (`harmlessLabel`).
- Oyun döngüsü: kombo, sürpriz sandık, günlük görevler, lig, 60 saniye modu, seri koruma, altın kalp, Atlas koleksiyonu (`lib/game.dart`, `lib/screens_game.dart`, `lib/state.dart`, `lib/audio.dart`).
- Temeller dersleri sadeleştirildi (hesap yerine "şarkı" ve şerit seçtiren sorular): `lib/course.dart` > `conceptPages`, `conceptQuestions`, `_pick`.
- Gizli PIN yalnızca debug/`--dart-define=REVIEW_CODE=...` ile açılır (`kProPinEnabled`, `lib/screens_home.dart`).
- Çok dilli altyapı: `lib/l10n.dart` (33 hedef dil, `kAllLangs`; yayınlananlar `kLangs` = `lib/l10n_ready.dart`), `lib/lang_picker.dart`, `assets/i18n/<kod>.json`, iOS `ios/Runner/<kod>.lproj`, Android `res/xml/locales_config.xml`, bildirimler dahil. Cihaz diline göre açılır, uygun dil yoksa İngilizce.
- Okul paketi gönderildi: `tanitim/maltepe_paylasim_metni.txt`, `tanitim/rythmo_tanitim_dikey.mp4`, `tanitim/rythmo_fotograflar.zip` (+ `tanitim/foto/`), `tanitim/rythmo_muzik.mp3`. Üreten araçlar: `tool/promo_test.dart`, `tool/promo_music.dart`, `tool/promo_encode.ps1`.

Çeviri durumu (`dart tool/chatgpt_kit.dart durum`, `dart tool/gemini_translate.dart status`):
- Güncel dil ve inceleme durumunu görmek için `dart tool/ceviri_ilerleme.dart` çalıştır.
- Gemini döngüsü (`tool/gemini_loop.sh`) arka planda çalışıyor olabilir (kontrol et: `Get-CimInstance Win32_Process -Filter "Name='dart.exe'"`). Ücretsiz kota her gün ~11:00 (İstanbul) sıfırlanır. Güçlü modeller kotası dolunca tıbbi dosyalar (ritimler, dersler) çevrilmez/incelenmez.

## ChatGPT çeviri akışı (kullanıcı yürütür)
Dosyalar: `i18n/chatgpt/NASIL_KULLANILIR.txt` (rehber), `talimat_ceviri.txt`, `talimat_kontrol.txt`, `manifest.json`; araçlar `tool/chatgpt_kit.dart`, `tool/chatgpt_loop.ps1`.
Kullanıcı bir dil için çalıştırır: `powershell -ExecutionPolicy Bypass -File tool\chatgpt_loop.ps1 -Code fr` (çeviri), sonra `-Mode kontrol`. Kontrol temiz bitince dil `REVIEWED` olur.
Kullanıcı "<kod> bitti" derse sen şunları yap:
1. `dart tool\i18n_apply.dart` (REVIEWED dilleri `assets/i18n`, iOS/Android listeleri, `lib/l10n_ready.dart`, `i18n/store` ve `fastlane/metadata` altına uygular).
2. `flutter test` ve `flutter test tool/i18n_overflow_test.dart --dart-define=LANGS=<kod>` (taşma raporu; Noto yazı tipleri `build/fonts/` altında, yoksa `tool/i18n_overflow_test.dart` başlığındaki not).
3. Sorun çıkan parçalar için düzeltme yap.
Not: bazı dillerde (ar, he) sağdan sola düzeni ayrıca gözle kontrol et (`kAllLangs` `rtl: true`).

## Yapılacaklar (öncelik sırasıyla)
1. Dil başına mağaza görselleri: `flutter test tool/screenshots_test.dart --dart-define=LOCALES=de-DE,ja` (1290x2796, başlıklar `i18n/store/<yerel>.json` > captions). Önce sahneleri yeni özellikleri gösterecek şekilde güncelle (sonuç ekranı sandık/kombo, sıralama lig kartı). Çıktı `build/screenshots/<yerel>/`.
2. Uygulama önizleme (App Preview) videosu: okul videosu App Store'a yüklenemez (çerçeve/başlık var). Çerçevesiz, başlıksız, doğrudan ekran kaydı, 886x1920, 15-30 sn, 30 fps olmalı. `tool/promo_test.dart` ve `tool/promo_encode.ps1` temel alınarak dil başına (arayüz o dilde) üretilecek.
3. App Store Connect'e yükleme (Chrome): yeni sürüm 1.1.0 "hazırlanıyor" durumunda olmalı. Dil başına ad, alt başlık, anahtar kelimeler, tanıtım metni, açıklama, sürüm notları `fastlane/metadata/<yerel>/*.txt` içinde. ASC yerel kodları dosya adlarından farklı olabilir (örn. `bn` -> `bn-BD`); ASC'deki listeye bakarak eşle. Yeni derleme (build) Windows'tan gönderilemez: Mac ya da bulut derleme gerekir, bunu kullanıcıya söyle.
4. Yayın öncesi kalanlar: `lib/config.dart` > `Cfg.rcGoogle` boş (Android satın alma kapalı), commit/push, README'deki Firebase/RevenueCat/AdMob konsol işleri, mağaza metinlerindeki dil desteğinin uygulamayla eşleşmesi, Android/iOS derleme denemesi.
5. Bir hekim ya da sağlık çalışanı en azından en çok kullanılacak dillerin tıbbi içeriğine göz atmalı (Gemini/ChatGPT incelemesi insan incelemesi yerine geçmez).

İlk iş: `dart tool\chatgpt_kit.dart durum` ve `dart tool\gemini_translate.dart status` çalıştır, kısa bir durum özeti ver, sonra benden gelen "<kod> bitti" mesajlarını bekle ya da yukarıdaki 1. maddeden başla.
