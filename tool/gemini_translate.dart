// Gemini ile çeviri ve inceleme (Claude kullanmaz). Yalnızca dart:io gerekir:
//   dart tool/gemini_translate.dart translate nb,sv          -> belirtilen diller (eksik dosyaları üretir)
//   dart tool/gemini_translate.dart translate all            -> yapılandırılan tüm diller (tamamlanmışları atlar)
//   dart tool/gemini_translate.dart translate all --force    -> hepsini baştan çevirir
//   dart tool/gemini_translate.dart review all               -> bağımsız Gemini incelemesi (farklı model), hataları düzeltir
//   dart tool/gemini_translate.dart status                   -> hangi dil hangi aşamada
// Anahtarlar: GEMINI_KEYS_FILE ortam değişkeni (her satırda bir anahtar). Anahtarı asla depoya koyma.
// Çıktı: i18n/work/<kod>/{ui,course,rhythms}.json, store/<yerel>.json, glossary.json; inceleme temizse REVIEWED işareti.
// Sonra: dart tool/i18n_apply.dart (yalnızca REVIEWED diller uygulamaya ve mağazaya girer).
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../lib/expanded_locale_codes.dart';

// ───────────── Diller ─────────────

class L {
  const L(this.code, this.name, this.store);
  final String code, name;
  final List<String> store;
}

const langs = <L>[
  L('ar', 'Arabic (Modern Standard)', ['ar-SA']),
  L('bn', 'Bangla (Bengali)', ['bn']),
  L('ca', 'Catalan', ['ca']),
  L('cs', 'Czech', ['cs']),
  L('da', 'Danish', ['da']),
  L('de', 'German', ['de-DE']),
  L('el', 'Greek', ['el']),
  L('es', 'Spanish (neutral; Spain and Latin America)', ['es-ES', 'es-MX']),
  L('fi', 'Finnish', ['fi']),
  L('fr', 'French', ['fr-FR', 'fr-CA']),
  L('he', 'Hebrew', ['he']),
  L('hi', 'Hindi', ['hi']),
  L('hu', 'Hungarian', ['hu']),
  L('id', 'Indonesian', ['id']),
  L('it', 'Italian', ['it']),
  L('ja', 'Japanese', ['ja']),
  L('ko', 'Korean', ['ko']),
  L('nb', 'Norwegian Bokmål', ['no']),
  L('nl', 'Dutch', ['nl-NL']),
  L('pl', 'Polish', ['pl']),
  L('pt-BR', 'Brazilian Portuguese', ['pt-BR']),
  L('pt-PT', 'European Portuguese', ['pt-PT']),
  L('ro', 'Romanian', ['ro']),
  L('ru', 'Russian', ['ru']),
  L('sk', 'Slovak', ['sk']),
  L('sv', 'Swedish', ['sv']),
  L('th', 'Thai', ['th']),
  L('uk', 'Ukrainian', ['uk']),
  L('vi', 'Vietnamese', ['vi']),
  L('zh-Hans', 'Simplified Chinese', ['zh-Hans']),
  L('zh-Hant', 'Traditional Chinese (Taiwan/Hong Kong usage)', ['zh-Hant']),
];

const parts = ['ui', 'course', 'rhythms'];

/// İşlem sırası: en büyük pazarlar önce (kota biterse en değerli diller tamamlanmış olur).
const priority = [
  'fr', 'es', 'de', 'pt-BR', 'ja', 'ko', 'zh-Hans', 'zh-Hant', 'it', 'ru', 'ar', 'hi', 'id', 'pl', 'nl', 'pt-PT', 'sv', 'uk', 'vi', 'th', 'he', 'cs', 'ro', 'hu', 'el', 'da', 'fi', 'nb', 'sk', 'ca', 'bn',
];

