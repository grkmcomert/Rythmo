// Kalp görselinin ince ızgaralı yakın kesitleri (nokta yerleştirmek için):
//   flutter test tool/heart_grid_test.dart [--dart-define=CROPS=x0,y0,x1,y1;...]
// Çıktı: build/heart_crop_<n>.png. Birimler 0-100 (görselin tamamı).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const crops = String.fromEnvironment('CROPS', defaultValue: '14,14,62,62;48,14,96,62;14,48,62,96;48,48,96,96');
final ppu = int.fromEnvironment('PPU', defaultValue: 18).toDouble();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('ızgara', () async {
    await (FontLoader('Nunito')..addFont(rootBundle.load('assets/fonts/Nunito.ttf'))).load();
    final codec = await ui.instantiateImageCodec(File('assets/images/lesson/heart_real.png').readAsBytesSync());
    final img = (await codec.getNextFrame()).image;
    final k = img.width / 100;
    var n = 0;
    for (final c in crops.split(';')) {
      final v = c.split(',').map(double.parse).toList();
      final r = Rect.fromLTRB(v[0], v[1], v[2], v[3]);
      final w = (r.width * ppu).round(), h = (r.height * ppu).round();
      final rec = ui.PictureRecorder();
      final g = Canvas(rec);
      g.drawRect(Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()), Paint()..color = const Color(0xFF0E1A2E));
      g.drawImageRect(img, Rect.fromLTRB(r.left * k, r.top * k, r.right * k, r.bottom * k), Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
          Paint()..filterQuality = FilterQuality.high);
      for (var u = r.left.ceil(); u <= r.right; u++) {
        final x = (u - r.left) * ppu;
        g.drawLine(Offset(x, 0), Offset(x, h.toDouble()), Paint()..color = u % 5 == 0 ? const Color(0xAA00FFFF) : const Color(0x3300FFFF)..strokeWidth = u % 5 == 0 ? 1.2 : .6);
        if (u % 5 == 0) {
          final tp = TextPainter(text: TextSpan(text: '$u', style: const TextStyle(fontFamily: 'Nunito', fontSize: 13, color: Color(0xFFFFFF00), fontWeight: FontWeight.w800)), textDirection: TextDirection.ltr)..layout();
          tp.paint(g, Offset(x + 2, 2));
          tp.paint(g, Offset(x + 2, h - 18));
        }
      }
      for (var u = r.top.ceil(); u <= r.bottom; u++) {
        final y = (u - r.top) * ppu;
        g.drawLine(Offset(0, y), Offset(w.toDouble(), y), Paint()..color = u % 5 == 0 ? const Color(0xAA00FFFF) : const Color(0x3300FFFF)..strokeWidth = u % 5 == 0 ? 1.2 : .6);
        if (u % 5 == 0) {
          final tp = TextPainter(text: TextSpan(text: '$u', style: const TextStyle(fontFamily: 'Nunito', fontSize: 13, color: Color(0xFFFFFF00), fontWeight: FontWeight.w800)), textDirection: TextDirection.ltr)..layout();
          tp.paint(g, Offset(2, y + 2));
          tp.paint(g, Offset(w - 22, y + 2));
        }
      }
      final out = await rec.endRecording().toImage(w, h);
      final data = await out.toByteData(format: ui.ImageByteFormat.png);
      File('build/heart_crop_${n++}.png').writeAsBytesSync(data!.buffer.asUint8List());
    }
  });
}
