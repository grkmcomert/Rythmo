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
  'defib': ShockGuide('Nabız yok = asenkron şok (defibrilasyon), SYNC kapalı.', [
    'Ne zaman: nabız yok ve ritim ventriküler fibrilasyon ya da nabızsız ventriküler taşikardi.',
    'Cihaz: SYNC KAPALI. Şok tuşuna basınca şok hemen çıkar.',
    'Neden senkron değil: ventriküler fibrilasyonda düzenli QRS yoktur, cihazın bağlanacağı R dalgası bulunamaz.',
    'Enerji: bifazik cihazda üreticinin önerdiği enerji (genelde 120-200 J).',
    'Şoktan hemen sonra nabza bakmadan 2 dk CPR yap.',
  ]),
  'cardio': ShockGuide('Nabız var ama hasta kararsız = senkronize kardiyoversiyon, SYNC açık.', [
    'Ne zaman: nabız var, ritim hızlı ve hasta kararsız (hipotansiyon, bilinç bozukluğu, göğüs ağrısı, şok bulguları, akut kalp yetmezliği). Kararlı hastaya şok yok.',
    'SYNC’i aç. Monitörde her R dalgasının üstünde bir işaret görmelisin.',
    'Tuşu basılı tut: cihaz şoku bir sonraki R dalgasında verir, bu yüzden şok anında çıkmaz. Elini hemen çekme.',
    'Neden senkron: şok T dalgasına denk gelirse ventriküler fibrilasyon tetikleyebilir.',
    'Hasta bilinçliyse sedasyon ve analjezi (hekim talimatıyla).',
    'Her şoktan sonra SYNC’i kontrol et. Bazı cihazlarda kendiliğinden kapanır.',
    'Ritime ve cihaza uygun güncel protokolü izle. Amerikan Kalp Derneğinin 2025 yetişkin algoritmasında bifazik başlangıç enerjisi atriyal fibrilasyon ve atriyal flutter için 200 J, dar kompleks taşikardi ve monomorfik ventriküler taşikardi için 100 J.',
  ]),
  'both': ShockGuide('Önce nabız: yok = asenkron şok (SYNC kapalı). Var ve kararsız = senkronize (SYNC açık).', [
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
  'none': ShockGuide('Bu ritimde şok YOK: ne defibrilasyon ne kardiyoversiyon.', [
    'Elektrik şoku, düzenli elektriksel aktivitesi olan ya da hiç aktivitesi olmayan kalbi düzeltmez.',
    'Yapılacak: kaliteli CPR + adrenalin, nedeni (H’ler ve T’ler) ara.',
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
    trap: 'En sık karıştığı: sinüs bradikardisi ve taşikardisi. Aradaki tek fark hız; 60-100 normaldir.',
    field: FieldNote(
      'Normal ritim, ama monitör kalbin elektriğini gösterir, hastayı değil: nabzı elinle kontrol et.',
      ['Hastayı değerlendir: şikâyet, bilinç, solunum, tansiyon.', 'Nabzı elle say ve monitördeki hızla uyuşup uyuşmadığına bak.', 'Hasta kötüyse nedeni ritimde değil başka yerde ara: solunum, kanama, kan şekeri.'],
      ['Monitörde normal ritim gördün diye hastayı sağlam sayma. Nabız yoksa bu nabızsız elektriksel aktivite olabilir.'],
    ),
    name: 'Normal Sinüs Ritmi',
    group: 'Sinüs',
    rate: '60-100/dk',
    regular: 'Düzenli',
    pWave: 'Var, her QRS’den önce, dik',
    pr: '0,12-0,20 sn',
    qrs: 'Dar (0,12 sn’den kısa)',
    summary: 'Kalbin normal elektrik düzeni: sinüs düğümü ateşler, uyarı doğru yoldan iner.',
    clue: 'Hız 60-100, ritim düzenli, her QRS’den önce bir P var, QRS dar.',
    tips: [
      'Her P dalgasını bir QRS, her QRS’yi bir T izler.',
      'R-R aralıkları eşit.',
      'P dalgası DII derivasyonunda yukarı bakar.',
      'Diğer tüm ritimleri bununla kıyaslarsın, ezberle.',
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
    trap: 'En sık karıştığı: kavşak ritmi. Sinüs bradikardisinde her QRS’in önünde dik bir P var, kavşak ritminde yok ya da ters.',
    field: FieldNote(
      'Hız yavaş ama asıl soru hastada belirti var mı: belirti yoksa tedavi yok.',
      ['Belirtilere bak: baş dönmesi, bayılma, göğüs ağrısı, hipotansiyon, bilinç bulanıklığı.', 'Belirti yoksa izle. Sporcuda ve uykuda yavaş nabız normal olabilir.', 'Belirti varsa (kararsız): hava yolu, oksijen, IV yol, atropin IV (AHA: 1 mg, 3-5 dk’da bir; ERC/Avrupa ve Türkiye: 0,5 mg; ikisinde de en fazla 3 mg). Kurumunun protokolüne uy.', 'Atropin yetmezse transkutanöz pacing ya da adrenalin/dopamin infüzyonu (hekim talimatıyla).', 'Nedeni ara: beta bloker, kalsiyum kanal blokeri, digoksin, hipotermi, hipoksi, miyokart enfarktüsü.'],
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
    summary: 'Normal sinüs ritmi ama yavaş: hız 60’ın altında.',
    clue: 'Her şey normal sinüs gibi ama hız 60/dk’nın altında.',
    tips: [
      'Tek fark hız: 60/dk altı.',
      'P-QRS-T ilişkisi bozulmaz.',
      'Sporcularda ve uykuda normal olabilir.',
      'Belirti varsa (baş dönmesi, hipotansiyon) asıl mesele başlar.',
    ],
    clinic: 'Belirti yoksa genelde tedavi gerekmez. Belirtili (kararsız) bradikardide atropin, yanıt yoksa transkutanöz pacing veya infüzyon desteği.',
    danger: Danger.watch,
    similar: ['junctional', 'nsr', 'av1', 'sinPause'],
    tf: [
      ('Sporcularda dinlenirken sinüs bradikardisi görülebilir.', true),
      ('Sinüs bradikardisinde P dalgası kaybolur.', false),
    ],
    scenario: Scenario(
      'Hastanın nabzı 38/dk, tansiyonu 70/40, bilinci bulanık. Monitörde sinüs bradikardisi var. Yaklaşımın?',
      ['Atropin hazırla, pacing’e hazırlan', 'Sadece takip et', 'Hemen defibrilasyon', 'Adenozin ver'],
      'Belirtili (kararsız) bradikardide ilk seçenek atropindir. Yanıt yoksa transkutanöz pacing ya da dopamin/adrenalin infüzyonu gündeme gelir.',
    ),
  ),
  const Rhythm(
    id: 'sinTachy',
    trap: 'En sık karıştığı: supraventriküler taşikardi. Sinüs taşikardisi yavaş yavaş hızlanır ve nadiren 150’yi aşar. Supraventriküler taşikardi aniden başlar, 150-250’dir ve çok düzenlidir.',
    field: FieldNote(
      'Ritmi değil nedeni tedavi et: hız bir sonuçtur.',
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
    summary: 'Normal sinüs ritmi ama hızlı. Nedeni çoğunlukla başka yerde: ateş, ağrı, kanama, korku.',
    clue: 'Hız 100’ün üstünde, P’ler görünüyor, ritim düzenli, QRS dar.',
    tips: [
      'Dinlenen erişkinde hız genellikle 150’yi aşmaz.',
      'Hız ani değil, yavaş yavaş artıp azalır.',
      'P dalgaları var ama kısalan aralıkta T’nin üstüne binebilir.',
      'Ritmi değil nedeni tedavi edersin: ateş, ağrı, hipovolemi, anksiyete.',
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
    trap: 'En sık karıştığı: atriyal fibrilasyon. Sinüs aritmisinde P dalgaları var ve düzensizlik nefesle döngüsel. Atriyal fibrilasyonda P yok ve düzensizlik rastgele.',
    field: FieldNote(
      'Normal bir varyant: tedavi gerekmez.',
      ['Hasta kararlıysa sadece not et.', 'Nefesle bağlantıya bak: nefes alırken hızlanıyor, verirken yavaşlıyor mu?', 'P dalgaları hep aynı ve QRS darsa başka bir şey arama.'],
      ['Atriyal fibrilasyon sanıp tedavi başlatma.', 'Belirtisiz sinüs aritmisine ilaç verme.'],
    ),
    name: 'Sinüs Aritmisi',
    group: 'Sinüs',
    rate: '60-100/dk',
    regular: 'Hafif düzensiz (nefesle değişir)',
    pWave: 'Var, hep aynı şekilde',
    pr: 'Normal',
    qrs: 'Dar',
    summary: 'Nefes alırken hız artar, verirken azalır. Özellikle genç ve sağlıklılarda normaldir.',
    clue: 'P dalgaları normal, QRS dar, R-R aralığı nefesle birlikte uzayıp kısalıyor.',
    tips: [
      'Düzensizlik döngüsel: yavaşla, hızlan, yavaşla.',
      'P dalgası hep aynı şekilde ve her QRS’nin önünde.',
      'Düzensiz görünse de hastalık değil, solunumla ilişkili.',
      'Atriyal fibrilasyondan farkı: P dalgaları var ve düzensizlik rastgele değil.',
    ],
    clinic: 'Tedavi gerekmez. Çocuk ve genç erişkinlerde sık görülen normal bir varyanttır.',
    danger: Danger.safe,
    similar: ['af', 'nsr', 'pac', 'sinPause', 'wap'],
    tf: [
      ('Sinüs aritmisi solunumla ilişkilidir.', true),
      ('Sinüs aritmisinde QRS’lerin önünde P dalgası bulunmaz.', false),
    ],
  ),
  const Rhythm(
    id: 'sinPause',
    trap: 'En sık karıştığı: sinüs bloğu. Sinüs durmasında duraklama P-P aralığının tam katı değildir, duraklamadan sonra P beklenen yerde gelmez.',
    field: FieldNote(
      'Kısa duraklama zararsız olabilir. Bayılma ya da uzun duraklama varsa bradikardi gibi yönet.',
      ['Hastayı değerlendir: baş dönmesi, bayılma, bilinç.', 'Belirtisiz ve duraklama kısaysa izle (uyku, sporcu, vagal etki).', 'Belirtili ya da kararsızsa bradikardi algoritması: atropin, transkutanöz pacing hazırlığı.', 'İlaçları ve hastalıklı sinüs sendromunu düşün: beta bloker, kalsiyum kanal blokeri, digoksin.'],
      ['Duraklamada nabız yok diye otomatik kalp durması gibi davranma, hastaya ve nabza bak.', 'Duraklama sırasında bilinç kaybı oluyorsa hafife alma, pacemaker gerekebilir.'],
    ),
    variants: [
      RhythmVariant('Duraklama sonrası sinüs', 'Duraklamadan sonra P’li normal bir sinüs atımı gelir.'),
      RhythmVariant('Kaçış atımlı duraklama', 'Duraklamayı P’siz bir kavşak kaçış atımı keser, sinüs sonra devam eder.'),
    ],
    name: 'Sinüs Duraklaması (Sinüs Arresti)',
    group: 'Sinüs',
    rate: 'Altta yatan ritme bağlı (duraklamada yok)',
    regular: 'Düzensiz (ani uzun duraklama)',
    pWave: 'Atımlarda var, duraklamada hiç yok',
    pr: 'Normal',
    qrs: 'Dar',
    window: 8,
    summary: 'Sinüs düğümü bir süre uyarı üretmez: normal sinüs atımları arasında P ve QRS’siz düz bir duraklama olur. Duraklama normal P-P aralığının tam katı değildir.',
    clue: 'Normal sinüs ritmi, ortada ani ve uzun bir düz çizgi: duraklamada ne P ne QRS var, sonra ritim yeniden başlıyor.',
    tips: [
      'Duraklama sırasında P dalgası da yok, QRS de.',
      'Duraklama P-P aralığının tam katı değil. Tam kat olsaydı buna sinüs bloğu denirdi.',
      'Duraklamayı bazen P’siz bir kaçış atımı keser.',
      'Üç saniyeyi geçen duraklamalar belirti verir: baş dönmesi, bayılma.',
    ],
    clinic: 'Belirtisiz ve kısa duraklamada izle. Belirtili duraklamada bradikardi algoritması: atropin, yanıt yoksa transkutanöz pacing. İlaçları ve hastalıklı sinüs sendromunu düşün.',
    danger: Danger.watch,
    similar: ['sinArr', 'sinBrady', 'mobitz2'],
    tf: [
      ('Sinüs durmasında duraklama sırasında P dalgası görülmez.', true),
      ('Sinüs durmasında duraklama her zaman P-P aralığının tam katıdır.', false),
    ],
    scenario: Scenario(
      'Hasta 4 saniyelik duraklamalar sırasında bayılıyor. Tansiyon 80/50, nabız 36, monitörde sinüs durması görüyorsun. Yaklaşımın ne olur?',
      ['Bradikardi algoritması: atropin, pacing hazırlığı', 'Sadece takip et, zararsızdır', 'Senkronize kardiyoversiyon', 'Adenozin 6 mg'],
      'Belirtili ve kararsız duraklamada bradikardi algoritması uygulanır: atropin, yanıt yoksa transkutanöz pacing. Kardiyoversiyon ve adenozin bu ritmin tedavisi değildir.',
    ),
  ),

  // ───────────── ATRİYAL ─────────────
  const Rhythm(
    id: 'pac',
    trap: 'En sık karıştığı: prematüre ventriküler kontraksiyon. Prematüre atriyal kontraksiyonun QRS’i dar, prematüre ventriküler kontraksiyonun geniş ve garip.',
    field: FieldNote(
      'Tek tük prematüre atriyal kontraksiyon zararsızdır; iş tetikleyiciyi bulmaktır.',
      ['Belirti sor: çarpıntı, baş dönmesi.', 'Tetikleyicileri tara: kafein, sigara, stres, uykusuzluk, hipoksi, elektrolit bozukluğu.', 'Sık prematüre atriyal kontraksiyon varsa 12 derivasyonlu EKG çektir: atriyal fibrilasyon ya da supraventriküler taşikardi habercisi olabilir.', 'Kararsızlık yoksa tedavi gerekmez.'],
      ['Erken gelen atımın QRS’ine bakmadan prematüre atriyal kontraksiyon deme: geniş ve garipse prematüre ventriküler kontraksiyondur.'],
    ),
    name: 'Prematüre Atriyal Kontraksiyon',
    group: 'Atriyal',
    rate: 'Altta yatan ritme bağlı',
    regular: 'Düzensiz (erken atım)',
    pWave: 'Erken gelir, şekli farklı (ters ya da değişik)',
    pr: 'Genelde normal',
    qrs: 'Dar',
    window: 6,
    summary: 'Atriyumdan erken gelen fazladan bir atım. Dar QRS, öncesinde farklı şekilli bir P.',
    clue: 'Düzenli bir ritmin içinde erken gelen dar QRS, öncesinde farklı şekilli bir P.',
    tips: [
      'Atım erken gelir, ardından genellikle tam telafi edici olmayan (prematüre ventriküler kontraksiyondakından kısa) bir duraklama olur.',
      'QRS dardır, çünkü uyarı ventriküle normal yoldan iner.',
      'P dalgası diğerlerinden farklı görünür.',
      'Kafein, stres ve uykusuzlukla artabilir.',
    ],
    clinic: 'Genelde zararsızdır. Sık prematüre atriyal kontraksiyonlar atriyal fibrilasyon ya da supraventriküler taşikardi habercisi olabilir; tetikleyicilere ve belirtilere bak.',
    danger: Danger.safe,
    similar: ['pvc', 'sinArr', 'af', 'pjc', 'wap'],
    tf: [
      ('Prematüre atriyal kontraksiyonda erken gelen atımın QRS’si genellikle dardır.', true),
      ('Prematüre atriyal kontraksiyonda erken atımın QRS’si geniş ve garip şekillidir.', false),
    ],
  ),
  const Rhythm(
    id: 'wap',
    trap: 'En sık karıştığı: multifokal atriyal taşikardi. Gezici atriyal pacemakerda hız 100’ün altındadır, multifokal atriyal taşikardide üstünde.',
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
    summary: 'Uyarının doğduğu yer sinüs düğümü ile atriyumdaki diğer odaklar arasında gezer: P dalgalarının şekli yavaş yavaş değişir, hız normaldir.',
    clue: 'Hız 100’ün altında, ritim hafif düzensiz, P dalgalarının şekli atımdan atıma değişiyor, QRS dar.',
    tips: [
      'En az 3 farklı P şekli ara. Şekil bir anda değil, yavaş yavaş değişir.',
      'Hız 100’ün altı. 100’ü geçerse multifokal atriyal taşikardi olur.',
      'PR aralığı P’nin şekline göre hafifçe değişir.',
      'Sporcuda, yaşlıda ve kronik obstrüktif akciğer hastalığında görülebilir, çoğu zaman zararsızdır.',
    ],
    clinic: 'Genellikle tedavi gerekmez. Zemindeki nedeni (kronik obstrüktif akciğer hastalığı, hipoksi, ilaç) düşün.',
    danger: Danger.safe,
    similar: ['mat', 'sinArr', 'pac'],
    tf: [
      ('Gezici atriyal pacemakerda hız 100/dk’nın altındadır.', true),
      ('Gezici atriyal pacemakerda P dalgaları hep aynı şekildedir.', false),
    ],
  ),
  const Rhythm(
    id: 'mat',
    trap: 'En sık karıştığı: atriyal fibrilasyon. Multifokal atriyal taşikardide P dalgaları var (en az 3 şekil), atriyal fibrilasyonda hiç yok.',
    field: FieldNote(
      'Tedavi akciğerde ve oksijende: kardiyoversiyon işe yaramaz.',
      ['Solunumu değerlendir: kronik obstrüktif akciğer hastalığı alevlenmesi, hipoksi.', 'Oksijen ver. kronik obstrüktif akciğer hastalığı olan kişide aşırı oksijenden kaçın, hedef satürasyon yaklaşık %88-92.', 'Elektrolit bozukluğunu (magnezyum, potasyum) hastanede düzelttir.', 'Hızı düşürmek için ilaç kararı hekimindir; sahada nedeni düzeltmeye odaklan.'],
      ['Kardiyoversiyon uygulama: ritim tek bir döngüden değil, birden çok odaktan geliyor.', 'atriyal fibrilasyon ile karıştırma: P dalgaları var.'],
    ),
    name: 'Multifokal Atriyal Taşikardi',
    group: 'Atriyal',
    rate: '100-180/dk',
    regular: 'Düzensiz düzensiz',
    pWave: 'En az 3 farklı şekilde P',
    pr: 'Değişken',
    qrs: 'Dar',
    summary: 'Atriyumda birden fazla odak sırayla ateşliyor: P’lerin şekli değişiyor, ritim düzensiz. kronik obstrüktif akciğer hastalığı olan kişilerde klasiktir.',
    clue: 'Düzensiz düzensiz, hız 100 üstü, en az üç farklı P şekli.',
    tips: [
      'En az 3 farklı P morfolojisi ara.',
      'PR aralığı atımdan atıma değişir.',
      'kronik obstrüktif akciğer hastalığı ve hipoksik hastalarda sık görülür.',
      'Atriyal fibrilasyondan farkı: P dalgaları var, sadece her biri farklı.',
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
    trap: 'En sık karıştığı: sinüs taşikardisi ve supraventriküler taşikardi. Atriyal taşikardi ısınarak başlar, P’si sinüs P’sinden farklıdır.',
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
    summary: 'Atriyumdaki tek bir odak hızlı ve düzenli ateşler. P dalgası vardır ama sinüsünkinden farklıdır. Ritim genellikle ısınarak başlar.',
    clue: 'Hızlı ve düzenli dar QRS, her QRS’in önünde farklı şekilli bir P, ilk atımlar biraz daha yavaş.',
    tips: [
      'P dalgası var ama sinüs P’sinden farklı: ters ya da sivri.',
      'Genellikle ısınarak başlar: ilk atımlar yavaş, sonra hız oturur. Supraventriküler taşikardi aniden başlar.',
      'Hız 150-200 civarı, ritim düzenli, QRS dar.',
      'Dijital toksisitesi, kronik obstrüktif akciğer hastalığı ve elektrolit bozuklukları ile ilişkilidir.',
    ],
    clinic: 'Kararsızsa senkronize kardiyoversiyon. Kararlıysa supraventriküler taşikardi yaklaşımı: vagal manevra, adenozin. Adenozin atriyal taşikardiyi sonlandırmayabilir, yalnızca yavaşlatıp P’leri ortaya çıkarabilir. Nedeni araştır.',
    danger: Danger.watch,
    similar: ['svt', 'sinTachy', 'flutter'],
    tf: [
      ('Atriyal taşikardide P dalgası sinüs P’sinden farklı görünür.', true),
      ('Atriyal taşikardi mutlaka aniden başlar ve aniden biter.', false),
    ],
  ),
  const Rhythm(
    id: 'af',
    trap: 'En sık karıştığı: flutter ve multifokal atriyal taşikardi. Atriyal fibrilasyonda düzensiz düzensiz ritim ve P yok. Flutter’da testere dişi ve genelde düzenli ritim. Multifokal atriyal taşikardide farklı şekilli P’ler var.',
    field: FieldNote(
      'Kararsızsa senkronize kardiyoversiyon (SYNC açık). Kararlıysa şok yok, acele etme.',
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
      RhythmVariant('Orta ventrikül yanıtı', 'Düzensiz düzensiz, hız 60-100 civarı.'),
      RhythmVariant('Hızlı ventrikül yanıtı', 'Hız 140’ın üstüne çıkar. Hız arttıkça düzensizlik gözden kaçabilir, R-R aralıklarını tek tek kıyasla.'),
      RhythmVariant('Yavaş ventrikül yanıtı', 'Hız 60’ın altı: digoksin, beta bloker ya da iletim hastalığı düşün.'),
    ],
    name: 'Atriyal Fibrilasyon',
    group: 'Atriyal',
    rate: 'Çok değişken (kontrolsüzse 100-180+)',
    regular: 'Düzensiz düzensiz',
    pWave: 'Yok, yerine titreyen taban çizgisi',
    pr: 'Ölçülemez',
    qrs: 'Dar',
    summary: 'Atriyumlar düzenli kasılmak yerine titrer. R-R aralıkları tamamen rastgele.',
    clue: 'Ritim düzensiz düzensiz, P dalgası yok, taban çizgisi titrek, QRS dar.',
    tips: [
      'En güçlü ipucu düzensiz düzensiz ritim.',
      'P yok, yerine ince fibrilasyon dalgaları var.',
      'Atriyumda pıhtı oluşabilir, inme riski artar.',
      'Hız kontrolsüzse buna hızlı ventrikül yanıtlı atriyal fibrilasyon denir.',
    ],
    clinic: 'Kararsızsa senkronize kardiyoversiyon, kararlıysa hız kontrolü. Pıhtı riski nedeniyle antikoagülasyon düşünülür.',
    danger: Danger.watch,
    similar: ['flutter', 'mat', 'sinArr'],
    tf: [
      ('Atriyal fibrilasyonda R-R aralıkları düzensiz düzensizdir.', true),
      ('Atriyal fibrilasyonda her QRS’den önce net bir P dalgası bulunur.', false),
    ],
    scenario: Scenario(
      'Nabız 150 ve düzensiz, tansiyon 75/40, göğüs ağrısı ve bilinç bulanıklığı var. Monitörde atriyal fibrilasyon görüyorsun. Yaklaşımın?',
      ['Senkronize kardiyoversiyon', 'Sadece oral ilaç ve takip', 'Asenkron defibrilasyon', 'Adrenalin 1 mg'],
      'Bu vakada atriyal fibrilasyon hemodinamik instabiliteye neden oluyor. Doğru yanıt senkronize kardiyoversiyondur.',
    ),
  ),
  const Rhythm(
    id: 'flutter',
    trap: 'En sık karıştığı: supraventriküler taşikardi. İki flutter dalgasına bir QRS düşünce (2:1) hız ~150 ve çok düzenli olur. Taban çizgisinde testere dişi ara.',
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
      RhythmVariant('4:1 iletim', 'Her dört flutter dalgasında bir QRS: ventrikül ~75/dk ve düzenli.'),
      RhythmVariant('2:1 iletim', 'Her iki flutter dalgasında bir QRS: ventrikül ~150/dk ve çok düzenli. Supraventriküler taşikardi ile en çok karışan görünüm.'),
      RhythmVariant('Değişken iletim', 'İletim oranı değişir (2:1, 3:1, 4:1): R-R düzensiz görünür ama testere dişi sabit hızda gider.'),
    ],
    name: 'Atriyal Flutter',
    group: 'Atriyal',
    rate: 'Atriyum ~300/dk, ventrikül genelde 75-150',
    regular: 'Genelde düzenli (sabit ileti oranı)',
    pWave: 'Testere dişi flutter dalgaları',
    pr: 'Ölçülemez',
    qrs: 'Dar',
    summary: 'Atriyumda dönen bir devre var: taban çizgisi testere dişi gibi.',
    clue: 'Taban çizgisinde testere dişi görünümü, QRS dar, ritim genelde düzenli.',
    tips: [
      'Testere dişi (F dalgaları) tek ve net ipucu.',
      'Atriyum yaklaşık 300/dk atar.',
      'Ventrikül genelde 2:1 ya da 4:1 iletimle yanıt verir.',
      '2:1 iletimde ventrikül hızı ~150 olur ve supraventriküler taşikardi ile karışır.',
    ],
    clinic: 'Hemodinamik olarak kararsızsa senkronize kardiyoversiyon uygulanır. Kararlıysa hız kontrolü ve antikoagülasyon değerlendirilir.',
    danger: Danger.watch,
    similar: ['af', 'svt', 'sinTachy', 'at'],
    tf: [
      ('Atriyal flutterde taban çizgisi testere dişi görünümündedir.', true),
      ('Atriyal flutterde atriyum hızı yaklaşık 60/dk’dır.', false),
    ],
  ),

  // ───────────── NODAL ─────────────
  const Rhythm(
    id: 'svt',
    trap: 'En sık karıştığı: sinüs taşikardisi ve ventriküler taşikardi. Supraventriküler taşikardi aniden başlar, çok düzenlidir ve QRS dardır. Ventriküler taşikardide QRS geniştir.',
    field: FieldNote(
      'Kararlıysa vagal manevra, olmazsa adenozin. Kararsızsa senkronize kardiyoversiyon (SYNC açık).',
      [
        'Kararlılığı değerlendir.',
        'KARARLI: modifiye Valsalva. Yarı oturur pozisyonda 15 sn üfle, hemen sırtüstü yatır ve bacakları kaldır.',
        'Olmazsa adenozin 6 mg hızlı IV bolus, hemen ardından serum itmesi. Gerekirse 12 mg.',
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
    summary: 'Ani başlayıp ani biten, çok hızlı ve çok düzenli, dar kompleksli taşikardi.',
    clue: 'Hız 150-250, tamamen düzenli, P görünmüyor, QRS dar.',
    tips: [
      'Ani başlar, ani biter.',
      'Ritim metronom gibi düzenli.',
      'Hız genelde 150’nin üstünde.',
      'Sinüs taşikardisinden farkı: ani başlangıç ve çok yüksek hız.',
    ],
    clinic: 'Kararlıysa vagal manevra (ör. modifiye Valsalva), olmazsa adenozin hızlı IV bolus ve ardından serum itmesi. Kararsızsa senkronize kardiyoversiyon.',
    danger: Danger.watch,
    similar: ['sinTachy', 'flutter', 'vt', 'at'],
    tf: [
      ('Supraventriküler taşikardi ani başlar ve ani sonlanır.', true),
      ('Supraventriküler taşikardide ritim belirgin şekilde düzensizdir.', false),
    ],
    scenario: Scenario(
      'Genç hasta, ani başlayan çarpıntı. Nabız 190 ve düzenli, tansiyon 110/70, bilinç açık. Monitörde dar QRS’li taşikardi. İlk adımın?',
      ['Vagal manevra', 'Asenkron defibrilasyon', 'Atropin 1 mg', 'Kalp masajı'],
      'Kararlı supraventriküler taşikardide ilk adım vagal manevradır, olmazsa adenozin (hızlı IV bolus). Kararsızsa senkronize kardiyoversiyon.',
    ),
  ),
  const Rhythm(
    id: 'junctional',
    trap: 'En sık karıştığı: sinüs bradikardisi. Kavşak ritminde P yok, ters ya da QRS’in arkasında.',
    field: FieldNote(
      'Yavaş, dar ve P’siz ritim: önce belirti var mı ona bak.',
      ['Belirtisiz ve nabız yeterliyse izle.', 'Nedeni ara: dijital toksisitesi, miyokart enfarktüsü (özellikle inferior), beta bloker, kalsiyum kanal blokeri, hipoksi.', 'Belirtiliyse bradikardi algoritması: atropin, pacing hazırlığı.', 'İlaç öyküsünü mutlaka sor.'],
      ['Kaçış ritmini bastırmaya çalışma: sinüs düğümü susmuş ve bu ritim kalbi ayakta tutuyor.'],
    ),
    variants: [
      RhythmVariant('P QRS’in arkasında', 'Ters P, QRS’i hemen izler (retrograd iletim).'),
      RhythmVariant('P QRS’in önünde', 'Ters P, QRS’in hemen önünde ve PR 0,12 sn’den kısa.'),
      RhythmVariant('P görünmez', 'P, QRS’in içine gömülmüştür.'),
    ],
    name: 'Kavşak (Nodal) Ritmi',
    group: 'Nodal',
    rate: '40-60/dk',
    regular: 'Düzenli',
    pWave: 'Yok, ters ya da QRS’in hemen arkasında',
    pr: 'Yok ya da 0,12 sn’den kısa',
    qrs: 'Dar',
    window: 6,
    summary: 'AV düğümü ya da çevresi pacemaker görevini devralır: P yok ya da ters.',
    clue: 'Yavaş ve düzenli, QRS dar, P yok ya da ters.',
    tips: [
      'Sinüs düğümü susunca AV düğümü devreye girer (kaçış ritmi).',
      'P dalgası ya yok, ya ters, ya da QRS’in hemen arkasında.',
      'Hız 40-60/dk. 60-100 ise akselere kavşak ritmi, 100 üstüyse kavşak taşikardisi.',
      'QRS dar çünkü ventrikül normal yoldan aktive olur.',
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
    trap: 'En sık karıştığı: prematüre atriyal kontraksiyon. Prematüre kavşak kontraksiyonunda P yok, ters ya da QRS’in arkasındadır.',
    field: FieldNote(
      'Zararsız erken atım: asıl iş tetikleyiciyi bulmak.',
      ['Belirti sor.', 'Tetikleyicileri tara: dijital toksisitesi, kafein, iskemi, elektrolit.', 'Sık prematüre kavşak kontraksiyonları kavşak ritmine dönebilir, izle.', 'Tedavi gerekmez.'],
      ['Geniş QRS’li erken atımla karıştırma: prematüre kavşak kontraksiyonunun QRS’i dardır.'],
    ),
    variants: [
      RhythmVariant('P QRS’in arkasında', 'Ters P, erken QRS’i hemen izler.'),
      RhythmVariant('P QRS’in önünde', 'Ters P, QRS’in hemen önünde ve PR çok kısa.'),
      RhythmVariant('P görünmez', 'P, QRS’in içine gömülmüştür.'),
    ],
    name: 'Prematüre Kavşak Kontraksiyonu',
    group: 'Nodal',
    rate: 'Altta yatan ritme bağlı',
    regular: 'Düzensiz (erken atım)',
    pWave: 'Yok, ters ya da QRS’in hemen arkasında',
    pr: 'Yok ya da 0,12 sn’den kısa',
    qrs: 'Dar',
    window: 6,
    summary: 'AV düğümünün çevresinden erken gelen fazladan atım: QRS dar, P yok, ters ya da QRS’in arkasında.',
    clue: 'Düzenli ritimde erken gelen dar QRS. P yok, ters ya da QRS’in hemen arkasında.',
    tips: [
      'Atım erken gelir, QRS dar kalır.',
      'Geriye doğru iletilen P dalgası QRS’in hemen önünde ya da arkasında görülebilir veya QRS’in içinde gizlenebilir.',
      'P dalgası QRS’in hemen önündeyse PR aralığı 0,12 sn’den kısadır.',
      'Prematüre atriyal kontraksiyondan farkı P’nin yokluğu ya da ters olması.',
    ],
    clinic: 'Genellikle zararsızdır. Sık görülürse dijital toksisitesi, iskemi ve elektrolit bozukluklarını düşün.',
    danger: Danger.safe,
    similar: ['pac', 'pvc', 'junctional'],
    tf: [
      ('Prematüre kavşak kontraksiyonunda erken gelen atımın QRS’i dardır.', true),
      ('Prematüre kavşak kontraksiyonunda erken atımın önünde her zaman normal şekilli bir P bulunur.', false),
    ],
  ),
  const Rhythm(
    id: 'accJunc',
    trap: 'En sık karıştığı: normal sinüs ritmi. Akselere kavşak ritminde P yok ya da ters, hız 60-100 civarı.',
    field: FieldNote(
      'Dijital toksisitesini ve inferior miyokart enfarktüsünü düşün: ritmi değil nedeni tedavi et.',
      ['Belirti ve ilaç öyküsü sor, özellikle dijital.', 'Nedeni ara: inferior miyokart enfarktüsü, miyokardit, kalp cerrahisi sonrası, elektrolit.', 'Belirtisizse izle.', 'Hız 100’ü geçip hasta kararsızlaşırsa hekimle yönet.'],
      ['Bu ritmi bastırmak için antiaritmik verme: nedeni düzeltmek yeterlidir.'],
    ),
    variants: [
      RhythmVariant('Ters P QRS’in önünde', 'Ters P, QRS’in hemen önünde ve PR kısa.'),
      RhythmVariant('P görünmez', 'P, QRS’in içine gömülmüştür.'),
      RhythmVariant('Kavşak taşikardisi', 'Hız 100’ün üstü (~115/dk): ritim yine düzenli ve dar.'),
    ],
    name: 'Akselere Kavşak Ritmi',
    group: 'Nodal',
    rate: '60-100/dk (100’ün üstü: kavşak taşikardisi)',
    regular: 'Düzenli',
    pWave: 'Yok ya da ters (QRS’in önünde ya da arkasında)',
    pr: 'Yok ya da 0,12 sn’den kısa',
    qrs: 'Dar',
    window: 5,
    summary: 'AV düğümü çevresi sinüsten daha hızlı ateşler: ritim düzenli ve dar, P yok ya da ters. Kavşak ritminden farkı hızıdır.',
    clue: 'Düzenli, dar QRS, hız 60-100, P yok ya da ters.',
    tips: [
      'Kavşak ritmi 40-60, akselere 60-100, kavşak taşikardisi 100’ün üstü.',
      'P yok ya da ters (QRS’in önünde ya da arkasında).',
      'Nedenler: dijital toksisitesi, inferior miyokart enfarktüsü, kalp cerrahisi sonrası, miyokardit.',
      'Normal sinüs ritmine çok benzer: P’nin yokluğuna ya da ters olmasına bak.',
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
    trap: 'En sık karıştığı: prematüre atriyal kontraksiyon. Prematüre ventriküler kontraksiyon geniş ve garip, öncesinde P yok, T dalgası ters yönde.',
    field: FieldNote(
      'Tek tük prematüre ventriküler kontraksiyon genelde zararsızdır; seri prematüre ventriküler kontraksiyon ve miyokart enfarktüsünde uyarıdır.',
      ['Belirti ve bağlama bak: göğüs ağrısı, miyokart enfarktüsü, elektrolit, ilaç.', 'Arka arkaya 3 ya da daha fazla prematüre ventriküler kontraksiyon ventriküler taşikardi sayılır: o başlığa geç.', 'Akut miyokart enfarktüsünde erken ventriküler atımlar sık veya çok odaklıysa ya da R dalgası önceki T dalgasının üzerine düşüyorsa defibrilatörü hazır tut.', 'Oksijen, monitör, IV yol. İlaç kararı hekimindir.'],
      ['Tek tük prematüre ventriküler kontraksiyonu sırf görüldü diye antiaritmikle bastırma.', 'Geniş erken atımı prematüre atriyal kontraksiyon sanma: önce QRS’in genişliğine bak.'],
    ),
    variants: [
      RhythmVariant('Tek odaklı prematüre ventriküler kontraksiyon', 'Hepsi birbirine benzeyen geniş ve garip QRS’ler.'),
      RhythmVariant('Çok odaklı prematüre ventriküler kontraksiyon', 'Farklı şekillerde prematüre ventriküler kontraksiyonlar: farklı odaklardan geliyor. İskemi ve elektrolit bozukluğunda daha endişe vericidir.'),
      RhythmVariant('T dalgası üzerine düşen R', 'Erken gelen QRS kompleksi önceki atımın T dalgası üzerine düşer. Bu durum daha ciddi bir ventriküler aritmiyi tetikleyebilir.'),
    ],
    name: 'Prematüre Ventriküler Kontraksiyon',
    group: 'Ventriküler',
    rate: 'Altta yatan ritme bağlı',
    regular: 'Düzensiz (erken atım)',
    pWave: 'Erken atımda yok',
    pr: 'Yok',
    qrs: 'Geniş ve garip şekilli',
    window: 6,
    summary: 'Ventrikülden erken gelen fazladan atım: geniş, bozuk görünümlü QRS, ters yönde T dalgası.',
    clue: 'Erken gelen, geniş ve garip şekilli QRS. Öncesinde P yok, T ters yönde, ardından uzun bir duraklama.',
    tips: [
      'Geniş ve garip şekilli QRS.',
      'Öncesinde P dalgası yok.',
      'T dalgası QRS’e ters yönde.',
      'Ardından genellikle tam telafi edici duraklama gelir.',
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
    trap: 'Nabız sayarken tuzak: monitör hızı normal görünür ama prematüre ventriküler kontraksiyonlar nabız olarak hissedilmez, elle sayılan nabız düşük çıkar.',
    field: FieldNote(
      'Elle sayılan nabız monitörden düşük çıkabilir: ikisini karşılaştır.',
      ['Nabzı elle say ve monitördeki hızla kıyasla.', 'Nedenleri tara: dijital toksisitesi, hipokalemi, hipomagnezemi, iskemi, kafein.', 'Belirti varsa hekimle konuş. Sık prematüre ventriküler kontraksiyon salvoları ventriküler taşikardiye dönebilir.', 'Defibrilatörü yakın tut.'],
      ['Düşük nabzı bradikardi sanıp bradikardi tedavisi başlatma: kayıp atımlar prematüre ventriküler kontraksiyonlardır.'],
    ),
    name: 'Ventriküler Bigemini',
    group: 'Ventriküler',
    rate: 'Değişken',
    regular: 'Düzenli düzensiz (normal, prematüre ventriküler kontraksiyon, normal, prematüre ventriküler kontraksiyon)',
    pWave: 'Normal atımlarda var',
    pr: 'Normal atımlarda normal',
    qrs: 'Dar ve geniş dönüşümlü',
    window: 6,
    summary: 'Her normal atımı bir prematüre ventriküler kontraksiyon izler: dar, geniş, dar, geniş.',
    clue: 'Bir dar bir geniş QRS dönüşümlü gidiyor, her normal atımı bir prematüre ventriküler kontraksiyon izliyor.',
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
    trap: 'En sık karıştığı: bigemini. Trigeminide prematüre ventriküler kontraksiyon her ikinci değil, her üçüncü atımdır.',
    field: FieldNote(
      'Her üç atımda bir prematüre ventriküler kontraksiyon: nabız monitörden düşük çıkabilir.',
      ['Nabzı elle say ve monitörle kıyasla.', 'Nedenleri tara: dijital toksisitesi, elektrolit bozukluğu, iskemi.', 'Belirti varsa hekimle değerlendir.', 'Defibrilatörü yakın tut.'],
      ['Düşük nabzı bradikardi sanma: kayıp atımlar prematüre ventriküler kontraksiyonlardır.'],
    ),
    name: 'Ventriküler Trigemini',
    group: 'Ventriküler',
    rate: 'Değişken',
    regular: 'Düzenli düzensiz (normal, normal, prematüre ventriküler kontraksiyon)',
    pWave: 'Normal atımlarda var',
    pr: 'Normal atımlarda normal',
    qrs: 'Dar, dar, geniş',
    window: 7,
    summary: 'Her iki normal atımdan sonra bir prematüre ventriküler kontraksiyon gelir: dar, dar, geniş, dar, dar, geniş.',
    clue: 'İki dar QRS, ardından bir geniş ve garip QRS. Bu üçlü tekrar ediyor.',
    tips: [
      'Her üçüncü atım prematüre ventriküler kontraksiyon.',
      'Her ikinci atım prematüre ventriküler kontraksiyon olsaydı bigemini olurdu.',
      'Prematüre ventriküler kontraksiyonlar nabız olarak hissedilmeyebilir: elle sayılan nabız monitörden düşük çıkabilir.',
      'Nedenler bigeminidekilerle aynı: dijital, elektrolit, iskemi.',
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
    trap: 'En sık karıştığı: sürekli ventriküler taşikardi ve ventriküler fibrilasyon. Süreksiz ventriküler taşikardi 30 saniyeden kısadır, kendiliğinden biter ve hasta kararlıdır.',
    field: FieldNote(
      'Kısa ve kendiliğinden biten ventriküler taşikardi salvosu: hastaya ve nedene bak, uzarsa ventriküler taşikardi gibi yönet.',
      ['Belirtileri ve vital bulguları değerlendir.', 'Belirtisiz ve kısa salvoda izle, defibrilatörü hazır tut.', 'Nedeni ara: iskemi, miyokart enfarktüsü, elektrolit (potasyum, magnezyum), ilaç, kalp yetmezliği.', '30 saniyeden uzarsa ya da hasta kararsızlaşırsa sürekli ventriküler taşikardi gibi yönet.'],
      ['Kısa salvoyu görüp şok verme: nabız var ve hasta kararlıysa şok gerekmez.'],
    ),
    variants: [
      RhythmVariant('6 atımlık salvo', 'Üç sinüs atımından sonra erken gelen 6 atımlık ventriküler taşikardi salvosu.'),
      RhythmVariant('Couplet ve triplet', 'İki ardışık prematüre ventriküler kontraksiyon couplet, üç ardışık triplet. Üçlü süreksiz ventriküler taşikardi ölçütünü karşılar.'),
      RhythmVariant('Uzun salvo', '10 atımlık salvo. Uzadıkça sürekli ventriküler taşikardiye yaklaşır.'),
    ],
    name: 'Süreksiz Ventriküler Taşikardi',
    group: 'Ventriküler',
    rate: 'Salvo içinde 100-250/dk',
    regular: 'Salvo düzenli, ritmin geneli düzensiz',
    pWave: 'Salvoda görünmez',
    pr: 'Salvoda yok',
    qrs: 'Salvoda geniş',
    window: 8,
    summary: 'Normal ritmin ortasında en az 3 ardışık geniş QRS’lik, 30 saniyeden kısa ve kendiliğinden biten bir ventriküler taşikardi salvosu. İki ardışık prematüre ventriküler kontraksiyon couplet, üç ardışık triplet denir.',
    clue: 'Normal atımların arasında ani başlayan ve kendiliğinden biten, hızlı ve geniş QRS’li kısa bir seri.',
    tips: [
      'En az 3 ardışık geniş QRS ve hız 100’ün üstü, süre 30 saniyeden kısa.',
      'İki ardışık prematüre ventriküler kontraksiyon couplet, üç ardışık triplet.',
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
    trap: 'En sık karıştığı: kavşak ritmi ve tam AV blok. İdyoventriküler ritimde P yok ve QRS geniş. Tam blokta P var ama QRS’ten bağımsız.',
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
    summary: 'Ventrikül tek başına kalıp pacemaker olur: yavaş, geniş, P yok. Son sigorta gibi.',
    clue: 'Çok yavaş (20-40/dk), düzenli, P yok, QRS geniş.',
    tips: [
      'Son kurtarma (kaçış) ritmi.',
      'Hız 20-40/dk, geniş QRS, P yok.',
      'Hız 40-100 olursa akselere idyoventriküler ritim denir.',
      'Kaçış ritmidir: antiaritmik ilaçla (lidokain, amiodaron) baskılanmaz, kalbin son pacemaker’ı susabilir.',
    ],
    clinic: 'Önce nabız: nabız yoksa nabızsız elektriksel aktivite gibi yönet (CPR + adrenalin, şok yok). Nabız var ve belirtiliyse bradikardi algoritması (atropin, transkutanöz pacing). Antiaritmik verme.',
    danger: Danger.critical,
    similar: ['junctional', 'av3', 'paced', 'aivr', 'agonal'],
    tf: [
      ('İdyoventriküler ritimde P dalgası yoktur ve QRS geniştir.', true),
      ('İdyoventriküler ritmin hızı genellikle 60-100/dk’dır.', false),
    ],
  ),
  const Rhythm(
    id: 'aivr',
    trap: 'En sık karıştığı: ventriküler taşikardi. Akselere idyoventriküler ritim yavaştır (40-100), düzenlidir ve genellikle hasta kararlıdır. Ventriküler taşikardiden daha yavaş.',
    field: FieldNote(
      'Çoğunlukla zararsız bir “reperfüzyon ritmi”: antiaritmikle bastırma.',
      ['Nabız ve belirtileri kontrol et.', 'miyokart enfarktüsü sonrası damar açıldıysa (trombolitik ya da perkütan koroner girişim) beklenen bir bulgudur.', 'Belirtisiz ve kararlıysa tedavi gerekmez, izle.', 'Hemodinami bozulursa hekimle yönet.', 'Ventriküler taşikardiye dönüşürse ventriküler taşikardi algoritmasına geç.'],
      ['Hasta kararlıysa bu reperfüzyon ritminde yalnızca QRS geniş diye şok verme.', 'ventriküler taşikardi sanıp şok verme: hız düşük ve hasta kararlıysa gerekmez.'],
    ),
    name: 'Akselere İdyoventriküler Ritim',
    group: 'Ventriküler',
    rate: '40-100/dk',
    regular: 'Düzenli',
    pWave: 'Yok (görülürse QRS ile ilişkisiz)',
    pr: 'Yok',
    qrs: 'Geniş',
    window: 6,
    summary: 'Ventrikül, kaçış hızından daha hızlı (40-100/dk) ateşler: düzenli, geniş QRS ve P yok. “Reperfüzyon ritmi” olarak da bilinir.',
    clue: 'Düzenli, geniş QRS, hız 40-100, P yok. Çoğunlukla miyokart enfarktüsü sonrası damar açıldıktan sonra görülür.',
    tips: [
      'Hız 40-100: idyoventriküler ritimden hızlı, ventriküler taşikardiden yavaş.',
      'Geniş QRS, P yok, ritim düzenli.',
      'Trombolitik ya da perkütan koroner girişim sonrası damar açılınca sık görülür (reperfüzyon ritmi).',
      'Çoğunlukla kısa sürer ve zararsızdır.',
    ],
    clinic: 'Belirtisiz ve kararlıysa izle, antiaritmikle bastırma. Hemodinami bozulursa hekimle birlikte yönet. Ventriküler taşikardiye dönüşürse ventriküler taşikardi algoritması.',
    danger: Danger.watch,
    similar: ['idio', 'vt', 'paced'],
    tf: [
      ('Akselere idyoventriküler ritim çoğunlukla zararsız bir reperfüzyon ritmidir.', true),
      ('Akselere idyoventriküler ritimin hızı 150-250/dk’dır.', false),
    ],
    scenario: Scenario(
      'miyokart enfarktüsü hastasına perkütan koroner girişim yapıldıktan sonra monitörde 75/dk, geniş ve düzenli bir ritim görülüyor. Hasta rahat, tansiyon 120/80. Yaklaşımın ne olur?',
      ['İzle, antiaritmik verme', 'Hemen amiodaron yükle', 'Asenkron şok ver', 'Senkronize kardiyoversiyon uygula'],
      'Hasta kararlıyken yavaş akselere idyoventriküler ritim çoğunlukla zararsız bir reperfüzyon ritmidir: izlenir, antiaritmikle bastırılmaz.',
    ),
  ),
  const Rhythm(
    id: 'vt',
    trap: 'En sık karıştığı: aberan supraventriküler taşikardi ve torsades. Ventriküler taşikardide geniş QRS’ler birbirine benzer ve düzenlidir. Torsades’te genlik iğ gibi değişir.',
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
        'Geniş kompleksli taşikardiyi supraventriküler taşikardi sanıp adenozin ya da verapamil yapma.',
        'Nabızsız hastada senkron moda takılma: şok çıkmaz ve vakit kaybedersin. Nabız yoksa SYNC kapalı.',
        'Kararlı hastaya şok verme. Her şoktan sonra SYNC’in hâlâ açık olduğunu kontrol et, bazı cihazlarda kendiliğinden kapanır.',
      ],
      shock: 'both',
    ),
    variants: [
      RhythmVariant('Sinüs dalgası görünümü', 'Hızlı ventriküler taşikardi (~170/dk): kompleksler birbirine karışıp sinüs dalgasına benzer.'),
      RhythmVariant('Ayrık geniş kompleksler', 'Daha yavaş ventriküler taşikardi (~150/dk): tek tek seçilebilen geniş QRS’ler. Geniş olması ventriküler taşikardi demektir.'),
      RhythmVariant('Çok hızlı ventriküler taşikardi', '~220/dk: tepeler birbirine çok yakın, ventriküler fibrilasyona dönüş riski yüksek.'),
    ],
    name: 'Ventriküler Taşikardi',
    group: 'Ventriküler',
    rate: '100-250/dk',
    regular: 'Genelde düzenli',
    pWave: 'Genelde görünmez; görülürse QRS ile ilişkisiz (AV disosiyasyon)',
    pr: 'Yok',
    qrs: 'Geniş',
    window: 4,
    summary: 'Ventrikülden kaynaklanan hızlı, geniş ve düzenli ritim: birbirine benzeyen geniş QRS’ler arka arkaya dizilir.',
    clue: 'Çok hızlı, geniş QRS, genelde düzenli, P görünmüyor.',
    tips: [
      'Arka arkaya 3 ya da daha fazla prematüre ventriküler kontraksiyon ve hız 100 üstü = ventriküler taşikardi.',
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
      'Hasta bilinçsiz, solunum yok, nabız alınamıyor. Monitörde hızlı, geniş ve düzenli bir ritim (ventriküler taşikardi) var. İlk yapacağın?',
      ['CPR başlat, defibrilatör hazır olunca şok ver', 'Senkronize kardiyoversiyon', 'Adenozin 6 mg', 'Atropin 1 mg'],
      'Nabızsız ventriküler taşikardi, ventriküler fibrilasyon ile aynı yönetilir: kaliteli CPR ve asenkron defibrilasyon.',
    ),
  ),
  const Rhythm(
    id: 'polyVT',
    trap: 'Atak dışındaki QT aralığına bak. Torsades de pointes, uzamış QT ile ilişkili bir polimorfik ventriküler taşikardi türüdür. QRS’ler bir eksen etrafında dönüyor gibi görünebilir.',
    field: FieldNote(
      'Bu örnekte QT normal. Ritim devam ediyorsa hemen asenkron şok uygula (SYNC kapalı).',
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
    summary: 'Hızlı ve geniş QRS komplekslerinin şekli ve yönü atımdan atıma değişir. Atak dışında QT uzamamışsa sık nedenlerden biri akut iskemidir.',
    clue: 'Hızlı, geniş QRS’ler. Her atımın şekli ve yönü farklı, düzenli bir iğ görünümü yok.',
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
      'Nabızsız bir hastada monitörde şekli sürekli değişen hızlı ve geniş bir ritim var. İlk yapacağın ne olur?',
      ['CPR başlat ve asenkron şok ver', 'Magnezyum sülfat ile bekle', 'Adenozin 6 mg', 'Senkronize kardiyoversiyon uygula'],
      'Nabızsız polimorfik ventriküler taşikardi, ventriküler fibrilasyon gibi yönetilir: kaliteli CPR ve asenkron defibrilasyon. İlaçla zaman kaybedilmez.',
    ),
  ),
  const Rhythm(
    id: 'torsades',
    trap: 'En sık karıştığı: monomorfik ventriküler taşikardi ve polimorfik ventriküler taşikardi. Torsades’te genlik iğ gibi artıp azalır ve QT uzundur.',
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
      RhythmVariant('Klasik iğ', 'Genlik iğ gibi artıp azalır, ortada kutup değiştirir. En tanınan görünümü.'),
      RhythmVariant('Kısa, kendiliğinden biten atak', 'Sinüs ritminde, önceki atımın T dalgası üzerine düşen bir erken ventriküler atım kısa bir torsades atağını tetikler. Ardından sinüs ritmi geri döner.'),
      RhythmVariant('Yavaş, uzun iğler', 'İğler daha uzun ve daha seyrek, genlik değişimi daha belirgin. Hız ve sıkışıklık hastadan hastaya değişir.'),
    ],
    name: 'Torsades de Pointes',
    group: 'Ventriküler',
    rate: '160-250/dk',
    regular: 'Düzensiz',
    pWave: 'Yok',
    pr: 'Yok',
    qrs: 'Geniş, genlik dalgalanır (iğ gibi)',
    window: 6,
    summary: '“Noktaların dönmesi”: QRS’lerin genliği artıp azalarak bir eksen etrafında dönüyormuş gibi görünür.',
    clue: 'Geniş QRS’ler, genlik artıp azalıyor, sanki bir eksen etrafında dönüyor.',
    tips: [
      'İplik makarası (iğ) görünümü.',
      'Uzamış QT ile ilişkili.',
      'Hipomagnezemi, hipokalemi ve bazı ilaçlar tetikler.',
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
      'IV magnezyum sülfat, uzamış QT ile ilişkili torsades ataklarının tekrarını önlemeye yardımcı olabilir. Amiodaron gibi QT’yi daha da uzatan ilaçlardan kaçınılır.',
    ),
  ),

  // ───────────── KALP DURMASI ─────────────
  const Rhythm(
    id: 'vf',
    trap: 'En sık karıştığı: ince ventriküler fibrilasyon ile asistoli. İri ventriküler fibrilasyon ise polimorfik ventriküler taşikardi ile karışabilir. Ventriküler fibrilasyonda hiçbir kompleks seçilmez.',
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
      RhythmVariant('Orta ventriküler fibrilasyon', 'Kaotik, birbirinden farklı tepeler.'),
      RhythmVariant('İri (coarse) ventriküler fibrilasyon', 'Büyük genlikli dalgalar. Defibrilasyona yanıt şansı daha yüksektir.'),
      RhythmVariant('İnce (fine) ventriküler fibrilasyon', 'Çok küçük genlikli dalgalanma, asistoliye benzer. Kablo, derivasyon ve kazancı kontrol et.'),
    ],
    name: 'Ventriküler Fibrilasyon',
    group: 'Kalp durması',
    rate: 'Ölçülemez',
    regular: 'Tamamen düzensiz (kaos)',
    pWave: 'Yok',
    pr: 'Yok',
    qrs: 'Yok, kaotik dalgalanma',
    window: 4,
    summary: 'Ventrikül kasılmak yerine titriyor: kalp kan pompalayamaz, nabız yok.',
    clue: 'Kaotik, düzensiz dalgalanma; P, QRS ve T ayırt edilemiyor.',
    tips: [
      'Organize hiçbir kompleks yok.',
      'Kaba (coarse) ve ince (fine) ventriküler fibrilasyon olabilir.',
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
      'Monitörde kaotik titreşim var, hasta yanıtsız ve nabızsız. Defibrilatör hazır. Yapacağın?',
      ['Hemen şok ver, ardından 2 dk CPR', 'Önce 10 dk bekleyip adrenalin ver', 'Senkronize kardiyoversiyon', 'Sadece oksijen ver'],
      'Defibrilatör hazırsa gecikmeden asenkron şok verilir; şoktan hemen sonra 2 dakikalık CPR sürdürülür.',
    ),
  ),
  const Rhythm(
    id: 'asystole',
    trap: 'En sık karıştığı: ince ventriküler fibrilasyon. Önce kabloyu, derivasyonu ve kazancı kontrol et, ikinci bir derivasyondan bak.',
    field: FieldNote(
      'Şok yok: kaliteli CPR + adrenalin. Önce düz çizgiyi doğrula.',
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
    summary: 'Elektriksel aktivite yok: düz çizgi. Ama önce bağlantıları kontrol et.',
    clue: 'Neredeyse düz bir çizgi, hiçbir kompleks yok.',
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
      'Hasta yanıtsız ve nabızsız, monitörde düz çizgi var. Doğru yaklaşım hangisi?',
      ['CPR’a devam et, kabloları ve derivasyonu doğrula, adrenalin hazırla', 'Hemen 200 J şok ver', 'Senkronize kardiyoversiyon yap', 'Sadece takip et'],
      'Asistolide şok verilmez. Kaliteli CPR sürerken bağlantılar doğrulanır ve adrenalin ile geri döndürülebilir nedenler aranır.',
    ),
  ),
  const Rhythm(
    id: 'pea',
    trap: 'En sık tuzak: normal ritim sanmak. Nabızsız elektriksel aktivitede tanıyı monitör değil nabız koydurur.',
    field: FieldNote(
      'Monitörde ritim var ama nabız yok: şok yok, CPR + adrenalin, nedeni bul.',
      ['Nabzı en fazla 10 sn kontrol et.', 'CPR başlat, adrenalin mümkün olan en kısa sürede.', 'H’ler: hipovolemi, hipoksi, asidoz, hipo/hiperkalemi, hipotermi. T’ler: tansiyon pnömotoraksı, tamponad, toksinler, trombozlar.', 'Sahada en sık düzeltilebilenler: hipoksi (hava yolu, oksijen), hipovolemi (sıvı), tansiyon pnömotoraksı (dekompresyon, protokole göre).', 'Her 2 dk’da ritim kontrolü.'],
      ['Monitördeki düzenli ritme güvenip CPR’a ara verme.', 'Şok verme.'],
      shock: 'none',
    ),
    variants: [
      RhythmVariant('Dar QRS’li nabızsız elektriksel aktivite', 'Düzenli, dar ama küçük kompleksler. Nabız yok.'),
      RhythmVariant('Geniş ve yavaş nabızsız elektriksel aktivite', 'Geniş QRS’li ve yavaş kompleksler. Hiperkalemi, ağır asidoz, toksinler ya da ağır hipoksi ve iskemiyi düşündürür.'),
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
    summary: 'Monitörde organize bir ritim var ama nabız yok. Bu bir ritim şekli değil, bir durumdur.',
    clue: 'Monitörde organize görünen bir ritim ama hastada nabız yok.',
    tips: [
      'Tanıyı monitör değil, nabız kontrolü koydurur.',
      'Şoklanabilir ritim değildir.',
      'Geri döndürülebilir nedenleri ara (H’ler ve T’ler).',
      'Hipovolemi, hipoksi, tansiyon pnömotoraksı ve tamponad öne çıkar.',
    ],
    clinic: 'CPR + mümkün olan en kısa sürede adrenalin, şok yok. H’ler: hipovolemi, hipoksi, asidoz, hipo/hiperkalemi, hipotermi. T’ler: tansiyon pnömotoraksı, tamponad, toksinler, trombozlar.',
    danger: Danger.critical,
    similar: ['nsr', 'idio', 'asystole', 'agonal'],
    tf: [
      ('Nabızsız elektriksel aktivitede monitörde organize ritim görülebilir ama nabız alınamaz.', true),
      ('Nabızsız elektriksel aktivite şoklanabilir bir ritimdir.', false),
    ],
    scenario: Scenario(
      'Monitörde düzenli QRS’ler var ama hasta yanıtsız ve karotis nabzı yok. Bu durum nedir?',
      ['Nabızsız elektriksel aktivite', 'Normal sinüs ritmi, hasta stabil', 'ventriküler fibrilasyon', 'supraventriküler taşikardi'],
      'Organize ritim + nabız yok = nabızsız elektriksel aktivite. Monitörle birlikte her zaman hastaya ve nabza bak.',
    ),
  ),
  const Rhythm(
    id: 'agonal',
    trap: 'En sık karıştığı: yavaş ventriküler taşikardi ve idyoventriküler ritim. Agonal ritimde kompleksler bozuk, birbirine benzemez ve giderek seyrekleşir.',
    field: FieldNote(
      'Ölmekte olan kalbin ritmi: nabızsız elektriksel aktivite ya da asistoli gibi yönet. CPR + adrenalin, şok yok.',
      ['Nabız yoksa hemen CPR başlat.', 'Şok verme.', 'Adrenalin 1 mg mümkün olan en kısa sürede, 3-5 dk’da bir.', 'Hava yolu ve oksijenasyonu sağla, H’leri ve T’leri ara.'],
      ['Geniş QRS’leri yavaş ventriküler taşikardi sanıp şok vermeye kalkma.', 'Agonal solukları normal solunum sanma.'],
      shock: 'none',
    ),
    name: 'Agonal Ritim',
    group: 'Kalp durması',
    rate: '20/dk’nın altı ve giderek yavaşlar',
    regular: 'Düzensiz',
    pWave: 'Yok',
    pr: 'Yok',
    qrs: 'Geniş, bozuk, birbirine benzemeyen',
    window: 8,
    summary: 'Ölmekte olan kalbin son atımları: çok yavaş, geniş, bozuk ve giderek seyrekleşen kompleksler. Nabız yoktur.',
    clue: 'Çok yavaş, düzensiz, geniş ve birbirine benzemeyen kompleksler. Aralar giderek açılıyor.',
    tips: [
      'Kompleksler geniş, bozuk ve her biri farklı.',
      'Hız çok düşük ve giderek yavaşlar.',
      'Hasta yanıtsız ve nabızsızdır, bazen “nefes çekme” (agonal solunum) görülür.',
      'Hastayı değerlendir ve nabzı kontrol et. Monitöre bakarak nabız olup olmadığını anlayamazsın.',
    ],
    clinic: 'Nabız yoksa nabızsız elektriksel aktivite ve asistoli gibi yönet: kaliteli CPR + adrenalin, şok yok. H’leri ve T’leri ara. Agonal soluk alıp vermeyi normal solunum sanma.',
    danger: Danger.critical,
    similar: ['idio', 'asystole', 'pea'],
    tf: [
      ('Agonal ritimde nabız alınamaz ve şok endike değildir.', true),
      ('Agonal ritim şoklanabilen bir ritimdir.', false),
    ],
    scenario: Scenario(
      'Hasta yanıtsız, solunum ve nabız yok. Monitörde çok yavaş, geniş ve bozuk kompleksler var. İlk yapacağın ne olur?',
      ['CPR başlat, adrenalin hazırla, şok verme', 'Asenkron şok ver', 'Senkronize kardiyoversiyon uygula', 'Sadece takip et'],
      'Nabızsız agonal ritim, nabızsız elektriksel aktivite gibi yönetilir: kaliteli CPR ve adrenalin. Şok verilmez, H’ler ve T’ler aranır.',
    ),
  ),

  // ───────────── AV BLOKLAR ─────────────
  const Rhythm(
    id: 'av1',
    trap: 'En sık karıştığı: normal sinüs ritmi. 1. derece blokta PR 0,20 sn’den uzun ve her atımda aynıdır.',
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
    summary: 'İleti yavaşlar ama hiçbir uyarı kaybolmaz: PR uzun ve sabit.',
    clue: 'Her P’yi bir QRS izliyor ama PR aralığı 0,20 sn’den uzun ve her atımda aynı.',
    tips: [
      'PR 5 küçük kareden uzun.',
      'PR her atımda aynı uzunlukta.',
      'Hiçbir P dalgası düşmez.',
      'Genelde zararsız; beta bloker, digoksin ve yüksek vagal tonusla ilişkili.',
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
    trap: 'En sık karıştığı: Mobitz 2. Wenckebach’ta PR düşen atıma kadar uzar. Mobitz 2’de PR sabittir ve QRS birden düşer.',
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
    pr: 'Giderek uzar, sonra bir QRS düşer',
    qrs: 'Dar',
    window: 7,
    summary: 'PR giderek uzar ve bir QRS düşer. Sonra döngü baştan başlar.',
    clue: 'PR giderek uzuyor, sonunda bir P’yi QRS izlemiyor, ritim gruplar halinde.',
    tips: [
      'PR uzar, uzar, uzar, sonra QRS düşer.',
      'Gruplar halinde atım (grouped beating) görürsün.',
      'AV düğümü düzeyinde blok, genelde iyi huylu.',
      'Ezber: “Uzar, uzar, uzar, düşer: Wenckebach.”',
    ],
    clinic: 'Genelde zararsız ve belirtisiz. Belirtiliyse atropin; pacing nadiren gerekir.',
    danger: Danger.watch,
    similar: ['mobitz2', 'av1', 'av3', 'av2to1'],
    tf: [
      ('Mobitz 1’de PR aralığı düşen atıma kadar giderek uzar.', true),
      ('Mobitz 1’de PR aralığı hep sabit kalır.', false),
    ],
  ),
  const Rhythm(
    id: 'mobitz2',
    trap: 'En sık karıştığı: Mobitz 1. Mobitz 2’de PR sabit kalır ve bir anda QRS düşer.',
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
    pr: 'Sabit; uyarısız birden QRS düşer',
    qrs: 'Dar ya da geniş',
    window: 6,
    summary: 'PR sabit ama bir anda QRS düşüyor. Uyarısız ve tehlikeli: tam bloğa ilerleyebilir.',
    clue: 'PR sabit, ansızın bir P’yi QRS izlemiyor.',
    tips: [
      'PR hiç uzamaz, QRS birden düşer.',
      'His-Purkinje düzeyinde blok.',
      'Tam AV bloğa ilerleme riski yüksek.',
      'Wenckebach’tan çok daha tehlikelidir.',
    ],
    clinic: 'Tam bloğa ilerleyebilir; çoğunlukla kalıcı pacemaker endikasyonu vardır. Kararsızsa transkutanöz pacing, atropin etkisiz kalabilir.',
    danger: Danger.critical,
    similar: ['mobitz1', 'av3', 'av1', 'av2to1'],
    tf: [
      ('Mobitz 2’de düşen atımdan önce PR giderek uzamaz.', true),
      ('Mobitz 2 genellikle zararsızdır ve takip bile gerektirmez.', false),
    ],
  ),
  const Rhythm(
    id: 'av2to1',
    trap: 'En sık karıştığı: sinüs bradikardisi. İki P’den birini QRS izlemiyorsa P’leri arayın.',
    field: FieldNote(
      'Mobitz 1 mi 2 mi anlaşılmaz: QRS genişse ya da hasta kararsızsa Mobitz 2 gibi hareket et.',
      ['Belirti ve bilinci değerlendir.', 'QRS darsa büyük olasılıkla AV düğümü düzeyindedir (Mobitz 1’e yakın): izle.', 'QRS genişse His-Purkinje düzeyini düşün: pedleri tak, pacing’e hazır ol.', 'Kararsızsa transkutanöz pacing. Atropin yalnızca dar QRS’te denenebilir.', 'Tam bloğa ilerleyebilir: sürekli monitör.'],
      ['Atropini geniş QRS’li 2:1 blokta kurtarıcı sanma.'],
    ),
    variants: [
      RhythmVariant('Dar QRS’li 2:1 blok', 'AV düğümü düzeyi düşündürür.'),
      RhythmVariant('Geniş QRS’li 2:1 blok', 'His-Purkinje düzeyi düşündürür, daha tehlikelidir.'),
    ],
    name: '2:1 Atriyoventriküler Blok',
    group: 'AV blok',
    rate: 'Ventrikül atriyumun yarısı kadar (genelde 40-60)',
    regular: 'Düzenli (P-P ve R-R düzenli)',
    pWave: 'Var, her ikinci P’yi QRS izlemez',
    pr: 'İletilen P’lerde sabit',
    qrs: 'Dar ya da geniş',
    window: 6,
    summary: 'Her ikinci P dalgasından sonra QRS gelmez: iki P’ye bir QRS düşer. Atriyum iki kat hızlı, ventrikül yarı hızdadır.',
    clue: 'P’ler düzenli, QRS’ler düzenli, ama her QRS’ye iki P düşüyor.',
    tips: [
      'İki P’den biri iletilir, biri bloke olur.',
      'PR sabit. Mobitz 1 mi 2 mi olduğu şeritten ayırt edilemez.',
      'QRS darsa AV düğümü düzeyi (Mobitz 1’e yakın), genişse His-Purkinje düzeyi (Mobitz 2’ye yakın) düşünülür.',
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
      '2:1 AV bloklu hastada QRS geniş, nabız 38, tansiyon 78/44 ve bilinç bulanık. Öncelikli yaklaşımın ne olur?',
      ['Transkutanöz pacing hazırlığı', 'Sadece atropin yapıp bekle', 'Adenozin 6 mg', 'Asenkron şok ver'],
      'Geniş QRS’li 2:1 blok His-Purkinje düzeyini düşündürür. Kararsız hastada atropine güvenilmez, transkutanöz pacing hazırlanır.',
    ),
  ),
  const Rhythm(
    id: 'av3',
    trap: 'En sık karıştığı: Mobitz 2. Tam blokta P’ler ile QRS’ler tamamen bağımsızdır.',
    field: FieldNote(
      'Kararsızsa transkutanöz pacing. Atropin geniş QRS’te işe yaramayabilir.',
      ['Pedleri tak, monitör, IV yol, oksijen.', 'Kararsızsa transkutanöz pacing (sedasyon ve analjezi ile).', 'Pacing’de her spike’tan sonra QRS ve nabzı doğrula: elektriksel yakalama ile mekanik yakalama aynı şey değildir.', 'Dar QRS’li (nodal) kaçışta atropin denenebilir, geniş QRS’te beklenti düşüktür.', 'Gerekirse hekimle: dopamin ya da adrenalin infüzyonu.'],
      ['Atropini beklerken pacing’i geciktirme.', 'Monitörde QRS var diye yakalandı sanma: nabız yoksa mekanik yakalama yok.'],
    ),
    variants: [
      RhythmVariant('Geniş QRS’li kaçış', 'Ventriküler kaçış: ~20-40/dk ve geniş QRS. Daha tehlikelidir, atropine yanıtsızdır.'),
      RhythmVariant('Dar QRS’li kaçış', 'Nodal kaçış: ~40-60/dk ve dar QRS. Daha güvenilir bir kaçıştır.'),
    ],
    name: '3. Derece (Tam) Atriyoventriküler Blok',
    group: 'AV blok',
    rate: 'Ventrikül 20-60/dk (geniş QRS’de genelde 20-40), atriyum daha hızlı',
    regular: 'P’ler düzenli, QRS’ler düzenli, ikisi birbirinden bağımsız',
    pWave: 'Var ama QRS ile ilişkisiz',
    pr: 'Değişken (ilişki yok)',
    qrs: 'Dar (nodal kaçış) ya da geniş (ventriküler kaçış)',
    window: 6,
    summary: 'Atriyum ve ventrikül birbirini duymuyor: P’ler kendi hızında, QRS’ler kendi hızında.',
    clue: 'P’ler düzenli, QRS’ler düzenli ama ikisi arasında ilişki yok. QRS yavaş.',
    tips: [
      'P-P düzenli, R-R düzenli, ikisi bağımsız (AV disosiyasyon).',
      'PR aralığı atımdan atıma değişir.',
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
      'Hasta senkop geçirdi, nabız 32, tansiyon 80/50. Monitörde P’ler ile QRS’ler birbirinden bağımsız. Öncelikli müdahale?',
      ['Transkutanöz pacing hazırlığı', 'Adenozin', 'Asenkron şok', 'Sadece oral sıvı'],
      'Kararsız tam AV blokta transkutanöz pacing hazırlanır. Atropin etkisiz kalabilir, adenozin ve şok yeri değildir.',
    ),
  ),
  const Rhythm(
    id: 'paced',
    trap: 'En sık karıştığı: prematüre ventriküler kontraksiyon. Prematüre ventriküler kontraksiyonun önünde spike yoktur, pacemaker ritminde vardır.',
    field: FieldNote(
      'Spike gördüysen hastada pacemaker vardır: spike’ı QRS izliyor mu diye bak.',
      ['Hastanın cihaz öyküsünü ve kartını sor.', 'Her spike’ı bir QRS izliyor mu? İzlemiyorsa yakalama kaybı var.', 'Spike’sız QRS’ler ya da düşük hız cihazın algılama ya da üretim sorununu düşündürür.', 'Hasta kararsızsa transkutanöz pacing hazırla ve cihaz kontrolüne yönlendir.', 'Defibrilasyonda pedleri cihazın jeneratöründen en az 8 cm uzağa yerleştir.'],
      ['Defibrilatör pedlerini pacemaker’ın üstüne koyma.', 'Spike var QRS yok diye hemen asistoli deme: nabzı kontrol et.'],
    ),
    variants: [
      RhythmVariant('Ventriküler pacing', 'Spike’tan sonra geniş QRS.'),
      RhythmVariant('Atriyal pacing', 'Spike’tan sonra P ve dar QRS.'),
      RhythmVariant('Çift odacıklı pacing', 'İki spike: biri P’den, biri geniş QRS’ten önce.'),
    ],
    name: 'Kalp Pili Ritmi (Pacemaker Ritmi)',
    group: 'AV blok',
    rate: 'Cihaz ayarına bağlı (genelde 60-80)',
    regular: 'Düzenli',
    pWave: 'Yok ya da atriyal spike',
    pr: 'Cihaz belirler (spike’ın hemen ardından QRS)',
    qrs: 'Geniş (ventriküler pacing)',
    summary: 'Her geniş QRS’in önünde ince, dik bir çizgi var: pacemaker spike’ı.',
    clue: 'QRS’lerin hemen önünde dik, ince bir çizgi (spike), ardından geniş QRS.',
    tips: [
      'Spike, cihazın verdiği elektrik uyarısıdır.',
      'Spike’ı bir QRS izlemiyorsa buna yakalama kaybı (failure to capture) denir.',
      'Sağ ventrikülden pacing, sol dal bloğu görünümü verir.',
      'Spike görürsen hastada pacemaker olduğunu düşün.',
    ],
    clinic: 'Yakalama kaybı ya da algılama sorunu varsa cihaz kontrolü gerekir; hasta kararsızsa transkutanöz pacing düşünülür.',
    danger: Danger.watch,
    similar: ['idio', 'pvc', 'av3'],
    tf: [
      ('Pacemaker ritminde QRS’in önünde ince bir spike görülür.', true),
      ('Pacemaker spike’ı her zaman bir QRS’i garanti eder.', false),
    ],
  ),
];
