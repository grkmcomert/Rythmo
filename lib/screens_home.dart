import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'ads.dart';
import 'app_update.dart';
import 'audio.dart';
import 'cloud.dart';
import 'config.dart';
import 'course.dart';
import 'extras.dart';
import 'l10n.dart';
import 'lesson_translations.dart';
import 'lang_picker.dart';
import 'mascot.dart';
import 'names.dart';
import 'rhythms.dart';
import 'rhythm_name.dart';
import 'screens_atlas.dart';
import 'screens_board.dart';
import 'screens_game.dart';
import 'screens_lesson.dart';
import 'screens_pro.dart';
import 'screens_profile.dart';
import 'screens_update.dart';
import 'screens_usage.dart';
import 'state.dart';
import 'synth.dart';
import 'theme.dart';
import 'usage.dart';

Route<T> fadeRoute<T>(Widget page) => PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
    );

// ───────────────────────────── Açılış ─────────────────────────────

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..forward();
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer(const Duration(milliseconds: 2700), _go);
  }

  // Güncelleme kontrolü açılış ekranıyla birlikte başlar; yanıt gecikirse uygulama yine açılır.
  final Future<bool> _update = AppUpdate.i.needed();

  Future<void> _go() async {
    final update = await _update;
    if (!mounted) return;
    final nav = Navigator.of(context);
    if (update) {
      nav.pushReplacement(fadeRoute(UpdateScreen(update: AppUpdate.i, onContinue: () => _enter(nav))));
    } else {
      _enter(nav);
    }
  }

  static void _enter(NavigatorState nav) {
    Audio.startMusic();
    final ready = Progress.i.welcomed && Progress.i.name.isNotEmpty;
    nav.pushReplacement(fadeRoute(ready ? const HomeShell() : const WelcomeScreen()));
  }

  @override
  void dispose() {
    _t?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFF7A90), Color(0xFFE02F58)]),
        ),
        child: SafeArea(
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, __) {
              final pop = Curves.elasticOut.transform((_c.value * 1.6).clamp(0.0, 1.0).toDouble());
              final fade = Curves.easeOut.transform(((_c.value - .35) * 2).clamp(0.0, 1.0).toDouble());
              return LayoutBuilder(builder: (context, bounds) => Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: bounds.maxWidth,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Transform.scale(scale: pop, child: const Pulsi(size: 230, mood: PulsiMood.cheer)),
                      const SizedBox(height: 18),
                      Opacity(
                        opacity: fade,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: FittedBox(fit: BoxFit.scaleDown, child: Text(Cfg.appName, style: ts(54, 900, Colors.white, 1, 1))),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Opacity(opacity: fade, child: Text(t('Kalbin Dilini Öğren', 'Learn the language of the heart'), textAlign: TextAlign.center, style: ts(17, 800, const Color(0xE6FFFFFF)))),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: 240,
                        height: 56,
                        child: CustomPaint(painter: _LinePainter(Synth.make('nsr', seconds: 4, seed: 3), ((_c.value - .2) * 1.3).clamp(0.0, 1.0).toDouble())),
                      ),
                    ]),
                  ),
                ),
              ));
            },
          ),
        ),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.sig, this.progress);
  final EcgSignal sig;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final n = (sig.fs * 3.0).floor();
    final upto = (n * progress).floor();
    final p = Path();
    for (var i = 0; i < upto; i++) {
      final x = i / n * size.width;
      final y = size.height * .65 - sig.y[i] * size.height * .55;
      if (i == 0) {
        p.moveTo(x, y);
      } else {
        p.lineTo(x, y);
      }
    }
    canvas.drawPath(
        p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 3.2
          ..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _LinePainter old) => old.progress != progress;
}

