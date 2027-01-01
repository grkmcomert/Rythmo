// ignore_for_file: invalid_use_of_visible_for_testing_member
// App Store ekran görüntülerini uygulamanın gerçek ekranlarından üretir, her mağaza dili için:
//   flutter test tool/screenshots_test.dart                              iPhone 6.9" (1290×2796)
//   flutter test tool/screenshots_test.dart --dart-define=DEVICE=ipad    iPad 13"  (2048×2732)
//   flutter test tool/screenshots_test.dart --dart-define=LOCALES=de-DE,ja     (yalnızca seçilenler)
// Başlıklar: i18n/store_screenshot_captions.json.
// Ekranlar o dilde çizilir (assets/i18n).
// Latin dışı yazılar için Noto yazı tipleri build/fonts/ altında olmalı (README > Yerelleştirme).
// Çıktı: build/screenshots/<yerel>/<n>.png (iPad: ipad_<n>.png). JPEG'e çevirip fastlane/screenshots'a koymak için:
//   powershell -File tool/screenshots_export.ps1
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/cloud.dart';
import 'package:rythmo/course.dart';
import 'package:rythmo/extras.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/rhythms.dart';
import 'package:rythmo/screens_atlas.dart';
import 'package:rythmo/screens_home.dart';
import 'package:purchases_flutter/purchases_flutter.dart' hide Store;
import 'package:rythmo/screens_lesson.dart';
import 'package:rythmo/screens_pro.dart';
import 'package:rythmo/store.dart';
import 'package:rythmo/tablet.dart';
import 'package:rythmo/state.dart';
import 'package:rythmo/strip.dart';
import 'package:rythmo/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'lesson_demo_steps.dart';

/// iPad: uygulama 1024×1366 noktalık (13") iPad ekranında, TabletFrame ile çizilir.
const _ipad = String.fromEnvironment('DEVICE') == 'ipad';
const _onlyShot = int.fromEnvironment('SHOT', defaultValue: 0);
const _w = _ipad ? 2048.0 : 1290.0, _h = _ipad ? 2732.0 : 2796.0;
const _dpr = _ipad ? 2.0 : 3.0;
/// Yazı ve kenar ölçüleri iPhone karesine göre yazıldı; iPad'de genişlik oranında büyür.
const _k = _w / 1290.0;
const _prefix = _ipad ? 'ipad_' : '';

/// Mağaza yereli -> uygulama dili.
String appLangOf(String store) {
  if (store.startsWith('en-')) return 'en';
  const map = {'ar-SA': 'ar', 'de-DE': 'de', 'es-ES': 'es', 'es-MX': 'es', 'fr-FR': 'fr', 'fr-CA': 'fr', 'nl-NL': 'nl', 'no': 'nb'};
  return map[store] ?? store;
}

/// Sıralamadaki örnek kişiler: o pazarın tanıdık adları (ilki kullanıcının kendisi).
List<String> _names(String lang) => switch (lang.split('-').first) {
      'tr' => ['Görkem', 'Elif', 'Mert', 'Zeynep', 'Can', 'Ayşe', 'Burak', 'Deniz'],
      'ja' => ['ゆうき', 'さくら', 'はると', 'ひなた', 'そうた', 'めい', 'れん', 'あおい'],
      'ko' => ['지우', '서연', '민준', '하은', '도윤', '수아', '예준', '지민'],
      'zh' => ['小雨', '思琪', '浩然', '子涵', '宇轩', '欣怡', '俊杰', '梓萱'],
      'ar' => ['يوسف', 'مريم', 'عمر', 'ليلى', 'آدم', 'سارة', 'خالد', 'نور'],
      'he' => ['נועם', 'מאיה', 'איתי', 'שירה', 'יונתן', 'נועה', 'אורי', 'תמר'],
      'hi' => ['आरव', 'अनन्या', 'विवान', 'दिया', 'अर्जुन', 'सान्वी', 'कबीर', 'ईशा'],
      'bn' => ['অর্ক', 'তৃষা', 'রিয়াদ', 'নীলা', 'সাকিব', 'মিম', 'তানভীর', 'প্রিয়া'],
      'ru' || 'uk' => ['Артём', 'Аня', 'Максим', 'Соня', 'Иван', 'Катя', 'Даня', 'Лиза'],
      'el' => ['Νίκος', 'Ελένη', 'Γιώργος', 'Μαρία', 'Κώστας', 'Άννα', 'Δημήτρης', 'Σοφία'],
      'th' => ['ภูมิ', 'มายด์', 'ต้น', 'ฟ้า', 'บอส', 'แพรว', 'เจ', 'น้ำ'],
      _ => ['Alex', 'Emma', 'Leo', 'Sara', 'Noah', 'Mia', 'Lucas', 'Nora'],
    };

