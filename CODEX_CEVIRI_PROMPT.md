# Codex görevi: Vaka Antrenmanlarını 16 dile çevir ve tüm dillerde aç

Bu depo **Rhythmo** (Flutter, EKG ritimlerini oyunla öğreten uygulama). Arayüz Türkçe ve İngilizce kaynaklı. 16 dil daha yayında: `ar, de, es, fr, hi, id, it, ja, ko, nl, pl, pt-BR, ru, sv, zh-Hans, zh-Hant` (`lib/expanded_locale_codes.dart`).

**Vaka Antrenmanları** yalnızca Türkçe ve İngilizce yazıldı. Diğer 16 dilde şu an gizli; gizleyen sabit `lib/course.dart` içindeki `kCaseLangs = {'tr', 'en'}`. Görevin bu içeriği 16 dile eksiksiz ve tıbben doğru çevirmek, sonra gizlemeyi kaldırmak. Bunun dışında hiçbir şeyi değiştirme.

## 1. Çevrilecek metinler

Tam liste `i18n/pending_case_strings.json` dosyasında: **180 metin**. Her kayıtta şunlar var:
- `k`: çeviri anahtarı
- `en`: İngilizce kaynak
- `tr`: Türkçe karşılık
- `where`: dosya ve satır

Bu listenin dışında çevrilmemiş metin yok. Eklenecek her metin bu listeden gelmeli.

Metinlerin geçtiği yerler:
- **`lib/extras.dart`**
  - 7 vakanın bütün metinleri: başlık, alt başlık, hasta durumu, soru, seçenekler, açıklama. Hepsi `kCases` içinde.
  - `_protocolNote()`.
  - `CaseListScreen` ve `CaseScreen` ekran metinleri: "Step {0} of {1}", "Right call!", "MAKE THE CALL", "Protocol: {0}" vb.
  - `ProToolsSection` içindeki "Case Drills" kartı.
- **`lib/course.dart`**: "Usta Sınavı" bölümündeki 7 `LessonKind.caseDrill` dersinin `titleEn` ve `blurbEn` alanları ("Case Drill 1…7").
- **`lib/screens_home.dart`**: ders sayfasındaki "{0} decision steps".
- **`lib/screens_pro.dart`**: ödeme ekranındaki "Case Drills" özellik satırı ve açıklaması.

## 2. Çevirinin yazılacağı yerler

Her metin için `k` anahtarıyla şu üç yere ekle:
1. **`i18n/rework_catalog.json`**: listeye `{"k": …, "en": …, "tr": …, "ctx": "case drills", "part": "ui"}` girdisi. Biçim: `indent=2`, `ensure_ascii=False`.
2. **`assets/i18n/<dil>.json`** (16 dosya): `"k": "çeviri"`. Biçim: tek satır, `separators=(',',':')`, `ensure_ascii=False`.
3. **`i18n/work/<dil>/ui.json`** (16 dosya): aynı anahtar ve çeviri. Biçim: `indent=2`, sonda yeni satır. `tool/i18n_apply.dart` sonradan çalıştırılırsa çeviriler kaybolmasın diye gerekli.

Var olan anahtarlara, Türkçe ve İngilizce kaynak metinlere dokunma. Anahtar, İngilizce metnin UTF-16 kod birimleri üzerinden FNV-1a 32 bit özeti (`lib/l10n_key.dart`). JSON'daki `k` değerleri zaten doğru hesaplanmış.

## 3. Kurallar

**Tıbbi doğruluk en önemli kural.**
- İlaç adları, dozlar, birimler ve süreler birebir aynı kalır: 1 mg, 300 mg, 150 mg, 0,5 mg, 2 g, 6 mg, 12 mg, 7,8 mmol/L, 560 ms, 30:2, 5–6 cm, dakikada 100–120, %20, 96/60 gibi tansiyon değerleri.
- Ondalık ayırıcı dilin kuralına uyar (de/fr/es/it/pt/pl/ru/nl/sv/id: virgül; diğerleri: nokta).
- "AHA" ve "ERC" çevrilmez. AHA/ERC farklarının anlamı (2. şok mu 3. şok mu, 1 mg mı 0,5 mg mı) asla değişmez.
- "SYNC açık/kapalı" ve "SYNC on/off" ifadelerindeki SYNC kelimesi aynı kalır.