/// İlk açılış: karşılama, dil ve ad.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  int _step = 0;
  final _c = TextEditingController();
  String? _err;
  bool _touched = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final e = nameError(_c.text);
    if (e != null) {
      setState(() {
        _touched = true;
        _err = e;
      });
      return;
    }
    await Progress.i.setName(_c.text);
    await Progress.i.setFlag('welcomed', true);
    Usage.i.log('welcome_done');
    Cloud.sync();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(fadeRoute(const HomeShell()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: LayoutBuilder(builder: (context, box) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight - 32),
              child: Column(children: [
                Align(alignment: AlignmentDirectional.centerEnd, child: LangButton(onChanged: () => setState(() {}))),
                const SizedBox(height: 10),
                Bubble(
                  child: Text(
                    _step == 0
                        ? t('Selam, ben Pulsi! EKG şeritlerini birlikte okuyacağız. Hazırsan başlayalım!', 'Hi! I’m Pulsi. I’m here to turn you into an ECG pro. Ready when you are!')
                        : kIsWeb ? t('Profilinde hangi adı kullanalım?', 'Which name should appear on your profile?')
                        : t('Önce seni tanıyayım. Adın ne? Sıralamada bu adla görüneceksin.', 'First, let me get to know you. What’s your name? It’s the name you’ll appear under on the leaderboard.'),
                    style: ts(18, 800, C.ink, 1.35),
                  ),
                ),
                const SizedBox(height: 14),
                Sticker(_step == 0 ? 'm_wave' : 'm_doctor', size: _step == 0 ? 250 : 190, float: true),
                const SizedBox(height: 10),
                FittedBox(fit: BoxFit.scaleDown, child: Text(Cfg.appName, style: ts(40, 900, C.heart, 1, .5))),
                const SizedBox(height: 4),
                Text(t('Kalbin Dilini Öğren', 'Learn the language of the heart'), style: Txt.bodySoft),
                const SizedBox(height: 22),
                if (_step == 1) ...[
                  NameField(
                    controller: _c,
                    autofocus: true,
                    error: _touched ? _err : null,
                    onChanged: (v) => setState(() {
                      _touched = v.isNotEmpty;
                      _err = nameError(v);
                    }),
                  ),
                  const SizedBox(height: 14),
                ],
                PuffButton(
                  onTap: _step == 0 ? () => setState(() => _step = 1) : (nameError(_c.text) == null ? _finish : null),
                  child: Text(_step == 0 ? t('HADİ BAŞLAYALIM', 'LET’S GO') : t('DEVAM', 'CONTINUE')),
                ),
              ]),
            ),
          );
        }),
      ),
    );
  }
}

// ───────────────────────────── Ana iskelet ─────────────────────────────

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, this.initialTab = 0});
  final int initialTab;
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int _tab = widget.initialTab;

  @override
  void initState() {
    super.initState();
    // Güncellemeyle gelen eski kullanıcıların adı yoksa sor.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      if (Progress.i.name.isEmpty) {
        await askName(context, dismissible: false);
        if (!mounted) return;
      }
      // Cihaz ülkesinden resüsitasyon kılavuzu bulunamadıysa ülkesini bir kez sor.
      await askProtocolCountry(context);
      if (!mounted) return;
      await askUsage(context);
      if (!mounted) return;
      // Seri koruma devreye girdiyse ya da lig değiştiyse haber ver.
      await showStartupNotices(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          Expanded(
            child: IndexedStack(index: _tab, children: [const PathPage(), const AtlasPage(), const PracticePage(), BoardPage(active: _tab == 3), const ProfilePage()]),
          ),
          const BannerSlot(),
        ]),
      ),
      bottomNavigationBar: _NavBar(index: _tab, onChanged: (i) => setState(() => _tab = i)),
    );
  }
}

/// Alt menüdeki Pro düğmesi görünsün mü? Mağaza görsellerinde Pro hiç görünmesin diye kapatılır.
bool showProNav = true;

class _NavBar extends StatelessWidget {
  const _NavBar({required this.index, required this.onChanged});
  final int index;
  final ValueChanged<int> onChanged;

