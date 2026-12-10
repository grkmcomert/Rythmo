import 'dart:math';
import 'package:flutter/material.dart';
import 'l10n.dart';
import 'theme.dart';

/// Kalbin içinde kanın yolunu adım adım, resimle ve altyazıyla anlatan kart.
/// Her adımın kendi çizimi vardır (Flow ile üretildi, yazısız): kanın yönünü oklar gösterir, altyazı ne olduğunu söyler.
/// Odacıkların tanıtıldığı sahnede (chambers) önden kesit resminin üstüne odacık adları yazılır.
const kHeartImage = 'assets/images/heart.jpg';
const double kHeartAspect = 1160 / 1320;

String _art(String name) => 'assets/images/lesson/heart_$name.webp';

/// Çizimlerin zemin rengi: resim kutuya sığmadığında kenarlar bu renkle dolar.
const _bg = Color(0xFF251937);

class _Spot {
  const _Spot(this.at, this.label, {this.radius = .09});
  final Offset at;
  final String label;
  final double radius;
}

class _Step {
  const _Step(this.caption, {this.image = kHeartImage, this.spots = const [], this.squeeze = false, this.seconds = 6});
  final String caption;
  final String image;
  final List<_Spot> spots;

  /// Sıkışma adımı: resim hafifçe atar gibi küçülüp büyür.
  final bool squeeze;
  final int seconds;
}

// ── Önden kesit resmi (heart.jpg) üzerindeki odacık noktaları, 0-1 arası ──
const _ra = Offset(.28, .50), _rv = Offset(.43, .76), _la = Offset(.67, .43), _lv = Offset(.71, .68);
const _tricuspid = Offset(.31, .64), _mitral = Offset(.69, .55);

