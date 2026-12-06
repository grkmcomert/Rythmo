// ChatGPT ile çeviri: parçalar, talimat, doğrulama ve yerleştirme (API anahtarı gerekmez).
//   dart tool/chatgpt_kit.dart prepare [--size=9000]       -> talimatlar + parça listesi (i18n/chatgpt/)
//   dart tool/chatgpt_kit.dart count <kod> <ceviri|kontrol>
//   dart tool/chatgpt_kit.dart prompt <kod> <mod> <n> <çıktı.txt>   -> n. parçanın ChatGPT'ye yapıştırılacak metni
//   dart tool/chatgpt_kit.dart accept <kod> <mod> <n> <yanıt.txt> <mesaj.txt>
//        yanıtı doğrular; hata varsa mesaj.txt'ye ChatGPT'ye gönderilecek düzeltme isteğini yazar (çıkış kodu 1)
//   dart tool/chatgpt_kit.dart done <kod> <mod> <n>         -> yes/no
//   dart tool/chatgpt_kit.dart merge <kod> <mod>            -> kabul edilen parçaları i18n/work/<kod>/ altına yerleştirir
//   dart tool/chatgpt_kit.dart durum                        -> her dilin ilerlemesi
// Akış: tool/chatgpt_loop.ps1 bunları otomatik çağırır (panoyu izler).
import 'dart:convert';
import 'dart:io';
import 'gemini_translate.dart' show L, langs, parts, check, parseJson, storeProblems, chunk, readSource, root, pluralCats, glossaryTerms;

const _enc = JsonEncoder.withIndent('  ');

String get kitDir => '$root/i18n/chatgpt';
File get manifestFile => File('$kitDir/manifest.json');

L lang(String code) => langs.firstWhere((l) => l.code == code, orElse: () => throw 'Bilinmeyen dil: $code');

List<Map<String, dynamic>> manifest() => (jsonDecode(manifestFile.readAsStringSync()) as List).cast<Map<String, dynamic>>();

Map<String, Map<String, dynamic>> allSource({String? code}) {
  final m = <String, Map<String, dynamic>>{};
  for (final p in parts) {
    for (final e in readSource(p, code: code)) {
      m[e['k'] as String] = {...e, 'part': p};
    }
  }
  return m;
}

String two(int n) => n.toString().padLeft(2, '0');

/// n. parçanın dosya adı (uzantısız): ceviri_03, kontrol_03 ya da store_<yerel>.
String chunkName(String code, String mode, int n) {
  final m = manifest();
  if (n <= m.length) return '${mode}_${two(n)}';
  return 'store_${lang(code).store[n - m.length - 1]}';
}

int total(String code, String mode) => manifest().length + (mode == 'ceviri' ? lang(code).store.length : 0);

File gelenFile(String code, String name) => File('$kitDir/gelen/$code/$name.json');

String rulesText() {
  final t = File('$root/i18n/TRANSLATING.md').readAsStringSync();
  final a = t.indexOf('## Format rules');
  final b = t.indexOf('## Glossary');
  return t.substring(a, b).trim();
}

String asoText() {
  final t = File('$root/i18n/TRANSLATING.md').readAsStringSync();
  return t.substring(t.indexOf('## App Store text (ASO)')).trim();
}

// ───────────── Talimatlar (ChatGPT sohbetine bir kez yapıştırılır) ─────────────

