import 'package:flutter/widgets.dart' show WidgetsBinding;
import 'l10n.dart';
import 'state.dart';

// ───────────────────────────── Resüsitasyon protokolü: ülke → kılavuz ─────────────────────────────
//
// Kullanıcı çalıştığı ülkeyi (bölgeyi) seçer; tablo ve vaka notları o bölgenin izlediği kılavuzdan gelir.
// Kılavuz değerleri yalnızca kaynağından doğrulanmış olanlardır (2025 sürümleri):
//   aha    American Heart Association 2025 (ABD, Kanada, Latin Amerika, Orta Doğu, Güney/Güneydoğu Asya, Tayland, İsrail, Malezya, Pakistan, Bangladeş, Vietnam)
//   erc    European Resuscitation Council 2025 (Avrupa, Türkiye, BK/İrlanda, Rusya, Finlandiya Käypä hoito 2026, Macaristan MRT 2026, Ukrayna МОЗ 2024)
//   nrr    Norsk Resuscitasjonsråd AHLR 2026 (Norveç: 2. şoktan 1 dk sonra adrenalin)
//   anzcor Australian and New Zealand Committee on Resuscitation, kılavuz 11.2 / 11.5 / 11.9
//   jrc    Japan Resuscitation Council 2025 (erişkin ileri yaşam desteği)
//   kacpr  Korean Association of Cardiopulmonary Resuscitation 2025, bölüm 4
// Ülke kodları küçük harfle: büyük harfli iki harfli dizgiler ritim kısaltması denetimine takılır.

const kGuidelines = ['aha', 'erc', 'nrr', 'anzcor', 'jrc', 'kacpr'];

/// Kılavuzu yayımlayan kurulun tam adı (özel ad, çevrilmez).
String guidelineFullName(String g) => switch (g) {
      'erc' => 'European Resuscitation Council',
      'nrr' => 'Norsk Resuscitasjonsråd',
      'anzcor' => 'Australian and New Zealand Committee on Resuscitation',
      'jrc' => 'Japan Resuscitation Council',
      'kacpr' => 'Korean Association of Cardiopulmonary Resuscitation',
      _ => 'American Heart Association',
    };

String guidelineName(String g) => switch (g) {
      'erc' => 'ERC',
      'nrr' => 'NRR',
      'anzcor' => 'ANZCOR',
      'jrc' => 'JRC',
      'kacpr' => 'KACPR',
      _ => 'AHA',
    };

typedef ProtocolSource = ({String title, String url});

const _guidelineSources = <String, ProtocolSource>{
  'aha': (title: 'AHA · Adult Advanced Life Support 2025', url: 'https://cpr.heart.org/en/resuscitation-science/cpr-and-ecc-guidelines/adult-advanced-life-support'),
  'erc': (title: 'ERC · Adult Advanced Life Support 2025', url: 'https://www.erc.edu/media/vedoa2ga/gl2025-05-als-e.pdf'),
  'nrr': (title: 'Norsk Resuscitasjonsråd · AHLR 2026', url: 'https://www.nrr.org/images/retningslinjer/ahlr_til_voksne.pdf'),
  'anzcor': (title: 'ANZCOR · Adult Advanced Life Support', url: 'https://www.anzcor.org/home/adult-advanced-life-support/'),
  'jrc': (title: '日本蘇生協議会 · JRC 2025', url: 'https://www.jrc-cpr.org/jrc-guideline-2025/'),
  'kacpr': (title: '한국 심폐소생술 가이드라인 2025', url: 'https://www.kdca.go.kr/bbs/kdca/49/305205/download.do'),
};

class ProtocolRegion {
  const ProtocolRegion(this.id, this.guideline, this.countries, {
    this.countryName, this.source, this.localizedSources = const {},
  });
  final String id;
  // null means there is no validated local dose table. Never infer AHA.
  final String? guideline;
  final String? countryName;
  final ProtocolSource? source;
  final Map<String, ProtocolSource> localizedSources;

  ProtocolSource? get displaySource =>
      localizedSources[Lang.i.code] ?? source ?? _guidelineSources[guideline];

