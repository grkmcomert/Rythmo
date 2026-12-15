import 'expanded_locale_codes.dart';
import 'l10n.dart';
import 'rhythm_field_en.dart';
import 'rhythms_en.dart';

enum Danger { safe, watch, critical }

/// Vaka sorusu. [options] içinde ilk eleman her zaman doğru cevaptır (karıştırılır).
class Scenario {
  const Scenario(this.prompt, this.options, this.explain);
  final String prompt;
  final List<String> options;
  final String explain;
}

/// Ritmin farklı görünümlerinden biri (şekil varyantı). [Synth.variantSeed] ile aynı sırada tutulur.
class RhythmVariant {
  const RhythmVariant(this.name, this.note);
  final String name, note;
}

/// "Sahada ne yapılır?" notu: önce kilit bilgi, sonra sırayla adımlar, en sonda sık yapılan hatalar.
class FieldNote {
  const FieldNote(this.key, this.steps, this.avoid, {this.shock = ''});
  final String key;
  final List<String> steps, avoid;

  /// [kShockGuides] anahtarı. Boşsa rehber yok.
  final String shock;
}

/// "Şok mu, kardiyoversiyon mu?" rehberi: tek cümlelik kural ve ayrıntılı maddeler.
class ShockGuide {
  const ShockGuide(this.rule, this.points);
  final String rule;
  final List<String> points;
}

/// Defibrilasyon (asenkron şok) ile senkronize kardiyoversiyonun karıştırılmaması için ortak rehberler.
const Map<String, ShockGuide> kShockGuides = {
  'defib': ShockGuide('Ventriküler fibrilasyonda ve nabızsız ventriküler taşikardide defibrilasyon gerekir. SYNC kapalıdır.', [
    'Ne zaman: nabız yok ve ritim ventriküler fibrilasyon ya da nabızsız ventriküler taşikardi.',
    'Cihaz: SYNC KAPALI. Şok tuşuna basınca şok hemen çıkar.',
    'Neden senkron değil: ventriküler fibrilasyonda düzenli QRS yoktur, cihazın bağlanacağı R dalgası bulunamaz.',
    'Enerji: bifazik cihazda üreticinin önerdiği enerji (genelde 120-200 J).',
    'Şoktan hemen sonra nabza bakmadan 2 dk CPR yap.',
  ]),
  'cardio': ShockGuide('Bu taşikardi dolaşımı bozuyorsa ve nabız varsa şok R dalgasıyla eşleştirilir. Buna senkronize kardiyoversiyon denir.', [
    'Önce bağlantıyı kur. Tansiyon düşüklüğü, bilinç değişikliği ya da göğüs ağrısı hızlı ritimle mi başladı? Acil kardiyoversiyon kararı için dolaşımı bozanın taşikardi olması önemli.',
    'SYNC’i aç. Monitörde her R dalgasının üstünde bir işaret görmelisin.',
    'Tuşu basılı tut: cihaz şoku bir sonraki R dalgasında verir, bu yüzden şok anında çıkmaz. Elini hemen çekme.',
    'Neden R dalgası? T dalgası sırasında karıncık kası toparlanıyor. Şok bu hassas döneme denk gelirse ventriküler fibrilasyonu tetikleyebilir.',
    'Hasta bilinçliyse sedasyon ve analjezi (hekim talimatıyla).',
    'Her şoktan sonra SYNC’i kontrol et. Bazı cihazlarda kendiliğinden kapanır.',
    'Ritime ve cihaza uygun güncel protokolü izle. Amerikan Kalp Derneğinin 2025 yetişkin algoritmasında bifazik başlangıç enerjisi atriyal fibrilasyon ve atriyal flutter için 200 J, dar kompleks taşikardi ve monomorfik ventriküler taşikardi için 100 J.',
  ]),
  'both': ShockGuide('Tek biçimli ventriküler taşikardide önce nabza bak. Nabız yoksa defibrilasyon, nabız varsa ve taşikardi dolaşımı bozuyorsa senkronize kardiyoversiyon gerekir.', [
    'Nabız YOK: defibrilasyon. SYNC kapalı, asenkron şok, sonra 2 dk CPR.',
    'Nabız VAR ve hasta kararsız: senkronize kardiyoversiyon. SYNC açık, R dalgası işaretini gör, tuşu basılı tut.',
    'Nabız VAR ve hasta kararlı: şok yok. Monitör, IV yol, 12 derivasyonlu EKG, uzman desteği.',
    'Devam eden polimorfik ventriküler taşikardide asenkron şoku geciktirme. Değişken QRS şekli güvenilir senkronizasyonu engeller.',
    'SYNC açıkken ritim ventriküler fibrilasyona dönerse şok çıkmaz: SYNC’i kapatıp asenkron şok ver.',
  ]),
  // AHA 2025 yetişkin ileri yaşam desteği, bölüm 16 (sources.dart: ahaAls).
  'poly': ShockGuide('Devam eden polimorfik ventriküler taşikardide asenkron şok uygula.', [
    'Nabız yoksa CPR’a başla ve asenkron şok uygula (SYNC kapalı).',
    'Nabız olsa da devam eden ritimde asenkron şoku geciktirme. Değişken QRS şekli güvenilir senkronizasyonu engeller.',
    'Atak bittiyse uzamış QT olup olmadığını değerlendir. Uzamış QT ile tekrarlayan ataklarda magnezyum düşünülebilir.',
  ]),
  'none': ShockGuide('Bu ritimde şok uygulanmaz. Ekip canlandırmayı sürdürürken düzeltilebilecek nedenleri araştırır.', [
    'Asistolide ve nabızsız elektriksel aktivitede şokla sonlandırabileceğin bir ventriküler fibrilasyon ya da ventriküler taşikardi yoktur.',
    'CPR sürerken ekip erken adrenalin verir. Oksijen eksikliği ya da ciddi kan kaybı gibi düzeltilebilecek nedenleri gözden geçirir.',
    'Ritim ventriküler fibrilasyon ya da nabızsız ventriküler taşikardiye dönerse o zaman asenkron şok.',
  ]),
};

class Rhythm {
  const Rhythm({
    required this.id,
    required this.name,
    required this.group,
    required this.rate,
    required this.regular,
    required this.pWave,
    required this.pr,
    required this.qrs,
    required this.summary,
    required this.clue,
    required this.tips,
    required this.clinic,
    required this.danger,
    required this.tf,
    this.similar = const [],
    this.scenario,
    this.identifiable = true,
    this.window = 5.0,
    this.trap = '',
    this.field,
    this.variants = const [],
  });

  final String id, name, group, rate, regular, pWave, pr, qrs, summary, clue, clinic;
  final List<String> tips;
  final Danger danger;
  final List<(String, bool)> tf;
  final List<String> similar;
  String get englishName => kEnglishNames[id] ?? name;
  String get bilingualName => Lang.i.code == 'en' || name.toLowerCase() == englishName.toLowerCase()
      ? name
      : '$name\n$englishName';

  Rhythm? get comparison {
    for (final candidate in similar) {
      final other = rhythmById(candidate);
      if (other != null) return other;
    }
    return null;
  }
  final Scenario? scenario;
  final bool identifiable;
  final double window;

  /// En sık karıştığı ritim ve aradaki fark.
  final String trap;

  /// Yapılandırılmış saha notu (yoksa [clinic] gösterilir).
  final FieldNote? field;

  /// Ritmin farklı şekilleri, Synth varyant sırasıyla.
  final List<RhythmVariant> variants;
}


/// Defibrilasyon (asenkron şok) verilen ritimler: Atlas'ta elektrik simgesi taşır.
const kShockableIds = {'vf', 'vt', 'torsades', 'polyVT'};

bool isShockable(String id) => kShockableIds.contains(id);

/// Ritimlerin İngilizce tam adları. Birçok ritim İngilizce adıyla daha çok tanınır; Türkçe arayüzde
/// Türkçe adın altında gösterilir. Kısaltma kullanılmaz.
const kEnglishNames = <String, String>{
  'nsr': 'Normal Sinus Rhythm',
  'sinBrady': 'Sinus Bradycardia',
  'sinTachy': 'Sinus Tachycardia',
  'sinArr': 'Sinus Arrhythmia',
  'sinPause': 'Sinus Pause (Sinus Arrest)',
  'pac': 'Premature Atrial Contraction',
  'wap': 'Wandering Atrial Pacemaker',
  'mat': 'Multifocal Atrial Tachycardia',
  'at': 'Atrial Tachycardia',
  'af': 'Atrial Fibrillation',
  'flutter': 'Atrial Flutter',
  'svt': 'Supraventricular Tachycardia',
  'junctional': 'Junctional (Nodal) Rhythm',
  'pjc': 'Premature Junctional Contraction',
  'accJunc': 'Accelerated Junctional Rhythm',
  'pvc': 'Premature Ventricular Contraction',
  'bigeminy': 'Ventricular Bigeminy',
  'trigeminy': 'Ventricular Trigeminy',
  'nsvt': 'Non-Sustained Ventricular Tachycardia',
  'idio': 'Idioventricular Rhythm',
  'aivr': 'Accelerated Idioventricular Rhythm',
  'vt': 'Ventricular Tachycardia',
  'polyVT': 'Polymorphic Ventricular Tachycardia',
  'torsades': 'Torsades de Pointes',
  'vf': 'Ventricular Fibrillation',
  'asystole': 'Asystole',
  'pea': 'Pulseless Electrical Activity',
  'agonal': 'Agonal Rhythm',
  'av1': '1st-Degree Atrioventricular Block',
  'mobitz1': '2nd-Degree Atrioventricular Block Mobitz I (Wenckebach)',
  'mobitz2': '2nd-Degree Atrioventricular Block Mobitz II',
  'av2to1': '2:1 Atrioventricular Block',
  'av3': '3rd-Degree (Complete) Atrioventricular Block',
  'paced': 'Paced Rhythm',
};

/// İngilizce dışındaki arayüzler ritmin İngilizce adını da gösterebilir.
String? englishNameOf(Rhythm r) => Lang.i.code == 'en' ? null : kEnglishNames[r.id];

String englishRhythmNames(Iterable<String> ids, {String visibleText = ''}) {
  if (Lang.i.code == 'en') return '';
  final visible = visibleText.toLowerCase();
  return ids.map((id) => kEnglishNames[id]).whereType<String>()
      .where((name) => !visible.contains(name.toLowerCase())).toSet().join(', ');
}

/// Identify only names already printed in the text. Longer names take priority
/// so an explanation of polymorphic tachycardia does not also label its parent.
Iterable<String> rhythmIdsNamedIn(String text) sync* {
  final rhythms = [...kRhythms]..sort((a, b) => b.name.length.compareTo(a.name.length));
  String normalize(String value) {
    if (Lang.i.code == 'tr') value = value.replaceAll('I', 'ı').replaceAll('İ', 'i');
    return value.toLowerCase();
  }
  var remaining = normalize(text);
  final matches = <(int, String)>[];
  for (final rhythm in rhythms) {
    final name = normalize(rhythm.name);
    final index = remaining.indexOf(name);
    if (index == -1) continue;
    matches.add((index, rhythm.id));
    remaining = remaining.replaceAll(name, ' ' * name.length);
  }
  matches.sort((a, b) => a.$1.compareTo(b.$1));
  yield* matches.map((match) => match.$2);
}

/// Seçili dile göre ritim listesi. Türkçe ve İngilizce yazılmış içeriktir; diğer diller
/// İngilizce içeriğin çevirisidir (assets/i18n). Aynı dilde aynı nesneler döner (soru seçenekleri karşılaştırılır).
List<Rhythm> get kRhythms => switch (Lang.i.code) { 'tr' => trRhythms, 'en' => enRhythms, _ => _localized() };

List<Rhythm>? _locCache;
String _locCode = '';

List<Rhythm> _localized() {
  if (_locCache != null && _locCode == Lang.i.code) return _locCache!;
  _locCode = Lang.i.code;
  final source = (kExpandedLocaleCodes.contains(_locCode) || reviewingLocale(_locCode)) ? enRhythms : legacyEnglishRhythms;
  return _locCache = [for (final r in source) localizeRhythm(r)];
}

/// İngilizce ritim kaydının etkin dildeki karşılığı.
Rhythm localizeRhythm(Rhythm r) {
  final s = r.scenario;
  final f = r.field;
  return Rhythm(
    id: r.id,
    name: tx(r.name),
    group: tx(r.group),
    rate: tx(r.rate),
    regular: tx(r.regular),
    pWave: tx(r.pWave),
    pr: tx(r.pr),
    qrs: tx(r.qrs),
    summary: tx(r.summary),
    clue: tx(r.clue),
    tips: [for (final x in r.tips) tx(x)],
    clinic: tx(r.clinic),
    danger: r.danger,
    tf: [for (final x in r.tf) (tx(x.$1), x.$2)],
    similar: r.similar,
    scenario: s == null ? null : Scenario(tx(s.prompt), [for (final o in s.options) tx(o)], tx(s.explain)),
    identifiable: r.identifiable,
    window: r.window,
    trap: tx(r.trap),
    field: f == null ? null : FieldNote(
      tx(f.key), f.steps.map(tx).toList(), f.avoid.map(tx).toList(), shock: f.shock,
    ),
    variants: [for (final v in r.variants) RhythmVariant(tx(v.name), tx(v.note))],
  );
}

ShockGuide? shockGuideFor(String kind) {
  if (Lang.i.code == 'tr') return kShockGuides[kind];
  final guide = englishShockGuides[kind];
  if (guide == null || Lang.i.code == 'en') return guide;
  return ShockGuide(tx(guide.rule), guide.points.map(tx).toList());
}

String shockGuideTitle(String kind) => kind == 'none'
    ? t('Bu ritimde şok var mı?', 'Should you shock this rhythm?')
    : t('Şok mu, kardiyoversiyon mu?', 'Defibrillation or synchronized cardioversion?');

Rhythm? rhythmById(String id) {
  for (final r in kRhythms) {
    if (r.id == id) return r;
  }
  return null;
}

String get kClinicNote => t(
    'Rhythmo eğitim amaçlıdır. Gerçek hastada karar ve uygulama için güncel ACLS ve ulusal kılavuzlar ile yetkili hekim talimatı esastır.',
    'Rhythmo is for education only. In real patients, decisions and treatment follow current ACLS and national guidelines and the responsible physician.');

