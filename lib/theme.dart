import 'dart:math';
import 'package:flutter/material.dart';
import 'audio.dart';
import 'l10n.dart';
import 'swipe_back.dart';

/// Rhythmo renk paleti: sıcak krem zemin, kalp pembesi vurgu, monitör koyusu.
class C {
  C._();
  static const bg = Color(0xFFFFF8F4);
  static const ink = Color(0xFF2D2640);
  static const inkSoft = Color(0xFF8A82A0);
  static const englishName = Color(0xFF605673);
  static const line = Color(0xFFEBDFE3);
  static const heart = Color(0xFFFF4D6D);
  static const heartDark = Color(0xFFD72F55);
  static const heartLight = Color(0xFFFF8FA6);
  static const heartBg = Color(0xFFFFE4EA);
  static const mint = Color(0xFF2ED8A3);
  static const mintDark = Color(0xFF12A97C);
  static const mintBg = Color(0xFFDDFBF0);
  static const sun = Color(0xFFFFC53D);
  static const sunDark = Color(0xFFE5A100);
  static const sky = Color(0xFF3FBFF0);
  static const skyDark = Color(0xFF1B93C4);
  static const skyBg = Color(0xFFDFF4FD);
  static const grape = Color(0xFF7B5CFA);
  static const grapeDark = Color(0xFF5A3DD6);
  static const orange = Color(0xFFFF8A3D);
  static const orangeDark = Color(0xFFD96A1E);
  static const teal = Color(0xFF22B8B0);
  static const tealDark = Color(0xFF138A84);
  static const lock = Color(0xFFDDD7E8);
  static const lockDark = Color(0xFFBDB5CE);
  static const monitor = Color(0xFF0A1322);
  static const monitor2 = Color(0xFF12203A);
  static const monitorFrame = Color(0xFF234056);
  static const gridMinor = Color(0x2539FFA0);
  static const gridMajor = Color(0x4939FFA0);
  static const trace = Color(0xFF39FFA0);
}

/// Nunito'da olmayan yazı sistemleri (Arapça, Hint dilleri, Tayca, CJK...) için yedek aileler.
/// Cihazda bu adlar yoksa sistem yazı tipine düşülür; mağaza görüntüsü testleri bu aileleri yükler.
List<String> get kFontFallback {
  // Çince/Japonca/Korece aynı karakterleri farklı çizer: etkin dilin yazı tipi önce gelir.
  const cjk = {'ja': 'NotoSansJP', 'ko': 'NotoSansKR', 'zh-Hans': 'NotoSansSC', 'zh-Hant': 'NotoSansTC'};
  final first = cjk[Lang.i.code];
  return [
    'NotoSans', 'NotoSansArabic', 'NotoSansHebrew', 'NotoSansDevanagari', 'NotoSansBengali',
    'NotoSansThai',
    if (first != null) first,
    for (final f in cjk.values)
      if (f != first) f,
  ];
}

TextStyle ts(double size, int weight, [Color color = C.ink, double height = 1.25, double spacing = 0]) {
  final w = FontWeight.values[(((weight ~/ 100) - 1).clamp(0, 8) as num).toInt()];
  return TextStyle(
    fontFamily: 'Nunito',
    fontFamilyFallback: kFontFallback,
    fontSize: size,
    fontWeight: w,
    fontVariations: [FontVariation('wght', weight.toDouble())],
    color: color,
    height: height,
    letterSpacing: spacing,
  );
}

class Txt {
  Txt._();
  static TextStyle get h1 => ts(30, 900, C.ink, 1.12);
  static TextStyle get h2 => ts(23, 900, C.ink, 1.18);
  static TextStyle get h3 => ts(18, 800, C.ink, 1.2);
  static TextStyle get body => ts(16, 700, C.ink, 1.4);
  static TextStyle get bodySoft => ts(15, 700, C.inkSoft, 1.4);
  static TextStyle get small => ts(13, 800, C.inkSoft, 1.2);
  static TextStyle get btn => ts(16.5, 900, Colors.white, 1.1, 0.8);
}

class Space {
  Space._();
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
}

class Corners {
  Corners._();
  static const control = 12.0;
  static const card = 16.0;
  static const pill = 24.0;
}

const studyTransition = Duration(milliseconds: 200);

ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      fontFamily: 'Nunito',
      scaffoldBackgroundColor: C.bg,
      colorScheme: ColorScheme.fromSeed(seedColor: C.heart, brightness: Brightness.light).copyWith(surface: C.bg),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      pageTransitionsTheme: buildPageTransitions(),
    );

/// Duolingo tarzı "basılınca çöken" 3D buton.
class PuffButton extends StatefulWidget {
  const PuffButton({
    super.key,
    required this.child,
    this.onTap,
    this.color = C.heart,
    this.shadow = C.heartDark,
    this.radius = 18,
    this.height = 54,
    this.expand = true,
    this.padding = const EdgeInsets.symmetric(horizontal: 22),
    this.sound = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color color, shadow;
  final double radius, height;
  final bool expand, sound;
  final EdgeInsets padding;

  @override
  State<PuffButton> createState() => _PuffButtonState();
}

class _PuffButtonState extends State<PuffButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final on = widget.onTap != null;
    final color = on ? widget.color : C.lock;
    final shadow = on ? widget.shadow : C.lockDark;
    final pressed = _down && on;
    final label = DefaultTextStyle(
      style: on ? Txt.btn : Txt.btn.copyWith(color: C.inkSoft),
      child: widget.child,
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: on ? (_) => setState(() => _down = true) : null,
      onTapCancel: on ? () => setState(() => _down = false) : null,
      onTapUp: on ? (_) => setState(() => _down = false) : null,
      onTap: on
          ? () {
              if (widget.sound) Audio.tap();
              widget.onTap!();
            }
          : null,
      child: SizedBox(
        width: widget.expand ? double.infinity : null,
        height: widget.height + 4,
        child: Padding(
          padding: EdgeInsets.only(top: pressed ? 4 : 0, bottom: pressed ? 0 : 4),
          child: Container(
            height: widget.height,
            padding: widget.padding,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(widget.radius),
              boxShadow: [BoxShadow(color: shadow, offset: Offset(0, pressed ? 0 : 4))],
            ),
            // Uzun çevirilerde (Rusça, Almanca) etiket iki satıra kırılıp düğmeye sıkışmasın: tek satırda kalır, gerekirse küçülür.
            child: widget.expand ? Center(child: FittedBox(fit: BoxFit.scaleDown, child: label)) : Center(widthFactor: 1, child: label),
          ),
        ),
      ),
    );
  }
}