  List<(IconData, String)> get _items => [
        (Icons.school_rounded, t('Öğren', 'Learn')),
        (Icons.menu_book_rounded, 'Atlas'),
        (Icons.fitness_center_rounded, t('Alıştırma', 'Practice')),
        (Icons.leaderboard_rounded, kIsWeb ? t('İlerlemem', 'Progress') : t('Sıralama', 'Ranks')),
        (Icons.person_rounded, t('Profil', 'Profile')),
      ];

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Container(
      decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: C.line, width: 2))),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
          child: Row(children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: _HoldFor(
                  // Gizli PIN (Pro aç/kapat): profil sekmesine 5 sn basılı tut.
                  // Release derlemede kapalı (kProPinEnabled).
                  enabled: !kIsWeb && i == 4 && kProPinEnabled,
                  onHeld: () => askProPin(context),
                  child: _NavItem(
                    icon: items[i].$1,
                    label: items[i].$2,
                    on: i == index,
                    onTap: () {
                      if (i != index) Audio.tap();
                      onChanged(i);
                    },
                  ),
                ),
              ),
            // En sağdaki Pro: sekme değil, paywall'ı açar. Web'de satın alma yok, gösterilmez.
            // Mağaza görsellerinde de gizlenir (tool/screenshots_test.dart).
            if (!kIsWeb && showProNav) const Expanded(child: _ProNavItem()),
          ]),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.icon, required this.label, required this.on, required this.onTap, this.idle = C.inkSoft});
  final IconData icon;
  final String label;
  final bool on;
  final VoidCallback onTap;
  final Color idle;
  static const color = C.heart, background = C.heartBg;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: on,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: on ? background : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: on ? color : Colors.transparent, width: 2),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 26, color: on ? color : idle),
            const SizedBox(height: 2),
            // Altı öğe dar telefonda da sığsın: uzun etiket küçülür, kesilmez.
            FittedBox(fit: BoxFit.scaleDown, child: Text(label, style: ts(11.5, 800, on ? color : idle), maxLines: 1)),
          ]),
        ),
      ),
    );
  }
}

/// Alt menünün en sağındaki yıldızlı Pro düğmesi. Sekme değildir: Pro olmayan kullanıcıya paywall'ı,
/// Pro kullanıcıya "Pro aktif" ekranını açar. Seçili sekmeyle karışmasın diye çerçevesiz, altın renkte.
class _ProNavItem extends StatelessWidget {
  const _ProNavItem();

  @override
  Widget build(BuildContext context) => _NavItem(
        icon: Icons.star_rounded,
        label: 'Pro',
        on: false,
        idle: const Color(0xFF9A6A00),
        onTap: () => openPaywall(context, 'pro_tab'),
      );
}

/// Parmak [duration] boyunca kalkmadan basılı tutulursa [onHeld] çağrılır.
class _HoldFor extends StatefulWidget {
  const _HoldFor({required this.child, required this.onHeld, this.enabled = true});
  final Widget child;
  final VoidCallback onHeld;
  final bool enabled;
  static const duration = Duration(seconds: 5);

  @override
  State<_HoldFor> createState() => _HoldForState();
}

class _HoldForState extends State<_HoldFor> {
  Timer? _t;

  void _cancel([_]) {
    _t?.cancel();
    _t = null;
  }

  @override
  void dispose() {
    _cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return Listener(
      onPointerDown: (_) {
        _cancel();
        _t = Timer(_HoldFor.duration, () {
          _t = null;
          HapticFeedback.mediumImpact();
          widget.onHeld();
        });
      },
      onPointerUp: _cancel,
      onPointerCancel: _cancel,
      child: widget.child,
    );
  }
}

/// Gizli PIN penceresi: doğru PIN Pro'yu açar, tekrar girilince kapatır.
Future<void> askProPin(BuildContext context) async {
  final pin = await showDialog<String>(context: context, builder: (_) => const _PinDialog());
  if (pin == null || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  if (pin != _proPin) {
    messenger.showSnackBar(SnackBar(content: Text(t('Hatalı PIN', 'Wrong PIN')), behavior: SnackBarBehavior.floating));
    return;
  }
  final on = await Progress.i.togglePinPro();
  messenger.showSnackBar(SnackBar(
    content: Text(on ? t('Pro açıldı', 'Pro unlocked') : t('Pro kapatıldı', 'Pro turned off')),
    behavior: SnackBarBehavior.floating,
  ));
}

/// Mağaza incelemecisi için derlemede verilen kod (--dart-define-from-file=inceleme_kodu.json, depoya girmez).
const _reviewCode = String.fromEnvironment('REVIEW_CODE');
const _proPin = _reviewCode == '' ? '3333' : _reviewCode;

/// PIN yalnızca geliştirme sürümünde (debug) ya da REVIEW_CODE verilerek derlenince çalışır.
/// Mağazaya giden release derlemede kapalıdır (Apple 2.3.1: gizli özellik yasak).
const kProPinEnabled = kDebugMode || _reviewCode != '';

/// Denetleyici pencereyle birlikte atılır: kapanış animasyonu sırasında hâlâ kullanılıyor.
class _PinDialog extends StatefulWidget {
  const _PinDialog();
  @override
  State<_PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends State<_PinDialog> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('PIN'),
      content: TextField(
        controller: _c,
        autofocus: true,
        obscureText: true,
        keyboardType: TextInputType.number,
        maxLength: _proPin.length,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onSubmitted: (v) => Navigator.of(context).pop(v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(t('Vazgeç', 'Cancel'))),
        TextButton(onPressed: () => Navigator.of(context).pop(_c.text), child: Text(t('Tamam', 'OK'))),
      ],
    );
  }
}

