import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/course.dart';
import 'package:rythmo/expanded_locale_codes.dart';
import 'package:rythmo/extras.dart' show kCases, trCasePrep;
import 'package:rythmo/l10n.dart';
import 'package:rythmo/l10n_ready.dart';
import 'package:rythmo/lesson_translations.dart';
import 'package:rythmo/rhythm_lesson_hooks.dart';
import 'package:rythmo/rhythms.dart';
import 'package:rythmo/rhythms_en.dart';
import 'package:rythmo/state.dart';
import 'package:rythmo/synth.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

List<double> rrOf(List<double> p) => [for (var i = 1; i < p.length; i++) p[i] - p[i - 1]];

double bpmOf(String id, {int seed = 3, double th = 0.5}) {
  final rr = rrOf(rPeaks(Synth.make(id, seconds: 30, seed: seed), threshold: th));
  return 60 / (rr.reduce((a, b) => a + b) / rr.length);
}

Set<String> lateIds() => {
      for (final u in kUnits)
        for (final l in u.allLessons)
          if (l.kind == LessonKind.rhythm && l.addedLater) ...l.rhythmIds,
    };

void main() {
  test('Türkçe ritim derslerinde başlıklar ve soru metinleri ritim adlarını açık yazar', () {
    Lang.i.code = 'tr';
    final shorthand = RegExp(r'\b(?:NSR|PAC|MAT|WAP|SVT|AF|AFL|PVC|PJC|VT|VF|NSVT|IVR|AIVR|PEA|PMVT)\b');
    for (final lesson in kAllLessons.where((l) => l.kind == LessonKind.rhythm)) {
      final r = rhythmById(lesson.rhythmIds.first)!;
      expect(lesson.name, r.name);
      final plan = rhythmPlan(lesson)!;
      final texts = [
        lesson.name,
        for (final p in plan.pages) ...[
          p.title,
          p.lead,
          ...p.steps,
          ...p.points,
          ...p.footnotes,
          for (final variant in p.variants) ...[variant.name, variant.note],
        ],
        for (final q in plan.questions) ...[q.prompt, ...q.options, q.explain],
      ];
      for (final text in texts) {
        expect(text, isNot(matches(shorthand)), reason: lesson.id);
      }
    }
  });
  test('Her ritmin İngilizce adı vardır ve İngilizce arayüzde ad tekrarlanmaz', () {
    for (final code in ['tr', 'de', 'en']) {
      Lang.i.code = code;
      for (final r in kRhythms) {
        expect(r.englishName, isNotEmpty, reason: r.id);
        if (code == 'en' || r.name.toLowerCase() == r.englishName.toLowerCase()) {
          expect(r.bilingualName, r.name);
        } else {
          expect(r.bilingualName, '${r.name}\n${r.englishName}');
        }
      }
    }
  });
  setUp(() {
    Lang.i.code = 'tr';
    Progress.i.pro = false;
    Progress.i.stars.clear();
    Progress.i.variantsSeen.clear();
  });
  tearDown(() => Lang.i.code = 'en');

  group('Yeni ritimler ve şekil varyantları', () {
    test('Her Türkçe ritimde saha notu, tuzak ve (varsa) varyant sayısı Synth ile aynı', () {
      expect(trRhythms.length, 34);
      for (final r in trRhythms) {
        expect(r.field, isNotNull, reason: r.id);
        expect(r.field!.steps.length, greaterThanOrEqualTo(3), reason: r.id);
        expect(r.field!.avoid, isNotEmpty, reason: r.id);
        expect(r.trap, isNotEmpty, reason: r.id);
        expect(r.variants.isEmpty ? 1 : r.variants.length, Synth.variantCount(r.id), reason: r.id);
      }
    });

    test('Varyant tohumu ilgili varyantı seçer, 1000 altı tohum klasik görünümdür', () {
      for (final id in ['torsades', 'vt', 'vf', 'af', 'flutter', 'paced', 'av3', 'pvc']) {
        expect(Synth.variantOf(id, 999), 0);
        for (var k = 0; k < Synth.variantCount(id); k++) {
          expect(Synth.variantOf(id, Synth.variantSeed(id, k, 7)), k, reason: '$id#$k');
        }
        final base = Synth.make(id, seconds: 6, seed: 7).y;
        expect(Synth.make(id, seconds: 6, seed: Synth.variantSeed(id, 1)).y, isNot(base), reason: id);
      }
    });

    test('Bütün ritim ve varyantların sinyali sonlu ve makul genlikte', () {
      for (final r in trRhythms) {
        for (var k = 0; k < Synth.variantCount(r.id); k++) {
          final s = Synth.make(r.id, seconds: r.window * 5, seed: Synth.variantSeed(r.id, k, 2));
          expect(s.y.every((x) => x.isFinite), isTrue, reason: '${r.id}#$k');
          expect(s.y.map((x) => x.abs()).reduce(max), lessThan(2.0), reason: '${r.id}#$k');
        }
      }
    });

    test('Hızlar anlatılanla uyuşur', () {
      expect(bpmOf('flutter', seed: Synth.variantSeed('flutter', 1)), inInclusiveRange(140, 160));
      expect(bpmOf('af', seed: Synth.variantSeed('af', 1)), inInclusiveRange(120, 200));
      expect(bpmOf('af', seed: Synth.variantSeed('af', 2)), inInclusiveRange(30, 70));
      expect(bpmOf('vt', seed: Synth.variantSeed('vt', 1)), inInclusiveRange(140, 160));
      expect(bpmOf('av3', seed: Synth.variantSeed('av3', 1)), inInclusiveRange(40, 60));
      expect(bpmOf('wap'), inInclusiveRange(60, 100));
      expect(bpmOf('at'), inInclusiveRange(140, 220));
      expect(bpmOf('accJunc'), inInclusiveRange(60, 100));
      expect(bpmOf('accJunc', seed: Synth.variantSeed('accJunc', 2)), inInclusiveRange(100, 130));
      expect(bpmOf('aivr'), inInclusiveRange(40, 100));
      expect(bpmOf('av2to1'), inInclusiveRange(40, 60));
      expect(bpmOf('agonal', th: 0.3), inInclusiveRange(3, 25));
    });

    test('Sinüs durmasında uzun duraklama, PJC/PVC/trigeminide erken atım var', () {
      for (final v in [0, 1]) {
        final rr = rrOf(rPeaks(Synth.make('sinPause', seconds: 30, seed: Synth.variantSeed('sinPause', v))));
        expect(rr.reduce(max), greaterThan(1.9), reason: 'v$v');
      }
      for (final id in ['pjc', 'trigeminy', 'pvc']) {
        final rr = rrOf(rPeaks(Synth.make(id, seconds: 30, seed: 3), threshold: 0.4));
        expect(rr.any((x) => x < 0.6) && rr.any((x) => x > 1.0), isTrue, reason: id);
      }
    });
  });

  group('Türkçe ritim dersi planı', () {
    test('Yayındaki dillerde önce öğretim, sonra örnek ve öğrenilen ritimlerle sınav', () {
      final reference = {
        for (final l in kAllLessons)
          if (l.kind == LessonKind.concept || l.kind == LessonKind.rhythm)
            l.id: (rhythmPlan(l) ?? conceptPlan(l))!,
      };
      addTearDown(() => Lang.i.debugUse('en', const {}));
      for (final code in kReadyLangCodes.where((code) => code != 'tr')) {
        final strings = code == 'en' ? <String, Object?>{} :
            (jsonDecode(File('assets/i18n/$code.json').readAsStringSync()) as Map).cast<String, Object?>();
        Lang.i.debugUse(code, strings);
        for (final entry in lessonTranslations.entries) {
          expect(entry.value[code], isNotEmpty, reason: '$code ${entry.key}');
          expect(RegExp(r'\{\d+\}').allMatches(entry.value[code]!).map((m) => m[0]),
              unorderedEquals(RegExp(r'\{\d+\}').allMatches(entry.key).map((m) => m[0])));
        }
        for (final study in kCases) {
          final notes = trCasePrep[study.id]!;
          expect(notes, hasLength(study.stages.length));
          for (final note in notes) {
            expect(lessonText(note), isNot(note), reason: '$code ${study.id}');
          }
        }
        for (final l in kAllLessons.where((l) => reference.containsKey(l.id))) {
          final plan = (rhythmPlan(l) ?? conceptPlan(l))!;
          final tr = reference[l.id]!;
          expect(plan.groups, tr.groups, reason: '$code ${l.id}');
          expect(plan.gates, tr.gates, reason: '$code ${l.id}');
          expect(plan.pages.map((p) => p.visual), tr.pages.map((p) => p.visual));
          expect(plan.questions.map((q) => q.kind), tr.questions.map((q) => q.kind));
        }
        for (final lesson in kAllLessons.where((l) => l.kind == LessonKind.concept)) {
          final plan = conceptPlan(lesson)!;
          expect(plan.groups.reduce((a, b) => a + b), plan.pages.length);
          expect(plan.gates.last, lessThan(plan.questions.length));
          for (final q in plan.questions) {
            expect(q.options.toSet(), hasLength(q.options.length), reason: '$code ${q.prompt}');
          }
        }
        final exam = kAllLessons.firstWhere((l) => l.kind == LessonKind.finalExam);
        expect(buildQuestions(exam), isEmpty);
        for (final lesson in kAllLessons.where((l) => l.kind == LessonKind.rhythm)) {
          final plan = rhythmPlan(lesson)!;
          expect(plan.groups.first, 2);
          expect(plan.gates.first, 0);
          expect(plan.questions.first.tag, lesson.rhythmId);
          final example = trRhythmExamples[lesson.rhythmId]!;
          expect(plan.questions.first.prompt, lessonText(example.prompt));
          expect(plan.pages.first.points, contains(lessonText(example.reading)));
          expect(plan.questions.where((q) => q.kind == QKind.comparison).single.prompt,
              lessonText(trComparisonPrompts[lesson.rhythmId]!));
          for (final q in plan.questions) {
            expect(q.options.length, greaterThanOrEqualTo(2), reason: '$code ${lesson.id}');
            expect(q.options.toSet(), hasLength(q.options.length), reason: '$code ${q.prompt}');
            expect(q.optionRhythmIds, everyElement(lesson.rhythmId));
          }
          if (lesson.rhythmId == 'af') {
            expect(plan.pages.singleWhere((page) => page.steps.length == 5 && page.visual == TeachVisual.strip)
                .steps.first, contains('9 × 10 = 90'));
            final q = plan.questions.singleWhere((q) => q.window == 6);
            expect(q.window, 6);
            expect(q.options[q.answer], '80');
          }
        }
        Progress.i.stars['r_nsr'] = 3;
        final questions = buildQuestions(exam);
        expect(questions, isNotEmpty);
        expect(questions.map((q) => q.tag), everyElement('nsr'));
        Progress.i.stars.clear();
      }
    });
    for (final pro in [false, true]) {
      test('Her ritim dersinde sayfalar sorularla serpiştirilir (pro: $pro)', () {
        Progress.i.pro = pro;
        for (final l in kAllLessons.where((l) => l.kind == LessonKind.rhythm)) {
          for (var round = 0; round < 10; round++) {
            final plan = rhythmPlan(l)!;
            expect(plan.groups.length, plan.gates.length, reason: l.id);
            expect(plan.groups.length, greaterThanOrEqualTo(3), reason: l.id);
            expect(plan.groups, everyElement(inInclusiveRange(1, 2)), reason: l.id);
            expect(plan.groups.fold<int>(0, (a, b) => a + b), plan.pages.length, reason: l.id);
            expect(plan.gates.first, 0, reason: l.id);
            for (var i = 1; i < plan.gates.length; i++) {
              expect(plan.gates[i], greaterThan(plan.gates[i - 1]), reason: l.id);
              expect(plan.gates[i], lessThan(plan.questions.length), reason: l.id);
            }
            // Varyantlar öğretilmeden önce yalnızca klasik görünüm sorulur.
            final variantPage = plan.pages.indexWhere((page) => page.visual == TeachVisual.variants);
            if (variantPage >= 0) {
              var pagesShown = 0;
              for (var index = 0; index < plan.groups.length; index++) {
                pagesShown += plan.groups[index];
                if (pagesShown > variantPage) {
                  for (final question in plan.questions.take(plan.gates[index])) {
                    expect(question.seed, lessThan(1000), reason: l.id);
                    expect(question.pickSeeds, everyElement(lessThan(1000)), reason: l.id);
                  }
                  break;
                }
              }
            }
            final r = rhythmById(l.rhythmIds.first)!;
            expect(r.comparison, isNotNull, reason: l.id);
            expect(plan.pages.where((p) => p.visual == TeachVisual.compare).single.stripId, r.id);
            expect(plan.pages.any((p) => p.visual == TeachVisual.variants), r.variants.length > 1, reason: l.id);
            for (final p in plan.pages.where((p) => p.visual == TeachVisual.variants)) {
              for (var k = 0; k < p.seeds.length; k++) {
                expect(Synth.variantOf(p.stripId, p.seeds[k]), k, reason: l.id);
              }
            }
          }
        }
      });
    }

    test('İngilizcede 34 ritim, öğretim sayfaları ve vaka soruları görünür', () {
      Lang.i.code = 'en';
      final lessons = kAllLessons.where((l) => l.kind == LessonKind.rhythm);
      expect(lessons, hasLength(34));
      expect(lessons.map((l) => l.rhythmId), unorderedEquals(enRhythms.map((r) => r.id)));
      for (final lesson in lessons) {
        final plan = rhythmPlan(lesson)!;
        expect(plan.pages.any((p) => p.title == 'What do you do in the field?'), isTrue, reason: lesson.id);
        expect(plan.pages.any((p) => p.title == 'How does it happen?'), isTrue, reason: lesson.id);
        final kinds = plan.questions.map((q) => q.kind).toSet();
        expect(kinds, containsAll([QKind.text, QKind.comparison]), reason: lesson.id);
        expect(kinds.contains(QKind.order), lesson.rhythmId == 'nsr');
        expect(kinds.contains(QKind.strip), lesson.rhythmId != 'pea', reason: lesson.id);
      }
    });

    test('Çevirisi süren diller önceki ders yolunu açar', () {
      for (final code in kReadyLangCodes.where((code) =>
          code != 'tr' && code != 'en' && !kExpandedLocaleCodes.contains(code))) {
        Lang.i.code = code;
        final lessons = kAllLessons.where((l) => l.kind == LessonKind.rhythm);
        expect(lessons, hasLength(23), reason: code);
        expect(lessons.every((l) => rhythmPlan(l) == null), isTrue, reason: code);
      }
    });

    for (final (locale, name, mechanism, answer) in [
      ('ar', 'إحصار التوصيل الأذيني البطيني بنسبة 2:1', 'كيف يحدث؟', 'تنظيم ضربات القلب عبر الجلد'),
      ('de', 'Atrioventrikulärer Block mit 2:1-Überleitung', 'Wie entsteht der Rhythmus?', 'Transkutane Schrittmacherstimulation'),
      ('es', 'Bloqueo auriculoventricular 2:1', '¿Cómo se origina?', 'Estimulación transcutánea'),
      ('fr', 'Bloc auriculoventriculaire 2:1', 'Comment ce rythme apparaît-il ?', 'Stimulation transcutanée'),
      ('hi', '2:1 एट्रियोवेंट्रिकुलर ब्लॉक', 'यह कैसे होता है?', 'ट्रांसक्यूटेनियस पेसिंग'),
      ('id', 'Blok Atrioventrikular 2:1', 'Bagaimana ini terjadi?', 'Pacu jantung transkutan'),
      ('it', 'Blocco atrioventricolare 2:1', 'Come si genera il ritmo?', 'Stimolazione transcutanea'),
      ('ja', '2:1房室ブロック', 'どんなしくみで起こる？', '経皮ペーシング'),
      ('ko', '2:1 방실차단', '어떻게 생길까요?', '경피 심박조율'),
      ('nl', '2:1-atrioventriculair blok', 'Hoe ontstaat het?', 'Transcutane pacing'),
      ('pl', 'Blok przedsionkowo-komorowy 2:1', 'Jak powstaje?', 'Stymulacja przezskórna'),
      ('pt-BR', 'Bloqueio atrioventricular 2:1', 'Como esse ritmo surge?', 'Marca-passo transcutâneo'),
      ('ru', 'Атриовентрикулярная блокада 2:1', 'Как возникает этот ритм?', 'Чрескожная электрокардиостимуляция'),
      ('sv', 'Atrioventrikulärt block med 2:1-överledning', 'Hur uppstår rytmen?', 'Transkutan pacing'),
      ('zh-Hans', '2:1 房室传导阻滞', '这种心律是怎么产生的？', '经皮起搏'),
      ('zh-Hant', '2:1 房室傳導阻滯', '這種心律怎麼形成？', '經皮心臟節律調節'),
    ]) {
      test('Yerelleştirilmiş ritimler, derin içerik ve vaka seçenekleri ($locale)', () {
        final dictionary = (jsonDecode(File('assets/i18n/$locale.json').readAsStringSync()) as Map)
            .cast<String, Object?>();
        // ignore: invalid_use_of_visible_for_testing_member
        Lang.i.debugUse(locale, dictionary);
        expect(kRhythms, hasLength(34));
        expect(kAllLessons.where((l) => l.kind == LessonKind.rhythm), hasLength(34));
        final lesson = kAllLessons.singleWhere((l) => l.id == 'r_av2to1');
        final rhythm = rhythmById(lesson.rhythmId!)!;
        final plan = rhythmPlan(lesson)!;
        expect(rhythm.name, name);
        expect(rhythm.englishName, '2:1 Atrioventricular Block');
        expect(plan.pages.map((page) => page.title), contains(mechanism));
        expect(plan.questions.expand((question) => question.options), contains(answer));
      });
    }
  });

  group('Şok mu, kardiyoversiyon mu?', () {
    test('Şok rehberi türleri doğru ritimlere atanmış ve rehber metinleri var', () {
      const expectShock = {'vf': 'defib', 'vt': 'both', 'torsades': 'poly', 'polyVT': 'poly', 'af': 'cardio', 'flutter': 'cardio', 'svt': 'cardio', 'at': 'cardio', 'asystole': 'none', 'pea': 'none', 'agonal': 'none'};
      for (final r in trRhythms) {
        final k = r.field!.shock;
        expect(k, expectShock[r.id] ?? '', reason: r.id);
        if (k.isNotEmpty) expect(kShockGuides.containsKey(k), isTrue, reason: r.id);
      }
      for (final id in ['vf', 'vt', 'torsades', 'polyVT', 'af', 'flutter', 'svt', 'at']) {
        expect(rhythmById(id)!.field!.steps.join(' '), contains('SYNC'), reason: id);
      }
    });

    test('Ücretsiz ve Pro aynı dersi alır: şok sayfası ve şok türü sorusu herkeste var, cevap doğru türü verir', () {
      for (final l in kAllLessons.where((l) => l.kind == LessonKind.rhythm)) {
        final r = rhythmById(l.rhythmIds.first)!;
        final k = r.field!.shock;
        for (var n = 0; n < 12; n++) {
          final structure = <String>[];
          for (final pro in [false, true]) {
            Progress.i.pro = pro;
            final plan = rhythmPlan(l)!;
            structure.add('${plan.groups}${plan.gates}${plan.pages.map((p) => p.title).toList()}');
            expect(plan.pages.any((p) => p.title == 'Sahada ne yapılır?'), isTrue, reason: l.id);
            expect(plan.pages.any((p) => p.title == 'Şok mu, kardiyoversiyon mu?' || p.title == 'Bu ritimde şok var mı?'),
                k.isNotEmpty, reason: l.id);
            if (r.scenario != null) expect(plan.questions.any((q) => q.prompt == r.scenario!.prompt), isTrue, reason: l.id);
            final sk = plan.questions.where((q) => q.prompt.contains('Şoku nasıl') || q.prompt.contains('Şok verilir mi')).toList();
            expect(sk.length, k.isNotEmpty ? 1 : 0, reason: l.id);
            for (final q in sk) {
              final right = q.options[q.answer];
              if (k == 'cardio') expect(right, startsWith('Senkronize'), reason: l.id);
              if (k == 'defib' || k == 'poly') expect(right, startsWith('Asenkron'), reason: l.id);
              if (k == 'none') expect(right, startsWith('Şok verme'), reason: l.id);
              if (k == 'both') {
                final exp = (q.prompt.contains('Nabzı olmayan') || r.id != 'vt') ? 'Asenkron' : 'Senkronize';
                expect(right, startsWith(exp), reason: '${l.id}: ${q.prompt}');
              }
              expect(q.options.toSet().length, 4, reason: l.id);
            }
          }
          expect(structure[0], structure[1], reason: '${l.id}: ücretsiz ve Pro ders yapısı aynı olmalı');
        }
      }
    });
  });

  group('Soru kalitesi', () {
    setUp(() {
      Progress.i.pro = true;
      Progress.i.stats.clear();
      for (final l in kAllLessons) {
        Progress.i.stars[l.id] = 3;
      }
    });
    tearDown(() => Progress.i.stats.clear());

    test('Doğru/Yanlış: ilk ifade hep doğru olan olmaz, iki ifade farklıdır', () {
      var n = 0, yes = 0;
      for (var i = 0; i < 60; i++) {
        final b = QuizBuilder(trRhythms);
        for (final r in trRhythms) {
          final a = b.trueFalse(r, 0), c = b.trueFalse(r, 1);
          expect(a.prompt, isNot(c.prompt), reason: r.id);
          n++;
          if (a.answer == 0) yes++;
        }
      }
      expect(yes / n, inExclusiveRange(0.42, 0.58));
    });

    test('Final bütün 6 grubu kapsar, art arda aynı ritim gelmez (en fazla %5)', () {
      final fin = kAllLessons.firstWhere((l) => l.kind == LessonKind.finalExam);
      for (var n = 0; n < 50; n++) {
        expect(buildQuestions(fin).map((q) => rhythmById(q.tag!)!.group).toSet().length, 6);
      }
      var adj = 0, tot = 0;
      for (final l in kAllLessons.where((l) => l.kind == LessonKind.review || l.kind == LessonKind.finalExam)) {
        for (var n = 0; n < 40; n++) {
          final qs = buildQuestions(l);
          for (var i = 1; i < qs.length; i++) {
            tot++;
            if (qs[i].tag == qs[i - 1].tag) adj++;
          }
        }
      }
      expect(adj / tot, lessThan(0.05));
    });

    test('Zayıf olduğun ritim alıştırmada daha sık sorulur', () {
      Progress.i.stats['vf'] = [2, 12];
      Progress.i.stats['nsr'] = [20, 0];
      var vf = 0, nsr = 0, all = 0;
      for (var n = 0; n < 200; n++) {
        for (final q in buildQuestions(kPractice.firstWhere((l) => l.id == 'p_mix'))) {
          all++;
          if (q.tag == 'vf') vf++;
          if (q.tag == 'nsr') nsr++;
        }
      }
      expect(vf / all, greaterThan(2 / 34));
      expect(nsr, lessThan(vf));
    });
  });

  group('Önceki sürümde tüm dersleri bitirmiş kullanıcı', () {
    void legacyDone() {
      for (final u in kUnits) {
        for (final l in u.allLessons) {
          if (!l.addedLater) Progress.i.stars[l.id] = 3;
        }
      }
    }

    for (final lang in kReadyLangCodes) {
      for (final pro in [false, true]) {
        test('Hiçbir ders kilitli kalmaz, yeni ritimler sınavda sorulmaz ($lang, pro: $pro)', () {
          Lang.i.code = lang;
          Progress.i.pro = pro;
          legacyDone();
          expect(kAllLessons.where((l) => !isUnlocked(l)).map((l) => l.id).toList(), isEmpty);
          if (lang == 'tr' || lang == 'en' || kExpandedLocaleCodes.contains(lang)) {
            expect(currentLesson()?.addedLater, isTrue);
          } else {
            expect(currentLesson(), isNull);
          }
          if (!pro) expect(proHintsVisible, isTrue);
          final late = lateIds();
          final learned = learnedRhythms();
          for (final l in kAllLessons.where((l) => l.kind == LessonKind.review || l.kind == LessonKind.finalExam)) {
            for (var i = 0; i < 25; i++) {
              for (final q in buildQuestions(l)) {
                if (q.tag != null) expect(!late.contains(q.tag) || learned.contains(q.tag), isTrue, reason: '${l.id}: ${q.tag}');
              }
            }
          }
        });
      }
    }

    test('Yeni dersi bitirince her şey yerinde kalır', () {
      Progress.i.pro = true;
      legacyDone();
      Progress.i.stars['c_kalp'] = 3;
      Progress.i.stars['r_sinPause'] = 2;
      expect(kAllLessons.every(isUnlocked), isTrue);
      expect(learnedRhythms(), contains('sinPause'));
      expect(currentLesson()?.id, 'r_wap');
    });

    test('Göç: Tam Atlas rozeti korunur, yeni kullanıcıya verilmez', () async {
      final legacy = [for (final u in kUnits) for (final l in u.allLessons) if (!l.addedLater) '${l.id}:3'];
      SharedPreferences.setMockInitialValues({'done': legacy});
      await Progress.i.load();
      expect(Progress.i.atlasEver, isTrue);
      SharedPreferences.setMockInitialValues({'done': ['c_dalga:3', 'r_nsr:3']});
      await Progress.i.load();
      expect(Progress.i.atlasEver, isFalse);
      SharedPreferences.setMockInitialValues({});
      await Progress.i.load();
      expect(Progress.i.atlasEver, isFalse);
    });

    test('Göç: önceki içerik sürümünün atlasını bitiren rozeti korur', () async {
      final atlas = [
        for (final u in kUnits)
          for (final l in u.allLessons)
            if (l.kind == LessonKind.rhythm) '${l.id}:3',
      ];
      SharedPreferences.setMockInitialValues({'done': atlas, 'contentV': 2});
      await Progress.i.load();
      expect(Progress.i.atlasEver, isTrue);
      expect(Progress.i.contentV, Progress.contentVersion);
      SharedPreferences.setMockInitialValues({'done': atlas.skip(1).toList(), 'contentV': 2});
      await Progress.i.load();
      expect(Progress.i.atlasEver, isFalse);
    });
  });

  group('Gerisine yeni ders eklenen kullanıcı', () {
    test('Sıradaki ders kaldığı yer olur, yeni ders açık kalır', () {
      for (final id in ['c_dalga', 'c_kagit', 'c_okuma', 'r_nsr', 'r_sinBrady']) {
        Progress.i.stars[id] = 3;
      }
      expect(currentLesson()?.id, 'r_sinTachy');
      final kalp = kAllLessons.firstWhere((l) => l.id == 'c_kalp');
      expect(isUnlocked(kalp), isTrue);
      expect(isUnlocked(kAllLessons.firstWhere((l) => l.id == 'r_sinArr')), isFalse);
    });

    test('Sıfırdan başlayan kullanıcı ilk dersten başlar', () {
      expect(currentLesson(), kAllLessons.first);
      expect(kAllLessons.where(isNewBehind), isEmpty);
    });

    test('YENİ etiketi yalnızca kullanıcının geçtiği yere eklenmiş derste çıkar', () {
      // Sinüs bölümünün ortasındaki kullanıcı: en baştaki kalp dersi geride kaldı, Sinüs Durması henüz önünde.
      for (final id in ['c_dalga', 'c_kagit', 'c_okuma', 'r_nsr', 'r_sinBrady']) {
        Progress.i.stars[id] = 3;
      }
      expect(kAllLessons.where(isNewBehind).map((l) => l.id).toList(), ['c_kalp']);
      // Kalp dersini bitirince etiket kalkar.
      Progress.i.stars['c_kalp'] = 3;
      expect(kAllLessons.where(isNewBehind), isEmpty);
    });

    test('Her şeyi bitirmiş kullanıcıda sıradaki yeni derste etiket yok, geridekilerde var', () {
      Progress.i.pro = true;
      for (final l in kAllLessons) {
        if (!l.addedLater) Progress.i.stars[l.id] = 3;
      }
      final fresh = kAllLessons.where((l) => l.addedLater).toList();
      expect(currentLesson(), fresh.first);
      expect(kAllLessons.where(isNewBehind).toList(), fresh.skip(1).toList());
    });

    test('Tam Atlas rozeti kazanılınca kalıcı olur', () async {
      SharedPreferences.setMockInitialValues({});
      await Progress.i.load();
      Lang.i.code = 'tr';
      final rhythmLessons = kAllLessons.where((l) => l.kind == LessonKind.rhythm).toList();
      for (final l in rhythmLessons.skip(1)) {
        Progress.i.stars[l.id] = 3;
      }
      expect(Progress.i.atlasEver, isFalse);
      await Progress.i.finishLesson(rhythmLessons.first.id, 3, 10);
      expect(atlasComplete(), isTrue);
      expect(Progress.i.atlasEver, isTrue);
    });
  });

  group('Sıfırdan başlayan kullanıcı', () {
    test('Ders zinciri sırayla açılır', () {
      final all = kAllLessons;
      expect(isUnlocked(all[0]) && !isUnlocked(all[1]), isTrue);
      for (var i = 0; i < all.length - 1; i++) {
        Progress.i.stars[all[i].id] = 1;
        expect(isUnlocked(all[i + 1]), isTrue, reason: all[i + 1].id);
        if (i + 2 < all.length) expect(isUnlocked(all[i + 2]), isFalse, reason: all[i + 2].id);
      }
    });

    test('Varyantlı şerit yalnızca varyantı gösterilmiş ritimde sorulur', () {
      Progress.i.pro = true;
      for (final l in kAllLessons) {
        Progress.i.stars[l.id] = 3;
      }
      var any = false;
      for (final l in [...kPractice, ...kAllLessons.where((l) => l.kind == LessonKind.review || l.kind == LessonKind.finalExam)]) {
        for (var i = 0; i < 20; i++) {
          for (final q in buildQuestions(l)) {
            any = any || q.seed >= 1000 || q.pickSeeds.any((s) => s >= 1000);
          }
        }
      }
      expect(any, isFalse);
      Progress.i.variantsSeen.addAll(['torsades', 'vf', 'paced']);
      var seen = false;
      for (var i = 0; i < 60; i++) {
        for (final q in buildQuestions(kPractice.firstWhere((l) => l.id == 'p_mix'))) {
          if (q.seed >= 1000) {
            seen = true;
            expect(const {'torsades', 'vf', 'paced'}, contains(q.stripId));
          }
        }
      }
      expect(seen, isTrue);
    });
  });
}