/// Kalın alt kenarlı beyaz kart.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = Colors.white,
    this.border = C.line,
    this.radius = 20,
    this.raised = true,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color color, border;
  final double radius;
  final bool raised;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: raised ? Border.all(color: border, width: 2) : null,
        boxShadow: raised ? [BoxShadow(color: border, offset: const Offset(0, 4))] : null,
      ),
      child: child,
    );
  }
}

/// Üst çubuktaki küçük istatistik hapı (seri, XP...).
class StatPill extends StatelessWidget {
  const StatPill({super.key, required this.icon, required this.color, required this.text});
  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: color, size: 26),
      const SizedBox(width: 4),
      Text(text, style: ts(16, 900, color)),
    ]);
  }
}

/// Balonun kuyruğu okuma yönüne göre maskotun bulunduğu tarafta kalır.
class Bubble extends StatelessWidget {
  const Bubble({super.key, required this.child, this.color = Colors.white});
  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Stack(clipBehavior: Clip.none, children: [
      Container(
        margin: const EdgeInsetsDirectional.only(start: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: C.line, width: 2),
        ),
        child: child,
      ),
      PositionedDirectional(
        start: 1,
        top: 20,
        child: Transform.rotate(
          angle: rtl ? -pi / 4 : pi / 4,
          child: Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: color,
              border: rtl ? const Border(
                right: BorderSide(color: C.line, width: 2),
                bottom: BorderSide(color: C.line, width: 2),
              ) : const Border(
                left: BorderSide(color: C.line, width: 2),
                bottom: BorderSide(color: C.line, width: 2),
              ),
            ),
          ),
        ),
      ),
    ]);
  }
}

/// Basit konfeti yağmuru.
class Confetti extends StatefulWidget {
  const Confetti({super.key});
  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat();
  final _r = Random(7);
  late final List<List<double>> _p = List.generate(70, (_) => [_r.nextDouble(), _r.nextDouble(), 0.5 + _r.nextDouble(), _r.nextDouble() * 6, _r.nextInt(6).toDouble()]);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => CustomPaint(painter: _ConfettiPainter(_p, _c.value), size: Size.infinite),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.p, this.t);
  final List<List<double>> p;
  final double t;
  static const _cols = [C.heart, C.sun, C.mint, C.sky, C.grape, C.orange];

  @override
  void paint(Canvas canvas, Size size) {
    for (final q in p) {
      final y = ((q[1] + t * q[2]) % 1.0) * (size.height + 40) - 20;
      final x = q[0] * size.width + sin((t * 6.28 * 2) + q[3]) * 14;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * 6.28 * q[2] * 3 + q[3]);
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(-5, -3, 10, 6), const Radius.circular(2)),
        Paint()..color = _cols[q[4].toInt() % _cols.length],
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.t != t;
}

/// Flow'da üretilmiş, şeffaf zeminli çıkartma (`assets/stickers/<ad>.png`).
/// [float]: yavaşça süzülür. [dim]: kilitli/kazanılmamış (gri ve soluk).
class Sticker extends StatefulWidget {
  const Sticker(this.name, {super.key, this.size = 96, this.float = false, this.dim = false, this.delay = 0});
  final String name;
  final double size;
  final bool float, dim;
  final int delay;
  @override
  State<Sticker> createState() => _StickerState();
}

class _StickerState extends State<Sticker> with SingleTickerProviderStateMixin {
  AnimationController? _c;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.float && !still && _c == null) {
      _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
      Future.delayed(Duration(milliseconds: widget.delay), () {
        if (mounted) _c?.repeat(reverse: true);
      });
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget img = Image.asset(
      'assets/stickers/${widget.name}.png',
      width: widget.size,
      height: widget.size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
      errorBuilder: (_, __, ___) => SizedBox.square(dimension: widget.size),
    );
    if (widget.dim) {
      img = Opacity(
        opacity: 0.4,
        child: ColorFiltered(
          colorFilter: const ColorFilter.matrix(<double>[
            0.33, 0.33, 0.33, 0, 0, //
            0.33, 0.33, 0.33, 0, 0,
            0.33, 0.33, 0.33, 0, 0,
            0, 0, 0, 1, 0,
          ]),
          child: img,
        ),
      );
    }
    final c = _c;
    if (c == null) return img;
    return AnimatedBuilder(
      animation: c,
      builder: (_, child) {
        final v = Curves.easeInOut.transform(c.value);
        return Transform.translate(offset: Offset(0, -widget.size * 0.04 * v), child: Transform.rotate(angle: (v - 0.5) * 0.05, child: child));
      },
      child: img,
    );
  }
}
