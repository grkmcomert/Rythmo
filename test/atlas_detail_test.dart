import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/rhythms.dart';
import 'package:rythmo/rhythm_name.dart';
import 'package:rythmo/screens_atlas.dart';
import 'package:rythmo/rhythm_deep.dart';
import 'package:rythmo/screens_pro.dart';
import 'package:rythmo/sources.dart';
import 'package:rythmo/state.dart';
import 'package:rythmo/store.dart';
import 'package:rythmo/strip.dart';

void main() {
  Future<void> showReference(
    WidgetTester tester, {
    required bool pro,
    Widget body = const AtlasPage(),
  }) async {
    final progress = Progress.i;
    final previousLanguage = Lang.i.code;
    final previousPro = progress.pro;
    final previousStorePro = progress.storePro;
    final previousPinPro = progress.pinPro;
    final previousLoading = Store.i.loading;
    final previousVariants = progress.variantsSeen.toSet();
    addTearDown(() {
      Lang.i.code = previousLanguage;
      progress
        ..pro = previousPro
        ..storePro = previousStorePro
        ..pinPro = previousPinPro;
      progress.variantsSeen
        ..clear()
        ..addAll(previousVariants);
      Store.i.loading = previousLoading;
    });
    Lang.i.code = 'tr';
    progress
      ..pro = pro
      ..storePro = pro
      ..pinPro = false;
    Store.i.loading = false;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: Scaffold(body: body),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapAtlasRhythm(WidgetTester tester, String id) async {
    final rhythm = rhythmById(id)!;
    final tile = find.widgetWithText(RhythmNameText, rhythm.name);
    await tester.scrollUntilVisible(tile, 240);
    await tester.tap(find.ancestor(of: tile, matching: find.byType(InkWell)).first);
    await tester.pumpAndSettle();
  }

  testWidgets('The five sinus Atlas cards include Field for free accounts', (
    tester,
  ) async {
    await showReference(tester, pro: false);
    for (final id in ['nsr', 'sinBrady', 'sinTachy', 'sinArr', 'sinPause']) {
      await tapAtlasRhythm(tester, id);
      final detail = tester.widget<RhythmDetailScreen>(
        find.byType(RhythmDetailScreen),
      );
      expect(detail.r.id, id);
      final fieldTab = find.text('Sahada');
      expect(fieldTab, findsOneWidget);
      await tester.ensureVisible(fieldTab);
      await tester.tap(fieldTab);
      await tester.pumpAndSettle();
      expect(find.text(detail.r.field!.key), findsOneWidget);
      expect(find.byType(ProTag), findsNothing);
      expect(find.byType(PaywallScreen), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('Other Atlas cards offer Pro after a tap and resume after upgrade', (
    tester,
  ) async {
    await showReference(tester, pro: false);
    final seenBefore = Progress.i.variantsSeen.toSet();
    expect(find.byType(ProTag), findsNothing);
    expect(find.byIcon(Icons.lock_rounded), findsNothing);
    expect(find.byType(PaywallScreen), findsNothing);

    await tapAtlasRhythm(tester, 'af');
    expect(find.byType(PaywallScreen), findsOneWidget);
    expect(find.byType(RhythmDetailScreen), findsNothing);
    expect(Progress.i.variantsSeen, seenBefore);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(AtlasPage), findsOneWidget);
    expect(find.byType(RhythmDetailScreen), findsNothing);

    await tapAtlasRhythm(tester, 'af');
    expect(find.byType(PaywallScreen), findsOneWidget);
    await Progress.i.setPro(true);
    await tester.pumpAndSettle();
    await tester.tap(find.text('DEVAM'));
    await tester.pumpAndSettle();
    expect(find.byType(PaywallScreen), findsNothing);
    expect(
      tester.widget<RhythmDetailScreen>(find.byType(RhythmDetailScreen)).r.id,
      'af',
    );
  });

  testWidgets('Pro members open other Atlas cards directly', (tester) async {
    await showReference(tester, pro: true);
    await tapAtlasRhythm(tester, 'af');
    expect(find.byType(PaywallScreen), findsNothing);
    expect(
      tester.widget<RhythmDetailScreen>(find.byType(RhythmDetailScreen)).r.id,
      'af',
    );
  });

  testWidgets('A lesson can still embed a rhythm reference without the Atlas paywall', (
    tester,
  ) async {
    final rhythm = rhythmById('af')!;
    await showReference(tester, pro: false, body: RhythmIntro(r: rhythm));
    final card = tester.widget<RhythmCard>(find.byType(RhythmCard));
    expect(card.r.id, rhythm.id);
    expect(card.showClue, isTrue);
    expect(find.text(rhythm.clue, findRichText: true), findsOneWidget);
    expect(find.byType(PaywallScreen), findsNothing);
  });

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
    ('ru', ('Понять', 'Тактика', 'Источники', 'Распознать')),
    ('sv', ('Förstå', 'Handläggning', 'Källor', 'Känn igen')),
    ('zh-Hans', ('理解', '现场处理', '参考来源', '识别')),
    ('zh-Hant', ('原理', '現場處置', '參考資料', '辨識')),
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