Future<void> _fonts(String lang) async {
  final primaryFont = switch (lang) {
    'ja' => 'NotoSansJP',
    'zh-Hans' => 'NotoSansSC',
    'zh-Hant' => 'NotoSansTC',
    // Nunito'da yalnızca birkaç Yunan harfi var (μ, Σ): karışık yüz çıkmasın.
    'el' => 'NotoSans',
    _ => null,
  };
  // The Windows test engine can replace some Han glyphs with boxes when CJK
  // is only a fallback. Use the regional face as the primary font in captures.
  final primary = primaryFont == null
      ? rootBundle.load('assets/fonts/Nunito.ttf')
      : File('build/fonts/$primaryFont.ttf').readAsBytes().then(ByteData.sublistView);
  final nunito = FontLoader('Nunito')..addFont(primary);
  final bold = File('build/fonts/$primaryFont-Bold.ttf');
  if (bold.existsSync()) nunito.addFont(Future.value(ByteData.sublistView(bold.readAsBytesSync())));
  await nunito.load();
  final root = Platform.environment['FLUTTER_ROOT'] ??
      (Directory('C:/Users/grkm/AppData/Local/RythmoFlutterSDK/flutter').existsSync()
          ? 'C:/Users/grkm/AppData/Local/RythmoFlutterSDK/flutter'
          : '${Platform.environment['USERPROFILE']}/dev/flutter');
  final icons = File('$root/bin/cache/artifacts/material_fonts/materialicons-regular.otf');
  await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())))).load();
  // Latin dışı yazılar: build/fonts/<Aile>.ttf (Lang'e göre sıralanan kFontFallback aileleri).
  final dir = Directory('build/fonts');
  if (dir.existsSync()) {
    // <Aile>-Bold.ttf varsa aynı aileye kalın yüz olarak eklenir; yoksa başlıklar ince görünür.
    final loaders = <String, FontLoader>{};
    for (final f in dir.listSync().whereType<File>().where((f) => f.path.endsWith('.ttf'))) {
      final fam = f.uri.pathSegments.last.replaceAll('.ttf', '').replaceAll('-Bold', '');
      loaders.putIfAbsent(fam, () => FontLoader(fam)).addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
    }
    for (final l in loaders.values) {
      await l.load();
    }
  }
}

void _setLanguage(String lang) {
  final strings = lang == 'tr' || lang == 'en' ? <String, Object?>{} : (jsonDecode(File('assets/i18n/$lang.json').readAsStringSync()) as Map).cast<String, Object?>();
  Lang.i.debugUse(lang, strings);
}

