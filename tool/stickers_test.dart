// Flow'dan indirilen çıkartma görsellerini (webp/png) uygulamaya hazırlar.
//
//   flutter test tool/stickers_test.dart --dart-define=IN=<klasör> --dart-define=OUT=<klasör> [--dart-define=SIZE=640]
//
// Her dosya en uzun kenarı SIZE olacak şekilde küçültülür ve OUT/<ad>.png olarak yazılır (şeffaflık korunur).
// Ayrıca build/stickers_sheet.png: damalı zemin üstünde numaralı ön izleme (seçim yapmak için).
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

const inDir = String.fromEnvironment('IN');
const outDir = String.fromEnvironment('OUT');
const size = int.fromEnvironment('SIZE', defaultValue: 640);

Future<ui.Image> _decode(Uint8List bytes, {int? w, int? h}) async {
  final codec = await ui.instantiateImageCodec(bytes, targetWidth: w, targetHeight: h);
  return (await codec.getNextFrame()).image;
}

/// Düz yeşil (#00FF00) zemini siler: kenarlardan taşan yeşil + her yerdeki saf yeşil şeffaf olur,
/// kalan kenar piksellerindeki yeşil yansıma (spill) temizlenir. Şeffaf görsellerde değişiklik yapmaz.
Future<ui.Image> _keyGreen(ui.Image img) async {
  final w = img.width, h = img.height;
  final px = (await img.toByteData())!.buffer.asUint8List(); // RGBA, premultiplied değil (rawRgba)
  bool green(int i, {bool loose = false}) {
    final r = px[i], g = px[i + 1], b = px[i + 2], a = px[i + 3];
    if (a == 0) return true;
    final m = max(r, b);
    return loose ? (g > 120 && g - m > 50) : (g > 190 && r < 110 && b < 110);
  }

  final gone = Uint8List(w * h);
  final stack = <int>[];
  for (var x = 0; x < w; x++) {
    stack..add(x)..add((h - 1) * w + x);
  }
  for (var y = 0; y < h; y++) {
    stack..add(y * w)..add(y * w + w - 1);
  }
  while (stack.isNotEmpty) {
    final p = stack.removeLast();
    if (gone[p] == 1 || !green(p * 4, loose: true)) continue;
    gone[p] = 1;
    final x = p % w, y = p ~/ w;
    if (x > 0) stack.add(p - 1);
    if (x < w - 1) stack.add(p + 1);
    if (y > 0) stack.add(p - w);
    if (y < h - 1) stack.add(p + w);
  }
  for (var p = 0; p < w * h; p++) {
    if (gone[p] == 0 && green(p * 4)) gone[p] = 1;
  }
  for (var p = 0; p < w * h; p++) {
    final i = p * 4;
    if (gone[p] == 1) {
      px[i] = px[i + 1] = px[i + 2] = px[i + 3] = 0;
      continue;
    }
    // Silinen bölgeye 2 piksel komşu kenar: yeşil yansımayı al, yarı saydam yap.
    final x = p % w, y = p ~/ w;
    var near = false;
    for (var dy = -2; dy <= 2 && !near; dy++) {
      for (var dx = -2; dx <= 2 && !near; dx++) {
        final nx = x + dx, ny = y + dy;
        if (nx >= 0 && ny >= 0 && nx < w && ny < h && gone[ny * w + nx] == 1) near = true;
      }
    }
    if (!near) continue;
    final r = px[i], g = px[i + 1], b = px[i + 2];
    final m = max(r, b);
    if (g > m) {
      final spill = (g - m) / 255;
      px[i + 1] = m;
      px[i + 3] = (px[i + 3] * (1 - spill)).round().clamp(0, 255);
    }
  }
  final buf = await ui.ImmutableBuffer.fromUint8List(px);
  final desc = ui.ImageDescriptor.raw(buf, width: w, height: h, pixelFormat: ui.PixelFormat.rgba8888);
  final codec = await desc.instantiateCodec();
  return (await codec.getNextFrame()).image;
}

void main() {
  test('çıkartmalar', () async {
    final files = Directory(inDir).listSync().whereType<File>().where((f) => RegExp(r'\.(webp|png|jpe?g)$', caseSensitive: false).hasMatch(f.path)).toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    final thumbs = <(String, ui.Image)>[];
    for (final f in files) {
      final bytes = f.readAsBytesSync();
      final full = await _decode(bytes);
      final s = size / max(full.width, full.height);
      final img = s < 1 ? await _decode(bytes, w: (full.width * s).round(), h: (full.height * s).round()) : full;
      final name = f.uri.pathSegments.last.replaceAll(RegExp(r'\.\w+$'), '');
      final keyed = await _keyGreen(img);
      if (outDir.isNotEmpty) {
        final png = await keyed.toByteData(format: ui.ImageByteFormat.png);
        File('$outDir/$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
      }
      final raw = (await img.toByteData())!;
      final corner = raw.getUint8(3);
      // ignore: avoid_print
      print('$name ${full.width}x${full.height} köşe alfa=$corner');
      final kp = (await keyed.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
      thumbs.add((name, await _decode(kp, w: 220, h: (220 * full.height / full.width).round())));
    }
    // Ön izleme sayfası
    const cell = 240.0, cols = 6;
    final rows = (thumbs.length / cols).ceil();
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    final w = cell * cols, h = cell * rows;
    for (var y = 0.0; y < h; y += 20) {
      for (var x = 0.0; x < w; x += 20) {
        c.drawRect(Rect.fromLTWH(x, y, 20, 20), Paint()..color = ((x + y) ~/ 20).isEven ? const Color(0xFFE8E4DA) : const Color(0xFFD2CCBE));
      }
    }
    for (var i = 0; i < thumbs.length; i++) {
      final (name, im) = thumbs[i];
      final o = Offset((i % cols) * cell + 10, (i ~/ cols) * cell + 14);
      c.drawImage(im, o, Paint());
    }
    final sheet = await rec.endRecording().toImage(w.toInt(), max(1, h.toInt()));
    final png = await sheet.toByteData(format: ui.ImageByteFormat.png);
    File('build/stickers_sheet.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });
}
