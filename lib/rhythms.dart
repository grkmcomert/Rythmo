import 'l10n.dart';
import 'rhythms_en.dart';

enum Danger { safe, watch, critical }

/// Vaka sorusu. [options] içinde ilk eleman her zaman doğru cevaptır (karıştırılır).
class Scenario {
  const Scenario(this.prompt, this.options, this.explain);
  final String prompt;
  final List<String> options;
  final String explain;
}

class Rhythm {
  const Rhythm({
    required this.id,
    required this.name,
    required this.abbr,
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
  });

  final String id, name, abbr, group, rate, regular, pWave, pr, qrs, summary, clue, clinic;
  final List<String> tips;
  final Danger danger;
  final List<(String, bool)> tf;
  final List<String> similar;
  final Scenario? scenario;
  final bool identifiable;
  final double window;
}


/// Defibrilasyon (asenkron şok) verilen ritimler: Atlas'ta elektrik simgesi taşır.
const kShockableIds = {'vf', 'vt', 'torsades'};

bool isShockable(String id) => kShockableIds.contains(id);

/// Seçili dile göre ritim listesi. Türkçe ve İngilizce yazılmış içeriktir; diğer diller
/// İngilizce içeriğin çevirisidir (assets/i18n). Aynı dilde aynı nesneler döner (soru seçenekleri karşılaştırılır).
List<Rhythm> get kRhythms => switch (Lang.i.code) { 'tr' => trRhythms, 'en' => enRhythms, _ => _localized() };

List<Rhythm>? _locCache;
String _locCode = '';

List<Rhythm> _localized() {
  if (_locCache != null && _locCode == Lang.i.code) return _locCache!;
  _locCode = Lang.i.code;
  return _locCache = [for (final r in enRhythms) localizeRhythm(r)];
}

/// İngilizce ritim kaydının etkin dildeki karşılığı.
Rhythm localizeRhythm(Rhythm r) {
  final s = r.scenario;
  return Rhythm(
    id: r.id,
    name: tx(r.name),
    abbr: tx(r.abbr),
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
  );
}

Rhythm? rhythmById(String id) {
  for (final r in kRhythms) {
    if (r.id == id) return r;
  }
  return null;
}

String get kClinicNote => t(
    'Rythmo eğitim amaçlıdır. Gerçek hastada karar ve uygulama için güncel ACLS ve ulusal kılavuzlar ile yetkili hekim talimatı esastır.',
    'Rythmo is for education only. In real patients, decisions and treatment follow current ACLS and national guidelines and the responsible physician.');

