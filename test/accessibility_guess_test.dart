import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/course.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/rhythms.dart';
import 'package:rythmo/screens_lesson.dart';
import 'package:rythmo/state.dart';
import 'package:rythmo/strip.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Şeridin ekran okuyucu metni ölçütleri verir, ritmin adını vermez', () {
    for (final code in ['tr', 'en']) {
      Lang.i.code = code;
      for (final r in kRhythms) {
        final label = stripSemanticsLabel(r.id);
        expect(label, contains(r.qrs), reason: '${r.id} ($code)');
        expect(label.toLowerCase(), isNot(contains(r.englishName.toLowerCase())), reason: '${r.id} ($code) adı söylüyor');
        if (code == 'tr') {
          expect(label.toLowerCase(), isNot(contains(r.name.toLowerCase())), reason: '${r.id} adı söylüyor');
        }
      }
    }
  });

  test('Doğru tahmin ritmi yarın tekrar sorulacak şekilde hata defterine yazar', () async {
    SharedPreferences.setMockInitialValues({});
    await Progress.i.load();
    Progress.i.review.clear();
    Progress.i.recordAnswer('af', true);
    expect(Progress.i.review.containsKey('af'), isFalse);
    Progress.i.noteGuess('af');
    expect(Progress.i.review['af']?.$1, 0);
    expect(Progress.i.reviewDue, isNot(contains('af')), reason: 'bugün değil, yarın gelir');
  });

  testWidgets('"Tahmin ediyorum" ile doğru cevap: not gösterilir, soru sonda bir kez daha gelir', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.runAsync(Progress.i.load);
    Lang.i.code = 'tr';
    Progress.i
      ..pro = false
      ..sfx = false
      ..haptics = false;
    final lesson = kAllLessons.firstWhere((l) => l.id == 'c_kagit');
    await tester.pumpWidget(MaterialApp(home: LessonScreen(lesson: lesson)));
    await tester.pump(const Duration(seconds: 1));
    for (var i = 0; i < conceptPlan(lesson)!.groups.first; i++) {
      await tester.tap(find.textContaining(RegExp('DEVAM|ANLADIM')).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    final total = conceptPlan(lesson)!.questions.length;
    final state = tester.state(find.byType(LessonScreen)) as dynamic;
    await tester.tap(find.text(state.debugAnswerText as String).first);
    await tester.pump();
    await tester.tap(find.text('Emin değilim, tahmin ediyorum'));
    await tester.pump();
    await tester.tap(find.text('KONTROL ET'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Doğru, ama tahmindi. Bunu sana tekrar soracağım.'), findsOneWidget);
    expect((state.debugQueueLength as int), total + 1);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });
}
