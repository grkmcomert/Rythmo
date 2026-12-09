import 'package:flutter/widgets.dart' show WidgetsBinding;
import 'l10n.dart';
import 'state.dart';

// ───────────────────────────── Resüsitasyon protokolü: ülke → kılavuz ─────────────────────────────
//
// Kullanıcı çalıştığı ülkeyi (bölgeyi) seçer; tablo ve vaka notları o bölgenin izlediği kılavuzdan gelir.
// Kılavuz değerleri yalnızca kaynağından doğrulanmış olanlardır (2025 sürümleri):
//   aha    American Heart Association 2025 (ABD; Kanada Heart & Stroke ile ortak yayımlar)
//   erc    European Resuscitation Council 2025 (Avrupa, Türkiye; RCUK aynı ilaç sırasını izler)
//   anzcor Australian and New Zealand Committee on Resuscitation, kılavuz 11.2 / 11.5 / 11.9
//   jrc    Japan Resuscitation Council 2020 (erişkin ileri yaşam desteği bölümü; 2025 sürümü bu ilaç önerilerini korur)
//   kacpr  Korean Association of Cardiopulmonary Resuscitation 2025, bölüm 4
// Kaynakta doğrulanamayan hücre null kalır; ekranda "güncel kılavuza bak" yazar, tahmini doz yazılmaz.
// Ülke kodları küçük harfle: büyük harfli iki harfli dizgiler ritim kısaltması denetimine takılır.

const kGuidelines = ['aha', 'erc', 'anzcor', 'jrc', 'kacpr'];

/// Kılavuzu yayımlayan kurulun tam adı (özel ad, çevrilmez).
String guidelineFullName(String g) => switch (g) {
      'erc' => 'European Resuscitation Council',
      'anzcor' => 'Australian and New Zealand Committee on Resuscitation',
      'jrc' => 'Japan Resuscitation Council',
      'kacpr' => 'Korean Association of Cardiopulmonary Resuscitation',
      _ => 'American Heart Association',
    };

String guidelineName(String g) => switch (g) {
      'erc' => 'ERC',
      'anzcor' => 'ANZCOR',
      'jrc' => 'JRC',
      'kacpr' => 'KACPR',
      _ => 'AHA',
    };

class ProtocolRegion {
  const ProtocolRegion(this.id, this.guideline, this.countries);
  final String id, guideline;

  /// Cihaz ülke kodları (küçük harf). Boşsa yalnızca elle seçilir.
  final Set<String> countries;

  String get name => protocolRegionName(id);

  /// Ülkeye bağlı değil: kılavuz elle seçilir.
  bool get isManual => countries.isEmpty;
}

const kProtocolRegions = <ProtocolRegion>[
  ProtocolRegion('tr', 'erc', {'tr'}),
  ProtocolRegion('eu', 'erc', {
    'de', 'at', 'ch', 'li', 'fr', 'be', 'nl', 'lu', 'mc', 'es', 'ad', 'pt', 'it', 'sm', 'va', 'mt', 'gr', 'cy', //
    'dk', 'se', 'no', 'fi', 'is', 'pl', 'cz', 'sk', 'hu', 'ro', 'bg', 'hr', 'si', 'rs', 'ba', 'me', 'mk', 'al', //
    'ee', 'lv', 'lt', 'ua', 'md',
  }),
  ProtocolRegion('uk', 'erc', {'gb', 'ie'}),
  ProtocolRegion('ru', 'erc', {'ru'}),
  ProtocolRegion('us', 'aha', {'us', 'ca', 'pr'}),
  ProtocolRegion('latam', 'aha', {
    'mx', 'gt', 'bz', 'sv', 'hn', 'ni', 'cr', 'pa', 'cu', 'do', 'co', 've', 'ec', 'pe', 'bo', 'cl', 'ar', 'uy', 'py',
  }),
  ProtocolRegion('br', 'aha', {'br'}),
  ProtocolRegion('mena', 'aha', {'sa', 'ae', 'qa', 'kw', 'bh', 'om', 'jo', 'lb', 'iq', 'eg'}),
  ProtocolRegion('sasia', 'aha', {'in', 'pk', 'bd', 'lk', 'np'}),
  ProtocolRegion('cn', 'aha', {'cn'}),
  ProtocolRegion('seasia', 'aha', {'tw', 'hk', 'mo', 'sg', 'my', 'th', 'ph', 'id'}),
  ProtocolRegion('jp', 'jrc', {'jp'}),
  ProtocolRegion('kr', 'kacpr', {'kr'}),
  ProtocolRegion('anz', 'anzcor', {'au', 'nz'}),
  // Ülkesi listede yoksa ya da ülkesinin kılavuzunu kullanmıyorsa kullanıcı kılavuzu elle seçer: her kılavuz için bir.
  ProtocolRegion('other_aha', 'aha', {}),
  ProtocolRegion('other_erc', 'erc', {}),
  ProtocolRegion('other_anzcor', 'anzcor', {}),
  ProtocolRegion('other_jrc', 'jrc', {}),
  ProtocolRegion('other_kacpr', 'kacpr', {}),
];

