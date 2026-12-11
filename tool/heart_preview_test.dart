// ignore_for_file: invalid_use_of_visible_for_testing_member
// İlk dersin kalp–EKG çiziminden kareler üretir (geliştirme ön izlemesi):
//   flutter test tool/heart_preview_test.dart [--dart-define=SCENE=cycle] [--dart-define=LANG=tr]
// Çıktı: build/heart_preview/<sahne>_<n>.png
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/heart_cycle.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/theme.dart';

const _scene = String.fromEnvironment('SCENE', defaultValue: 'cycle');
const _lang = String.fromEnvironment('LANG', defaultValue: 'tr');
const _zoom = bool.fromEnvironment('ZOOM');
const _frames = String.fromEnvironment('AT', defaultValue: '.02,.07,.13,.20,.27,.36,.45,.6,.8');

Future<void> _fonts() async {
  await (FontLoader('Nunito')..addFont(rootBundle.load('assets/fonts/Nunito.ttf'))).load();
  final root = Platform.environment['FLUTTER_ROOT'] ?? '';
  final icons = File('$root/bin/cache/artifacts/material_fonts/materialicons-regular.otf');
  if (icons.existsSync()) {
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())))).load();
  }
}

void main() {
  testWidgets('kalp ön izleme', (tester) async {
    await tester.runAsync(_fonts);
    final table = File('assets/i18n/$_lang.json');
    Lang.i.debugUse(_lang, table.existsSync() ? (jsonDecode(table.readAsStringSync()) as Map).cast<String, Object?>() : const {});
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    final out = Directory('build/heart_preview')..createSync(recursive: true);
    var n = 0;
    for (final at in _frames.split(',').map(double.parse)) {
      await tester.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(fontFamily: 'Nunito'),
        home: Scaffold(
          backgroundColor: C.bg,
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: RepaintBoundary(key: key, child: HeartCycle(key: ValueKey('$_scene$at'), scene: _scene, debugAt: at)),
            ),
          ),
        ),
      ));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
      await tester.pump(const Duration(milliseconds: 16));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 16));
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final img = (await tester.runAsync(() => boundary.toImage(pixelRatio: 2)))!;
      final png = (await tester.runAsync(() => img.toByteData(format: ui.ImageByteFormat.png)))!;
      File('${out.path}/${_scene}_$n.png').writeAsBytesSync(png.buffer.asUint8List());
      if (_zoom) {
        // Yalnızca kalp, büyük: ayrıntıları incelemek için.
        final box = tester.renderObject<RenderBox>(find.byType(AspectRatio).first);
        final r = box.localToGlobal(Offset.zero, ancestor: boundary) & box.size;
        const pr = 4.0;
        final big = (await tester.runAsync(() => boundary.toImage(pixelRatio: pr)))!;
        final rec = ui.PictureRecorder();
        final c = Canvas(rec);
        final src = Rect.fromLTWH(r.left * pr, r.top * pr, r.width * pr, r.height * pr);
        c.drawImageRect(big, src, Offset.zero & src.size, Paint()..filterQuality = FilterQuality.high);
        final crop = (await tester.runAsync(() => rec.endRecording().toImage(src.width.round(), src.height.round())))!;
        final cpng = (await tester.runAsync(() => crop.toByteData(format: ui.ImageByteFormat.png)))!;
        File('${out.path}/${_scene}_${n}_heart.png').writeAsBytesSync(cpng.buffer.asUint8List());
      }
      n++;
    }
  });
}