final List<Rhythm> trRhythms = [
  // ───────────── SİNÜS ─────────────
  const Rhythm(
    id: 'nsr',
    trap: 'İki şeritte de her QRS’nin önünde aynı biçimde bir P var. R tepeleri arasını say. Dört büyük kare yaklaşık 75/dk, yedi büyük kare yaklaşık 43/dk eder. İkinci hız sinüs bradikardisi aralığında.',
    field: FieldNote(
      'Düzenli bir ritim gördün. Şimdi hastanın nabzını kontrol ederek şeritteki atımlarla karşılaştır.',
      ['Hastayı değerlendir: şikâyet, bilinç, solunum, tansiyon.', 'Nabzı elle say ve monitördeki hızla uyuşup uyuşmadığına bak.', 'Hastanın durumu iyi görünmüyorsa solunumunu, kanama olasılığını ve kan şekerini de değerlendir.'],
      ['Organize bir ritim görülmesine rağmen hastada nabız alınamıyorsa nabızsız elektriksel aktiviteyi düşün.'],
    ),
    name: 'Normal Sinüs Ritmi',
    group: 'Sinüs',
    rate: '60-100/dk',
    regular: 'Düzenli',
    pWave: 'Var, her QRS’den önce, dik',
    pr: '0,12-0,20 sn',
    qrs: 'Dar (0,12 sn’den kısa)',
    summary: 'Sinüs ritmi adını, uyarıyı başlatan sinüs düğümünden alır. Dinlenen bir erişkinde hız 60–100/dk arasındaysa ve her uyarı karıncıklara normal biçimde ulaşıyorsa bu görünümü beklersin.',
    clue: 'Hız 75/dk ve ritim düzenli. Her dar QRS’den önce aynı biçimde bir sinüs P dalgası var. PR aralığı 0,16 saniye.',
    tips: [
      'Önce üç atım seç. Her birinde P, QRS ve T’yi aynı sırayla bulabiliyor musun?',
      'İlk iki R arasındaki mesafeyi ölç. Aynı mesafe seni üçüncü R’ye götürüyorsa ritim düzenli görünüyor.',
      'Şeridin köşesinde II yazıyor. Bu derivasyonda sinüs düğümünden çıkan uyarı genellikle yukarı yönlü bir P oluşturur.',
      'Bir sonraki atıma geç. P’nin şekli ve QRS’ye uzaklığı aynı kalıyor mu?',
    ],
    clinic: 'Tedavi gerekmez. Ama monitörde normal ritim görmek nabız olduğu anlamına gelmez, nabızsız elektriksel aktiviteyi unutma.',
    danger: Danger.safe,
    similar: ['sinBrady', 'sinTachy', 'sinArr'],
    tf: [
      ('Normal sinüs ritminde her QRS’den önce bir P dalgası bulunur.', true),
      ('Normal sinüs ritminde kalp hızı 100-150/dk arasındadır.', false),
    ],
  ),
  const Rhythm(
    id: 'sinBrady',
    trap: 'İki ritim de yavaş. Sinüs bradikardisi örneğinde P yukarı yönlü ve QRS’den önce geliyor. Kavşak ritmi örneğinde QRS’yi küçük, ters bir P izliyor.',
    field: FieldNote(
      'Hastaya baş dönmesi veya bayılma yaşayıp yaşamadığını sor. Bu belirtilerin yavaş ritimle aynı anda ortaya çıkması önemli.',
      ['Belirtilere bak: baş dönmesi, bayılma, göğüs ağrısı, hipotansiyon, bilinç bulanıklığı.', 'Belirti yoksa izle. Sporcuda ve uykuda yavaş nabız normal olabilir.', 'Bradikardi dolaşımı bozuyorsa hava yolu ve solunum desteklenir. Ekip damar yolu (IV) açar ve atropini kurum protokolüne göre değerlendirir. AHA’da ilk doz 1 mg, ERC’de 0,5 mg’dır. Her iki kılavuzda da toplam üst sınır 3 mg’dır.', 'Atropin kalp hızını artırmaya yardımcı olabilir. Dolaşım düzelmezse ekip cilt üzerinden geçici kalp pili uygulamasını (transkutanöz pacing) veya hekim kararıyla adrenalin ya da dopamin infüzyonunu değerlendirir.', 'Nedeni ara: beta bloker, kalsiyum kanal blokeri, digoksin, hipotermi, hipoksi, miyokart enfarktüsü.'],
      ['Yavaş nabzı tek başına tedavi etme; önce belirti var mı bak.', 'Atropin yanıt vermezse vakit kaybetmeden pacing’e geç.'],
    ),
    name: 'Sinüs Bradikardisi',
    group: 'Sinüs',
    rate: '60/dk’nın altı',
    regular: 'Düzenli',
    pWave: 'Var, normal',
    pr: '0,12-0,20 sn',
    qrs: 'Dar',
    window: 6,
    summary: 'Bradikardi, kalbin yavaş atması demek. Burada uyarıyı yine sinüs düğümü başlatıyor. Dinlenen erişkinde hız 60/dk’nın altında.',
    clue: 'Hız 60/dk’nın altında. Ritim düzenli, her dar QRS’den önce aynı biçimde bir sinüs P dalgası var.',
    tips: [
      'İki R tepesi arasına beşten fazla büyük kare sığıyor. 25 mm/sn hızda bu, kalp hızının 60/dk’nın altında olduğunu gösterir.',
      'Atımlar seyrekleşse de önce P, sonra QRS ve ardından T geliyor.',
      'Sporcularda ve uykuda normal olabilir.',
      'Yavaşlamayla birlikte baş dönmesi veya tansiyon düşüklüğü gelişirse dolaşım etkilenmiş olabilir.',
    ],
    clinic: 'Belirti yoksa genelde tedavi gerekmez. Belirtili (kararsız) bradikardide atropin, yanıt yoksa transkutanöz pacing veya infüzyon desteği.',
    danger: Danger.watch,
    similar: ['junctional', 'nsr', 'av1', 'sinPause'],
    tf: [
      ('Sporcularda dinlenirken sinüs bradikardisi görülebilir.', true),
      ('Sinüs bradikardisinde P dalgası kaybolur.', false),
    ],
    scenario: Scenario(
      'Sinüs bradikardisi olan hastanın nabzı 38/dk, kan basıncı 70/40 mmHg ve bilinci bulanık. Hangi müdahale önceliklidir?',
      ['Atropin verilmesi ve geçici kalp pili için hazırlık', 'Tansiyonun kendiliğinden düzelmesini beklemek', 'Nabız olduğu için rutin kontrol planlamak', 'Müdahaleden önce tüm ilaçların listesini çıkarmak'],
      'Burada önemli olan yalnızca 38/dk sayısı mı? Tansiyonun düşmesi ve bilincin bulanıklaşması dolaşımın da bozulduğunu gösteriyor. Ekip atropini değerlendirirken yanıt alınamazsa kullanılacak geçici pil için de hazırlık yapar.',
    ),
  ),
  const Rhythm(
    id: 'sinTachy',
    trap: 'İki ritimde de QRS dar ve atımlar sık. Sinüs taşikardisi örneğinde her QRS’den önce bir P seçiliyor. Diğer şeritte ayrı bir P bulmak zor. Başlangıç kaydı varsa hızın yavaş yavaş mı yoksa birden mi arttığına da bak.',
    field: FieldNote(
      'Sinüs düğümünü neyin hızlandırdığını araştır. Ateş, ağrı ya da sıvı kaybı düzelince hız da düşebilir.',
      ['Nedenleri tara: ateş, ağrı, kanama, hipovolemi, hipoksi, anksiyete, hipoglisemi, ilaç ve madde, pulmoner emboli.', 'Nedene yönelik uygula: oksijen, sıvı, ağrı kontrolü, ateş düşürme.', 'Hızı düşürmeye çalışma; neden düzelince hız kendiliğinden iner.', 'Hız 150’yi aşıyorsa ya da ani başladıysa supraventriküler taşikardi veya flutter olabilir, yeniden değerlendir.'],
      ['Adenozin ya da vagal manevra ile hızı düşürmeye çalışma: sinüs taşikardisi buna yanıt vermez.', 'Kanamalı hastada taşikardiyi bastırmak şokun belirtisini gizler.'],
    ),
    name: 'Sinüs Taşikardisi',
    group: 'Sinüs',
    rate: '100-150/dk',
    regular: 'Düzenli',
    pWave: 'Var (T dalgasının üstüne binebilir)',
    pr: 'Normal ya da kısa',
    qrs: 'Dar',
    summary: 'Taşikardi, dinlenen bir erişkinde hızın 100/dk’yı aşması demek. Ateşin çıktığında ya da koştuğunda sinüs düğümü daha sık uyarı gönderebilir. Buna sinüs taşikardisi diyoruz.',
    clue: 'Hız 130/dk ve ritim düzenli. Her dar QRS’den önce aynı biçimde bir sinüs P dalgası görülüyor.',
    tips: [
      'Örnekte iki R tepesi arasında üç büyük kareden az var. Bu yüzden hız 100/dk’nın üzerinde.',
      'Daha uzun bir kayıtta hızın genellikle kademeli olarak artıp azaldığını görürsün.',
      'P dalgaları var ama kısalan aralıkta T’nin üstüne binebilir.',
      'Ateşi olan ya da sıvı kaybeden birinde nabzın neden hızlandığını araştır.',
    ],
    clinic: 'Ritmi değil nedeni tedavi et: ağrı, ateş, kanama, hipoksi, hipovolemi, anksiyete.',
    danger: Danger.watch,
    similar: ['svt', 'nsr', 'flutter', 'at'],
    tf: [
      ('Sinüs taşikardisinde asıl hedef altta yatan nedeni bulmaktır.', true),
      ('Sinüs taşikardisinde P dalgası görülmez.', false),
    ],
  ),
  const Rhythm(
    id: 'sinArr',
    trap: 'Sinüs aritmisinde R aralıkları kısalıp yeniden uzarken P’ler yerinde kalıyor. Atriyal fibrilasyon örneğinde aralıklar belli bir sıra izlemiyor ve ayrı P dalgaları seçilmiyor.',
    field: FieldNote(
      'Normal bir varyant: tedavi gerekmez.',
      ['Hasta kararlıysa sadece not et.', 'Nefesle bağlantıya bak: nefes alırken hızlanıyor, verirken yavaşlıyor mu?', 'P dalgaları birbirine benziyorsa ve QRS darsa değişimin solunumla uyumlu olup olmadığını kontrol et.'],
      ['Atriyal fibrilasyon sanıp tedavi başlatma.', 'Belirtisiz sinüs aritmisine ilaç verme.'],
    ),
    name: 'Sinüs Aritmisi',
    group: 'Sinüs',
    rate: '60-100/dk',
    regular: 'Hafif düzensiz (nefesle değişir)',
    pWave: 'Var, hep aynı şekilde',
    pr: 'Normal',
    qrs: 'Dar',
    summary: 'Sinüs düğümü her seferinde tam aynı anda uyarı çıkarmaz. Solunuma bağlı sinüs aritmisinde nefes alırken atımlar sıklaşır, verirken seyrekleşir. Bu değişim özellikle gençlerde sık görülür.',
    clue: 'P dalgaları normal, QRS dar, R-R aralığı nefesle birlikte uzayıp kısalıyor.',
    tips: [
      'İki R tepesinin arasına önce daha az, sonra daha fazla kare sığıyor. Bu değişim birkaç atımda bir tekrarlanıyor.',
      'P dalgası hep aynı şekilde ve her QRS’nin önünde.',
      'Ritmin nefes alıp vermeyle birlikte değişip değişmediğine bak.',
      'R aralıkları değişince bir de P’lere bak. P’ler aynı kalıyorsa ve aralıklar nefesle değişiyorsa sinüs aritmisi aklına gelsin.',
    ],
    clinic: 'Tedavi gerekmez. Çocuk ve genç erişkinlerde sık görülen normal bir varyanttır.',
    danger: Danger.safe,
    similar: ['af', 'nsr', 'pac', 'sinPause', 'wap'],
    tf: [
      ('Solunumsal sinüs aritmisinde kalp hızı nefes alırken artar, verirken azalır.', true),
      ('Sinüs aritmisinde QRS’lerin önünde P dalgası bulunmaz.', false),
    ],
  ),
  const Rhythm(
    id: 'sinPause',
    trap: 'Sinüs aritmisinde aralıklar birkaç atım boyunca değişir. Duraklama örneğinde ise düzenli atımların arasına birden uzun bir boşluk giriyor. Boşluğun iki yanındaki aralıkları karşılaştır.',
    field: FieldNote(
      'Hastanın ne zaman bayıldığını sor. Bayılma şeritte gördüğün duraklamayla aynı ana denk geliyorsa o sırada beyne yeterince kan gitmemiş olabilir.',
      ['Hastayı değerlendir: baş dönmesi, bayılma, bilinç.', 'Belirtisiz ve duraklama kısaysa izle (uyku, sporcu, vagal etki).', 'Yavaş ritim dolaşımı bozuyorsa ekip bradikardi protokolünü izler. Hızı artırmak için atropin değerlendirir ve gerekirse cilt üzerinden geçici kalp pili uygulamaya hazırlanır.', 'İlaçları ve hastalıklı sinüs sendromunu düşün: beta bloker, kalsiyum kanal blokeri, digoksin.'],
      ['Şeritteki boşluğu tek başına yorumlama. Hastanın yanıtını, solunumunu ve nabzını değerlendir.', 'Duraklama sırasında bilinç kaybı oluyorsa hafife alma, pacemaker gerekebilir.'],
    ),
    variants: [
      RhythmVariant('Duraklamadan sonra sinüs atımı', 'Boşluğun sağındaki ilk QRS’ye bak. Hemen önünde alıştığın P var. Sinüs düğümü yeniden uyarı göndermiş.'),
      RhythmVariant('Duraklamayı sonlandıran kaçış atımı', 'Boşluktan sonraki ilk dar QRS’nin önünde P yok. Bu örnekte beklenen sinüs uyarısı gecikince kavşak devreye giriyor. Sonraki atımlarda P geri dönüyor.'),
    ],
    name: 'Sinüs Duraklaması (Sinüs Arresti)',
    group: 'Sinüs',
    rate: 'Altta yatan ritme bağlı (duraklamada yok)',
    regular: 'Düzensiz (ani uzun duraklama)',
    pWave: 'Atımlarda var, duraklamada hiç yok',
    pr: 'Normal',
    qrs: 'Dar',
    window: 8,
    summary: 'Düzenli sinüs atımları arasında beklediğin anda yeni bir P gelmiyor. Başka bir merkez de uyarı çıkarmazsa bir süre QRS göremiyorsun. Bu boşluğa sinüs duraklaması denir.',
    clue: 'Sinüs ritmi aniden duraklıyor. Bu sırada P dalgası ve QRS kompleksi görülmüyor. Ardından sinüs ritmi yeniden başlıyor.',
    tips: [
      'Duraklama sırasında P dalgası da yok, QRS de.',
      'Önce iki P arasındaki olağan süreyi ölç. Sonra duraklamanın iki yanındaki P’lerin arasına bu süreden kaç tane sığdığını kontrol et.',
      'Duraklamayı bazen P’siz bir kaçış atımı keser.',
      'Duraklama sırasında baş dönmesi veya bayılma olup olmadığını sor. Aynı süredeki bir duraklama herkeste aynı etkiyi yaratmaz.',
    ],
    clinic: 'Belirtisiz ve kısa duraklamada izle. Belirtili duraklamada bradikardi algoritması: atropin, yanıt yoksa transkutanöz pacing. İlaçları ve hastalıklı sinüs sendromunu düşün.',
    danger: Danger.watch,
    similar: ['sinArr', 'sinBrady', 'mobitz2'],
    tf: [
      ('Sinüs düğümü uyarı üretmeyi durdurduğunda sinüs kaynaklı P dalgaları kaybolur.', true),
      ('Sinüs durmasında duraklama her zaman P-P aralığının tam katıdır.', false),
    ],
    scenario: Scenario(
      'Sinüs ritminde dört saniyelik duraklamalar sırasında hasta bayılıyor. Kan basıncı 80/50 mmHg, nabız 36/dk. İlk yaklaşım ne olmalıdır?',
      ['Bradikardi protokolünü izle ve geçici kalp pili için hazırlan', 'Ritim geri geldiği için izlemle yetin', 'Önce bir sonraki duraklamanın süresini ölç', 'Nabız tamamen kaybolana kadar bekle'],
      'Bayılma tam duraklama sırasında oldu. Üstelik hastanın tansiyonu hâlâ düşük. Atımların geri gelmesi tek başına yeterli değil. Ekip bradikardi protokolüne göre atropini değerlendirir ve geçici pil için hazırlık yapar.',
    ),
  ),

  // ───────────── ATRİYAL ─────────────
  const Rhythm(
    id: 'pac',
    trap: 'İki örnekte de bir atım erken geliyor. Kulakçıktan başlayan erken atımda farklı bir P ve ardından dar bir QRS görüyorsun. Karıncıktan başlayan erken atımda ise QRS geniş ve hemen önünde ona ait bir P yok.',
    field: FieldNote(
      'Tek tük erken atım çoğu zaman ciddi bir soruna yol açmaz. Ne zaman ortaya çıktığını ve öncesinde ne olduğunu sor.',
      ['Belirti sor: çarpıntı, baş dönmesi.', 'Tetikleyicileri tara: kafein, sigara, stres, uykusuzluk, hipoksi, elektrolit bozukluğu.', 'Sık prematüre atriyal kontraksiyon varsa 12 derivasyonlu EKG çektir: atriyal fibrilasyon ya da supraventriküler taşikardi habercisi olabilir.', 'Kararsızlık yoksa tedavi gerekmez.'],
      ['Erken atımın kaynağını değerlendirirken QRS genişliğini ve öncesinde P dalgası olup olmadığını birlikte incele.'],
    ),
    name: 'Prematüre Atriyal Kontraksiyon',
    group: 'Atriyal',
    rate: 'Altta yatan ritme bağlı',
    regular: 'Düzensiz (erken atım)',
    pWave: 'Erken gelir, şekli farklı (ters ya da değişik)',
    pr: 'Genelde normal',
    qrs: 'Dar',
    window: 6,
    summary: 'Prematüre, beklenenden erken demek. Sinüs düğümü sıradaki uyarıyı göndermeden kulakçığın başka bir bölgesi uyarı çıkarıyor. Bu yüzden erken gelen P’nin biçimi değişiyor.',
    clue: 'Düzenli ritim sırasında beklenenden erken ve farklı biçimde bir P dalgası görülüyor. Ardından dar bir QRS geliyor.',
    tips: [
      'İlk iki R tepesinin arasını ölç. Aynı aralığı ikinci tepeden itibaren sayarsan üçüncü atımın beklediğinden önce geldiğini göreceksin.',
      'Bu örnekte erken uyarı karıncıklara olağan yoldan ulaştığı için QRS dar kalıyor.',
      'P dalgası diğerlerinden farklı görünür.',
      'Kafein, stres ve uykusuzlukla artabilir.',
    ],
    clinic: 'Genelde zararsızdır. Sık prematüre atriyal kontraksiyonlar atriyal fibrilasyon ya da supraventriküler taşikardi habercisi olabilir; tetikleyicilere ve belirtilere bak.',
    danger: Danger.safe,
    similar: ['pvc', 'sinArr', 'af', 'pjc', 'wap'],
    tf: [
      ('Prematüre atriyal kontraksiyonda erken gelen atımın QRS’si genellikle dardır.', true),
      ('Atriyal erken atım tanısı için QRS’nin geniş olması gerekir.', false),
    ],
  ),
  const Rhythm(
    id: 'wap',
    trap: 'İki şeritte de P’nin biçimi değişiyor. Bu kez P’leri saymak tek başına yetmez. Aynı sürede daha fazla QRS gördüğün hızlı örnekte 100/dk sınırı aşılmış. Bu bulgu multifokal atriyal taşikardiyi destekler.',
    field: FieldNote(
      'Hız 100’ün altında, P’leri değişen ritim: genellikle tedavi gerekmez.',
      ['Hasta kararlıysa izle.', 'Zemini ara: kronik obstrüktif akciğer hastalığı, hipoksi, ilaç etkisi.', 'Hız 100’ü geçerse multifokal atriyal taşikardiye dönmüş say ve oksijenasyona odaklan.'],
      ['Kardiyoversiyon ya da antiaritmik verme, gerekmez.', 'Hız normal diye nedeni araştırmayı atlama.'],
    ),
    name: 'Gezici Atriyal Pacemaker',
    group: 'Atriyal',
    rate: '100/dk’nın altı',
    regular: 'Hafif düzensiz',
    pWave: 'En az 3 farklı şekilde, şekil yavaş yavaş değişir',
    pr: 'Değişken (hafifçe oynar)',
    qrs: 'Dar',
    window: 6,
    summary: 'Buradaki “pacemaker” sözcüğü kalbin kendi uyarı merkezini anlatıyor. Uyarı kulakçığın farklı noktalarından çıktığı için aynı kayıtta en az üç P biçimi görüyorsun. Hız 100/dk’nın altında.',
    clue: 'Hız yaklaşık 75/dk ve ritim hafif düzensiz. En az üç farklı biçimde P dalgası görülüyor. PR aralığı değişken, QRS dar.',
    tips: [
      'Şeridin başından, ortasından ve sonundan birer atım seç. Aynı kayıtta en az üç farklı P biçimi arıyorsun.',
      'Burada ortalama hız 100/dk’nın altında. Aynı P çeşitliliğiyle birlikte hız 100/dk’yı aşarsa multifokal atriyal taşikardiyi düşün.',
      'PR aralığı P’nin şekline göre hafifçe değişir.',
      'Sporcuda, yaşlıda ve kronik obstrüktif akciğer hastalığında görülebilir, çoğu zaman zararsızdır.',
    ],
    clinic: 'Genellikle tedavi gerekmez. Zemindeki nedeni (kronik obstrüktif akciğer hastalığı, hipoksi, ilaç) düşün.',
    danger: Danger.safe,
    similar: ['mat', 'sinArr', 'pac'],
    tf: [
      ('Gezici atriyal ritimde hız 100/dk’nın altındadır.', true),
      ('Gezici atriyal ritimde P dalgaları hep aynı şekildedir.', false),
    ],
  ),
  const Rhythm(
    id: 'mat',
    trap: 'Her iki şeritte de R aralıkları düzensiz. Multifokal atriyal taşikardide farklı biçimlerde de olsa P’leri tek tek bulabiliyorsun. Atriyal fibrilasyonda ise ayrı P dalgaları seçilemiyor.',
    field: FieldNote(
      'Bu ritimde oksijen eksikliği, yani hipoksi, önemli bir tetikleyici olabilir. Önce solunumu ve kandaki oksijen düzeyini değerlendir.',
      ['Solunumu değerlendir: kronik obstrüktif akciğer hastalığı alevlenmesi, hipoksi.', 'Oksijen gereksinimini değerlendir. Hedef oksijen satürasyonunu hastanın durumuna ve kurum protokolüne göre belirle.', 'Elektrolit bozukluğunu (magnezyum, potasyum) hastanede düzelttir.', 'Hızı düşürmek için ilaç kararı hekimindir; sahada nedeni düzeltmeye odaklan.'],
      ['Kardiyoversiyon uygulama: ritim tek bir döngüden değil, birden çok odaktan geliyor.', 'P’leri tek tek seçebilmen bu ritmi atriyal fibrilasyondan ayırmaya yardımcı olur.'],
    ),
    name: 'Multifokal Atriyal Taşikardi',
    group: 'Atriyal',
    rate: '100-180/dk',
    regular: 'Tamamen düzensiz',
    pWave: 'En az 3 farklı şekilde P',
    pr: 'Değişken',
    qrs: 'Dar',
    summary: 'Multifokal, birden çok odaktan kaynaklanan demek. Kulakçıklarda uyarının başladığı yer değiştikçe P’nin biçimi de değişir. Aynı derivasyonda en az üç P biçimi, düzensiz aralıklar ve 100/dk’nın üzerinde bir hız arıyoruz.',
    clue: 'Ritim tamamen düzensiz ve hız 100/dk’nın üzerinde. Aynı derivasyonda en az üç farklı biçimde P dalgası görülüyor.',
    tips: [
      'Önce QRS’lerin solundaki küçük dalgaları bul. Aynı derivasyonda en az üç farklı P biçimi arıyorsun.',
      'Her P’nin başlangıcından onu izleyen QRS’nin başlangıcına kadar say. Uyarının çıktığı yer değiştikçe PR aralığı da değişebilir.',
      'Bu ritmi özellikle kronik akciğer hastalığı olan ve kandaki oksijen düzeyi düşen kişilerde görebilirsin.',
      'Peş peşe iki P birbirine benzeyebilir. Karar vermeden önce şeridin geri kalanındaki P’leri de karşılaştır.',
    ],
    clinic: 'Altta yatan nedeni düzelt (hipoksi, kronik obstrüktif akciğer hastalığı alevlenmesi, elektrolit bozukluğu). Kardiyoversiyon işe yaramaz.',
    danger: Danger.watch,
    similar: ['af', 'sinTachy', 'pac', 'wap', 'at'],
    tf: [
      ('Multifokal atriyal taşikardide en az üç farklı P dalgası şekli görülür.', true),
      ('Multifokal atriyal taşikardide P dalgası hiç görülmez.', false),
    ],
  ),
  const Rhythm(
    id: 'at',
    trap: 'İlk birkaç R aralığını karşılaştır. Atriyal taşikardi örneğinde aralıklar kısalıyor ve ters P’ler görülüyor. Diğer hızlı şeritte aralıklar baştan beri neredeyse eşit ve P ayrı seçilmiyor.',
    field: FieldNote(
      'Supraventriküler taşikardi gibi görünür ama ısınarak başlar ve P’si farklıdır. Kararsızsa senkronize kardiyoversiyon (SYNC açık), kararlıysa supraventriküler taşikardi yaklaşımı.',
      [
        'KARARSIZ: senkronize kardiyoversiyon. SYNC açık, bilinçliyse sedasyon, protokol enerjisi, tuşu basılı tut.',
        'KARARLI: şok yok. Vagal manevra, olmazsa adenozin. Adenozin atriyal taşikardiyi sonlandırmayabilir, yalnızca yavaşlatıp P’leri gösterebilir.',
        '12 derivasyonlu EKG çek, nedeni ara: dijital toksisitesi, kronik obstrüktif akciğer hastalığı, elektrolit, iskemi.',
        'Hız kontrolü ve ileri tedavi hekim kararıdır.',
      ],
      [
        'Adenozin ritmi dönüştürmedi diye şaşırma: atriyal taşikardinin tipik davranışıdır.',
        'Digoksin kullanan hastada blokla giden atriyal taşikardiyi gördüysen dijital toksisitesini düşün.',
      ],
      shock: 'cardio',
    ),
    name: 'Atriyal Taşikardi',
    group: 'Atriyal',
    rate: '150-250/dk (çoğunlukla 150-200)',
    regular: 'Düzenli',
    pWave: 'Var ama sinüs P’sinden farklı (ters ya da sivri), QRS’in hemen önünde',
    pr: 'Kısa ya da normal',
    qrs: 'Dar',
    window: 4,
    summary: 'Bu örnekte sinüs düğümü dışında, kulakçığın tek bir bölgesinden art arda hızlı uyarılar çıkıyor. Hepsi aynı noktadan başladığı için P dalgaları birbirine benziyor.',
    clue: 'Ritim başlangıçta giderek hızlanıyor, ardından düzenli hâle geliyor. Her dar QRS’den önce sinüs P dalgasından farklı, kendi aralarında benzer P dalgaları görülüyor.',
    tips: [
      'Bu örnekte P aşağı bakıyor. Her QRS’nin önünde aynı şekli tekrar bulabiliyor musun?',
      'İlk iki R arasındaki mesafeyi son iki R arasındakiyle karşılaştır. Bazı atriyal taşikardiler böyle yavaş yavaş hızlanır.',
      'Hız artarken QRS dar kalıyor. Bir atımın genişliği ile iki atım arasındaki süreyi ayrı ölç.',
      'Aynı biçimde tekrarlayan P’ler tek bir odağı düşündürür. P’lerin biçimi sık sık değişseydi uyarının birden çok yerden çıkma ihtimalini araştırırdın.',
    ],
    clinic: 'Kararsızsa senkronize kardiyoversiyon. Kararlıysa supraventriküler taşikardi yaklaşımı: vagal manevra, adenozin. Adenozin atriyal taşikardiyi sonlandırmayabilir, yalnızca yavaşlatıp P’leri ortaya çıkarabilir. Nedeni araştır.',
    danger: Danger.watch,
    similar: ['svt', 'sinTachy', 'flutter'],
    tf: [
      ('Fokal atriyal taşikardide P dalgasının şekli sinüs ritmindekinden farklı olabilir.', true),
      ('Atriyal taşikardi mutlaka aniden başlar ve aniden biter.', false),
    ],
  ),
  const Rhythm(
    id: 'af',
    trap: 'QRS’lerin arasına bak. Atriyal flutter örneğinde küçük dişler aynı aralıklarla tekrarlanıyor. Atriyal fibrilasyon örneğinde bu düzen yok. R aralıkları da değişken.',
    field: FieldNote(
      'Hastanın nabzı var. Hızlı ritim tansiyonunu düşürüyor ya da bilincini bozuyorsa ekip acil senkronize kardiyoversiyon uygular. Şokun R dalgasına denk getirilmesine senkronizasyon denir.',
      [
        'Önce kararlı mı kararsız mı: bilinç, tansiyon, göğüs ağrısı, kalp yetmezliği bulguları (nefes darlığı, akciğerde ral, ödem).',
        'Ritim hastayı kararsız hâle getiriyorsa senkronize kardiyoversiyon uygula. SYNC’i aç, R dalgası işaretlerini doğrula ve şok verilene kadar tuşu basılı tut. Gecikmeye yol açmadan sedasyon uygula ve enerji için güncel protokolü izle.',
        'Her şoktan sonra ritmi ve SYNC’in hâlâ açık olduğunu kontrol et.',
        'KARARLI: şok yok. Monitör, IV yol, 12 derivasyonlu EKG. Hız kontrolü kararını hekime bırak.',
        'Başlangıç zamanını sor: 48 saatten uzun ya da bilinmiyorsa pıhtı riski vardır, kardiyoversiyonu hekim değerlendirir.',
        'İnme belirtilerine bak: yüz kayması, kol güçsüzlüğü, konuşma bozukluğu.',
      ],
      [
        'Kararlı hastaya aceleyle şok verme.',
        'Atriyal fibrilasyonda SYNC kapalı (asenkron) şok verme: R dalgasına denk gelmeyen şok ventriküler fibrilasyon tetikleyebilir.',
        'Bilekten sayılan nabız monitördeki hızdan düşük çıkabilir (nabız eksikliği). Monitörü esas al.',
      ],
      shock: 'cardio',
    ),
    variants: [
      RhythmVariant('Orta hızda karıncık yanıtı', 'R aralıklarının bir kısmı kısa, bir kısmı uzun. Tek bir aralıktan bulduğun hız yanıltıcı olabilir. Şeridin tümündeki QRS’leri say.'),
      RhythmVariant('Hızlı karıncık yanıtı', 'QRS’ler sıklaştıkça aralıklar birbirine eşitmiş gibi görünebilir. Şeridi büyütüp art arda üç aralığı karşılaştır. Ayrı P dalgaları yine seçilmiyor.'),
      RhythmVariant('Yavaş karıncık yanıtı', 'QRS’ler seyrekleşmiş. Aralarda daha çok boşluk var ama hâlâ düzenli P dalgaları göremiyorsun. R aralıkları da eşit değil.'),
    ],
    name: 'Atriyal Fibrilasyon',
    group: 'Atriyal',
    rate: 'Çok değişken (kontrolsüzse 100-180+)',
    regular: 'Tamamen düzensiz',
    pWave: 'Yok, yerine titreyen taban çizgisi',
    pr: 'Ölçülemez',
    qrs: 'Dar',
    summary: 'Kulakçıkların farklı bölgeleri aynı anda ve uyum içinde uyarılamıyor. Bu yüzden tek tek P dalgalarını göremiyorsun. Uyarıların karıncıklara farklı aralıklarla ulaşması da ritmi düzensizleştiriyor.',
    clue: 'R-R aralıkları belirli bir örüntü olmadan değişiyor. Taban çizgisi titreşimli, P dalgaları seçilemiyor ve QRS kompleksleri dar.',
    tips: [
      'R-R aralıklarında tekrarlayan bir örüntü olmaması önemli bir ipucudur.',
      'Taban çizgisindeki küçük titreşimlerden birini seç. Sonraki QRS’nin önünde aynı şekli aynı uzaklıkta bulamıyorsun.',
      'Atriyumda pıhtı oluşabilir, inme riski artar.',
      'Hız kontrolsüzse buna hızlı ventrikül yanıtlı atriyal fibrilasyon denir.',
    ],
    clinic: 'Kararsızsa senkronize kardiyoversiyon, kararlıysa hız kontrolü. Pıhtı riski nedeniyle antikoagülasyon düşünülür.',
    danger: Danger.watch,
    similar: ['flutter', 'mat', 'sinArr'],
    tf: [
      ('Atriyal fibrilasyonda R-R aralıkları genellikle belirli bir örüntü olmadan değişir.', true),
      ('Atriyal fibrilasyonda her QRS’den önce net bir P dalgası bulunur.', false),
    ],
    scenario: Scenario(
      'Hızlı ventrikül yanıtlı atriyal fibrilasyon başladıktan sonra kan basıncı 75/40 mmHg’ye düşüyor. Nabız 150/dk. Hastada göğüs ağrısı ve bilinç bulanıklığı gelişiyor. Hangi müdahale önceliklidir?',
      ['Senkronize kardiyoversiyon', 'Ağızdan verilen ilacın etkisini beklemek', 'Şoku R dalgasıyla eşleştirmeden uygulamak', 'Nabız olduğu için izlemle yetinmek'],
      'Önce değişimin sırasına bak. Hız arttıktan sonra tansiyon düşmüş ve hastanın bilinci bulanıklaşmış. Nabız var ama hızlı ritim dolaşımı bozuyor. Bu nedenle ekip şoku R dalgasına denk getirerek senkronize kardiyoversiyon uygular.',
    ),
  ),
  const Rhythm(
    id: 'flutter',
    trap: 'Önce küçük dalgaların arasını karşılaştır. Flutter dalgaları düzenli aralıklarla tekrarlanır. Atriyal fibrilasyonda böyle bir sıra bulamazsın. Flutter’da karıncıklara geçen uyarı sayısı değişirse R aralıkları da düzensiz olabilir.',
    field: FieldNote(
      '150 civarı, çok düzenli, dar taşikardide flutter 2:1’i düşün. Kararsızsa senkronize kardiyoversiyon (SYNC açık).',
      [
        'Önce kararlılığı değerlendir.',
        'Ritim hastayı kararsız hâle getiriyorsa senkronize kardiyoversiyon uygula. SYNC’i aç ve R dalgası işaretlerini doğrula. Gecikmeye yol açmadan sedasyon uygula ve enerji için güncel protokolü izle.',
        'KARARLI: şok yok. Hız kontrolü ve antikoagülasyon kararını hekime bırak.',
        'Testere dişini II, III ve aVF derivasyonlarında ara, en net oralarda görünür.',
      ],
      [
        'Adenozin flutter’ı sonlandırmaz. Yalnızca iletimi geçici yavaşlatıp testere dişini ortaya çıkarabilir.',
        '2:1 flutter’ı supraventriküler taşikardi sanıp vagal manevra ve adenozinle vakit kaybetme.',
        'Kararsız hastada SYNC kapalı şok verme.',
      ],
      shock: 'cardio',
    ),
    variants: [
      RhythmVariant('4:1 iletim', 'Kulakçıklar dakikada 300 kez uyarılıyor. Her dört uyarıdan biri karıncıklara geçerse dakikada 75 QRS beklersin. Bazı dişler QRS’nin içinde kalabilir.'),
      RhythmVariant('2:1 iletim', 'Bu kez her iki uyarıdan biri geçiyor. 300 ÷ 2 = 150 atım/dk. Düzenli ve hızlı bir ritim gördüğünde QRS’lerin arasında kalan küçük dişleri ara.'),
      RhythmVariant('Değişken iletim', 'Küçük dişler aynı hızda sürerken QRS’lerin arası değişiyor. Çünkü karıncıklara bazen iki, bazen üç ya da dört uyarıdan biri geçiyor.'),
    ],
    name: 'Atriyal Flutter',
    group: 'Atriyal',
    rate: 'Atriyum ~300/dk, ventrikül genelde 75-150',
    regular: 'İletim oranı sabitse düzenli. Bu örnekte dört kulakçık uyarısına bir QRS düşüyor.',
    pWave: 'Testere dişi flutter dalgaları',
    pr: 'Ölçülemez',
    qrs: 'Dar',
    summary: 'Bir elektrik uyarısı kulakçıkta aynı yolu tekrar tekrar dolaşıyor. Şeritteki küçük, düzenli dişlerin her biri bir kulakçık uyarısını gösteriyor. Bunlara flutter dalgaları denir.',
    clue: 'Taban çizgisinde testere dişi görünümü, QRS dar, ritim genelde düzenli.',
    tips: [
      'QRS’lerin arasında testere dişini andıran düzenli flutter dalgalarını ara. Bazıları QRS’nin içinde kalabilir.',
      'Bu örnekte iki küçük diş arasında bir büyük kare var. Kulakçık hızı 300 ÷ 1 = 300/dk.',
      'İki QRS arasındaysa dört büyük kare var. Karıncık hızı 300 ÷ 4 = 75/dk. Dört uyarıdan biri iletiliyor.',
      'İletim 2:1 olsaydı aynı kulakçık hızında iki kat fazla QRS görürdün.',
    ],
    clinic: 'Hemodinamik olarak kararsızsa senkronize kardiyoversiyon uygulanır. Kararlıysa hız kontrolü ve antikoagülasyon değerlendirilir.',
    danger: Danger.watch,
    similar: ['af', 'svt', 'sinTachy', 'at'],
    tf: [
      ('Tipik atriyal flutterda testere dişi görünümünde dalgalar görülebilir.', true),
      ('Atriyal flutterda atriyum hızı yaklaşık 60/dk’dır.', false),
    ],
  ),

  // ───────────── NODAL ─────────────
  const Rhythm(
    id: 'svt',
    trap: 'Sinüs taşikardisi örneğinde P’yi her QRS’nin önünde bulabilirsin. Buradaki hızlı ritimde P’yi QRS’den ayırmak zor. Başlangıcın ani olması da bu ritmi destekler ama başlangıç anı bu kısa şeritte görünmüyor.',
    field: FieldNote(
      'Kararlıysa vagal manevra, olmazsa adenozin. Kararsızsa senkronize kardiyoversiyon (SYNC açık).',
      [
        'Kararlılığı değerlendir.',
        'Hasta stabilse ve ritim düzenli, QRS darsa vagal manevra denenebilir. Bu manevralar vagus sinirinin etkisini artırarak AV düğümündeki iletimi kısa süreliğine yavaşlatır. Modifiye Valsalva bunlardan biridir.',
        'Manevra işe yaramazsa uygun hastada ekip adenozini değerlendirir. İlk doz 6 mg’dır. Damar yolundan hızla verilir ve hemen ardından hat serum fizyolojikle yıkanır. Gerekirse ikinci doz 12 mg’dır.',
        'Adenozini büyük bir damardan (dirsek) ve hızlı ver. Kısa süreli göğüste sıkışma ve birkaç saniyelik duraklama normaldir.',
        'Ritim hastayı kararsız hâle getiriyorsa senkronize kardiyoversiyon uygula. SYNC’i aç ve R dalgası işaretlerini doğrula. Güncel enerji protokolünü izle. Acil kardiyoversiyonu adenozin veya sedasyon için geciktirme.',
      ],
      [
        'Geniş QRS’li taşikardide adenozin ya da verapamil deneme: bu ventriküler taşikardi olabilir.',
        'Karotis masajını sahada riskli kabul et, önce modifiye Valsalva.',
        'Kararsız hastada SYNC kapalı şok verme.',
      ],
      shock: 'cardio',
    ),
    name: 'Supraventriküler Taşikardi',
    group: 'Nodal',
    rate: '150-250/dk',
    regular: 'Çok düzenli (cetvelle çizilmiş gibi)',
    pWave: 'Genelde görünmez',
    pr: 'Ölçülemez',
    qrs: 'Dar',
    window: 4,
    summary: 'Supraventriküler, karıncıkların üstünden kaynaklanan demek. Bu geniş gruptan burada birden başlayıp birden sonlanan, düzenli ve dar QRS’li taşikardi örneğini inceliyoruz.',
    clue: 'Aniden başlayan düzenli taşikardide hız 180/dk. QRS dar ve ayrı bir P dalgası seçilemiyor.',
    tips: [
      'Atak birden mi başladı? Başlangıç kayıtta yoksa hastaya çarpıntının nasıl başladığını sor.',
      'İki R tepesi arasını işaretle. İşaretlerini diğer tepelere kaydırdığında aralıkların neredeyse eşit olduğunu göreceksin.',
      'Bu kayıtta iki R arasına iki büyük kare bile sığmıyor. Hız 150/dk’nın üzerinde.',
      'Hız tek başına ayrım yaptırmaz. Başlangıcın ani olması ve P’nin ayrı seçilememesi bu örnekteki ritmi destekliyor.',
    ],
    clinic: 'Kararlıysa vagal manevra (ör. modifiye Valsalva), olmazsa adenozin hızlı IV bolus ve ardından serum itmesi. Kararsızsa senkronize kardiyoversiyon.',
    danger: Danger.watch,
    similar: ['sinTachy', 'flutter', 'vt', 'at'],
    tf: [
      ('Paroksismal supraventriküler taşikardi genellikle aniden başlar ve aniden sonlanır.', true),
      ('Paroksismal supraventriküler taşikardide R-R aralıkları tipik olarak tamamen düzensizdir.', false),
    ],
    scenario: Scenario(
      'Ani çarpıntıyla başvuran genç erişkinin bilinci açık, kan basıncı 110/70 mmHg. Monitörde 190/dk hızında düzenli, dar QRS’li taşikardi var. İlk olarak hangi yöntem denenmelidir?',
      ['Vagal manevra', 'Senkronize kardiyoversiyon', 'Önce adenozin, sonra vagal manevra', 'Kalp masajı'],
      'Hız 190/dk olsa da hasta uyanık ve tansiyonu korunmuş. Ritim düzenli, QRS dar. Bu durumda ekip önce AV düğümünden iletimi kısa süreliğine yavaşlatan bir vagal manevra dener. Atak sürerse uygun hastada adenozin değerlendirilebilir.',
    ),
  ),
  const Rhythm(
    id: 'junctional',
    trap: 'Yavaş ritimde QRS’nin iki yanına da bak. Sinüs bradikardisinde önce dik bir P geliyor. Bu kavşak ritminde ise önce QRS, sonra ters bir P görüyorsun.',
    field: FieldNote(
      'Yavaş bir kavşak ritmi gördüğünde hastanın bilincini, tansiyonunu ve yakınmalarını birlikte değerlendir.',
      ['Belirtisiz ve nabız yeterliyse izle.', 'Nedeni ara: dijital toksisitesi, miyokart enfarktüsü (özellikle inferior), beta bloker, kalsiyum kanal blokeri, hipoksi.', 'Belirtiliyse bradikardi algoritması: atropin, pacing hazırlığı.', 'İlaç öyküsünü mutlaka sor.'],
      ['Kaçış ritmini bastırmaya çalışma: sinüs düğümü susmuş ve bu ritim kalbi ayakta tutuyor.'],
    ),
    variants: [
      RhythmVariant('QRS’den sonra ters P', 'Önce karıncıklar uyarılıyor. Uyarı kavşaktan yukarıya, kulakçıklara doğru da yayılıyor. Buna geriye doğru, yani retrograd iletim denir.'),
      RhythmVariant('QRS’den önce ters P', 'Bu kez uyarı önce kulakçıklara ulaşıyor. Ters P’nin başlangıcından QRS’ye kadar üç küçük kare bile yok. PR kısa.'),
      RhythmVariant('P seçilmiyor', 'Kulakçıklarla karıncıklar neredeyse aynı anda uyarılırsa P, QRS’nin içinde kalabilir. Böyle bir atımda PR ölçemezsin.'),
    ],
    name: 'Kavşak (Nodal) Ritmi',
    group: 'Nodal',
    rate: '40-60/dk',
    regular: 'Düzenli',
    pWave: 'Yok, ters ya da QRS’in hemen arkasında',
    pr: 'Yok ya da 0,12 sn’den kısa',
    qrs: 'Dar',
    window: 6,
    summary: 'AV düğümü ve çevresine kavşak diyoruz. Yukarıdan zamanında uyarı gelmezse kavşak ritmi devralabilir. Bu kaçış ritminde hız çoğunlukla 40–60/dk’dır.',
    clue: 'Hız 46/dk ve ritim düzenli. Her dar QRS’nin hemen ardından ters bir P dalgası görülüyor.',
    tips: [
      'Sinüs düğümünden zamanında uyarı gelmezse AV kavşağı ritmi devralabilir.',
      'QRS’nin iki yanını da incele. Ters P, QRS’den hemen önce ya da sonra gelebilir. Bazen de QRS’nin içinde kalır.',
      'Hız 40-60/dk. 60-100 ise akselere kavşak ritmi, 100 üstüyse kavşak taşikardisi.',
      'Uyarı karıncıklara olağan iletim yollarından hızla yayılıyor. Bu yüzden QRS dar.',
    ],
    clinic: 'Belirtisizse nedeni araştır (dijital toksisitesi, iskemi). Belirtiliyse bradikardi algoritması uygulanır.',
    danger: Danger.watch,
    similar: ['sinBrady', 'idio', 'av3', 'pjc', 'accJunc'],
    tf: [
      ('Kavşak ritminde P dalgası ters olabilir ya da hiç görülmeyebilir.', true),
      ('Kavşak ritminin tipik hızı 100-150/dk’dır.', false),
    ],
  ),
  const Rhythm(
    id: 'pjc',
    trap: 'Erken gelen dar QRS’yi bul. Kulakçık kaynaklı örnekte farklı biçimli P, QRS’nin önünde. Kavşak kaynaklı örnekte ters P, QRS’nin hemen arkasında.',
    field: FieldNote(
      'Zararsız erken atım: asıl iş tetikleyiciyi bulmak.',
      ['Belirti sor.', 'Tetikleyicileri tara: dijital toksisitesi, kafein, iskemi, elektrolit.', 'Sık prematüre kavşak kontraksiyonları kavşak ritmine dönebilir, izle.', 'Tedavi gerekmez.'],
      ['Geniş QRS’li erken atımla karıştırma: prematüre kavşak kontraksiyonunun QRS’i dardır.'],
    ),
    variants: [
      RhythmVariant('Erken QRS’den sonra ters P', 'Erken gelen dar QRS’yi bul. Hemen sağındaki küçük çukur ters P dalgası. Diğer atımlardaki P’lerin yerine de bak.'),
      RhythmVariant('Erken QRS’den önce ters P', 'Erken atımın hemen önünde aşağı bakan bir P var. P’nin başlangıcı ile QRS’nin başlangıcı birbirine çok yakın.'),
      RhythmVariant('Erken atımda P seçilmiyor', 'Beklediğinden önce gelen dar QRS’nin iki yanına da bak. P ayrı bir dalga olarak görünmüyor. Uyarılar aynı zamana denk gelmiş olabilir.'),
    ],
    name: 'Prematüre Kavşak Kontraksiyonu',
    group: 'Nodal',
    rate: 'Altta yatan ritme bağlı',
    regular: 'Düzensiz (erken atım)',
    pWave: 'Yok, ters ya da QRS’in hemen arkasında',
    pr: 'Yok ya da 0,12 sn’den kısa',
    qrs: 'Dar',
    window: 6,
    summary: 'Uyarı AV kavşağından beklenenden erken çıkıyor. Karıncıklara olağan iletim yoluyla ulaştığı için erken QRS çoğu zaman dar kalıyor.',
    clue: 'Düzenli ritim sırasında erken gelen dar bir QRS’nin hemen ardından ters bir P dalgası görülüyor.',
    tips: [
      'Atım erken gelir, QRS dar kalır.',
      'Geriye doğru iletilen P dalgası QRS’in hemen önünde ya da arkasında görülebilir veya QRS’in içinde gizlenebilir.',
      'P dalgası QRS’in hemen önündeyse PR aralığı 0,12 sn’den kısadır.',
      'Erken gelen P kulakçıktan başladığında da ters görünebilir. Buradaki ipucu, ters P’nin erken QRS’den sonra gelmesi.',
    ],
    clinic: 'Genellikle zararsızdır. Sık görülürse dijital toksisitesi, iskemi ve elektrolit bozukluklarını düşün.',
    danger: Danger.safe,
    similar: ['pac', 'pvc', 'junctional'],
    tf: [
      ('Kavşak kaynaklı erken atımlarda QRS genellikle dardır.', true),
      ('Prematüre kavşak kontraksiyonunda erken atımın önünde her zaman normal şekilli bir P bulunur.', false),
    ],
  ),
  const Rhythm(
    id: 'accJunc',
    trap: 'Her iki örnekte de uyarı kavşaktan çıkıyor. R tepeleri arasında yaklaşık dört büyük kare varsa hız 75/dk civarında. Altıdan fazla kare varsa 50/dk’nın altında. Daha hızlı olan örnek akselere kavşak ritmi.',
    field: FieldNote(
      'Dijital toksisitesini ve inferior miyokart enfarktüsünü düşün: ritmi değil nedeni tedavi et.',
      ['Belirti ve ilaç öyküsü sor, özellikle dijital.', 'Nedeni ara: inferior miyokart enfarktüsü, miyokardit, kalp cerrahisi sonrası, elektrolit.', 'Belirtisizse izle.', 'Hız 100’ü geçip hasta kararsızlaşırsa hekimle yönet.'],
      ['Bu ritmi bastırmak için antiaritmik verme: nedeni düzeltmek yeterlidir.'],
    ),
    variants: [
      RhythmVariant('Kısa PR ve ters P', 'Her QRS’nin hemen solundaki küçük çukuru bul. Ters P ile QRS arasındaki kısa süre ve yaklaşık 79/dk hız, hızlanmış kavşak ritmini destekliyor.'),
      RhythmVariant('P seçilmiyor', 'P’yi ayrı göremediğinde hızı kontrol et. R tepeleri arasında yaklaşık dört büyük kare var. Bu hız, kavşağın olağan kaçış hızının üzerinde.'),
      RhythmVariant('Kavşak taşikardisi', 'Burada hız yaklaşık 115/dk. 100/dk sınırı aşıldığı için bu örneğe artık kavşak taşikardisi diyoruz. Atımlar hâlâ düzenli ve QRS dar.'),
    ],
    name: 'Akselere Kavşak Ritmi',
    group: 'Nodal',
    rate: '60-100/dk (100’ün üstü: kavşak taşikardisi)',
    regular: 'Düzenli',
    pWave: 'Yok ya da ters (QRS’in önünde ya da arkasında)',
    pr: 'Yok ya da 0,12 sn’den kısa',
    qrs: 'Dar',
    window: 5,
    summary: 'Akselere, hızlanmış demek. Kavşak bu kez olağan kaçış hızını aşıyor ve dakikada 60–100 uyarı çıkarıyor. Hız normal sinüs aralığına denk gelebilir.',
    clue: 'Hız 79/dk ve ritim düzenli. Dar QRS’nin hemen önünde ters bir P dalgası var. PR aralığı kısa.',
    tips: [
      'Kavşaktan çıkan uyarılar dakikada 40–60 yerine yaklaşık 79 kez geliyor. “Hızlanmış” derken kavşağın kendi kaçış hızıyla karşılaştırıyoruz.',
      'Önce QRS’nin hemen soluna, sonra sağına bak. Ters P’yi göremiyorsan QRS ile aynı ana denk gelmiş olabilir.',
      'Yukarı bakan bir P beklerken bu örnekte küçük bir çukur görüyorsun. Uyarı kulakçıklara aşağıdan yukarıya yayılıyor.',
      'Hız 79/dk ve QRS dar diye burada durma. P’nin yönünü ve PR’nin ne kadar kısa olduğunu da hesaba kat.',
    ],
    clinic: 'Ritmi değil nedeni tedavi et: dijital toksisitesi, iskemi, elektrolit. Belirtisizse izle.',
    danger: Danger.watch,
    similar: ['junctional', 'nsr', 'svt'],
    tf: [
      ('Akselere kavşak ritminin hızı 60-100/dk civarındadır.', true),
      ('Akselere kavşak ritminde her QRS’in önünde dik ve normal bir P bulunur.', false),
    ],
  ),

  // ───────────── VENTRİKÜLER ─────────────
  const Rhythm(
    id: 'pvc',
    trap: 'Erken atımın öncesini ve genişliğini birlikte değerlendir. Kulakçık kaynaklı örnekte erken bir P’yi dar QRS izliyor. Karıncık kaynaklı örnekte ise ilişkili P göremiyorsun ve QRS geniş.',
    field: FieldNote(
      'Tek tük prematüre ventriküler kontraksiyon genelde zararsızdır; seri prematüre ventriküler kontraksiyon ve miyokart enfarktüsünde uyarıdır.',
      ['Belirti ve bağlama bak: göğüs ağrısı, miyokart enfarktüsü, elektrolit, ilaç.', 'Arka arkaya 3 ya da daha fazla prematüre ventriküler kontraksiyon ventriküler taşikardi sayılır: o başlığa geç.', 'Akut miyokart enfarktüsünde erken ventriküler atımlar sık veya çok odaklıysa ya da R dalgası önceki T dalgasının üzerine düşüyorsa defibrilatörü hazır tut.', 'Oksijen, monitör, IV yol. İlaç kararı hekimindir.'],
      ['Tek tük prematüre ventriküler kontraksiyonu sırf görüldü diye antiaritmikle bastırma.', 'Geniş erken atımı prematüre atriyal kontraksiyon sanma: önce QRS’in genişliğine bak.'],
    ),
    variants: [
      RhythmVariant('Tek odaktan gelen erken atım', 'Dar atımların arasındaki erken ve geniş QRS’yi bul. Aynı odaktan tekrarlayan erken atımların biçimleri genellikle birbirine benzer.'),
      RhythmVariant('Farklı biçimlerde erken atımlar', 'İlk geniş atımla sonrakinin yönünü karşılaştır. Farklı biçimler, erken uyarıların birden fazla odaktan çıkabileceğini düşündürür.'),
      RhythmVariant('T dalgası üzerine düşen R', 'Erken atım o kadar erken geliyor ki önceki atımın T dalgası henüz bitmemiş. Karıncıklar toparlanırken gelen bu uyarı tehlikeli bir ritmi tetikleyebilir.'),
    ],
    name: 'Prematüre Ventriküler Kontraksiyon',
    group: 'Ventriküler',
    rate: 'Altta yatan ritme bağlı',
    regular: 'Düzensiz (erken atım)',
    pWave: 'Erken atımda yok',
    pr: 'Yok',
    qrs: 'Geniş ve farklı biçimli',
    window: 6,
    summary: 'Bu kez erken uyarı bir karıncıktan çıkıyor. Uyarı kalp kasında hücreden hücreye yayıldığı için QRS, yanındaki normal atımlara göre daha uzun sürüyor.',
    clue: 'Erken gelen geniş QRS’nin önünde P dalgası seçilemiyor. T dalgası QRS’nin ana yönüne ters. Ardından uzun bir duraklama geliyor.',
    tips: [
      'İlk üç dar QRS’nin aralıklarını karşılaştır. Dördüncü QRS hem beklediğinden önce geliyor hem de daha geniş.',
      'Erken atımın hemen önünde ona ait bir P seçilmiyor.',
      'Erken atımda QRS’nin ana yönüne bak. Ardındaki T dalgası ters yöne gidiyor.',
      'Erken atımın iki yanındaki normal R tepeleri arasına yaklaşık iki olağan R aralığı sığıyor. Buna tam telafi edici duraklama denir.',
    ],
    clinic: 'Tek tük prematüre ventriküler kontraksiyon genelde zararsızdır. Arka arkaya 3 ve üstü prematüre ventriküler kontraksiyon = ventriküler taşikardi. Akut miyokart enfarktüsünde sık prematüre ventriküler kontraksiyon ve “R on T” fenomeni ventriküler taşikardi/ventriküler fibrilasyon riski taşır.',
    danger: Danger.watch,
    similar: ['pac', 'bigeminy', 'vt', 'pjc', 'trigeminy', 'nsvt'],
    tf: [
      ('Prematüre ventriküler kontraksiyonun QRS’si geniştir.', true),
      ('Prematüre ventriküler kontraksiyonun önünde her zaman normal bir P dalgası bulunur.', false),
    ],
  ),
  const Rhythm(
    id: 'bigeminy',
    trap: 'İki şeritte de erken ve geniş QRS var. Birinde araya tek tük giriyor. Bigeminide ise her normal atımın ardından geliyor. Bir kez gördüğün ikiliye bakıp karar verme, sıranın tekrarlandığını kontrol et.',
    field: FieldNote(
      'Elle sayılan nabız monitörden düşük çıkabilir: ikisini karşılaştır.',
      ['Nabzı elle say ve monitördeki hızla kıyasla.', 'Nedenleri tara: dijital toksisitesi, hipokalemi, hipomagnezemi, iskemi, kafein.', 'Belirti varsa hekimle konuş. Sık prematüre ventriküler kontraksiyon salvoları ventriküler taşikardiye dönebilir.', 'Defibrilatörü yakın tut.'],
      ['Düşük nabzı bradikardi sanıp bradikardi tedavisi başlatma: kayıp atımlar prematüre ventriküler kontraksiyonlardır.'],
    ),
    name: 'Ventriküler Bigemini',
    group: 'Ventriküler',
    rate: 'Değişken',
    regular: 'Her normal atımdan sonra bir erken ventriküler atım',
    pWave: 'Normal atımlarda var',
    pr: 'Normal atımlarda normal',
    qrs: 'Dar ve geniş dönüşümlü',
    window: 6,
    summary: 'Bigemini, atımların ikişerli bir sıra izlemesi demek. Burada her normal atımı karıncıktan gelen bir erken atım izliyor.',
    clue: 'Her normal atımdan sonra erken ve geniş bir QRS geliyor. Bu ikili düzen tekrarlanıyor.',
    tips: [
      'Her ikinci atım bir prematüre ventriküler kontraksiyon.',
      'Her üç atımda bir prematüre ventriküler kontraksiyon olursa buna trigemini denir.',
      'İki prematüre ventriküler kontraksiyon arka arkaya gelirse buna couplet denir.',
      'Prematüre ventriküler kontraksiyonlar nabız olarak hissedilmeyebilir: elle sayılan nabız monitördeki hızdan düşük çıkabilir.',
    ],
    clinic: 'Nedene bak: dijital toksisitesi, elektrolit bozukluğu, iskemi. Belirtiliyse tedavi gerekebilir.',
    danger: Danger.watch,
    similar: ['pvc', 'pac', 'vt', 'trigeminy'],
    tf: [
      ('Ventriküler bigeminide her normal atımı bir prematüre ventriküler kontraksiyon izler.', true),
      ('Ventriküler bigeminide tüm QRS’ler dardır.', false),
    ],
  ),
  const Rhythm(
    id: 'trigeminy',
    trap: 'İki geniş QRS arasına kaç dar QRS sığıyor? Bigeminide bir, trigeminide iki. Saymaya geniş QRS’den başlasan da sonuç değişmez.',
    field: FieldNote(
      'Her üç atımda bir prematüre ventriküler kontraksiyon: nabız monitörden düşük çıkabilir.',
      ['Nabzı elle say ve monitörle kıyasla.', 'Nedenleri tara: dijital toksisitesi, elektrolit bozukluğu, iskemi.', 'Belirti varsa hekimle değerlendir.', 'Defibrilatörü yakın tut.'],
      ['Düşük nabzı bradikardi sanma: kayıp atımlar prematüre ventriküler kontraksiyonlardır.'],
    ),
    name: 'Ventriküler Trigemini',
    group: 'Ventriküler',
    rate: 'Değişken',
    regular: 'Her iki normal atımdan sonra bir erken ventriküler atım',
    pWave: 'Normal atımlarda var',
    pr: 'Normal atımlarda normal',
    qrs: 'Dar, dar, geniş',
    window: 7,
    summary: 'Trigemini, üç atımlık bir sıranın tekrarlanması demek. Bu örnekte iki normal atımın ardından karıncıktan gelen bir erken atım var.',
    clue: 'İki dar QRS’den sonra erken ve geniş bir QRS geliyor. Bu üçlü düzen tekrarlanıyor.',
    tips: [
      'Her üçüncü atım prematüre ventriküler kontraksiyon.',
      'Her ikinci atım prematüre ventriküler kontraksiyon olsaydı bigemini olurdu.',
      'Prematüre ventriküler kontraksiyonlar nabız olarak hissedilmeyebilir: elle sayılan nabız monitörden düşük çıkabilir.',
      'Şeridin ilk atımı genişse saymaya oradan da başlayabilirsin. Bir sonraki geniş atıma kadar yine iki dar atım görürsün.',
    ],
    clinic: 'Nedene bak: dijital toksisitesi, elektrolit bozukluğu, iskemi. Belirtiliyse hekimle değerlendir, defibrilatörü yakın tut.',
    danger: Danger.watch,
    similar: ['bigeminy', 'pvc', 'nsvt'],
    tf: [
      ('Trigeminide her üçüncü atım bir prematüre ventriküler kontraksiyondur.', true),
      ('Trigeminide her ikinci atım bir prematüre ventriküler kontraksiyondur.', false),
    ],
  ),
  const Rhythm(
    id: 'nsvt',
    trap: 'İlk geniş QRS’den sonrakileri izle. Bir şeritte dar atımlar geri geliyor. Diğerinde hızlı dizi kaydın sonuna dek sürüyor. Sadece birkaç saniyelik kesite bakarak o atağın toplam süresini bilemezsin.',
    field: FieldNote(
      'Kısa ve kendiliğinden biten ventriküler taşikardi salvosu: hastaya ve nedene bak, uzarsa ventriküler taşikardi gibi yönet.',
      ['Belirtileri ve vital bulguları değerlendir.', 'Belirtisiz ve kısa salvoda izle, defibrilatörü hazır tut.', 'Nedeni ara: iskemi, miyokart enfarktüsü, elektrolit (potasyum, magnezyum), ilaç, kalp yetmezliği.', '30 saniyeden uzarsa ya da hasta kararsızlaşırsa sürekli ventriküler taşikardi gibi yönet.'],
      ['Kısa salvoyu görüp şok verme: nabız var ve hasta kararlıysa şok gerekmez.'],
    ),
    variants: [
      RhythmVariant('Altı atımlık dizi', 'İlk üç dar atımdan sonra saymaya başla. Art arda altı geniş atım geliyor. Dar QRS’ler geri döndüğünde dizinin bittiğini görüyorsun.'),
      RhythmVariant('İkili ve üçlü erken atımlar', 'İlk grupta iki, sonraki grupta üç geniş atım var. İkiliye couplet, üçlüye triplet denir. İki atım yetmez. Bu örnekteki hızlı üçlü, süreksiz ventriküler taşikardi ölçütünü karşılar.'),
      RhythmVariant('On atımlık dizi', 'İlk geniş atımdan dar QRS’lerin geri dönüşüne kadar say. On atım var. Dizinin ne kadar sürdüğünü anlamak için şeritte kapladığı süreye de bak.'),
    ],
    name: 'Süreksiz Ventriküler Taşikardi',
    group: 'Ventriküler',
    rate: 'Salvo içinde 100-250/dk',
    regular: 'Salvo düzenli, ritmin geneli düzensiz',
    pWave: 'Salvoda görünmez',
    pr: 'Salvoda yok',
    qrs: 'Salvoda geniş',
    window: 8,
    summary: 'Karıncık kaynaklı en az üç hızlı atım art arda gelir ve atak 30 saniye dolmadan kendiliğinden biter. Bu kısa atım dizisine salvo da denir.',
    clue: 'Sinüs atımları arasında en az üç geniş QRS art arda ve hızlı geliyor. Atak 30 saniyeden kısa sürüyor ve kendiliğinden sonlanıyor.',
    tips: [
      'Hızlı dizinin içinde art arda en az üç karıncık atımı arıyorsun. Hızı hesaplarken dizinin dışındaki yavaş atımları karıştırma.',
      'Yan yana iki erken karıncık atımına ikili, üçüne üçlü denir. İkili tek başına bu ritmin tanımı için yeterli olmaz.',
      'Atak 30 saniye dolmadan kendiliğinden sonlanır.',
      'Belirtileri ve atağın zamanını kaydet. Hastayı değerlendirdiğinde atak çoktan bitmiş olabilir.',
    ],
    clinic: 'Belirtisiz kısa salvoda izle ve defibrilatörü hazır tut. Nedeni ara: iskemi, elektrolit (potasyum, magnezyum), ilaç. 30 saniyeden uzarsa ya da hasta kararsızlaşırsa sürekli ventriküler taşikardi gibi yönet.',
    danger: Danger.watch,
    similar: ['vt', 'pvc', 'trigeminy'],
    tf: [
      ('Süreksiz ventriküler taşikardi kendiliğinden sonlanır ve 30 saniyeden kısa sürer.', true),
      ('Süreksiz ventriküler taşikardide atak her zaman 30 saniyeden uzun sürer.', false),
    ],
  ),
  const Rhythm(
    id: 'idio',
    trap: 'Her iki ritim de yavaş. Kavşaktan gelen uyarı normal iletim yolunu kullandığı için bu örnekte QRS dar. Karıncıktan başlayan örnekte ise QRS geniş ve atımlar daha seyrek.',
    field: FieldNote(
      'Önce nabız: nabız yoksa nabızsız elektriksel aktivite gibi, varsa bradikardi gibi yönet. Antiaritmik verme.',
      ['Hemen nabzı ve bilinci kontrol et.', 'Nabız yoksa: CPR + adrenalin, şok yok, H’leri ve T’leri ara.', 'Nabız var ve kararsızsa: bradikardi algoritması, atropin, transkutanöz pacing hazırlığı.', 'Sık nedenler: ağır iskemi, hiperkalemi, ilaç toksisitesi, kalp durması sonrası dönem.'],
      ['Lidokain ya da amiodaron verme: bu bir kaçış ritmi, bastırırsan kalbin son pacemaker’ını susturabilirsin.'],
    ),
    name: 'İdyoventriküler Ritim',
    group: 'Ventriküler',
    rate: '20-40/dk',
    regular: 'Düzenli',
    pWave: 'Yok',
    pr: 'Yok',
    qrs: 'Geniş',
    window: 8,
    summary: 'Üst merkezlerden karıncıklara zamanında uyarı ulaşmazsa karıncıkların içindeki bir odak devreye girebilir. Bu kaçış ritmi genellikle 20–40/dk hızındadır.',
    clue: 'Hız yaklaşık 30/dk ve ritim düzenli. QRS kompleksleri geniş, P dalgaları seçilemiyor.',
    tips: [
      'İki geniş QRS arasındaki uzun boşluğa bak. Burada karıncıklar yavaş bir kaçış ritmiyle çalışıyor.',
      'Hız 20-40/dk, geniş QRS, P yok.',
      'Hız 40-100 olursa akselere idyoventriküler ritim denir.',
      'Bu yavaş atımlar dolaşımı sağlayan tek ritim olabilir. Hızı ölçtükten sonra hastanın nabzını ve tansiyonunu değerlendir.',
    ],
    clinic: 'Önce nabız: nabız yoksa nabızsız elektriksel aktivite gibi yönet (CPR + adrenalin, şok yok). Nabız var ve belirtiliyse bradikardi algoritması (atropin, transkutanöz pacing). Antiaritmik verme.',
    danger: Danger.critical,
    similar: ['junctional', 'av3', 'paced', 'aivr', 'agonal'],
    tf: [
      ('İdyoventriküler ritimde QRS genellikle geniştir ve sinüs uyarısından bağımsız oluşur.', true),
      ('İdyoventriküler ritmin hızı genellikle 60-100/dk’dır.', false),
    ],
  ),
  const Rhythm(
    id: 'aivr',
    trap: 'Geniş QRS iki örnekte de var. Yavaş kaçış ritminde arada yaklaşık on büyük kare, hızlanmış ritimde dört büyük kare sayabilirsin. Farkı R aralıkları gösteriyor.',
    field: FieldNote(
      'Kalp krizinde tıkalı damarın açılmasıyla kan akışı yeniden başlar. Buna reperfüzyon denir. Bu sırada görülen ritim çoğu kez kendiliğinden düzelir.',
      ['Nabız ve belirtileri kontrol et.', 'Ritmin ne zaman başladığını öğren. Damarın açılmasından hemen sonra mı ortaya çıktı?', 'Hastanın yakınması yoksa ve dolaşımı iyiyse genellikle izlem yeterlidir. Ritmi baskılayan ilaçlara antiaritmik denir. Bu durumda rutin olarak kullanılmazlar.', 'Tansiyon düşerse veya bilinç değişirse ekip hastayı hemen yeniden değerlendirir.', 'Ventriküler taşikardiye dönüşürse ventriküler taşikardi algoritmasına geç.'],
      ['Geniş QRS gördüğünde hızı da hesapla. Bu örnekte hız 75/dk. Sadece QRS geniş diye şok uygulanmaz.'],
    ),
    name: 'Akselere İdyoventriküler Ritim',
    group: 'Ventriküler',
    rate: '40-100/dk',
    regular: 'Düzenli',
    pWave: 'Yok (görülürse QRS ile ilişkisiz)',
    pr: 'Yok',
    qrs: 'Geniş',
    window: 6,
    summary: 'Karıncıktaki odak, olağan kaçış hızından daha sık uyarı çıkarıyor. QRS hâlâ geniş. Tıkalı bir kalp damarında kan akışı yeniden sağlandığında bu ritim görülebilir.',
    clue: 'Koroner damar açıldıktan sonra 75/dk hızında düzenli bir ritim görülüyor. QRS kompleksleri geniş, P dalgaları seçilemiyor.',
    tips: [
      'Hız 40-100: idyoventriküler ritimden hızlı, ventriküler taşikardiden yavaş.',
      'Geniş QRS, P yok, ritim düzenli.',
      'Tıkalı bir kalp damarı açıldığında kalp kasına yeniden kan ulaşır. Buna reperfüzyon denir. Bu ritim o sırada ortaya çıkabilir.',
      'Çoğunlukla kısa sürer ve zararsızdır.',
    ],
    clinic: 'Belirtisiz ve kararlıysa izle, antiaritmikle bastırma. Hemodinami bozulursa hekimle birlikte yönet. Ventriküler taşikardiye dönüşürse ventriküler taşikardi algoritması.',
    danger: Danger.watch,
    similar: ['idio', 'vt', 'paced'],
    tf: [
      ('Akselere idyoventriküler ritim çoğunlukla zararsız bir reperfüzyon ritmidir.', true),
      ('Akselere idyoventriküler ritmin hızı 150-250/dk’dır.', false),
    ],
    scenario: Scenario(
      'Kalp krizinden sonra tıkalı damar açıldığında 75/dk hızında, düzenli, geniş QRS’li bir ritim başlıyor. Hastanın yakınması yok, kan basıncı 120/80 mmHg. Uygun yaklaşım hangisidir?',
      ['Ritmi ve dolaşımı izle', 'Hemen antiaritmik ver', 'Geniş QRS nedeniyle şok ver', 'Yakınması olmadığı için izlemi bitir'],
      'Damar yeni açılmış, hız 75/dk ve hastanın dolaşımı iyi. Bu sırada karıncıklardaki bir odak geçici olarak hızlanabilir. Ritim çoğu zaman kendiliğinden sonlandığı için ekip ritmi ve dolaşımı izler. Geniş QRS tek başına şok gerekçesi olmaz.',
    ),
  ),
  const Rhythm(
    id: 'vt',
    trap: 'İki ritimde de atımlar hızlı ve düzenli. Buradaki ventriküler taşikardide QRS geniş, karşısındaki supraventriküler taşikardi örneğinde dar. Gerçek bir hastada geniş QRS tek başına uyarının nereden çıktığını kanıtlamaz.',
    field: FieldNote(
      'Önce nabız: nabız yoksa asenkron şok (SYNC kapalı). Nabız var ama hasta kararsızsa senkronize kardiyoversiyon (SYNC açık).',
      [
        'Nabız ve bilinci kontrol et (10 sn). Karar üçe ayrılır: nabız YOK, nabız var ama KARARSIZ, nabız var ve KARARLI.',
        'NABIZ YOK: kalp durması. CPR başlat, SYNC kapalı, asenkron şok (defibrilasyon), hemen 2 dk CPR. Ventriküler fibrilasyon algoritmasıyla devam et.',
        'NABIZ VAR + KARARSIZ (hipotansiyon, bilinç bozukluğu, göğüs ağrısı, akut kalp yetmezliği): senkronize kardiyoversiyon. SYNC açık, monitörde R dalgalarının üstünde işaret görmelisin. Bilinçliyse sedasyon ve analjezi, enerji protokole göre (nabızlı monomorfik ventriküler taşikardi için kılavuz başlangıcı 100 J). Tuşu basılı tut, şok bir sonraki R dalgasında çıkar.',
        'Şekli sürekli değişen (polimorfik) ventriküler taşikardide cihaz R dalgasına bağlanamaz: kararsız hastada senkron bekleme, asenkron şok ver.',
        'NABIZ VAR + KARARLI: şok yok. Oksijen, IV yol, 12 derivasyonlu EKG, uzman desteği. İlaç (ör. amiodaron) hekim kararıdır.',
        'Geniş QRS’li düzenli taşikardiyi aksi ispatlanana kadar ventriküler taşikardi kabul et.',
      ],
      [
        'Nedeni belirsiz geniş QRS’li taşikardide verapamil dolaşımı bozabilir. İlaç seçimi için uzman desteği al.',
        'Nabızsız hastada senkron moda takılma: şok çıkmaz ve vakit kaybedersin. Nabız yoksa SYNC kapalı.',
        'Kararlı hastaya şok verme. Her şoktan sonra SYNC’in hâlâ açık olduğunu kontrol et, bazı cihazlarda kendiliğinden kapanır.',
      ],
      shock: 'both',
    ),
    variants: [
      RhythmVariant('Birbirine yaklaşan kompleksler', 'Hız yaklaşık 170/dk. Bir kompleksin nerede bitip diğerinin nerede başladığını seçmek zor olsa da benzer biçimlerin düzenli olarak tekrarlandığını görebilirsin.'),
      RhythmVariant('Tek tek seçilebilen geniş kompleksler', 'Hız yaklaşık 150/dk. Geniş QRS’ler birbirine benziyor ve düzenli geliyor. Genişlik tek başına uyarının karıncıktan çıktığını kanıtlamaz.'),
      RhythmVariant('Çok hızlı ventriküler taşikardi', 'Hız yaklaşık 220/dk. Tepeler çok yakın. Bir tepeyi izleyip sonraki birkaç atımda aynı biçimin tekrarlandığını kontrol et.'),
    ],
    name: 'Ventriküler Taşikardi',
    group: 'Ventriküler',
    rate: '100-250/dk',
    regular: 'Genelde düzenli',
    pWave: 'Genelde görünmez; görülürse QRS ile ilişkisiz (AV disosiyasyon)',
    pr: 'Yok',
    qrs: 'Geniş',
    window: 4,
    summary: 'Uyarılar karıncıklardan art arda ve hızla çıkıyor. Bu derste her atımda benzer görünen geniş QRS’leriyle tek biçimli ventriküler taşikardiyi inceleyeceğiz.',
    clue: 'Hız 170/dk ve ritim düzenli. Birbirine benzeyen geniş QRS kompleksleri art arda geliyor. P dalgaları seçilemiyor.',
    tips: [
      'Önce üç geniş atımı art arda izle. Arada olağan bir sinüs atımı var mı? Burada geniş atımlar hızlı bir dizi oluşturuyor.',
      'Geniş kompleksli taşikardiyi aksi ispatlanana kadar ventriküler taşikardi kabul et.',
      'Nabızlı ya da nabızsız olabilir.',
      'Nabızsız ventriküler taşikardi, ventriküler fibrilasyon gibi tedavi edilir: defibrilasyon.',
    ],
    clinic: 'Monomorfik ventriküler taşikardide nabız yoksa CPR’a başla ve defibrilasyon uygula. Nabız varsa ve hasta hemodinamik olarak kararsızsa senkronize kardiyoversiyon uygula. Kararlıysa ilaç tedavisini değerlendir ve uzman desteği al.',
    danger: Danger.critical,
    similar: ['svt', 'torsades', 'vf', 'polyVT', 'nsvt', 'aivr'],
    tf: [
      ('Nabızsız ventriküler taşikardide asenkron defibrilasyon uygulanır.', true),
      ('Ventriküler taşikardide QRS’ler dardır.', false),
    ],
    scenario: Scenario(
      'Hasta yanıtsız, solunumu yok ve nabız alınamıyor. Monitörde ventriküler taşikardi var. İlk müdahale ne olmalıdır?',
      ['CPR’a başla, defibrilatör hazır olunca asenkron şok ver', 'Şoku R dalgasıyla eşleştir', 'CPR’a başlamadan önce defibrilatörü bekle', 'Şoku erteleyip yalnızca CPR’a devam et'],
      'Kararı değiştiren bulgu nabız alınamaması. Bu bir kalp durması. Ekip hemen CPR’a başlar, cihaz hazır olur olmaz R dalgasını beklemeden şok verir ve hemen CPR’a döner.',
    ),
  ),
  const Rhythm(
    id: 'polyVT',
    trap: 'Torsades de polimorfik bir ritimdir. İki şeritte de QRS’lerin biçimi değişebilir. Atağın öncesinde QT uzunsa torsades düşünürsün. Yalnızca atağın ortasına bakarak bu ayrımı güvenle yapamazsın.',
    field: FieldNote(
      'Bu örnekte atak öncesi QTc normal. Devam eden polimorfik ventriküler taşikardide QRS biçimi sürekli değiştiği için şok güvenle R dalgasına denk getirilemez. Bu yüzden ekip hemen asenkron şok uygular.',
      [
        'Nabzı kontrol et.',
        'Nabız yoksa CPR’a başla. Ritim devam ediyorsa nabız olsa da asenkron şok uygula (SYNC kapalı).',
        'Atak sonlandıysa monitör, IV yol, 12 derivasyonlu EKG ve acil kardiyoloji değerlendirmesi.',
        'Nedeni ara: akut iskemi ve miyokart enfarktüsü en sık neden.',
        'QT uzamışsa ve ataklar tekrarlıyorsa torsades de pointes yaklaşımını gözden geçir.',
      ],
      [
        'Nabız yoksa ilaç vermek için defibrilasyonu geciktirme.',
        'QT aralığı normalse polimorfik ventriküler taşikardide rutin olarak magnezyum verilmez.',
      ],
      shock: 'poly',
    ),
    name: 'Polimorfik Ventriküler Taşikardi',
    group: 'Ventriküler',
    rate: '150-250/dk',
    regular: 'Düzensiz',
    pWave: 'Yok',
    pr: 'Yok',
    qrs: 'Geniş, şekil ve yön atımdan atıma değişir',
    window: 4,
    summary: 'Polimorfik ventriküler taşikardide geniş QRS’lerin biçimi ve yönü değişir. Atak öncesinde QT normalse kalp kasına giden kanın azalması olası nedenlerden biridir.',
    clue: 'Atak öncesinde QT aralığı normal. Taşikardi sırasında geniş QRS komplekslerinin biçimi ve yönü atımdan atıma değişiyor.',
    tips: [
      'QRS’lerin şekli ve yönü sürekli değişir.',
      'QT aralığını atak öncesindeki veya sonrasındaki EKG’de değerlendir. Torsades de pointes uzamış QT ile ilişkilidir.',
      'QT uzaması yoksa akut iskemiyi araştır.',
      'Ritim ventriküler fibrilasyona dönüşebilir.',
    ],
    clinic: 'Polimorfik ventriküler taşikardi devam ediyorsa hemen asenkron şok uygula. Nabız yoksa CPR’a başla. Atak sonlanınca QT aralığını ve olası akut iskemiyi değerlendir, acil kardiyoloji desteği al.',
    danger: Danger.critical,
    similar: ['torsades', 'vt', 'vf'],
    tf: [
      ('Polimorfik ventriküler taşikardide atak dışındaki QT aralığı normal olabilir.', true),
      ('Polimorfik ventriküler taşikardide QRS’ler birbirinin aynısıdır.', false),
    ],
    scenario: Scenario(
      'Nabız alınamayan hastanın monitöründe hızlı, geniş QRS’li bir ritim görülüyor. QRS biçimi atımdan atıma değişiyor. İlk müdahale ne olmalıdır?',
      ['CPR başlat ve asenkron şok ver', 'Şoku erteleyip magnezyumun etkisini bekle', 'Önce atak öncesindeki QT’yi ölç', 'Senkronize kardiyoversiyon uygula'],
      'Nabız yok ve hızlı ritim sürüyor. QRS’lerin biçimi sürekli değiştiği için cihaz şoku R dalgasıyla güvenilir biçimde eşleştiremez. Ekip CPR’a başlar ve cihaz hazır olur olmaz asenkron şok verir. Önceki QT’yi araştırmak bu adımları geciktirmemeli.',
    ),
  ),
  const Rhythm(
    id: 'torsades',
    trap: 'Tek biçimli ventriküler taşikardi örneğinde QRS’ler birbirine benziyor. Torsades örneğinde yön ve yükseklik değişiyor. Tanıyı destekleyen uzun QT’yi görmek için atak öncesindeki kayda da ihtiyacın var.',
    field: FieldNote(
      'Atak devam ediyorsa hemen asenkron şok uygula (SYNC kapalı). Uzamış QT ile tekrarlıyorsa magnezyumu değerlendir.',
      [
        'Nabzı kontrol et.',
        'Nabız yoksa CPR’a başla. Atak devam ediyorsa nabız olsa da asenkron şok uygula (SYNC kapalı).',
        'NABIZ VAR ve kararlı (atak kendiliğinden bitiyor): şok yok. IV magnezyum sülfat (1-2 g).',
        'QT uzatan ilaçları hekimle birlikte kes, potasyum ve magnezyumu düzelttir.',
        'Tekrarlayan ataklarda hızı artıran yaklaşımlar (pacing, isoproterenol) hekim kararıdır.',
      ],
      [
        'Amiodaron, prokainamid, sotalol gibi QT’yi daha da uzatan ilaçlardan kaçın.',
        'Atak sürüyorsa senkronizasyonu bekleyerek şoku geciktirme.',
        'Kararsız hastada SYNC’i açıp şokun çıkmasını bekleme.',
      ],
      shock: 'poly',
    ),
    variants: [
      RhythmVariant('Boyu değişen dalgalar', 'Çizginin üstündeki ve altındaki tepeleri izle. Dalgalar büyüyor, küçülüyor ve yeniden büyüyor. Torsades ayrımı için atak öncesindeki QT de önemli.'),
      RhythmVariant('Kendiliğinden biten kısa atak', 'Önce sinüs atımları var. Önceki T dalgası bitmeden gelen bir erken atımın ardından hızlı dizi başlıyor. Kayıt bitmeden sinüs ritmi geri dönüyor.'),
      RhythmVariant('Daha uzun döngüler', 'Birbirinden uzak iki büyük tepe grubu arasına bak. Dalgaların boyu daha yavaş değişiyor. Bu değişimi görmek için şeridin tamamını izle.'),
    ],
    name: 'Torsades de Pointes',
    group: 'Ventriküler',
    rate: '160-250/dk',
    regular: 'Düzensiz',
    pWave: 'Yok',
    pr: 'Yok',
    qrs: 'Geniş, genlik dalgalanır (iğ gibi)',
    window: 6,
    summary: 'Torsades de pointes, uzun QT ile ilişkili bir polimorfik ventriküler taşikardi türüdür. Polimorfik, atımların biçiminin değiştiği anlamına gelir. Burada dalgaların yüksekliği de artıp azalıyor.',
    clue: 'Atak öncesinde QT aralığı uzun. Taşikardi sırasında geniş QRS komplekslerinin genliği artıp azalıyor ve kompleksler taban çizgisi çevresinde dönüyor gibi görünüyor.',
    tips: [
      'QRS’lerin yüksekliği artıp azalırken ana yönleri de değişiyor.',
      'Atak öncesine dön. QRS’nin başından T’nin sonuna kadar geçen süreyi kalp hızına göre değerlendirdiğinde uzun bulman bu tanıyı destekler.',
      'Kanda magnezyumun azalmasına hipomagnezemi, potasyumun azalmasına hipokalemi denir. Her ikisi de bazı ilaçlar gibi riski artırabilir.',
      'Ventriküler fibrilasyona dönüşebilir.',
    ],
    clinic: 'Devam eden torsades’te hemen asenkron şok uygula. Nabız yoksa CPR’a başla. Uzamış QT ile tekrarlayan ataklarda IV magnezyum sülfatı değerlendir. Tetikleyici ilaçları kes ve elektrolitleri düzelt.',
    danger: Danger.critical,
    similar: ['vt', 'vf', 'af', 'polyVT'],
    tf: [
      ('Torsades de pointes uzamış QT ile ilişkilidir.', true),
      ('Torsades de pointes’te QRS’lerin genliği hep sabit kalır.', false),
    ],
    scenario: Scenario(
      'Uzamış QT’si olan bir hastada kendiliğinden sonlanan kısa torsades de pointes atakları görülüyor. Yeni bir atağı önlemeye hangi ilaç yardımcı olabilir?',
      ['Magnezyum sülfat', 'Adenozin', 'Atropin', 'Amiodaron'],
      'Sorudaki ataklar kendiliğinden bitmiş. Burada amaç yeni bir atağı önlemek. QT uzun olduğu için ekip magnezyum sülfatı değerlendirebilir. Amiodaron QT’yi daha da uzatabilir.',
    ),
  ),

  // ───────────── KALP DURMASI ─────────────
  const Rhythm(
    id: 'vf',
    trap: 'Ventriküler taşikardi örneğinde hızlı da olsa tek tek kompleksleri takip edebiliyorsun. Ventriküler fibrilasyonda ise sayabileceğin ayrı QRS’ler yok.',
    field: FieldNote(
      'Defibrilatör hazır olur olmaz asenkron şok ver (SYNC kapalı). Şoktan hemen sonra 2 dk CPR.',
      [
        'Yanıt, solunum ve nabzı en fazla 10 sn kontrol et. Hiçbiri yoksa hemen CPR başlat.',
        'Defibrilatörü aç, pedleri tak ve ritmi analiz ettir. Ventriküler fibrilasyon ya da nabızsız ventriküler taşikardi ise defibrilasyona hazırlan.',
        'SYNC’in kapalı olduğunu doğrula ve şarj et. Şarj olurken CPR sürsün.',
        '“Herkes geri çekilsin”: kimse hastaya ya da sedyeye dokunmasın, oksijeni uzaklaştır, sonra şoku ver (bifazik cihazda üreticinin önerdiği enerji, genelde 120-200 J).',
        'Şoktan hemen sonra nabza bakmadan 2 dk CPR. Sonra ritim kontrolü.',
        'IV/IO yol aç. Adrenalin 1 mg, sonra 3-5 dk’da bir: AHA’ya göre 2. şoktan sonra, ERC’ye göre (Avrupa, Türkiye) 3. şoktan sonra başlanır. 3. şoktan sonra ventriküler fibrilasyon sürüyorsa amiodaron 300 mg (ya da lidokain), gerekirse 5. şoktan sonra amiodaron 150 mg. H’leri ve T’leri ara.',
      ],
      [
        'Şoklar arasında CPR’ı bırakma, kesinti süresini en aza indir.',
        'Ventriküler fibrilasyonda SYNC’i açma: cihaz R dalgası bulamaz ve şok çıkmaz. Ventriküler fibrilasyonda SYNC her zaman kapalı.',
        'İnce ventriküler fibrilasyon ile asistoliyi ayırt edemiyorsan asistoli gibi yönet: şok yok, kaliteli CPR. Önce kabloyu, derivasyonu ve kazancı kontrol et.',
      ],
      shock: 'defib',
    ),
    variants: [
      RhythmVariant('Düzensiz dalgalanmalar', 'Sivri görünen bir çıkıntı seç ve bir sonrakinde aynı biçimi ara. Tekrarlayan QRS’ler bulamıyorsun. Bu yüzden çıkıntıları atım diye sayamazsın.'),
      RhythmVariant('İri dalgalı ventriküler fibrilasyon', 'Dalgalar belirgin ama biçimleri ve aralarındaki süreler değişiyor. Yüksek bir tepe görmek onu R dalgası saymak için yeterli mi? Önce bir QRS seçebilmen gerekir.'),
      RhythmVariant('İnce dalgalı ventriküler fibrilasyon', 'Dalgalar o kadar küçük ki çizgi uzaktan düz görünebilir. Bağlantıları, sinyalin ne kadar büyütüldüğünü ve başka bir derivasyondaki görünümü kontrol etmek ayrımda yardımcı olur.'),
    ],
    name: 'Ventriküler Fibrilasyon',
    group: 'Kalp durması',
    rate: 'Ölçülemez',
    regular: 'Tamamen düzensiz (kaos)',
    pWave: 'Yok',
    pr: 'Yok',
    qrs: 'Yok, kaotik dalgalanma',
    window: 4,
    summary: 'Karıncık kasının farklı bölgeleri birbirinden kopuk biçimde uyarılıyor. Etkili bir kasılma oluşmuyor ve kalp kan pompalayamıyor. Bu bir kalp durması ritmidir.',
    clue: 'Düzensiz dalgalanmalar arasında P dalgaları, QRS kompleksleri ve T dalgaları ayırt edilemiyor.',
    tips: [
      'Tekrarlayan bir QRS aramayı dene. Bir atımın nerede bitip ötekinin nerede başladığını seçemiyorsun.',
      'Dalgalar belirginse iri, çok küçükse ince dalgalı ventriküler fibrilasyondan söz ederiz.',
      'Hasta bilinçsiz ve nabızsız.',
      'Şoklanabilir ritimdir.',
    ],
    clinic: 'Hemen CPR + asenkron defibrilasyon. Her şoktan sonra 2 dk CPR, sonra ritim kontrolü. Adrenalin 2. (AHA) ya da 3. (ERC) şoktan sonra; 3. şoktan sonra ventriküler fibrilasyon sürerse amiodaron ya da lidokain.',
    danger: Danger.critical,
    similar: ['vt', 'torsades', 'asystole', 'polyVT'],
    tf: [
      ('Ventriküler fibrilasyonda defibrilasyon (şok) endikedir.', true),
      ('Ventriküler fibrilasyonda hasta genellikle nabızlıdır.', false),
    ],
    scenario: Scenario(
      'Hasta yanıtsız ve nabız alınamıyor. Monitörde ventriküler fibrilasyon var. Defibrilatör hazır olduğuna göre sıradaki müdahale nedir?',
      ['Hemen defibrilasyon uygula, ardından 2 dakika CPR yap', 'Şoku erteleyip önce adrenalin ver', 'Senkronize kardiyoversiyon', 'Sadece oksijen ver'],
      'Bu ritimde cihazın şoku eşleştirebileceği bir R dalgası yok. Defibrilatör de hazır. Ekip asenkron şok verir ve göğüs basılarına hemen dönerek iki dakika CPR uygular.',
    ),
  ),
  const Rhythm(
    id: 'asystole',
    trap: 'İnce ventriküler fibrilasyonda dalgalanmalar çok küçük olabilir. Bağlantıların yanı sıra kazancı, yani cihazın sinyali ne kadar büyüttüğünü kontrol et. İkinci bir derivasyona bakmak ayrımı kolaylaştırır.',
    field: FieldNote(
      'Hasta yanıtsızsa, normal solumuyorsa ve nabız alınamıyorsa CPR gecikmemeli. Ekip bir yandan kaydı doğrular. Asistolide şok uygulanmaz, adrenalin erken verilir.',
      ['Kablo, elektrot, kazanç ve derivasyonu kontrol et. İkinci derivasyondan doğrula.', 'Kaliteli CPR: dakikada 100-120 bası, 5-6 cm derinlik, kesintiyi en aza indir.', 'Mümkün olan en kısa sürede IV/IO adrenalin 1 mg, 3-5 dk’da bir.', 'H’leri ve T’leri ara ve düzelt.', 'Her 2 dk’da ritim kontrolü. Ventriküler fibrilasyon ya da nabızsız ventriküler taşikardiye dönerse şokla.'],
      ['Asistolide şok verme.', 'Düz çizgi gördün diye CPR’ı bırakma: önce hastaya ve bağlantılara bak.'],
      shock: 'none',
    ),
    name: 'Asistoli',
    group: 'Kalp durması',
    rate: 'Yok',
    regular: 'Yok',
    pWave: 'Yok',
    pr: 'Yok',
    qrs: 'Yok',
    summary: 'Asistolide karıncıklarda saptanabilir elektriksel etkinlik yoktur. Monitörde düz çizgi gördüğünde kaydın güvenilir olduğundan da emin olmalısın.',
    clue: 'Bağlantılar kontrol edildi. İki derivasyonda da çizgi neredeyse düz ve QRS kompleksi görülmüyor.',
    tips: [
      'Tam düz değil, hafif dalgalı bir çizgi görülebilir.',
      'Kalp durması ritmidir, şok verilmez.',
      'Önce elektrot, kablo ve kazanç (gain) ayarını kontrol et.',
      'Başka bir derivasyondan da doğrula.',
    ],
    clinic: 'Şok verilmez. Kaliteli CPR, adrenalin mümkün olan en kısa sürede; geri döndürülebilir nedenleri (H’ler ve T’ler) ara.',
    danger: Danger.critical,
    similar: ['vf', 'pea', 'idio', 'agonal'],
    tf: [
      ('Asistolide defibrilasyon (şok) endike değildir.', true),
      ('Asistoli şoklanabilir bir ritimdir.', false),
    ],
    scenario: Scenario(
      'Yanıtsız hastada nabız alınamıyor ve monitörde düz çizgi görülüyor. İlk yaklaşım ne olmalıdır?',
      ['CPR’ı sürdür, bağlantıları kontrol et ve gecikmeden adrenalin ver', 'Hemen 200 J şok ver', 'Senkronize kardiyoversiyon yap', 'Sadece takip et'],
      'Asistolide şok verilmez. Kaliteli CPR sürerken bağlantılar kontrol edilir, adrenalin verilir ve geri döndürülebilir nedenler araştırılır.',
    ),
  ),
  const Rhythm(
    id: 'pea',
    trap: 'İki şeritte de düzenli QRS’ler var. Hangisinde etkili dolaşım olduğunu anlamak için nabız bilgisine bak. Aynı elektriksel görünüm, nabzı olan ve olmayan iki hastada farklı anlam taşır.',
    field: FieldNote(
      'Düzenli QRS’ler görüyorsun ama hastanın nabzı yok. Bu durumda ekip CPR’a başlar, erken adrenalin verir ve dolaşımın neden durduğunu araştırır.',
      ['Nabzı en fazla 10 sn kontrol et.', 'CPR başlat, adrenalin mümkün olan en kısa sürede.', 'H’ler: hipovolemi, hipoksi, asidoz, hipo/hiperkalemi, hipotermi. T’ler: tansiyon pnömotoraksı, tamponad, toksinler, trombozlar.', 'Sahada en sık düzeltilebilenler: hipoksi (hava yolu, oksijen), hipovolemi (sıvı), tansiyon pnömotoraksı (dekompresyon, protokole göre).', 'Her 2 dk’da ritim kontrolü.'],
      ['Monitördeki düzenli ritme güvenip CPR’a ara verme.', 'Şok verme.'],
      shock: 'none',
    ),
    variants: [
      RhythmVariant('Dar QRS’li örnek', 'Karıncıkların düzenli olarak uyarıldığını görebiliyorsun. Bu hastada nabız alınamıyor. Dar QRS, kanın etkili biçimde pompalandığını göstermez.'),
      RhythmVariant('Geniş QRS’li örnek', 'Bu hastada da nabız yok. QRS’ler daha geniş ve daha seyrek olsa da tek tek seçilebiliyor. Tanı için yine elektriksel etkinliği nabız bilgisiyle birlikte değerlendir.'),
    ],
    name: 'Nabızsız Elektriksel Aktivite',
    group: 'Kalp durması',
    rate: 'Değişken',
    regular: 'Değişken',
    pWave: 'Değişken',
    pr: 'Değişken',
    qrs: 'Değişken',
    window: 6,
    identifiable: false,
    summary: 'Monitörde tek tek seçilebilen QRS’ler var ama hastada nabız alınamıyor. Nabızsız elektriksel aktiviteyi tanımak için şeritte gördüğünle hastada bulduğunu birlikte yorumlamalısın.',
    clue: 'Monitörde 70/dk hızında organize, dar QRS’li bir ritim görülüyor. Hasta yanıtsız ve nabız alınamıyor.',
    tips: [
      'Şeritte tek tek QRS’ler seçiliyor. Bu hastada nabız alınamadığını da bildiğinde iki bulguyu bir araya getirebilirsin.',
      'Şoklanabilir ritim değildir.',
      'Kalp neden etkili kan pompalayamıyor olabilir? Örneğin ağır kan kaybında kalbe yeterince kan dönmez.',
      'Dolaşan kan hacminin azalmasına hipovolemi, dokuların yeterince oksijen alamamasına hipoksi denir. İkisi de düzeltilmesi gereken olası nedenlerdir.',
    ],
    clinic: 'CPR + mümkün olan en kısa sürede adrenalin, şok yok. H’ler: hipovolemi, hipoksi, asidoz, hipo/hiperkalemi, hipotermi. T’ler: tansiyon pnömotoraksı, tamponad, toksinler, trombozlar.',
    danger: Danger.critical,
    similar: ['nsr', 'idio', 'asystole', 'agonal'],
    tf: [
      ('Nabızsız elektriksel aktivitede monitörde organize ritim görülebilir ama nabız alınamaz.', true),
      ('Nabızsız elektriksel aktivite şoklanabilir bir ritimdir.', false),
    ],
    scenario: Scenario(
      'Yanıtsız ve solunumu olmayan hastada karotis nabzı alınamıyor. Monitörde 70/dk hızında düzenli, dar QRS’li bir ritim var. Kalp durması hangi gruba girer?',
      ['Nabızsız elektriksel aktivite', 'Asistoli', 'Ventriküler fibrilasyon', 'Nabızsız ventriküler taşikardi'],
      'Şeritte tek tek QRS’leri sayabildiğin için asistoli veya ventriküler fibrilasyon düşünmezsin. Hız 70/dk ve QRS dar. Bu elektriksel etkinliğe rağmen hastada nabız alınamıyor. İki bulgu birlikte nabızsız elektriksel aktiviteyi gösterir.',
    ),
  ),
  const Rhythm(
    id: 'agonal',
    trap: 'İdyoventriküler ritim örneğinde yavaş da olsa benzer QRS’ler düzenli aralıklarla geliyor. Agonal ritimde komplekslerin biçimleri değişiyor ve aralarında uzun boşluklar var.',
    field: FieldNote(
      'Bu örnekte hasta yanıtsız ve nabız alınamıyor. Kalp durmasının şok uygulanmayan ritimlerinde olduğu gibi CPR ve adrenalin gerekir.',
      ['Nabız yoksa hemen CPR başlat.', 'Şok verme.', 'Adrenalin 1 mg mümkün olan en kısa sürede, 3-5 dk’da bir.', 'Hava yolu ve oksijenasyonu sağla, H’leri ve T’leri ara.'],
      ['Geniş QRS’leri yavaş ventriküler taşikardi sanıp şok vermeye kalkma.', 'Agonal solukları normal solunum sanma.'],
      shock: 'none',
    ),
    name: 'Agonal Ritim',
    group: 'Kalp durması',
    rate: 'Çok yavaş, giderek daha da yavaşlayabilir',
    regular: 'Düzensiz',
    pWave: 'Yok',
    pr: 'Yok',
    qrs: 'Geniş, bozuk, birbirine benzemeyen',
    window: 8,
    summary: 'Bu kayıtta uzun boşluklar arasında yalnızca birkaç geniş kompleks görüyorsun. Elektriksel etkinlik çok seyrek. Dolaşımın sürüp sürmediğini hastada kontrol etmen gerekir.',
    clue: 'Ritim çok yavaş ve düzensiz. Aralarında uzun boşluklar olan geniş komplekslerin biçimleri birbirinden farklı.',
    tips: [
      'Her kompleksin genişliğine ve yönüne bak. Burada geniş komplekslerin biçimleri birbirinden farklı.',
      'Atımlar çok seyrek. Birkaç saniyelik kesitte çok az atım gördüğün için tam hızı söylemek zor.',
      'Hasta yanıtsız ve nabızsızdır, bazen “nefes çekme” (agonal solunum) görülür.',
      'Hastayı değerlendir ve nabzı kontrol et. Monitöre bakarak nabız olup olmadığını anlayamazsın.',
    ],
    clinic: 'Nabız yoksa nabızsız elektriksel aktivite ve asistoli gibi yönet: kaliteli CPR + adrenalin, şok yok. H’leri ve T’leri ara. Agonal soluk alıp vermeyi normal solunum sanma.',
    danger: Danger.critical,
    similar: ['idio', 'asystole', 'pea'],
    tf: [
      ('Nabız alınamayan agonal ritimde defibrilasyon uygulanmaz.', true),
      ('Agonal ritim şoklanabilen bir ritimdir.', false),
    ],
    scenario: Scenario(
      'Hasta yanıtsız, solunumu yok ve nabız alınamıyor. Monitörde giderek seyrekleşen geniş QRS kompleksleri görülüyor. İlk müdahale ne olmalıdır?',
      ['CPR’a başla ve gecikmeden adrenalin ver', 'Asenkron şok ver', 'Senkronize kardiyoversiyon uygula', 'Sadece takip et'],
      'Geniş kompleksler var ama giderek seyrekleşiyorlar. Burada şokla sonlandırılacak bir taşikardi yok. Nabız alınamadığı için ekip CPR’a başlar, mümkün olduğunca erken adrenalin verir ve düzeltilebilecek nedenleri araştırır.',
    ),
  ),

  // ───────────── AV BLOKLAR ─────────────
  const Rhythm(
    id: 'av1',
    trap: 'Uzun bir PR gördüğünde sonraki birkaç atımı izle. Birinci derece blokta her P’nin ardından QRS geliyor. Mobitz I örneğinde PR giderek uzuyor ve sonunda bir P’yi QRS izlemiyor.',
    field: FieldNote(
      'Genelde zararsız: izle ve ilaç öyküsünü sor.',
      ['Belirti ve ilaç öyküsünü sor: beta bloker, digoksin, kalsiyum kanal blokeri.', 'Yeni gelişmişse ya da miyokart enfarktüsü ile birlikteyse monitörde izle, ilerleyebilir.', 'Kararlıysa tedavi gerekmez.'],
      ['Atropin ya da pacing gerekiyormuş gibi davranma: belirti yoksa gereksiz.'],
    ),
    name: '1. Derece Atriyoventriküler Blok',
    group: 'AV blok',
    rate: 'Altta yatan ritme bağlı (genelde 60-100)',
    regular: 'Düzenli',
    pWave: 'Var, her P’yi bir QRS izler',
    pr: '0,20 sn’den uzun ve sabit',
    qrs: 'Dar',
    summary: 'AV blok, uyarının kulakçıklardan karıncıklara geçişindeki aksaklıktır. Birinci derecede bütün uyarılar iletilir ama yolculuk uzar. PR aralığı 0,20 saniyeyi aşar.',
    clue: 'Her P’yi bir QRS izliyor ama PR aralığı 0,20 sn’den uzun ve her atımda aynı.',
    tips: [
      '25 mm/sn hızda P’nin başından QRS’nin başına beşten fazla küçük kare sayıyorsun.',
      'PR her atımda aynı uzunlukta.',
      'Her P’yi bir QRS izliyor. İletilmeden kalan uyarı yok.',
      'Bazı ilaçlar ve vagus sinirinin etkisi iletimi yavaşlatabilir.',
    ],
    clinic: 'Genelde tedavi gerekmez. Yeni gelişmiş ya da miyokart enfarktüsü ile birlikteyse izle, ilerleyebilir.',
    danger: Danger.safe,
    similar: ['mobitz1', 'mobitz2', 'nsr'],
    tf: [
      ('1. derece AV blokta tüm P dalgalarını bir QRS izler.', true),
      ('1. derece AV blokta PR aralığı her atımda biraz daha uzar.', false),
    ],
  ),
  const Rhythm(
    id: 'mobitz1',
    trap: 'QRS gelmeyen P’nin hemen öncesine dön. Mobitz I’de iletilen atımların PR aralıkları uzuyor. Mobitz II örneğinde aynı kalıyor.',
    field: FieldNote(
      'Genelde iyi huylu: belirti yoksa izle, belirti varsa atropin.',
      ['Belirti ve miyokart enfarktüsü bulgusu ara.', 'Belirtisizse izle.', 'Belirtili ya da kararsızsa bradikardi algoritması: atropin, gerekirse pacing.', 'Sık nedenler: inferior miyokart enfarktüsü, beta bloker, yüksek vagal tonus.'],
      ['Mobitz 2 ile karıştırma: PR uzuyorsa Wenckebach, sabit kalıyorsa Mobitz 2.'],
    ),
    name: '2. Derece Atriyoventriküler Blok Mobitz I (Wenckebach)',
    group: 'AV blok',
    rate: 'Ventrikül, atriyumdan yavaş',
    regular: 'Düzensiz (gruplar halinde)',
    pWave: 'Var, bazıları QRS’siz kalır',
    pr: 'Giderek uzuyor. Bir P iletilmeden kaldıktan sonra yeniden kısalıyor.',
    qrs: 'Dar',
    window: 7,
    summary: 'İkinci derece blokta bazı uyarılar karıncıklara ulaşamaz. Mobitz I’de uyarının geçişi her atımda biraz daha gecikir. Sonunda bir P’nin ardından QRS gelmez ve döngü yeniden başlar.',
    clue: 'PR aralığı giderek uzuyor. Ardından bir P dalgasını QRS izlemiyor ve döngü yeniden başlıyor.',
    tips: [
      'Önce peş peşe iletilen atımlarda PR’nin uzadığını, sonra bir P’nin ardından QRS gelmediğini görürsün.',
      'Uzun boşluğu bul. Boşluktan hemen sonraki PR’yi öncesindeki son PR ile karşılaştır. Yenisi daha kısa.',
      'Gecikme çoğunlukla AV düğümünde olur. P’lerin düzenli gelmesi sinüs düğümünün uyarı göndermeyi sürdürdüğünü gösterir.',
      'Eksik olan ne? P zamanında geliyor ama ardından QRS gelmiyor. Bu döngüye Wenckebach da denir.',
    ],
    clinic: 'Genelde zararsız ve belirtisiz. Belirtiliyse atropin; pacing nadiren gerekir.',
    danger: Danger.watch,
    similar: ['mobitz2', 'av1', 'av3', 'av2to1'],
    tf: [
      ('Klasik Mobitz I blokta PR aralığı giderek uzar ve ardından bir P dalgasını QRS izlemez.', true),
      ('Klasik Mobitz I blokta PR aralığı sabit kalır.', false),
    ],
  ),
  const Rhythm(
    id: 'mobitz2',
    trap: 'İki şeritte de QRS’nin gelmediği bir an var. Mobitz II örneğinde bu boşluğun iki yanındaki iletilen atımlarda PR aynı. Mobitz I’de boşluktan önce uzuyor, ardından kısalıyor.',
    field: FieldNote(
      'Tam bloğa gidebilir: pacing’e hazır ol, atropine güvenme.',
      ['Monitör, IV yol; pedleri tak ve hazırda tut.', 'Kararsızsa transkutanöz pacing. Atropin etkisiz kalabilir ve bloğu kötüleştirebilir.', 'Pacing’de sedasyon ve analjeziyi unutma, yakalamayı hastadan doğrula: spike’ı QRS ve nabız izliyor mu.', 'Hızla hastaneye yönlendir, çoğunlukla kalıcı pacemaker gerekir.'],
      ['Atropini tek çare sanma: bu blok His-Purkinje düzeyinde.', 'Pacing’e başlamadan önce pedleri takmayı unutma.'],
    ),
    name: '2. Derece Atriyoventriküler Blok Mobitz II',
    group: 'AV blok',
    rate: 'Ventrikül, atriyumdan yavaş',
    regular: 'Ani QRS düşmeleri nedeniyle düzensiz',
    pWave: 'Var, bazıları QRS’siz kalır',
    pr: 'İletilen atımlarda sabit. Bazı P’lerin ardından QRS gelmiyor.',
    qrs: 'Dar ya da geniş',
    window: 6,
    summary: 'İkinci derece bloğun bu tipinde de bazı P dalgalarının ardından QRS gelmez. Fark, iletilen atımlarda PR’nin giderek uzamamasıdır. Blok ilerlerse karıncık hızı daha da düşebilir.',
    clue: 'İletilen atımlarda PR aralığı sabit. Art arda birkaç iletilen atımdan sonra bir P dalgasını QRS izlemiyor.',
    tips: [
      'İletilen atımlarda PR sabit kalır. İletilmeyen P’nin öncesinde giderek uzayan bir PR görmezsin.',
      'Aksama genellikle AV düğümünden sonraki iletim yollarında, yani His demeti veya dallarında olur.',
      'İletim tümüyle kesilirse kulakçık uyarılarının hiçbiri karıncıklara ulaşamaz. Buna tam blok denir.',
      'Hasta iyi görünse bile tam bloğa ilerleme riski nedeniyle bu bulguyu önemse.',
    ],
    clinic: 'Tam bloğa ilerleyebilir; çoğunlukla kalıcı pacemaker endikasyonu vardır. Kararsızsa transkutanöz pacing, atropin etkisiz kalabilir.',
    danger: Danger.critical,
    similar: ['mobitz1', 'av3', 'av1', 'av2to1'],
    tf: [
      ('Mobitz II blokta iletilmeyen P dalgasından önce PR aralığı giderek uzamaz.', true),
      ('Mobitz II blokta tam AV bloka ilerleme riski yoktur.', false),
    ],
  ),
  const Rhythm(
    id: 'av2to1',
    trap: 'Mobitz I örneğinde peş peşe iletilen atımların PR sürelerini karşılaştırabilirsin. 2:1 blokta her ikinci uyarı iletilmediği için bu fırsat yok. Bu şeritle Mobitz tipini kesin söyleyemezsin.',
    field: FieldNote(
      'Her iki uyarıdan biri iletiliyor. Kulakçık hızı 76/dk ise karıncık hızı yalnızca 38/dk olur. Hastanın tansiyonunu ve bilincini kontrol et.',
      ['Belirti ve bilinci değerlendir.', 'Dar QRS, bloğun AV düğümünde olabileceğini düşündürür. Tek başına bloğun yerini kesinleştirmez.', 'Geniş QRS, sorunun AV düğümünün altındaki iletim yollarında olabileceğini düşündürür. Blok ilerleyebilir.', 'Yavaş ritim dolaşımı bozuyorsa ekip ciltteki pedlerle kalbe uyarı vermeye hazırlanır. Bu geçici desteğe transkutanöz kalp pili uygulaması denir.', 'İletim daha da azalırsa karıncık hızı düşebilir. Ritmi ve hastanın dolaşımını birlikte izle.'],
      ['Blok AV düğümünün altındaysa atropin etkisiz kalabilir. İlacın etkisini beklerken pil hazırlığını geciktirme.'],
    ),
    variants: [
      RhythmVariant('Dar QRS’li 2:1 blok', 'Her iki P’den yalnızca birini dar bir QRS izliyor. İletim AV düğümünde aksıyor olabilir. Genişlik tek başına bloğun yerini göstermez.'),
      RhythmVariant('Geniş QRS’li 2:1 blok', 'İki P’ye yine bir QRS düşüyor. QRS bu kez geniş. İletim sorunu AV düğümünün altındaki yollarda olabilir.'),
    ],
    name: '2:1 Atriyoventriküler Blok',
    group: 'AV blok',
    rate: 'Ventrikül atriyumun yarısı kadar (genelde 40-60)',
    regular: 'Düzenli (P-P ve R-R düzenli)',
    pWave: 'Var, her ikinci P’yi QRS izlemez',
    pr: 'İletilen P’lerde sabit',
    qrs: 'Dar ya da geniş',
    window: 6,
    summary: '2:1 oranı, her iki kulakçık uyarısından yalnızca birinin karıncıklara geçtiğini anlatır. Bu yüzden karıncık hızı kulakçık hızının yarısıdır.',
    clue: 'P dalgaları düzenli. Her iki P dalgasından yalnızca birini sabit bir PR aralığıyla QRS izliyor.',
    tips: [
      'İki P’den biri iletilir, biri bloke olur.',
      'İletilen atımlarda PR sabit görünebilir. Ama arka arkaya iki iletilen atım olmadığı için PR’nin giderek uzayıp uzamayacağını bilemezsin.',
      'QRS genişliği aksamanın yeri hakkında ipucu verebilir. Bu şeritte yalnızca genişliğe bakarak Mobitz tipini belirleyemezsin.',
      'Gizli kalan P’yi bulmak için T dalgasının tepesine ve inişine bak.',
    ],
    clinic: 'Belirtiye ve QRS genişliğine göre yönet. Geniş QRS ya da belirti varsa Mobitz 2 gibi: transkutanöz pacing hazırlığı, atropine güvenme. Dar QRS’te atropin denenebilir.',
    danger: Danger.watch,
    similar: ['mobitz1', 'mobitz2', 'sinBrady'],
    tf: [
      ('2:1 AV blokta her ikinci P dalgasını bir QRS izler.', true),
      ('2:1 AV blokta her P dalgasını bir QRS izler.', false),
    ],
    scenario: Scenario(
      'Geniş QRS’li 2:1 AV bloğu olan hastanın nabzı 38/dk, kan basıncı 78/44 mmHg ve bilinci bulanık. Hangi müdahale için gecikmeden hazırlık yapılmalıdır?',
      ['Cilt üzerinden geçici kalp pili uygulaması', 'Yalnızca atropinle izlem', 'Pil hazırlığından önce Mobitz tipini kesinleştirmek', 'Tansiyon kendiliğinden düzelene kadar izlemek'],
      'Her iki uyarıdan yalnızca biri karıncıklara ulaşıyor. Nabız çok yavaş, tansiyon düşük ve bilinç bulanık. Ekip kalbi cilt üzerinden uyaracak geçici pil desteğine hazırlanır. Bu kararı vermek için bloğun alt tipini kesinleştirmeyi beklemez.',
    ),
  ),
  const Rhythm(
    id: 'av3',
    trap: 'Mobitz II’de iletilen atımlarda PR aynı kalır. Tam blokta P dalgaları bazen QRS’ye yaklaşır, bazen ondan uzaklaşır. Birkaç atımı izlediğinde sabit bir eşleşme bulamazsın.',
    field: FieldNote(
      'Karıncıklar kendi yavaş ritimleriyle çalışıyor. Tansiyon düşüyor ve bilinç bozuluyorsa ekip cilt üzerinden geçici kalp pili uygulamasına hazırlanır.',
      ['Pedleri tak, monitör, IV yol, oksijen.', 'Kararsızsa transkutanöz pacing (sedasyon ve analjezi ile).', 'Pil uyarısının ardından bir QRS görüyor musun? Bu elektriksel yanıt. Aynı hızda nabız da alıyor musun? Bu da kalbin kan pompaladığını destekler.', 'Dar QRS’li (nodal) kaçışta atropin denenebilir, geniş QRS’te beklenti düşüktür.', 'Gerekirse hekimle: dopamin ya da adrenalin infüzyonu.'],
      ['Atropini beklerken pacing’i geciktirme.', 'Pil uyarısından sonra QRS görsen de dolaşımı ayrıca kontrol et.'],
    ),
    variants: [
      RhythmVariant('Geniş QRS’li kaçış', 'P’ler kendi düzeninde ilerlerken geniş QRS’ler çok daha seyrek geliyor. Uyarıyı karıncıklar başlattığında kaçış hızı genellikle 20–40/dk olur.'),
      RhythmVariant('Dar QRS’li kaçış', 'Bu örnekte kavşak ritmi devralmış. QRS dar, hız yaklaşık 46/dk. P’lerle QRS’ler hâlâ birbirinden bağımsız. Dar QRS, bloğun düzeldiği anlamına gelmez.'),
    ],
    name: '3. Derece (Tam) Atriyoventriküler Blok',
    group: 'AV blok',
    rate: 'Ventrikül 20-60/dk (geniş QRS’de genelde 20-40), atriyum daha hızlı',
    regular: 'P’ler düzenli, QRS’ler düzenli, ikisi birbirinden bağımsız',
    pWave: 'Var ama QRS ile ilişkisiz',
    pr: 'Değişken (ilişki yok)',
    qrs: 'Dar (nodal kaçış) ya da geniş (ventriküler kaçış)',
    window: 6,
    summary: 'Tam blokta kulakçıklardan çıkan uyarılar karıncıklara ulaşmaz. Karıncıklar kendi kaçış ritmiyle çalışır. Böylece aynı şeritte birbirinden bağımsız iki hız görürsün.',
    clue: 'P dalgaları ve QRS kompleksleri kendi içlerinde düzenli ancak birbirinden bağımsız. Ventrikül hızı atriyum hızından düşük.',
    tips: [
      'Önce P’lerin arasını, sonra R’lerin arasını ölç. İki düzen birbirinden bağımsız ilerliyor. Buna AV disosiyasyon denir.',
      'P ile en yakın QRS arasındaki süre değişiyor. Uyarılar birbirine bağlı olmadığı için bu süre gerçek bir PR aralığı sayılmaz.',
      'Ventrikül hızı atriyumdan yavaştır.',
      'P bazen QRS ya da T’nin içine gizlenir.',
    ],
    clinic: 'Kararsızsa transkutanöz pacing; geniş QRS’li kaçışta atropin etkisiz olabilir. Çoğunlukla kalıcı pacemaker gerekir.',
    danger: Danger.critical,
    similar: ['mobitz2', 'mobitz1', 'idio', 'av2to1'],
    tf: [
      ('3. derece AV blokta P dalgaları ile QRS’ler birbirinden bağımsızdır.', true),
      ('3. derece AV blokta PR aralığı her atımda sabittir.', false),
    ],
    scenario: Scenario(
      'Bayılma sonrası hastanın nabzı 32/dk, kan basıncı 80/50 mmHg. P dalgaları ile QRS kompleksleri birbirinden bağımsız. Hangi müdahale için gecikmeden hazırlık yapılmalıdır?',
      ['Cilt üzerinden geçici kalp pili uygulaması', 'Pedleri takmadan önce atropinin etkisini beklemek', 'Şoku R dalgasıyla eşleştirmek', 'Yalnızca tansiyonu takip etmek'],
      'P’ler ile QRS’lerin bağımsız ilerlemesi tam bloğu düşündürüyor. Karıncıklar dakikada yalnızca 32 kez atıyor ve hastanın tansiyonu düşük. Atropin bu durumda etkisiz kalabileceği için ekip geçici kalp pili hazırlığını geciktirmez.',
    ),
  ),
  const Rhythm(
    id: 'paced',
    trap: 'Her iki şeritte de QRS geniş. Pil ritmi örneğinde her QRS’nin hemen önünde ince bir çizgi var. İdyoventriküler ritim örneğinde bu çizgiyi görmüyorsun. Gerçek kayıtlarda pil uyarısı her zaman belirgin olmayabilir.',
    field: FieldNote(
      'Önce pilin hangi odacığı uyardığını belirle. Kulakçık uyarısından sonra P, karıncık uyarısından sonra QRS ararsın.',
      ['Hastanın nabzını, tansiyonunu ve bilincini değerlendir. Varsa pil kartına bak.', 'Karıncığı uyaran bir çizginin ardından QRS gelmiyorsa pilin uyarısına yanıt alınamamış olabilir.', 'Bir de nabzı kontrol et. QRS görmek elektriksel yanıtı gösterir. Kalbin etkili kan pompalayıp pompalamadığını hastada değerlendirirsin.', 'Yavaş ritim dolaşımı bozuyorsa ekip geçici pil desteği için hazırlık yapar ve cihazın kontrolünü ister.'],
      ['Kalbin kendi atımı geldiğinde pil uyarı vermeyebilir. Her QRS’nin önünde pil çizgisi görmemen tek başına arıza anlamına gelmez.', 'Defibrilatör pedlerini doğrudan pilin üzerine yerleştirme.'],
    ),
    variants: [
      RhythmVariant('Pil karıncığı uyarıyor', 'İnce çizgiden hemen sonra geniş bir QRS geliyor. Çizgi pilin uyarısı, QRS ise karıncığın yanıtı. İkisini tek atım say.'),
      RhythmVariant('Pil kulakçığı uyarıyor', 'İnce çizgiyi bu kez küçük bir P dalgası izliyor. Uyarı karıncıklara olağan yoldan ulaştığı için ardından dar bir QRS geliyor.'),
      RhythmVariant('Pil iki odacığı da uyarıyor', 'İlk ince çizgiden sonra P, ikinci çizgiden sonra geniş bir QRS var. İki pil uyarısına karşılık bir karıncık atımı sayıyorsun.'),
    ],
    name: 'Kalp Pili Ritmi (Pacemaker Ritmi)',
    group: 'AV blok',
    rate: 'Cihaz ayarına bağlı (genelde 60-80)',
    regular: 'Düzenli',
    pWave: 'Bu örnekte P seçilmiyor. Kulakçığı uyaran pillerde uyarı çizgisini P izleyebilir.',
    pr: 'İlişkili bir P görülmediği için bu örnekte ölçülemiyor.',
    qrs: 'Geniş (ventriküler pacing)',
    summary: 'Kalp pili gerektiğinde küçük bir elektrik uyarısı verir. Bu örnekte pil doğrudan karıncığı uyarıyor. İnce çizgi pilin uyarısını, ardından gelen geniş QRS karıncığın elektriksel yanıtını gösteriyor.',
    clue: 'Her geniş QRS kompleksinden hemen önce ince, dik bir uyarı çizgisi görülüyor.',
    tips: [
      'Pil uyarısının oluşturduğu ince çizgiye “spike” denir.',
      'Karıncığı uyarması gereken pil çizgisinden sonra QRS oluşmazsa elektriksel yanıt alınamamış olabilir. Buna yakalama kaybı denir.',
      'Sağ karıncıktan başlayan uyarı sol karıncığa daha geç ulaşabilir. Bu yüzden iki karıncığın uyarılması daha uzun sürer ve QRS geniş görünür.',
      'Pil çizgisi ve onu izleyen QRS birlikte tek bir karıncık atımına karşılık gelir.',
    ],
    clinic: 'Yakalama kaybı ya da algılama sorunu varsa cihaz kontrolü gerekir; hasta kararsızsa transkutanöz pacing düşünülür.',
    danger: Danger.watch,
    similar: ['idio', 'pvc', 'av3'],
    tf: [
      ('Ventrikül uyarımı etkili olduğunda pil uyarı çizgisinin ardından QRS kompleksi görülür.', true),
      ('Tek başına pil uyarı çizgisinin görülmesi, ventrikülün uyarıldığını kanıtlar.', false),
    ],
  ),
];
