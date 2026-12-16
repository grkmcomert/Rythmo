import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/course.dart';
import 'package:rythmo/expanded_locale_codes.dart';
import 'package:rythmo/extras.dart' show kCases, trCasePrep;
import 'package:rythmo/l10n.dart';
import 'package:rythmo/rhythm_lesson_hooks.dart';
import 'package:rythmo/rhythms.dart';
import 'package:rythmo/rhythms_en.dart';
import 'package:rythmo/sources.dart';
import 'package:rythmo/state.dart';
import 'package:rythmo/synth.dart';
import '../tool/locale_review.dart' show readDrafts;

/// R tepelerinin zamanları (sn): eşiği aşan yerel tepeler, 0,2 sn refrakter.
List<double> rPeaks(EcgSignal s, {double threshold = 0.5}) {
  final out = <double>[];
  var last = -1.0;
  for (var i = 1; i < s.y.length - 1; i++) {
    final v = s.y[i];
    if (v > threshold && v >= s.y[i - 1] && v > s.y[i + 1]) {
      final t = i / s.fs;
      if (last < 0 || t - last > 0.2) {
        out.add(t);
        last = t;
      }
    }
  }
  return out;
}

List<double> rr(List<double> peaks) => [for (var i = 1; i < peaks.length; i++) peaks[i] - peaks[i - 1]];
double bpm(String id, {double threshold = 0.5}) {
  final intervals = rr(rPeaks(Synth.make(id, seconds: 30, seed: 3), threshold: threshold));
  return 60 / (intervals.reduce((a, b) => a + b) / intervals.length);
}