String protocolRegionName(String id) => switch (id) {
      'tr' => t('Türkiye', 'Türkiye'),
      'eu' => t('Avrupa', 'Europe'),
      'uk' => t('Birleşik Krallık ve İrlanda', 'United Kingdom and Ireland'),
      'ru' => t('Rusya', 'Russia'),
      'us' => t('ABD ve Kanada', 'United States and Canada'),
      'latam' => t('Latin Amerika', 'Latin America'),
      'br' => t('Brezilya', 'Brazil'),
      'mena' => t('Körfez ülkeleri, Mısır ve Orta Doğu', 'Gulf states, Egypt and the Middle East'),
      'sasia' => t('Hindistan ve Güney Asya', 'India and South Asia'),
      'cn' => t('Çin', 'China'),
      'seasia' => t('Tayvan, Hong Kong ve Güneydoğu Asya', 'Taiwan, Hong Kong and Southeast Asia'),
      'jp' => t('Japonya', 'Japan'),
      'kr' => t('Güney Kore', 'South Korea'),
      'anz' => t('Avustralya ve Yeni Zelanda', 'Australia and New Zealand'),
      'other_aha' => t('Başka bir ülke (AHA)', 'Another country (AHA)'),
      'other_erc' => t('Başka bir ülke (ERC)', 'Another country (ERC)'),
      'other_anzcor' => t('Başka bir ülke (ANZCOR)', 'Another country (ANZCOR)'),
      'other_jrc' => t('Başka bir ülke (JRC)', 'Another country (JRC)'),
      'other_kacpr' => t('Başka bir ülke (KACPR)', 'Another country (KACPR)'),
      _ => id,
    };

/// Seçim listesinde bölgenin yanında gösterilen bayraklar (küçük harfli ülke kodu; 'eu' Avrupa Birliği bayrağı).
/// Birden çok ülkeli bölgede en çok iki temsilci. Elle seçimde kılavuzu yayımlayan kurulun ülkesi.
List<String> protocolRegionFlags(String id) => switch (id) {
      'tr' => ['tr'],
      'eu' => ['eu'],
      'uk' => ['gb', 'ie'],
      'ru' => ['ru'],
      'us' => ['us', 'ca'],
      'latam' => ['mx', 'ar'],
      'br' => ['br'],
      'mena' => ['sa', 'eg'],
      'sasia' => ['in'],
      'cn' => ['cn'],
      'seasia' => ['tw', 'sg'],
      'jp' || 'other_jrc' => ['jp'],
      'kr' || 'other_kacpr' => ['kr'],
      'anz' => ['au', 'nz'],
      'other_anzcor' => ['au'],
      'other_erc' => ['eu'],
      _ => ['us'], // other_aha
    };

/// İki harfli koddan bayrak emojisi (bölgesel gösterge harfleri).
String flagEmoji(String code) => String.fromCharCodes(code.toUpperCase().codeUnits.map((c) => 0x1F1E6 + c - 0x41));

ProtocolRegion? protocolRegionById(String id) {
  for (final r in kProtocolRegions) {
    if (r.id == id) return r;
  }
  return null;
}

/// Buluta yazılabilecek protokol değerleri: boş, bölge kimlikleri ve eski sürümlerin 'aha'/'erc' değeri.
bool isProtocolValue(Object? v) => v == '' || v == 'aha' || v == 'erc' || (v is String && protocolRegionById(v) != null);

/// Cihazın ülke kodundan bölge; ülke bilinmiyor ya da listede yoksa null.
ProtocolRegion? detectProtocolRegion([String? countryCode]) {
  final cc = (countryCode ?? WidgetsBinding.instance.platformDispatcher.locale.countryCode ?? '').toLowerCase();
  if (cc.isEmpty) return null;
  for (final r in kProtocolRegions) {
    if (r.countries.contains(cc)) return r;
  }
  return null;
}

