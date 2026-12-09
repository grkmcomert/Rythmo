import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/course.dart';
import 'package:rythmo/expanded_locale_codes.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/l10n_ready.dart';
import 'package:rythmo/rhythm_deep.dart';
import 'package:rythmo/rhythms.dart';
import 'package:rythmo/rhythms_en.dart';
import 'package:rythmo/sources.dart';
import 'package:rythmo/state.dart';

void main() {
  setUp(() {
    Lang.i.code = 'tr';
    Progress.i.pro = false;
    Progress.i.stars.clear();
  });
  tearDown(() => Lang.i.code = 'en');

  group('Derinleştirilmiş ders içeriği', () {
    test('Her Türkçe ritmin nasıl oluşur, neden olur ve hastada ne görülür içeriği var', () {
      expect(kDeep.keys.toSet(), trRhythms.map((r) => r.id).toSet());
      for (final e in kDeep.entries) {
        final d = e.value;
        expect(d.how.length, greaterThanOrEqualTo(2), reason: e.key);
        expect(d.remember.trim(), isNotEmpty, reason: e.key);
        expect(d.causes.length, greaterThanOrEqualTo(2), reason: e.key);
        expect(d.patient.length, greaterThanOrEqualTo(3), reason: e.key);
        for (final s in [...d.how, d.remember, ...d.causes, ...d.patient]) {
          expect(s.trim(), isNotEmpty, reason: e.key);
          expect(s.contains("'"), isFalse, reason: '${e.key}: düz kesme işareti yerine ’ kullan: $s');
        }
      }
    });

    test('Şok ve pacing bilgisi saha notuyla çelişmez', () {
      for (final r in trRhythms) {
        final text = kDeep[r.id]!.patient.join(' ');
        final shock = r.field!.shock;
        // Şok verilmeyen ritimlerde derin içerik "şok verilir" dememeli.
        if (shock == 'none') expect(text.contains('asenkron şok'), isFalse, reason: r.id);
        // Şoklanabilir ritimlerde asenkron şok anılmalı (nabızsız ya da kararsız).
        if (r.id == 'vf') expect(text, contains('asenkron şok'), reason: r.id);
      }
    });

    for (final pro in [false, true]) {
      test('Ritim dersinde yeni sayfalar var ve grup yapısı korunur (pro: $pro)', () {
        Progress.i.pro = pro;
        for (final l in kAllLessons.where((l) => l.kind == LessonKind.rhythm)) {
          final r = rhythmById(l.rhythmIds.first)!;
          final groups = rhythmTeachGroups(r, withField: true);
          final titles = [for (final g in groups) for (final p in g) p.title];
          expect(groups.length, 3, reason: l.id);
          expect(titles, contains('Nasıl oluşur?'), reason: l.id);
          expect(titles, contains('Hastada ne görürsün?'), reason: l.id);
          expect(titles, contains(kDeep[r.id]!.causesTitle), reason: l.id);
          expect(groups.first.length, greaterThanOrEqualTo(3), reason: l.id);
          expect(groups[1].length, greaterThanOrEqualTo(4), reason: l.id);
          // Saha sayfası dayanak satırını taşır.
          final field = groups.last.firstWhere((p) => p.title == 'Sahada ne yapılır?');
          expect(field.steps, equals(r.field!.steps), reason: l.id);
          expect(field.footnotes.any((x) => x.startsWith('Dayanak: ')), isTrue, reason: l.id);
        }
      });
    }

    test('Genişletilmiş diller temel derslerde aynı ek uygulama sayfalarını kullanır', () {
      for (final id in ['c_dalga', 'c_kagit', 'c_okuma']) {
        final tr = conceptPages(id).length;
        for (final code in kReadyLangCodes.where((code) => code != 'tr')) {
          Lang.i.code = code;
          final sameCourse = code == 'en' || kExpandedLocaleCodes.contains(code);
          expect(conceptPages(id).length, sameCourse ? tr : lessThan(tr), reason: '$id ($code)');
        }
        Lang.i.code = 'tr';
      }
    });
  });

  group('Ritim adları', () {
    // Ritim adları kısaltılmaz: "AV" ve "II" (Mobitz tipi) dışında büyük harfli kısaltma geçmemeli.
    final abbr = RegExp(r'\b(?!AV\b|II\b)[A-Z]{2,}\b');

    test('Türkçe ritim adlarında ve ders başlıklarında kısaltma yok', () {
      for (final r in trRhythms) {
        expect(abbr.hasMatch(r.name), isFalse, reason: '${r.id}: ${r.name}');
      }
      for (final l in kAllLessons.where((l) => l.kind == LessonKind.rhythm)) {
        expect(abbr.hasMatch(l.title), isFalse, reason: '${l.id}: ${l.title}');
      }
    });

    test('Her ritmin İngilizce tam adı var, kısaltma içermez; yalnızca Türkçe arayüzde gösterilir', () {
      expect(kEnglishNames.keys.toSet(), trRhythms.map((r) => r.id).toSet());
      for (final e in kEnglishNames.entries) {
        expect(abbr.hasMatch(e.value), isFalse, reason: '${e.key}: ${e.value}');
      }
      expect(englishNameOf(trRhythms.first), 'Normal Sinus Rhythm');
      Lang.i.code = 'en';
      expect(englishNameOf(enRhythms.first), isNull);
      Lang.i.code = 'tr';
    });
  });

  group('Atlasta bilgi doğruluğu', () {
    test('Her ritmin ölçüt ve tedavi dayanağı var, anahtarlar ve kısa adlar geçerli', () {
      for (final r in trRhythms) {
        for (final keys in [criteriaKeysFor(r.id), managementKeysFor(r.id)]) {
          expect(keys, isNotEmpty, reason: r.id);
          for (final k in keys) {
            expect(kSources.containsKey(k), isTrue, reason: '${r.id} -> $k');
            expect(kSourceShort.containsKey(k), isTrue, reason: 'kısa ad yok: $k');
          }
        }
        // Şok bilgisi olan ritimlerin şok kılavuzu (AHA ALS) kaynakları arasında olmalı.
        if (r.field!.shock.isNotEmpty) expect(shockKeysFor(r.id), contains('ahaAls'), reason: r.id);
      }
    });

    test('Kısa adlardaki yıl kılavuzun adındaki yılla aynı', () {
      expect(kSourceShort.keys.toSet(), kSources.keys.toSet());
      expect(kSourceShortEn.keys.toSet(), kSources.keys.toSet());
      for (final e in kSourceShortEn.entries) {
        expect(e.value, isNot(matches(RegExp('[çğıöşüÇĞİÖŞÜ]'))), reason: '${e.key}: Türkçe harf');
        expect(e.value.contains(kSources[e.key]!.year), isTrue, reason: e.key);
      }
      for (final e in kSources.entries) {
        expect(e.value.year, isNotEmpty, reason: e.key);
        expect(kSourceShort[e.key]!.contains(e.value.year), isTrue, reason: '${e.key}: ${kSourceShort[e.key]} / ${e.value.year}');
      }
    });
  });
}