  /// Cihaz ülke kodları (küçük harf). Boşsa yalnızca elle seçilir.
  final Set<String> countries;

  String get name => countryName ?? protocolRegionName(id);

  /// Ülkeye bağlı değil: kılavuz elle seçilir.
  bool get isManual => countries.isEmpty;
}

const kProtocolRegions = <ProtocolRegion>[
  ProtocolRegion('tr', 'erc', {'tr'},
      source: (title: 'Resüsitasyon Derneği · ERC 2025', url: 'https://www.resusitasyon.org/erc-2025-resusitasyon-kilavuzu-turkce-algoritmalar-ve-sekiller/')),
  ProtocolRegion('eu', 'erc', {
    'de', 'at', 'ch', 'li', 'fr', 'be', 'nl', 'lu', 'mc', 'ad', 'it', 'sm', 'va', 'mt', 'cy', //
    'se', 'is', 'pl', 'bg', 'rs', 'ba', 'me', 'mk', 'al', //
    'ee', 'lv', 'lt', 'md',
  }),
  ProtocolRegion('uk', 'erc', {'gb', 'ie'}),
  ProtocolRegion('ru', 'erc', {'ru'}),
  ProtocolRegion('us', 'aha', {'us', 'ca', 'pr'}),
  ProtocolRegion('latam', 'aha', {
    'mx', 'gt', 'bz', 'sv', 'hn', 'ni', 'cr', 'pa', 'cu', 'do', 'co', 've', 'ec', 'pe', 'bo', 'cl', 'ar', 'uy', 'py',
  }),
  ProtocolRegion('br', 'aha', {'br'}),
  ProtocolRegion('mena', 'aha', {'sa', 'ae', 'qa', 'kw', 'bh', 'om', 'jo', 'lb', 'iq', 'eg'}),
  ProtocolRegion('sasia', 'aha', {'in', 'lk', 'np'}),
  ProtocolRegion('cn', 'aha', {'cn'}),
  ProtocolRegion('seasia', 'aha', {'tw', 'hk', 'mo', 'sg', 'ph', 'id'}),
  ProtocolRegion('jp', 'jrc', {'jp'}),
  ProtocolRegion('kr', 'kacpr', {'kr'}),
  ProtocolRegion('anz', 'anzcor', {'au', 'nz'}),
  // National publications checked on 2026-12-13. ERC is the name of
  // the reference, not a claim that every local protocol is identical.
  ProtocolRegion('ro', 'erc', {'ro'}, countryName: 'România',
      source: (title: 'CNR · ERC 2025', url: 'https://www.erc.edu/media/fe2gnvqo/09-als-algorithm_a_ro_v10.pdf')),
  ProtocolRegion('sk', 'erc', {'sk'}, countryName: 'Slovensko',
      source: (title: 'Slovenská resuscitačná rada · ERC 2025', url: 'https://www.srr.sk/erc-odporucania/')),
  ProtocolRegion('cz', 'erc', {'cz'}, countryName: 'Česko',
      source: (title: 'Česká resuscitační rada · ERC 2025', url: 'https://www.resuscitace.cz/doporucene-postupy/rozsirena-resuscitace')),
  ProtocolRegion('dk', 'erc', {'dk'}, countryName: 'Danmark',
      source: (title: 'Dansk Råd for Genoplivning · ERC 2025', url: 'https://genoplivning.dk/viden-for-professionelle/erc-guidelines/')),
  ProtocolRegion('pt', 'erc', {'pt'}, countryName: 'Portugal',
      source: (title: 'Conselho Português de Ressuscitação · ERC 2025', url: 'https://www.cpressuscitacao.pt/guidelines-erc-2025/')),
  ProtocolRegion('es', 'erc', {'es'}, countryName: 'España',
      source: (title: 'AESP-RCP · ERC 2025', url: 'https://aesp-rcp.es/index.php/guias2025/guias-erc-2025-en-castellano/'),
      localizedSources: {
        'ca': (title: 'AESP-RCP · ERC 2025 en català', url: 'https://aesp-rcp.es/index.php/guias2025/catala2025/'),
      }),
  ProtocolRegion('hr', 'erc', {'hr'}, countryName: 'Hrvatska',
      source: (title: 'CroRC · ERC 2025', url: 'https://www.crorc.org/item.php?id=1092&menu_id=10')),
  ProtocolRegion('si', 'erc', {'si'}, countryName: 'Slovenija',
      source: (title: 'JAKZ · ERC 2025', url: 'https://www.jakz.si/smernice-evropskega-reanimacijskega-sveta-za-ozivljanje/')),
  ProtocolRegion('gr', 'erc', {'gr'}, countryName: 'Ελλάδα',
      source: (title: 'ΕΕΚΑΑ · ERC 2025', url: 'https://eekaa.org/algorithms/')),
  // Verified 2025/2026 national protocols and direct official sources.
  ProtocolRegion('no', 'nrr', {'no'}, countryName: 'Norge',
      source: (title: 'Norsk Resuscitasjonsråd · AHLR 2026', url: 'https://www.nrr.org/images/retningslinjer/ahlr_til_voksne.pdf')),
  ProtocolRegion('ua', 'erc', {'ua'}, countryName: 'Україна',
      source: (title: 'МОЗ України · ГС 2024-1259-2', url: 'https://www.dec.gov.ua/mtd/serczevo-legeneva-reanimacziya/')),
  ProtocolRegion('hu', 'erc', {'hu'}, countryName: 'Magyarország',
      source: (title: 'Magyar Resuscitatiós Társaság · ERC 2025', url: 'https://www.reanimatio.hu/professionalinformation')),
  ProtocolRegion('fi', 'erc', {'fi'}, countryName: 'Suomi',
      source: (title: 'Käypä hoito · Elvytys 2026', url: 'https://www.kaypahoito.fi/hoi17010')),
  ProtocolRegion('pk', 'aha', {'pk'}, countryName: 'پاکستان',
      source: (title: 'CPSP · AHA ACLS', url: 'https://www.cpsp.edu.pk/fcps.php')),
  ProtocolRegion('bd', 'aha', {'bd'}, countryName: 'বাংলাদেশ',
      source: (title: 'DGHS · Coronary Care Unit Guideline', url: 'https://hospitaldghs.gov.bd/wp-content/uploads/2019/12/CCU-Guideline.pdf#page=33')),
  ProtocolRegion('th', 'aha', {'th'}, countryName: 'ประเทศไทย',
      source: (title: 'Thai Resuscitation Council · ACLS 2025', url: 'https://thaicpr.org/?mod=guideline')),
  ProtocolRegion('il', 'aha', {'il'}, countryName: 'ישראל',
      source: (title: 'מגן דוד אדום · ALS', url: 'https://www.mdais.org/media/3587/als-2022.pdf')),
  ProtocolRegion('my', 'aha', {'my'}, countryName: 'Malaysia',
      source: (title: 'Kementerian Kesihatan Malaysia · ALS', url: 'https://www.moh.gov.my/en/publications-and-reports/policies-act-policies-guide-lines/polisi/polisi/advance-life-support-training-manual-2022')),
  ProtocolRegion('vn', 'aha', {'vn'}, countryName: 'Việt Nam',
      source: (title: 'Bộ Y tế · Hướng dẫn hồi sức tích cực', url: 'https://kcb.vn/van-ban/huong-dan-chan-doan-va-xu-tri-hoi-suc-tich-cuc.html')),
  // Ülkesi listede yoksa ya da ülkesinin kılavuzunu kullanmıyorsa kullanıcı kılavuzu elle seçer: her kılavuz için bir.
  ProtocolRegion('other_aha', 'aha', {}),
  ProtocolRegion('other_erc', 'erc', {}),
  ProtocolRegion('other_nrr', 'nrr', {}),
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
      'other_nrr' => t('Başka bir ülke (NRR)', 'Another country (NRR)'),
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
      'other_nrr' => ['no'],
      'other_erc' => ['eu'],
      'other_aha' => ['us'],
      _ => [id],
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
      'nb' => protocolRegionById('no'),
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
    final ownGuideline = detected?.guideline != null && detected!.guideline != 'aha' && detected.guideline != 'erc';
    return detected != null && (detected.guideline == saved || ownGuideline) ? detected : protocolRegionById('other_$saved');
  }
  return detected;
}

