// Çeviri ilerlemesi: dil başına geçerli çevrilmiş metin, inceleme ve mağaza durumu; toplam yüzdeler.
//   dart tool/ceviri_ilerleme.dart            (özet + dil tablosu)
//   dart tool/ceviri_ilerleme.dart --kisa     (yalnızca toplamlar)
import 'dart:convert';
import 'dart:io';
import 'gemini_translate.dart' show langs, parts, check, readSource, root, storeProblems;

void main(List<String> args) {
  root = File.fromUri(Platform.script).parent.parent.path;
  final short = args.contains('--kisa');
  final src = {for (final p in parts) p: readSource(p)};
  final perLang = src.values.fold<int>(0, (n, l) => n + l.length);

  var translated = 0, reviewed = 0, storesOk = 0, storesAll = 0, langsDone = 0, langsRev = 0, langsQa = 0;
  final rows = <String>[];
  for (final l in langs) {
    final dir = '$root/i18n/work/${l.code}';
    var tr = 0, rv = 0;
    final allRev = File('$dir/REVIEWED').existsSync();
    final qaChecked = File('$dir/QA_CHECKED').existsSync();
    for (final p in parts) {
      final f = File('$dir/$p.json');
      var ok = 0;
      if (f.existsSync()) {
        final m = (jsonDecode(f.readAsStringSync()) as Map).cast<String, dynamic>();
        for (final e in src[p]!) {
          if (check(l.code, e['en'] as String, m[e['k']]) == null) ok++;
        }
      }
      tr += ok;
      if (allRev) {
        rv += src[p]!.length;
      } else if (File('$dir/.reviewed_$p').existsSync()) {
        rv += ok;
      }
    }
    var so = 0;
    for (final loc in l.store) {
      final f = File('$dir/store/$loc.json');
      if (f.existsSync()) {
        try {
          if (storeProblems((jsonDecode(f.readAsStringSync()) as Map).cast<String, dynamic>()).isEmpty) so++;
        } catch (_) {}
      }
    }
    storesOk += so;
    storesAll += l.store.length;
    translated += tr;
    reviewed += rv;
    if (tr == perLang && so == l.store.length) langsDone++;
    if (allRev) langsRev++;
    if (qaChecked) langsQa++;
    final statuses = [if (qaChecked) 'KALİTE KONTROLÜ YAPILDI', if (allRev) 'YAYINA HAZIR'];
    rows.add('${l.code.padRight(8)} çevrilen ${tr.toString().padLeft(3)}/$perLang  incelenen ${rv.toString().padLeft(3)}  mağaza $so/${l.store.length}  ${statuses.join(' · ')}');
  }
  final all = perLang * langs.length;
  String pct(int a, int b) => (a * 100 / b).toStringAsFixed(1);
  if (!short) rows.forEach(stdout.writeln);
  stdout.writeln('---');
  stdout.writeln('Metin başına ${perLang} satır x ${langs.length} dil = $all satır (+ ${storesAll} mağaza listesi)');
  stdout.writeln('Çevrilmiş (geçerli): $translated / $all  = %${pct(translated, all)}   Kalan: ${all - translated} satır (%${pct(all - translated, all)})');
  stdout.writeln('İncelenmiş (yayına uygun): $reviewed / $all  = %${pct(reviewed, all)}');
  stdout.writeln('Mağaza metni tamam: $storesOk / $storesAll  = %${pct(storesOk, storesAll)}');
  stdout.writeln('Kalite kontrolü kaydedilen dil: $langsQa / ${langs.length}');
  stdout.writeln('Tam çevrilmiş dil: $langsDone / ${langs.length}   Yayına hazır dil: $langsRev (+ tr, en kaynak)');
}
