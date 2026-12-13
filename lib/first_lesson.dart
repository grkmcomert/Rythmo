part of 'screens_lesson.dart';

enum _CardiacNode { sa, av }

class _FirstLesson extends StatefulWidget {
  const _FirstLesson({super.key, required this.page, required this.map});
  final TeachPage page;
  final bool map;

  @override
  State<_FirstLesson> createState() => _FirstLessonState();
}

class _FirstLessonState extends State<_FirstLesson> {
  BeatPart? _review;
  int _chamber = 0;

  String get _pulsiPose {
    final page = widget.page;
    if (widget.map) return 'm_wave';
    if (page.recall) return 'm_party';
    return switch (page.beatPart) {
      BeatPart.p || BeatPart.st => 'm_doctor',
      BeatPart.pr || BeatPart.t => 'm_book',
      BeatPart.qrs || BeatPart.tp => 'm_monitor',
      null when page.steps.isNotEmpty => 'm_book',
      null when page.image.isNotEmpty => 'm_doctor',
      null => 'm_monitor',
    };
  }

  late final chambers = [
    (
      t('Sağ kulakçık', 'Right atrium'),
      t('Sağ atriyum', 'Right atrium'),
      .30,
      .425,
      t(
        'Vücuttan dönen kanı alır ve sağ karıncığa aktarır.',
        'Receives blood from the body and passes it to the right ventricle.',
      ),
    ),
    (
      t('Sol kulakçık', 'Left atrium'),
      t('Sol atriyum', 'Left atrium'),
      .60,
      .38,
      t(
        'Akciğerlerden gelen kanı alır ve sol karıncığa aktarır.',
        'Receives blood from the lungs and passes it to the left ventricle.',
      ),
    ),
    (
      t('Sağ karıncık', 'Right ventricle'),
      t('Sağ ventrikül', 'Right ventricle'),
      .38,
      .61,
      t(
        'Kanı oksijen alması için akciğerlere pompalar.',
        'Pumps blood to the lungs to pick up oxygen.',
      ),
    ),
    (
      t('Sol karıncık', 'Left ventricle'),
      t('Sol ventrikül', 'Left ventricle'),
      .58,
      .585,
      t(
        'Oksijenden zengin kanı vücuda pompalar.',
        'Pumps oxygen-rich blood to the body.',
      ),
    ),
  ];

  static const _nodes = [
    (_CardiacNode.sa, .292, .371, Color(0xFF5033B2)),
    (_CardiacNode.av, .381, .459, Color(0xFF00695E)),
  ];