/// Cihaz ülkesi bilinmiyorsa uygulama dilinden kesin çıkarılabilen bölge: Japonca → Japonya, Korece → Güney Kore.
/// Diğer diller birden çok ülkede konuşulduğu için tahmin edilmez.
ProtocolRegion? protocolRegionFromLanguage(String code) => switch (code) {
      'ja' => protocolRegionById('jp'),
      'ko' => protocolRegionById('kr'),
      _ => null,
    };

/// Kullanıcının bölgesi: kayıtlı seçim, yoksa cihaz ülkesi, yoksa uygulama dili. Hiçbiri yoksa null (ülke sorulur).
/// Eski sürümlerde yalnızca 'aha'/'erc' arasında seçim vardı. Cihazın bölgesi aynı kılavuzu ya da kendi ulusal
/// kılavuzunu (JRC, KACPR, ANZCOR) izliyorsa o bölge kullanılır; yoksa "başka bir ülke".
ProtocolRegion? get currentProtocolRegion {
  final saved = Progress.i.protocol;
  final byId = protocolRegionById(saved);
  if (byId != null) return byId;
  final detected = detectProtocolRegion() ?? protocolRegionFromLanguage(Lang.i.code);
  if (saved == 'aha' || saved == 'erc') {
    final ownGuideline = detected != null && detected.guideline != 'aha' && detected.guideline != 'erc';
    return detected != null && (detected.guideline == saved || ownGuideline) ? detected : protocolRegionById('other_$saved');
  }
  return detected;
}

/// Ülke sorulmalı mı: bölge bilinmiyor ve soru daha önce gösterilmedi.
bool get needsProtocolCountry => currentProtocolRegion == null && !Progress.i.protocolAsked;

/// Etkin kılavuz kimliği (kGuidelines). Bölge bilinmiyorsa AHA.
String get currentProtocol => currentProtocolRegion?.guideline ?? 'aha';

/// Profil ve vaka ekranındaki kısa etiket: "Japonya · JRC"; bölge bilinmiyorsa yalnızca kılavuz.
String get protocolLabel {
  final r = currentProtocolRegion;
  if (r == null) return guidelineName(currentProtocol);
  if (r.id.startsWith('other_')) return r.name;
  return '${r.name} · ${guidelineName(r.guideline)}';
}

class ProtocolRow {
  const ProtocolRow(this.topic, this.values);
  final String topic;

  /// Kılavuz kimliği → değer. Eksik ya da null: kaynakta doğrulanamadı.
  final Map<String, String?> values;
}

