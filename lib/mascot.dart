import 'dart:math';
import 'package:flutter/material.dart';
import 'theme.dart';

enum PulsiMood { happy, cheer, sad, sleepy }

/// Birim kareye göre dolgun kalp yolu. Maskot ve yaşam kalbi aynı eğriyi kullanır.
Path heartPath(Rect r) {
  Offset q(double x, double y) => Offset(r.left + x * r.width, r.top + y * r.height);
  final p = Path();
  final s = q(.5, .95);
  p.moveTo(s.dx, s.dy);
  void cub(double x1, double y1, double x2, double y2, double x3, double y3) {
    final a = q(x1, y1), b = q(x2, y2), c = q(x3, y3);
    p.cubicTo(a.dx, a.dy, b.dx, b.dy, c.dx, c.dy);
  }

  cub(.16, .78, 0, .52, 0, .31);
  cub(0, .12, .15, 0, .30, 0);
  cub(.41, 0, .48, .07, .5, .18);
  cub(.52, .07, .59, 0, .70, 0);
  cub(.85, 0, 1, .12, 1, .31);
  cub(1, .52, .84, .78, .5, .95);
  p.close();
  return p;
}

const _dark = Color(0xFFD6264C);
const _mid = Color(0xFFFF4C6C);
const _light = Color(0xFFFF8096);
const _eye = Color(0xFF341630);
const _mouth = Color(0xFF64162E);

class PulsiPainter extends CustomPainter {
  PulsiPainter({required this.mood, this.blink = 0, this.look = Offset.zero, this.limbs = true});
  final PulsiMood mood;
  final double blink;
  final Offset look;
  final bool limbs;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    Offset o(double x, double y) => Offset(x * s, y * s);
    final fill = Paint()..color = _dark;

    if (limbs) {
      canvas.drawOval(Rect.fromLTRB(.24 * s, .945 * s, .76 * s, .99 * s), Paint()..color = const Color(0x3D3C143C));
      for (final fx in [.36, .64]) {
        canvas.drawOval(Rect.fromLTRB((fx - .06) * s, .88 * s, (fx + .06) * s, .965 * s), fill);
      }
      final arms = mood == PulsiMood.cheer ? [o(.065, .36), o(.935, .36)] : [o(.045, .62), o(.955, .62)];
      for (final a in arms) {
        canvas.drawCircle(a, .062 * s, fill);
        canvas.drawOval(Rect.fromLTRB(a.dx - .03 * s, a.dy - .04 * s, a.dx - .005 * s, a.dy - .015 * s), Paint()..color = const Color(0x46FFFFFF));
      }
    }

    // gövde: dolgun kalp, uçları yuvarlatılmış
    final body = Rect.fromLTWH(.07 * s, .09 * s, .86 * s, .80 * s);
    final shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [_light, _mid, _dark],
      stops: [0, .45, 1],
    ).createShader(body);
    final path = heartPath(body.deflate(.016 * s));
    canvas.drawPath(path, Paint()..shader = shader);
    canvas.drawPath(
        path,
        Paint()
          ..shader = shader
          ..style = PaintingStyle.stroke
          ..strokeWidth = .032 * s
          ..strokeJoin = StrokeJoin.round);

    // parlama
    canvas.save();
    canvas.translate(.225 * s, .18 * s);
    canvas.rotate(-30 * pi / 180);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: .15 * s, height: .085 * s), Paint()..color = const Color(0x96FFFFFF));
    canvas.restore();
    canvas.drawCircle(o(.33, .229), .014 * s, Paint()..color = const Color(0x8CFFFFFF));

    // perçem
    final curl = Path()
      ..moveTo(.50 * s, .19 * s)
      ..cubicTo(.46 * s, .06 * s, .62 * s, -.005 * s, .615 * s, .085 * s);
    canvas.drawPath(
        curl,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = .03 * s
          ..color = _dark);

    // gözler
    final sleepy = mood == PulsiMood.sleepy;
    for (final ex in [.335, .665]) {
      final cx = ex * s, cy = .505 * s;
      if (sleepy || blink > .85) {
        canvas.drawArc(
            Rect.fromLTRB(cx - .07 * s, cy - .04 * s, cx + .07 * s, cy + .05 * s),
            200 * pi / 180,
            140 * pi / 180,
            false,
            Paint()
              ..color = _eye
              ..style = PaintingStyle.stroke
              ..strokeCap = StrokeCap.round
              ..strokeWidth = .022 * s);
        continue;
      }
      final rx = .078 * s;
      final ry = .098 * s * (mood == PulsiMood.sad ? 1.05 : 1.0) * (1 - blink * .85);
      final eye = Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2);
      canvas.drawOval(eye, Paint()..color = _eye);
      canvas.save();
      canvas.clipPath(Path()..addOval(eye));
      canvas.drawOval(Rect.fromLTRB(cx - rx * .78, cy - ry * .1, cx + rx * .78, cy + ry * .92), Paint()..color = const Color(0xAA8C3E54));
      canvas.restore();
      if (blink < .4) {
        final lx = look.dx * .01 * s, ly = look.dy * .01 * s;
        canvas.drawCircle(Offset(cx - rx * .62 + .03 * s + lx, cy - ry * .7 + .03 * s + ly), .03 * s, Paint()..color = Colors.white);
        canvas.drawCircle(Offset(cx + rx * .2 + .014 * s + lx, cy + ry * .28 + .014 * s + ly), .014 * s, Paint()..color = const Color(0xEBFFFFFF));
      }
    }

    if (mood == PulsiMood.sad) {
      final brow = Paint()
        ..color = _mouth
        ..strokeWidth = .018 * s
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(o(.26, .37), o(.40, .335), brow);
      canvas.drawLine(o(.74, .37), o(.60, .335), brow);
      canvas.drawOval(Rect.fromLTRB(.385 * s, .62 * s, .415 * s, .675 * s), Paint()..color = const Color(0xE696D7FF));
    }

    // yanaklar
    for (final cx in [.205, .795]) {
      canvas.drawOval(
        Rect.fromLTRB((cx - .058) * s, .60 * s, (cx + .058) * s, .67 * s),
        Paint()
          ..color = const Color(0xD2FF96AC)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, .006 * s),
      );
    }

    // ağız
    switch (mood) {
      case PulsiMood.happy:
      case PulsiMood.cheer:
        final w = mood == PulsiMood.happy ? .058 : .075;
        final h = mood == PulsiMood.happy ? .055 : .085;
        final m = Path()
          ..moveTo((.5 - w) * s, .625 * s)
          ..cubicTo((.5 - w * .8) * s, (.625 + h * 1.3) * s, (.5 + w * .8) * s, (.625 + h * 1.3) * s, (.5 + w) * s, .625 * s)
          ..close();
        canvas.drawPath(m, Paint()..color = _mouth);
        canvas.save();
        canvas.clipPath(m);
        canvas.drawOval(Rect.fromLTRB(.47 * s, (.625 + h * .55) * s, .53 * s, (.625 + h * 1.15) * s), Paint()..color = const Color(0xFFFF7088));
        canvas.restore();
        break;
      case PulsiMood.sad:
        canvas.drawPath(
            Path()
              ..moveTo(.455 * s, .665 * s)
              ..cubicTo(.48 * s, .63 * s, .52 * s, .63 * s, .545 * s, .665 * s),
            Paint()
              ..color = _mouth
              ..style = PaintingStyle.stroke
              ..strokeCap = StrokeCap.round
              ..strokeWidth = .017 * s);
        break;
      case PulsiMood.sleepy:
        canvas.drawOval(Rect.fromLTRB(.48 * s, .62 * s, .52 * s, .665 * s), Paint()..color = _mouth);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant PulsiPainter old) =>
      old.mood != mood || old.blink != blink || old.look != look || old.limbs != limbs;
}