/// Ülke sorulmalı mı: bölge bilinmiyor ve soru daha önce gösterilmedi.
bool get needsProtocolCountry => currentProtocolRegion == null && !Progress.i.protocolAsked;

/// Do not present a default guideline as a user's national protocol.
String? get currentProtocol => currentProtocolRegion?.guideline;

/// Profil ve vaka ekranındaki kısa etiket: "Japonya · JRC"; bölge bilinmiyorsa yalnızca kılavuz.
String get protocolLabel {
  final r = currentProtocolRegion;
  if (r == null) return t('Ülke seçilmedi', 'No country selected');
  final g = r.guideline;
  if (r.isManual || g == null) return r.name;
  return '${r.name} · ${guidelineName(g)}';
}

class ProtocolRow {
  const ProtocolRow(this.topic, this.values);
  final String topic;

  /// Kılavuz kimliği → değer. Eksik ya da null: kaynakta doğrulanamadı.
  final Map<String, String?> values;
}

List<String> fieldLessonSteps(String id, List<String> steps) {
  // Replace the medication step, keeping the surrounding assessment and follow-up.
  final index = switch (id) {
    'vf' => 5,
    'sinBrady' || 'asystole' || 'agonal' => 2,
    _ => null,
  };
  if (index == null) return steps;
  final guideline = currentProtocol;
  final result = [...steps];
  if (guideline == null) {
    result[index] = '$protocolLabel\n$localProtocolNotice';
    return result;
  }
  final [shockable, nonShockable, refractory, atropine, compressions] = kProtocolRows;
  String instruction(ProtocolRow row) =>
      '${row.topic} · ${row.values[guideline] ?? protocolMissing(guideline)}';
  result[index] = [
    protocolLabel,
    if (id == 'vf') ...[
      'IV/IO · ${instruction(shockable)}',
      instruction(refractory),
    ] else if (id == 'sinBrady')
      'IV · ${instruction(atropine)}'
    else
      'IV/IO · ${instruction(nonShockable)}',
  ].join('\n');
  if (id == 'asystole' && guideline == 'anzcor') result[1] = instruction(compressions);
  return result;
}