String instructionTranslate() => '''
ROLE AND CONTEXT
You are a senior medical translator and software localizer, native-level in the target language that I will name in every message.

The app is "Rhythmo": a HEALTH and MEDICAL EDUCATION app that teaches ECG (EKG) rhythm recognition to nursing students, medical students, paramedics and emergency staff, in a fun game format. It contains clinical content (rhythm criteria, drugs, shocks, pacing, resuscitation steps), quiz questions and game text.

THIS IS A HEALTH APP. A wrong word, number or term can teach a dangerous clinical mistake. The translations must be FLAWLESS: medically exact, natural, and consistent. Quality matters far more than speed. Think carefully before answering. If you are unsure about a clinical term, use the term used in your language's official resuscitation guidelines (ERC/AHA translations) and medical education, never a literal word-for-word invention.

HOW THIS CONVERSATION WORKS
- I will send messages like:  LANGUAGE: ... / CHUNK: n/N / a JSON array of entries {k, en, ctx}.
  k = key, en = English source text, ctx = where the text is used (helps you understand it).
- Translate every entry from English into the target language.
- Reply with ONLY ONE JSON object, no markdown, no explanation: {"<k>": "<translation>", ...} containing exactly the keys I sent.
- Keep terminology and the tone of address consistent across all messages in this chat (it is one project).
- If I send you a list of problems, reply again with ONLY a JSON object for the keys listed.

${rulesText()}

Glossary: before you start, remember the standard clinical term in the target language for these items and use them consistently:
${glossaryTerms.join('; ')}.
''';

String instructionReview() => '''
ROLE AND CONTEXT
You are an independent senior reviewer: a clinician-educator (ACLS instructor, emergency medicine) who is a native speaker of the target language that I will name in every message, and an experienced app localizer.

The app is "Rhythmo": a HEALTH and MEDICAL EDUCATION app that teaches ECG (EKG) rhythm recognition to nursing students, medical students, paramedics and emergency staff, in a fun game format. Someone else translated it from English. Your job is to find and fix EVERY error. Assume some entries contain errors.

THIS IS A HEALTH APP. A wrong word, number or term can teach a dangerous clinical mistake. Be strict. Think carefully.

HOW THIS CONVERSATION WORKS
- I will send messages like:  LANGUAGE: ... / REVIEW CHUNK: n/N / a JSON array of entries {k, en, ctx, translation}.
- Compare "en" (source) with "translation". Report ONLY entries that need a fix: changed or wrong numbers/units/doses/rates, wrong or imprecise clinical meaning, wrong drug name, shock vs no-shock, synchronized vs asynchronous, stable vs unstable, true/false statements whose truth value changed (ctx tells the correct answer), quiz options where the correct one is no longer clearly correct or a wrong one became correct, non-standard terminology for clinicians in that language (compare with its resuscitation-guideline wording), inconsistent abbreviations, unnatural or calqued phrasing, broken {n} placeholders, wrong plural forms.
- Reply with ONLY ONE JSON object, no markdown, no explanation: {"<k>": "<corrected translation>"} for entries that need fixing, and {} if everything is fine.

${rulesText()}
''';

// ───────────── Parça metinleri ─────────────

String chunkPrompt(String code, String mode, int n, {bool template = false}) {
  final l = lang(code);
  final m = manifest();
  final N = total(code, mode);
  if (n > m.length) {
    final loc = template ? '<MARKET, e.g. de-DE>' : l.store[n - m.length - 1];
    final en = File('$root/i18n/store/en-US.json').readAsStringSync();
    return 'LANGUAGE: ${l.name} (code "${l.code}")\nCHUNK: $n/$N  (APP STORE LISTING for the "$loc" market)\n\n'
        'Localize the App Store listing below for the "$loc" market. This is localization for search and marketing, NOT literal translation. '
        'Reply with ONLY one JSON object with exactly the same fields as the English example. Follow these rules exactly:\n\n${asoText()}\n\n'
        'English listing (JSON):\n$en\n';
  }
  final src = allSource();
  final keys = (m[n - 1]['keys'] as List).cast<String>();
  if (mode == 'ceviri') {
    final entries = [for (final k in keys) {'k': k, 'en': src[k]!['en'], 'ctx': src[k]!['ctx']}];
    return 'LANGUAGE: ${l.name} (code "${l.code}")\nCHUNK: $n/$N\n'
        '${template ? 'Use the CLDR plural categories of the target language (for example one/other; one/few/many/other for Slavic languages; zero/one/two/few/many/other for Arabic)' : 'Plural categories needed for this language: ${pluralCats(l.code).join(', ')}'} (use a plural object only when the sentence has a number placeholder like {0} and the language needs different forms).\n'
        'Translate every entry. Reply with ONLY one JSON object {"<k>": "<translation>"} containing exactly these ${keys.length} keys. Keep every {0}, {1} placeholder.\n\n'
        '${jsonEncode(entries)}\n';
  }
  final part = m[n - 1]['part'] as String;
  final tr = (jsonDecode(File('$root/i18n/work/${l.code}/$part.json').readAsStringSync()) as Map).cast<String, dynamic>();
  final entries = [for (final k in keys) {'k': k, 'en': src[k]!['en'], 'ctx': src[k]!['ctx'], 'translation': tr[k]}];
  return 'LANGUAGE: ${l.name} (code "${l.code}")\nREVIEW CHUNK: $n/$N\n'
      'Review these ${keys.length} entries. Reply with ONLY one JSON object {"<k>": "<corrected translation>"} for entries that need a fix, or {} if all are correct.\n\n'
      '${jsonEncode(entries)}\n';
}

