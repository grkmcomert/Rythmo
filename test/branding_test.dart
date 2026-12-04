import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/screens_home.dart';
import 'package:rythmo/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final returning in [false, true]) {
    testWidgets(
      'Rhythmo appears at launch and inside the app (returning: $returning)',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        await tester.runAsync(Progress.i.load);
        await tester.runAsync(
          () => (FontLoader(
            'Nunito',
          )..addFont(rootBundle.load('assets/fonts/Nunito.ttf'))).load(),
        );
        Lang.i.code = 'tr';
        Progress.i
          ..welcomed = returning
          ..name = returning ? 'Preview' : ''
          ..music = false
          ..sfx = false;
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 568);
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.5)),
              child: child!,
            ),
            home: const SplashScreen(),
          ),
        );
        await tester.pump(const Duration(milliseconds: 2200));
        final title = find.text('Rhythmo');
        expect(find.byType(SplashScreen), findsOneWidget);
        expect(title, findsOneWidget);
        final opacity = find.ancestor(
          of: title,
          matching: find.byType(Opacity),
        );
        expect(tester.widget<Opacity>(opacity.first).opacity, 1);
        expect(tester.takeException(), isNull);

        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump(const Duration(milliseconds: 500));
        expect(
          find.byType(returning ? HomeShell : WelcomeScreen),
          findsOneWidget,
        );
        expect(title, findsWidgets);
        expect(find.text('Rythmo'), findsNothing);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 3));
      },
    );
  }
}