Future<void> _state(String lang) async {
  SharedPreferences.setMockInitialValues({});
  await Progress.i.load();
  _setLanguage(lang);
  final names = _names(lang);
  final p = Progress.i;
  p
    ..name = names[0]
    ..pro = true
    ..debugHideUnlimited = true
    ..sfx = false
    ..music = false
    ..haptics = false
    ..welcomed = true
    ..xp = 1240
    ..streak = 12
    ..bestStreak = 12
    ..lastDay = p.today
    ..dayXp = 40
    ..dayXpDate = p.today
    ..weekId = p.currentWeek
    ..weekXp = 1240;
  p.stars.clear();
  // İlk dört bölüm bitmiş, sıradaki ders ventriküler bölümde.
  for (final l in kAllLessons.take(17)) {
    p.stars[l.id] = l.id.hashCode.isEven ? 3 : 2;
  }
  Cloud.debugRows = [
    BoardEntry('a', names[1], 1820, 21),
    BoardEntry('b', names[2], 1510, 9),
    BoardEntry('me', p.name, 1240, 12),
    BoardEntry('c', names[3], 1105, 15),
    BoardEntry('d', names[4], 980, 6),
    BoardEntry('e', names[5], 860, 30),
    BoardEntry('f', names[6], 720, 4),
    BoardEntry('g', names[7], 655, 8),
  ];
}

Future<ui.Image> _shoot(WidgetTester tester, GlobalKey key) async {
  final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  return (await tester.runAsync(() => boundary.toImage(pixelRatio: _dpr)))!;
}

final _bgPaint = Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(_w, _h), const [Color(0xFFFF7A90), Color(0xFFE02F58)]);

/// Başlık ve alt başlığı çizer; alt başlığın bittiği yükseklikle döner.
double _paintCaption(Canvas c, (String, String) caption, {required bool rtl}) {
  TextPainter text(String s, double size, int weight, Color color) => TextPainter(
        text: TextSpan(
          text: s,
          style: TextStyle(fontFamily: 'Nunito', fontFamilyFallback: kFontFallback, fontSize: size, fontWeight: FontWeight.values[weight ~/ 100 - 1], color: color, height: 1.15),
        ),
        textAlign: TextAlign.center,
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        maxLines: 3,
      )..layout(maxWidth: _w - 200 * _k);
  // Yazı kenarlara dayanmasın: önce tek satıra sığana kadar küçült, olmazsa iki satıra böl.
  TextPainter fit(String s, double big, double small, double wrapped, int weight, Color color) {
    for (var size = big; size >= small; size -= 2) {
      final p = text(s, size * _k, weight, color);
      if (p.computeLineMetrics().length == 1) return p;
    }
    return text(s, wrapped * _k, weight, color);
  }
  final title = fit(caption.$1, 100, 80, 88, 900, Colors.white);
  final sub = fit(caption.$2, 54, 42, 46, 800, const Color(0xEEFFFFFF));
  final subTop = 130 * _k + title.height + 24 * _k;
  title.paint(c, Offset((_w - title.width) / 2, 130 * _k));
  sub.paint(c, Offset((_w - sub.width) / 2, subTop));
  return subTop + sub.height;
}

