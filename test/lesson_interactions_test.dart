import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/course.dart';
import 'package:rythmo/extras.dart' show QuestionView;
import 'package:rythmo/l10n.dart';
import 'package:rythmo/lesson_interactions.dart';
import 'package:rythmo/rhythm_lesson_cases.dart';
import 'package:rythmo/rhythm_lesson_hooks.dart';
import 'package:rythmo/rhythms.dart';
import 'package:rythmo/screens_lesson.dart';
import 'package:rythmo/state.dart';
import 'package:rythmo/strip.dart';
import 'package:rythmo/teach.dart';
import 'package:rythmo/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../tool/lesson_demo_steps.dart';

void main() {
  setUp(() => Lang.i.code = 'tr');
  tearDown(() => Lang.i.code = 'en');

  for (final rhythm in trRhythms) {
    test('${rhythm.id}: hook, reading, recall, comparison, field and review', () {
      final lesson = kAllLessons.singleWhere(
        (lesson) => lesson.rhythmId == rhythm.id,
      );
      final plan = rhythmPlan(lesson)!;
      _checkPacing(plan);
      final authored = rhythmTeachGroups(
        rhythm,
        withField: true,
      ).expand((group) => group);
      expect(
        plan.pages.map((page) => page.points).toList(),
        equals(authored.map((page) => page.points).toList()),
      );
      expect(plan.pages.first.titleRhythmId, rhythm.id);
      expect(plan.pages.first.lead, isNotEmpty);
      expect(plan.questions.where((q) => q.kind == QKind.trace), isEmpty);
      final example = trRhythmExamples[rhythm.id]!;
      expect(plan.pages.first.points, contains(example.reading));
      expect(plan.questions.first.prompt, example.prompt);
      final applied = plan.questions.singleWhere((q) => q.prompt == example.prompt);
      expect(applied.options[applied.answer], example.right);
      expect(applied.explain, trWorkedAnswers[rhythm.id] ?? example.reading);
      if (trWorkedAnswers.containsKey(rhythm.id)) expect(applied.stripId, isNull);
      expect(plan.questions.where((q) => q.kind == QKind.measure), isEmpty);
      final taught = {...learnedRhythms(), rhythm.id};
      final comparisonPage = plan.pages.singleWhere((page) => page.visual == TeachVisual.compare);
      expect(comparisonPage.points, contains(rhythm.trap));
      final gate = plan.gates[plan.groups.length - 3];
      expect(plan.questions[gate].kind, QKind.comparison);
      for (final q in plan.questions) {
        expect(q.optionRhythmIds, everyElement(isIn(taught)));
      }
      final checklist = plan.pages.singleWhere(
        (page) => page.title == '5 adımda oku',
      );
      expect(checklist.steps, hasLength(5));
      final reader = QuizBuilder(trRhythms);
      final readingGate = plan.gates[1];
      final taughtPages = plan.pages.take(plan.groups[0] + plan.groups[1]);
      expect(taughtPages, contains(checklist));
      for (var step = 0; step < checklist.steps.length; step++) {
        final q = reader.readingFinding(rhythm, step);
        expect(plan.questions.take(readingGate).map((item) => item.prompt), isNot(contains(q.prompt)));
        if (q.stripId != null && q.seed == checklist.seeds.single) {
          expect(q.explain, checklist.steps[step], reason: '${rhythm.id} / $step');
        }
        expect(q.explain, isNotEmpty);
      }
      expect(plan.pages.singleWhere((page) => page.recall).lead, isNotEmpty);
      final patient = plan.pages.singleWhere((page) => page.title == 'Hastada ne görürsün?');
      final patientGroup = plan.groups.length - 2;
      expect(plan.questions[plan.gates[patientGroup]].explain, patient.lead);
      expect(patient.lead, isNotEmpty);
      expect(
        plan.pages.any((page) => page.title == 'Sahada ne yapılır?'),
        isTrue,
      );
      expect(
        plan.questions.where((question) => question.kind == QKind.order).length,
        rhythm.id == 'nsr' ? 1 : 0,
      );
      final comparison = plan.questions.singleWhere(
        (question) => question.kind == QKind.comparison,
      );
      expect(
        comparison.pickIds,
        unorderedEquals([rhythm.id, rhythm.comparison!.id]),
      );
      expect(comparison.pickIds[comparison.answer], rhythm.id);
      expect(comparison.prompt, trComparisonPrompts[rhythm.id]);
      expect(comparison.prompt, isNot(contains(rhythm.clue)));
      final tips = plan.pages.singleWhere((page) => page.title == 'Ayırt etme ipuçları');
      expect(tips.visual, TeachVisual.strip);
      expect(tips.stripId, rhythm.id);
      expect(tips.seeds, comparison.pickSeeds.take(1));
      final retry = comparison.asRetry(reorder: true);
      expect(retry.answer, isNot(comparison.answer));
      expect(retry.pickIds[retry.answer], rhythm.id);
      expect(retry.retry, isTrue);
      expect(
        plan.questions.map((question) => question.kind).toSet().length,
        greaterThanOrEqualTo(rhythm.identifiable ? 3 : 2),
      );
      final scenario = (rhythm.scenario ?? rhythmLessonCase(rhythm.id))!;
      final question = plan.questions.singleWhere(
        (question) => question.prompt == scenario.prompt,
      );
      expect(question.options[question.answer], scenario.options.first);
      if (const bool.fromEnvironment('RYTHMO_LESSON_REPORT')) {
        final types = plan.questions
            .map((question) => question.kind)
            .toSet()
            .length;
        // A machine-readable row for the rework report.
        // ignore: avoid_print
        print(
          '| ${rhythm.name} | ${plan.pages.length} | ${plan.questions.length} | $types |',
        );
      }
    });
  }

  test('Her ritmin kendine özgü hasta sorusu vaka anlatımından sonra gelir', () {
    final prompts = <String>{};
    for (final lesson in kAllLessons.where((l) => l.kind == LessonKind.rhythm)) {
      final plan = rhythmPlan(lesson)!;
      final patient = plan.pages.indexWhere((p) => p.title == 'Hastada ne görürsün?');
      final group = plan.groups.length - 2;
      expect(plan.groups.take(group + 1).reduce((a, b) => a + b), patient + 1);
      final question = plan.questions[plan.gates[group]];
      expect(prompts.add(question.prompt), isTrue, reason: lesson.id);
      expect(question.tag, lesson.rhythmId);
    }
    expect(prompts, hasLength(trRhythms.length));
  });

  test('All concept lessons are paced in introductory units', () {
    for (final language in ['tr', 'en']) {
      Lang.i.code = language;
      for (final lesson in kAllLessons.where(
        (entry) => entry.kind == LessonKind.concept,
      )) {
        final plan = conceptPlan(lesson)!;
        if (!lesson.guidedIntro) _checkPacing(plan);
        if (language == 'tr' && lesson.id == 'c_kagit') {
          expect(plan.gates, [0, 4, 9]);
          expect(plan.questions[3].kind, QKind.measure);
          expect(plan.questions[8].options[plan.questions[8].answer], 'QT aralığını');
          expect(plan.questions[9].prompt, contains('50 mm/sn'));
          expect(plan.questions.last.options[plan.questions.last.answer], 'PR normal, QRS geniş.');
        }
        if (language == 'tr' && lesson.id == 'c_okuma') {
          expect(plan.gates, [0, 3, 7, 9, 11]);
          expect(plan.questions[6].options[plan.questions[6].answer], '90/dk');
          expect(plan.questions[8].options[plan.questions[8].answer], 'Kulakçıklar 100/dk, karıncıklar 50/dk');
          expect(plan.questions[9].prompt, contains('dolaşımın'));
          expect(plan.questions[11].stripId, 'sinBrady');
        }
        if (lesson.id == 'c_kalp') {
          expect(plan.questions.first.kind, QKind.text);
          expect(plan.questions.last.kind, QKind.strip);
          expect(plan.pages.skip(4).take(6).map((p) => p.beatPart), BeatPart.values);
          expect(plan.groups, [2, 2, 3, 3, 1]);
          expect(plan.pages.last.recall, isTrue);
          expect(plan.gates, [0, 2, 7, 13, 17]);
          expect(plan.questions.where((q) => q.kind == QKind.trace && q.options.length == 6).map((q) => q.answer),
              unorderedEquals(BeatPart.values.map((part) => part.index)));
          for (final entry in plan.questions.indexed.where((e) => e.$2.kind == QKind.trace && e.$2.options.length == 6)) {
            final (index, question) = entry;
            final taught = plan.gates.where((gate) => gate <= index).length;
            final shown = plan.groups.take(taught).reduce((a, b) => a + b);
            expect(question.kind, QKind.trace);
            expect(plan.pages.take(shown).map((p) => p.beatPart), contains(BeatPart.values[question.answer]));
          }
        }
        expect(
          plan.pages.map((page) => page.points).toList(),
          equals(conceptPages(lesson.id).map((page) => page.points).toList()),
        );
      }
    }
  });

  testWidgets('The three paper explanations stay under one heading at 320 dp', (
    tester,
  ) async {
    _smallViewport(tester);
    await _startLesson(tester, 'c_kagit', textScale: 1.5);
    final section = find.byType(TeachView);
    final first = tester.widget<TeachView>(section).page;
    final title = find.text(first.title);
    final titleTop = tester.getTopLeft(title).dy;
    expect(first.points, hasLength(3));
    expect(find.byType(Scrollbar), findsOneWidget);
    for (final point in first.points) {
      final text = find.text(point);
      await tester.scrollUntilVisible(
        text,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      final viewport = tester.getRect(find.byType(Scrollable).first);
      expect(viewport.contains(tester.getCenter(text)), isTrue, reason: point);
      expect(tester.widget<TeachView>(section).page.title, first.title);
      expect(tester.getTopLeft(title).dy, titleTop);
      expect(
        tester.getCenter(text).dy,
        greaterThan(tester.getBottomLeft(title).dy),
      );
      expect(tester.takeException(), isNull);
    }
    await tester.tap(_teachingButton);
    await _settleTransition(tester);
    expect(tester.widget<TeachView>(section).page.title, isNot(first.title));
    expect(find.text(first.points.last), findsNothing);
  });

  testWidgets('Trace zones keep their time order in a right-to-left layout', (
    tester,
  ) async {
    _smallViewport(tester);
    int? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => ReferenceTraceChoices(
                choices: const ['One', 'Two', 'Three'],
                selected: selected,
                revealed: selected == null ? null : 0,
                onSelect: (index) => setState(() => selected = index),
              ),
            ),
          ),
        ),
      ),
    );
    final first = find.bySemanticsLabel('One');
    final second = find.bySemanticsLabel('Two');
    expect(tester.getCenter(first).dx, lessThan(tester.getCenter(second).dx));
    await tester.tap(second);
    await tester.pump();
    expect(selected, 1);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Each waveform example keeps its description beside its strip', (
    tester,
  ) async {
    _smallViewport(tester);
    final rhythm = rhythmById('vf')!;
    final page = rhythmTeachGroups(rhythm, withField: true)
        .expand((group) => group)
        .singleWhere((page) => page.visual == TeachVisual.variants);
    await _mountTeachingPage(tester, page);

    expect(page.variants, hasLength(3));
    for (final (index, variant) in page.variants.indexed) {
      final note = find.text(variant.note);
      await tester.scrollUntilVisible(
        note,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      final card = find.ancestor(of: note, matching: find.byType(Panel));
      final strip = find.descendant(of: card, matching: find.byType(EcgStrip));
      expect(
        find.descendant(of: card, matching: find.text(variant.name)),
        findsOneWidget,
      );
      expect(tester.widget<EcgStrip>(strip).seed, page.seeds[index]);
      expect(
        tester.getTopLeft(note).dy,
        greaterThan(tester.getBottomLeft(strip).dy),
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Türkçe ritim adımları baştan açıktır ve tek tek kapatılabilir', (tester) async {
    final page = rhythmTeachGroups(rhythmById('nsr')!, withField: true)
        .first.singleWhere((p) => p.steps.length == 5);
    await _mountTeachingPage(tester, page);
    expect(find.text(page.steps.first), findsOneWidget);
    final first = find.text('1 · Hız');
    await tester.ensureVisible(first);
    await tester.tap(first);
    await _settleTransition(tester);
    expect(find.text(page.steps.first), findsNothing);
    expect(find.text(page.steps[1]), findsOneWidget);
  });

  testWidgets('Sayım örneği büyütülünce aynı altı saniyelik kayıt kaydırılır', (tester) async {
    _smallViewport(tester);
    final page = rhythmTeachGroups(rhythmById('af')!, withField: true)
        .first.singleWhere((p) => p.steps.length == 5);
    await _mountTeachingPage(tester, page);
    final strip = find.byType(EcgStrip);
    final original = tester.widget<EcgStrip>(strip);
    expect(original.window, 6);
    expect(original.seed, 2);
    final button = find.text('Kareleri büyüt');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await _settleTransition(tester);
    final zoom = find.descendant(of: strip, matching: find.byType(SingleChildScrollView));
    final scroller = find.descendant(of: zoom, matching: find.byType(Scrollable));
    await tester.ensureVisible(zoom);
    await _settleTransition(tester);
    await tester.drag(zoom, const Offset(-130, 0));
    await _settleTransition(tester);
    expect(tester.state<ScrollableState>(scroller).position.pixels, greaterThan(0));
    await tester.ensureVisible(find.text('Şeridin tamamını göster'));
    await tester.tap(find.text('Şeridin tamamını göster'));
    await _settleTransition(tester);
    expect(zoom, findsNothing);
    expect(tester.widget<EcgStrip>(strip).window, original.window);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sınavda ve tekrarda hız sorusu aynı altı saniyeyi gösterir', (tester) async {
    final q = QuizBuilder(trRhythms).readingFinding(rhythmById('af')!, 0);
    for (final item in [q, q.asRetry(reorder: true)]) {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: ListView(children: [
        QuestionView(q: item, selected: null, onSelect: (_) {}),
      ]))));
      final strip = tester.widget<EcgStrip>(find.byType(EcgStrip));
      expect(strip.window, 6);
      expect(strip.seed, q.seed);
      expect(strip.rhythmId, q.stripId);
    }
  });

  testWidgets('Kare saymadan önce öğrenci işaretli bir ölçüm görür', (tester) async {
    final lesson = kAllLessons.singleWhere((l) => l.id == 'c_kagit');
    final plan = conceptPlan(lesson)!;
    final example = plan.pages.take(plan.groups.first).singleWhere((p) => p.markedSquares > 0);
    await _mountTeachingPage(tester, example);
    expect(tester.widget<ReferenceMeasureStrip>(find.byType(ReferenceMeasureStrip)).squares, 4);
    expect(example.points.join(' '), contains('4 × 0,04 = 0,16'));
  });

  testWidgets('Every field step and note remains under the field heading', (
    tester,
  ) async {
    _smallViewport(tester);
    final rhythm = rhythmById('sinPause')!;
    final page = rhythmTeachGroups(
      rhythm,
      withField: true,
    ).expand((group) => group).singleWhere((page) => page.footnotes.isNotEmpty);
    await _mountTeachingPage(tester, page);

    expect(page.steps, equals(rhythm.field!.steps));
    for (final text in [...page.steps, ...page.points, ...page.footnotes]) {
      final item = find.text(text);
      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(item, 100, scrollable: scrollable);
      await tester.pump();
      expect(
        tester.getRect(scrollable).contains(tester.getCenter(item)),
        isTrue,
        reason: text,
      );
      expect(tester.widget<TeachView>(find.byType(TeachView)).page, same(page));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Measurement markers align with the reference ECG grid', (
    tester,
  ) async {
    _smallViewport(tester);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: ReferenceMeasureStrip(squares: 4)),
      ),
    );
    final trace = tester.getRect(find.byType(EcgStrip));
    final markers = find.descendant(
      of: find.byType(ReferenceMeasureStrip),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is ColoredBox &&
            widget.child is SizedBox &&
            (widget.child! as SizedBox).width == 2,
      ),
    );
    expect(markers, findsNWidgets(2));
    final plotWidth = trace.width - 2 * EcgStrip.frameWidth;
    expect(
      tester.getCenter(markers.last).dx - tester.getCenter(markers.first).dx,
      closeTo(plotWidth * .16, .01),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Recall hides its clue until the learner opens it', (
    tester,
  ) async {
    _smallViewport(tester);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TeachView(
            page: TeachPage(
              'Mekanizma',
              ['Mekanizma açıklaması.'],
              lead: 'Hatırlanacak kısa ipucu.',
              leadTitle: 'Aklında tut',
              recall: true,
            ),
            color: Colors.green,
          ),
        ),
      ),
    );
    expect(find.text('Hatırlanacak kısa ipucu.'), findsNothing);
    await tester.tap(find.text('İpucunu hatırla'));
    await _settleTransition(tester);
    expect(find.text('Hatırlanacak kısa ipucu.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('A learner can correct the step order and submit it', (
    tester,
  ) async {
    final lesson = await _startLesson(tester, 'r_nsr');
    await _advanceTeaching(tester);
    await _answerChoice(tester);

    await _advanceTeaching(tester);
    await _skipUntil(tester, find.byType(ReadingOrderChoices));
    final order = _answer(lesson).split(' → ');
    await tester.tap(find.text(order.last));
    await tester.pump();
    await tester.tap(find.text('Son adımı geri al'));
    await tester.pump();
    for (final step in order) {
      await tester.tap(find.text(step));
      await tester.pump();
    }
    expect(find.text('1. ${order.first}'), findsOneWidget);
    await tester.tap(find.text('KONTROL ET'));
    await _settleTransition(tester);
    expect(find.textContaining('Önce hıza ve düzene bak.'), findsOneWidget);
    expect(find.textContaining('Doğru cevap:'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Side-by-side strips accept a tap on the trace itself', (
    tester,
  ) async {
    final lesson = await _startLesson(tester, 'r_sinPause');
    final comparison = find.text(trComparisonPrompts['sinPause']!);
    await _skipUntil(tester, comparison);
    final strips = find.byType(EcgStrip);
    expect(strips, findsNWidgets(2));
    expect(
      tester.getTopLeft(strips.first).dy,
      tester.getTopLeft(strips.last).dy,
    );
    await tester.tap(_answer(lesson) == 'A' ? strips.first : strips.last);
    await tester.pump();
    await tester.tap(find.text('KONTROL ET'));
    await _settleTransition(tester);
    expect(find.textContaining('Doğru cevap:'), findsNothing);
    expect(find.text('DEVAM').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'A missed question returns once at the end with reordered choices',
    (tester) async {
      final lesson = await _startLesson(tester, 'c_kagit');
      await _advanceTeaching(tester);
      await tester.tap(find.text('0,20 sn'));
      await tester.pump();
      await tester.tap(find.text('KONTROL ET'));
      await _settleTransition(tester);
      expect(find.textContaining('Doğru cevap:'), findsOneWidget);
      await tester.tap(find.text('DEVAM').hitTestable());
      await _settleTransition(tester);
      final review = find.text('Son tur · Bir kez daha');
      await _skipUntil(tester, review);
      expect(review, findsOneWidget);
      expect(_answer(lesson), '0,04 sn');
      await tester.tap(find.text('0,20 sn'));
      await tester.pump();
      await tester.tap(find.text('KONTROL ET'));
      await _settleTransition(tester);
      await tester.tap(find.text('DEVAM').hitTestable());
      await _settleTransition(tester);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(ResultScreen), findsOneWidget);
      expect(review, findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 3));
    },
  );

  test('Eksik ilerleme kaydında sınav yalnızca tamamlanan ritimleri kullanır', () async {
    SharedPreferences.setMockInitialValues({'done': ['r_nsr:3', 'r_sinBrady:3']});
    await Progress.i.load();
    addTearDown(() async {
      SharedPreferences.setMockInitialValues({});
      await Progress.i.load();
    });
    for (final id in ['v_sinus', 'final']) {
      final lesson = kAllLessons.singleWhere((entry) => entry.id == id);
      final questions = buildQuestions(lesson);
      expect(questions.length, lesson.count);
      for (final q in questions) {
        expect([q.tag, ...q.pickIds, ...q.optionRhythmIds], everyElement(isIn(['nsr', 'sinBrady'])));
      }
    }
  });

  for (final id in ['v_sinus', 'final']) {
    testWidgets('$id awards and saves stars after the last answer', (
      tester,
    ) async {
      _smallViewport(tester);
      final previousLessons = [
        for (final entry in kAllLessons.takeWhile((entry) => entry.id != id))
          if (id != 'final' || !entry.addedLater) '${entry.id}:3',
      ];
      await _startLesson(
        tester,
        id,
        textScale: 1.5,
        savedLessons: previousLessons,
      );
      final lesson = kAllLessons.singleWhere((entry) => entry.id == id);
      expect(isUnlocked(lesson), isTrue);
      for (var answer = 0; answer < lesson.count; answer++) {
        final questionScroll = tester.state<ScrollableState>(
          find.byType(Scrollable).first,
        );
        expect(
          questionScroll.position.pixels,
          0,
          reason: 'Question ${answer + 1}',
        );
        await _answerChoice(tester);
        expect(tester.takeException(), isNull, reason: 'Answer ${answer + 1}');
      }
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(ResultScreen), findsOneWidget);
      expect(Progress.i.stars[id], 3);
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getStringList('done'), contains('$id:3'));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 3));
    });
  }
}

