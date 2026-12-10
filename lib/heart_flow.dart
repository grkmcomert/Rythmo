import 'dart:math';
import 'package:flutter/material.dart';
import 'l10n.dart';
import 'theme.dart';

/// Kalbin içinde kanın yolunu adım adım, altyazıyla ve yavaş gösteren animasyon.
/// Arka plan: assets/images/heart.jpg (önden kesit, kalbin sağı ekranın solunda).
/// Koordinatlar görselin genişliğine ve yüksekliğine göre 0-1 arasıdır.
const kHeartImage = 'assets/images/heart.jpg';
const double kHeartAspect = 1160 / 1320;

/// Oksijeni azalmış kan: koyu kırmızı. Oksijenli kan: parlak kırmızı.
const _poor = Color(0xFF6E0B26);
const _rich = Color(0xFFFF3347);

class _Flow {
  const _Flow(this.points, this.color, {this.count = 5, this.fadeOut = false});
  final List<Offset> points;
  final Color color;
  final int count;

  /// Yolun sonunda damlalar söner (kalbin arkasına geçen damar).
  final bool fadeOut;
}

class _Spot {
  const _Spot(this.at, this.label, {this.radius = .09});
  final Offset at;
  final String label;
  final double radius;
}

class _Step {
  const _Step(this.caption, {this.spots = const [], this.flows = const [], this.squeeze = 0, this.spark = false, this.seconds = 5});
  final String caption;
  final List<_Spot> spots;
  final List<_Flow> flows;

  /// 1: kulakçıklar, 2: karıncıklar sıkışır (görsel hafifçe küçülür).
  final int squeeze;

  /// Sinüs düğümünde altın kıvılcım.
  final bool spark;
  final int seconds;
}

// ── Görsel üzerindeki noktalar ──
const _ra = Offset(.28, .50), _rv = Offset(.43, .76), _la = Offset(.67, .43), _lv = Offset(.71, .68);
const _saNode = Offset(.285, .39);
const _tricuspid = Offset(.31, .64), _mitral = Offset(.69, .55);

const _svc = [Offset(.29, .17), Offset(.29, .30), Offset(.285, .40), _ra];
const _ivc = [Offset(.30, .90), Offset(.22, .77), Offset(.21, .64), Offset(.25, .55), _ra];
const _sinus = [Offset(.36, .63), Offset(.33, .58), Offset(.29, .53)];
const _raToRv = [_ra, Offset(.30, .60), Offset(.35, .69), _rv];
const _rvToLungs = [_rv, Offset(.45, .63), Offset(.465, .50), Offset(.50, .40), Offset(.57, .30), Offset(.68, .25), Offset(.79, .24)];
const _veinsRight1 = [Offset(.82, .35), Offset(.75, .39), _la];
const _veinsRight2 = [Offset(.85, .43), Offset(.77, .44), _la];
const _veinsLeft1 = [Offset(.12, .38), Offset(.19, .40)];
const _veinsLeft2 = [Offset(.11, .455), Offset(.19, .45)];
const _laToLv = [_la, Offset(.68, .52), Offset(.70, .60), _lv];
// Aort, akciğer atardamarının arkasından çıkar: damlalar aort kapağında söner, çıkan aortta yeniden belirir.
const _lvToValve = [_lv, Offset(.64, .62), Offset(.58, .545)];
const _ascending = [Offset(.405, .33), Offset(.39, .24), Offset(.44, .12)];
const _arch1 = [Offset(.44, .12), Offset(.415, .04)];
const _arch2 = [Offset(.44, .12), Offset(.52, .09), Offset(.535, .03)];
const _arch3 = [Offset(.44, .12), Offset(.55, .10), Offset(.61, .06)];
const _descending = [Offset(.44, .12), Offset(.58, .12), Offset(.67, .20)];

