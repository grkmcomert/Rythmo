import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/course.dart';
import 'package:rythmo/game.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/rhythm_name.dart';
import 'package:rythmo/screens_game.dart';
import 'package:rythmo/screens_lesson.dart';
import 'package:rythmo/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _day(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

void main() {
  setUp(() => Lang.i.code = 'tr');

  test('Kombo çarpanı: 3 → x2, 5 → x3, 8 → x4', () {
    expect([1, 2, 3, 4, 5, 7, 8, 20].map(comboMultiplier).toList(), [1, 1, 2, 2, 3, 3, 4, 4]);
    expect(answerXp(1), 2);
    expect(answerXp(8), 8);
  });

  test('Günlük görevler tarihten türetilir: aynı gün aynı 3 farklı görev', () {
    final a = questsFor('2026-11-17');
    final b = questsFor('2026-11-17');
    expect(a.map((q) => '${q.key}${q.target}'), b.map((q) => '${q.key}${q.target}'));
    expect(a.map((q) => q.key).toSet().length, 3);
    final days = {for (var i = 1; i <= 20; i++) questsFor('2026-12-${i.toString().padLeft(2, '0')}').map((q) => q.key).join()};
    expect(days.length, greaterThan(3), reason: 'Görevler günden güne değişmeli');
  });

  test('Seri koruma: kaçırılan günü kapatır ve serinin sürmesini sağlar', () async {
    final n = DateTime.now();
    SharedPreferences.setMockInitialValues({'streak': 5, 'lastDay': _day(n.subtract(const Duration(days: 2))), 'freezes': 1});
    await Progress.i.load();
    expect(Progress.i.shownStreak, 5);
    expect(Progress.i.freezes, 0);
    expect(Progress.i.freezeUsed, 1);

    // Koruma yetmiyorsa seri bozulur, koruma harcanmaz.
    SharedPreferences.setMockInitialValues({'streak': 5, 'lastDay': _day(n.subtract(const Duration(days: 4))), 'freezes': 1});
    await Progress.i.load();
    expect(Progress.i.shownStreak, 0);
    expect(Progress.i.freezes, 1);
  });

  test('Lig: eşiği geçen terfi eder, gelmeyen düşer', () async {
    final now = DateTime.now();
    final prev = Progress.weekOf(now.subtract(const Duration(days: 7)));
    SharedPreferences.setMockInitialValues({'weekId': prev, 'weekXp': 200, 'league': 0});
    await Progress.i.load();
    expect(Progress.i.league, 1);
    expect(Progress.i.leagueChange, 1);
    expect(Progress.i.weekId, Progress.i.currentWeek);

    final old = Progress.weekOf(now.subtract(const Duration(days: 28)));
    SharedPreferences.setMockInitialValues({'weekId': old, 'weekXp': 900, 'league': 2});
    await Progress.i.load();
    expect(Progress.i.league, 1, reason: 'Haftalarca gelmeyen eski XP ile terfi etmemeli');
    expect(Progress.i.leagueChange, -1);
  });

  test('Sandık hiç boş çıkmaz; dolu ödülün yerine XP gelir', () async {
    SharedPreferences.setMockInitialValues({'freezes': Progress.maxFreezes, 'goldHearts': Progress.maxGoldHearts});
    await Progress.i.load();
    final rnd = Random(1);
    for (var i = 0; i < 300; i++) {
      final r = rollChest(rnd);
      expect(r.kind, RewardKind.xp);
      expect(r.amount, greaterThan(0));
    }
    expect(questChestRewards(rnd).length, 2);
  });

  test('İlk sandık garantili, sonra şans', () async {
    SharedPreferences.setMockInitialValues({});
    await Progress.i.load();
    expect(chestChance(perfect: false, maxCombo: 0), 1);
    await const Reward(RewardKind.xp, 20).apply();
    expect(Progress.i.chestsOpened, 1);
    expect(chestChance(perfect: false, maxCombo: 0), lessThan(1));
    expect(chestChance(perfect: true, maxCombo: 8), greaterThan(chestChance(perfect: false, maxCombo: 0)));
  });

  test('60 saniye rekoru ve görev ilerlemesi', () async {
    SharedPreferences.setMockInitialValues({});
    await Progress.i.load();
    expect(await Progress.i.finishBlitz(7, 19), isTrue);
    expect(await Progress.i.finishBlitz(5, 15), isFalse);
    expect(Progress.i.blitzBest, 7);
    expect(Progress.i.questValue('blitz'), 2);
    expect(Progress.i.questValue('xp'), 34);
    expect(Progress.i.shownStreak, 1);
  });

  testWidgets('Sonuç ekranı: DEVAM önce sandığı açar, ödül hesaba geçer', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.runAsync(Progress.i.load);
    Progress.i
      ..sfx = false
      ..haptics = false;
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final l = kAllLessons.first;
    await tester.pumpWidget(MaterialApp(
      home: ResultScreen(lesson: l, stars: 3, xp: 30, accuracy: 100, color: Colors.purple, dark: Colors.deepPurple, showStars: true, chest: true, maxCombo: 5, unitLeft: 1),
    ));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Sürpriz sandık!'), findsOneWidget);
    expect(find.text('Bölümü bitirmene sadece 1 ders kaldı!'), findsOneWidget);
    final xpBefore = Progress.i.xp;
    await tester.tap(find.text('DEVAM'));
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text('Sürpriz sandık!'), findsNothing);
    expect(Progress.i.chestsOpened, 1);
    expect(Progress.i.xp + Progress.i.freezes + Progress.i.goldHearts, greaterThan(xpBefore));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('60 saniye: başla, cevapla, süre bitince sonuç ve XP', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.runAsync(Progress.i.load);
    Progress.i
      ..sfx = false
      ..haptics = false;
    for (final id in ['c_kagit', 'c_dalga', 'c_okuma', 'r_nsr', 'r_sinBrady', 'r_sinTachy']) {
      Progress.i.stars[id] = 3;
    }
    expect(blitzReady, isTrue);
    Progress.i.blitzBest = 10;
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: BlitzScreen()));
    await tester.pump();
    await tester.tap(find.text('BAŞLA'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Skor'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 59600));
    final dynamic game = tester.state(find.byType(BlitzScreen));
    final correct = find.byWidgetPredicate((w) => w is RhythmNameText && w.text == game.debugAnswerText);
    await tester.ensureVisible(correct);
    await tester.tap(correct);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Süre doldu!'), findsOneWidget);
    await tester.ensureVisible(find.text('BİR DAHA!'));
    await tester.tap(find.text('BİR DAHA!'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byKey(const ValueKey('blitz-2')), findsOneWidget);
    await tester.pump(const Duration(seconds: 57));
    final wrong = find.byType(RhythmNameText).evaluate().skip(1)
        .map((e) => e.widget as RhythmNameText)
        .firstWhere((w) => w.text != game.debugAnswerText);
    await tester.ensureVisible(find.byWidget(wrong));
    await tester.tap(find.byWidget(wrong));
    await tester.pump();
    expect(find.text('Süre doldu!'), findsOneWidget);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Süre doldu!'), findsOneWidget);
    expect(Progress.i.questValue('blitz'), 2);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
