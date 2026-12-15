import 'package:flutter/material.dart';
import 'course.dart';
import 'heart_cycle.dart';
import 'l10n.dart';
import 'lesson_copy.dart';
import 'protocols.dart';
import 'lesson_interactions.dart';
import 'rhythm_lesson_hooks.dart';
import 'strip.dart';
import 'rhythm_comparison.dart';
import 'rhythm_name.dart';
import 'rhythms.dart';
import 'synth.dart';
import 'theme.dart';

/// Tuvale etiket yazar. Yön dile göre (Arapçada sağdan sola); [maxWidth] verilirse sığmayan metin küçültülür.
void _text(Canvas c, String s, Offset at, {Color color = Colors.white, double size = 11.5, bool center = true, int weight = 800, double? maxWidth}) {
  TextPainter make(double sz) => TextPainter(
        text: TextSpan(text: s, style: ts(sz, weight, color, 1)),
        textDirection: Lang.i.rtl ? TextDirection.rtl : TextDirection.ltr,
      )..layout();
  var tp = make(size);
  if (maxWidth != null && maxWidth > 0 && tp.width > maxWidth) {
    tp = make((size * maxWidth / tp.width).clamp(8.0, size).toDouble());
  }
  c.drawText(tp, center ? Offset(at.dx - tp.width / 2, at.dy - tp.height / 2) : at);
}

extension on Canvas {
  void drawText(TextPainter tp, Offset o) => tp.paint(this, o);
}

BoxDecoration _monitor() => BoxDecoration(
      gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [C.monitor2, C.monitor]),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFF1F3050), width: 2),
      boxShadow: const [BoxShadow(color: Color(0xFF060C17), offset: Offset(0, 4))],
    );

void _grid(Canvas canvas, Size size, double box) {
  final small = box / 5;
  final minor = Paint()
    ..color = const Color(0x1439FFA0)
    ..strokeWidth = 1;
  final major = Paint()
    ..color = const Color(0x3039FFA0)
    ..strokeWidth = 1.3;
  for (var x = 0.0; x <= size.width + .5; x += small) {
    canvas.drawLine(Offset(x, 0), Offset(x, size.height), minor);
  }
  for (var y = 0.0; y <= size.height + .5; y += small) {
    canvas.drawLine(Offset(0, y), Offset(size.width, y), minor);
  }
  for (var x = 0.0; x <= size.width + .5; x += box) {
    canvas.drawLine(Offset(x, 0), Offset(x, size.height), major);
  }
  for (var y = 0.0; y <= size.height + .5; y += box) {
    canvas.drawLine(Offset(0, y), Offset(size.width, y), major);
  }
}

/// EKG kâğıdı şeması: küçük kare, büyük kare ve zaman ekseni.
class PaperDiagram extends StatelessWidget {
  const PaperDiagram({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (_, c) {
      final h = c.maxWidth / 10 * 4.2;
      return Container(
        height: h,
        decoration: _monitor(),
        child: ClipRRect(borderRadius: BorderRadius.circular(16), child: CustomPaint(painter: _PaperPainter(), size: Size(c.maxWidth, h))),
      );
    });
  }
}