// ───────────────────────────── Öğrenme yolu ─────────────────────────────

class PathPage extends StatefulWidget {
  const PathPage({super.key});
  @override
  State<PathPage> createState() => _PathPageState();
}

class _PathPageState extends State<PathPage> {
  final _sc = ScrollController();
  final _currentNode = GlobalKey();
  static const _zig = [0.0, 46.0, 72.0, 46.0, 0.0, -46.0, -72.0, -46.0];
  // Biten dersin yıldızları (satırın ~122. pikseline iner) ile sıradaki dersin "BAŞLA" etiketi çakışmasın.
  static const _rowH = 148.0;
  static const _headH = 118.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cur = currentLesson();
      if (cur == null || !_sc.hasClients) return;
      var off = 0.0;
      for (final u in kUnits) {
        off += _headH;
        for (final l in u.lessons) {
          if (l == cur) {
            _sc.jumpTo(max(0.0, min(off - 230, _sc.position.maxScrollExtent)));
            if (l != kAllLessons.first) _revealCurrent(_sc.offset);
            return;
          }
          off += _rowH;
        }
      }
    });
  }

  // Başlıklar dile ve yazı boyutuna göre uzar. İlk tahminden sonra
  // gerçek düğüme hizala, kullanıcı kaydırmaya başladıysa bırak.
  void _revealCurrent(double offset) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_sc.hasClients || _sc.offset != offset || _sc.position.isScrollingNotifier.value) return;
      final node = _currentNode.currentContext?.findRenderObject();
      if (node != null) {
        _sc.position.ensureVisible(node, alignment: .4);
        return;
      }
      final next = min(offset + _sc.position.viewportDimension, _sc.position.maxScrollExtent);
      if (next <= offset) return;
      _sc.jumpTo(next);
      _revealCurrent(next);
    });
  }

  @override
  void dispose() {
    _sc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Progress.i,
      builder: (context, _) {
        final p = Progress.i;
        final cur = currentLesson();
        final items = <Widget>[];
        for (var ui = 0; ui < kUnits.length; ui++) {
          final u = kUnits[ui];
          final done = u.lessons.where((l) => p.isDone(l.id)).length;
          items.add(_UnitHeader(index: ui, unit: u, done: done));
          for (var li = 0; li < u.lessons.length; li++) {
            final l = u.lessons[li];
            final isDone = p.isDone(l.id);
            final isCur = l == cur;
            final proLocked = !isDone && isProLocked(l) && proHintsVisible;
            final dx = _zig[li % _zig.length];
            items.add(SizedBox(
              key: ValueKey('lesson-node-${l.id}'),
              height: _rowH,
              child: Stack(key: isCur ? _currentNode : null, clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
                Positioned(
                  top: 14,
                  child: Transform.translate(
                    offset: Offset(dx, 0),
                    child: _Node(
                      lesson: l,
                      unit: u,
                      state: isDone ? 2 : (proLocked ? 3 : (isCur ? 1 : (isUnlocked(l) ? 4 : 0))),
                      fresh: !proLocked && isNewBehind(l, cur),
                      stars: p.starsOf(l.id),
                      onTap: () => _openSheet(context, l, u),
                    ),
                  ),
                ),
                if (isCur)
                  Positioned(
                    top: 26,
                    child: Transform.translate(
                      offset: Offset(dx > 10 ? dx - 112 : dx + 112, 0),
                      child: const Pulsi(size: 84),
                    ),
                  ),
              ]),
            ));
          }
        }
        return Column(children: [
          _TopBar(p: p),
          const StreakRepairBanner(),
          Expanded(
            child: ListView(
              controller: _sc,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
              children: items,
            ),
          ),
        ]);
      },
    );
  }

  void _openSheet(BuildContext context, Lesson l, Unit u) {
    Audio.tap();
    final unlocked = isUnlocked(l);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => _LessonSheet(
        lesson: l,
        unit: u,
        unlocked: unlocked,
        proLocked: !Progress.i.isDone(l.id) && isProLocked(l) && proHintsVisible,
        onGoPro: () {
          Navigator.of(ctx).pop();
          openPaywall(context, 'locked_lesson');
        },
        onStart: () {
          Navigator.of(ctx).pop();
          if (l.kind == LessonKind.caseDrill) {
            openCaseLesson(context, l);
            return;
          }
          Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LessonScreen(lesson: l)));
        },
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.p});
  final Progress p;

  @override
  Widget build(BuildContext context) {
    final goal = (p.todayXp / Progress.dailyGoal).clamp(0.0, 1.0).toDouble();
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
      decoration: const BoxDecoration(color: C.bg),
      child: Column(children: [
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Pulsi(size: 44, animate: false, limbs: false),
                  const SizedBox(width: 8),
                  Text(Cfg.appName, style: ts(26, 900, C.heart, 1, .3)),
                ]),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const QuestButton(),
                  const SizedBox(width: 10),
                  StatPill(icon: Icons.local_fire_department_rounded, color: C.orange, text: '${p.shownStreak}'),
                  if (p.freezes > 0) ...[
                    const SizedBox(width: 2),
                    Tooltip(
                      message: t('Seri koruma: {0}', 'Streak freezes: {0}', [p.freezes]),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Sticker('m_ice', size: 22),
                        if (p.freezes > 1) Text('${p.freezes}', style: ts(12, 900, C.skyDark)),
                      ]),
                    ),
                  ],
                  const SizedBox(width: 14),
                  StatPill(icon: Icons.bolt_rounded, color: C.sunDark, text: '${p.xp}'),
                ]),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: Text(t('Günlük hedef', 'Daily goal'), style: Txt.small)),
          const SizedBox(width: 6),
          Text('${min(p.todayXp, Progress.dailyGoal)}/${Progress.dailyGoal} XP', style: ts(13, 900, C.sunDark)),
        ]),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(value: goal, minHeight: 10, backgroundColor: C.line, valueColor: const AlwaysStoppedAnimation(C.sun)),
        ),
      ]),
    );
  }
}