void main() {
  group('İçerik', () {
    test('Her ritmin en az bir tedavi/ölçüt kaynağı var ve anahtarlar geçerli', () {
      expect(kRhythmSources.keys.toSet(), trRhythms.map((r) => r.id).toSet());
      for (final e in kRhythmSources.entries) {
        expect(e.value, isNotEmpty, reason: e.key);
        for (final k in e.value) {
          expect(kSources.containsKey(k), isTrue, reason: '${e.key} -> $k');
        }
      }
    });

    test('EN listesindeki her ritim TR listesinde de var ve birebir eşleşir (TR yeni ritimlerle daha uzun olabilir)', () {
      expect(trRhythms.length, greaterThanOrEqualTo(enRhythms.length));
      for (final b in enRhythms) {
        final a = trRhythms.firstWhere((x) => x.id == b.id, orElse: () => throw 'TR listesinde yok: ${b.id}');
        expect(b.danger, a.danger, reason: a.id);
        expect(b.similar.every(a.similar.contains), isTrue, reason: '${a.id}: EN benzer ritimleri TR listesinin alt kümesi olmalı');
        expect(b.identifiable, a.identifiable, reason: a.id);
        expect(b.window, a.window, reason: a.id);
        expect(b.tips.length, a.tips.length, reason: a.id);
        expect(b.tf.map((e) => e.$2).toList(), a.tf.map((e) => e.$2).toList(), reason: a.id);
        expect(b.scenario == null, a.scenario == null, reason: a.id);
        if (a.scenario != null) expect(b.scenario!.options.length, a.scenario!.options.length, reason: a.id);
      }
    });

    test('Her ritimde doğru ve yanlış ifade var, benzer ritimler mevcut', () {
      final ids = trRhythms.map((r) => r.id).toSet();
      for (final r in trRhythms) {
        expect(r.tf.any((e) => e.$2), isTrue, reason: r.id);
        expect(r.tf.any((e) => !e.$2), isTrue, reason: r.id);
        for (final s in r.similar) {
          expect(ids.contains(s), isTrue, reason: '${r.id} -> $s');
        }
      }
    });

    test('Derslerdeki ritimler atlasta var', () {
      final ids = trRhythms.map((r) => r.id).toSet();
      for (final l in [...kAllLessons, ...kPractice]) {
        for (final id in l.rhythmIds) {
          expect(ids.contains(id), isTrue, reason: '${l.id} -> $id');
        }
      }
    });
  });

  group('Sorular', () {
    void checkAll() {
      for (final l in [...kAllLessons, ...kPractice]) {
        for (var round = 0; round < 15; round++) {
          final qs = buildQuestions(l);
          for (final q in qs) {
            expect(q.answer, inInclusiveRange(0, q.options.length - 1), reason: '${l.id}: ${q.prompt}');
            expect(q.options.toSet().length, q.options.length, reason: '${l.id} tekrar eden şık: ${q.options}');
            // Şok turunda PEA şeridi bilerek gösterilir: soru hastanın nabızsız olduğunu söyler.
            if (q.kind == QKind.strip && l.id != 'p_shock') expect(rhythmById(q.stripId!)?.identifiable, isTrue, reason: '${l.id}: ${q.stripId}');
            if (q.kind == QKind.stripPick) {
              expect(q.pickIds.length, q.options.length);
              expect(q.pickIds.toSet().length, q.pickIds.length, reason: '${l.id} aynı şerit iki kez');
              for (final id in q.pickIds) {
                expect(rhythmById(id)?.identifiable, isTrue, reason: '${l.id}: $id');
              }
            }
            // Eski akışta vaka sorusu Pro'dur; Türkçe ritim dersi planı herkese aynı dersi verir (bkz. rework_test).
            if (!Progress.i.pro && rhythmPlan(l) == null) expect(trRhythms.any((r) => r.scenario?.prompt == q.prompt), isFalse, reason: 'Vaka sorusu ücretsiz kullanıcıya gitmemeli');
          }
          if (l.kind == LessonKind.rhythm) {
            final prompts = qs.where((q) => q.kind == QKind.text).map((q) => q.prompt).toList();
            expect(prompts.toSet().length, prompts.length, reason: '${l.id}: aynı metin sorusu iki kez');
          }
        }
      }
    }

    final drafts = readDrafts(kDraftCatalogCodes,
        jsonDecode(File('i18n/rework_catalog.json').readAsStringSync()) as List);
    for (final lang in ['tr', 'en', ...kExpandedLocaleCodes, ...drafts.keys]) {
      for (final pro in [false, true]) {
        test('Tüm dersler geçerli soru üretir ($lang, pro: $pro)', () {
          if (usesExpandedCatalog(lang)) {
            final strings = drafts[lang] ?? (jsonDecode(File('assets/i18n/$lang.json').readAsStringSync()) as Map)
                .cast<String, Object?>();
            // ignore: invalid_use_of_visible_for_testing_member
            Lang.i.debugUse(lang, strings);
          } else {
            Lang.i.code = lang;
          }
          Progress.i.pro = pro;
          Progress.i.stars.clear();
          checkAll();
          // Hepsi bitmiş kullanıcı: alıştırmalar ve tekrar soruları da devreye girer.
          for (final l in kAllLessons) {
            Progress.i.stars[l.id] = 3;
          }
          checkAll();
          Progress.i.stars.clear();
        });
      }
    }

    test('Türkçe okuma sorularında seçenekler aynı ölçüte dayanır', () {
      Lang.i.code = 'tr';
      final builder = QuizBuilder(trRhythms);
      for (final rhythm in trRhythms) {
        final prompts = <String>{};
        for (var step = 0; step < 5; step++) {
          final q = builder.readingFinding(rhythm, step);
          expect(prompts.add(q.prompt), isTrue, reason: rhythm.id);
          expect(q.options.toSet(), hasLength(3), reason: rhythm.id);
          if (step == 4) {
            expect(q.options.where((x) => x.startsWith('Dar')), hasLength(lessThanOrEqualTo(1)));
            expect(q.options.where((x) => x.startsWith('Geniş')), hasLength(lessThanOrEqualTo(1)));
          }
          expect(q.asRetry(reorder: true).options, unorderedEquals(q.options));
        }
      }
      for (final (id, answer) in [
        ('nsr', 'Dar'), ('av2to1', 'Dar'), ('mobitz2', 'Dar'),
        ('pvc', 'Geniş'), ('av3', 'Geniş'), ('vt', 'Geniş'),
        ('asystole', 'QRS seçilemiyor'), ('vf', 'QRS seçilemiyor'),
      ]) {
        final q = builder.readingFinding(rhythmById(id)!, 4);
        expect(q.options[q.answer], startsWith(answer), reason: id);
        final retry = q.asRetry(reorder: true);
        expect(retry.options[retry.answer], q.options[q.answer]);
      }
    });

    test('Türkçe tanı seçeneklerinde alt tür ve üst tanı birlikte sunulmaz', () {
      Lang.i.code = 'tr';
      for (final ids in [
        ['vt', 'torsades', 'polyVT', 'nsvt'],
        ['pvc', 'bigeminy', 'trigeminy'],
        ['svt', 'at', 'mat'],
        ['svt', 'flutter'],
        ['svt', 'af'],
      ]) {
        final pool = [...ids, 'nsr'].map((id) => rhythmById(id)!).toList();
        final builder = QuizBuilder(pool);
        for (final rhythm in pool.where((r) => ids.contains(r.id))) {
          for (final q in [builder.nameFromStrip(rhythm), builder.clue(rhythm), builder.stripFromName(rhythm)]) {
            final choices = q.pickIds.isEmpty ? q.optionRhythmIds : q.pickIds;
            expect(choices.where(ids.contains), [rhythm.id]);
            expect(choices, everyElement(isIn([...ids, 'nsr'])));
            expect(choices, isNot(contains('pea')));
          }
        }
      }
    });

    test('Tanılar örtüşüyorsa yeni ritim eklemek yerine şeritte bir bulgu sorulur', () {
      Lang.i.code = 'tr';
      final pool = [rhythmById('vt')!, rhythmById('nsvt')!];
      for (final q in QuizBuilder(pool).mix(pool, 12)) {
        expect(q.options.length, greaterThan(1));
        expect(q.optionRhythmIds, isEmpty);
        expect(q.pickIds, isEmpty);
        if (q.kind == QKind.strip) expect(q.stripId, q.tag);
      }
    });

    test('Tanı ve şerit seçme sorularında açıklama gösterilen örneğe aittir', () {
      Lang.i.code = 'tr';
      for (final r in trRhythms.where((r) => r.identifiable && r.variants.isNotEmpty)) {
        final builder = QuizBuilder(trRhythms, Random(7))..varyIds = {r.id};
        final seen = <int>{};
        for (var i = 0; i < 24; i++) {
          for (final q in [builder.nameFromStrip(r), builder.stripFromName(r)]) {
            for (final item in [q, q.asRetry(reorder: true)]) {
              final seed = item.pickIds.isEmpty ? item.seed : item.pickSeeds[item.answer];
              final variant = Synth.variantOf(r.id, seed);
              seen.add(variant);
              expect(item.explain, contains(r.variants[variant].note), reason: r.id);
            }
          }
        }
        expect(seen.length, r.id == 'accJunc' ? 2 : r.variants.length, reason: r.id);
      }
    });

    test('Multifokal atriyal taşikardi seçeneğinde üç P biçimi de seçilebiliyor', () {
      Lang.i.code = 'tr';
      final mat = rhythmById('mat')!, nsr = rhythmById('nsr')!;
      final builder = QuizBuilder([mat, nsr], Random(7));
      final seeds = <int>{};
      for (var i = 0; i < 40; i++) {
        seeds.add(builder.nameFromStrip(mat).seed);
        for (final rhythm in [mat, nsr]) {
          final q = builder.stripFromName(rhythm);
          seeds.add(q.pickSeeds[q.pickIds.indexOf('mat')]);
        }
      }
      expect(seeds.length, greaterThan(1));
      for (final seed in seeds) {
        final signal = Synth.make(mat.id, seconds: mat.window, seed: seed);
        final peaks = rPeaks(signal);
        // Synth'teki ters, dik ve basık P tepelerini kendi PR sürelerinde ara.
        double before(double peak, double seconds) => signal.y[((peak - seconds) * signal.fs).round()];
        expect(peaks.any((p) => before(p, .11) < -.06), isTrue, reason: 'ters P, $seed');
        expect(peaks.any((p) => before(p, .15) > .07 && before(p, .20) < .05), isTrue, reason: 'dik P, $seed');
        expect(peaks.any((p) => before(p, .20) > .015 && before(p, .20) < .08 &&
            before(p, .15).abs() < .04 && before(p, .11).abs() < .05), isTrue, reason: 'basık P, $seed');
      }
    });

    test('Hızlanmış kavşak ritmi sorusunda kavşak taşikardisi gösterilmez', () {
      Lang.i.code = 'tr';
      final builder = QuizBuilder(trRhythms)..varyIds = {'accJunc'};
      final rhythm = rhythmById('accJunc')!;
      for (var i = 0; i < 30; i++) {
        final q = builder.nameFromStrip(rhythm);
        expect(Synth.variantOf(rhythm.id, q.seed), isNot(2));
      }
    });

    test('Şok turu doğru cevaplar', () {
      Lang.i.code = 'tr';
      final b = QuizBuilder(trRhythms);
      for (final id in ['vf', 'vt', 'torsades', 'polyVT']) {
        expect(b.shock(rhythmById(id)!).answer, 0, reason: id);
      }
      for (final id in ['asystole', 'pea', 'idio', 'agonal']) {
        expect(b.shock(rhythmById(id)!).answer, 1, reason: id);
      }
    });
  });

  group('Türkçe derslerde anlatım ve soru uyumu', () {
    setUp(() {
      Lang.i.code = 'tr';
      Progress.i.stars.clear();
    });
    tearDown(() {
      Progress.i.stars.clear();
      Lang.i.code = 'en';
    });

    test('Şerit süresi, QRS sayısı ve hız cevabı tekrar turunda da eşleşir', () {
      final samples = <String>{};
      for (final entry in trSixSecondQrs.entries) {
        final id = entry.key;
        final lesson = kAllLessons.singleWhere((l) => l.rhythmId == id);
        final plan = rhythmPlan(lesson)!;
        final reading = plan.pages.singleWhere((p) => p.visual == TeachVisual.strip && p.steps.length == 5);
        final example = Synth.make(id, seconds: 6, seed: reading.seeds.single);
        expect(rPeaks(example), hasLength(entry.value), reason: id);
        expect(reading.steps.first, contains('${entry.value} × 10 = ${entry.value * 10}'));
        final question = plan.questions.singleWhere((q) => q.window == 6);
        expect(question.seed, isNot(reading.seeds.single));
        if (id == 'af' || id == 'mat') {
          expect(question.options[question.answer], isNot('${entry.value * 10}'));
        }
      }
      for (final lesson in kAllLessons) {
        if (lesson.kind != LessonKind.rhythm && lesson.kind != LessonKind.concept) continue;
        for (final q in buildQuestions(lesson).where((q) => q.window == 6)) {
          samples.add(lesson.id);
          for (final item in [q, q.asRetry(reorder: true)]) {
            expect(item.window, 6);
            final strip = Synth.make(item.stripId!, seconds: item.window!, seed: item.seed);
            final count = rPeaks(strip).length;
            expect(item.options[item.answer].split('/').first, (count * 10).toString(), reason: lesson.id);
          }
        }
      }
      expect(samples, contains('c_okuma'));
      expect(samples, hasLength(11));
    });

    test('İlk ders iletim hızını ezberletmez, vaka antrenmanları hazırlıksız başlamaz', () {
      final intro = conceptPlan(kAllLessons.first)!;
      final beforeWaves = intro.questions.take(intro.gates[2]);
      expect(beforeWaves.any((q) => q.prompt.contains('kaçış ritmi')), isFalse);
      expect(beforeWaves.any((q) => q.prompt.contains('gecikme')), isTrue);
      expect(trCasePrep.keys, unorderedEquals(kCases.map((c) => c.id)));
      for (final study in kCases) {
        final notes = trCasePrep[study.id]!;
        expect(notes, hasLength(study.stages.length), reason: study.id);
        expect(notes, everyElement(isNotEmpty));
      }
    });

    test('Hiç çalışılmamış bölümden tanı sorulmaz', () {
      final quiz = kAllLessons.singleWhere((l) => l.id == 'v_sinus');
      expect(buildQuestions(quiz), isEmpty);
      Progress.i.stars['r_af'] = 3;
      expect(buildQuestions(quiz), isEmpty);
      Progress.i.stars['r_nsr'] = 3;
      Progress.i.stars['r_sinBrady'] = 3;
      for (final q in buildQuestions(quiz)) {
        expect([q.tag, ...q.pickIds, ...q.optionRhythmIds], everyElement(isIn(['nsr', 'sinBrady'])));
      }
    });
  });

  group('Şeritler anlatılanla uyuşur', () {
    test('Hızlar', () {
      expect(bpm('nsr'), inInclusiveRange(60, 100));
      expect(bpm('sinBrady'), lessThan(60));
      expect(bpm('sinTachy'), inInclusiveRange(100, 150));
      expect(bpm('svt'), inInclusiveRange(150, 250));
      expect(bpm('junctional'), inInclusiveRange(40, 60));
      expect(bpm('idio'), inInclusiveRange(20, 40));
      expect(bpm('av3'), inInclusiveRange(20, 40));
      expect(bpm('vt'), inInclusiveRange(100, 250));
      expect(bpm('av1'), inInclusiveRange(60, 100));
      expect(bpm('paced'), inInclusiveRange(60, 80));
      expect(bpm('flutter'), closeTo(75, 2));
    });

    test('Kağıt dersindeki şerit: R-R 4 büyük kare, 75/dk', () {
      final intervals = rr(rPeaks(Synth.make('nsr', seconds: 5, seed: 5)));
      for (final x in intervals) {
        expect(x, closeTo(0.8, 0.05));
      }
    });

    test('MAT her atımda 100 üstü, düzensiz', () {
      final intervals = rr(rPeaks(Synth.make('mat', seconds: 30, seed: 3)));
      for (final x in intervals) {
        expect(60 / x, greaterThan(100));
      }
      final mn = intervals.reduce((a, b) => a < b ? a : b), mx = intervals.reduce((a, b) => a > b ? a : b);
      expect(mx - mn, greaterThan(0.1));
    });

    test('Wenckebach: grup içinde R-R kısalır, düşen atımdaki duraklama 2 P-P’den kısa', () {
      final intervals = rr(rPeaks(Synth.make('mobitz1', seconds: 30, seed: 3)));
      // Döngü: R-R, daha kısa R-R, uzun duraklama. Duraklamaları bul, öncesindeki iki R-R'ye bak.
      var groups = 0;
      for (var i = 2; i < intervals.length; i++) {
        if (intervals[i] < 1.3) continue;
        expect(intervals[i - 1], lessThan(intervals[i - 2]));
        expect(intervals[i], lessThan(2 * 0.88));
        groups++;
      }
      expect(groups, greaterThan(5));
    });

    test('Asistolide QRS yok', () {
      expect(rPeaks(Synth.make('asystole', seconds: 10, seed: 3), threshold: 0.3), isEmpty);
    });
  });
}
