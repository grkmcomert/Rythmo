// Uygulama ikonunu Pulsi'nin kendi çiziminden üretir:
//   flutter test tool/make_icon_test.dart && dart run flutter_launcher_icons
// Çıktılar: assets/icon/icon.png (iOS, opak), icon_fg.png ve icon_bg.png (Android uyarlanabilir ikon).
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/config.dart';
import 'package:rythmo/mascot.dart';

const _size = 1024.0;
const _heart = Color(0xFFFF4D6D);
const _heartDark = Color(0xFFC92A4E);

void _background(Canvas c, double s) {
  c.drawRect(
    Rect.fromLTWH(0, 0, s, s),
    Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(s, s), const [Color(0xFFFFF6EF), Color(0xFFFFDCCB)]),
  );
  // Hafif EKG kağıdı ızgarası.
  final minor = Paint()
    ..color = const Color(0x12FF4D6D)
    ..strokeWidth = s * .002;
  final major = Paint()
    ..color = const Color(0x24FF4D6D)
    ..strokeWidth = s * .004;
  final step = s / 25;
  for (var i = 0; i <= 25; i++) {
    final p = i % 5 == 0 ? major : minor;
    c.drawLine(Offset(i * step, 0), Offset(i * step, s), p);
    c.drawLine(Offset(0, i * step), Offset(s, i * step), p);
  }
}

/// [k]: içeriğin ölçeği (1 = tam ikon; Android ön planı için güvenli alana sığacak kadar küçük).
void _content(Canvas c, double s, double k) {
  final cx = s / 2;

  // Maskotun arkasından geçen EKG çizgisi.
  final y0 = s * (.5 - .06 * k);
  double x(double f) => cx + (f - .5) * s * k * 1.25;
  // QRS dikenleri maskotun iki yanında, açık alanda kalsın (maskot ~0,27-0,73 arasını kaplar).
  final trace = Path()
    ..moveTo(x(0), y0)
    ..lineTo(x(.04), y0)
    ..quadraticBezierTo(x(.06), y0 - s * .03 * k, x(.08), y0)
    ..lineTo(x(.10), y0)
    ..lineTo(x(.115), y0 + s * .03 * k)
    ..lineTo(x(.14), y0 - s * .2 * k)
    ..lineTo(x(.165), y0 + s * .07 * k)
    ..lineTo(x(.18), y0)
    ..quadraticBezierTo(x(.22), y0 - s * .045 * k, x(.26), y0)
    ..lineTo(x(.74), y0)
    ..quadraticBezierTo(x(.76), y0 - s * .03 * k, x(.78), y0)
    ..lineTo(x(.80), y0)
    ..lineTo(x(.815), y0 + s * .03 * k)
    ..lineTo(x(.84), y0 - s * .2 * k)
    ..lineTo(x(.865), y0 + s * .07 * k)
    ..lineTo(x(.88), y0)
    ..quadraticBezierTo(x(.92), y0 - s * .045 * k, x(.96), y0)
    ..lineTo(x(1), y0);
  c.drawPath(
    trace,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * .018 * k
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = const Color(0x66FF4D6D),
  );

  // Pulsi.
  final m = s * .58 * k;
  c.save();
  c.translate(cx - m / 2, s * (.5 - .44 * k));
  PulsiPainter(mood: PulsiMood.cheer).paint(c, Size(m, m));
  c.restore();

  final nominalSize = s * .215 * k;
  TextPainter word(Color color, double fontSize) => TextPainter(
        text: TextSpan(text: Cfg.appName, style: TextStyle(fontFamily: 'Nunito', fontSize: fontSize, fontWeight: FontWeight.w900, color: color, letterSpacing: -fontSize * .02, height: 1)),
        textDirection: TextDirection.ltr,
      )..layout();
  final measurement = word(_heart, nominalSize);
  final maxWidth = s * .82 * k;
  final fontSize = measurement.width > maxWidth
      ? nominalSize * maxWidth / measurement.width
      : nominalSize;
  measurement.dispose();
  final front = word(_heart, fontSize);
  final shadow = word(_heartDark, fontSize);
  final at = Offset(cx - front.width / 2, s * (.5 + .2 * k));
  shadow.paint(c, at + Offset(0, fontSize * .07));
  front.paint(c, at);
  shadow.dispose();
  front.dispose();
}

Future<void> _write(String path, void Function(Canvas c, double s) draw) async {
  final rec = ui.PictureRecorder();
  draw(Canvas(rec), _size);
  final img = await rec.endRecording().toImage(_size.toInt(), _size.toInt());
  final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
  File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('ikon üret', () async {
    await (FontLoader('Nunito')..addFont(rootBundle.load('assets/fonts/Nunito.ttf'))).load();
    await _write('assets/icon/icon.png', (c, s) {
      _background(c, s);
      _content(c, s, 1);
    });
    await _write('assets/icon/icon_bg.png', _background);
    // Android uyarlanabilir ikon: içerik ortadaki ~%61'lik güvenli dairede kalmalı (yazının köşeleri dahil).
    await _write('assets/icon/icon_fg.png', (c, s) => _content(c, s, .55));
  });
}