class _UnitHeader extends StatelessWidget {
  const _UnitHeader({required this.index, required this.unit, required this.done});
  final int index, done;
  final Unit unit;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < MediaQuery.textScalerOf(context).scale(300);
    final count = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: const Color(0x33FFFFFF), borderRadius: BorderRadius.circular(12)),
      child: Text('$done/${unit.lessons.length}', style: ts(14, 900, Colors.white)),
    );
    return Container(
      margin: const EdgeInsets.only(top: 14, bottom: 26),
      padding: const EdgeInsets.fromLTRB(18, 14, 14, 16),
      decoration: BoxDecoration(
        color: unit.color,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [BoxShadow(color: unit.dark, offset: const Offset(0, 5))],
      ),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text(t('Bölüm {0}', 'Unit {0}', [index + 1]), style: ts(13.5, 800, const Color(0xCCFFFFFF))),
              if (index >= kFreeUnits && proHintsVisible) const ProTag(small: true),
              if (compact) count,
            ]),
            const SizedBox(height: 2),
            Text(unit.name, style: ts(22, 900, Colors.white, 1.15)),
            const SizedBox(height: 2),
            Text(unit.sub, style: ts(14, 700, const Color(0xE6FFFFFF))),
            if (done > 0 && done < unit.lessons.length) ...[
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: LinearProgressIndicator(value: done / unit.lessons.length, minHeight: 7, backgroundColor: const Color(0x33FFFFFF), valueColor: const AlwaysStoppedAnimation(Colors.white)),
                  ),
                ),
                // Yakın bitiş: son derste dikkat çeken etiket.
                if (unit.lessons.length - done == 1) ...[
                  const SizedBox(width: 8),
                  Flexible(child: Wiggle(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(9)),
                      child: Text(t('1 ders kaldı!', '1 lesson left!'), style: ts(11.5, 900, unit.dark, 1)),
                    ),
                  )),
                ],
              ]),
            ],
          ]),
        ),
        if (!compact) Column(mainAxisSize: MainAxisSize.min, children: [
          Sticker('u_${index.clamp(0, 7)}', size: 82),
          count,
        ]),
      ]),
    );
  }
}