List<ProtocolRow> get kProtocolRows => [
      ProtocolRow(t('Şoklanabilir ritimde adrenalin', 'Epinephrine in a shockable rhythm'), {
        'aha': t('1 mg, 2. şoktan sonra; sonra 3-5 dakikada bir', '1 mg after the 2nd shock, then every 3–5 minutes'),
        'erc': t('1 mg, 3. şoktan sonra; sonra 3-5 dakikada bir', '1 mg after the 3rd shock, then every 3–5 minutes'),
        'nrr': t('1 mg, 2. şoktan 1 dakika sonra; sonra 3-5 dakikada bir', '1 mg 1 minute after the 2nd shock, then every 3–5 minutes'),
        'anzcor': t('1 mg, 2. şoktan sonra; sonra iki döngüde bir (yaklaşık 4 dakika)', '1 mg after the 2nd shock, then every second loop (about 4 minutes)'),
        'jrc': t('1 mg, şok başarısız olursa mümkün olan en kısa sürede; sonra 3-5 dakikada bir',
            '1 mg as soon as possible after an unsuccessful shock, then every 3–5 minutes'),
        'kacpr': t('1 mg, şoktan sonra mümkün olan en kısa sürede; sonra 3-5 dakikada bir', '1 mg as soon as possible after the shock, then every 3–5 minutes'),
      }),
      ProtocolRow(t('Şoklanamayan ritimde adrenalin', 'Epinephrine in a non-shockable rhythm'), {
        'aha': t('1 mg, mümkün olan en kısa sürede', '1 mg as soon as possible'),
        'erc': t('1 mg, mümkün olan en kısa sürede', '1 mg as soon as possible'),
        'nrr': t('1 mg, mümkün olan en kısa sürede; sonra 3-5 dakikada bir', '1 mg as soon as possible, then every 3–5 minutes'),
        'anzcor': t('1 mg, mümkün olan en kısa sürede; sonra iki döngüde bir', '1 mg as soon as possible, then every second loop'),
        'jrc': t('1 mg, mümkün olan en kısa sürede; sonra 3-5 dakikada bir', '1 mg as soon as possible, then every 3–5 minutes'),
        'kacpr': t('1 mg, mümkün olan en kısa sürede; sonra 3-5 dakikada bir', '1 mg as soon as possible, then every 3–5 minutes'),
      }),
      ProtocolRow(t('Şoka dirençli ritimde amiodaron', 'Amiodarone for a shock-refractory rhythm'), {
        'aha': t('300 mg 3. şoktan sonra, gerekirse 150 mg', '300 mg after the 3rd shock, then 150 mg if needed'),
        'erc': t('300 mg 3. şoktan sonra, 5. şoktan sonra 150 mg', '300 mg after the 3rd shock, 150 mg after the 5th'),
        'nrr': t('300 mg, 2. şoktan 1 dakika sonra (süren şoklanabilir ritimde); sürerse 150 mg', '300 mg 1 minute after the 2nd shock in persistent shockable arrest; 150 mg if it persists'),
        'anzcor': t('300 mg 3. şoktan sonra; 5. şoktan sonra 150 mg düşünülebilir', '300 mg after the 3rd shock; 150 mg may be considered after the 5th'),
        'jrc': t('Şoka dirençli ritimde 300 mg; amiodaron yoksa nifekalant 0,3 mg/kg ya da lidokain 1-1,5 mg/kg',
            '300 mg for a shock-refractory rhythm; if amiodarone is unavailable, nifekalant 0.3 mg/kg or lidocaine 1–1.5 mg/kg'),
        'kacpr': t('2. şok ve 2 dakikalık CPR’dan sonra sürüyorsa 300 mg ya da lidokain; bir kez yarım doz tekrarlanabilir',
            '300 mg or lidocaine if it persists after the 2nd shock and 2 minutes of CPR; one repeat at half the dose'),
      }),
      ProtocolRow(t('Belirtili bradikardide atropin', 'Atropine for symptomatic bradycardia'), {
        'aha': t('1 mg, 3-5 dakikada bir, en fazla 3 mg', '1 mg every 3–5 minutes, up to 3 mg'),
        'erc': t('0,5 mg, tekrarlanabilir, en fazla 3 mg', '0.5 mg, repeatable, up to 3 mg'),
        'nrr': t('0,5 mg, tekrarlanabilir, en fazla 3 mg', '0.5 mg, repeatable, up to 3 mg'),
        'anzcor': t('500-600 mikrogram, 3-5 dakikada bir, en fazla 3 mg', '500–600 micrograms every 3–5 minutes, up to 3 mg'),
        'jrc': t('0,5 mg, 3-5 dakikada bir, en fazla 3 mg', '0.5 mg every 3–5 minutes, up to 3 mg'),
        'kacpr': t('1 mg, 3-5 dakikada bir, en fazla 3 mg', '1 mg every 3–5 minutes, up to 3 mg'),
      }),
      ProtocolRow(t('Göğüs basısı', 'Chest compressions'), {
        'aha': t('Dakikada 100-120, 5-6 cm, 30:2', '100–120 per minute, 5–6 cm, 30:2'),
        'erc': t('Dakikada 100-120, 5-6 cm, 30:2', '100–120 per minute, 5–6 cm, 30:2'),
        'nrr': t('Dakikada 100-120, 5-6 cm, 30:2', '100–120 per minute, 5–6 cm, 30:2'),
        'anzcor': t('Dakikada 100-120, en az 5 cm, 30:2', '100–120 per minute, at least 5 cm, 30:2'),
        'jrc': t('Dakikada 100-120, 5-6 cm, 30:2', '100–120 per minute, 5–6 cm, 30:2'),
        'kacpr': t('Dakikada 100-120, 5-6 cm, 30:2', '100–120 per minute, 5–6 cm, 30:2'),
      }),
    ];