const glossaryTerms = [
  'ECG/EKG', 'rhythm strip', 'small square', 'large square', 'heart rate', 'bpm', 'regular', 'irregular', 'irregularly irregular', 'P wave', 'PR interval', 'QRS complex',
  'narrow QRS', 'wide QRS', 'QT interval', 'T wave', 'depolarization', 'repolarization', 'SA node', 'AV node', 'bundle of His', 'bundle branches', 'Purkinje fibers',
  'escape rhythm', 'normal sinus rhythm', 'sinus bradycardia', 'sinus tachycardia', 'sinus arrhythmia', 'premature atrial contraction (PAC)', 'multifocal atrial tachycardia (MAT)',
  'atrial fibrillation', 'atrial flutter', 'flutter waves / sawtooth', 'supraventricular tachycardia (SVT)', 'junctional rhythm', 'premature ventricular contraction (PVC)',
  'ventricular bigeminy', 'idioventricular rhythm', 'ventricular tachycardia', 'torsades de pointes', 'ventricular fibrillation', 'asystole', 'pulseless electrical activity (PEA)',
  'first-degree AV block', 'Mobitz I (Wenckebach)', 'Mobitz II', 'complete (third-degree) AV block', 'paced rhythm', 'pacemaker spike', 'cardiac arrest', 'pulse', 'pulseless', 'CPR',
  'defibrillation', 'asynchronous shock', 'synchronized cardioversion', 'transcutaneous pacing', 'epinephrine (adrenaline)', 'amiodarone', 'lidocaine', 'atropine', 'adenosine',
  'magnesium sulfate', 'vagal maneuvers', 'hemodynamically stable', 'hemodynamically unstable', 'hypotension', "the H's and T's (reversible causes)", 'ACLS', 'lesson', 'unit', 'quiz',
  'hearts (lives)', 'golden heart', 'streak', 'streak freeze', 'combo', 'surprise chest', 'daily quests', 'league', 'Bronze League', 'Silver League', 'Gold League', 'Diamond League',
  'badge', 'level', 'leaderboard', 'Atlas', 'collection', 'practice', '60-second round',
];

// ───────────── Çoğul kategorileri (lib/l10n.dart > pluralCategory ile aynı tut) ─────────────

String pluralCategory(String code, int n) {
  final lang = code.split('-').first;
  final m10 = n % 10, m100 = n % 100;
  switch (lang) {
    case 'ja':
    case 'ko':
    case 'zh':
    case 'th':
    case 'vi':
    case 'id':
      return 'other';
    case 'fr':
    case 'hi':
    case 'bn':
      return n == 0 || n == 1 ? 'one' : 'other';
    case 'pt':
      if (code == 'pt-PT') return n == 1 ? 'one' : 'other';
      return n == 0 || n == 1 ? 'one' : 'other';
    case 'ru':
    case 'uk':
      if (m10 == 1 && m100 != 11) return 'one';
      if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return 'few';
      return 'many';
    case 'pl':
      if (n == 1) return 'one';
      if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return 'few';
      return 'many';
    case 'cs':
    case 'sk':
      if (n == 1) return 'one';
      if (n >= 2 && n <= 4) return 'few';
      return 'other';
    case 'ro':
      if (n == 1) return 'one';
      if (n == 0 || (m100 >= 1 && m100 <= 19)) return 'few';
      return 'other';
    case 'ar':
      if (n == 0) return 'zero';
      if (n == 1) return 'one';
      if (n == 2) return 'two';
      if (m100 >= 3 && m100 <= 10) return 'few';
      if (m100 >= 11 && m100 <= 99) return 'many';
      return 'other';
    case 'he':
      if (n == 1) return 'one';
      if (n == 2) return 'two';
      return 'other';
    default:
      return n == 1 ? 'one' : 'other';
  }
}

List<String> pluralCats(String code) => {for (var n = 0; n < 1000; n++) pluralCategory(code, n)}.toList();

// ───────────── Gemini istemcisi ─────────────

class Gemini {
  Gemini(this.keys, this.models);
  final List<String> keys;
  final List<String> models;
  final _cool = <String, DateTime>{};
  final _dead = <String>{};
  int calls = 0, retries = 0;

  String _id(int k, String m) => '$k/$m';

  /// Gemma modelleri sistem talimatını ve JSON kipini desteklemez: talimat isteğe eklenir, çıktı en çok 8192 jeton.
  /// Düşünme seviyesi (minimal/low/medium/high): çeviride 'low' çok daha hızlı; model desteklemezse kapatılır.
  String? thinking;
  final _noThink = <String>{};

