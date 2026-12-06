// Kota gerektirmeyen otomatik çeviri kontrolü: sayılar, kesik/çevrilmemiş metinler.
//   dart tool/ceviri_kontrol.dart            -> tüm diller, özet tablo
//   dart tool/ceviri_kontrol.dart de         -> tek dil, işaretlenen satırlar ayrıntılı
// Çıktı: i18n/work/<kod>/flags.json  {"rhythms": ["anahtar", ...], ...}
// İşaretlenen satırlar (ve tıbbi açıdan kritik satırlar) Gemini incelemesine gider; gerisi güvenle atlanır.
//
// Kontroller:
//  1) Sayı kümesi: kaynaktaki her sayı (doz, hız, süre, aralık) çeviride aynen bulunmalı. Hint/Arap/Tay rakamları ve
//     ondalık virgül normalleştirilir. Bu, "0,12 sn" -> "0,2 sn" gibi sessiz tıbbi hataları yakalar.
//  2) Çevrilmemiş: uzun metin İngilizceyle birebir aynı kalmış.
//  3) Kesik / şişmiş: uzunluk oranı olağandışı (yazı sistemine göre eşik).
import 'dart:convert';
import 'dart:io';
import 'gemini_translate.dart' show langs, parts, readSource, root;

int? digit(int r) {
  const starts = [0x0660, 0x06F0, 0x0966, 0x09E6, 0x0A66, 0x0AE6, 0x0B66, 0x0BE6, 0x0C66, 0x0CE6, 0x0D66, 0x0E50, 0xFF10];
  if (r >= 0x30 && r <= 0x39) return r - 0x30;
  for (final s in starts) {
    if (r >= s && r <= s + 9) return r - s;
  }
  return null;
}

String ascii(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    final d = digit(r);
    b.write(d != null ? String.fromCharCode(0x30 + d) : String.fromCharCode(r));
  }
  return b.toString();
}

List<String> numbers(String s) {
  final t = ascii(s.replaceAll(RegExp(r'\{\d+\}'), ' ')).replaceAll('٫', '.').replaceAll('٬', '');
  final out = <String>[];
  for (final m in RegExp(r'\d+(?:[.,]\d+)?').allMatches(t)) {
    final v = double.tryParse(m.group(0)!.replaceAll(',', '.'));
    if (v != null) out.add(v.toString());
  }
  out.sort();
  return out;
}

bool cjk(String code) => const {'ja', 'ko', 'zh-Hans', 'zh-Hant'}.contains(code);

List<String> texts(Object? v) => v is String ? [v] : (v is Map ? [for (final e in v.entries) if (e.key != '_n' && e.value is String) e.value as String] : <String>[]);

void main(List<String> args) {
  root = File.fromUri(Platform.script).parent.parent.path;
  final only = args.isEmpty ? null : args[0];
  final src = {for (final p in parts) p: readSource(p)};
  var flaggedAll = 0, checkedAll = 0;
  final rows = <String>[];
  for (final l in langs) {
    if (only != null && l.code != only) continue;
    final flags = <String, List<String>>{};
    var flagged = 0, checked = 0;
    for (final p in parts) {
      final f = File('$root/i18n/work/${l.code}/$p.json');
      if (!f.existsSync()) continue;
      final m = (jsonDecode(f.readAsStringSync()) as Map).cast<String, dynamic>();
      final bad = <String>[];
      for (final e in src[p]!) {
        final k = e['k'] as String, en = e['en'] as String;
        final forms = texts(m[k]);
        if (forms.isEmpty) continue;
        checked++;
        final want = numbers(en);
        final reasons = <String>[];
        // Çoğul biçimlerde "one" sayıyı yazıyla verebilir: diğer biçimler sayıları içermeli.
        final strict = m[k] is Map ? [for (final e2 in (m[k] as Map).entries) if (e2.key != 'one' && e2.key != 'zero' && e2.key != 'two' && e2.value is String) e2.value as String] : forms;
        for (final s in strict.isEmpty ? forms : strict) {
          final got = numbers(s);
          if (jsonEncode(got) != jsonEncode(want)) {
            reasons.add('sayı: kaynak $want, çeviri $got');
            break;
          }
        }
        final s0 = forms.first;
        if (en.length > 14 && RegExp(r'[A-Za-z]{4}').hasMatch(en) && s0.trim().toLowerCase() == en.trim().toLowerCase() && !en.contains('Rhythmo')) {
          reasons.add('çevrilmemiş olabilir');
        }
        final ratio = s0.length / en.length;
        final lo = cjk(l.code) ? 0.12 : 0.3, hi = 4.0;
        if (en.length > 25 && (ratio < lo || ratio > hi)) reasons.add('uzunluk oranı ${ratio.toStringAsFixed(2)}');
        if (reasons.isNotEmpty) {
          bad.add(k);
          if (only != null) stdout.writeln('[$p] $k  ${reasons.join('; ')}\n   EN: ${en.length > 90 ? '${en.substring(0, 90)}…' : en}\n   ${l.code}: ${s0.length > 90 ? '${s0.substring(0, 90)}…' : s0}');
        }
      }
      if (bad.isNotEmpty) flags[p] = bad;
      flagged += bad.length;
    }
    if (checked == 0) continue;
    File('$root/i18n/work/${l.code}/flags.json').writeAsStringSync(const JsonEncoder.withIndent('  ').convert(flags));
    flaggedAll += flagged;
    checkedAll += checked;
    rows.add('${l.code.padRight(8)} kontrol $checked  işaretli $flagged');
  }
  if (only == null) rows.forEach(stdout.writeln);
  stdout.writeln('--- toplam kontrol: $checkedAll  işaretli: $flaggedAll (%${checkedAll == 0 ? 0 : (flaggedAll * 100 / checkedAll).toStringAsFixed(1)})');
}