**Terimler ve üslup**
- Terimleri o dilin mevcut çevirilerinden al. Aynı `assets/i18n/<dil>.json` dosyasında "ventricular fibrillation", "epinephrine", "synchronized cardioversion", "pulseless electrical activity", "torsades de pointes", "atrial fibrillation", "complete AV block", "transcutaneous pacing" geçen metinlere bak ve aynı kelimeleri kullan (örn. Almanca Adrenalin ve Kammerflimmern, Fransızca RCP, Rusça СЛР).
- Üslup uygulamanın geri kalanıyla aynı: kısa, sade, öğrenciye hitap eden, o dilde uygulamanın kullandığı sen/siz biçimi.

**Kısaltma yasağı**
- Ritim kısaltması kullanma: VF, VT, AF, PEA, SVT, AVB, PVC, PAC, MAT, ST, SA, PM vb.
- Her dilin kendi yasaklı karşılıkları da var (örn. Almanca KF, VES; Çince 室颤, 房颤). Liste: `tool/abbr_audit.dart`. Testi: `test/no_abbreviations_test.dart`.
- Ritim adlarını her zaman açık yaz.

**Yer tutucular ve çoğul biçimler**
- `{0}`, `{1}`, `{2}` yer tutucuları her çeviride aynen bulunmalı.
- Sayıya göre çekimlenen dillerde (ru, pl, ar; gerekirse de, fr…) mevcut dosyalardaki gibi çoğul haritası kullan: `{"one": …, "few": …, "many": …, "other": …}`. "{0} decision steps" ve "Step {0} of {1}" gibi metinler için gerekli.

**Boyut ve yön**
- Butonlar BÜYÜK HARF: "MAKE THE CALL", "CONTINUE", "FINISH CASE". Ekranı taşırmayacak kadar kısa tut.
- Arapça sağdan sola: noktalama ve yer tutucuları ona göre yerleştir.

## 4. Çeviriden sonra kodda yapılacaklar

1. `lib/course.dart`: `kCaseLangs` artık bütün dilleri kapsasın. Ya `{'tr', 'en', ...kExpandedLocaleCodes}` yap ya da filtreyi kaldır. `lib/extras.dart` içindeki `caseSimAvailable` ve `lib/screens_pro.dart` içindeki ödeme ekranı koşulu buna bağlı; onları da güncelle. Böylece 16 dilde de dersler Usta Sınavı bölümünde, kart Alıştırma'da ve satır ödeme ekranında görünür.
2. `README.md` içindeki "şimdilik TR/EN, diğer dillerde gizli" ifadesini kaldır.
3. İş bitince `i18n/pending_case_strings.json` dosyasını sil.

## 5. Doğrulama (hepsi geçmeli)

- `flutter test`. Özellikle:
  - `test/i18n_test.dart`: her dil dosyası katalogla aynı uzunlukta, yer tutucular eşleşiyor.
  - `test/no_abbreviations_test.dart`.
  - `test/content_test.dart`.
  - `test/lesson_interactions_test.dart`: final dersi.
- `dart run tool/abbr_audit.dart`, eğer çalıştırılabiliyorsa.
- `web_baslat.bat` ile web önizlemesini aç. Profil'den sırayla de, ar ve ja dillerine geç ve her birinde şuna bak:
  - Alıştırma > Vaka Antrenmanları > bir vakanın ilk iki adımı ve sonuç ekranı.
  - Öğren > Usta Sınavı > "Vaka Antrenmanı 1" düğümünün açılan ders sayfası.
  - Metin taşması, kesilen buton ya da İngilizce kalan metin olmamalı.

Bitince değiştirdiğin dosyaları ve dil başına eklenen metin sayısını (16 dilde 180'er olmalı) kısaca raporla.
