import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:rythmo/course.dart';
import 'package:rythmo/expanded_locale_codes.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/lesson_copy.dart';
import 'package:rythmo/screens_lesson.dart';
import 'package:rythmo/state.dart';
import 'package:rythmo/strip.dart';
import 'package:rythmo/synth.dart';
import 'package:rythmo/theme.dart' show Sticker, Bubble;
import 'package:shared_preferences/shared_preferences.dart';
import '../tool/locale_review.dart' show readDrafts;

void main() {
  setUpAll(() {
    final catalog = jsonDecode(File('i18n/rework_catalog.json').readAsStringSync()) as List;
    installLocaleReview(readDrafts(kDraftCatalogCodes, catalog));
  });
  tearDownAll(() => installLocaleReview({}));
  setUp(() => Lang.i.code = 'tr');
  tearDown(() => Lang.i.code = 'en');

  test('Ders ipuçları ve erken atım adları her dilde mevcut', () {
    expect(lessonCopies.keys, unorderedEquals(kAllLangs.map((l) => l.code)));
    for (final lang in kAllLangs) {
      Lang.i.code = lang.code;
      expect(lessonCopy.marrow, isNotEmpty);
      expect(lessonCopy.predict, isNotEmpty);
      expect(
        {
          'pac',
          'pjc',
          'pvc',
        }.map(prematureBeatAlias).whereType<String>().toSet(),
        hasLength(3),
      );
    }
  });

  test('Her dilde c_kalp günceldir, mevcut yol ve yıldızlar korunur', () {
    for (final code in kAllLangs.map((l) => l.code)) {
      Lang.i.code = code;
      expect(kUnits.first.lessons.map((l) => l.id), [
        'c_kalp',
        'c_kagit',
        'c_okuma',
      ]);
      expect(kAllLessons.where((l) => l.guidedIntro).length, 1);
      expect(lessonCopies.containsKey(code), isTrue);
      final plan = conceptPlan(kAllLessons.first)!;
      expect(
        plan.pages.expand((p) => p.details).map((p) => p.title),
        unorderedEquals(conceptPages('c_dalga').map((p) => p.title)),
      );
      expect(plan.pages.length, 11);
      expect(plan.questions.length, 19);
      expect(plan.questions.last.kind, QKind.strip);
    }
    Lang.i.code = 'tr';
    Progress.i.stars['c_kalp'] = 3;
    addTearDown(Progress.i.stars.clear);
    expect(currentLesson()?.id, 'c_kagit');
  });

  test('Eski dalga ve kalp derslerinden en yüksek yıldız korunur', () async {
    for (final done in [
      ['c_dalga:3'],
      ['c_dalga:2', 'c_kalp:3'],
      ['c_kalp:1', 'c_dalga:3'],
    ]) {
      SharedPreferences.setMockInitialValues({'done': done});
      await Progress.i.load();
      expect(Progress.i.stars, {'c_kalp': 3});
      expect(currentLesson()?.id, 'c_kagit');
    }
    Progress.i.stars.clear();
  });

  for (final (code, size) in [
    ('tr', const Size(320, 568)),
    ('tr', const Size(430, 900)),
    for (final lang in kAllLangs) (lang.code, const Size(360, 740)),
  ]) {
    testWidgets('$code · Tüm bölümler, ipucu ve ders sonu (${size.width} dp)', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'askedReview': true});
      await tester.runAsync(Progress.i.load);
      await tester.runAsync(() => Lang.i.set(code));
      Progress.i
        ..pro = false
        ..sfx = false
        ..haptics = false
        ..goldHearts = 1;
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      final lesson = kAllLessons.first;
      if (code != 'tr' && code != 'en') {
        expect(lesson.name, isNot(lesson.titleEn));
        expect(lesson.name, isNot(lesson.title));
      }
      final plan = conceptPlan(lesson)!;
      await tester.pumpWidget(
        MaterialApp(
          locale: Lang.i.current.locale,
          supportedLocales: [Lang.i.current.locale],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(size.width == 320 ? 1.5 : 1),
            ),
            child: child!,
          ),
          home: LessonScreen(lesson: lesson),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
      Future<void> tap(Finder target, {bool scroll = false}) async {
        if (scroll) {
          await tester.scrollUntilVisible(
            target,
            95,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pump();
        }
        await tester.tap(target);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        expect(tester.takeException(), isNull);
      }

      Finder zone(BeatPart part) => find.byKey(ValueKey('beat-${part.label}'));
      final nextButton = t('ŞİMDİ SEN DENE', 'CONTINUE TO QUESTIONS');
      final state = tester.state(find.byType(LessonScreen)) as dynamic;
      if (size.width == 320) {
        await tap(find.byIcon(Icons.close_rounded));
        await tester.ensureVisible(find.text('DEVAM ET'));
        await tester.pump();
        await tap(find.text('DEVAM ET'));
        expect(find.text(plan.pages.first.title), findsOneWidget);
      }
      var page = 0;
      String? lastPose;
      for (var i = 0; i < plan.questions.length; i++) {
        final group = plan.gates.indexOf(i);
        if (group >= 0) {
          for (var j = 0; j < plan.groups[group]; j++) {
            final content = plan.pages[page++];
            expect(find.text(content.title), findsOneWidget);
            expect(find.byType(Bubble), findsOneWidget);
            final pose = tester.widget<Sticker>(find.byType(Sticker)).name;
            expect(pose, isNot(lastPose));
            lastPose = pose;
            if (content.beatPart != null)
              expect(find.text(content.beatPart!.label), findsOneWidget);
            if (content.beatPart == BeatPart.qrs) {
              for (final name in ['Q', 'R', 'S']) {
                expect(find.text(name), findsOneWidget);
              }
            }
            if (page == 4) {
              for (final letter in ['P', 'Q', 'R', 'S', 'T']) {
                expect(find.text(letter), findsOneWidget);
              }
              for (final part in BeatPart.values.where(
                (p) => p.label.length > 1,
              )) {
                expect(find.text(part.label), findsNothing);
              }
            }
            if (code == 'tr' && page == 2) {
              expect(find.text('Akciğerler'), findsOneWidget);
              expect(find.text('Yeniden vücut'), findsOneWidget);
            }
            if (page == 3) {
              expect(find.text('SA'), findsOneWidget);
              expect(find.text('AV'), findsOneWidget);
            }
            if (content.beatPart == BeatPart.tp) {
              expect(find.text('T'), findsOneWidget);
              expect(find.text('P'), findsOneWidget);
            }
            if (content.recall) {
              await tap(zone(BeatPart.qrs), scroll: true);
              expect(find.textContaining(BeatPart.qrs.event), findsOneWidget);
              expect(find.byType(Bubble), findsNothing);
              expect(find.byType(Sticker), findsNothing);
              await tap(zone(BeatPart.t), scroll: true);
              expect(find.textContaining(BeatPart.t.event), findsOneWidget);
              expect(find.byType(Bubble), findsNothing);
            }
            if (code == 'tr' && page == 1) {
              await tap(find.text('Sol ventrikül'), scroll: true);
              expect(find.textContaining('Oksijenden zengin'), findsOneWidget);
            }
            await tap(
              find.text(
                j == plan.groups[group] - 1
                    ? nextButton
                    : t('DEVAM', 'CONTINUE'),
              ),
            );
          }
        }
        if (i == 0) {
          await tap(find.byKey(const ValueKey('lesson-back')));
          expect(
            find.text(plan.pages[plan.groups.first - 1].title),
            findsOneWidget,
          );
          await tap(find.text(t('İLERİ', 'FORWARD')));
        }
        final q = plan.questions[i];
        expect(state.debugQuestionKind, q.kind);
        if (q.kind == QKind.trace && q.options.length == 3) {
          await tap(
            find.byKey(ValueKey('reference-zone-${q.answer}')),
            scroll: true,
          );
        } else if (q.kind == QKind.trace) {
          final part = BeatPart.values[q.answer];
          await tap(
            zone(part == BeatPart.p ? BeatPart.qrs : part),
            scroll: true,
          );
          expect(find.text(part.label), findsNothing);
        } else {
          if (q.kind == QKind.strip) {
            await tester.scrollUntilVisible(
              find.byType(EcgStrip),
              90,
              scrollable: find.byType(Scrollable).first,
            );
            final strip = tester.widget<EcgStrip>(find.byType(EcgStrip));
            final signal = Synth.make(
              strip.rhythmId,
              seed: strip.seed,
              seconds: strip.window!,
            );
            var peaks = 0;
            for (var j = 1; j < signal.y.length; j++) {
              if (signal.y[j - 1] < .5 && signal.y[j] >= .5) peaks++;
            }
            expect(state.debugAnswerText, peaks.toString());
          }
          await tap(
            find.byKey(ValueKey('lesson-option-${state.debugAnswerIndex}')),
            scroll: true,
          );
        }
        await tap(find.text(t('KONTROL ET', 'CHECK')));
        if (q.kind == QKind.trace && q.options.length == 6 && q.answer == 0) {
          expect(find.text(t('Yanlış', 'Incorrect')), findsOneWidget);
          expect(
            find.textContaining(
              t('Dokunduğun bölüm {0}.', 'You chose {0}.', [BeatPart.qrs.title]),
              findRichText: true,
            ),
            findsWidgets,
          );
          expect(state.debugQueueLength, plan.questions.length + 1);
        } else {
          expect(find.text(t('Doğru!', 'Correct')), findsOneWidget);
        }
        await tap(find.text(t('DEVAM', 'CONTINUE')));
      }
      await tap(zone(BeatPart.p), scroll: true);
      await tap(find.text(t('KONTROL ET', 'CHECK')));
      await tap(find.text(t('DERSİ BİTİR', 'DONE')));
      await tester.pump(const Duration(milliseconds: 450));
      expect(find.byType(ResultScreen), findsOneWidget);
      expect(Progress.i.stars.keys, ['c_kalp']);
      expect(currentLesson()?.id, 'c_kagit');
      expect(Progress.i.goldHearts, 1);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 3));
    });
  }
}