final List<Rhythm> trRhythms = [
  // ───────────── SİNÜS ─────────────
  const Rhythm(
    id: 'nsr',
    name: 'Normal Sinüs Ritmi',
    abbr: 'NSR',
    group: 'Sinüs',
    rate: '60-100/dk',
    regular: 'Düzenli',
    pWave: 'Var, her QRS’den önce, dik',
    pr: '0,12-0,20 sn',
    qrs: 'Dar (0,12 sn’den kısa)',
    summary: 'Kalbin normal elektrik düzeni: SA nod ateşler, uyarı doğru yoldan iner.',
    clue: 'Hız 60-100, ritim düzenli, her QRS’den önce bir P var, QRS dar.',
    tips: [
      'Her P dalgasını bir QRS, her QRS’yi bir T izler.',
      'R-R aralıkları eşit.',
      'P dalgası DII derivasyonunda yukarı bakar.',
      'Diğer tüm ritimleri bununla kıyaslarsın, ezberle.',
    ],
    clinic: 'Tedavi gerekmez. Ama monitörde normal ritim görmek nabız olduğu anlamına gelmez, PEA’yı unutma.',
    danger: Danger.safe,
    similar: ['sinBrady', 'sinTachy', 'sinArr'],
    tf: [
      ('Normal sinüs ritminde her QRS’den önce bir P dalgası bulunur.', true),
      ('Normal sinüs ritminde kalp hızı 100-150/dk arasındadır.', false),
    ],
  ),
  const Rhythm(
    id: 'sinBrady',
    name: 'Sinüs Bradikardisi',
    abbr: 'SB',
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
    similar: ['junctional', 'nsr', 'av1'],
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
    name: 'Sinüs Taşikardisi',
    abbr: 'ST',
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
    similar: ['svt', 'nsr', 'flutter'],
    tf: [
      ('Sinüs taşikardisinde asıl hedef altta yatan nedeni bulmaktır.', true),
      ('Sinüs taşikardisinde P dalgası görülmez.', false),
    ],
  ),
  const Rhythm(
    id: 'sinArr',
    name: 'Sinüs Aritmisi',
    abbr: 'SA',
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
      'AF’den farkı: P dalgaları var ve düzensizlik rastgele değil.',
    ],
    clinic: 'Tedavi gerekmez. Çocuk ve genç erişkinlerde sık görülen normal bir varyanttır.',
    danger: Danger.safe,
    similar: ['af', 'nsr', 'pac'],
    tf: [
      ('Sinüs aritmisi solunumla ilişkilidir.', true),
      ('Sinüs aritmisinde QRS’lerin önünde P dalgası bulunmaz.', false),
    ],
  ),

  // ───────────── ATRİYAL ─────────────
  const Rhythm(
    id: 'pac',
    name: 'Prematüre Atriyal Kontraksiyon',
    abbr: 'PAC',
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
      'Atım erken gelir, ardından genellikle tam telafi edici olmayan (PVC’dekinden kısa) bir duraklama olur.',
      'QRS dardır, çünkü uyarı ventriküle normal yoldan iner.',
      'P dalgası diğerlerinden farklı görünür.',
      'Kafein, stres ve uykusuzlukla artabilir.',
    ],
    clinic: 'Genelde zararsızdır. Sık PAC’ler AF ya da SVT habercisi olabilir; tetikleyicilere ve belirtilere bak.',
    danger: Danger.safe,
    similar: ['pvc', 'sinArr', 'af'],
    tf: [
      ('PAC’de erken gelen atımın QRS’si genellikle dardır.', true),
      ('PAC’de erken atımın QRS’si geniş ve garip şekillidir.', false),
    ],
  ),
  const Rhythm(
    id: 'mat',
    name: 'Multifokal Atriyal Taşikardi',
    abbr: 'MAT',
    group: 'Atriyal',
    rate: '100-180/dk',
    regular: 'Düzensiz düzensiz',
    pWave: 'En az 3 farklı şekilde P',
    pr: 'Değişken',
    qrs: 'Dar',
    summary: 'Atriyumda birden fazla odak sırayla ateşliyor: P’lerin şekli değişiyor, ritim düzensiz. KOAH’lılarda klasiktir.',
    clue: 'Düzensiz düzensiz, hız 100 üstü, en az üç farklı P şekli.',
    tips: [
      'En az 3 farklı P morfolojisi ara.',
      'PR aralığı atımdan atıma değişir.',
      'KOAH ve hipoksik hastalarda sık görülür.',
      'AF’den farkı: P dalgaları var, sadece her biri farklı.',
    ],
    clinic: 'Altta yatan nedeni düzelt (hipoksi, KOAH alevlenmesi, elektrolit bozukluğu). Kardiyoversiyon işe yaramaz.',
    danger: Danger.watch,
    similar: ['af', 'sinTachy', 'pac'],
    tf: [
      ('MAT’ta en az üç farklı P dalgası şekli görülür.', true),
      ('MAT’ta P dalgası hiç görülmez.', false),
    ],
  ),
  const Rhythm(
    id: 'af',
    name: 'Atriyal Fibrilasyon',
    abbr: 'AF',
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
      'Hız kontrolsüzse buna hızlı ventrikül yanıtlı AF denir.',
    ],
    clinic: 'Kararsızsa senkronize kardiyoversiyon, kararlıysa hız kontrolü. Pıhtı riski nedeniyle antikoagülasyon düşünülür.',
    danger: Danger.watch,
    similar: ['flutter', 'mat', 'sinArr'],
    tf: [
      ('AF’de R-R aralıkları düzensiz düzensizdir.', true),
      ('AF’de her QRS’den önce net bir P dalgası bulunur.', false),
    ],
    scenario: Scenario(
      'Nabız 150 ve düzensiz, tansiyon 75/40, göğüs ağrısı ve bilinç bulanıklığı var. Monitörde AF görüyorsun. Yaklaşımın?',
      ['Senkronize kardiyoversiyon', 'Sadece oral ilaç ve takip', 'Asenkron defibrilasyon', 'Adrenalin 1 mg'],
      'Bu vakada atriyal fibrilasyon hemodinamik instabiliteye neden oluyor. Doğru yanıt senkronize kardiyoversiyondur.',
    ),
  ),
  const Rhythm(
    id: 'flutter',
    name: 'Atriyal Flutter',
    abbr: 'AFL',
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
      '2:1 iletimde ventrikül hızı ~150 olur ve SVT ile karışır.',
    ],
    clinic: 'Hemodinamik olarak kararsızsa senkronize kardiyoversiyon uygulanır. Kararlıysa hız kontrolü ve antikoagülasyon değerlendirilir.',
    danger: Danger.watch,
    similar: ['af', 'svt', 'sinTachy'],
    tf: [
      ('Atriyal flutterde taban çizgisi testere dişi görünümündedir.', true),
      ('Atriyal flutterde atriyum hızı yaklaşık 60/dk’dır.', false),
    ],
  ),

  // ───────────── NODAL ─────────────
  const Rhythm(
    id: 'svt',
    name: 'Supraventriküler Taşikardi',
    abbr: 'SVT',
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
    similar: ['sinTachy', 'flutter', 'vt'],
    tf: [
      ('SVT ani başlar ve ani sonlanır.', true),
      ('SVT’de ritim belirgin şekilde düzensizdir.', false),
    ],
    scenario: Scenario(
      'Genç hasta, ani başlayan çarpıntı. Nabız 190 ve düzenli, tansiyon 110/70, bilinç açık. Monitörde dar QRS’li taşikardi. İlk adımın?',
      ['Vagal manevra', 'Asenkron defibrilasyon', 'Atropin 1 mg', 'Kalp masajı'],
      'Kararlı SVT’de ilk adım vagal manevradır, olmazsa adenozin (hızlı IV bolus). Kararsızsa senkronize kardiyoversiyon.',
    ),
  ),
  const Rhythm(
    id: 'junctional',
    name: 'Junctional (Nodal) Ritim',
    abbr: 'JR',
    group: 'Nodal',
    rate: '40-60/dk',
    regular: 'Düzenli',
    pWave: 'Yok, ters ya da QRS’in hemen arkasında',
    pr: 'Yok ya da 0,12 sn’den kısa',
    qrs: 'Dar',
    window: 6,
    summary: 'AV nod ya da çevresi pacemaker görevini devralır: P yok ya da ters.',
    clue: 'Yavaş ve düzenli, QRS dar, P yok ya da ters.',
    tips: [
      'SA nod susunca AV nod devreye girer (kaçış ritmi).',
      'P dalgası ya yok, ya ters, ya da QRS’in hemen arkasında.',
      'Hız 40-60/dk. 60-100 ise akselere junctional, 100 üstüyse junctional taşikardi.',
      'QRS dar çünkü ventrikül normal yoldan aktive olur.',
    ],
    clinic: 'Belirtisizse nedeni araştır (dijital toksisitesi, iskemi). Belirtiliyse bradikardi algoritması uygulanır.',
    danger: Danger.watch,
    similar: ['sinBrady', 'idio', 'av3'],
    tf: [
      ('Junctional ritimde P dalgası ters olabilir ya da hiç görülmeyebilir.', true),
      ('Junctional ritmin tipik hızı 100-150/dk’dır.', false),
    ],
  ),

  // ───────────── VENTRİKÜLER ─────────────
  const Rhythm(
    id: 'pvc',
    name: 'Prematüre Ventriküler Kontraksiyon',
    abbr: 'PVC',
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
    clinic: 'Tek tük PVC genelde zararsızdır. Arka arkaya 3 ve üstü PVC = VT. Akut MI’da sık PVC ve “R on T” fenomeni VT/VF riski taşır.',
    danger: Danger.watch,
    similar: ['pac', 'bigeminy', 'vt'],
    tf: [
      ('PVC’nin QRS’si geniştir.', true),
      ('PVC’nin önünde her zaman normal bir P dalgası bulunur.', false),
    ],
  ),
  const Rhythm(
    id: 'bigeminy',
    name: 'Ventriküler Bigemini',
    abbr: 'VB',
    group: 'Ventriküler',
    rate: 'Değişken',
    regular: 'Düzenli düzensiz (normal, PVC, normal, PVC)',
    pWave: 'Normal atımlarda var',
    pr: 'Normal atımlarda normal',
    qrs: 'Dar ve geniş dönüşümlü',
    window: 6,
    summary: 'Her normal atımı bir PVC izler: dar, geniş, dar, geniş.',
    clue: 'Bir dar bir geniş QRS dönüşümlü gidiyor, her normal atımı bir PVC izliyor.',
    tips: [
      'Her ikinci atım bir PVC.',
      'Her üç atımda bir PVC olursa buna trigemini denir.',
      'İki PVC arka arkaya gelirse buna couplet denir.',
      'PVC’ler nabız olarak hissedilmeyebilir: elle sayılan nabız monitördeki hızdan düşük çıkabilir.',
    ],
    clinic: 'Nedene bak: dijital toksisitesi, elektrolit bozukluğu, iskemi. Belirtiliyse tedavi gerekebilir.',
    danger: Danger.watch,
    similar: ['pvc', 'pac', 'vt'],
    tf: [
      ('Ventriküler bigeminide her normal atımı bir PVC izler.', true),
      ('Ventriküler bigeminide tüm QRS’ler dardır.', false),
    ],
  ),
  const Rhythm(
    id: 'idio',
    name: 'İdyoventriküler Ritim',
    abbr: 'IVR',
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
      'Hız 40-100 olursa akselere idyoventriküler ritim (AIVR) denir.',
      'Kaçış ritmidir: antiaritmik ilaçla (lidokain, amiodaron) baskılanmaz, kalbin son pacemaker’ı susabilir.',
    ],
    clinic: 'Önce nabız: nabız yoksa PEA gibi yönet (CPR + adrenalin, şok yok). Nabız var ve belirtiliyse bradikardi algoritması (atropin, transkutanöz pacing). Antiaritmik verme.',
    danger: Danger.critical,
    similar: ['junctional', 'av3', 'paced'],
    tf: [
      ('İdyoventriküler ritimde P dalgası yoktur ve QRS geniştir.', true),
      ('İdyoventriküler ritmin hızı genellikle 60-100/dk’dır.', false),
    ],
  ),
  const Rhythm(
    id: 'vt',
    name: 'Ventriküler Taşikardi',
    abbr: 'VT',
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
      'Arka arkaya 3 ya da daha fazla PVC ve hız 100 üstü = VT.',
      'Geniş kompleksli taşikardiyi aksi ispatlanana kadar VT kabul et.',
      'Nabızlı ya da nabızsız olabilir.',
      'Nabızsız VT, VF gibi tedavi edilir: defibrilasyon.',
    ],
    clinic: 'Monomorfik VT’de nabız yoksa CPR’a başla ve defibrilasyon uygula. Nabız varsa ve hasta hemodinamik olarak kararsızsa senkronize kardiyoversiyon uygula. Kararlıysa ilaç tedavisini değerlendir ve uzman desteği al.',
    danger: Danger.critical,
    similar: ['svt', 'torsades', 'vf'],
    tf: [
      ('Nabızsız VT’de asenkron defibrilasyon uygulanır.', true),
      ('VT’de QRS’ler dardır.', false),
    ],
    scenario: Scenario(
      'Hasta bilinçsiz, solunum yok, nabız alınamıyor. Monitörde hızlı, geniş ve düzenli bir ritim (VT) var. İlk yapacağın?',
      ['CPR başlat, defibrilatör hazır olunca şok ver', 'Senkronize kardiyoversiyon', 'Adenozin 6 mg', 'Atropin 1 mg'],
      'Nabızsız VT, VF ile aynı yönetilir: kaliteli CPR ve asenkron defibrilasyon.',
    ),
  ),
  const Rhythm(
    id: 'torsades',
    name: 'Torsades de Pointes',
    abbr: 'TdP',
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
      'VF’ye dönüşebilir.',
    ],
    clinic: 'Devam eden torsades’te hemen asenkron şok uygula. Nabız yoksa CPR’a başla. Uzamış QT ile tekrarlayan ataklarda IV magnezyum sülfatı değerlendir. Tetikleyici ilaçları kes ve elektrolitleri düzelt.',
    danger: Danger.critical,
    similar: ['vt', 'vf', 'af'],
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
    name: 'Ventriküler Fibrilasyon',
    abbr: 'VF',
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
      'Kaba (coarse) ve ince (fine) VF olabilir.',
      'Hasta bilinçsiz ve nabızsız.',
      'Şoklanabilir ritimdir.',
    ],
    clinic: 'Hemen CPR + asenkron defibrilasyon. Her şoktan sonra 2 dk CPR, sonra ritim kontrolü. İkinci şoktan sonra adrenalin; VF sürerse amiodaron ya da lidokain.',
    danger: Danger.critical,
    similar: ['vt', 'torsades', 'asystole'],
    tf: [
      ('VF’de defibrilasyon (şok) endikedir.', true),
      ('VF’de hasta genellikle nabızlıdır.', false),
    ],
    scenario: Scenario(
      'Monitörde kaotik titreşim var, hasta yanıtsız ve nabızsız. Defibrilatör hazır. Yapacağın?',
      ['Hemen şok ver, ardından 2 dk CPR', 'Önce 10 dk bekleyip adrenalin ver', 'Senkronize kardiyoversiyon', 'Sadece oksijen ver'],
      'Defibrilatör hazırsa gecikmeden asenkron şok verilir; şoktan hemen sonra 2 dakikalık CPR sürdürülür.',
    ),
  ),
  const Rhythm(
    id: 'asystole',
    name: 'Asistoli',
    abbr: 'ASYS',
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
    similar: ['vf', 'pea', 'idio'],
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
    name: 'Nabızsız Elektriksel Aktivite',
    abbr: 'PEA',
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
    similar: ['nsr', 'idio', 'asystole'],
    tf: [
      ('PEA’da monitörde organize ritim görülebilir ama nabız alınamaz.', true),
      ('PEA şoklanabilir bir ritimdir.', false),
    ],
    scenario: Scenario(
      'Monitörde düzenli QRS’ler var ama hasta yanıtsız ve karotis nabzı yok. Bu durum nedir?',
      ['PEA', 'Normal sinüs ritmi, hasta stabil', 'VF', 'SVT'],
      'Organize ritim + nabız yok = PEA. Monitörle birlikte her zaman hastaya ve nabza bak.',
    ),
  ),

  // ───────────── AV BLOKLAR ─────────────
  const Rhythm(
    id: 'av1',
    name: '1. Derece AV Blok',
    abbr: 'AVB-1',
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
    clinic: 'Genelde tedavi gerekmez. Yeni gelişmiş ya da MI ile birlikteyse izle, ilerleyebilir.',
    danger: Danger.safe,
    similar: ['mobitz1', 'mobitz2', 'nsr'],
    tf: [
      ('1. derece AV blokta tüm P dalgalarını bir QRS izler.', true),
      ('1. derece AV blokta PR aralığı her atımda biraz daha uzar.', false),
    ],
  ),
  const Rhythm(
    id: 'mobitz1',
    name: '2. Derece AV Blok Mobitz 1 (Wenckebach)',
    abbr: 'Mobitz I',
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
      'AV nod düzeyinde blok, genelde iyi huylu.',
      'Ezber: “Uzar, uzar, uzar, düşer: Wenckebach.”',
    ],
    clinic: 'Genelde zararsız ve belirtisiz. Belirtiliyse atropin; pacing nadiren gerekir.',
    danger: Danger.watch,
    similar: ['mobitz2', 'av1', 'av3'],
    tf: [
      ('Mobitz 1’de PR aralığı düşen atıma kadar giderek uzar.', true),
      ('Mobitz 1’de PR aralığı hep sabit kalır.', false),
    ],
  ),
  const Rhythm(
    id: 'mobitz2',
    name: '2. Derece AV Blok Mobitz 2',
    abbr: 'Mobitz II',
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
    similar: ['mobitz1', 'av3', 'av1'],
    tf: [
      ('Mobitz 2’de düşen atımdan önce PR giderek uzamaz.', true),
      ('Mobitz 2 genellikle zararsızdır ve takip bile gerektirmez.', false),
    ],
  ),
  const Rhythm(
    id: 'av3',
    name: '3. Derece (Tam) AV Blok',
    abbr: 'AVB-3',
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
    similar: ['mobitz2', 'mobitz1', 'idio'],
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
    name: 'Pacemaker Ritmi',
    abbr: 'PM',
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