List<_Step> _scene(String id) {
  final ra = t('Sağ atriyum', 'Right atrium');
  final rv = t('Sağ ventrikül', 'Right ventricle');
  final la = t('Sol atriyum', 'Left atrium');
  final lv = t('Sol ventrikül', 'Left ventricle');
  switch (id) {
    case 'right':
      return [
        _Step(
            t('Vücutta oksijenini bırakan kan, iki büyük toplardamarla sağ atriyuma döner: üstten baştan ve kollardan, alttan gövdeden ve bacaklardan.',
                'Blood that has given up its oxygen in the body comes back to the right atrium through two large veins: from above (head and arms) and from below (trunk and legs).'),
            image: _art('r1')),
        _Step(
            t('Sağ atriyum sıkışır. Kan triküspit kapaktan geçip sağ ventriküle iner.',
                'The right atrium squeezes. Blood passes the tricuspid valve down into the right ventricle.'),
            image: _art('r2'),
            squeeze: true),
        _Step(
            t('Sağ ventrikül sıkışır. Kan pulmoner kapaktan geçer ve akciğer atardamarıyla akciğerlere gider.',
                'The right ventricle squeezes. Blood goes through the pulmonary valve and up the pulmonary artery to the lungs.'),
            image: _art('r3'),
            squeeze: true),
        _Step(
            t('Akciğerlerde kan karbondioksidi bırakır, oksijen alır ve parlak kırmızıya döner.',
                'In the lungs the blood drops off carbon dioxide, picks up oxygen and turns bright red.'),
            image: _art('lungs'),
            seconds: 7),
      ];
    case 'left':
      return [
        _Step(
            t('Dört akciğer toplardamarı, akciğerlerde oksijen alan kanı sol atriyuma getirir.',
                'Four pulmonary veins bring the oxygen-rich blood from the lungs into the left atrium.'),
            image: _art('l1')),
        _Step(
            t('Sol atriyum sıkışır. Kan mitral kapaktan geçip sol ventriküle iner.',
                'The left atrium squeezes. Blood passes the mitral valve down into the left ventricle.'),
            image: _art('l2'),
            squeeze: true),
        _Step(
            t('Sol ventrikül güçlü sıkışır ve kanı aort kapağından aorta basar. En çok o çalıştığı için duvarı en kalındır.',
                'The left ventricle squeezes hard and pushes the blood through the aortic valve into the aorta. It works the hardest, so its wall is the thickest.'),
            image: _art('aorta'),
            squeeze: true,
            seconds: 7),
        _Step(
            t('Aorttan ayrılan dallar kanı beyne, kollara ve vücudun geri kalanına taşır.',
                'Branches of the aorta carry the blood to the brain, the arms and the rest of the body.'),
            image: _art('aorta')),
      ];
    case 'beat':
      return [
        _Step(
            t('1. adım: iki atriyum birlikte sıkışır ve ventrikülleri doldurur.',
                'Step 1: both atria squeeze together and top up the ventricles.'),
            image: _art('atria'),
            squeeze: true),
        _Step(
            t('2. adım: bir an sonra iki ventrikül sıkışır. Sağdaki kanı akciğerlere, soldaki vücuda gönderir.',
                'Step 2: a split second later both ventricles squeeze. The right one sends blood to the lungs, the left one to the body.'),
            image: _art('ventricles'),
            squeeze: true,
            seconds: 7),
        _Step(t('Kalp gevşer ve bir sonraki atım için yeniden dolar.', 'The heart relaxes and fills up again for the next beat.'), seconds: 5),
      ];
    default: // 'chambers'
      return [
        _Step(t('Bu kalp önden ortadan açılmış. Karşındaki birine bakar gibi düşün: kalbin sağ tarafı senin solunda kalır.',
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

/// Kanın yolunu adım adım oynatan kart. Adımlar kendiliğinden ilerler; kullanıcı durdurabilir, geri/ileri gidebilir.
class HeartFlow extends StatefulWidget {
  const HeartFlow({super.key, required this.scene});
  final String scene;

  @override
  State<HeartFlow> createState() => _HeartStepsState();
}

class _HeartStepsState extends State<HeartFlow> with TickerProviderStateMixin {
  late final List<_Step> _steps = _scene(widget.scene);

  /// Etiket nabzı ve sıkışma.
  late final AnimationController _loop = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();

  /// Bir adımın süresi; bitince sıradaki adıma geçilir.
  late final AnimationController _step = AnimationController(vsync: this)..addStatusListener(_onStep);
  int _index = 0;
  bool _playing = true;
  bool _slow = false;

  /// Bu sahnede yalnızca önden kesit resmi (heart.jpg) varsa onun oranı, yoksa kare.
  late final double _aspect = _steps.every((s) => s.image == kHeartImage) ? kHeartAspect : 1.0;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Sıradaki resimler geçişte yüklenirken boş kare görünmesin.
    for (final s in _steps) {
      precacheImage(AssetImage(s.image), context);
    }
  }

  void _start() {
    final s = _steps[_index];
    _step.duration = Duration(milliseconds: (s.seconds * 1000 * (_slow ? 1.6 : 1)).round());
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
    final still = MediaQuery.disableAnimationsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: AspectRatio(
            aspectRatio: _aspect,
            child: Stack(fit: StackFit.expand, children: [
              const ColoredBox(color: _bg),
              AnimatedSwitcher(
                duration: Duration(milliseconds: still ? 0 : 450),
                child: AnimatedBuilder(
                  key: ValueKey(step.image),
                  animation: _loop,
                  builder: (context, child) {
                    // Sıkışma adımında resim atar gibi hafifçe küçülüp büyür.
                    final beat = step.squeeze && !still ? max(0.0, sin(2 * pi * _loop.value)) * .025 : 0.0;
                    return Transform.scale(scale: 1 - beat, child: child);
                  },
                  child: Image.asset(step.image, fit: BoxFit.contain, excludeFromSemantics: true,
                      errorBuilder: (context, error, stack) => const SizedBox.shrink()),
                ),
              ),
              if (step.spots.isNotEmpty)
                AnimatedBuilder(
                  animation: Listenable.merge([_loop, _step]),
                  builder: (context, _) => CustomPaint(painter: _SpotPainter(step, _loop.value, _step.value, Directionality.of(context))),
                ),
              // Adımın ne kadarı geçti: altta ince bir çizgi.
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: AnimatedBuilder(
                  animation: _step,
                  builder: (context, _) => LinearProgressIndicator(
                    value: _step.value,
                    minHeight: 3,
                    backgroundColor: Colors.transparent,
                    valueColor: const AlwaysStoppedAnimation(C.sun),
                  ),
                ),
              ),
            ]),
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

/// Önden kesit resminde odacık ve kapakları halkayla işaretleyip adını yazar.
class _SpotPainter extends CustomPainter {
  _SpotPainter(this.step, this.loop, this.progress, this.direction);
  final _Step step;
  final double loop, progress;
  final TextDirection direction;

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
  bool shouldRepaint(covariant _SpotPainter old) => true;
}
