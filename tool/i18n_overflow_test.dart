// ignore_for_file: invalid_use_of_visible_for_testing_member
// Her dilde ana ekranları gerçek yazı tipleriyle çizer ve taşan metinleri (RenderFlex overflow) raporlar.
//   flutter test tool/i18n_overflow_test.dart
//   flutter test tool/i18n_overflow_test.dart --dart-define=LANGS=de,ru
// Ekran: 390×844 (iPhone 14/15), en sık kullanılan dar boyutlardan biri.
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart' hide Store;
import 'package:rythmo/cloud.dart';
import 'package:rythmo/course.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/lang_picker.dart';
import 'package:rythmo/names.dart';
import 'package:rythmo/rhythm_comparison.dart';
import 'package:rythmo/rhythms.dart';
import 'package:rythmo/screens_atlas.dart';
import 'package:rythmo/screens_board.dart';
import 'package:rythmo/screens_game.dart';
import 'package:rythmo/screens_home.dart';
import 'package:rythmo/screens_lesson.dart';
import 'package:rythmo/screens_pro.dart';
import 'package:rythmo/screens_profile.dart';
import 'package:rythmo/state.dart';
import 'package:rythmo/store.dart';
import 'package:rythmo/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'lesson_demo_steps.dart';

Future<void> _fonts() async {
  await (FontLoader('Nunito')..addFont(rootBundle.load('assets/fonts/Nunito.ttf'))).load();
  final root = Platform.environment['FLUTTER_ROOT'] ?? '${Platform.environment['USERPROFILE']}/dev/flutter';
  await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(File('$root/bin/cache/artifacts/material_fonts/materialicons-regular.otf').readAsBytesSync())))).load();
  final dir = Directory('build/fonts');
  if (dir.existsSync()) {
    for (final f in dir.listSync().whereType<File>().where((f) => f.path.endsWith('.ttf'))) {
      await (FontLoader(f.uri.pathSegments.last.replaceAll('.ttf', ''))..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())))).load();
    }
  }
}