  String _body(String system, String user, int maxTokens, bool gemma, String model) => jsonEncode({
        if (!gemma)
          'systemInstruction': {
            'parts': [
              {'text': system}
            ]
          },
        'contents': [
          {
            'role': 'user',
            'parts': [
              {'text': gemma ? '$system\n\n=====\n\n$user\n\nReturn ONLY the JSON object, nothing else.' : user}
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.2,
          if (!gemma) 'responseMimeType': 'application/json',
          if (!gemma && thinking != null && !_noThink.contains(model)) 'thinkingConfig': {'thinkingLevel': thinking},
          'maxOutputTokens': gemma ? 8192 : maxTokens,
        },
      });

  /// Zayıf modeller (lite, gemma): arayüz ve mağaza metni için uygun, tıbbi içerik için değil.
  static bool isWeak(String m) => m.contains('lite') || m.startsWith('gemma');

  Future<String> generate(String system, String user, {int maxTokens = 65536, bool strongOnly = false}) async {
    for (var attempt = 0; attempt < 40; attempt++) {
      // Sırayla ilk hazır (anahtar, model) çiftini seç.
      String? pick;
      int pk = 0;
      String pm = '';
      DateTime? soonest;
      for (final m in models) {
        if (strongOnly && isWeak(m)) continue;
        for (var k = 0; k < keys.length; k++) {
          final id = _id(k, m);
          if (_dead.contains(id) || _dead.contains('key$k') || _dead.contains('model:$m')) continue;
          final until = _cool[id];
          if (until != null && until.isAfter(DateTime.now())) {
            if (soonest == null || until.isBefore(soonest)) soonest = until;
            continue;
          }
          pick = id;
          pk = k;
          pm = m;
          break;
        }
        if (pick != null) break;
      }
      if (pick == null) {
        if (soonest == null) throw 'Kullanılabilir ${strongOnly ? 'güçlü ' : ''}model/anahtar kalmadı (günlük kota dolu). Kota sıfırlanınca ya da yeni anahtarla tekrar çalıştır.';
        final wait = soonest.difference(DateTime.now()) + const Duration(seconds: 1);
        stdout.writeln('  ... limit doldu, ${wait.inSeconds} sn bekleniyor');
        await Future<void>.delayed(wait);
        continue;
      }
      calls++;
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 30);
      try {
        final uri = Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/$pm:generateContent?key=${keys[pk]}');
        final req = await client.postUrl(uri);
        req.headers.contentType = ContentType.json;
        req.add(utf8.encode(_body(system, user, maxTokens, pm.startsWith('gemma'), pm)));
        final res = await req.close().timeout(const Duration(minutes: 8));
        final text = await utf8.decodeStream(res);
        if (res.statusCode == 200) {
          final j = jsonDecode(text) as Map<String, dynamic>;
          final cands = j['candidates'] as List?;
          if (cands == null || cands.isEmpty) {
            retries++;
            _cool[pick] = DateTime.now().add(const Duration(seconds: 20));
            continue;
          }
          final c = cands.first as Map<String, dynamic>;
          final partsList = ((c['content'] as Map?)?['parts'] as List?) ?? const [];
          final out = partsList.where((p) => (p as Map)['thought'] != true).map((p) => (p as Map)['text'] ?? '').join();
          if ((c['finishReason'] == 'MAX_TOKENS') || out.trim().isEmpty) {
            // Gemma kısa çıktıyla sınırlı: bu çifti kısa süre eleyip bir sonraki modele geç.
            if (pm.startsWith('gemma')) {
              retries++;
              _cool[pick] = DateTime.now().add(const Duration(minutes: 3));
              continue;
            }
            throw 'Yanıt kesildi ya da boş (${c['finishReason']})';
          }
          return out;
        }
        retries++;
        if (res.statusCode == 429) {
          var secs = 45;
          final m = RegExp(r'"retryDelay":\s*"(\d+)').firstMatch(text);
          if (m != null) secs = int.parse(m.group(1)!) + 2;
          // Bekleme 1 saatten uzunsa (günlük kota doldu) bu (anahtar, model) çiftini oturum boyunca ele;
          // diğer çiftler denenir. Kısa beklemelerde dakikalık limit: kısa bekle.
          if (secs > 3600 || text.contains('PerDay') || text.contains('per day')) {
            _dead.add(pick);
            stdout.writeln('  ... $pm / anahtar ${pk + 1}: günlük kota dolu, elendi');
          } else {
            _cool[pick] = DateTime.now().add(Duration(seconds: secs));
          }
        } else if (res.statusCode == 404) {
          _dead.add('model:$pm');
        } else if (res.statusCode == 400 && text.toLowerCase().contains('thinking')) {
          // Bu model düşünme seviyesini desteklemiyor: o model için kapat ve hemen yeniden dene.
          _noThink.add(pm);
        } else if (res.statusCode == 400 && text.contains('API key')) {
          _dead.add('key$pk');
        } else if (res.statusCode == 403) {
          _dead.add('key$pk');
        } else {
          _cool[pick] = DateTime.now().add(Duration(seconds: 8 + attempt * 2));
        }
      } on TimeoutException {
        retries++;
        _cool[pick] = DateTime.now().add(const Duration(seconds: 10));
      } on SocketException {
        retries++;
        await Future<void>.delayed(const Duration(seconds: 5));
      } finally {
        client.close(force: true);
      }
    }
    throw 'Gemini isteği başarısız (çok fazla deneme)';
  }
}

late Gemini translator, reviewer;
late String root;
late String rules;

// ───────────── Yardımcılar ─────────────

Set<String> ph(String s) => RegExp(r'\{\d+\}').allMatches(s).map((m) => m[0]!).toSet();

/// Bir çevirinin geçerli olup olmadığı: boşsa null, hata varsa açıklama.
String? check(String code, String en, Object? v) {
  final want = ph(en);
  final forms = <String, String>{};
  if (v is String) {
    forms['-'] = v;
  } else if (v is Map) {
    if (want.isEmpty) return 'yer tutucu yok, çoğul nesnesi kullanılamaz';
    final ok = {...pluralCats(code), 'other', '_n'};
    for (final e in v.entries) {
      if (e.key == '_n') continue;
      if (!ok.contains(e.key)) return 'geçersiz çoğul kategorisi ${e.key}';
      if (e.value is! String) return 'çoğul biçim metin değil';
      forms[e.key as String] = e.value as String;
    }
    if (!v.containsKey('other')) return '"other" yok';
  } else {
    return 'değer metin ya da çoğul nesnesi olmalı';
  }
  for (final f in forms.entries) {
    final s = f.value;
    if (s.trim().isEmpty) return 'boş';
    if (s.contains('�')) return 'bozuk karakter';
    final got = ph(s);
    if (got.difference(want).isNotEmpty) return 'kaynakta olmayan yer tutucu ${got.difference(want)}';
    if (want.difference(got).isNotEmpty && !const {'one', 'zero', 'two'}.contains(f.key)) return 'eksik yer tutucu ${want.difference(got)}';
  }
  return null;
}

Map<String, dynamic> parseJson(String s) {
  var t = s.trim();
  if (t.startsWith('```')) t = t.replaceFirst(RegExp(r'^```[a-z]*\n?'), '').replaceFirst(RegExp(r'\n?```$'), '');
  final j = jsonDecode(t);
  if (j is! Map) throw 'JSON nesne değil';
  return j.cast<String, dynamic>();
}

List<Map<String, dynamic>> readSource(String part, {String? code}) {
  final expanded = code != null && usesExpandedCatalog(code);
  final path = expanded ? 'rework_catalog.json' : 'source_min/$part.json';
  final entries = (jsonDecode(File('$root/i18n/$path').readAsStringSync()) as List)
      .cast<Map<String, dynamic>>();
  return expanded ? entries.where((entry) => entry['part'] == part).toList() : entries;
}

List<List<Map<String, dynamic>>> chunk(List<Map<String, dynamic>> all, int maxChars) {
  final out = <List<Map<String, dynamic>>>[];
  var cur = <Map<String, dynamic>>[];
  var n = 0;
  for (final e in all) {
    final len = (e['en'] as String).length + (e['tr'] is String ? (e['tr'] as String).length : 0) + 40;
    if (cur.isNotEmpty && n + len > maxChars) {
      out.add(cur);
      cur = [];
      n = 0;
    }
    cur.add(e);
    n += len;
  }
  if (cur.isNotEmpty) out.add(cur);
  return out;
}

String sysTranslate(L l, Map<String, dynamic> glossary) => '''
You are a professional medical and game localizer, native-level in ${l.name} (code "${l.code}"), translating the Rhythmo app (an ECG learning game) from English.
Follow these project rules EXACTLY (they matter more than your own preferences, medical accuracy comes first):

$rules

Glossary: use these exact terms consistently everywhere:
${jsonEncode(glossary)}

Plural categories needed for ${l.code}: ${pluralCats(l.code).join(', ')}.
OUTPUT FORMAT: return ONLY one JSON object. Its keys are the input "k" values. Each value is the translation string, or a plural object {"<category>": "..."} (only when the sentence contains a number placeholder like {0} and the language needs different forms). No comments, no markdown.
''';

Future<Map<String, dynamic>> makeGlossary(L l) async {
  final f = File('$root/i18n/work/${l.code}/glossary.json');
  if (f.existsSync()) return (jsonDecode(f.readAsStringSync()) as Map).cast<String, dynamic>();
  final sys = 'You are a medical terminology expert and native ${l.name} speaker, familiar with ${l.name} resuscitation guidelines (ERC/AHA translations), cardiology and nursing curricula.';
  final user = 'Give the standard clinical term used in ${l.name} medical education and resuscitation guidelines for each English term below. For rhythm names also give the abbreviation clinicians actually use in ${l.name}. '
      'Return ONLY a JSON object {"<english term>": "<${l.name} term (abbreviation)>"} covering ALL terms:\n${jsonEncode(glossaryTerms)}';
  final j = parseJson(await translator.generate(sys, user, strongOnly: true));
  f.createSync(recursive: true);
  f.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(j));
  return j;
}

