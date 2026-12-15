import 'dart:math';
import 'package:flutter/material.dart';
import 'l10n.dart';
import 'lesson_translations.dart';
import 'rhythms.dart';
import 'synth.dart';
import 'theme.dart';

/// Ekran okuyucu için şeridin metin karşılığı: görenin şeritten okuduğu ölçütler.
/// Ritmin adı verilmez; soru ekranında cevabı söylemeden aynı bilgiyi sunar.
String stripSemanticsLabel(String rhythmId) {
  final r = rhythmById(rhythmId);
  final head = t('EKG şeridi', 'ECG strip');
  if (r == null) return head;
  return [
    head,
    t('Hız: {0}', 'Rate: {0}', [r.rate]),
    t('Düzen: {0}', 'Regularity: {0}', [r.regular]),
    t('P dalgası: {0}', 'P wave: {0}', [r.pWave]),
    t('PR aralığı: {0}', 'PR interval: {0}', [r.pr]),
    t('QRS: {0}', 'QRS: {0}', [r.qrs]),
  ].join('. ');
}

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
    this.allowZoom = false,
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
        allowZoom = false,
        referenceBeat = true;

  static const frameWidth = 2.0;

  final String rhythmId;
  final int seed;

  /// Şeridin kaç saniye göstereceği; verilmezse ritmin kendi penceresi.
  /// Küçük önizlemede kısa pencere, kompleksleri gerçek oranında gösterir.
  final double? window;
  final double height, radius;
  final bool sweep, animateIn, label, referenceBeat, replayOnTap, allowZoom;

  @override
  State<EcgStrip> createState() => _EcgStripState();
}

class _EcgStripState extends State<EcgStrip> with SingleTickerProviderStateMixin {
  static const pages = 5;
  late final AnimationController _c = AnimationController(vsync: this);
  late EcgSignal _sig;
  late double _win;
  bool _reduceMotion = false;
  bool _prepared = false;
  bool _paused = false;
  bool _zoomed = false;
  bool get _sweep => widget.sweep && !_reduceMotion;

  void _prepare() {
    _zoomed = false;
    _win = widget.window ?? rhythmById(widget.rhythmId)?.window ?? 5.0;
    _sig = widget.referenceBeat
        ? Synth.cleanBeat()
        : Synth.make(widget.rhythmId, seconds: _win * (_sweep ? pages : 1), seed: widget.seed);
    _c.stop();
    _paused = false;
    if (_sweep) {
      _c.duration = Duration(milliseconds: (_win * pages * 1000).round());
      _c.repeat();
    } else {
      _c.duration = const Duration(milliseconds: 1400);
      if (widget.animateIn && !_reduceMotion) {
        _c.forward(from: 0);
      } else {
        _c.value = 1;
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (!_prepared || _reduceMotion != reduce) {
      _reduceMotion = reduce;
      _prepared = true;
      _prepare();
    }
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

  void _toggleSweep() {
    setState(() {
      _paused = !_paused;
      if (_paused) {
        _c.stop();
      } else {
        _c.repeat();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final strip = GestureDetector(
      onTap: widget.sweep || _reduceMotion || !widget.replayOnTap ? null : () => _c.forward(from: 0),
      child: Container(
        height: widget.height,
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [C.monitor2, C.monitor]),
          borderRadius: BorderRadius.circular(widget.radius),
          border: Border.all(color: C.monitorFrame, width: EcgStrip.frameWidth),
          boxShadow: const [BoxShadow(color: Color(0xFF060C17), offset: Offset(0, 4))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.radius - 2),
          child: Stack(children: [
            Positioned.fill(
              child: CustomPaint(painter: _StripPainter(_sig, _win, _c, _sweep, pages)),
            ),
            if (widget.label)
              Positioned(
                left: 12,
                top: 8,
                child: Text(t('II   25 mm/sn', 'II   25 mm/s'), style: ts(10.5, 800, C.trace.withValues(alpha: .76), 1, .5)),
              ),
            if (_sweep)
              PositionedDirectional(
                top: Space.xs,
                end: Space.xs,
                child: IconButton(
                  color: C.trace,
                  style: IconButton.styleFrom(backgroundColor: C.monitor),
                  tooltip: _paused ? t('Şeridi oynat', 'Play strip') : t('Şeridi durdur', 'Pause strip'),
                  onPressed: _toggleSweep,
                  icon: Icon(_paused ? Icons.play_arrow_rounded : Icons.pause_rounded),
                ),
              ),
          ]),
        ),
      ),
    );
    // Çizim ve "II 25 mm/sn" etiketi ekran okuyucuya tek bir görsel olarak, ölçütleriyle okunur.
    // Duraklat düğmesi ayrı bir öğe olarak erişilebilir kalır.
    final chart = Semantics(
      container: true,
      image: true,
      label: stripSemanticsLabel(widget.rhythmId),
      child: strip,
    );
    if (!widget.allowZoom) return chart;
    return LayoutBuilder(builder: (context, constraints) {
      // Küçük kareler yakın görünümde 7 piksel olsun, kayıt süresi değişmesin.
      final width = _win * 25 * 7 + 2 * EcgStrip.frameWidth;
      if (width <= constraints.maxWidth) return chart;
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (_zoomed)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(width: width, child: chart),
          )
        else
          chart,
        TextButton.icon(
          onPressed: () => setState(() => _zoomed = !_zoomed),
          icon: Icon(_zoomed ? Icons.zoom_out : Icons.zoom_in),
          label: Text(_zoomed ? lessonText('Şeridin tamamını göster') : lessonText('Kareleri büyüt')),
        ),
        if (_zoomed) Text(lessonText('Diğer atımları görmek için şeridi yana kaydır.'), style: Txt.small),
      ]);
    });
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
        ..color = C.gridMinor
        ..strokeWidth = 1;
      for (var x = 0.0; x <= w + .5; x += small) {
        canvas.drawLine(Offset(x, 0), Offset(x, h), minor);
      }
      for (var y = 0.0; y <= h + .5; y += small) {
        canvas.drawLine(Offset(0, y), Offset(w, y), minor);
      }
    }
    final major = Paint()
      ..color = C.gridMajor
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
      ..strokeWidth = 2.1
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