  Widget bloodPath(TeachPage page) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        children: [
          for (final (i, name) in page.steps.indexed)
            Builder(
              builder: (_) {
                final lungs = i == 3;
                final color = lungs
                    ? C.grapeDark
                    : i < 3
                    ? const Color(0xFF1857A5)
                    : const Color(0xFFAB2544);
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: 42,
                        child: Column(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: color,
                              ),
                              child: Text(
                                '${i + 1}',
                                textScaler: TextScaler.noScaling,
                                style: ts(16, 900, Colors.white),
                              ),
                            ),
                            if (i < page.steps.length - 1)
                              Expanded(
                                child: Container(
                                  width: 3,
                                  color: color.withValues(alpha: .4),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(name, style: ts(17, 900, color)),
                              Text(
                                page.rows[i],
                                style: ts(15, 700, C.ink, 1.3),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget heart(String asset, {BeatPart? part}) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: part == null ? 340 : 268),
        child: AspectRatio(
          aspectRatio: 1 / .84,
          child: LayoutBuilder(
            builder: (_, box) {
              final w = box.maxWidth;
              return Stack(
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    child: Image.asset(
                      asset,
                      width: w,
                      height: w,
                      excludeFromSemantics: true,
                    ),
                  ),
                  if (!widget.map && part == null)
                    for (final node in _nodes)
                      Positioned(
                        left: w * node.$2 - 17,
                        top:
                            w * node.$3 -
                            (node.$1 == _CardiacNode.sa ? 16 : 10),
                        child: Container(
                          width: 34,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: node.$4,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(width: 2, color: Colors.white),
                          ),
                          child: Text(
                            node.$1.name.toUpperCase(),
                            textScaler: TextScaler.noScaling,
                            style: ts(14, 900, Colors.white, 1),
                          ),
                        ),
                      ),
                  if (widget.map)
                    for (final (i, c) in chambers.indexed)
                      Positioned(
                        left: w * c.$3 - 24,
                        top: w * c.$4 - 24,
                        child: Semantics(
                          button: true,
                          selected: _chamber == i,
                          label: c.$1,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => setState(() => _chamber = i),
                            child: SizedBox.square(
                              dimension: 48,
                              child: Center(
                                child: Container(
                                  width: 32,
                                  height: 32,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: i == _chamber ? C.sun : C.ink,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                  child: Text(
                                    '${i + 1}',
                                    textScaler: TextScaler.noScaling,
                                    style: ts(
                                      17,
                                      900,
                                      i == _chamber ? C.ink : Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = widget.page;
    final part = _review ?? page.beatPart;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(page.title, style: Txt.h2)),
          const SizedBox(height: 10),
          Text(page.points.first, style: Txt.body),
          if (page.image.isNotEmpty) heart(page.image),
          if (widget.map) ...[
            for (int row = 0; row < 2; row++)
              Row(
                textDirection: TextDirection.ltr,
                children: [
                  for (int i = row * 2; i < row * 2 + 2; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(3),
                        child: Material(
                          color: _chamber == i
                              ? C.grape.withValues(alpha: .12)
                              : C.bg,
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            onTap: () => setState(() => _chamber = i),
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Column(
                                children: [
                                  Text(
                                    '${i + 1} · ${chambers[i].$1}',
                                    textAlign: TextAlign.center,
                                    style: ts(15, 900, C.ink),
                                  ),
                                  if (chambers[i].$1 != chambers[i].$2)
                                    Text(
                                      chambers[i].$2,
                                      textAlign: TextAlign.center,
                                      style: ts(14, 700, C.grapeDark),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: Text(
                '${chambers[_chamber].$1} · ${chambers[_chamber].$5}',
                style: Txt.body,
              ),
            ),
          ],
          if (page.steps.isNotEmpty) ...[
            bloodPath(page),
          ] else if (page.image.isEmpty) ...[
            const SizedBox(height: 14),
            _BeatDiagram(
              height: 155,
              focus: part,
              recap: page.recall,
              overview: part == null && !page.recall,
              showLetters: part == BeatPart.qrs,
              onTap: page.recall
                  ? (i) => setState(() => _review = BeatPart.values[i])
                  : null,
            ),
            if (_review != null) ...[
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Text('${part!.title} · ${part.event}', style: Txt.body),
              ),
            ],
            if (part != null && part != BeatPart.tp)
              heart(
                'assets/images/lesson/heart_ekg_${part.index + 3}.jpg',
                part: part,
              ),
            if (part != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(switch (part) {
                  BeatPart.p => t(
                    'Sarı çizgiler uyarının iki kulakçığa yayılışını gösteriyor.',
                    'The yellow lines show the signal spreading through both atria.',
                  ),
                  BeatPart.pr => t(
                    'Sarı nokta AV düğümü. Sinyal burada yavaşlar, sonra karıncıklara doğru ilerler.',
                    'The yellow dot marks the AV node. The impulse slows here before reaching the ventricles.',
                  ),
                  BeatPart.qrs => t(
                    'Sarı dallar uyarıyı iki karıncığın kasına taşır.',
                    'The yellow branches carry the impulse to the muscle of both ventricles.',
                  ),
                  BeatPart.st => t(
                    'Oklar kanın karıncıklardan çıkışını gösteriyor. Çizgi düzken kasılma sürüyor.',
                    'The arrows show blood leaving the ventricles. Contraction continues while the line is flat.',
                  ),
                  BeatPart.t => t(
                    'Turkuaz renk, karıncık kasının elektriksel toparlanmasını gösteriyor.',
                    'Turquoise shows electrical recovery of the ventricular muscle.',
                  ),
                  BeatPart.tp =>
                    page.recall
                        ? t(
                            'T dalgasının sonundan bir sonraki atımın başlangıcına kadar uzanan düz bölümü izle.',
                            'Follow the flat section from the end of T to the next beat.',
                          )
                        : t(
                            'Soldaki geniş T dalgasını ve sağdaki küçük P dalgasını bul. Aradaki düz çizgi TP segmentidir.',
                            'Find the broad T on the left and the small P on the right. The flat line between them is the TP segment.',
                          ),
                }, style: Txt.body),
              ),
          ],
          for (final (i, line) in page.points.skip(1).indexed) ...[
            if (page.rows.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  '${_nodes[i].$1.name.toUpperCase()} · ${page.rows[i]}',
                  style: ts(17, 900, _nodes[i].$4),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(line, style: Txt.body),
            ),
          ],
          for (final detail in page.details)
            ExpansionTile(
              initiallyExpanded: !page.recall,
              tilePadding: EdgeInsets.zero,
              title: Text(detail.title, style: Txt.h3),
              children: [
                if (detail.image.isNotEmpty)
                  Image.asset(detail.image, excludeFromSemantics: true),
                if (detail.visual == TeachVisual.strip)
                  EcgStrip(
                    rhythmId: detail.stripId,
                    seed: detail.seeds.first,
                    height: 140,
                  ),
                for (final line in [...detail.points, ...detail.rows])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(line.replaceAll('|', ' · '), style: Txt.body),
                    ),
                  ),
              ],
            ),
          if (_review == null) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Sticker(
                  _pulsiPose,
                  size: MediaQuery.sizeOf(context).width < 360 ? 56 : 76,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Bubble(
                    color: Color.alphaBlend(
                      C.grape.withValues(alpha: .08),
                      Colors.white,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(page.lead, style: ts(16, 800, C.ink, 1.35)),
                        if (page.steps.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(lessonCopy.marrow, style: Txt.body),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _BeatDiagram extends StatelessWidget {
  const _BeatDiagram({
    required this.height,
    required this.focus,
    required this.recap,
    required this.showLetters,
    required this.onTap,
    this.choice,
    this.overview = false,
  });

  final int? choice;
  final double height;
  final BeatPart? focus;
  final bool recap, showLetters, overview;
  final ValueChanged<int>? onTap;

  static List<String> get _shapes => [
    t('İlk küçük yuvarlak dalga', 'First small rounded wave'),
    t('Küçük dalgadan sonraki düz bölüm', 'Flat section after the small wave'),
    t('Ortadaki sivri bölüm', 'Sharp complex in the middle'),
    t(
      'Sivri bölümden sonraki düz bölüm',
      'Flat section after the sharp complex',
    ),
    t('Geniş yuvarlak dalga', 'Broad rounded wave'),
    t('Son dalgadan sonraki düz bölüm', 'Flat section after the last wave'),
  ];

  @override
  Widget build(BuildContext context) {
    final active = focus;
    final shapes = onTap != null && !recap ? _shapes : null;
    final nextP = active == BeatPart.tp && !recap;
    return Material(
      color: C.monitor,
      borderRadius: BorderRadius.circular(Corners.card),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Semantics(
              image: true,
              label: active == null
                  ? t(
                      'Tek atım şeması, soldan sağa okunur.',
                      'One beat, read from left to right',
                    )
                  : active.title,
              child: CustomPaint(painter: _BeatPainter(active, nextP)),
            ),
            if (showLetters || overview)
              for (final marker in [
                if (overview) ('P', .51, .34),
                ('Q', 2.17, .73),
                ('R', 2.46, .085),
                ('S', 2.78, .76),
                if (overview) ('T', 4.6, .26),
              ])
                Align(
                  alignment: FractionalOffset(marker.$2 / 6, marker.$3),
                  child: Text(
                    marker.$1,
                    style: ts(overview ? 14.0 : 12.0, 900, C.sun, 1),
                    textScaler: TextScaler.noScaling,
                  ),
                ),
            Row(
              textDirection: TextDirection.ltr,
              children: [
                for (final part in BeatPart.values)
                  Expanded(
                    child: Semantics(
                      button: onTap != null,
                      selected: choice == part.index,
                      label: onTap == null
                          ? null
                          : recap
                          ? part.title
                          : shapes![part.index],
                      child: InkWell(
                        key: ValueKey('beat-${part.label}'),
                        onTap: onTap == null ? null : () => onTap!(part.index),
                        focusColor: Colors.white30,
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(2, 0, 2, 9),
                            child: FittedBox(
                              child: Text(
                                choice == part.index && !recap
                                    ? '▲'
                                    : choice == part.index && active != part
                                    ? '✕ ${part.label}'
                                    : recap ||
                                          active == part ||
                                          (nextP && part == BeatPart.t)
                                    ? part.label
                                    : '',
                                style: ts(
                                  15,
                                  900,
                                  choice == part.index &&
                                          recap &&
                                          active != part
                                      ? Colors.redAccent
                                      : active == part || choice == part.index
                                      ? C.sun
                                      : C.trace,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (nextP)
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: Text('P', style: ts(15, 900, C.trace)),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Ölçüm şeridi değil, bir atımın parçalarını ayırmak için çizilen şema.
/// Çizim ve dokunma alanı aynı altı sütunu kullanır. Süre ölçeği gösterilmez.
class _BeatPainter extends CustomPainter {
  const _BeatPainter(this.focus, this.nextP);
  final bool nextP;
  final BeatPart? focus;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width / (BeatPart.values.length + (nextP ? 1 : 0));
    final h = size.height;
    final baseline = h * .55;
    final path = Path()..moveTo(0, baseline);
    // P, PR, QRS, ST, T ve bir sonraki P'ye kadar TP.
    path
      ..lineTo(.12 * w, baseline)
      ..cubicTo(.35 * w, baseline, .32 * w, .47 * h, .56 * w, .47 * h)
      ..cubicTo(.8 * w, .47 * h, .77 * w, baseline, w, baseline)
      ..lineTo(2 * w, baseline)
      ..cubicTo(2.13 * w, baseline, 2.14 * w, .60 * h, 2.23 * w, .60 * h)
      ..lineTo(2.46 * w, .21 * h)
      ..lineTo(2.72 * w, .65 * h)
      ..cubicTo(2.82 * w, .65 * h, 2.81 * w, baseline, 3 * w, baseline)
      ..lineTo(4 * w, baseline)
      ..cubicTo(4.23 * w, baseline, 4.29 * w, .40 * h, 4.57 * w, .40 * h)
      ..cubicTo(4.79 * w, .40 * h, 4.78 * w, baseline, 5 * w, baseline)
      ..lineTo(6 * w, baseline);

    if (nextP) {
      path
        ..cubicTo(6.23 * w, baseline, 6.21 * w, .47 * h, 6.45 * w, .47 * h)
        ..cubicTo(6.69 * w, .47 * h, 6.66 * w, baseline, 6.89 * w, baseline)
        ..lineTo(7 * w, baseline);
    }
    final trace = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = C.trace
      ..strokeWidth = 2.8;
    canvas.drawPath(path, trace);
    if (focus case final part?) {
      final band = Rect.fromLTWH(part.index * w, 0, w, h);
      canvas.drawRect(band, Paint()..color = C.sun.withValues(alpha: .12));
      canvas.save();
      canvas.clipRect(band);
      canvas.drawPath(
        path,
        trace
          ..color = C.sun
          ..strokeWidth = 4,
      );
      canvas.restore();
      final bracket = Paint()
        ..color = C.sun
        ..strokeWidth = 2;
      for (final dx in [band.left + 1, band.right - 1]) {
        canvas.drawLine(
          Offset(dx, baseline - 6),
          Offset(dx, baseline + 6),
          bracket,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BeatPainter old) =>
      old.focus != focus || old.nextP != nextP;
}