List<ProtocolRow> get kProtocolRows => [
      ProtocolRow(t('Şoklanabilir ritimde adrenalin', 'Epinephrine in a shockable rhythm'), {
        'aha': t('1 mg, 2. şoktan sonra; sonra 3-5 dakikada bir', '1 mg after the 2nd shock, then every 3–5 minutes'),
        'erc': t('1 mg, 3. şoktan sonra; sonra 3-5 dakikada bir', '1 mg after the 3rd shock, then every 3–5 minutes'),
        'anzcor': t('1 mg, 2. şoktan sonra; sonra iki döngüde bir (yaklaşık 4 dakika)', '1 mg after the 2nd shock, then every second loop (about 4 minutes)'),
        'jrc': t('1 mg, şok başarısız olursa mümkün olan en kısa sürede; sonra 3-5 dakikada bir',
            '1 mg as soon as possible after an unsuccessful shock, then every 3–5 minutes'),
        'kacpr': t('1 mg, şoktan sonra mümkün olan en kısa sürede; sonra 3-5 dakikada bir', '1 mg as soon as possible after the shock, then every 3–5 minutes'),
      }),
      ProtocolRow(t('Şoklanamayan ritimde adrenalin', 'Epinephrine in a non-shockable rhythm'), {
        'aha': t('1 mg, mümkün olan en kısa sürede', '1 mg as soon as possible'),
        'erc': t('1 mg, mümkün olan en kısa sürede', '1 mg as soon as possible'),
        'anzcor': t('1 mg, mümkün olan en kısa sürede; sonra iki döngüde bir', '1 mg as soon as possible, then every second loop'),
        'jrc': t('1 mg, mümkün olan en kısa sürede; sonra 3-5 dakikada bir', '1 mg as soon as possible, then every 3–5 minutes'),
        'kacpr': t('1 mg, mümkün olan en kısa sürede; sonra 3-5 dakikada bir', '1 mg as soon as possible, then every 3–5 minutes'),
      }),
      ProtocolRow(t('Şoka dirençli ritimde amiodaron', 'Amiodarone for a shock-refractory rhythm'), {
        'aha': t('300 mg 3. şoktan sonra, gerekirse 150 mg', '300 mg after the 3rd shock, then 150 mg if needed'),
        'erc': t('300 mg 3. şoktan sonra, 5. şoktan sonra 150 mg', '300 mg after the 3rd shock, 150 mg after the 5th'),
        'anzcor': t('300 mg 3. şoktan sonra; 5. şoktan sonra 150 mg düşünülebilir', '300 mg after the 3rd shock; 150 mg may be considered after the 5th'),
        'jrc': t('Şoka dirençli ritimde 300 mg; amiodaron yoksa nifekalant 0,3 mg/kg ya da lidokain 1-1,5 mg/kg',
            '300 mg for a shock-refractory rhythm; if amiodarone is unavailable, nifekalant 0.3 mg/kg or lidocaine 1–1.5 mg/kg'),
        'kacpr': t('2. şok ve 2 dakikalık CPR’dan sonra sürüyorsa 300 mg ya da lidokain; bir kez yarım doz tekrarlanabilir',
            '300 mg or lidocaine if it persists after the 2nd shock and 2 minutes of CPR; one repeat at half the dose'),
      }),
      ProtocolRow(t('Belirtili bradikardide atropin', 'Atropine for symptomatic bradycardia'), {
        'aha': t('1 mg, 3-5 dakikada bir, en fazla 3 mg', '1 mg every 3–5 minutes, up to 3 mg'),
        'erc': t('0,5 mg, tekrarlanabilir, en fazla 3 mg', '0.5 mg, repeatable, up to 3 mg'),
        'anzcor': t('500-600 mikrogram, 3-5 dakikada bir, en fazla 3 mg', '500–600 micrograms every 3–5 minutes, up to 3 mg'),
      }),
      ProtocolRow(t('Göğüs basısı', 'Chest compressions'), {
        'aha': t('Dakikada 100-120, 5-6 cm, 30:2', '100–120 per minute, 5–6 cm, 30:2'),
        'erc': t('Dakikada 100-120, 5-6 cm, 30:2', '100–120 per minute, 5–6 cm, 30:2'),
        'anzcor': t('Dakikada 100-120, en az 5 cm, 30:2', '100–120 per minute, at least 5 cm, 30:2'),
      }),
    ];

/// Kaynakta doğrulanamayan hücrenin yerine gösterilir.
String protocolMissing(String guideline) => t('Bunun için güncel {0} kılavuzuna bak.', 'See the current {0} guideline for this.', [guidelineName(guideline)]);

/// Vaka alıştırmalarında ilaç adımının altında çıkan not.
String protocolNote() => switch (currentProtocol) {
      'erc' => t('Senin protokolün ERC: adrenalin ve amiodaron 3. şoktan sonra başlar. Bradikardide atropin 0,5 mg.',
          'Your protocol is ERC: epinephrine and amiodarone start after the 3rd shock. Atropine for bradycardia is 0.5 mg.'),
      'anzcor' => t('Senin protokolün ANZCOR: adrenalin 2. şoktan sonra, amiodaron 3. şoktan sonra. Bradikardide atropin 500-600 mikrogram.',
          'Your protocol is ANZCOR: epinephrine after the 2nd shock, amiodarone after the 3rd. Atropine for bradycardia is 500–600 micrograms.'),
      'jrc' => t('Senin protokolün JRC: şok başarısız olursa adrenalin; şoka dirençli ritimde amiodaron, yoksa nifekalant ya da lidokain.',
          'Your protocol is JRC: epinephrine after an unsuccessful shock; amiodarone for a shock-refractory rhythm, or nifekalant or lidocaine if it is unavailable.'),
      'kacpr' => t('Senin protokolün KACPR: adrenalin şoktan sonra mümkün olan en kısa sürede, amiodaron ya da lidokain 2. şoktan sonra.',
          'Your protocol is KACPR: epinephrine as soon as possible after the shock; amiodarone or lidocaine after the 2nd shock.'),
      _ => t('Senin protokolün AHA: adrenalin 2. şoktan sonra, amiodaron 3. şoktan sonra. Bradikardide atropin 1 mg.',
          'Your protocol is AHA: epinephrine after the 2nd shock, amiodarone after the 3rd. Atropine for bradycardia is 1 mg.'),
    };