void _checkPacing(LessonPlan plan) {
  expect(plan.questions.length, greaterThanOrEqualTo(8));
  expect(plan.groups, everyElement(inInclusiveRange(1, 2)));
  expect(plan.groups.reduce((a, b) => a + b), plan.pages.length);
  expect(plan.gates.toSet().length, plan.groups.length);
  expect(plan.gates.first, 0);
  expect(plan.gates.last, lessThan(plan.questions.length));
}

void _smallViewport(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(320, 568);
  addTearDown(tester.view.reset);
}

Future<void> _mountTeachingPage(WidgetTester tester, TeachPage page) {
  return tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(1.5)),
        child: child!,
      ),
      home: Scaffold(
        body: TeachView(page: page, color: Colors.green),
      ),
    ),
  );
}

Future<dynamic> _startLesson(
  WidgetTester tester,
  String id, {
  double textScale = 1,
  List<String> savedLessons = const [],
}) async {
  SharedPreferences.setMockInitialValues({'done': savedLessons});
  await tester.runAsync(Progress.i.load);
  Progress.i
    ..pro = true
    ..sfx = false
    ..haptics = false;
  addTearDown(() => Progress.i.pro = false);
  final lesson = kAllLessons.singleWhere((lesson) => lesson.id == id);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: LessonScreen(lesson: lesson),
    ),
  );
  await _settleTransition(tester);
  return tester.state(find.byType(LessonScreen));
}

String _answer(dynamic lesson) => lesson.debugAnswerText as String;

Future<void> _settleTransition(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

final _teachingButton = find
    .textContaining(RegExp(r'^(DEVAM|SORULARA GEÇ|ANLADIM, BAŞLAYALIM)$'))
    .hitTestable();

Future<void> _advanceTeaching(WidgetTester tester) async {
  while (find.byType(TeachView).evaluate().isNotEmpty) {
    await tester.tap(_teachingButton);
    await _settleTransition(tester);
  }
}

Future<void> _answerChoice(WidgetTester tester) async {
  await selectDemoAnswer(tester);
  await tester.tap(find.text('KONTROL ET'));
  await _settleTransition(tester);
  await tester.tap(find.text('DEVAM').hitTestable());
  await _settleTransition(tester);
}

Future<void> _skipUntil(WidgetTester tester, Finder target) async {
  for (var step = 0; step < 40 && target.evaluate().isEmpty; step++) {
    await _advanceTeaching(tester);
    if (target.evaluate().isEmpty) await _answerChoice(tester);
  }
  expect(target, findsOneWidget);
}