/// Canlı maskot: nefes alır, göz kırpar, sevinince zıplar.
class Pulsi extends StatefulWidget {
  const Pulsi({
    super.key,
    this.size = 120,
    this.mood = PulsiMood.happy,
    this.look = Offset.zero,
    this.animate = true,
    this.limbs = true,
  });
  final double size;
  final PulsiMood mood;
  final Offset look;
  final bool animate, limbs;

  @override
  State<Pulsi> createState() => _PulsiState();
}

class _PulsiState extends State<Pulsi> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 3200));

  @override
  void initState() {
    super.initState();
    if (widget.animate) _c.repeat();
  }

  @override
  void didUpdateWidget(covariant Pulsi old) {
    super.didUpdateWidget(old);
    if (widget.animate && !_c.isAnimating) _c.repeat();
    if (!widget.animate && _c.isAnimating) _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sz = widget.size;
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final v = _c.value;
        final breathe = sin(v * 2 * pi);
        final jump = widget.mood == PulsiMood.cheer ? sin(v * 2 * pi * 3).abs() * sz * .06 : 0.0;
        final blink = (1 - ((v - .93).abs() / .025)).clamp(0.0, 1.0).toDouble();
        return Transform.translate(
          offset: Offset(0, -jump + breathe * sz * .008),
          child: Transform.scale(
            scale: 1 + breathe * .014,
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              width: sz,
              height: sz,
              child: CustomPaint(painter: PulsiPainter(mood: widget.mood, blink: blink, look: widget.look, limbs: widget.limbs)),
            ),
          ),
        );
      },
    );
  }
}

/// Yaşam kalbi (dolu ya da boş).
class HeartIcon extends StatelessWidget {
  const HeartIcon({super.key, this.size = 26, this.filled = true});
  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) => SizedBox(width: size, height: size, child: CustomPaint(painter: _HeartPainter(filled)));
}

class _HeartPainter extends CustomPainter {
  _HeartPainter(this.filled);
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTWH(size.width * .04, size.height * .08, size.width * .92, size.height * .86);
    final p = heartPath(r);
    if (filled) {
      canvas.drawPath(
        p,
        Paint()
          ..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_light, _mid, _dark], stops: [0, .45, 1]).createShader(r),
      );
      canvas.drawOval(Rect.fromLTWH(size.width * .2, size.height * .2, size.width * .2, size.height * .11), Paint()..color = const Color(0x88FFFFFF));
    } else {
      canvas.drawPath(p, Paint()..color = C.line);
    }
  }

  @override
  bool shouldRepaint(covariant _HeartPainter old) => old.filled != filled;
}