// ───────────── Yanıt doğrulama ─────────────

void writeMsg(String path, String text) => File(path).writeAsStringSync(text);

int accept(String code, String mode, int n, String replyPath, String msgPath) {
  final raw = File(replyPath).readAsStringSync();
  Map<String, dynamic> j;
  try {
    j = parseJson(raw);
  } catch (e) {
    writeMsg(msgPath, 'Your last reply was not a single valid JSON object. Reply again with ONLY the JSON object (no markdown, no commentary) for the same chunk.');
    return 1;
  }
  final m = manifest();
  final problems = <String>[];
  final name = chunkName(code, mode, n);
  if (n > m.length) {
    problems.addAll(storeProblems(j));
    if (problems.isNotEmpty) {
      writeMsg(msgPath, 'The listing violates these rules. Fix ALL of them and reply again with the COMPLETE corrected JSON object only:\n- ${problems.join('\n- ')}');
      return 1;
    }
  } else {
    final src = allSource();
    final keys = (m[n - 1]['keys'] as List).cast<String>();
    if (mode == 'ceviri') {
      for (final k in keys) {
        final v = j[k];
        if (v == null) {
          problems.add('$k: missing');
        } else {
          final err = check(code, src[k]!['en'] as String, v);
          if (err != null) problems.add('$k: $err');
        }
      }
    } else {
      for (final e in j.entries) {
        if (!keys.contains(e.key)) {
          problems.add('${e.key}: unknown key (not in this chunk)');
          continue;
        }
        final err = check(code, src[e.key]!['en'] as String, e.value);
        if (err != null) problems.add('${e.key}: $err');
      }
    }
    if (problems.isNotEmpty) {
      writeMsg(msgPath, 'These entries have problems. Reply again with ONLY a JSON object that contains corrected values for exactly these keys:\n- ${problems.join('\n- ')}\n\nRules: keep every {0}, {1} placeholder exactly as in the English source; plural objects only with valid categories; no empty values.');
      return 1;
    }
  }
  final f = gelenFile(code, name)..createSync(recursive: true);
  f.writeAsStringSync(_enc.convert(j));
  return 0;
}

// ───────────── Yerleştirme ─────────────

