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
import 'package:rythmo/expanded_locale_codes.dart';
import 'package:rythmo/extras.dart' show ProtocolScreen, pickProtocolRegion;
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
import 'locale_review.dart' show readDrafts;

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
  final available = kAllLangs.map((l) => l.code).toList();
  final langs = only.isEmpty ? available : only.split(',');
  if (!langs.every(available.contains)) throw ArgumentError(only);
  final report = <String, List<String>>{};
  // Çevrilmemiş görünen metinler: Türkçe harf, katalogdaki İngilizce kaynağın aynısı ya da Latin dışı dilde İngilizce kelime dizisi.
  final untranslated = <String, Set<String>>{};
  final catalog = (jsonDecode(File('i18n/rework_catalog.json').readAsStringSync()) as List).cast<Map<String, dynamic>>();
  final drafts = readDrafts(langs.where(kDraftCatalogCodes.contains), catalog);
  setUpAll(() => installLocaleReview(drafts));

  tearDownAll(() {
    installLocaleReview({});
    final bad = report.entries.where((e) => e.value.isNotEmpty).toList();
    // ignore: avoid_print
    print('\n=== Taşma raporu: ${langs.length} dil, ${bad.length} dilde sorun ===');
    for (final e in bad) {
      // ignore: avoid_print
      print('${e.key}:\n  ${e.value.toSet().join('\n  ')}');
    }
    Directory('build').createSync(recursive: true);
    File('build/i18n_overflow.json').writeAsStringSync(const JsonEncoder.withIndent('  ').convert({for (final e in report.entries) e.key: e.value.toSet().toList()}));
    final leaks = untranslated.entries.where((e) => e.value.isNotEmpty).toList();
    // ignore: avoid_print
    print('\n=== Çevrilmemiş görünen metinler: ${leaks.length} dilde ===');
    for (final e in leaks) {
      // ignore: avoid_print
      print('${e.key}:\n  ${e.value.join('\n  ')}');
    }
    File('build/i18n_untranslated.json').writeAsStringSync(const JsonEncoder.withIndent('  ').convert({for (final e in leaks) e.key: e.value.toList()}));
    expect(bad.map((e) => e.key), isEmpty, reason: 'build/i18n_overflow.json');
  });

  for (final code in langs) {
    testWidgets('taşma ($code)', (tester) async {
      await tester.runAsync(_fonts);
      SharedPreferences.setMockInitialValues({});
      await tester.runAsync(Progress.i.load);
      final strings = drafts[code] ?? (code == 'en' || code == 'tr' ? <String, Object?>{} : (jsonDecode(File('assets/i18n/$code.json').readAsStringSync()) as Map).cast<String, Object?>());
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
        const height = int.fromEnvironment('HEIGHT', defaultValue: 740);
        tester.view.physicalSize = Size(width.toDouble(), height.toDouble());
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
          final source = d.toString().split('\n').firstWhere(
            (line) => line.contains('.dart:'),
            orElse: () => '',
          );
          issues.add('$screen: ${s.split('\n').first} ${source.trim()}');
        } else if (!s.contains('MissingPluginException')) {
          issues.add('$screen: HATA ${s.split('\n').first}');
        }
      };
      try {

        final leaks = untranslated.putIfAbsent(code, () => {});
        final englishOnly = {for (final e in catalog) if (strings[e['k']] is String && strings[e['k']] != e['en']) (e['en'] as String).trim()};
        final nonLatin = const {'ar', 'hi', 'ja', 'ko', 'ru', 'zh-Hans', 'zh-Hant', 'he', 'el', 'th', 'uk', 'bn', 'ur'}.contains(code);
        // Ürün ve tıbbi kısaltmalar her dilde aynı kalır.
        final keep = RegExp(r'^(Rhythmo|Pro|PRO|Atlas|ECG|EKG|QRS|AV|SVT|VT|VF|PEA|AED|ACLS|ERC|AHA|XP|Torsades de Pointes|mm/s|bpm|Wenckebach|Mobitz)$');
        void scan(String screen) {
          for (final el in find.byType(RichText).evaluate()) {
            final s = (el.widget as RichText).text.toPlainText().trim();
            if (s.isEmpty || keep.hasMatch(s)) continue;
            String? why;
            if (RegExp('[ğışĞİŞ]').hasMatch(s)) {
              why = 'Türkçe';
            } else if (englishOnly.contains(s)) {
              why = 'İngilizce kaynak';
            } else if (nonLatin && RegExp(r'\b[A-Za-z]{3,}\s+[a-z]{3,}\b').hasMatch(s)) {
              why = 'İngilizce kelimeler';
            }
            if (why != null) leaks.add('$screen [$why]: ${s.length > 120 ? s.substring(0, 120) : s}');
          }
        }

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
          expect(Directionality.of(tester.element(find.byWidget(home).first)),
              Lang.i.rtl ? TextDirection.rtl : TextDirection.ltr, reason: '$code/$name');
          if (then != null) await then();
          await tester.pump(const Duration(seconds: 1));
          if (code != 'en' && code != 'tr') scan(name);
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
        final current = find.byKey(ValueKey('lesson-node-${currentLesson()!.id}'));
        for (var i = 0; i < 8 && current.hitTestable().evaluate().isEmpty; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(current.hitTestable(), findsOneWidget, reason: 'Sıradaki ders ekranda görünmeli');
        final savedStars = Map.of(p.stars);
        p.stars.clear();
        await show('ders paneli', tab(const PathPage()), then: () async {
          final node = find.byKey(const ValueKey('lesson-node-c_kalp'));
          await tester.scrollUntilVisible(node, 100, scrollable: find.byType(Scrollable).first);
          await tester.pump();
          await tester.tap(node);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          final start = find.descendant(of: find.byType(BottomSheet), matching: find.byType(PuffButton));
          await tester.ensureVisible(start);
          await tester.pump();
          expect(start.hitTestable(), findsOneWidget);
        });
        p.stars.addAll(savedStars);
        await show('atlas', tab(const AtlasPage()));
        await show('ritim kartı', RhythmDetailScreen(r: rhythmById('mobitz2')!));
        await show('kaynaklar', const SourcesScreen());
        await show('şerit karşılaştırması', tab(ListView(children: [
          RhythmComparison(rhythm: rhythmById('af')!, other: rhythmById('flutter')!),
        ])));
        await show('alıştırma', tab(const PracticePage()));
        await show('sıralama', tab(const BoardPage(active: true)));
        await show('profil', tab(const ProfilePage()));
        await show('protokol', const ProtocolScreen());
        await showDialogFrom('ülke seçimi', (context) => pickProtocolRegion(context, firstAsk: true), find.byIcon(Icons.public_rounded));
        await show('vaka', LessonScreen(lesson: kAllLessons.firstWhere((l) => l.kind == LessonKind.caseDrill)));
        p.pro = true;
        await show('ritim kartı (Pro)', RhythmDetailScreen(r: rhythmById('vt')!));
        p.pro = false;
        final rl = kAllLessons.firstWhere((l) => l.id == 'r_sinBrady');
        final intro = kAllLessons.firstWhere((l) => l.guidedIntro);
        await show('ilk ders', LessonScreen(lesson: intro), then: () async {
          final plan = conceptPlan(intro)!;
          for (final page in plan.pages.take(plan.groups.first)) {
            screen = 'ilk ders · ${page.title}';
            expect(find.text(page.title), findsOneWidget);
            if (code != 'en' && code != 'tr') scan(screen);
            final last = page == plan.pages[plan.groups.first - 1];
            await tester.tap(find.text(last ? t('ŞİMDİ SEN DENE', 'CONTINUE TO QUESTIONS') : t('DEVAM', 'CONTINUE')));
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 350));
          }
          screen = 'ilk ders · soru';
        });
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
          title: t('Bir üst lige çıktın: {0}!', 'Promoted to {0}!', ['Gold']),
          body: t('Geçen hafta {0} XP kazandın. Bu hafta daha güçlü rakiplerle yarışacaksın.', 'You earned {0} XP last week. Tougher rivals await in your new league!', [123]),
        ), find.text(t('Bir üst lige çıktın: {0}!', 'Promoted to {0}!', ['Gold'])));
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
        Store.i
          ..offering = Offering('default', '', const {}, [
            pkg(r'$rc_monthly', PackageType.monthly, 'rythmo.monthly', 199.99, 'P1M'),
            Package(r'$rc_annual', PackageType.annual,
                StoreProduct('rythmo.yearly', '', '', 1299.99, '₺1299.99', 'TRY', subscriptionPeriod: 'P1Y',
                    introductoryPrice: const IntroductoryPrice(649.99, '₺649.99', 'P1Y', 1, PeriodUnit.year, 1)),
                ctx),
          ])
          ..introEligible = {'rythmo.yearly'};
        await show('Pro (indirim)', const PaywallScreen());
        Store.i.introEligible = const {};
        await show('ana sayfa', const HomeShell());
        await show('açılış', const SplashScreen());
        await show('karşılama', const WelcomeScreen());
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 3));
      } finally {
        FlutterError.onError = old;
      }
    });
  }
}