List<_Step> _scene(String id) {
  final ra = t('Sağ atriyum', 'Right atrium');
  final rv = t('Sağ ventrikül', 'Right ventricle');
  final la = t('Sol atriyum', 'Left atrium');
  final lv = t('Sol ventrikül', 'Left ventricle');
  switch (id) {
    case 'right':
      return [
        _Step(t('1. Baştan ve kollardan gelen kan, üst ana toplardamarla (vena cava superior) sağ atriyuma girer.',
                '1. Blood from the head and arms enters the right atrium through the superior vena cava.'),
            spots: [_Spot(_ra, ra)], flows: const [_Flow(_svc, _poor)]),
        _Step(t('2. Gövdeden ve bacaklardan gelen kan, alt ana toplardamarla (vena cava inferior) girer.',
                '2. Blood from the lower body enters through the inferior vena cava.'),
            spots: [_Spot(_ra, ra)], flows: const [_Flow(_ivc, _poor)]),
        _Step(t('3. Kalp kasının kendi kullandığı kan da koroner sinüsten buraya döner.',
                '3. Blood used by the heart muscle itself drains in through the coronary sinus.'),
            spots: [_Spot(_ra, ra)], flows: const [_Flow(_sinus, _poor, count: 3)]),
        _Step(t('Sağ atriyum sıkışır. Kan triküspit kapaktan geçip sağ ventriküle iner.',
                'The right atrium squeezes. Blood passes the tricuspid valve down into the right ventricle.'),
            spots: [_Spot(_tricuspid, t('Triküspit kapak', 'Tricuspid valve'), radius: .06), _Spot(_rv, rv)], flows: const [_Flow(_raToRv, _poor)], squeeze: 1),
        _Step(t('Sağ ventrikül sıkışır. Kan pulmoner kapaktan geçer, akciğer atardamarıyla akciğerlere gider.',
                'The right ventricle squeezes. Blood goes through the pulmonary valve and up the pulmonary artery to the lungs.'),
            spots: [_Spot(_rv, rv)], flows: const [_Flow(_rvToLungs, _poor, count: 7)], squeeze: 2),
        _Step(t('Akciğerlerde kan karbondioksiti bırakır, oksijen alır ve parlak kırmızıya döner.',
                'In the lungs the blood drops off carbon dioxide, picks up oxygen and turns bright red.'),
            flows: const [_Flow(_svc, _poor, count: 3), _Flow(_ivc, _poor, count: 3), _Flow(_raToRv, _poor, count: 3), _Flow(_rvToLungs, _poor, count: 5)]),
      ];
    case 'left':
      return [
        _Step(t('Dört akciğer toplardamarı (her akciğerden ikişer) oksijenli kanı sol atriyuma getirir. Soldaki ikisi kalbin arkasından dolaşır.',
                'Four pulmonary veins, two from each lung, bring oxygen-rich blood into the left atrium. The two on the left side join from behind the heart.'),
            spots: [_Spot(_la, la)],
            flows: const [_Flow(_veinsRight1, _rich, count: 3), _Flow(_veinsRight2, _rich, count: 3), _Flow(_veinsLeft1, _rich, count: 2, fadeOut: true), _Flow(_veinsLeft2, _rich, count: 2, fadeOut: true)],
            seconds: 6),
        _Step(t('Sol atriyum sıkışır. Kan mitral kapaktan geçip sol ventriküle iner.',
                'The left atrium squeezes. Blood passes the mitral valve down into the left ventricle.'),
            spots: [_Spot(_mitral, t('Mitral kapak', 'Mitral valve'), radius: .06), _Spot(_lv, lv)], flows: const [_Flow(_laToLv, _rich)], squeeze: 1),
        _Step(t('Sol ventrikül güçlü sıkışır. Kan aort kapağından geçip aorta çıkar. Bu yüzden duvarı en kalın olandır.',
                'The left ventricle squeezes hard. Blood goes through the aortic valve into the aorta. That is why its wall is the thickest.'),
            spots: [_Spot(_lv, lv)], flows: const [_Flow(_lvToValve, _rich, count: 4, fadeOut: true), _Flow(_ascending, _rich, count: 4)], squeeze: 2, seconds: 6),
        _Step(t('Aorttan ayrılan dallarla kan beyne, kollara ve vücudun geri kalanına dağılır.',
                'Branches of the aorta carry the blood to the brain, the arms and the rest of the body.'),
            flows: const [_Flow(_arch1, _rich, count: 2), _Flow(_arch2, _rich, count: 2), _Flow(_arch3, _rich, count: 2), _Flow(_descending, _rich, count: 3, fadeOut: true), _Flow(_ascending, _rich, count: 3)]),
      ];
    case 'beat':
      return [
        _Step(t('Her atım, sağ atriyumun tepesindeki sinüs düğümünde doğan küçük bir elektrik kıvılcımıyla başlar.',
                'Every beat starts with a tiny electrical spark from the SA node, at the top of the right atrium.'),
            spots: [_Spot(_saNode, t('Sinüs düğümü', 'SA node'), radius: .05)], spark: true),
        _Step(t('1. adım: iki atriyum birlikte sıkışır ve ventrikülleri doldurur.',
                'Step 1: both atria squeeze together and top up the ventricles.'),
            spots: [_Spot(_ra, ra, radius: .08), _Spot(_la, la, radius: .08)], flows: const [_Flow(_raToRv, _poor, count: 4), _Flow(_laToLv, _rich, count: 4)], squeeze: 1),
        _Step(t('2. adım: bir an sonra iki ventrikül sıkışır. Sağdaki kanı akciğerlere, soldaki vücuda gönderir.',
                'Step 2: a split second later both ventricles squeeze. The right one sends blood to the lungs, the left one to the body.'),
            spots: [_Spot(_rv, rv), _Spot(_lv, lv)], flows: const [_Flow(_rvToLungs, _poor, count: 6), _Flow(_lvToValve, _rich, count: 4, fadeOut: true), _Flow(_ascending, _rich, count: 4)], squeeze: 2, seconds: 6),
        _Step(t('Kalp gevşer ve bir sonraki atım için yeniden dolar.',
                'The heart relaxes and fills up again for the next beat.'),
            flows: const [_Flow(_svc, _poor, count: 3), _Flow(_ivc, _poor, count: 3), _Flow(_veinsRight1, _rich, count: 3), _Flow(_veinsRight2, _rich, count: 3)], seconds: 4),
      ];
    default: // 'chambers'
      return [
        _Step(t('Bu, önden ikiye ayrılmış bir kalp. Karşındaki bir insana bakar gibi: kalbin sağ tarafı senin solunda.',
            'This heart is cut open from the front. Like a person facing you, its right side is on your left.')),
        _Step(t('Sağ atriyum: vücuttan dönen, oksijeni azalmış kanı karşılar.', 'Right atrium: receives oxygen-poor blood coming back from the body.'), spots: [_Spot(_ra, ra)]),
        _Step(t('Sağ ventrikül: bu kanı akciğerlere pompalar.', 'Right ventricle: pumps that blood to the lungs.'), spots: [_Spot(_rv, rv)]),
        _Step(t('Sol atriyum: akciğerlerden gelen oksijenli kanı karşılar.', 'Left atrium: receives oxygen-rich blood from the lungs.'), spots: [_Spot(_la, la)]),
        _Step(t('Sol ventrikül: kanı bütün vücuda pompalar. Duvarı en kalın odacıktır.', 'Left ventricle: pumps blood to the whole body. It has the thickest wall.'), spots: [_Spot(_lv, lv)]),
        _Step(t('Atriyumla ventrikül arasındaki kapaklar tek yönlü kapı gibidir: kan geri kaçamaz.',
                'The valves between atria and ventricles work like one-way doors, so blood cannot flow backwards.'),
            spots: [_Spot(_tricuspid, t('Triküspit kapak', 'Tricuspid valve'), radius: .06), _Spot(_mitral, t('Mitral kapak', 'Mitral valve'), radius: .06)]),
      ];
  }
}