/// Kaynakta doğrulanamayan hücrenin yerine gösterilir.
String protocolMissing(String guideline) => t('Bunun için güncel {0} kılavuzuna bak.', 'See the current {0} guideline for this.', [guidelineName(guideline)]);

/// The country may be known even if no validated local drug table is available.
String get localProtocolNotice => switch (Lang.i.code) {
  'tr' => 'Bu bölge için doğrulanmış bir doz tablosu yok. Kurumunun güncel protokolüne başvur.',
  'ro' => 'Nu avem un tabel de doze verificat pentru această regiune. Consultă protocolul în vigoare în unitatea ta.',
  'sk' => 'Pre tento región nemáme overenú tabuľku dávok. Pozri si aktuálny protokol svojho pracoviska.',
  'uk' => 'Для цього регіону немає перевіреної таблиці доз. Звернися до чинного протоколу свого закладу.',
  'ur' => 'اس خطے کے لیے دوا کی خوراک کی تصدیق شدہ جدول دستیاب نہیں۔ اپنے ادارے کا موجودہ پروٹوکول دیکھیں۔',
  'th' => 'ยังไม่มีตารางขนาดยาที่ผ่านการตรวจสอบสำหรับภูมิภาคนี้ โปรดดูแนวทางฉบับปัจจุบันของหน่วยงานของคุณ',
  'nb' => 'Vi har ingen verifisert doseringstabell for denne regionen. Se gjeldende prosedyre på arbeidsplassen din.',
  'ms' => 'Jadual dos untuk wilayah ini belum disahkan. Rujuk protokol terkini di tempat kerja anda.',
  'hu' => 'Ehhez a régióhoz nincs ellenőrzött adagolási táblázat. Nézd meg az intézményed hatályos protokollját.',
  'he' => 'אין טבלת מינונים מאומתת לאזור הזה. בדקו את הנוהל העדכני במוסד שלכם.',
  'cs' => 'Pro tuto oblast nemáme ověřenou tabulku dávek. Nahlédni do aktuálního protokolu svého pracoviště.',
  'da' => 'Vi har ingen verificeret doseringstabel for dette område. Se den gældende instruks på din arbejdsplads.',
  'hr' => 'Za ovo područje nemamo provjerenu tablicu doza. Pogledaj važeći protokol svoje ustanove.',
  'bn' => 'এই অঞ্চলের জন্য ওষুধের মাত্রার যাচাই করা তালিকা নেই। তোমার প্রতিষ্ঠানের বর্তমান প্রোটোকল দেখো।',
  'ca' => 'No disposem d’una taula de dosis verificada per a aquesta regió. Consulta el protocol vigent del teu centre.',
  'el' => 'Δεν υπάρχει επαληθευμένος πίνακας δόσεων για αυτή την περιοχή. Συμβουλέψου το ισχύον πρωτόκολλο του φορέα σου.',
  'fi' => 'Alueelle ei ole saatavilla tarkistettua annostaulukkoa. Katso käyttämäsi organisaation ajantasainen ohje.',
  'pt-PT' => 'Não temos uma tabela de doses validada para esta região. Consulta o protocolo em vigor na tua instituição.',
  'sl' => 'Za to območje nimamo preverjene preglednice odmerkov. Preveri veljavni protokol svoje ustanove.',
  'vi' => 'Chưa có bảng liều đã được xác minh cho khu vực này. Hãy xem phác đồ hiện hành tại cơ sở của bạn.',
  'de' => 'Für diese Region liegt keine geprüfte Dosierungstabelle vor. Beachte das aktuelle Protokoll deiner Einrichtung.',
  'fr' => 'Aucun tableau de doses validé pour cette région. Consulte le protocole en vigueur dans ton établissement.',
  'es' => 'No hay una tabla de dosis verificada para esta región. Consulta el protocolo vigente de tu centro.',
  'ar' => 'لا يتوفر جدول جرعات معتمد لهذه المنطقة. راجع البروتوكول الحالي في مؤسستك.',
  'it' => 'Per questa zona non è disponibile una tabella delle dosi verificata. Consulta il protocollo in vigore nella tua struttura.',
  'pt-BR' => 'Não há uma tabela de doses validada para esta região. Consulte o protocolo vigente na sua instituição.',
  'zh-Hans' => '暂无此地区经核实的剂量表。请查阅所在机构的现行规程。',
  'zh-Hant' => '目前沒有此地區經核實的劑量表。請查閱所屬機構的現行規範。',
  'ko' => '이 지역에 대해 검증된 용량표가 없습니다. 소속 기관의 최신 지침을 확인하세요.',
  'ja' => 'この地域の検証済みの投与量一覧はありません。所属施設の最新の手順を確認してください。',
  'pl' => 'Brak zweryfikowanej tabeli dawek dla tego regionu. Sprawdź aktualny protokół w swojej placówce.',
  'nl' => 'Er is geen gecontroleerde doseringstabel voor deze regio. Raadpleeg het actuele protocol van je instelling.',
  'id' => 'Belum ada tabel dosis terverifikasi untuk wilayah ini. Lihat protokol terbaru di fasilitas kesehatan tempatmu bekerja.',
  'hi' => 'इस क्षेत्र के लिए दवा की खुराक की सत्यापित तालिका उपलब्ध नहीं है। अपने संस्थान का मौजूदा प्रोटोकॉल देखें।',
  'ru' => 'Для этого региона нет проверенной таблицы дозировок. Сверьтесь с действующим протоколом вашего учреждения.',
  'sv' => 'Det finns ingen verifierad doseringstabell för den här regionen. Se de aktuella riktlinjerna på din arbetsplats.',
  _ => 'No verified dosing table is available for this region. Check your institution’s current protocol.',
};

