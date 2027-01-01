import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/course.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/screens_atlas.dart';
import 'package:rythmo/screens_lesson.dart';
import 'package:rythmo/teach.dart';

Future<void> advanceDemoTeaching(WidgetTester tester) async {
  while (find.byType(TeachView).evaluate().isNotEmpty ||
      find.byType(RhythmIntro).evaluate().isNotEmpty) {
    final labels = {
      t('DEVAM', 'CONTINUE'),
      t('SORULARA GEÇ', 'CONTINUE TO QUESTIONS'),
      t('ANLADIM, BAŞLAYALIM', 'GOT IT, LET’S GO'),
    };
    final next = find.byWidgetPredicate(
      (widget) => widget is Text && labels.contains(widget.data),
    ).hitTestable();
    expect(next, findsOneWidget);
    await tester.tap(next);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }
}

Future<void> selectDemoAnswer(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 400));
  final lesson = tester.state(find.byType(LessonScreen)) as dynamic;
  final answer = lesson.debugAnswerText as String;
  final answerIndex = lesson.debugAnswerIndex as int;
  final answerList = find.byType(ListView).first;
  final viewport = find
      .descendant(of: answerList, matching: find.byType(Scrollable))
      .first;
  final kind = lesson.debugQuestionKind as QKind;
  final options = switch (kind) {
    QKind.order => [for (final step in answer.split(' → ')) find.text(step)],
    QKind.trace => [find.bySemanticsLabel(answer)],
    _ => [find.byKey(ValueKey('lesson-option-$answerIndex'))],
  };
  for (final option in options) {
    await tester.scrollUntilVisible(option, 120, scrollable: viewport);
    await tester.pump();
    await tester.ensureVisible(option);
    await tester.pump();
    final target = (kind == QKind.comparison || kind == QKind.stripPick)
        ? tester.getTopLeft(option) + const Offset(24, 24)
        : tester.getCenter(option);
    await tester.tapAt(target);
    await tester.pump();
  }
}

/// Bir anlatım sayfası ilerler; sıradaki ekran soruysa false döner.
Future<bool> nextDemoPage(WidgetTester tester) async {
  final labels = {
    t('DEVAM', 'CONTINUE'),
    t('SORULARA GEÇ', 'CONTINUE TO QUESTIONS'),
    t('ANLADIM, BAŞLAYALIM', 'GOT IT, LET’S GO'),
  };
  final next = find.byWidgetPredicate((widget) => widget is Text && labels.contains(widget.data)).hitTestable();
  if (next.evaluate().isEmpty) return false;
  await tester.tap(next.first);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  return find.text(t('KONTROL ET', 'CHECK')).evaluate().isEmpty;
}