/// Kanın yolunu sahne sahne oynatan kart. Adımlar kendiliğinden ilerler; kullanıcı durdurabilir, geri/ileri gidebilir.
class HeartFlow extends StatefulWidget {
  const HeartFlow({super.key, required this.scene});
  final String scene;

  @override
  State<HeartFlow> createState() => _HeartFlowState();
}

class _HeartFlowState extends State<HeartFlow> with TickerProviderStateMixin {
  late final List<_Step> _steps = _scene(widget.scene);

  /// Damlaların sürekli akışı.
  late final AnimationController _loop = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..repeat();

  /// Bir adımın süresi; bitince sıradaki adıma geçilir.
  late final AnimationController _step = AnimationController(vsync: this)..addStatusListener(_onStep);
  int _index = 0;
  bool _playing = true;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    final s = _steps[_index];
    _step.duration = Duration(milliseconds: (s.seconds * 1000 * (_slow ? 1.6 : 1)).round());
    _loop.duration = Duration(milliseconds: _slow ? 4200 : 2600);
    if (_loop.isAnimating) _loop.repeat();
    if (_playing) {
      _step.forward(from: 0);
    } else {
      _step.value = 0;
    }
  }

  void _onStep(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) _go(_index + 1);
  }

  void _go(int i) {
    setState(() => _index = (i + _steps.length) % _steps.length);
    _start();
  }

  void _toggle() {
    setState(() => _playing = !_playing);
    if (_playing) {
      _loop.repeat();
      _step.forward();
    } else {
      _loop.stop();
      _step.stop();
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    _step.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps[_index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: AspectRatio(
            aspectRatio: kHeartAspect,
            child: AnimatedBuilder(
              animation: Listenable.merge([_loop, _step]),
              builder: (context, _) {
                final p = _step.value;
                // Sıkışma: adımın ortasında görsel hafifçe küçülür, sonra gevşer.
                final squeeze = step.squeeze == 0 ? 0.0 : sin(pi * ((p * 3) % 1)) * (step.squeeze == 2 ? .035 : .018);
                return Stack(fit: StackFit.expand, children: [
                  const ColoredBox(color: Color(0xFF241A33)),
                  Transform.scale(
                    scale: 1 - squeeze,
                    alignment: step.squeeze == 1 ? Alignment.topCenter : Alignment.bottomCenter,
                    child: Image.asset(kHeartImage, fit: BoxFit.cover, excludeFromSemantics: true,
                        errorBuilder: (context, error, stack) => const SizedBox.shrink()),
                  ),
                  CustomPaint(painter: _FlowPainter(step, _loop.value, p, Directionality.of(context))),
                ]);
              },
            ),
          ),
        ),
        const SizedBox(height: Space.md),
        // Altyazı: o an ne olduğunu anlatır.
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          child: Container(
            key: ValueKey('${widget.scene}$_index'),
            padding: const EdgeInsets.all(Space.md),
            decoration: BoxDecoration(color: C.heartBg, borderRadius: BorderRadius.circular(Corners.card)),
            child: Semantics(
              liveRegion: true,
              child: Text(step.caption, style: ts(15.5, 800, C.ink, 1.35)),
            ),
          ),
        ),
        const SizedBox(height: Space.sm),
        Row(children: [
          IconButton(
            tooltip: t('Önceki adım', 'Previous step'),
            onPressed: () => _go(_index - 1),
            icon: const Icon(Icons.skip_previous_rounded, color: C.ink),
          ),
          IconButton(
            tooltip: _playing ? t('Durdur', 'Pause') : t('Oynat', 'Play'),
            onPressed: _toggle,
            icon: Icon(_playing ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded, color: C.heart, size: 34),
          ),
          IconButton(
            tooltip: t('Sonraki adım', 'Next step'),
            onPressed: () => _go(_index + 1),
            icon: const Icon(Icons.skip_next_rounded, color: C.ink),
          ),
          const Spacer(),
          TextButton.icon(
            onPressed: () {
              setState(() => _slow = !_slow);
              _start();
            },
            icon: Icon(Icons.slow_motion_video_rounded, color: _slow ? C.heart : C.englishName),
            label: Text(t('Yavaş', 'Slow'), style: ts(14, 800, _slow ? C.heart : C.englishName)),
          ),
          const SizedBox(width: Space.sm),
          Text('${_index + 1}/${_steps.length}', style: ts(14, 800, C.englishName)),
        ]),
      ],
    );
  }
}

