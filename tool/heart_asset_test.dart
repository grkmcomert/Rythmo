// Flow'dan indirilen kalp kesitini (şeffaf PNG) ilk dersin görseline çevirir:
//   flutter test tool/heart_asset_test.dart --dart-define=IN=<png> [--dart-define=SIZE=1200]
// Saydam kenarları kırpar, kare tuvale ortalar, SIZE'a küçültür:
//   assets/images/lesson/heart_real.png
// Ayrıca build/heart_grid.png: 0-100 ızgaralı kopya (heart_cycle.dart'taki noktaları yerleştirmek için).
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

const inPath = String.fromEnvironment('IN');
const size = int.fromEnvironment('SIZE', defaultValue: 1200);

Future<ui.Image> _decode(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  return (await codec.getNextFrame()).image;
}

Future<void> _png(ui.Image img, String path) async {
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(data!.buffer.asUint8List());
}

void main() {
  test('kalp görseli', () async {
    final src = await _decode(File(inPath).readAsBytesSync());
    final w = src.width, h = src.height;
    final px = (await src.toByteData())!.buffer.asUint8List();
    var minX = w, minY = h, maxX = 0, maxY = 0, clear = 0, dark = 0;
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final i = (y * w + x) * 4;
        final a = px[i + 3];
        if (a < 10) {
          clear++;
          continue;
        }
        if (px[i] + px[i + 1] + px[i + 2] < 30) dark++;
        if (a > 40) {
          minX = min(minX, x);
          maxX = max(maxX, x);
          minY = min(minY, y);
          maxY = max(maxY, y);
        }
      }
    }
    // ignore: avoid_print
    print('boyut ${w}x$h, saydam %${(clear * 100 / (w * h)).toStringAsFixed(1)}, '
        'koyu opak %${(dark * 100 / (w * h)).toStringAsFixed(1)}, kutu $minX,$minY - $maxX,$maxY');

    // Kalbi kare tuvale ortala, kenarda %4 boşluk.
    final bw = maxX - minX + 1, bh = maxY - minY + 1;
    final side = (max(bw, bh) * 1.08).round();
    final rec = ui.PictureRecorder();
    final c = ui.Canvas(rec);
    final k = size / side;
    c.scale(k);
    c.drawImageRect(
      src,
      Rect.fromLTWH(minX.toDouble(), minY.toDouble(), bw.toDouble(), bh.toDouble()),
      Rect.fromLTWH((side - bw) / 2, (side - bh) / 2, bw.toDouble(), bh.toDouble()),
      Paint()..filterQuality = FilterQuality.high,
    );
    final out = await rec.endRecording().toImage(size, size);
    await _png(out, 'assets/images/lesson/heart_real.png');

    // Izgara: 0-100 birim, her 5'te çizgi, 10'da numara.
    final gr = ui.PictureRecorder();
    final g = ui.Canvas(gr);
    const gs = 1000.0;
    g.drawRect(const Rect.fromLTWH(0, 0, gs, gs), Paint()..color = const Color(0xFF0E1A2E));
    g.drawImageRect(out, Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()), const Rect.fromLTWH(0, 0, gs, gs), Paint());
    for (var i = 0; i <= 100; i += 5) {
      final p = i * gs / 100;
      final paint = Paint()
        ..color = (i % 10 == 0 ? const Color(0xCC00FFFF) : const Color(0x6600FFFF))
        ..strokeWidth = i % 10 == 0 ? 1.4 : .8;
      g.drawLine(Offset(p, 0), Offset(p, gs), paint);
      g.drawLine(Offset(0, p), Offset(gs, p), paint);
      if (i % 10 == 0) {
        for (final (dx, dy) in [(p + 2, 2.0), (2.0, p + 2)]) {
          final tp = TextPainter(
            text: TextSpan(text: '$i', style: const TextStyle(color: Color(0xFFFFFF00), fontSize: 16)),
            textDirection: TextDirection.ltr,
          )..layout();
          tp.paint(g, Offset(dx, dy));
        }
      }
    }
    await _png(await gr.endRecording().toImage(gs.toInt(), gs.toInt()), 'build/heart_grid.png');
  });
}