class _PaperPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final box = size.width / 10;
    _grid(canvas, size, box);
    final small = box / 5;
    // 1 küçük kare
    final sx = box * 1.0, sy = box * 0.6;
    canvas.drawRect(Rect.fromLTWH(sx, sy, small, small), Paint()..color = C.sun);
    _text(canvas, t('1 küçük kare = 0,04 sn', '1 small square = 0.04 s'), Offset(sx + small + 8, sy + small / 2), color: C.sun, center: false, size: 12, maxWidth: size.width - sx - small - 14);
    // 1 büyük kare
    final bx = box * 3.0, by = box * 1.6;
    canvas.drawRect(
        Rect.fromLTWH(bx, by, box, box),
        Paint()
          ..color = C.mint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3);
    canvas.drawRect(Rect.fromLTWH(bx, by, box, box), Paint()..color = const Color(0x2239FFA0));
    final room = size.width - bx - box - 14;
    _text(canvas, t('1 büyük kare', '1 large square'), Offset(bx + box + 8, by + box * .35), color: C.mint, center: false, size: 12, maxWidth: room);
    _text(canvas, t('= 5 küçük = 0,20 sn', '= 5 small = 0.20 s'), Offset(bx + box + 8, by + box * .7), color: C.mint, center: false, size: 12, maxWidth: room);
    // 5 büyük kare = 1 sn
    final ly = size.height - box * .55;
    final x0 = box * 1.0, x1 = box * 6.0;
    final line = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(x0, ly), Offset(x1, ly), line);
    canvas.drawLine(Offset(x0, ly - 6), Offset(x0, ly + 6), line);
    canvas.drawLine(Offset(x1, ly - 6), Offset(x1, ly + 6), line);
    _text(canvas, t('5 büyük kare = 1 saniye', '5 large squares = 1 second'), Offset((x0 + x1) / 2, ly - 14), size: 12, maxWidth: (x1 - x0) + box * 1.8);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Bir atımın şeması: P, Q, R, S, T ve PR ile QRS aralıkları.
class AnatomyDiagram extends StatelessWidget {
  const AnatomyDiagram({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      decoration: _monitor(),
      child: ClipRRect(borderRadius: BorderRadius.circular(16), child: CustomPaint(painter: _AnatomyPainter(), size: Size.infinite)),
    );
  }
}

class _AnatomyPainter extends CustomPainter {
  final sig = Synth.cleanBeat();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final box = w / 5; // 1 sn penceresi = 5 büyük kare
    _grid(canvas, size, box);
    final baseY = h * .56;
    final pxMv = h * .38;
    double x(double sec) => sec / 1.0 * w;
    double y(double mv) => baseY - mv * pxMv;

    final path = Path();
    for (var i = 0; i < sig.y.length; i++) {
      final px = i / sig.fs * w, py = y(sig.y[i]);
      if (i == 0) {
        path.moveTo(px, py);
      } else {
        path.lineTo(px, py);
      }
    }
    canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..strokeJoin = StrokeJoin.round
          ..color = C.trace.withValues(alpha: .16));
    canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = C.trace);

    void tag(String s, double sec, double yy, Color c) {
      final p = Offset(x(sec), yy);
      canvas.drawCircle(p, 12, Paint()..color = c);
      _text(canvas, s, p, color: const Color(0xFF0A1322), size: 13, weight: 900);
    }

    tag('P', .34, y(.14) - 20, C.sky);
    tag('Q', .472, y(-.09) + 22, C.grape);
    tag('R', .5, y(1.0) - 18, C.heart);
    tag('S', .532, y(-.2) + 22, C.orange);
    tag('T', .76, y(.3) - 20, C.sun);

    void bracket(double a, double b, double yy, String label, Color c) {
      final p = Paint()
        ..color = c
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(x(a), yy), Offset(x(b), yy), p);
      canvas.drawLine(Offset(x(a), yy - 5), Offset(x(a), yy + 5), p);
      canvas.drawLine(Offset(x(b), yy - 5), Offset(x(b), yy + 5), p);
      _text(canvas, label, Offset(x((a + b) / 2), yy + 14), color: c, size: 11.5);
    }

    bracket(.295, .46, h * .80, t('PR  0,12-0,20 sn', 'PR  0.12-0.20 s'), C.grape);
    bracket(.46, .56, h * .91, t('QRS  < 0,12 sn', 'QRS  < 0.12 s'), C.sun);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Bir öğretim sayfasını (başlık, şema, maddeler, tablo) çizer.
class TeachView extends StatefulWidget {
  const TeachView({super.key, required this.page, required this.color});
  final TeachPage page;
  final Color color;

  @override
  State<TeachView> createState() => _TeachViewState();
}

class _TeachViewState extends State<TeachView> {
  final _scroll = ScrollController();