int merge(String code, String mode) {
  final l = lang(code);
  final m = manifest();
  final chunkKeys = {for (final chunk in m) ...(chunk['keys'] as List).cast<String>()};
  final src = allSource(code: code);
  if (chunkKeys.length != src.length || !chunkKeys.containsAll(src.keys)) {
    stderr.writeln('Parça listesi $code için güncel çeviri kataloğuyla eşleşmiyor. i18n/TRANSLATING.md dosyasına bak.');
    return 1;
  }
  final missing = <int>[];
  for (var n = 1; n <= total(code, mode); n++) {
    if (!gelenFile(code, chunkName(code, mode, n)).existsSync()) missing.add(n);
  }
  if (missing.isNotEmpty) {
    stdout.writeln('Eksik parçalar: ${missing.join(', ')}. Önce hepsini tamamla.');
    return 1;
  }
  final dir = Directory('$root/i18n/work/${l.code}')..createSync(recursive: true);
  if (mode == 'ceviri') {
    final byPart = {for (final p in parts) p: <String, dynamic>{}};
    for (var n = 1; n <= m.length; n++) {
      final j = (jsonDecode(gelenFile(code, chunkName(code, mode, n)).readAsStringSync()) as Map).cast<String, dynamic>();
      final part = m[n - 1]['part'] as String;
      for (final k in (m[n - 1]['keys'] as List).cast<String>()) {
        byPart[part]![k] = j[k];
      }
    }
    for (final p in parts) {
      final ordered = {for (final e in readSource(p, code: code)) e['k'] as String: byPart[p]![e['k']]};
      File('${dir.path}/$p.json').writeAsStringSync(_enc.convert(ordered));
      final stale = File('${dir.path}/.reviewed_$p');
      if (stale.existsSync()) stale.deleteSync();
    }
    for (final loc in l.store) {
      File('${dir.path}/store/$loc.json')
        ..createSync(recursive: true)
        ..writeAsStringSync(File(gelenFile(code, 'store_$loc').path).readAsStringSync());
    }
    final rev = File('${dir.path}/REVIEWED');
    if (rev.existsSync()) rev.deleteSync();
    File('${dir.path}/CHATGPT').writeAsStringSync('chatgpt-translated\n');
    stdout.writeln('Çeviri yerleştirildi: i18n/work/${l.code}/ (ui, course, rhythms, store). Şimdi kontrol turunu yap: -Mode kontrol');
    return 0;
  }
  // kontrol: düzeltmeleri uygula.
  var fixes = 0;
  final tr = <String, Map<String, dynamic>>{
    for (final p in parts) p: (jsonDecode(File('${dir.path}/$p.json').readAsStringSync()) as Map).cast<String, dynamic>(),
  };
  for (var n = 1; n <= m.length; n++) {
    final j = (jsonDecode(gelenFile(code, chunkName(code, mode, n)).readAsStringSync()) as Map).cast<String, dynamic>();
    final part = m[n - 1]['part'] as String;
    for (final e in j.entries) {
      if (check(code, src[e.key]!['en'] as String, e.value) == null && jsonEncode(tr[part]![e.key]) != jsonEncode(e.value)) {
        tr[part]![e.key] = e.value;
        fixes++;
      }
    }
  }
  for (final p in parts) {
    final ordered = {for (final e in readSource(p, code: code)) e['k'] as String: tr[p]![e['k']]};
    File('${dir.path}/$p.json').writeAsStringSync(_enc.convert(ordered));
    File('${dir.path}/.reviewed_$p').writeAsStringSync('chatgpt\n');
  }
  File('${dir.path}/REVIEWED').writeAsStringSync('chatgpt-reviewed fixes=$fixes\n');
  stdout.writeln('Kontrol uygulandı: $fixes düzeltme. ${l.code} yayına hazır (REVIEWED). Sonra: dart tool/i18n_apply.dart');
  return 0;
}

/// Dile bağımsız, yapıştırmaya hazır parça dosyaları: i18n/gemini/parcalar/.
void sablon() {
  final dir = Directory('$root/i18n/gemini/parcalar')..createSync(recursive: true);
  for (final f in dir.listSync().whereType<File>()) {
    f.deleteSync();
  }
  final m = manifest();
  for (var n = 1; n <= m.length; n++) {
    File('${dir.path}/uygulama_${two(n)}_${m[n - 1]['part']}.txt').writeAsStringSync(chunkPrompt('nb', 'ceviri', n, template: true));
  }
  File('${dir.path}/magaza_metni.txt').writeAsStringSync(chunkPrompt('nb', 'ceviri', m.length + 1, template: true));
  stdout.writeln('${m.length} uygulama parçası + 1 mağaza metni yazıldı: i18n/gemini/parcalar/');
}

