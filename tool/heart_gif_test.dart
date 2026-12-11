// ignore_for_file: depend_on_referenced_packages, invalid_use_of_visible_for_testing_member
// İlk dersin kalp–EKG çiziminden bir atımlık hareketli GIF üretir (geliştirme ön izlemesi):
//   flutter test tool/heart_gif_test.dart [--dart-define=SCENE=cycle] [--dart-define=LANG=tr] [--dart-define=FRAMES=48]
// Çıktı: build/heart_preview/<sahne>.gif
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as im;
import 'package:rythmo/heart_cycle.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/theme.dart';

const _scene = String.fromEnvironment('SCENE', defaultValue: 'cycle');
const _lang = String.fromEnvironment('LANG', defaultValue: 'tr');
const _frames = int.fromEnvironment('FRAMES', defaultValue: 48);

void main() {
  testWidgets('kalp gif', (tester) async {
    await tester.runAsync(() async {
      await (FontLoader('Nunito')..addFont(rootBundle.load('assets/fonts/Nunito.ttf'))).load();
      final root = Platform.environment['FLUTTER_ROOT'] ?? '';
      final icons = File('$root/bin/cache/artifacts/material_fonts/materialicons-regular.otf');
      if (icons.existsSync()) {
        await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())))).load();
      }
    });
    final table = File('assets/i18n/$_lang.json');
    Lang.i.debugUse(_lang, table.existsSync() ? (jsonDecode(table.readAsStringSync()) as Map).cast<String, Object?>() : const {});
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    final gif = im.GifEncoder(samplingFactor: 4, repeat: 0);
    // Uygulamadaki normal hız: bir atım 4,5 saniye.
    final delay = (450 / _frames).round();
    for (var n = 0; n < _frames; n++) {
      final at = n / _frames;
      await tester.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(fontFamily: 'Nunito'),
        home: Scaffold(
          backgroundColor: C.bg,
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: RepaintBoundary(key: key, child: HeartCycle(key: ValueKey('$_scene$at'), scene: _scene, debugAt: at)),
            ),
          ),
        ),
      ));
      await tester.runAsync(() => Future<void>.delayed(Duration(milliseconds: n == 0 ? 400 : 60)));
      await tester.pump(const Duration(milliseconds: 16));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pump(const Duration(milliseconds: 16));
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final img = (await tester.runAsync(() => boundary.toImage(pixelRatio: 1.25)))!;
      final raw = (await tester.runAsync(() => img.toByteData(format: ui.ImageByteFormat.rawRgba)))!;
      final frame = im.Image.fromBytes(width: img.width, height: img.height, bytes: raw.buffer, numChannels: 4);
      gif.addFrame(frame, duration: delay);
    }
    final out = Directory('build/heart_preview')..createSync(recursive: true);
    File('${out.path}/$_scene.gif').writeAsBytesSync(gif.finish()!);
  });
}