Future<void> translatePart(L l, String part, Map<String, dynamic> glossary, {required bool force}) async {
  final file = File('$root/i18n/work/${l.code}/$part.json');
  final src = readSource(part, code: l.code);
  Map<String, dynamic> have = {};
  if (file.existsSync()) have = (jsonDecode(file.readAsStringSync()) as Map).cast<String, dynamic>();
  final bad = <String, dynamic>{};
  if (!force) {
    for (final e in src) {
      if (check(l.code, e['en'] as String, have[e['k']]) == null) bad[e['k'] as String] = true;
    }
    if (bad.length == src.length) {
      stdout.writeln('[${l.code}] $part: tamam, atlandı');
      return;
    }
  }
  final todo = force ? src : src.where((e) => !bad.containsKey(e['k'])).toList();
  final result = <String, dynamic>{if (!force) ...have..removeWhere((k, v) => !bad.containsKey(k))};
  final chunks = chunk(todo, part == 'ui' ? 7000 : 6000);
  var ci = 0;
  for (final c in chunks) {
    ci++;
    var pending = c;
    for (var round = 0; round < 4 && pending.isNotEmpty; round++) {
      final feedback = round == 0 ? '' : '\nThe previous answer had problems for some keys; redo ONLY the keys given here and obey the rules (keep every {n} placeholder exactly; plural objects only with valid categories).';
      final user = 'Translate these entries (k = key, en = English source, ctx = where it is used). Return {"<k>": translation}.$feedback\n${jsonEncode([
            for (final e in pending) {'k': e['k'], 'en': e['en'], 'ctx': e['ctx']}
          ])}';
      Map<String, dynamic> got;
      try {
        got = parseJson(await translator.generate(sysTranslate(l, glossary), user, strongOnly: part != 'ui'));
      } catch (e) {
        stdout.writeln('  [${l.code}] $part parça $ci: $e (yeniden denenecek)');
        continue;
      }
      final next = <Map<String, dynamic>>[];
      for (final e in pending) {
        final v = got[e['k']];
        final err = v == null ? 'eksik' : check(l.code, e['en'] as String, v);
        if (err == null) {
          result[e['k'] as String] = v;
        } else {
          next.add(e);
        }
      }
      pending = next;
    }
    if (pending.isNotEmpty) stdout.writeln('  [${l.code}] $part parça $ci: ${pending.length} anahtar çevrilemedi');
    stdout.writeln('[${l.code}] $part: parça $ci/${chunks.length} (${result.length}/${src.length})');
  }
  final ordered = {for (final e in src) if (result.containsKey(e['k'])) e['k'] as String: result[e['k']]};
  file.createSync(recursive: true);
  file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(ordered));
  // Yeniden çevrilen dosyanın eski inceleme işareti geçersiz.
  final stale = File('$root/i18n/work/${l.code}/.reviewed_$part');
  if (stale.existsSync()) stale.deleteSync();
}