class _Node extends StatefulWidget {
  const _Node({required this.lesson, required this.unit, required this.state, required this.stars, required this.onTap, this.fresh = false});
  final Lesson lesson;
  final Unit unit;
  final int state; // 0 kilitli, 1 sıradaki, 2 tamam, 3 Pro kilidi, 4 açık (sonradan eklenmiş, henüz yapılmamış)
  final int stars;

  /// Kullanıcının geçtiği yere sonradan eklenmiş ders: sağ üstte "YENİ" etiketi (bkz. [isNewBehind]).
  final bool fresh;
  final VoidCallback onTap;

  @override
  State<_Node> createState() => _NodeState();
}

class _NodeState extends State<_Node> with SingleTickerProviderStateMixin {
  late final AnimationController _p = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300));

  @override
  void initState() {
    super.initState();
    if (widget.state == 1) _p.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant _Node old) {
    super.didUpdateWidget(old);
    if (widget.state == 1 && !_p.isAnimating) _p.repeat(reverse: true);
    if (widget.state != 1 && _p.isAnimating) _p.stop();
  }

  @override
  void dispose() {
    _p.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locked = widget.state == 0 || widget.state == 3;
    final cur = widget.state == 1;
    final c = locked ? C.lock : widget.unit.color;
    final d = locked ? C.lockDark : widget.unit.dark;
    final special = widget.lesson.kind == LessonKind.review || widget.lesson.kind == LessonKind.finalExam;
    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 100,
        height: 104,
        child: AnimatedBuilder(
          animation: _p,
          builder: (_, __) {
            final v = _p.value;
            return Stack(clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
              if (cur)
                Positioned(
                  top: 6 - 9 * v,
                  child: Container(
                    width: 82 + 18 * v,
                    height: 82 + 18 * v,
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.withValues(alpha: .4 * (1 - v)), width: 4)),
                  ),
                ),
              Positioned(
                top: 6,
                child: Container(
                  width: 82,
                  height: 82,
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: special && !locked ? Border.all(color: C.sun, width: 4) : null,
                    boxShadow: [BoxShadow(color: d, offset: const Offset(0, 6))],
                  ),
                  alignment: Alignment.center,
                  child: locked ? const Icon(Icons.lock_rounded, color: Colors.white, size: 38) : lessonArt(widget.lesson, 70, Colors.white),
                ),
              ),
              if (widget.state == 2)
                Positioned(
                  bottom: -4,
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    for (var i = 0; i < 3; i++) Icon(Icons.star_rounded, size: 19, color: i < widget.stars ? C.sun : C.lockDark),
                  ]),
                ),
              if (widget.state == 3) const Positioned(bottom: 0, child: ProTag()),
              if (widget.fresh)
                Positioned(
                  top: 0,
                  left: 72,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      // PRO etiketi sarı; YENİ onunla karışmasın diye uygulamanın ana renginde.
                      color: C.heart,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: const [BoxShadow(color: C.heartDark, offset: Offset(0, 2))],
                    ),
                    child: Text(t('YENİ', 'NEW'), maxLines: 1, softWrap: false, style: ts(11.5, 900, Colors.white, 1, .6)),
                  ),
                ),
              if (cur)
                Positioned(
                  top: -30 - 3 * v,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: C.line, width: 2),
                    ),
                    child: Text(t('BAŞLA', 'START'), style: ts(14, 900, widget.unit.color, 1, .8)),
                  ),
                ),
            ]);
          },
        ),
      ),
    );
  }
}

class _LessonSheet extends StatelessWidget {
  const _LessonSheet({required this.lesson, required this.unit, required this.unlocked, required this.onStart, required this.proLocked, required this.onGoPro});
  final Lesson lesson;
  final Unit unit;
  final bool unlocked;
  final VoidCallback onStart, onGoPro;
  final bool proLocked;

  String get _desc {
    if (lesson.kind == LessonKind.rhythm) return rhythmById(lesson.rhythmIds.first)?.summary ?? '';
    return lesson.desc.isNotEmpty ? lesson.desc : t('Bu bölümde öğrendiğin ritimlerle ilgili karışık sorular.', 'Mixed questions from the rhythms in this unit.');
  }

