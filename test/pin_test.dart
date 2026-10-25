// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/cloud.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/screens_home.dart';
import 'package:rythmo/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Profil sekmesine 5 sn basılı tut + 3333: Pro açılır, tekrarında kapanır', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.runAsync(Progress.i.load);
    Lang.i.code = 'tr';
    Progress.i
      ..name = 'Test'
      ..welcomed = true
      ..sfx = false
      ..haptics = false;
    Cloud.debugRows = const [];
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: HomeShell()));
    await tester.pump(const Duration(seconds: 1));

    Future<void> holdAndEnter(String pin, {Duration hold = const Duration(seconds: 5)}) async {
      final g = await tester.startGesture(tester.getCenter(find.text('Profil')));
      await tester.pump(hold);
      await tester.pump(const Duration(milliseconds: 100));
      await g.up();
      await tester.pump(const Duration(milliseconds: 400));
      if (find.byType(TextField).evaluate().isEmpty) return;
      await tester.enterText(find.byType(TextField), pin);
      await tester.tap(find.text('Tamam'));
      await tester.pump(const Duration(milliseconds: 400));
    }

    // Kısa basış PIN açmaz.
    await holdAndEnter('3333', hold: const Duration(seconds: 2));
    expect(find.byType(TextField), findsNothing);
    expect(Progress.i.pro, isFalse);

    // Yanlış PIN değiştirmez.
    await holdAndEnter('1234');
    expect(Progress.i.pro, isFalse);

    await holdAndEnter('3333');
    expect(Progress.i.pro, isTrue);

    // Mağaza aboneliği yokken RevenueCat güncellemesi PIN Pro'yu kapatmaz.
    await Progress.i.setPro(false);
    expect(Progress.i.pro, isTrue);

    await holdAndEnter('3333');
    expect(Progress.i.pro, isFalse);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
