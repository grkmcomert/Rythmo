import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/course.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/screens_lesson.dart';
import 'package:rythmo/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Ücretsiz kullanıcı: kalp sayacı +1 kalp teklifini açar, Pro’da sınırsız', (tester) async {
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

    // Anlatım sayfalarını geç.
    double fillWidth() => tester.getSize(find.byKey(const ValueKey('lesson-progress-fill'))).width;
    var lastWidth = fillWidth();
    expect(lastWidth, 0);
    for (var i = 0; i < conceptPlan(lesson)!.groups.first; i++) {
      await tester.tap(find.textContaining(RegExp('DEVAM|ANLADIM')).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(fillWidth(), greaterThan(lastWidth));
      lastWidth = fillWidth();
    }
    expect(find.text('5'), findsOneWidget);

    // Yanlış cevap: kalp 4'e düşer ve + simgesi görünür.
    final options = find.textContaining(RegExp(r'^(0,20 sn|0,10 sn|1 sn)$'));
    await tester.tap(options.first);
    await tester.pump();
    await tester.tap(find.text('KONTROL ET'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(fillWidth(), greaterThan(lastWidth));
    expect(find.text('4'), findsOneWidget);
    expect(find.byIcon(Icons.add_circle_rounded), findsOneWidget);

    // Kalbe dokun: teklif penceresi açılır (testte reklam yok, "hazır değil" metni ve Pro seçeneği görünür).
    await tester.tap(find.text('4'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Bir kalp daha?'), findsOneWidget);
    // Ücretsiz bölümler bitene kadar Pro belli edilmez.
    expect(find.text('SINIRSIZ KALP İÇİN PRO'), findsNothing);
    await tester.tap(find.text('VAZGEÇ'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Bir kalp daha?'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });
}
