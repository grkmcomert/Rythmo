// ignore_for_file: invalid_use_of_visible_for_testing_member
// Tanıtım videosunun karelerini ve sosyal medya fotoğraflarını uygulamanın GERÇEK ekranlarından üretir.
//   flutter test tool/promo_test.dart --timeout=none
// Çıktı: build/promo/frames/f00001.png ... (1080x1920, 30 fps) ve build/promo/foto/*.png
// Sonra: tool/promo_encode.ps1 kareleri müzikle birleştirip mp4 yapar.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/cloud.dart';
import 'package:rythmo/course.dart';
import 'package:rythmo/game.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/mascot.dart';
import 'package:rythmo/rhythms.dart';
import 'package:rythmo/screens_atlas.dart';
import 'package:rythmo/screens_game.dart';
import 'package:rythmo/screens_home.dart';
import 'package:rythmo/screens_lesson.dart';
import 'package:rythmo/state.dart';
import 'package:rythmo/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _fps = 30;
const _stepMs = 1000 ~/ _fps; // 33 ms

Future<void> _fonts() async {
  await (FontLoader('Nunito')..addFont(rootBundle.load('assets/fonts/Nunito.ttf'))).load();
  final root = Platform.environment['FLUTTER_ROOT'] ?? '${Platform.environment['USERPROFILE']}/dev/flutter';
  await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(File('$root/bin/cache/artifacts/material_fonts/materialicons-regular.otf').readAsBytesSync())))).load();
}

/// Tanıtım karesi: üstte başlık, altta yuvarlatılmış telefon ekranı (gönderi biçiminde telefon alttan kırpılır).
class _Composer {
  final _cache = <String, TextPainter>{};

  TextPainter _text(String s, double size, int weight, Color color, double maxW) {
    return _cache.putIfAbsent('$s|$size|$weight|${color.toARGB32()}|$maxW', () {
      return TextPainter(
        text: TextSpan(text: s, style: TextStyle(fontFamily: 'Nunito', fontSize: size, fontWeight: FontWeight.values[weight ~/ 100 - 1], color: color, height: 1.12)),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        maxLines: 3,
      )..layout(maxWidth: maxW);
    });
  }

  Future<ui.Image> compose(ui.Image shot, Size size, String title, String sub, {bool phone = true, bool cropped = false}) async {
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    final w = size.width, h = size.height;
    if (!phone) {
      // Tam ekran: görüntüyü doldur (kenarlardan kırp).
      final sw = shot.width.toDouble(), sh = shot.height.toDouble();
      final scale = w / sw > h / sh ? w / sw : h / sh;
      final dw = sw * scale, dh = sh * scale;
      c.drawImageRect(shot, Rect.fromLTWH(0, 0, sw, sh), Rect.fromLTWH((w - dw) / 2, (h - dh) / 2, dw, dh), Paint()..filterQuality = FilterQuality.high);
    } else {
      c.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(w, h), const [Color(0xFFFF7A90), Color(0xFFE02F58)]));
      // Hafif parlama: derinlik hissi.
      c.drawCircle(Offset(w * .85, h * .12), w * .5, Paint()..shader = ui.Gradient.radial(Offset(w * .85, h * .12), w * .5, const [Color(0x40FFFFFF), Color(0x00FFFFFF)]));
      // Başlık tek satıra sığana kadar küçülür (tek kelimelik artık satır kalmasın); en az 54 punto.
      var tSize = cropped ? 80.0 : 92.0;
      while (tSize > 54 && _text(title, tSize, 900, Colors.white, 100000).width > w - 110) {
        tSize -= 3;
      }
      final t = _text(title, tSize, 900, Colors.white, w - 110);
      t.paint(c, Offset((w - t.width) / 2, cropped ? 70 : 110));
      var top = (cropped ? 70 : 110) + t.height + 12;
      if (sub.isNotEmpty) {
        final s = _text(sub, cropped ? 40.0 : 46.0, 800, const Color(0xEEFFFFFF), w - 140);
        s.paint(c, Offset((w - s.width) / 2, top));
        top += s.height;
      }
      top += cropped ? 40 : 56;
      final ratio = shot.width / shot.height;
      double pw, ph;
      if (cropped) {
        pw = w - 250;
        ph = pw / ratio;
      } else {
        ph = h - top - 56;
        pw = ph * ratio;
        if (pw > w - 140) {
          pw = w - 140;
          ph = pw / ratio;
        }
      }
      final rect = Rect.fromLTWH((w - pw) / 2, top, pw, ph);
      final rr = RRect.fromRectAndRadius(rect, const Radius.circular(64));
      c.drawRRect(rr.shift(const Offset(0, 22)), Paint()..color = const Color(0x45000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 36));
      c.drawRRect(rr.inflate(12), Paint()..color = const Color(0xFF2A1A2E));
      c.save();
      c.clipRRect(rr);
      c.drawImageRect(shot, Rect.fromLTWH(0, 0, shot.width.toDouble(), shot.height.toDouble()), rect, Paint()..filterQuality = FilterQuality.high);
      c.restore();
    }
    return rec.endRecording().toImage(w.toInt(), h.toInt());
  }
}