/// Pazarlama karesi: üstte başlık, altta yuvarlatılmış köşeli uygulama ekranı.
Future<void> _compose(ui.Image shot, (String, String) caption, String path, {required bool rtl}) async {
  final rec = ui.PictureRecorder();
  final c = Canvas(rec);
  c.drawRect(const Rect.fromLTWH(0, 0, _w, _h), _bgPaint);
  final captionBottom = _paintCaption(c, caption, rtl: rtl);

  // Cihaz metnin bittiği yerden başlar; başlık iki satıra taşsa da üst üste binmez.
  final top = captionBottom + 80 * _k;
  final sh = _h - top - 60 * _k, scale = sh / _h;
  final sw = _w * scale;
  final rect = Rect.fromLTWH((_w - sw) / 2, top, sw, sh);
  // iPad'in köşeleri daha az yuvarlak, çerçevesi daha kalın.
  final rr = RRect.fromRectAndRadius(rect, Radius.circular(_ipad ? 56 : 72));
  c.drawRRect(rr.shift(Offset(0, 24 * _k)), Paint()..color = const Color(0x40000000)..maskFilter = MaskFilter.blur(BlurStyle.normal, 40 * _k));
  c.drawRRect(rr.inflate(_ipad ? 30 : 14), Paint()..color = const Color(0xFF2A1A2E));
  c.save();
  c.clipRRect(rr);
  c.drawImageRect(shot, Rect.fromLTWH(0, 0, shot.width.toDouble(), shot.height.toDouble()), rect, Paint()..filterQuality = FilterQuality.high);
  c.restore();

  final img = await rec.endRecording().toImage(_w.toInt(), _h.toInt());
  final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Mağaza görsellerinde Pro hiçbir yerde görünmez: alt menüdeki Pro düğmesi gizlenir.
  showProNav = false;
  const only = String.fromEnvironment('LOCALES');
  final captionsByLocale = jsonDecode(File('i18n/store_screenshot_captions.json').readAsStringSync()) as Map<String, dynamic>;
  final stores = Directory('i18n/store').listSync().whereType<File>().where((f) => f.path.endsWith('.json')).map((f) => f.uri.pathSegments.last.replaceAll('.json', '')).toList()..sort();
  final wanted = only.isEmpty ? stores : only.split(',').where(stores.contains).toList();
  final captureOrder = [if (wanted.contains('en-US')) 'en-US', ...wanted.where((store) => store != 'en-US')];
  Uint8List? englishCase;

  for (final store in captureOrder) {
    final lang = appLangOf(store);
    testWidgets('ekran görüntüleri ($store)', (tester) async {
      if (lang != 'en' && lang != 'tr' && !File('assets/i18n/$lang.json').existsSync()) {
        markTestSkipped('assets/i18n/$lang.json yok');
        return;
      }
      await tester.runAsync(() => _fonts(lang));
      await tester.runAsync(() => _state(lang));
      final localized = captionsByLocale[store.startsWith('en-') ? 'en-US' : store] as Map<String, dynamic>;
      (String, String) caption(String key) {
        final pair = (localized[key] as List).cast<String>();
        return (pair[0], pair[1]);
      }

      tester.view.physicalSize = const Size(_w, _h);
      tester.view.devicePixelRatio = _dpr;
      addTearDown(tester.view.reset);

      final key = GlobalKey();
      Future<ui.Image> show(Widget home, {Future<void> Function()? then, double textScale = 1, double topInset = 0}) async {
        await tester.pumpWidget(const SizedBox());
        await tester.pump();
        final theme = buildTheme();
        final fonts = kFontFallback;
        await tester.pumpWidget(RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: theme.copyWith(
              textTheme: theme.textTheme.apply(fontFamilyFallback: fonts),
              primaryTextTheme: theme.primaryTextTheme.apply(fontFamilyFallback: fonts),
            ),
            locale: Lang.i.current.locale,
            supportedLocales: [for (final l in kAllLangs) l.locale],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(textScale),
                padding: EdgeInsets.only(top: topInset),
                viewPadding: EdgeInsets.only(top: topInset),
              ),
              child: _ipad ? TabletFrame(child: child!) : child!,
            ),
            home: home,
          ),
        ));
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(seconds: 2));
        if (then != null) await then();
        // Ekrandaki ders görselleri çözülmeden çekim yapılmasın (yoksa boş kutu çıkıyor).
        for (final e in find.byType(Image).evaluate()) {
          final image = (e.widget as Image).image;
          await tester.runAsync(() => precacheImage(image, e));
        }
        await tester.pump(const Duration(seconds: 2));
        return _shoot(tester, key);
      }

      // Karelerde görünen bütün yazılar (çeviri denetimi için): build/screenshots/<yerel>/<n>.txt
      void dumpTexts(int position) {
        final texts = <String>{
          for (final e in find.byType(RichText).evaluate()) (e.widget as RichText).text.toPlainText(includePlaceholders: false),
        };
        File('build/screenshots/$store/$_prefix$position.txt')
          ..createSync(recursive: true)
          ..writeAsStringSync(texts.join('\n'));
      }

      Future<void> save(int position, (String, String) caption, ui.Image shot) async {
        dumpTexts(position);
        try {
          await tester.runAsync(() => _compose(shot, caption, 'build/screenshots/$store/$_prefix$position.png', rtl: Lang.i.rtl));
        } finally {
          shot.dispose();
        }
      }

      // Anlatım sayfalarına göz atmak için (mağazaya gitmez): --dart-define=SHOT=99
      if (_onlyShot == 99) {
        for (final id in [kUnits[0].allLessons[0].id, kUnits[0].allLessons[1].id, 'r_af', 'r_flutter', 'r_vt'].where((id) => kAllLessons.any((l) => l.id == id))) {
          for (var page = 0; page < 9; page++) {
            var teaching = true;
            final shot = await show(LessonScreen(lesson: kAllLessons.firstWhere((l) => l.id == id)), textScale: 0.92, then: () async {
              for (var i = 0; i < page && teaching; i++) {
                teaching = await nextDemoPage(tester);
              }
            });
            if (teaching) await tester.runAsync(() => _compose(shot, caption('learn'), 'build/teach/${id}_$page.png', rtl: false));
            shot.dispose();
            if (!teaching) break;
          }
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 3));
        return;
      }

      final progress = Progress.i;
      final sampleStars = Map.of(progress.stars);
      progress.stars.clear();
      // Yol: Temeller bitmiş, Sinüs bölümünde üç ders bitmiş; ders ikonları görünsün diye bölüm başlığı en üstte.
      for (final l in kUnits[0].allLessons) {
        progress.stars[l.id] = 3;
      }
      for (final l in kUnits[1].lessons.take(3)) {
        progress.stars[l.id] = l.id.hashCode.isEven ? 3 : 2;
      }
      await save(1, caption('learn'), await show(const HomeShell(), then: () async {
        final header = find.text(kUnits[1].name, skipOffstage: false).first;
        final path = find.ancestor(of: header, matching: find.byType(Scrollable)).first;
        Scrollable.ensureVisible(tester.element(header));
        await tester.pump();
        // Başlık kartının üst kenarı da görünsün.
        await tester.drag(path, const Offset(0, 60));
        await tester.pump(const Duration(milliseconds: 800));
      }));
      progress.stars
        ..clear()
        ..addAll(sampleStars);

      // Sıra (kullanıcının seçtiği): ders yolu, kalp odacıkları, soru, ritim dersi, vaka, atlas, saha, ödül.
      // Google Play ilk 8'i alır; App Store'da 9 ve 10 da var.
      Lesson byId(String id) => kAllLessons.firstWhere((l) => l.id == id);
      await save(2, caption('chambers'), await show(LessonScreen(lesson: byId('c_kalp')), textScale: 0.92));
      await save(4, caption('rhythm'), await show(LessonScreen(lesson: byId('r_af')), textScale: 0.92));
      await save(9, caption('monitor'), await show(RhythmDetailScreen(r: rhythmById('vt')!), textScale: 0.88));

      final flutterLesson = kAllLessons.firstWhere((l) => l.id == 'r_flutter');
      final flutterName = rhythmById('flutter')!.name;
      Future<void> checkAnswer() async {
        await selectDemoAnswer(tester);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(find.text(t('KONTROL ET', 'CHECK')).hitTestable());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
      }
      final quiz = await show(LessonScreen(lesson: flutterLesson), then: () async {
        await advanceDemoTeaching(tester);
        final state = tester.state(find.byType(LessonScreen)) as dynamic;
        bool isTarget() =>
            state.debugQuestionKind == QKind.strip &&
            find.byWidgetPredicate((widget) => widget is EcgStrip && widget.rhythmId == 'flutter').evaluate().isNotEmpty;
        for (var attempt = 0; !isTarget() && attempt < 24; attempt++) {
          await checkAnswer();
          await tester.tap(find.text(t('DEVAM', 'CONTINUE')).hitTestable());
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          await advanceDemoTeaching(tester);
        }
        expect(isTarget(), isTrue);
        expect(find.byWidgetPredicate((widget) => widget is EcgStrip && widget.rhythmId == 'flutter'), findsOneWidget);
        await checkAnswer();
        expect(find.text(t('DEVAM', 'CONTINUE')).hitTestable(), findsOneWidget);
      });
      await save(3, caption('quiz'), quiz);

      final field = await show(RhythmDetailScreen(r: rhythmById('vf')!), textScale: 0.88, topInset: 30, then: () async {
        await tester.tap(find.text(t('Sahada', 'Field')).hitTestable());
        await tester.pump();
        expect(find.text(t('Sahada ne yapılır?', 'What do you do in the field?')).hitTestable(), findsOneWidget);
      });
      await save(7, caption('field'), field);

      Future<ui.Image> captureCase() async {
        final study = caseById('tachy')!;
        return show(CaseScreen(study: study), then: () async {
          final first = study.stages.first;
          expect(find.text(first.question), findsOneWidget);
          // Sahne görseli seçenekleri aşağı itiyor: seçeneğe kaydırıp seç, kararı ver, sonra başa dön.
          final pick = find.text(first.options.first);
          await tester.scrollUntilVisible(pick, 200,
              scrollable: find.descendant(of: find.byType(ListView).first, matching: find.byType(Scrollable)).first);
          await tester.pump();
          await tester.tap(pick.hitTestable());
          await tester.pump();
          await tester.tap(find.text(t('KARARIMI VER', 'MAKE THE CALL')).hitTestable());
          await tester.pump();
          expect(find.text(t('DEVAM', 'CONTINUE')).hitTestable(), findsOneWidget);
          await tester.drag(find.byType(ListView).first, const Offset(0, 3000));
          await tester.pump(const Duration(milliseconds: 600));
        });
      }

      if (!kCaseLangs.contains(lang) && englishCase == null) {
        if (lang != 'en') _setLanguage('en');
        try {
          final shot = await captureCase();
          try {
            final png = await tester.runAsync(() => shot.toByteData(format: ui.ImageByteFormat.png));
            englishCase = png!.buffer.asUint8List();
          } finally {
            shot.dispose();
          }
        } finally {
          if (lang != 'en') _setLanguage(lang);
        }
      }
      // Vaka çalışmaları çevrilmiş dillerde ekran o dilde çekilir.
      final caseShot = kCaseLangs.contains(lang)
          ? await captureCase()
          : (await tester.runAsync(() => decodeImageFromList(englishCase!)))!;
      await save(5, caption('cases'), caseShot);
      await save(6, caption('atlas'), await show(const HomeShell(initialTab: 1)));

      final lesson = kAllLessons.firstWhere((l) => l.id == 'r_vt');
      final u = unitOf(lesson);
      await save(8, caption('rewards'), await show(ResultScreen(lesson: lesson, stars: 3, xp: 36, accuracy: 100, color: u.color, dark: u.dark, showStars: true)));

      await save(10, caption('ranks'), await show(const HomeShell(initialTab: 3)));

      // Abonelik incelemesi için Pro ekranı (ham, çerçevesiz): yalnızca en-US ve tr. Fiyatlar örnek; mağazada SDK'dan gelir.
      if (!_ipad && (store == 'en-US' || store == 'tr')) {
        Progress.i.pro = false;
        PaywallScreen.hideDebug = true;
        const ctx = PresentedOfferingContext('default', null, null);
        Package pkg(String id, PackageType type, String product, double price, String period) =>
            Package(id, type, StoreProduct(product, '', '', price, '\$${price.toStringAsFixed(2)}', 'USD', subscriptionPeriod: period), ctx);
        Store.i
          ..offering = Offering('default', '', const {}, [
            pkg(r'$rc_weekly', PackageType.weekly, 'rythmo.weekly', 1.99, 'P1W'),
            pkg(r'$rc_monthly', PackageType.monthly, 'rythmo.monthly', 4.99, 'P1M'),
            pkg(r'$rc_annual', PackageType.annual, 'rythmo.yearly', 29.99, 'P1Y'),
          ])
          ..loading = false;
        final shot = await show(const PaywallScreen());
        final bytes = await tester.runAsync(() => shot.toByteData(format: ui.ImageByteFormat.png));
        shot.dispose();
        File('build/screenshots/review_paywall_$lang.png').writeAsBytesSync(bytes!.buffer.asUint8List());
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    });
  }
}