class _FlowPainter extends CustomPainter {
  _FlowPainter(this.step, this.loop, this.progress, this.direction);
  final _Step step;
  final double loop, progress;
  final TextDirection direction;

  Offset _along(List<Offset> pts, double f, Size size) {
    final lens = <double>[];
    var total = 0.0;
    for (var i = 1; i < pts.length; i++) {
      final l = (pts[i] - pts[i - 1]).distance;
      lens.add(l);
      total += l;
    }
    var d = f * total;
    for (var i = 0; i < lens.length; i++) {
      if (d <= lens[i] || i == lens.length - 1) {
        final k = lens[i] == 0 ? 0.0 : (d / lens[i]).clamp(0.0, 1.0).toDouble();
        final o = Offset.lerp(pts[i], pts[i + 1], k)!;
        return Offset(o.dx * size.width, o.dy * size.height);
      }
      d -= lens[i];
    }
    return Offset(pts.last.dx * size.width, pts.last.dy * size.height);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    // Adımın ilk anında yavaşça belir.
    final fadeIn = (progress * 6).clamp(0.0, 1.0).toDouble();

    for (final s in step.spots) {
      final c = Offset(s.at.dx * w, s.at.dy * size.height);
      final pulse = .5 + .5 * sin(loop * 2 * pi);
      final r = s.radius * w * (1 + .08 * pulse);
      canvas.drawCircle(c, r, Paint()..color = C.sun.withValues(alpha: .16 * fadeIn));
      canvas.drawCircle(
          c,
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = C.sun.withValues(alpha: (.6 + .4 * pulse) * fadeIn));
      _label(canvas, s.label, c + Offset(0, -r - 14), w, fadeIn);
    }

    if (step.spark) {
      final c = Offset(_saNode.dx * w, _saNode.dy * size.height);
      final wave = (loop * 1.3) % 1;
      canvas.drawCircle(c, 6 + 70 * wave, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4 * (1 - wave)
        ..color = C.sun.withValues(alpha: (1 - wave) * fadeIn));
      canvas.drawCircle(c, 7, Paint()..color = Colors.white.withValues(alpha: fadeIn));
      canvas.drawCircle(c, 12, Paint()..color = C.sun.withValues(alpha: .55 * fadeIn));
    }

    for (final f in step.flows) {
      for (var i = 0; i < f.count; i++) {
        final pos = (loop + i / f.count) % 1;
        var a = fadeIn * (pos < .1 ? pos / .1 : 1.0);
        if (f.fadeOut) a *= (1 - pos).clamp(0.0, 1.0).toDouble();
        if (pos > .9 && !f.fadeOut) a *= (1 - pos) / .1;
        final at = _along(f.points, pos, size);
        final r = w * .018;
        canvas.drawCircle(at, r * 1.9, Paint()..color = Colors.white.withValues(alpha: .35 * a));
        canvas.drawCircle(at, r, Paint()..color = f.color.withValues(alpha: a));
        canvas.drawCircle(at, r, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = Colors.white.withValues(alpha: .9 * a));
      }
    }
  }

  void _label(Canvas canvas, String text, Offset at, double maxWidth, double alpha) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: ts(12.5, 900, C.ink, 1)),
      textDirection: direction,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth * .6);
    final box = Rect.fromCenter(center: at, width: tp.width + 14, height: tp.height + 8);
    final dx = box.left < 4 ? 4 - box.left : (box.right > maxWidth - 4 ? maxWidth - 4 - box.right : 0.0);
    final r = box.shift(Offset(dx, box.top < 4 ? 4 - box.top : 0.0));
    canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(10)), Paint()..color = Colors.white.withValues(alpha: .92 * alpha));
    tp.paint(canvas, Offset(r.left + 7, r.top + 4));
  }

  @override
  bool shouldRepaint(covariant _FlowPainter old) => true;
}
