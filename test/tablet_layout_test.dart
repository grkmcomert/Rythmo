// iPad (dikey/yatay) ve Mac penceresi boyutlarında ana ekranlar taşma ya da hata vermeden çizilir.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/course.dart';
import 'package:rythmo/rhythms.dart';
import 'package:rythmo/screens_atlas.dart';
import 'package:rythmo/screens_home.dart';
import 'package:rythmo/screens_lesson.dart';
import 'package:rythmo/state.dart';
import 'package:rythmo/tablet.dart';
import 'package:rythmo/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const sizes = {
    'iPad 13 dikey': Size(1024, 1366),
    'iPad 13 yatay': Size(1366, 1024),
    'iPad mini yatay': Size(1133, 744),
    'iPad 11 dikey': Size(834, 1194),
    'Mac penceresi': Size(1280, 800),
    'iPad bölünmüş (dar)': Size(507, 1024),
  };

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Progress.i.load();
    Progress.i
      ..welcomed = true
      ..name = 'Test';
  });

  test('tablet ölçüleri', () {
    expect(TabletFrame.isTablet(const Size(430, 932)), isFalse);
    expect(TabletFrame.isTablet(const Size(1024, 1366)), isTrue);
    final (scale, inner) = TabletFrame.layoutFor(const Size(1024, 1366));
    expect(scale, 1.3);
    expect(inner.width, TabletFrame.columnWidth);
  });

  for (final entry in sizes.entries) {
    testWidgets('ekranlar sığar: ${entry.key}', (tester) async {
      tester.view.physicalSize = entry.value * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final screens = <String, Widget>{
        'ana sayfa': const HomeShell(),
        'atlas': const HomeShell(initialTab: 1),
        'sıralama': const HomeShell(initialTab: 3),
        'profil': const HomeShell(initialTab: 4),
        'ritim kartı': RhythmDetailScreen(r: rhythmById('vt')!),
        'ders': LessonScreen(lesson: kAllLessons.first),
      };
      for (final s in screens.entries) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(MaterialApp(
          theme: buildTheme(),
          builder: (context, child) => TabletFrame(child: child!),
          home: s.value,
        ));
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull, reason: '${entry.key} / ${s.key}');
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    });
  }
}