  int get _qCount {
    switch (lesson.kind) {
      case LessonKind.concept:
      case LessonKind.rhythm:
        return buildQuestions(lesson).length;
      default:
        return lesson.count;
    }
  }

  @override
  Widget build(BuildContext context) {
    final stars = Progress.i.starsOf(lesson.id);
    return Container(
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(22, 14, 22, 22 + MediaQuery.paddingOf(context).bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: C.line, borderRadius: BorderRadius.circular(3)))),
          const SizedBox(height: 18),
          Row(children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(color: unlocked ? unit.color.withValues(alpha: .14) : C.lock, borderRadius: BorderRadius.circular(Corners.card)),
              alignment: Alignment.center,
              child: unlocked ? lessonArt(lesson, 50, unit.dark) : const Icon(Icons.lock_rounded, color: C.englishName, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(child: RhythmNameText(lesson.name, rhythmId: lesson.rhythmId, style: Txt.h2)),
          ]),
          const SizedBox(height: 14),
          Text(
            proLocked
                ? t('{1} bölümünü {0} Pro ile açabilirsin.', 'This unit unlocks with {0} Pro: {1}.', [Cfg.appName, unit.name])
                : (unlocked ? _desc : t('Bu dersi açmak için önceki dersi tamamla.', 'Finish the previous lesson to unlock this one.')),
            style: Txt.body.copyWith(color: C.englishName),
          ),
          const SizedBox(height: 14),
          if (unlocked && !proLocked)
            Wrap(spacing: Space.lg, runSpacing: Space.sm, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.quiz_rounded, size: 20, color: C.englishName),
                const SizedBox(width: Space.xs),
                Flexible(child: Text(lesson.guidedIntro ? lessonText('{0} alıştırma', [_qCount]) : lesson.kind == LessonKind.caseDrill ? t('{0} karar adımı', '{0} decision steps', [_qCount]) : t('{0} soru', '{0} questions', [_qCount]), style: Txt.small.copyWith(color: C.englishName))),
              ]),
              Row(mainAxisSize: MainAxisSize.min, children: [
                for (var i = 0; i < 3; i++) Icon(Icons.star_rounded, size: 22, color: i < stars ? C.sun : C.line),
              ]),
            ]),
          const SizedBox(height: 18),
          if (proLocked)
            PuffButton(color: const Color(0xFFFFC53D), shadow: const Color(0xFFE5A100), onTap: onGoPro, child: Text(t('PRO’YA GEÇ', 'GO PRO'), style: Txt.btn.copyWith(color: const Color(0xFF3A2A00))))
          else
            PuffButton(
              color: unit.color,
              shadow: unit.dark,
              onTap: unlocked ? onStart : null,
              child: Text(unlocked ? (stars > 0 ? t('TEKRAR ET', 'REPLAY') : t('BAŞLA', 'START')) : t('KİLİTLİ', 'LOCKED')),
            ),
        ]),
      ),
    );
  }
}

// ───────────────────────────── Alıştırma ─────────────────────────────

/// 60 saniye modu kartı: rekoru gösterir, öğrenilmiş en az 2 ritim yoksa ne gerektiğini söyler.
class _BlitzCard extends StatelessWidget {
  const _BlitzCard();

  @override
  Widget build(BuildContext context) {
    final ready = blitzReady;
    final best = Progress.i.blitzBest;
    return GestureDetector(
      onTap: () {
        if (!Progress.i.pro) {
          openPaywall(context, 'blitz');
          return;
        }
        Audio.tap();
        if (!ready) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(t('60 saniye turu için önce en az 2 ritim dersi bitir.', 'Finish at least 2 rhythm lessons first to unlock the 60-second round.'), style: ts(14, 800, Colors.white)),
            backgroundColor: C.ink,
            behavior: SnackBarBehavior.floating,
          ));
          return;
        }
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const BlitzScreen()));
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFF7A90), C.heartDark]),
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [BoxShadow(color: Color(0xFFB0213F), offset: Offset(0, 5))],
        ),
        child: Row(children: [
          Wiggle(active: ready, child: const Icon(Icons.timer_rounded, color: Colors.white, size: 46)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t('60 Saniye', '60 Seconds'), style: ts(21, 900, Colors.white, 1.1)),
              const SizedBox(height: 2),
              Text(
                ready
                    ? (best > 0 ? t('Rekorun {0}. Kırabilir misin?', 'Your record is {0}. Can you beat it?', [best]) : t('60 saniyede kaç ritim tanıyabilirsin?', 'A race against the clock. Set your first record!'))
                    : t('2 ritim dersi bitirince açılır.', 'Unlocks after 2 rhythm lessons.'),
                style: ts(13.5, 800, const Color(0xE6FFFFFF), 1.3),
              ),
            ]),
          ),
          Icon(ready ? Icons.play_circle_fill_rounded : Icons.lock_rounded, color: Colors.white, size: 36),
        ]),
      ),
    );
  }
}

