import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/course.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/rhythm_name.dart';
import 'package:rythmo/rhythms.dart';
import 'package:rythmo/screens_lesson.dart';
import 'package:rythmo/state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../tool/lesson_demo_steps.dart';

void main() {
  tearDown(() => Lang.i.code = 'en');

  test('Ritim başlıkları ve cevap kimlikleri aynı ritmi gösterir', () {
    expect(kEnglishNames.keys, unorderedEquals(trRhythms.map((r) => r.id)));
    for (final unit in kUnits) {
      for (final lesson in unit.allLessons.where(
        (l) => l.kind == LessonKind.rhythm,
      )) {
        expect(
          lesson.titleEn,
          kEnglishNames[lesson.rhythmId],
          reason: lesson.id,
        );
      }
    }
    Lang.i.code = 'tr';
    final rhythm = rhythmById('vf')!;
    final builder = QuizBuilder(kRhythms);
    for (final question in [
      builder.nameFromStrip(rhythm),
      builder.clue(rhythm),
    ]) {
      expect(question.optionRhythmId(question.answer), rhythm.id);
      expect(
        question.options,
        question.optionRhythmIds.map((id) => rhythmById(id)!.name),
      );
      expect(question.promptRhythmId, isNull);
      expect(question.asRetry().optionRhythmIds, question.optionRhythmIds);
    }
    expect(builder.stripFromName(rhythm).promptRhythmId, rhythm.id);
  });

  test(
    'İngilizce adlar yalnızca görünen ritimlere eklenir ve uzun ad korunur',
    () {
      Lang.i.code = 'tr';
      const sentence =
          'Polimorfik ventriküler taşikardide ventriküler fibrilasyon görülebilir.';
      final ids = rhythmIdsNamedIn(sentence);
      expect(ids, ['polyVT', 'vf']);
      expect(
        englishRhythmNames(ids, visibleText: sentence),
        'Polymorphic Ventricular Tachycardia, Ventricular Fibrillation',
      );
      expect(rhythmIdsNamedIn('Bu şerit hangi ritmi gösteriyor?'), isEmpty);
      Lang.i.code = 'en';
      expect(englishRhythmNames(const ['polyVT', 'vf']), isEmpty);
    },
  );

  testWidgets(
    'Tam ad dar ekranda Türkçe, Almanca ve sağdan sola Arapça ile okunur',
    (tester) async {
      const english = 'Polymorphic Ventricular Tachycardia';
      for (final (language, name, direction) in [
        ('tr', 'Polimorfik Ventriküler Taşikardi', TextDirection.ltr),
        ('de', 'Polymorphe ventrikuläre Tachykardie', TextDirection.ltr),
        ('ar', 'تسرّع القلب البطيني متعدد الأشكال', TextDirection.rtl),
        ('en', english, TextDirection.ltr),
      ]) {
        Lang.i.code = language;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Directionality(
                textDirection: direction,
                child: MediaQuery(
                  data: const MediaQueryData(
                    textScaler: TextScaler.linear(1.5),
                  ),
                  child: Center(
                    child: SizedBox(
                      width: 136,
                      child: RhythmNameText(name, rhythmId: 'polyVT'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        expect(find.text(name), findsOneWidget);
        expect(find.text(english), findsOneWidget);
        expect(tester.takeException(), isNull, reason: language);
        if (language != 'en') {
          expect(
            tester.getTopLeft(find.text(english)).dy,
            greaterThan(tester.getTopLeft(find.text(name)).dy),
          );
        }
      }
    },
  );

  testWidgets('320 dp ve büyük yazıda uzun cevap ile geri bildirim taşmaz', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.runAsync(Progress.i.load);
    Progress.i
      ..pro = true
      ..sfx = false
      ..haptics = false;
    addTearDown(() => Progress.i.pro = false);
    Lang.i.code = 'tr';
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    final lesson = kAllLessons.firstWhere((item) => item.id == 'r_nsvt');
    Progress.i.stars['r_nsr'] = 3;
    addTearDown(() => Progress.i.stars.remove('r_nsr'));
    final plan = rhythmPlan(lesson)!;
    final initialPages = plan.groups.first;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.5)),
          child: child!,
        ),
        home: LessonScreen(lesson: lesson),
      ),
    );
    for (var page = 0; page < initialPages; page++) {
      await tester.tap(
        find.text(page == initialPages - 1 ? 'SORULARA GEÇ' : 'DEVAM').last,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull, reason: 'öğretim sayfası $page');
    }
    expect(
      find.textContaining(plan.questions.first.prompt),
      findsOneWidget,
      reason: tester
          .widgetList<Text>(find.byType(Text))
          .map((text) => text.data)
          .join(' | '),
    );
    expect(plan.questions.last.optionRhythmIds, contains('nsr'));
    for (var i = 0; i < plan.questions.length - 1; i++) {
      await advanceDemoTeaching(tester);
      await selectDemoAnswer(tester);
      await tester.tap(find.text('KONTROL ET'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('DEVAM').hitTestable());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }
    final labels = find.byWidgetPredicate(
      (widget) =>
          widget is RhythmNameText &&
          widget.rhythmId != null &&
          widget.rhythmId != 'nsvt',
    );
    final options = find
        .ancestor(
          of: labels,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget.key is ValueKey<String> &&
                (widget.key! as ValueKey<String>).value.startsWith(
                  'lesson-option-',
                ),
          ),
        )
        .hitTestable();
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    for (
      var attempt = 0;
      options.evaluate().isEmpty && attempt < 10;
      attempt++
    ) {
      position.jumpTo(
        (position.pixels + 120).clamp(0, position.maxScrollExtent),
      );
      await tester.pump();
    }
    expect(options, findsWidgets);
    await tester.tap(options.first);
    await tester.pump();
    await tester.tap(find.text('KONTROL ET'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Non-Sustained Ventricular Tachycardia'), findsWidgets);
    expect(find.text('DEVAM').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
