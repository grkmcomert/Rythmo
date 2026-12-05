// Bir dilin çeviri dosyalarını doğrular (yalnızca dart:io, Flutter gerekmez):
//   dart tool/i18n_validate.dart de          -> i18n/work/de/*.json
//   dart tool/i18n_validate.dart de --final  -> assets/i18n/de.json
// Hata varsa çıkış kodu 1. Uyarılar (İngilizceyle birebir aynı kalan metinler) bilgi amaçlıdır.
import 'dart:convert';
import 'dart:io';

import '../lib/expanded_locale_codes.dart';

const storeLimits = {'name': 30, 'subtitle': 30, 'keywords': 100, 'promotional_text': 170, 'description': 4000, 'release_notes': 4000};
const pluralCats = {'zero', 'one', 'two', 'few', 'many', 'other', '_n'};

Set<String> placeholders(String s) => RegExp(r'\{\d+\}').allMatches(s).map((m) => m[0]!).toSet();

void main(List<String> args) {
  final root = File.fromUri(Platform.script).parent.parent.path;
  final code = args.first;
  final finalMode = args.contains('--final');
  final errors = <String>[];
  final warnings = <String>[];

  final expanded = kExpandedLocaleCodes.contains(code)
      ? (jsonDecode(File('$root/i18n/rework_catalog.json').readAsStringSync()) as List)
          .cast<Map<String, dynamic>>()
      : null;
  final translations = <String, Object?>{};
  final sources = <Map<String, dynamic>>[];
  for (final part in ['ui', 'course', 'rhythms']) {
    final src = expanded?.where((entry) => entry['part'] == part).toList() ??
        (jsonDecode(File('$root/i18n/source/$part.json').readAsStringSync()) as List).cast<Map<String, dynamic>>();
    sources.addAll(src);
    if (!finalMode) {
      final f = File('$root/i18n/work/$code/$part.json');
      if (!f.existsSync()) {
        errors.add('eksik dosya: i18n/work/$code/$part.json');
        continue;
      }
      try {
        final m = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
        final known = src.map((e) => e['k']).toSet();
        for (final k in m.keys) {
          if (!known.contains(k)) errors.add('$part.json: bilinmeyen anahtar $k');
        }
        translations.addAll(m);
      } catch (e) {
        errors.add('$part.json geçersiz JSON: $e');
      }
    }
  }
  if (finalMode) {
    translations.addAll(jsonDecode(File('$root/assets/i18n/$code.json').readAsStringSync()) as Map<String, dynamic>);
  }

  for (final e in sources) {
    final k = e['k'] as String, en = e['en'] as String;
    final v = translations[k];
    final want = placeholders(en);
    if (v == null) {
      errors.add('eksik çeviri $k: ${en.length > 60 ? '${en.substring(0, 60)}…' : en}');
      continue;
    }
    final forms = <String, String>{};
    if (v is String) {
      forms['-'] = v;
    } else if (v is Map) {
      if (!v.containsKey('other')) errors.add('$k: çoğul biçimde "other" yok');
      for (final c in v.keys) {
        if (!pluralCats.contains(c)) errors.add('$k: geçersiz çoğul kategorisi "$c"');
        if (c != '_n') {
          if (v[c] is! String) {
            errors.add('$k: çoğul biçim "$c" metin değil');
          } else {
            forms[c as String] = v[c] as String;
          }
        }
      }
      if (want.isEmpty) errors.add('$k: yer tutucusu olmayan metinde çoğul biçim kullanılmış');
    } else {
      errors.add('$k: değer metin ya da çoğul nesnesi olmalı');
      continue;
    }
    for (final f in forms.entries) {
      final s = f.value;
      if (s.trim().isEmpty) errors.add('$k: boş çeviri');
      final got = placeholders(s);
      if (got.difference(want).isNotEmpty) errors.add('$k: kaynakta olmayan yer tutucu ${got.difference(want)} -> $s');
      // Çoğul biçimlerde "one" sayıyı yazıyla verebilir; diğer her biçimde tüm yer tutucular şart.
      final missing = want.difference(got);
      if (missing.isNotEmpty && !(f.key == 'one' || f.key == 'zero' || f.key == 'two')) errors.add('$k: eksik yer tutucu $missing -> $s');
      if (s.contains('�')) errors.add('$k: bozuk karakter (U+FFFD)');
      final nl = '\n'.allMatches(en).length;
      if ('\n'.allMatches(s).length != nl) warnings.add('$k: satır sonu sayısı kaynaktan farklı');
    }
    if (v is String && v == en && en.length > 12 && RegExp(r'[a-z]{4}').hasMatch(en)) {
      warnings.add('$k: İngilizceyle birebir aynı: ${en.length > 50 ? '${en.substring(0, 50)}…' : en}');
    }
  }

  // Mağaza metinleri.
  if (!finalMode) {
    final dir = Directory('$root/i18n/work/$code/store');
    final files = dir.existsSync() ? dir.listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList() : <File>[];
    if (files.isEmpty) errors.add('mağaza metni yok: i18n/work/$code/store/<yerel>.json');
    for (final f in files) {
      final n = f.uri.pathSegments.last;
      try {
        final m = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
        storeLimits.forEach((field, max) {
          final s = m[field];
          if (s is! String || s.trim().isEmpty) {
            errors.add('$n: "$field" eksik');
          } else if (s.runes.length > max) {
            errors.add('$n: "$field" ${s.runes.length} karakter (en fazla $max)');
          }
        });
        final kw = m['keywords'];
        if (kw is String) {
          final bytes = utf8.encode(kw).length;
          if (bytes > storeLimits['keywords']!) errors.add('$n: anahtar kelimeler $bytes UTF-8 bayt (en fazla 100)');
          if (kw.contains(', ')) errors.add('$n: anahtar kelimelerde virgülden sonra boşluk olmamalı');
          final words = kw.split(',').map((w) => w.trim().toLowerCase()).where((w) => w.isNotEmpty).toList();
          if (words.toSet().length != words.length) errors.add('$n: tekrarlanan anahtar kelime');
        }
        final caps = m['captions'];
        if (caps is! List || caps.length != 5 || caps.any((c) => c is! List || c.length != 2 || c.any((x) => x is! String || x.trim().isEmpty))) {
          errors.add('$n: "captions" 5 adet [başlık, alt başlık] çifti olmalı');
        } else {
          for (final c in caps.cast<List>()) {
            if ((c[0] as String).runes.length > 32) errors.add('$n: görsel başlığı çok uzun (en fazla 32): ${c[0]}');
            if ((c[1] as String).runes.length > 48) errors.add('$n: görsel alt başlığı çok uzun (en fazla 48): ${c[1]}');
          }
        }
        final desc = m['description'];
        if (desc is String && !desc.contains('https://grkmcomert.github.io/rythmo/privacy.html')) errors.add('$n: açıklamada gizlilik politikası bağlantısı yok');
      } catch (e) {
        errors.add('$n geçersiz JSON: $e');
      }
    }
  }

  stdout.writeln('[$code] ${sources.length} kaynak metin, ${errors.length} hata, ${warnings.length} uyarı');
  for (final e in errors.take(80)) {
    stdout.writeln('HATA  $e');
  }
  if (errors.length > 80) stdout.writeln('... ve ${errors.length - 80} hata daha');
  for (final w in warnings.take(30)) {
    stdout.writeln('uyarı $w');
  }
  exit(errors.isEmpty ? 0 : 1);
}