class PracticePage extends StatelessWidget {
  const PracticePage({super.key});

  void _open(BuildContext context, int i) {
    final l = kPractice[i];
    // Alıştırma sekmesinin tamamı Pro; kilit gösterilmez, dokununca paywall açılır.
    if (!Progress.i.pro) {
      openPaywall(context, 'practice');
      return;
    }
    if (!practiceReady(l)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
          i == 0
              ? t('Önce birkaç ritim dersi tamamla. Burada öğrendiğin ritimlerle alıştırma yapacaksın.', 'Finish a few rhythm lessons first. Practice only asks about rhythms you have learned.')
              : t('Bu turdaki ritimlerden en az ikisini öğrenmen gerekiyor.', 'You need to have learned at least two of the rhythms in this round.'),
          style: ts(14, 800, Colors.white),
        ),
        backgroundColor: C.ink,
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    Audio.tap();
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LessonScreen(lesson: l)));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Progress.i,
      builder: (context, _) => ListView(padding: const EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, Space.xl), children: [
        Row(children: [
          Expanded(child: Text(t('Alıştırma', 'Practice'), style: Txt.h1)),
          const Sticker('m_monitor', size: 96, float: true),
        ]),
        const SizedBox(height: Space.sm),
        const DailyRhythmCard(),
        const ReviewDeckCard(),
        const _BlitzCard(),
        const SizedBox(height: Space.lg),
        // Alıştırma sekmesi tamamen Pro ama etiket yok: kullanıcı dokununca paywall görür.
        const WeakSpotsSection(),
        const SizedBox(height: Space.lg),
        const ProToolsSection(),
        for (var i = 0; i < kPractice.length; i++) ...[
          GestureDetector(
            onTap: () => _open(context, i),
            child: Panel(
              raised: false,
              radius: Corners.card,
              padding: const EdgeInsets.all(Space.md),
              child: Row(children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(color: C.heartBg, borderRadius: BorderRadius.circular(Corners.control)),
                  alignment: Alignment.center,
                  child: lessonArt(kPractice[i], 50, C.heartDark),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Flexible(child: Text(kPractice[i].name, style: Txt.h3)),
                    ]),
                    const SizedBox(height: 2),
                    if (Progress.i.pro && !practiceReady(kPractice[i]))
                      Text(i == 0 ? t('2 ritim dersi bitirince açılır.', 'Unlocks after 2 rhythm lessons.') : t('Bu turdaki ritimlerden en az ikisini öğrenmen gerekiyor.', 'You need to have learned at least two of the rhythms in this round.'), style: Txt.small)
                    else
                      RhythmNameText(kPractice[i].desc, additionalRhythmIds: kPractice[i].descriptionRhythmIds, style: Txt.small),
                  ]),
                ),
                Icon(
                  Progress.i.pro && !practiceReady(kPractice[i]) ? Icons.lock_rounded : Icons.chevron_right_rounded,
                  color: C.inkSoft,
                  size: Progress.i.pro && !practiceReady(kPractice[i]) ? 26 : 30,
                ),
              ]),
            ),
          ),
          const SizedBox(height: 14),
        ],
      ]),
    );
  }
}

/// Dersin Flow'da üretilmiş ikon çıkartması; yoksa eski simgeye düşer.
Widget lessonArt(Lesson lesson, double size, Color fallback) => Image.asset(
      'assets/stickers/l_${lesson.id}.png',
      width: size,
      height: size,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, __, ___) => Icon(lesson.icon, color: fallback, size: size * .55),
    );