/// gelen/<kod>/ içindeki dosyaları doğrular (elle kaydedilmiş yanıtlar için); sorunluysa .fix.txt yazar.
int validateAll(String code, String mode) {
  var bad = 0;
  final missing = <int>[];
  for (var n = 1; n <= total(code, mode); n++) {
    final f = gelenFile(code, chunkName(code, mode, n));
    if (!f.existsSync()) {
      missing.add(n);
      continue;
    }
    final fix = File('${f.path}.fix.txt');
    if (accept(code, mode, n, f.path, fix.path) != 0) {
      bad++;
      stdout.writeln('Parça $n sorunlu. Gemini' 'ye gönderilecek düzeltme isteği: ${fix.path}');
    } else if (fix.existsSync()) {
      fix.deleteSync();
    }
  }
  stdout.writeln('Eksik parçalar: ${missing.isEmpty ? "yok" : missing.join(", ")}  Sorunlu: $bad');
  return (bad > 0 || missing.isNotEmpty) ? 1 : 0;
}

void durum() {
  for (final l in langs) {
    int c(String mode) => Directory('$kitDir/gelen/${l.code}').existsSync()
        ? Directory('$kitDir/gelen/${l.code}').listSync().whereType<File>().where((f) => f.uri.pathSegments.last.startsWith('${mode}_')).length
        : 0;
    final rev = File('$root/i18n/work/${l.code}/REVIEWED').existsSync();
    stdout.writeln('${l.code.padRight(8)} çeviri ${c('ceviri')}  mağaza ${c('store')}  kontrol ${c('kontrol')}  ${rev ? 'İNCELENDİ' : ''}');
  }
}

int _run(List<String> args) {
  root = File.fromUri(Platform.script).parent.parent.path;
  if (args.isEmpty) {
    stderr.writeln('Komut yok. Üst kısımdaki açıklamaya bak.');
    return 2;
  }
  try {
    switch (args[0]) {
      case 'prepare':
        final size = int.tryParse(args.firstWhere((a) => a.startsWith('--size='), orElse: () => '--size=9000').split('=')[1]) ?? 9000;
        final chunks = <Map<String, dynamic>>[];
        for (final p in parts) {
          for (final c in chunk(readSource(p), size)) {
            chunks.add({'part': p, 'keys': [for (final e in c) e['k']]});
          }
        }
        Directory(kitDir).createSync(recursive: true);
        manifestFile.writeAsStringSync(_enc.convert(chunks));
        File('$kitDir/talimat_ceviri.txt').writeAsStringSync(instructionTranslate());
        File('$kitDir/talimat_kontrol.txt').writeAsStringSync(instructionReview());
        stdout.writeln('Parça sayısı: ${chunks.length} (+ dil başına mağaza metni). Talimatlar: i18n/chatgpt/talimat_ceviri.txt, talimat_kontrol.txt');
      case 'count':
        stdout.writeln(total(args[1], args[2]));
      case 'prompt':
        File(args[4]).writeAsStringSync(chunkPrompt(args[1], args[2], int.parse(args[3])));
      case 'accept':
        return accept(args[1], args[2], int.parse(args[3]), args[4], args[5]);
      case 'done':
        stdout.writeln(gelenFile(args[1], chunkName(args[1], args[2], int.parse(args[3]))).existsSync() ? 'yes' : 'no');
      case 'merge':
        return merge(args[1], args[2]);
      case 'durum':
        durum();
      case 'sablon':
        sablon();
      case 'validate':
        return validateAll(args[1], args[2]);
      default:
        stderr.writeln('Bilinmeyen komut: ${args[0]}');
        return 2;
    }
  } catch (e) {
    stderr.writeln('HATA: $e');
    return 2;
  }
  return 0;
}

Future<void> main(List<String> args) async {
  final code = _run(args);
  await stdout.flush();
  await stderr.flush();
  exit(code);
}
