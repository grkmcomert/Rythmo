import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/course.dart';
import 'package:rythmo/expanded_locale_codes.dart';
import 'package:rythmo/l10n.dart';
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
