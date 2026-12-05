import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/rhythms.dart';
import 'package:rythmo/rhythm_name.dart';
import 'package:rythmo/screens_atlas.dart';
import 'package:rythmo/rhythm_deep.dart';
import 'package:rythmo/sources.dart';
import 'package:rythmo/state.dart';
import 'package:rythmo/strip.dart';

void main() {
  for (final (locale, tabs) in [
    ('tr', ('Anla', 'Sahada', 'Kaynak', 'Tanı')),
    ('ar', ('الفهم', 'التدبير الميداني', 'المصادر', 'التعرّف')),
    ('de', ('Verstehen', 'Einsatz', 'Quellen', 'Erkennen')),
    ('es', ('Comprender', 'Actuación', 'Fuentes', 'Identificar')),
    ('fr', ('Comprendre', 'Sur le terrain', 'Références', 'Reconnaître')),
    ('hi', ('समझें', 'देखभाल', 'स्रोत', 'पहचानें')),
    ('id', ('Pahami', 'Penanganan', 'Sumber', 'Kenali')),
    ('it', ('Capisci', 'Sul campo', 'Fonti', 'Riconosci')),
    ('ja', ('しくみ', '対応', '出典', '見分け方')),
    ('ko', ('이해하기', '처치', '출처', '구별하기')),
    ('nl', ('Begrijpen', 'Aanpak', 'Bronnen', 'Herkennen')),
    ('pl', ('Mechanizm', 'Postępowanie', 'Źródła', 'Rozpoznawanie')),
    ('pt-BR', ('Entender', 'Conduta', 'Fontes', 'Identificar')),
  ]) {
    for (final (width, scale) in [
      for (final width in [320.0, 360.0, 430.0])
        for (final scale in [1.0, 1.5]) (width, scale),
    ]) {
      testWidgets(
        'Atlas sekmeleri ve tam ad $locale, $width dp, $scale ölçeğe sığar',
        (tester) async {
          final dictionary = locale == 'tr'
              ? const <String, Object?>{}
              : (jsonDecode(File('assets/i18n/$locale.json').readAsStringSync())
                        as Map)
                    .cast<String, Object?>();
          // ignore: invalid_use_of_visible_for_testing_member
          Lang.i.debugUse(locale, dictionary);
          Progress.i.pro = true;
          addTearDown(() {
            Lang.i.code = 'en';
            Progress.i.pro = false;
          });
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(width, 740);
          addTearDown(tester.view.reset);
          final r = rhythmById('af')!;
          await tester.pumpWidget(
            MaterialApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: Directionality(
                  textDirection: Lang.i.rtl
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  child: child!,
                ),
              ),
              home: RhythmDetailScreen(r: r),
            ),
          );
          expect(find.text(r.name), findsOneWidget);
          final name = find.widgetWithText(RhythmNameText, r.name);
          expect(
            find.descendant(of: name, matching: find.text(r.englishName)),
            findsOneWidget,
          );
          expect(find.text(r.variants.last.note), findsOneWidget);
          for (final (tab, content) in [
            (tabs.$1, rhythmDeepFor(r.id)!.remember),
            (tabs.$2, r.field!.key),
            (tabs.$3, sourcesFor(r.id).last.title),
            (tabs.$4, r.variants.last.note),
          ]) {
            final tabFinder = find.text(tab);
            await tester.ensureVisible(tabFinder);
            await tester.pump();
            await tester.tap(tabFinder);
            await tester.pump();
            expect(find.text(content), findsWidgets, reason: tab);
          }
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('The animated strip can be paused and follows reduced motion', (
    tester,
  ) async {
    Lang.i.code = 'en';
    Future<void> show(bool reduceMotion) => tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduceMotion),
          child: const Scaffold(body: EcgStrip(rhythmId: 'nsr', sweep: true)),
        ),
      ),
    );

    await show(false);
    expect(find.byTooltip('Pause strip'), findsOneWidget);
    await tester.tap(find.byTooltip('Pause strip'));
    await tester.pump();
    expect(find.byTooltip('Play strip'), findsOneWidget);
    await tester.tap(find.byTooltip('Play strip'));
    await tester.pump();
    expect(find.byTooltip('Pause strip'), findsOneWidget);
    await show(true);
    expect(find.byTooltip('Pause strip'), findsNothing);
    expect(find.byTooltip('Play strip'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