// ───────────── Mağaza metni ─────────────

const storeLimits = {'name': 30, 'subtitle': 30, 'keywords': 100, 'promotional_text': 170, 'description': 4000, 'release_notes': 4000};

List<String> storeProblems(Map<String, dynamic> m) {
  final p = <String>[];
  storeLimits.forEach((f, max) {
    final s = m[f];
    if (s is! String || s.trim().isEmpty) {
      p.add('"$f" eksik');
    } else if (s.runes.length > max) {
      p.add('"$f" ${s.runes.length} karakter (en fazla $max): kısalt');
    }
  });
  final kw = m['keywords'];
  if (kw is String) {
    final bytes = utf8.encode(kw).length;
    if (bytes > storeLimits['keywords']!) p.add('keywords: $bytes UTF-8 bytes (maximum 100)');
    if (kw.contains(', ')) p.add('keywords: virgülden sonra boşluk olmamalı');
    final w = kw.split(',').map((x) => x.trim().toLowerCase()).where((x) => x.isNotEmpty).toList();
    if (w.toSet().length != w.length) p.add('keywords: tekrar eden kelime var');
  }
  final caps = m['captions'];
  if (caps is! List || caps.length != 5 || caps.any((c) => c is! List || c.length != 2 || c.any((x) => x is! String || x.trim().isEmpty))) {
    p.add('captions: 5 adet [başlık, alt başlık] olmalı');
  } else {
    for (final c in caps.cast<List>()) {
      if ((c[0] as String).runes.length > 32) p.add('caption başlığı en fazla 32 karakter: ${c[0]}');
      if ((c[1] as String).runes.length > 48) p.add('caption alt başlığı en fazla 48 karakter: ${c[1]}');
    }
  }
  final d = m['description'];
  if (d is String && !d.contains('https://grkmcomert.github.io/rythmo/privacy.html')) p.add('description: gizlilik bağlantısı yok');
  return p;
}

