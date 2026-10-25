// ignore_for_file: invalid_use_of_visible_for_testing_member
// App Store ekran görüntülerini uygulamanın gerçek ekranlarından üretir (iPhone 6.9", 1290×2796):
//   flutter test tool/screenshots_test.dart
// Çıktı: build/screenshots/<dil>/<n>.png
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/cloud.dart';
import 'package:rythmo/course.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/rhythms.dart';
import 'package:rythmo/screens_atlas.dart';
import 'package:rythmo/screens_home.dart';
import 'package:purchases_flutter/purchases_flutter.dart' hide Store;
import 'package:rythmo/screens_lesson.dart';
import 'package:rythmo/screens_pro.dart';
import 'package:rythmo/store.dart';
import 'package:rythmo/state.dart';
import 'package:rythmo/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _w = 1290.0, _h = 2796.0;

/// Mağaza başlıkları: oyunla, eğlenerek öğrenme vurgusu.
const _captions = {
  'tr': [
    ('Oynayarak EKG öğren', 'Günde 5 dakika, eğlenceli mini dersler'),
    ('Gerçek monitör şeritleri', '23 ritim, gerçek ölçekte canlı çizim'),
    ('Öğren, sonra sınavı geç', 'Her ders önce öğretir, sonra sorar'),
    ('XP kazan, yıldız topla', 'Seriyi koru, rozetleri aç'),
    ('Sıralamada zirveye çık', 'Arkadaşlarınla haftalık yarış'),
  ],
  'en': [
    ('Learn ECG by playing', 'Fun bite-sized lessons, 5 minutes a day'),
    ('Real monitor strips', '23 rhythms drawn live, true to scale'),
    ('Learn it, then ace the quiz', 'Every lesson teaches first, then asks'),
    ('Earn XP, collect stars', 'Keep your streak, unlock badges'),
    ('Climb the leaderboard', 'A weekly race with fellow learners'),
  ],
};

Future<void> _fonts() async {
  await (FontLoader('Nunito')..addFont(rootBundle.load('assets/fonts/Nunito.ttf'))).load();
  final icons = File('${Platform.environment['FLUTTER_ROOT'] ?? '${Platform.environment['USERPROFILE']}/flutter'}/bin/cache/artifacts/material_fonts/materialicons-regular.otf');
  await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())))).load();
}

Future<void> _state(String lang) async {
  SharedPreferences.setMockInitialValues({});
  await Progress.i.load();
  Lang.i.code = lang;
  final p = Progress.i;
  p
    ..name = lang == 'tr' ? 'Görkem' : 'Alex'
    ..pro = true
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
    BoardEntry('a', 'Elif', 1820, 21),
    BoardEntry('b', 'Mert', 1510, 9),
    BoardEntry('me', p.name, 1240, 12),
    BoardEntry('c', 'Zeynep', 1105, 15),
    BoardEntry('d', 'Can', 980, 6),
    BoardEntry('e', 'Ayşe', 860, 30),
    BoardEntry('f', 'Burak', 720, 4),
    BoardEntry('g', 'Deniz', 655, 8),
  ];
}

Future<ui.Image> _shoot(WidgetTester tester, GlobalKey key) async {
  final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  return (await tester.runAsync(() => boundary.toImage(pixelRatio: 3)))!;
}

/// Pazarlama karesi: üstte başlık, altta yuvarlatılmış köşeli uygulama ekranı.
Future<void> _compose(ui.Image shot, (String, String) caption, String path) async {
  final rec = ui.PictureRecorder();
  final c = Canvas(rec);
  c.drawRect(
    const Rect.fromLTWH(0, 0, _w, _h),
    Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(_w, _h), const [Color(0xFFFF7A90), Color(0xFFE02F58)]),
  );
  TextPainter text(String s, double size, int weight, Color color) => TextPainter(
        text: TextSpan(text: s, style: TextStyle(fontFamily: 'Nunito', fontSize: size, fontWeight: FontWeight.values[weight ~/ 100 - 1], color: color, height: 1.1)),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: _w - 120);
  final title = text(caption.$1, 100, 900, Colors.white);
  final sub = text(caption.$2, 54, 800, const Color(0xEEFFFFFF));
  title.paint(c, Offset((_w - title.width) / 2, 130));
  final subTop = 130 + title.height + 24;
  sub.paint(c, Offset((_w - sub.width) / 2, subTop));

  // Telefon metnin bittiği yerden başlar; başlık iki satıra taşsa da üst üste binmez.
  final top = subTop + sub.height + 80;
  final sh = _h - top - 60, scale = sh / _h;
  final sw = _w * scale;
  final rect = Rect.fromLTWH((_w - sw) / 2, top, sw, sh);
  final rr = RRect.fromRectAndRadius(rect, const Radius.circular(72));
  c.drawRRect(rr.shift(const Offset(0, 24)), Paint()..color = const Color(0x40000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40));
  c.drawRRect(rr.inflate(14), Paint()..color = const Color(0xFF2A1A2E));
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

  for (final lang in ['tr', 'en']) {
    testWidgets('ekran görüntüleri ($lang)', (tester) async {
      await tester.runAsync(_fonts);
      await tester.runAsync(() => _state(lang));
      tester.view.physicalSize = const Size(_w, _h);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      final key = GlobalKey();
      final shots = <ui.Image>[];
      Future<void> show(Widget home, {Future<void> Function()? then}) async {
        await tester.pumpWidget(RepaintBoundary(
          key: key,
          child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildTheme(), home: home),
        ));
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(seconds: 2));
        if (then != null) await then();
        await tester.pump(const Duration(seconds: 2));
        shots.add(await _shoot(tester, key));
      }

      // 1. Öğrenme yolu
      await show(const HomeShell());
      // 2. Ritim kartı (canlı şerit)
      await show(RhythmDetailScreen(r: rhythmById('vt')!));
      // 3. Doğru cevaplanmış şerit sorusu
      final lesson = kAllLessons.firstWhere((l) => l.id == 'r_vt');
      await show(LessonScreen(lesson: lesson), then: () async {
        await tester.tap(find.text(t('ANLADIM, BAŞLAYALIM', 'GOT IT, LET’S GO')));
        await tester.pump(const Duration(seconds: 2));
        await tester.tap(find.text(rhythmById('vt')!.name).first);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(find.text(t('KONTROL ET', 'CHECK')));
        await tester.pump(const Duration(seconds: 1));
      });
      // 4. Ders sonu
      final u = unitOf(lesson);
      await show(ResultScreen(lesson: lesson, stars: 3, xp: 36, accuracy: 100, color: u.color, dark: u.dark, showStars: true));
      // 5. Sıralama
      await show(const HomeShell(initialTab: 3));

      for (var i = 0; i < shots.length; i++) {
        await tester.runAsync(() => _compose(shots[i], _captions[lang]![i], 'build/screenshots/$lang/${i + 1}.png'));
      }

      // Abonelik incelemesi için Pro ekranı (ham, çerçevesiz). Fiyatlar örnek; mağazada SDK'dan gelir.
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
      await show(const PaywallScreen());
      final paywall = shots.last;
      final bytes = await tester.runAsync(() => paywall.toByteData(format: ui.ImageByteFormat.png));
      File('build/screenshots/review_paywall_$lang.png').writeAsBytesSync(bytes!.buffer.asUint8List());
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    });
  }
}
