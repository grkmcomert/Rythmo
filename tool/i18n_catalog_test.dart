// Çeviri kataloğunu üretir: uygulamadaki tüm kullanıcı metinlerini (İngilizce kaynak + Türkçe referans) toplar.
//   flutter test tool/i18n_catalog_test.dart
// Çıktı: i18n/catalog.json ve çevirmenler için parçalar: i18n/source/{ui,course,rhythms}.json
// Anahtar = keyOf(İngilizce metin). Metin değişirse anahtar değişir, eski çeviri kullanılmaz (İngilizceye düşer).
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/badges.dart';
import 'package:rythmo/course.dart';
import 'package:rythmo/game.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/rhythm_deep.dart';
import 'package:rythmo/rhythm_deep_en.dart';
import 'package:rythmo/rhythm_field_en.dart';
import 'package:rythmo/rhythms.dart';
import 'package:rythmo/rhythms_en.dart';

class Entry {
  Entry(this.en, this.tr, this.ctx, this.part);
  final String en, tr, ctx, part;
  Map<String, Object> toJson() => {'k': keyOf(en), 'en': en, 'tr': tr, 'ctx': ctx};
}

/// Dart dize sabitini çözer ('a' 'b' bitişik sabitler dahil). Ara değer ($x) varsa hata.
class Lit {
  Lit(this.s);
  final String s;

  int ws(int i) {
    while (i < s.length) {
      if (' \n\r\t'.contains(s[i])) {
        i++;
      } else if (s.startsWith('//', i)) {
        while (i < s.length && s[i] != '\n') {
          i++;
        }
      } else {
        break;
      }
    }
    return i;
  }

  /// [i] konumundaki sabit dizi; (değer, bitiş) döner ya da sabit değilse null.
  (String, int)? seq(int i) {
    i = ws(i);
    if (i >= s.length || (s[i] != "'" && s[i] != '"')) return null;
    final out = StringBuffer();
    while (i < s.length && (s[i] == "'" || s[i] == '"')) {
      final q = s[i];
      i++;
      while (s[i] != q) {
        final c = s[i];
        if (c == r'$') throw 'interpolation';
        if (c == '\\') {
          final n = s[i + 1];
          switch (n) {
            case 'n':
              out.write('\n');
              i += 2;
            case 't':
              out.write('\t');
              i += 2;
            case 'u':
              if (s[i + 2] == '{') {
                final e = s.indexOf('}', i);
                out.writeCharCode(int.parse(s.substring(i + 3, e), radix: 16));
                i = e + 1;
              } else {
                out.writeCharCode(int.parse(s.substring(i + 2, i + 6), radix: 16));
                i += 6;
              }
            default:
              out.write(n);
              i += 2;
          }
          continue;
        }
        out.write(c);
        i++;
      }
      i = ws(i + 1);
    }
    return (out.toString(), i);
  }
}