Future<void> translateStore(L l, String loc, Map<String, dynamic> glossary, {required bool force}) async {
  final file = File('$root/i18n/work/${l.code}/store/$loc.json');
  if (file.existsSync() && !force) {
    try {
      if (storeProblems((jsonDecode(file.readAsStringSync()) as Map).cast<String, dynamic>()).isEmpty) {
        stdout.writeln('[${l.code}] mağaza $loc: tamam, atlandı');
        return;
      }
    } catch (_) {}
  }
  final en = File('$root/i18n/store/en-US.json').readAsStringSync();
  final guide = rules.contains('## App Store text (ASO)') ? rules.substring(rules.indexOf('## App Store text (ASO)')) : '';
  final sys = 'You are a native ${l.name} App Store localizer (ASO specialist) for the Rhythmo app. This is localization for the "$loc" market and for search, not literal translation.\n$guide\nGlossary (use these terms): ${jsonEncode(glossary)}\nReturn ONLY a JSON object with exactly the same fields as the English example.';
  var feedback = '';
  for (var round = 0; round < 5; round++) {
    final user = 'Localize this App Store listing for "$loc":\n$en$feedback';
    try {
      final m = parseJson(await translator.generate(sys, user));
      final p = storeProblems(m);
      if (p.isEmpty) {
        file.createSync(recursive: true);
        file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(m));
        stdout.writeln('[${l.code}] mağaza $loc: yazıldı');
        return;
      }
      feedback = '\n\nYour previous answer violated these rules, fix ALL of them and return the complete JSON again:\n- ${p.join('\n- ')}';
    } catch (e) {
      stdout.writeln('  [${l.code}] mağaza $loc: $e');
    }
  }
  stdout.writeln('[${l.code}] mağaza $loc: BAŞARISIZ');
}

// ───────────── İnceleme ─────────────

String sysReview(L l) => '''
You are an independent senior reviewer: a clinician-educator (ACLS instructor, emergency medicine) who is a native ${l.name} speaker and an experienced app localizer. You review a translation of the Rhythmo ECG learning game. Assume some entries contain errors.
Project rules (follow them):

$rules

For each entry compare the English source with the ${l.name} translation. Report ONLY entries that need a fix: changed or wrong numbers/units/doses/rates, wrong or imprecise clinical meaning, wrong drug name, shock vs no-shock, synchronized vs asynchronous, stable vs unstable, true/false statements whose truth value changed (ctx tells the correct answer), case-question options where the correct one is no longer clearly correct or a wrong one became correct, non-standard terminology for ${l.name} clinicians, inconsistent abbreviations, unnatural or calqued phrasing, broken placeholders {n}, wrong plural forms (categories for ${l.code}: ${pluralCats(l.code).join(', ')}).
OUTPUT: return ONLY a JSON object {"<k>": "<corrected translation string or plural object>"} for entries that need fixing, and {} if everything is fine. No commentary.
''';

