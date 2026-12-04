import 'dart:math';
import 'package:flutter/material.dart';
import 'l10n.dart';
import 'rhythms.dart';
import 'synth.dart';
import 'theme.dart';

/// Hastane monitörü gibi görünen EKG şeridi.
/// Izgara gerçek ölçüde: büyük kare = 0,20 sn (25 mm/sn), küçük kare = 0,04 sn.
class EcgStrip extends StatefulWidget {
  const EcgStrip({
    super.key,
    required this.rhythmId,
    this.seed = 1,
    this.height = 150,
    this.sweep = false,
    this.animateIn = true,
    this.label = true,
    this.radius = 18,
    this.window,
    this.replayOnTap = true,
  }) : referenceBeat = false;

  const EcgStrip.referenceBeat({super.key, this.height = 150})
      : rhythmId = 'nsr',
        seed = 1,
        sweep = false,
        animateIn = false,
        label = true,
        radius = 18,
        window = 1,
        replayOnTap = false,
        referenceBeat = true;

  static const frameWidth = 2.0;

  final String rhythmId;
  final int seed;

  /// Şeridin kaç saniye göstereceği; verilmezse ritmin kendi penceresi.
  /// Küçük önizlemede kısa pencere, kompleksleri gerçek oranında gösterir.
  final double? window;
  final double height, radius;
  final bool sweep, animateIn, label, referenceBeat, replayOnTap;

  @override
  State<EcgStrip> createState() => _EcgStripState();
}

class _EcgStripState extends State<EcgStrip> with SingleTickerProviderStateMixin {
  static const pages = 5;
  late final AnimationController _c = AnimationController(vsync: this);
  late EcgSignal _sig;
  late double _win;

  void _prepare() {
    _win = widget.window ?? rhythmById(widget.rhythmId)?.window ?? 5.0;
    _sig = widget.referenceBeat
        ? Synth.cleanBeat()
        : Synth.make(widget.rhythmId, seconds: _win * (widget.sweep ? pages : 1), seed: widget.seed);
    _c.stop();
    if (widget.sweep) {
      _c.duration = Duration(milliseconds: (_win * pages * 1000).round());
      _c.repeat();
    } else {
      _c.duration = const Duration(milliseconds: 1400);
      if (widget.animateIn) {
        _c.forward(from: 0);
      } else {
        _c.value = 1;
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  @override
  void didUpdateWidget(covariant EcgStrip old) {
    super.didUpdateWidget(old);
    if (old.rhythmId != widget.rhythmId || old.seed != widget.seed || old.sweep != widget.sweep || old.window != widget.window || old.referenceBeat != widget.referenceBeat) _prepare();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.sweep || !widget.replayOnTap ? null : () => _c.forward(from: 0),
      child: Container(
        height: widget.height,
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [C.monitor2, C.monitor]),
          borderRadius: BorderRadius.circular(widget.radius),
          border: Border.all(color: const Color(0xFF1F3050), width: EcgStrip.frameWidth),
          boxShadow: const [BoxShadow(color: Color(0xFF060C17), offset: Offset(0, 4))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.radius - 2),
          child: Stack(children: [
            Positioned.fill(
              child: CustomPaint(painter: _StripPainter(_sig, _win, _c, widget.sweep, pages)),
            ),
            if (widget.label)
              Positioned(
                left: 12,
                top: 8,
                child: Text(t('II   25 mm/sn', 'II   25 mm/s'), style: ts(10.5, 800, C.trace.withValues(alpha: .55), 1, .8)),
              ),
          ]),
        ),
      ),
    );
  }
}

class _StripPainter extends CustomPainter {
  _StripPainter(this.sig, this.win, this.ctrl, this.sweep, this.pages) : super(repaint: ctrl);
  final EcgSignal sig;
  final double win;
  final AnimationController ctrl;
  final bool sweep;
  final int pages;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final box = w / (win / 0.2);
    final baseY = h * .58;
    final pxMv = min(box * 4, h * .36);

    // ızgara
    final small = box / 5;
    if (small >= 3.4) {
      final minor = Paint()
        ..color = const Color(0x1439FFA0)
        ..strokeWidth = 1;
      for (var x = 0.0; x <= w + .5; x += small) {
        canvas.drawLine(Offset(x, 0), Offset(x, h), minor);
      }
      for (var y = 0.0; y <= h + .5; y += small) {
        canvas.drawLine(Offset(0, y), Offset(w, y), minor);
      }
    }
    final major = Paint()
      ..color = const Color(0x2E39FFA0)
      ..strokeWidth = 1.2;
    for (var x = 0.0; x <= w + .5; x += box) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), major);
    }
    for (var y = 0.0; y <= h + .5; y += box) {
      canvas.drawLine(Offset(0, y), Offset(w, y), major);
    }

    final ws = (win * sig.fs).round();
    Path seg(int page, int from, int to) {
      final base = min(page * ws, max(0, sig.y.length - ws));
      final p = Path();
      var first = true;
      for (var j = max(0, from); j <= to && base + j < sig.y.length; j++) {
        final x = j / ws * w;
        final y = baseY - sig.y[base + j] * pxMv;
        if (first) {
          p.moveTo(x, y);
          first = false;
        } else {
          p.lineTo(x, y);
        }
      }
      return p;
    }

    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 6
      ..color = C.trace.withValues(alpha: .16);
    final core = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.3
      ..color = C.trace;

    int page = 0;
    int jCur;
    bool running = true;
    if (sweep) {
      final t = ctrl.value * pages * win;
      page = (t / win).floor().clamp(0, pages - 1).toInt();
      jCur = (((t - page * win) / win) * ws).floor();
    } else {
      jCur = (ctrl.value * ws).floor();
      running = ctrl.value < 1;
    }
    jCur = jCur.clamp(0, ws - 1).toInt();

    if (sweep) {
      final prev = (page - 1 + pages) % pages;
      final gap = (ws * .07).round();
      final old = seg(prev, jCur + gap, ws - 1);
      canvas.drawPath(old, Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 2.1
        ..color = C.trace.withValues(alpha: .42));
    }
    final cur = seg(page, 0, jCur);
    canvas.drawPath(cur, glow);
    canvas.drawPath(cur, core);

    if (running) {
      final base = min(page * ws, max(0, sig.y.length - ws));
      final idx = min(base + jCur, sig.y.length - 1);
      final head = Offset(jCur / ws * w, baseY - sig.y[idx] * pxMv);
      canvas.drawCircle(head, 7, Paint()..color = C.trace.withValues(alpha: .25));
      canvas.drawCircle(head, 3.4, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _StripPainter old) => old.sig != sig || old.win != win || old.sweep != sweep;
}