Future<void> _save(ui.Image img, String path) async {
  final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes!.buffer.asUint8List());
}

/// Kapanış kartı.
class _Outro extends StatelessWidget {
  const _Outro();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFF7A90), Color(0xFFE02F58)])),
        child: SafeArea(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Pulsi(size: 250, mood: PulsiMood.cheer),
            const SizedBox(height: 18),
            Text('Rythmo', style: ts(58, 900, Colors.white, 1, 1)),
            const SizedBox(height: 8),
            Text('EKG\'yi oynayarak öğren', style: ts(20, 800, const Color(0xF2FFFFFF))),
            const SizedBox(height: 26),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
              child: Text('App Store\'da', style: ts(20, 900, C.heartDark)),
            ),
          ]),
        ),
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('tanıtım', timeout: Timeout.none, (tester) async {
    await tester.runAsync(_fonts);
    SharedPreferences.setMockInitialValues({});
    await tester.runAsync(Progress.i.load);
    Lang.i.debugUse('tr', const {});
    final p = Progress.i
      ..name = 'Alp'
      ..welcomed = true
      ..pro = false
      ..sfx = false
      ..music = false
      ..haptics = false
      ..xp = 340
      ..streak = 7
      ..bestStreak = 9
      ..lastDay = Progress.i.today
      ..weekId = Progress.i.currentWeek
      ..weekXp = 190
      ..league = 1
      ..freezes = 1
      ..goldHearts = 1
      ..bestCombo = 9
      ..blitzBest = 14
      ..chestsOpened = 3;
    p.stars.clear();
    // Yalnızca ücretsiz bölümün başı bitmiş: Pro ipuçları ve Pro bölümlerinden biten ders görünmesin.
    for (final l in kAllLessons.take(7)) {
      p.stars[l.id] = 3;
    }
    Cloud.debugRows = [
      BoardEntry('a', 'Elif', 520, 21),
      BoardEntry('me', p.name, 190, 7),
      BoardEntry('b', 'Mert', 160, 9),
      BoardEntry('c', 'Zeynep', 120, 15),
      BoardEntry('d', 'Can', 95, 6),
      BoardEntry('e', 'Ayşe', 70, 30),
    ];

    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final key = GlobalKey();
    final comp = _Composer();
    final frames = Directory('build/promo/frames');
    if (frames.existsSync()) frames.deleteSync(recursive: true);
    frames.createSync(recursive: true);
    Directory('build/promo/foto').createSync(recursive: true);

    var n = 0;
    var title = '', sub = '';
    var phone = true;

    Future<ui.Image> shoot() async {
      final b = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      return (await tester.runAsync(() => b.toImage(pixelRatio: 2)))!;
    }

    Future<void> grab() async {
      final shot = await shoot();
      final img = await tester.runAsync(() => comp.compose(shot, const Size(1080, 1920), title, sub, phone: phone));
      n++;
      await tester.runAsync(() => _save(img!, 'build/promo/frames/f${n.toString().padLeft(5, '0')}.png'));
    }

    Future<void> adv(int ms, {String? t, String? s, bool? showPhone}) async {
      if (t != null) {
        title = t;
        sub = s ?? '';
      }
      if (showPhone != null) phone = showPhone;
      for (var el = 0; el < ms; el += _stepMs) {
        await tester.pump(const Duration(milliseconds: _stepMs));
        await grab();
      }
    }

    /// Fotoğraf: hikâye (1080x1920) ve gönderi (1080x1350) boyutunda.
    Future<void> photo(String name, String t, String s) async {
      final shot = await shoot();
      final story = await tester.runAsync(() => comp.compose(shot, const Size(1080, 1920), t, s));
      final post = await tester.runAsync(() => comp.compose(shot, const Size(1080, 1350), t, s, cropped: true));
      await tester.runAsync(() => _save(story!, 'build/promo/foto/${name}_hikaye.png'));
      await tester.runAsync(() => _save(post!, 'build/promo/foto/${name}_gonderi.png'));
    }

    Future<void> mount(Widget w) async {
      // Önceki sahnenin açık pencereleri (bottom sheet, dialog) sonraki sahneye taşmasın: ağacı sıfırla.
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      await tester.pumpWidget(RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          locale: const Locale('tr'),
          supportedLocales: [for (final l in kAllLangs) l.locale],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: w,
        ),
      ));
    }

    String answer<T extends Widget>() => (tester.state(find.byType(T)) as dynamic).debugAnswerText as String;

    // ── 1. Açılış ──
    await mount(const SplashScreen());
    await adv(2000, t: 'EKG\'yi oynayarak öğren', s: 'Rythmo');

    // ── 2. Ders: gerçek şeritler, kombo ──
    final lesson = kAllLessons.firstWhere((l) => l.id == 'r_sinTachy');
    await mount(LessonScreen(lesson: lesson));
    await adv(1500, t: 'Gerçek monitör şeritleri', s: 'Önce öğren, sonra oyna');
    await tester.tap(find.text('ANLADIM, BAŞLAYALIM'));
    for (var q = 0; q < 3; q++) {
      await adv(950, t: q == 0 ? 'Kısa dersler, hızlı sorular' : null, s: q == 0 ? 'Her ders birkaç dakika' : null);
      await tester.tap(find.text(answer<LessonScreen>()).first);
      await adv(300);
      await tester.tap(find.text('KONTROL ET'));
      if (q == 1) await adv(0, t: 'Kombo yap, XP\'ni katla!', s: 'Üst üste doğru cevap, çarpan büyür');
      await adv(1100);
      if (q == 2) await photo('kombo', 'Kombo yap, XP\'ni katla!', 'Üst üste doğru cevap, çarpan büyür');
      await tester.tap(find.text('DEVAM').last);
      await adv(250);
    }

    // ── 3. Sonuç: yıldızlar, seri kutlaması, sürpriz sandık ──
    debugNextReward = const Reward(RewardKind.goldHeart, 1);
    await mount(ResultScreen(
      lesson: lesson,
      stars: 3,
      xp: 42,
      accuracy: 100,
      color: unitOf(lesson).color,
      dark: unitOf(lesson).dark,
      showStars: true,
      chest: true,
      maxCombo: 6,
      streakUp: 7,
      newRhythms: [rhythmById('sinTachy')!],
      unitLeft: 1,
    ));
    await adv(1650, t: 'Her dersin sonunda ödül', s: 'Yıldız, XP ve seri');
    await adv(1500);
    await tester.tap(find.text('SÜPER!'));
    await adv(600);
    await tester.tap(find.text('Sürpriz sandık!'));
    await adv(1700, t: 'Sürpriz sandıkları aç', s: 'XP, altın kalp, seri koruma');
    await photo('sandik', 'Sürpriz sandıkları aç', 'XP, altın kalp, seri koruma');

    // ── 4. Günlük görevler ──
    for (final q in todayQuests) {
      p.questAdd(q.key, q.target);
    }
    await mount(const HomeShell());
    await adv(900, t: 'Her gün yeni görevler', s: '3 görevi bitir, günlük sandığı kap');
    await tester.tap(find.byType(QuestButton));
    await adv(900);
    await photo('gorevler', 'Her gün yeni görevler', '3 görevi bitir, günlük sandığı kap');
    await tester.tap(find.text('SANDIĞI AÇ'));
    await adv(1700);

    // ── 5. 60 saniye ──
    await mount(const BlitzScreen());
    await adv(500);
    await tester.tap(find.text('BAŞLA'));
    await adv(300, t: 'Zamana karşı ritim avı', s: '60 saniyede kaç ritim tanırsın?');
    for (var q = 0; q < 6; q++) {
      await adv(480);
      await tester.tap(find.text(answer<BlitzScreen>()).first);
      await adv(420);
      if (q == 3) await photo('altmis_saniye', 'Zamana karşı ritim avı', '60 saniyede kaç ritim tanırsın?');
    }

    // ── 6. Kapanış ──
    await mount(const _Outro());
    await adv(2200, t: 'Rythmo', s: 'EKG\'yi oynayarak öğren', showPhone: false);

    // ── Yalnızca fotoğraflar ──
    phone = true;
    // Fotoğraflarda Pro etiketi/kilidi görünmesin: ilerlemiş, Pro açık bir hesap gibi çiz.
    p.pro = true;
    for (final l in kAllLessons.take(20)) {
      p.stars[l.id] = 3;
    }
    await mount(const HomeShell(initialTab: 3));
    await tester.pump(const Duration(seconds: 2));
    await photo('lig', 'Haftalık ligde yüksel', 'Bronzdan Elmasa tırman');
    await mount(const HomeShell(initialTab: 1));
    await tester.pump(const Duration(seconds: 2));
    await photo('atlas', 'Atlas\'ı topla', '23 ritim, gerçek monitör şeritleri');
    await mount(RhythmDetailScreen(r: rhythmById('vf')!));
    await tester.pump(const Duration(seconds: 3));
    await photo('ritim', 'Gerçek monitör şeritleri', '25 mm/sn ölçeğinde canlı çizim');
    await mount(const HomeShell());
    await tester.pump(const Duration(seconds: 2));
    await photo('yol', 'Oynayarak EKG öğren', 'Günde 5 dakika, eğlenceli mini dersler');

    // ignore: avoid_print
    print('KARE SAYISI: $n (${(n / _fps).toStringAsFixed(1)} sn)');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  });
}