Future<int> reviewPart(L l, String part) async {
  final file = File('$root/i18n/work/${l.code}/$part.json');
  if (!file.existsSync()) return 0;
  // Bu dosya zaten incelendiyse kıt kotayı yeniden harcama.
  final done = File('$root/i18n/work/${l.code}/.reviewed_$part');
  if (done.existsSync()) return 0;
  final tr = (jsonDecode(file.readAsStringSync()) as Map).cast<String, dynamic>();
  final src = readSource(part, code: l.code);
  var fixes = 0;
  final chunks = chunk(src, part == 'ui' ? 16000 : 11000);
  var ci = 0;
  for (final c in chunks) {
    ci++;
    final user = 'Review these entries. Return only corrections as {"<k>": corrected}.\n${jsonEncode([
          for (final e in c) {'k': e['k'], 'en': e['en'], 'ctx': e['ctx'], 'translation': tr[e['k']]}
        ])}';
    try {
      final got = parseJson(await reviewer.generate(sysReview(l), user, strongOnly: part != 'ui'));
      for (final e in c) {
        final k = e['k'] as String;
        if (!got.containsKey(k)) continue;
        final err = check(l.code, e['en'] as String, got[k]);
        if (err == null && jsonEncode(got[k]) != jsonEncode(tr[k])) {
          tr[k] = got[k];
          fixes++;
        }
      }
    } catch (e) {
      stdout.writeln('  [${l.code}] inceleme $part parça $ci: $e');
      return -1;
    }
    stdout.writeln('[${l.code}] inceleme $part: parça $ci/${chunks.length} (düzeltme: $fixes)');
  }
  final ordered = {for (final e in src) if (tr.containsKey(e['k'])) e['k'] as String: tr[e['k']]};
  file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(ordered));
  done.writeAsStringSync('$fixes\n');
  return fixes;
}

Future<void> reviewStore(L l) async {
  final dir = Directory('$root/i18n/work/${l.code}/store');
  if (!dir.existsSync()) return;
  final en = File('$root/i18n/store/en-US.json').readAsStringSync();
  for (final f in dir.listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) {
    final loc = f.uri.pathSegments.last.replaceAll('.json', '');
    final cur = f.readAsStringSync();
    final sys = 'You are a native ${l.name} App Store ASO specialist and marketing copywriter reviewing the "$loc" listing of Rhythmo (an ECG learning game). Fix errors, unnatural phrasing and weak keywords. '
        'Localize the name as Rhythmo followed by a natural equivalent of "Learn ECG by Playing". Keep all limits: name<=30 characters, subtitle<=30, keywords<=100 UTF-8 bytes including commas with no space after commas and no duplicates, promotional_text<=170, captions: 5 pairs [title<=32, subtitle<=48], both URLs unchanged. The tone must stress learning by playing and fun. '
        'Return ONLY the complete corrected JSON object with the same fields.';
    try {
      final m = parseJson(await reviewer.generate(sys, 'English source:\n$en\n\nCurrent $loc listing:\n$cur'));
      if (storeProblems(m).isEmpty) f.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(m));
    } catch (e) {
      stdout.writeln('  [${l.code}] mağaza incelemesi $loc: $e');
    }
  }
}

Future<bool> validate(String code) async {
  final r = await Process.run(Platform.resolvedExecutable, ['$root/tool/i18n_validate.dart', code]);
  final out = r.stdout.toString();
  final first = out.split('\n').firstWhere((x) => x.startsWith('['), orElse: () => '');
  stdout.writeln('  doğrulama: $first');
  return r.exitCode == 0;
}

// ───────────── Akış ─────────────

Future<void> doTranslate(L l, {required bool force}) async {
  final glossary = await makeGlossary(l);
  for (final p in parts) {
    await translatePart(l, p, glossary, force: force);
  }
  for (final loc in l.store) {
    await translateStore(l, loc, glossary, force: force);
  }
  await validate(l.code);
}

Future<void> doReview(L l) async {
  if (File('$root/i18n/work/${l.code}/REVIEWED').existsSync()) {
    stdout.writeln('[${l.code}] zaten incelendi');
    return;
  }
  var total = 0;
  var failed = false;
  for (final p in parts) {
    final n = await reviewPart(l, p);
    if (n < 0) {
      failed = true;
    } else {
      total += n;
    }
  }
  await reviewStore(l);
  final ok = await validate(l.code);
  if (ok && !failed) {
    File('$root/i18n/work/${l.code}/REVIEWED').writeAsStringSync('gemini-reviewed fixes=$total\n');
    stdout.writeln('[${l.code}] İNCELENDİ ($total düzeltme)');
  } else {
    stdout.writeln('[${l.code}] inceleme tamamlanamadı (doğrulama: $ok, hata: $failed)');
  }
}