void main() {
  const only = String.fromEnvironment('LANGS');
  final available = ['en', 'tr', ...kAllLangs.map((l) => l.code).where((c) => File('assets/i18n/$c.json').existsSync())];
  final langs = only.isEmpty ? available : only.split(',').where(available.contains).toList();
  final report = <String, List<String>>{};

  tearDownAll(() {
    final bad = report.entries.where((e) => e.value.isNotEmpty).toList();
    // ignore: avoid_print
    print('\n=== Taşma raporu: ${langs.length} dil, ${bad.length} dilde sorun ===');
    for (final e in bad) {
      // ignore: avoid_print
      print('${e.key}:\n  ${e.value.toSet().join('\n  ')}');
    }
    Directory('build').createSync(recursive: true);
    File('build/i18n_overflow.json').writeAsStringSync(const JsonEncoder.withIndent('  ').convert({for (final e in report.entries) e.key: e.value.toSet().toList()}));
  });

  for (final code in langs) {
    testWidgets('taşma ($code)', (tester) async {
      await tester.runAsync(_fonts);
      SharedPreferences.setMockInitialValues({});
      await tester.runAsync(Progress.i.load);
      final strings = code == 'en' || code == 'tr' ? <String, Object?>{} : (jsonDecode(File('assets/i18n/$code.json').readAsStringSync()) as Map).cast<String, Object?>();
      Lang.i.debugUse(code, strings);
      final p = Progress.i
        ..name = 'Alexandra'
        ..welcomed = true
        ..sfx = false
        ..music = false
        ..haptics = false
        ..xp = 1240
        ..streak = 12
        ..bestStreak = 12
        ..lastDay = Progress.i.today
        ..weekId = Progress.i.currentWeek
        ..weekXp = 260
        ..league = 1
        ..freezes = 2
        ..goldHearts = 1
        ..bestCombo = 12
        ..blitzBest = 23
        ..chestsOpened = 3;
      for (final l in kAllLessons.take(12)) {
        p.stars[l.id] = 3;
      }
      p.questAdd('correct', 7);
      Cloud.debugRows = [BoardEntry('a', 'Maximilian', 1820, 21), BoardEntry('me', p.name, 260, 12), BoardEntry('b', 'Jo', 60, 2)];
      // --dart-define=SMALL=true: en küçük desteklenen iPhone (SE 2./3. nesil, 375×667).
      // --dart-define=TEXT_SCALE=1.3: büyütülmüş sistem yazı boyutu.
      const width = int.fromEnvironment('WIDTH');
      if (width != 0) {
        tester.view.physicalSize = Size(width.toDouble(), 740);
        tester.view.devicePixelRatio = 1;
      } else if (const bool.fromEnvironment('SMALL')) {
        tester.view.physicalSize = const Size(750, 1334);
        tester.view.devicePixelRatio = 2;
      } else {
        tester.view.physicalSize = const Size(1170, 2532);
        tester.view.devicePixelRatio = 3;
      }
      final scale = double.tryParse(const String.fromEnvironment('TEXT_SCALE')) ?? 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(tester.view.reset);

      final issues = report.putIfAbsent(code, () => []);
      var screen = '';
      final old = FlutterError.onError;
      FlutterError.onError = (d) {
        final s = d.exceptionAsString();
        if (s.contains('overflowed')) {
          issues.add('$screen: ${s.split('\n').first}');
        } else if (!s.contains('MissingPluginException')) {
          issues.add('$screen: HATA ${s.split('\n').first}');
        }
      };
      addTearDown(() => FlutterError.onError = old);

      Future<void> show(String name, Widget home, {Future<void> Function()? then}) async {
        screen = name;
        await tester.pumpWidget(MaterialApp(
          key: ValueKey(name),
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          locale: Lang.i.current.locale,
          supportedLocales: [for (final l in kAllLangs) l.locale],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: home,
        ));
        await tester.pump(const Duration(milliseconds: 400));
        if (then != null) await then();
        await tester.pump(const Duration(seconds: 1));
      }

      Widget tab(Widget w) => Scaffold(body: SafeArea(child: w));
      Future<void> showDialogFrom(String name, void Function(BuildContext) open, Finder expected) async {
        const key = ValueKey('open-demo-dialog');
        await show(name, Scaffold(body: Builder(builder: (context) =>
          TextButton(key: key, onPressed: () => open(context), child: const Text('›')),
        )), then: () async {
          await tester.tap(find.byKey(key).hitTestable());
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 350));
          expect(expected, findsOneWidget, reason: name);
        });
      }
      await show('yol', tab(const PathPage()));
      await show('atlas', tab(const AtlasPage()));
      await show('ritim kartı', RhythmDetailScreen(r: rhythmById('mobitz2')!));
      await show('kaynaklar', const SourcesScreen());
      await show('şerit karşılaştırması', tab(ListView(children: [
        RhythmComparison(rhythm: rhythmById('af')!, other: rhythmById('flutter')!),
      ])));
      await show('alıştırma', tab(const PracticePage()));
      await show('sıralama', tab(const BoardPage(active: true)));
      await show('profil', tab(const ProfilePage()));
      p.pro = true;
      await show('ritim kartı (Pro)', RhythmDetailScreen(r: rhythmById('vt')!));
      p.pro = false;
      final rl = kAllLessons.firstWhere((l) => l.id == 'r_sinBrady');
      await show('ders girişi', LessonScreen(lesson: rl));
      await show('ders sorusu', LessonScreen(lesson: rl), then: () async {
        // Bulunamayan adım testi çökertmesin; eksik adım rapora yazılır, taşma kontrolü sürer.
        Future<void> tapIf(Finder f, String what) async {
          if (f.evaluate().isEmpty) {
            issues.add('$screen: ADIM YOK ($what)');
            return;
          }
          await tester.tap(f.first, warnIfMissed: false);
          await tester.pump(const Duration(milliseconds: 500));
        }

        await advanceDemoTeaching(tester);
        await selectDemoAnswer(tester);
        await tapIf(find.text(t('KONTROL ET', 'CHECK')), 'kontrol');
      });
      final cl = kAllLessons.firstWhere((l) => l.id == 'c_okuma');
      await show('konu dersi', LessonScreen(lesson: cl));
      final u = unitOf(rl);
      await show('sonuç', ResultScreen(lesson: rl, stars: 3, xp: 48, accuracy: 100, color: u.color, dark: u.dark, showStars: true, chest: true, maxCombo: 9, streakUp: 12, newRhythms: [rhythmById('sinBrady')!], unitLeft: 1, questsJustDone: true));
      await show('başarısız', FailScreen(lesson: rl));
      await show('60 saniye', const BlitzScreen());
      await show('görevler', Scaffold(body: Builder(builder: (c) => TextButton(onPressed: () => showQuests(c), child: const Text('q')))), then: () async {
        await tester.tap(find.text('q'));
        await tester.pump(const Duration(milliseconds: 600));
      });
      await show('rozetler', const BadgesScreen());
      await showDialogFrom('dil seçimi', (context) => pickLanguage(context), find.byType(TextField));
      await showDialogFrom('ad seçimi', (context) => askName(context), find.byType(TextField));
      await showDialogFrom('ödül bildirimi', (context) => celebrate(
        context, icon: Icons.redeem_rounded, color: C.grape,
        title: t('Günün sandığı açıldı!', 'Daily chest opened!'),
        body: t('Günün 3 görevi tamam!', 'All 3 daily quests done!'),
      ), find.text(t('Günün sandığı açıldı!', 'Daily chest opened!')));
      const ctx = PresentedOfferingContext('default', null, null);
      Package pkg(String id, PackageType type, String product, double price, String period) =>
          Package(id, type, StoreProduct(product, '', '', price, '₺${price.toStringAsFixed(2)}', 'TRY', subscriptionPeriod: period), ctx);
      Store.i
        ..offering = Offering('default', '', const {}, [
          pkg(r'$rc_weekly', PackageType.weekly, 'rythmo.weekly', 79.99, 'P1W'),
          pkg(r'$rc_monthly', PackageType.monthly, 'rythmo.monthly', 199.99, 'P1M'),
          pkg(r'$rc_annual', PackageType.annual, 'rythmo.yearly', 1299.99, 'P1Y'),
        ])
        ..loading = false;
      PaywallScreen.hideDebug = true;
      await show('Pro', const PaywallScreen());
      await show('açılış', const SplashScreen());
      await show('karşılama', const WelcomeScreen());
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    });
  }
}