  TeachPage get page => widget.page;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Widget _visual() {
    switch (page.visual) {
      case TeachVisual.heart:
        return HeartCycle(key: ValueKey('hc${page.stripId}'), scene: page.stripId);
      case TeachVisual.paper:
        return const PaperDiagram();
      case TeachVisual.anatomy:
        return const AnatomyDiagram();
      case TeachVisual.regular:
        return const EcgStrip(rhythmId: 'nsr', seed: 11, height: 150);
      case TeachVisual.irregular:
        return const EcgStrip(rhythmId: 'af', seed: 11, height: 150);
      case TeachVisual.both:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t('Düzenli: R-R aralıkları eşit', 'Regular: the R-R intervals are equal'), style: ts(14, 800, C.mintDark)),
          const SizedBox(height: 6),
          EcgStrip(rhythmId: 'nsr', seed: 12, window: 6, height: 110, label: false),
          const SizedBox(height: 14),
          Text(t('Düzen yok: aralıklar rastgele', 'Irregularly irregular: the intervals are random'), style: ts(14, 800, C.heartDark)),
          const SizedBox(height: 6),
          EcgStrip(rhythmId: 'af', seed: 8, window: 6, height: 110, label: false),
        ]);
      case TeachVisual.compare:
        final r = rhythmById(page.stripId)!;
        return RhythmComparison(rhythm: r, other: r.comparison!);
      case TeachVisual.strip:
        return EcgStrip(
          key: ValueKey('ts${page.stripId}'),
          rhythmId: page.stripId,
          seed: page.seeds.isEmpty ? 2 : page.seeds.first,
          height: 150,
          allowZoom: true,
          window: page.steps.length == 5 && trSixSecondQrs.containsKey(page.stripId) ? 6 : null,
        );
      case TeachVisual.variants:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var index = 0; index < page.variants.length; index++)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.md),
                child: Panel(
                  raised: false,
                  radius: Corners.card,
                  padding: const EdgeInsets.all(Space.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RhythmNameText(
                        page.variants[index].name,
                        findMentions: true,
                        style: Txt.h3,
                      ),
                      const SizedBox(height: Space.sm),
                      EcgStrip(
                        key: ValueKey('tv${page.stripId}$index'),
                        rhythmId: page.stripId,
                        seed: page.seeds[index],
                        height: 110,
                        allowZoom: true,
                        label: false,
                      ),
                      const SizedBox(height: Space.sm),
                      RhythmNameText(
                        page.variants[index].note,
                        findMentions: true,
                        style: Txt.body,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      case TeachVisual.none:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasVariants = page.visual == TeachVisual.variants;
    final hasVisual = page.visual != TeachVisual.none && !hasVariants;
    final predict = page.visual == TeachVisual.strip && page.steps.length == 5;
    final steps = page.visual == TeachVisual.none && page.steps.isNotEmpty
        ? fieldLessonSteps(page.stripId, page.steps)
        : page.steps;
    final labels = readingStepLabels;
    final content = <Widget>[
      if (page.image.isNotEmpty) ...[_art(page.image), const SizedBox(height: Space.lg)],
      if (hasVisual) ...[_visual(), const SizedBox(height: Space.lg)],
      if (page.markedSquares > 0) ...[
        ReferenceMeasureStrip(squares: page.markedSquares),
        const SizedBox(height: Space.md),
      ],
      if (page.lead.isNotEmpty && !page.recall) ...[_lead(), const SizedBox(height: Space.lg)],
      if (predict) ...[
        Text(lessonCopy.predict, style: Txt.h3),
        const SizedBox(height: Space.sm),
      ],
      for (var index = 0; index < steps.length; index++)
        if (predict)
          ExpansionTile(
            initiallyExpanded: true,
            tilePadding: EdgeInsets.zero,
            title: Text('${index + 1} · ${labels[index]}', style: Txt.h3),
            childrenPadding: const EdgeInsets.only(bottom: Space.md),
            expandedAlignment: AlignmentDirectional.centerStart,
            children: [RhythmNameText(page.steps[index], findMentions: true, style: Txt.body)],
          )
        else
        Padding(
          padding: const EdgeInsets.only(bottom: Space.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.xs),
                decoration: BoxDecoration(
                  color: widget.color.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(Corners.card),
                ),
                child: Text('${index + 1}', style: Txt.small.copyWith(color: C.ink)),
              ),
              const SizedBox(width: Space.sm),
              Expanded(
                child: RhythmNameText(steps[index], findMentions: true, style: Txt.body),
              ),
            ],
          ),
        ),
      for (final p in page.points)
        Padding(
          padding: const EdgeInsets.only(bottom: Space.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(top: Space.sm, end: Space.md),
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
                ),
              ),
              Expanded(child: RhythmNameText(p, findMentions: true, style: Txt.body)),
            ],
          ),
        ),
      if (hasVariants) _visual(),
      if (page.recall)
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text(t('İpucunu hatırla', 'Recall the clue'), style: Txt.h3),
          subtitle: Text(
            t(
              'Ayırt edici bulguyu söyle, sonra ipucunu aç.',
              'Name the distinguishing finding, then reveal the clue.',
            ),
            style: Txt.small.copyWith(color: C.englishName),
          ),
          children: [_lead()],
        ),
      if (page.rows.isNotEmpty) ...[
        const SizedBox(height: 4),
        Panel(
          raised: false,
          radius: Corners.card,
          padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.xs),
          child: Column(
            children: [
              for (var i = 0; i < page.rows.length; i++)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  decoration: BoxDecoration(
                    border: i == page.rows.length - 1
                        ? null
                        : const Border(bottom: BorderSide(color: C.line, width: 1.5)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(page.rows[i].split('|').first, style: ts(15.5, 700, C.ink)),
                      ),
                      Flexible(
                        child: Text(
                          page.rows[i].split('|').last,
                          style: ts(16.5, 900, C.ink),
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
      for (final text in page.footnotes)
        Padding(
          padding: const EdgeInsets.only(bottom: Space.sm),
          child: Text(text, style: Txt.small.copyWith(color: C.englishName)),
        ),
    ];
    return Scrollbar(
      controller: _scroll,
      thumbVisibility: true,
      child: CustomScrollView(
        controller: _scroll,
        semanticChildCount: content.length,
        slivers: [
          PinnedHeaderSliver(
            child: ColoredBox(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.md),
                child: Semantics(
                  header: true,
                  child: Row(children: [
                    Sticker(page.recall ? 'm_book' : hasVisual ? 'm_monitor' : 'm_doctor', size: 44),
                    const SizedBox(width: Space.sm),
                    Expanded(child: RhythmNameText(page.title, rhythmId: page.titleRhythmId, style: Txt.h2)),
                  ]),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.xl),
            sliver: SliverList.list(children: content),
          ),
        ],
      ),
    );
  }

  /// Yazısız ders çizimi. Dosya yoksa yer kaplamaz.
  Widget _art(String asset) => ClipRRect(
        borderRadius: BorderRadius.circular(Corners.card),
        child: AspectRatio(
          // Kalp dersinin çizimleri kare: kırpılırsa resmin anlattığı yol (akciğer, vücut) kesilir.
          aspectRatio: asset.contains('/heart_') ? 1 : 16 / 9,
          child: Image.asset(
            asset,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
            errorBuilder: (context, error, stack) => const SizedBox.shrink(),
          ),
        ),
      );

  Widget _lead() => Panel(
    color: C.heartBg,
    raised: false,
    radius: Corners.card,
    padding: const EdgeInsets.all(Space.md),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (page.leadTitle.isNotEmpty) ...[
        Text(page.leadTitle, style: Txt.small.copyWith(color: C.heartDark)),
        const SizedBox(height: Space.xs),
      ],
      RhythmNameText(page.lead, findMentions: true, style: ts(16, 800, C.ink, 1.35)),
    ]),
  );
}