void status() {
  for (final l in langs) {
    final dir = '$root/i18n/work/${l.code}';
    final have = parts.where((p) => File('$dir/$p.json').existsSync()).length;
    final store = Directory('$dir/store').existsSync() ? Directory('$dir/store').listSync().length : 0;
    final rev = File('$dir/REVIEWED').existsSync();
    stdout.writeln('${l.code.padRight(8)} dosya $have/3  mağaza $store/${l.store.length}  ${rev ? 'İNCELENDİ' : ''}');
  }
}

Future<void> pool<T>(List<T> items, int n, Future<void> Function(T) job) async {
  var i = 0;
  Future<void> worker() async {
    while (true) {
      final idx = i++;
      if (idx >= items.length) return;
      try {
        await job(items[idx]);
      } catch (e) {
        stdout.writeln('HATA: $e');
      }
    }
  }

  await Future.wait([for (var k = 0; k < n; k++) worker()]);
}

Future<void> main(List<String> args) async {
  root = File.fromUri(Platform.script).parent.parent.path;
  final cmd = args.isEmpty ? 'status' : args[0];
  if (cmd == 'status') {
    status();
    return;
  }
  final keysFile = Platform.environment['GEMINI_KEYS_FILE'];
  if (keysFile == null || !File(keysFile).existsSync()) {
    stderr.writeln('GEMINI_KEYS_FILE ayarlı değil (her satırda bir anahtar).');
    exit(2);
  }
  final keys = File(keysFile).readAsLinesSync().map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
  rules = File('$root/i18n/TRANSLATING.md').readAsStringSync();
  // Çevirmen ve inceleyici farklı model sırasıyla çalışır (bağımsızlık için); sonuncular yedektir.
  // GEMINI_MODELS="a,b,c" ile model sırası verilir (kota her model için ayrı sayıldığı için çok model = çok hız).
  // Çevirmen listeyi baştan, inceleyici sondan kullanır: farklı model ailesi, bağımsız ikinci göz.
  final env = (Platform.environment['GEMINI_MODELS'] ?? 'gemini-3.1-pro-preview,gemini-3.8-flash,gemini-3.7-flash,gemini-3.6-flash,gemini-3.5-flash,gemini-3-flash-preview,gemini-flash-latest')
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  translator = Gemini(keys, env)..thinking = 'low';
  // İnceleyici ikinci modelle başlar (çevirmenden farklı), sonra birinciye ve diğerlerine düşer.
  reviewer = Gemini(keys, env.length > 1 ? [env[1], env[0], ...env.skip(2)] : env)..thinking = 'medium';

  final sel = args.length > 1 ? args[1] : 'all';
  final force = args.contains('--force');
  final workers = int.tryParse(args.firstWhere((a) => a.startsWith('--workers='), orElse: () => '--workers=3').split('=')[1]) ?? 3;
  final chosen = (sel == 'all' ? langs : langs.where((l) => sel.split(',').contains(l.code)).toList()).toList()
    ..sort((a, b) => priority.indexOf(a.code).compareTo(priority.indexOf(b.code)));
  if (chosen.isEmpty) {
    stderr.writeln('Dil bulunamadı: $sel');
    exit(2);
  }
  stdout.writeln('$cmd: ${chosen.map((l) => l.code).join(', ')}  (anahtar: ${keys.length}, paralel: $workers)');
  if (cmd == 'translate') {
    await pool(chosen, workers, (l) => doTranslate(l, force: force));
  } else if (cmd == 'review') {
    await pool(chosen, workers, doReview);
  } else if (cmd == 'run') {
    // Her dil uçtan uca: çevir, sonra bağımsız incele. Biten dil hemen yayına hazır olur (REVIEWED).
    await pool(chosen, workers, (l) async {
      await doTranslate(l, force: force);
      await doReview(l);
    });
  } else {
    stderr.writeln('Bilinmeyen komut: $cmd');
    exit(2);
  }
  stdout.writeln('BİTTİ. Gemini çağrısı: ${translator.calls + reviewer.calls}, yeniden deneme: ${translator.retries + reviewer.retries}');
  status();
}
