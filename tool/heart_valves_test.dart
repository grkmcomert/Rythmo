// İlk dersin kalp görselinden kapak yaprakçıkları ve kordaları ayrı bir katmana ayırır:
//   flutter test tool/heart_valves_test.dart
// Girdi: assets/images/lesson/heart_real.png. Çıktı: assets/images/lesson/heart_valves.png (aynı boyut, yalnızca beyaz dokular)
// ve build/heart_valves_check.png (koyu zemin üstünde kontrol).
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

double _s(double e0, double e1, double x) {
  final t = ((x - e0) / (e1 - e0)).clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

/// Kapakların ve kordaların bulunduğu bölgeler (0-100 birim).
const _zones = [
  Rect.fromLTRB(31, 56, 50.5, 78), // triküspit + kordalar
  Rect.fromLTRB(57, 48, 75, 71), // mitral + kordalar
  Rect.fromLTRB(42.5, 44.5, 54, 53), // pulmoner kapak
  Rect.fromLTRB(53.5, 47, 60, 57), // aort kapağı
];

void main() {
  test('kapak katmanı', () async {
    final codec = await ui.instantiateImageCodec(File('assets/images/lesson/heart_real.png').readAsBytesSync());
    final img = (await codec.getNextFrame()).image;
    final w = img.width, h = img.height;
    final px = (await img.toByteData())!.buffer.asUint8List();
    final out = Uint8List(w * h * 4);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final ux = x * 100 / w, uy = y * 100 / h;
        var zone = 0.0;
        for (final z in _zones) {
          final d = min(min(ux - z.left, z.right - ux), min(uy - z.top, z.bottom - uy));
          zone = max(zone, _s(0, 1.2, d));
        }
        if (zone == 0) continue;
        final i = (y * w + x) * 4;
        final r = px[i] / 255, g = px[i + 1] / 255, b = px[i + 2] / 255, a = px[i + 3] / 255;
        final mx = max(r, max(g, b)), mn = min(r, min(g, b));
        final lum = .3 * r + .59 * g + .11 * b;
        final sat = mx == 0 ? 0.0 : (mx - mn) / mx;
        final k = _s(.56, .74, lum) * (1 - _s(.13, .27, sat)) * zone * a;
        if (k <= 0) continue;
        out[i] = px[i];
        out[i + 1] = px[i + 1];
        out[i + 2] = px[i + 2];
        out[i + 3] = (k * 255).round();
      }
    }
    final completer = await ui.ImmutableBuffer.fromUint8List(out);
    final desc = ui.ImageDescriptor.raw(completer, width: w, height: h, pixelFormat: ui.PixelFormat.rgba8888);
    final layer = (await (await desc.instantiateCodec()).getNextFrame()).image;
    File('assets/images/lesson/heart_valves.png').writeAsBytesSync((await layer.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());

    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    c.drawRect(Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()), Paint()..color = const Color(0xFF6A0D16));
    c.drawImage(layer, Offset.zero, Paint());
    final check = await rec.endRecording().toImage(w, h);
    File('build/heart_valves_check.png').writeAsBytesSync((await check.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
  });
}
