// ignore_for_file: depend_on_referenced_packages
// Kan dokusunu dikişsiz döşenebilir yapar (ayna döşemedeki yıldız desenleri olmasın):
//   flutter test tool/blood_tile_test.dart --dart-define=IN=<jpg>
// Çıktı: assets/images/lesson/blood.jpg (768 px, kenarları birbirine akan).
//
// Yöntem: görüntünün dört kaydırılmış kopyası (x ve y için ayrı, simetrik olmayan kaymalar) karışır. Her kopyanın ağırlığı
// kendi dikişinde sıfırdır, toplamları her yerde 1. Kaymalar yarım olmadığı için doku kısa periyotta tekrarlamaz.
// Karışımın düşürdüğü kontrast ağırlıkların karelerinin
// toplamıyla geri kazanılır.
import 'dart:io';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as im;

const _in = String.fromEnvironment('IN');
const _size = 768;
const _sx = 292, _sy = 331;

double _sm(double t) => t * t * (3 - 2 * t);

/// [s] kadar kaydırılmış kopyanın ağırlığı: dikişinde (x + s ≡ 0) sıfır; iki kopyanınki toplamı 1.
double _w(int x, int s, int shift) {
  final c = _size - shift; // kaydırılmış kopyanın dikişi
  final w0 = x <= c ? _sm(x / c) : _sm((_size - x) / (_size - c));
  return s == 0 ? w0 : 1 - w0;
}

void main() {
  test('kan dokusu', () {
    final src = im.copyResize(im.decodeImage(File(_in).readAsBytesSync())!, width: _size, height: _size, interpolation: im.Interpolation.cubic);
    // Ortalama renk.
    var mr = 0.0, mg = 0.0, mb = 0.0;
    for (final p in src) {
      mr += p.r;
      mg += p.g;
      mb += p.b;
    }
    const n = _size * _size;
    mr /= n;
    mg /= n;
    mb /= n;
    final out = im.Image(width: _size, height: _size);
    for (var y = 0; y < _size; y++) {
      for (var x = 0; x < _size; x++) {
        var r = 0.0, g = 0.0, b = 0.0, w2 = 0.0;
        for (final sy in [0, _sy]) {
          for (final sx in [0, _sx]) {
            final wx = _w(x, sx, _sx), wy = _w(y, sy, _sy);
            final w = wx * wy;
            if (w == 0) continue;
            final p = src.getPixel((x + sx) % _size, (y + sy) % _size);
            r += (p.r - mr) * w;
            g += (p.g - mg) * w;
            b += (p.b - mb) * w;
            w2 += w * w;
          }
        }
        final k = 1 / sqrt(max(w2, 1e-6));
        out.setPixelRgb(x, y, (mr + r * k).round().clamp(0, 255), (mg + g * k).round().clamp(0, 255), (mb + b * k).round().clamp(0, 255));
      }
    }
    File('assets/images/lesson/blood.jpg').writeAsBytesSync(im.encodeJpg(out, quality: 88));
    // Kontrol: 2x2 döşenmiş hali.
    final check = im.Image(width: _size * 2, height: _size * 2);
    for (var j = 0; j < 2; j++) {
      for (var i = 0; i < 2; i++) {
        im.compositeImage(check, out, dstX: i * _size, dstY: j * _size);
      }
    }
    Directory('build').createSync(recursive: true);
    File('build/blood_tile_check.jpg').writeAsBytesSync(im.encodeJpg(im.copyResize(check, width: 1024), quality: 80));
  });
}
