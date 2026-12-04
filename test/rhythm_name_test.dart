import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/course.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/rhythm_name.dart';
import 'package:rythmo/rhythms.dart';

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
}