void main() {
  test('i18n kataloğu', () {
    final entries = <String, Entry>{};
    final problems = <String>[];
    void add(String en, String tr, String ctx, String part) {
      if (en.trim().isEmpty) return;
      entries.putIfAbsent(en, () => Entry(en, tr, ctx, part));
    }

    // 1) Kaynak kodda sabit t('tr', 'en') / tx('en') çağrıları.
    final files = Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart')).toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    final re = RegExp(r'(?<![A-Za-z0-9_.$])(t|tx)\(');
    for (final f in files) {
      final src = f.readAsStringSync();
      final name = f.uri.pathSegments.last;
      final part = name == 'course.dart' || name == 'teach.dart' || name == 'heart_cycle.dart' ? 'course' : (name.startsWith('rhythms') ? 'rhythms' : 'ui');
      for (final m in re.allMatches(src)) {
        final line = src.substring(0, m.start).split('\n').length;
        final p = Lit(src);
        try {
          final a = p.seq(m.end);
          if (a == null) continue; // değişkenli çağrı: veriden toplanır
          if (m.group(1) == 'tx') {
            add(a.$1, '', '$name:$line', part);
            continue;
          }
          var i = p.ws(a.$2);
          if (src[i] != ',') continue;
          final b = p.seq(i + 1);
          if (b == null) {
            problems.add('$name:$line ikinci argüman sabit değil');
            continue;
          }
          add(b.$1, a.$1, '$name:$line', part);
        } catch (e) {
          problems.add('$name:$line $e');
        }
      }
    }

    // 2) Veri listeleri (t(değişken, değişken) ile çevrilenler).
    for (final u in kUnits) {
      add(u.titleEn, u.title, 'course: unit title', 'course');
      add(u.subtitleEn, u.subtitle, 'course: unit subtitle', 'course');
      for (final l in u.allLessons) {
        add(l.titleEn, l.title, 'course: lesson title', 'course');
        add(l.blurbEn, l.blurb, 'course: lesson blurb', 'course');
      }
    }
    for (final l in kPractice) {
      add(l.titleEn, l.title, 'practice round title', 'ui');
      add(l.blurbEn, l.blurb, 'practice round description', 'ui');
    }
    for (final m in kMedals) {
      add(m.titleEn, m.titleTr, 'badge title', 'ui');
      add(m.descEn, m.descTr, 'badge description', 'ui');
    }
    for (final l in kLeagues) {
      add(l.en, l.tr, 'weekly league name', 'ui');
    }

    // 3) Ritim içeriği: İngilizce kaynak, Türkçe referans (aynı id).
    for (final r in enRhythms) {
      final tr = trRhythms.firstWhere((x) => x.id == r.id);
      final c = 'rhythm ${r.id}';
      add(r.name, tr.name, '$c: name', 'rhythms');
      add(r.group, tr.group, '$c: atlas group heading', 'rhythms');
      add(r.rate, tr.rate, '$c: rate', 'rhythms');
      add(r.regular, tr.regular, '$c: regularity', 'rhythms');
      add(r.pWave, tr.pWave, '$c: P wave', 'rhythms');
      add(r.pr, tr.pr, '$c: PR interval', 'rhythms');
      add(r.qrs, tr.qrs, '$c: QRS', 'rhythms');
      add(r.summary, tr.summary, '$c: summary', 'rhythms');
      add(r.clue, tr.clue, '$c: one-sentence clue', 'rhythms');
      for (var i = 0; i < r.tips.length; i++) {
        add(r.tips[i], i < tr.tips.length ? tr.tips[i] : '', '$c: recognition tip', 'rhythms');
      }
      add(r.clinic, tr.clinic, '$c: field management (treatment)', 'rhythms');
      add(r.trap, tr.trap, '$c: common mix-up', 'rhythms');
      final field = r.field!, fieldTr = tr.field!;
      add(field.key, fieldTr.key, '$c: clinical key point', 'rhythms');
      for (final (label, english, turkish) in [
        ('clinical action', field.steps, fieldTr.steps),
        ('clinical precaution', field.avoid, fieldTr.avoid),
      ]) {
        for (var i = 0; i < english.length; i++) {
          add(english[i], i < turkish.length ? turkish[i] : '', '$c: $label', 'rhythms');
        }
      }
      for (var i = 0; i < r.variants.length; i++) {
        final variant = r.variants[i], reference = tr.variants[i];
        add(variant.name, reference.name, '$c: variant name', 'rhythms');
        add(variant.note, reference.note, '$c: variant note', 'rhythms');
      }
      for (var i = 0; i < r.tf.length; i++) {
        add(r.tf[i].$1, i < tr.tf.length ? tr.tf[i].$1 : '', '$c: true/false statement (answer: ${r.tf[i].$2})', 'rhythms');
      }
      final s = r.scenario, st = tr.scenario;
      if (s != null) {
        add(s.prompt, st?.prompt ?? '', '$c: case question', 'rhythms');
        for (var i = 0; i < s.options.length; i++) {
          add(s.options[i], st != null && i < st.options.length ? st.options[i] : '', '$c: case option ${i == 0 ? '(CORRECT)' : '(wrong)'}', 'rhythms');
        }
        add(s.explain, st?.explain ?? '', '$c: case explanation', 'rhythms');
      }
      final deep = englishDeep[r.id]!;
      final reference = kDeep[r.id]!;
      add(deep.remember, reference.remember, '$c: recall clue', 'rhythms');
      add(deep.causesTitle, reference.causesTitle, '$c: causes heading', 'rhythms');
      for (final (name, english, turkish) in [
        ('mechanism', deep.how, reference.how),
        ('causes', deep.causes, reference.causes),
        ('patient presentation', deep.patient, reference.patient),
      ]) {
        for (var i = 0; i < english.length; i++) {
          add(english[i], i < turkish.length ? turkish[i] : '',
              '$c: $name', 'rhythms');
        }
      }
    }
    for (final MapEntry(:key, :value) in englishShockGuides.entries) {
      final reference = kShockGuides[key]!;
      add(value.rule, reference.rule, '$key: shock guide rule', 'rhythms');
      for (var i = 0; i < value.points.length; i++) {
        add(value.points[i], reference.points[i], '$key: shock guide', 'rhythms');
      }
    }

    // 4) iOS izin metni (InfoPlist.strings'e yazılır).
    add('Used to show you more relevant ads in the free version; the app works the same if you decline.',
        'Ücretsiz sürümde sana daha ilgili reklamlar göstermek için kullanılır; izin vermesen de uygulama aynen çalışır.', 'iOS tracking permission prompt (NSUserTrackingUsageDescription)', 'ui');

    // Anahtar çakışması olmamalı.
    final keys = <String, String>{};
    for (final e in entries.values) {
      final k = keyOf(e.en);
      if (keys.containsKey(k)) problems.add('anahtar çakışması: $k');
      keys[k] = e.en;
    }

    final all = entries.values.toList();
    const output = String.fromEnvironment('CATALOG_OUTPUT_DIR', defaultValue: 'i18n');
    Directory('$output/source').createSync(recursive: true);
    const enc = JsonEncoder.withIndent('  ');
    File('$output/catalog.json').writeAsStringSync(enc.convert([for (final e in all) e.toJson()..['part'] = e.part]));
    for (final part in ['ui', 'course', 'rhythms']) {
      File('$output/source/$part.json').writeAsStringSync(enc.convert([for (final e in all.where((e) => e.part == part)) e.toJson()]));
    }
    final words = all.fold<int>(0, (n, e) => n + e.en.split(RegExp(r'\s+')).length);
    // ignore: avoid_print
    print('entries: ${all.length} (ui ${all.where((e) => e.part == 'ui').length}, course ${all.where((e) => e.part == 'course').length}, rhythms ${all.where((e) => e.part == 'rhythms').length}), words: $words');
    for (final p in problems) {
      // ignore: avoid_print
      print('PROBLEM $p');
    }
    expect(problems, isEmpty);
  });
}