/// Vaka alıştırmalarında ilaç adımının altında çıkan not.
String protocolNote() => switch (currentProtocol) {
      'erc' => t('Senin protokolün ERC: adrenalin ve amiodaron 3. şoktan sonra başlar. Bradikardide atropin 0,5 mg.',
          'Your protocol is ERC: epinephrine and amiodarone start after the 3rd shock. Atropine for bradycardia is 0.5 mg.'),
      'nrr' => t('Senin protokolün NRR: süren şoklanabilir ritimde adrenalin ve amiodaron 2. şoktan 1 dakika sonra başlar. Bradikardide atropin 0,5 mg.',
          'Your protocol is NRR: in persistent shockable arrest, epinephrine and amiodarone start 1 minute after the 2nd shock. Atropine for bradycardia is 0.5 mg.'),
      'anzcor' => t('Senin protokolün ANZCOR: adrenalin 2. şoktan sonra, amiodaron 3. şoktan sonra. Bradikardide atropin 500-600 mikrogram.',
          'Your protocol is ANZCOR: epinephrine after the 2nd shock, amiodarone after the 3rd. Atropine for bradycardia is 500–600 micrograms.'),
      'jrc' => t('Senin protokolün JRC: şok başarısız olursa adrenalin; şoka dirençli ritimde amiodaron, yoksa nifekalant ya da lidokain. Bradikardide atropin 0,5 mg.',
          'Your protocol is JRC: epinephrine after an unsuccessful shock; amiodarone for a shock-refractory rhythm, or nifekalant or lidocaine if it is unavailable. Atropine for bradycardia is 0.5 mg.'),
      'kacpr' => t('Senin protokolün KACPR: adrenalin şoktan sonra mümkün olan en kısa sürede, amiodaron ya da lidokain 2. şoktan sonra. Bradikardide atropin 1 mg.',
          'Your protocol is KACPR: epinephrine as soon as possible after the shock; amiodarone or lidocaine after the 2nd shock. Atropine for bradycardia is 1 mg.'),
      'aha' => t('Senin protokolün AHA: adrenalin 2. şoktan sonra, amiodaron 3. şoktan sonra. Bradikardide atropin 1 mg.',
          'Your protocol is AHA: epinephrine after the 2nd shock, amiodarone after the 3rd. Atropine for bradycardia is 1 mg.'),
      _ => localProtocolNotice,
    };
