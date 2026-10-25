import 'package:flutter/material.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ads.dart';
import 'audio.dart';
import 'badges.dart';
import 'cloud.dart';
import 'course.dart';
import 'l10n.dart';
import 'mascot.dart';
import 'reminders.dart';
import 'rhythms.dart';
import 'screens_atlas.dart';
import 'screens_pro.dart';
import 'state.dart';
import 'strip.dart';
import 'teach.dart';
import 'theme.dart';

List<String> get _praise => [
      t('Harika!', 'Great!'),
      t('Süpersin!', 'Awesome!'),
      t('Tam isabet!', 'Spot on!'),
      t('Ritmi yakaladın!', 'You caught the rhythm!'),
      t('Bravo!', 'Well done!'),
      t('Ustalaşıyorsun!', 'You’re getting the hang of it!'),
    ];

List<String> get _oops => [
      t('Olmadı ama olur.', 'Not this time.'),
      t('Yakındın!', 'So close!'),
      t('Dikkat, tuzaktı!', 'Careful, tricky one!'),
      t('Bir daha bakalım.', 'Let’s take another look.'),
    ];

class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.lesson});
  final Lesson lesson;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late final List<Question> _queue;
  late final int _total;
  late final Color _color, _dark;
  Rhythm? _rhythm;
  List<TeachPage> _teach = const [];
  int _pages = 0; // giriş (öğretim) sayfası sayısı
  int _page = 0;
  int _i = 0;
  int? _sel;
  bool _checked = false;
  bool _ok = false;
  int _revives = 0;
  static const _maxRevives = 2;
  int _hearts = 5;
  int _correct = 0;
  int _mistakes = 0;
  PulsiMood _mood = PulsiMood.happy;

  bool get _inIntro => _page < _pages;

  @override
  void initState() {
    super.initState();
    _queue = buildQuestions(widget.lesson);
    _total = _queue.isEmpty ? 1 : _queue.length;
    final l = widget.lesson;
    if (l.kind == LessonKind.rhythm) {
      _rhythm = rhythmById(l.rhythmIds.first);
      _pages = _rhythm != null ? 1 : 0;
    } else if (l.kind == LessonKind.concept) {
      _teach = conceptPages(l.id);
      _pages = _teach.length;
    }
    if (l.kind == LessonKind.practice) {
      _color = C.heart;
      _dark = C.heartDark;
    } else {
      final u = unitOf(l);
      _color = u.color;
      _dark = u.dark;
    }
    Ads.i.loadRewarded();
    Audio.duck(true);
    if (_queue.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
    }
  }

  @override
  void dispose() {
    Audio.duck(false);
    super.dispose();
  }

  /// Pro üyede kalp sınırı yok.
  bool get _unlimited => Progress.i.pro;

  Question get _q => _queue[_i];

  void _select(int i) {
    if (_checked) return;
    Audio.tap();
    setState(() => _sel = i);
  }

  void _check() {
    final q = _q;
    final ok = _sel == q.answer;
    setState(() {
      _checked = true;
      _ok = ok;
      _mood = ok ? PulsiMood.cheer : PulsiMood.sad;
      if (ok) {
        _correct++;
      } else {
        _mistakes++;
        if (!_unlimited) _hearts--;
        if (!q.retry) _queue.add(q.asRetry());
      }
    });
    Progress.i.recordAnswer(q.tag, ok);
    if (ok) {
      Audio.correct();
    } else {
      Audio.wrong();
    }
  }

  Future<void> _next() async {
    if (_hearts <= 0) {
      if (_revives < _maxRevives && !Progress.i.pro && await _adReady()) {
        final watch = await _offerRevive();
        if (watch == true) {
          final earned = await Ads.i.showRewarded();
          if (earned && mounted) {
            setState(() {
              _hearts = 3;
              _revives++;
            });
            _advance();
            return;
          }
        }
      }
      _fail();
      return;
    }
    _advance();
  }

  /// Ödüllü reklam hazır değilse kısa bir süre yüklenmesini bekler.
  Future<bool> _adReady() async {
    if (Ads.i.rewardedReady) return true;
    Ads.i.loadRewarded();
    for (var i = 0; i < 25 && !Ads.i.rewardedReady; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    return Ads.i.rewardedReady;
  }

  /// Kalp sayacına dokununca: kısa bir reklamla +1 kalp (en çok 5).
  Future<void> _bonusHeart() async {
    if (_unlimited || _hearts >= 5 || _hearts <= 0 || _inIntro) return;
    Audio.tap();
    final ready = Ads.i.rewardedReady;
    if (!ready) Ads.i.loadRewarded();
    final watch = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const HeartIcon(size: 64),
            const SizedBox(height: 10),
            Text(t('Bir kalp daha?', 'One more heart?'), style: Txt.h2),
            const SizedBox(height: 8),
            Text(
              ready
                  ? t('Kısa bir reklam izle, 1 kalp kazan. Pro’da kalpler sınırsız.', 'Watch a short ad and earn 1 heart. Hearts are unlimited with Pro.')
                  : t('Reklam şu an hazır değil, birazdan tekrar dene. Pro’da kalpler sınırsız.', 'No ad is ready right now, try again in a moment. Hearts are unlimited with Pro.'),
              style: Txt.bodySoft,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            if (ready) PuffButton(color: C.mint, shadow: C.mintDark, onTap: () => Navigator.of(ctx).pop(true), child: Text(t('REKLAM İZLE (+1 KALP)', 'WATCH AD (+1 HEART)'))),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(t('VAZGEÇ', 'CANCEL'), style: ts(14, 900, C.inkSoft, 1, .8)),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop(false);
                openPaywall(context);
              },
              child: Text(t('SINIRSIZ KALP İÇİN PRO', 'GO PRO FOR UNLIMITED HEARTS'), style: ts(13, 900, C.heart, 1, .6)),
            ),
          ]),
        ),
      ),
    );
    if (watch != true) return;
    final earned = await Ads.i.showRewarded();
    if (earned && mounted) {
      setState(() => _hearts = (_hearts + 1).clamp(0, 5).toInt());
      Audio.correct();
    }
  }

  void _advance() {
    if (_i + 1 >= _queue.length) {
      _finish();
      return;
    }
    setState(() {
      _i++;
      _sel = null;
      _checked = false;
      _mood = PulsiMood.happy;
    });
  }

  Future<bool?> _offerRevive() {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Pulsi(size: 110, mood: PulsiMood.sad),
            const SizedBox(height: 8),
            Text(t('Kalpler bitti!', 'Out of hearts!'), style: Txt.h2),
            const SizedBox(height: 8),
            Text(
              _maxRevives - _revives > 1
                  ? t('Kısa bir reklam izle, 3 kalple kaldığın yerden devam et.', 'Watch a short ad and pick up where you left off with 3 hearts.')
                  : t('Kısa bir reklam izle, 3 kalple devam et. Bu dersteki son hakkın.', 'Watch a short ad and continue with 3 hearts. This is your last one in this lesson.'),
              style: Txt.bodySoft,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            PuffButton(color: C.mint, shadow: C.mintDark, onTap: () => Navigator.of(ctx).pop(true), child: Text(t('REKLAM İZLE', 'WATCH AD'))),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(t('HAYIR, BİTİR', 'NO, END LESSON'), style: ts(14, 900, C.inkSoft, 1, .8)),
            ),
          ]),
        ),
      ),
    );
  }

  Future<void> _finish() async {
    final stars = _mistakes == 0 ? 3 : (_mistakes <= 2 ? 2 : 1);
    final xp = 10 + _correct * 2 + (_mistakes == 0 ? 10 : 0);
    final record = widget.lesson.kind != LessonKind.practice;
    final before = earnedMedalIds();
    await Progress.i.finishLesson(widget.lesson.id, stars, xp, record: record);
    Cloud.sync();
    // Bugün çalışıldı: bugünkü hatırlatma iptal, seri metni güncellenir. İlk dersten sonra izin sorulur.
    Reminders.askOnce().then((_) => Reminders.schedule());
    final fresh = earnedMedalIds().difference(before);
    final newMedals = kMedals.where((m) => fresh.contains(m.id)).toList();
    if (!mounted) return;
    Audio.complete();
    final acc = _correct + _mistakes == 0 ? 100 : (_correct * 100 / (_correct + _mistakes)).round();
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (_) => ResultScreen(lesson: widget.lesson, stars: stars, xp: xp, accuracy: acc, color: _color, dark: _dark, showStars: record, newMedals: newMedals),
    ));
  }

  void _fail() {
    Audio.fail();
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => FailScreen(lesson: widget.lesson)));
  }

  Future<void> _confirmExit() async {
    Audio.tap();
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Pulsi(size: 110, mood: PulsiMood.sad),
            const SizedBox(height: 8),
            Text(t('Gitme, ritim yeni başladı!', 'Don’t go, the rhythm just started!'), style: Txt.h3, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(t('Şimdi çıkarsan bu dersteki ilerlemen kaybolur.', 'If you leave now, your progress in this lesson will be lost.'), style: Txt.bodySoft, textAlign: TextAlign.center),
            const SizedBox(height: 18),
            PuffButton(color: _color, shadow: _dark, onTap: () => Navigator.of(ctx).pop(false), child: Text(t('DEVAM ET', 'KEEP GOING'))),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(t('ÇIK', 'LEAVE'), style: ts(15, 900, C.heart, 1, .8)),
            ),
          ]),
        ),
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    if (_queue.isEmpty) return const Scaffold(backgroundColor: Colors.white);
    final frac = (_correct / _total).clamp(0.0, 1.0).toDouble();
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 16, 6),
            child: Row(children: [
              IconButton(icon: const Icon(Icons.close_rounded, size: 30, color: C.inkSoft), onPressed: _confirmExit),
              Expanded(
                child: LayoutBuilder(builder: (_, c) {
                  final w = _inIntro || frac == 0 ? 0.0 : (c.maxWidth * frac).clamp(16.0, c.maxWidth).toDouble();
                  return Stack(children: [
                    Container(height: 16, decoration: BoxDecoration(color: C.line, borderRadius: BorderRadius.circular(10))),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutCubic,
                      height: 16,
                      width: w,
                      decoration: BoxDecoration(color: _color, borderRadius: BorderRadius.circular(10)),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Container(
                          margin: const EdgeInsets.fromLTRB(8, 3, 8, 0),
                          height: 4,
                          decoration: BoxDecoration(color: const Color(0x55FFFFFF), borderRadius: BorderRadius.circular(3)),
                        ),
                      ),
                    ),
                  ]);
                }),
              ),
              const SizedBox(width: 14),
              GestureDetector(
                onTap: _bonusHeart,
                behavior: HitTestBehavior.opaque,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const HeartIcon(size: 28),
                  const SizedBox(width: 4),
                  _unlimited ? const Icon(Icons.all_inclusive_rounded, color: C.heart, size: 24) : Text('$_hearts', style: ts(19, 900, C.heart)),
                  if (!_unlimited && _hearts < 5 && _hearts > 0) const Icon(Icons.add_circle_rounded, color: C.mint, size: 18),
                ]),
              ),
            ]),
          ),
          Expanded(child: _inIntro ? _introBody() : _body()),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (child, a) => SlideTransition(
              position: Tween<Offset>(begin: const Offset(0, .35), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOut)),
              child: FadeTransition(opacity: a, child: child),
            ),
            child: KeyedSubtree(key: ValueKey('b$_i$_checked$_page'), child: _bottom()),
          ),
        ]),
      ),
    );
  }

  Widget _introBody() {
    if (_rhythm != null) return RhythmIntro(r: _rhythm!);
    return TeachView(key: ValueKey('t$_page'), page: _teach[_page], color: _color);
  }

  Widget _body() {
    final q = _q;
    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 20), children: [
      Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        Pulsi(size: 80, mood: _mood),
        const SizedBox(width: 4),
        Expanded(child: Bubble(child: Text(q.prompt, style: ts(17, 800, C.ink, 1.35)))),
      ]),
      const SizedBox(height: 16),
      if (q.kind == QKind.strip) ...[
        EcgStrip(key: ValueKey('s$_i${q.retry}'), rhythmId: q.stripId!, seed: q.seed, height: 160),
        const SizedBox(height: 4),
        Center(child: Text(t('Şeride dokun, yeniden çizilsin', 'Tap the strip to redraw it'), style: Txt.small)),
        const SizedBox(height: 12),
      ],
      for (var i = 0; i < q.options.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: q.kind == QKind.stripPick
              ? _Opt(
                  state: _stateOf(i),
                  onTap: () => _select(i),
                  padding: EdgeInsets.zero,
                  child: Stack(children: [
                    EcgStrip(rhythmId: q.pickIds[i], seed: q.pickSeeds[i], height: 104, animateIn: false, label: false, radius: 14),
                    Positioned(left: 10, top: 10, child: _Badge(q.options[i], _stateOf(i))),
                  ]),
                )
              : _Opt(
                  state: _stateOf(i),
                  onTap: () => _select(i),
                  child: Row(children: [
                    _Badge(String.fromCharCode(65 + i), _stateOf(i)),
                    const SizedBox(width: 12),
                    Expanded(child: Text(q.options[i], style: ts(16.5, 800, C.ink, 1.3))),
                  ]),
                ),
        ),
    ]);
  }

  int _stateOf(int i) {
    if (!_checked) return i == _sel ? 1 : 0;
    if (i == _q.answer) return 2;
    if (i == _sel) return 3;
    return 4;
  }

  Widget _bar(Widget child) => Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: C.line, width: 2))),
        child: SafeArea(top: false, child: child),
      );

  Widget _bottom() {
    if (_inIntro) {
      final last = _page == _pages - 1;
      return _bar(PuffButton(
        color: _color,
        shadow: _dark,
        onTap: () => setState(() => _page++),
        child: Text(last ? t('ANLADIM, BAŞLAYALIM', 'GOT IT, LET’S GO') : t('DEVAM', 'CONTINUE')),
      ));
    }
    if (!_checked) {
      return _bar(PuffButton(color: _color, shadow: _dark, onTap: _sel == null ? null : _check, child: Text(t('KONTROL ET', 'CHECK'))));
    }
    final q = _q;
    final ok = _ok;
    final right = q.kind == QKind.stripPick ? t('Şerit ${q.options[q.answer]}', 'Strip ${q.options[q.answer]}') : q.options[q.answer];
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
      color: ok ? C.mintBg : C.heartBg,
      child: SafeArea(
        top: false,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(color: ok ? C.mint : C.heart, shape: BoxShape.circle),
              child: Icon(ok ? Icons.check_rounded : Icons.close_rounded, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(ok ? _praise[_correct % _praise.length] : _oops[_mistakes % _oops.length], style: ts(22, 900, ok ? C.mintDark : C.heartDark))),
          ]),
          const SizedBox(height: 10),
          if (!ok) ...[
            Text(t('Doğru cevap: $right', 'Correct answer: $right'), style: ts(15.5, 900, C.heartDark, 1.3)),
            const SizedBox(height: 4),
          ],
          Text(q.explain, style: ts(14.5, 700, ok ? C.mintDark : C.heartDark, 1.35)),
          const SizedBox(height: 14),
          PuffButton(color: ok ? C.mint : C.heart, shadow: ok ? C.mintDark : C.heartDark, onTap: _next, child: Text(t('DEVAM', 'CONTINUE'))),
        ]),
      ),
    );
  }
}

class _Opt extends StatelessWidget {
  const _Opt({required this.child, required this.state, required this.onTap, this.padding = const EdgeInsets.all(14)});
  final Widget child;
  final int state; // 0 boş, 1 seçili, 2 doğru, 3 yanlış, 4 soluk
  final VoidCallback onTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final border = switch (state) { 1 => C.sky, 2 => C.mint, 3 => C.heart, _ => C.line };
    final bg = switch (state) { 1 => C.skyBg, 2 => C.mintBg, 3 => C.heartBg, _ => Colors.white };
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: state == 4 ? .55 : 1,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border, width: 2.4),
            boxShadow: [BoxShadow(color: border, offset: const Offset(0, 3))],
          ),
          child: child,
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text, this.state);
  final String text;
  final int state;

  @override
  Widget build(BuildContext context) {
    final c = switch (state) { 1 => C.sky, 2 => C.mint, 3 => C.heart, _ => C.inkSoft };
    final filled = state == 1 || state == 2 || state == 3;
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: filled ? c : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: filled ? c : C.line, width: 2),
      ),
      child: Text(text, style: ts(14, 900, filled ? Colors.white : C.inkSoft, 1)),
    );
  }
}

// ───────────────────────────── Sonuç ─────────────────────────────

class ResultScreen extends StatefulWidget {
  const ResultScreen({
    super.key,
    required this.lesson,
    required this.stars,
    required this.xp,
    required this.accuracy,
    required this.color,
    required this.dark,
    required this.showStars,
    this.newMedals = const [],
  });
  final List<Medal> newMedals;
  final Lesson lesson;
  final int stars, xp, accuracy;
  final Color color, dark;
  final bool showStars;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _claimed = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 700), Audio.xp);
    Ads.i.loadRewarded();
    _askReviewOnce();
  }

  /// İlk ders bitince bir kez App Store puanlama penceresi (Apple yılda en çok 3 kez gösterir).
  Future<void> _askReviewOnce() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool('askedReview') ?? false) return;
      await prefs.setBool('askedReview', true);
      await Future<void>.delayed(const Duration(milliseconds: 2200));
      if (!mounted) return;
      final review = InAppReview.instance;
      if (await review.isAvailable()) await review.requestReview();
    } catch (_) {}
  }

  Future<void> _doubleXp() async {
    if (_busy) return;
    setState(() => _busy = true);
    final earned = await Ads.i.showRewarded();
    if (earned) {
      await Progress.i.bonusXp(widget.xp);
      Cloud.sync();
      Audio.xp();
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _claimed = earned;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Progress.i;
    final compact = widget.newMedals.isNotEmpty;
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: Confetti()),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 20),
            child: Column(children: [
              const Spacer(),
              if (widget.showStars)
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  for (var i = 0; i < 3; i++)
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: Duration(milliseconds: 500 + i * 280),
                      curve: Curves.elasticOut,
                      builder: (_, v, __) => Transform.scale(
                        scale: v,
                        child: Icon(Icons.star_rounded, size: i == 1 ? 78 : 62, color: i < widget.stars ? C.sun : C.line),
                      ),
                    ),
                ]),
              const SizedBox(height: 8),
              Pulsi(size: compact ? 140 : 190, mood: PulsiMood.cheer),
              const SizedBox(height: 8),
              Text(widget.stars == 3 && widget.showStars ? t('Kusursuz!', 'Flawless!') : t('Ders tamam!', 'Lesson complete!'), style: Txt.h1),
              const SizedBox(height: 4),
              Text(widget.lesson.name, style: Txt.bodySoft, textAlign: TextAlign.center),
              const SizedBox(height: 22),
              Row(children: [
                _Stat(label: t('Kazanılan XP', 'XP earned'), value: '+${widget.xp + (_claimed ? widget.xp : 0)}', icon: Icons.bolt_rounded, color: C.sunDark, bg: const Color(0xFFFFF3D1)),
                const SizedBox(width: 10),
                _Stat(label: t('Doğruluk', 'Accuracy'), value: t('%${widget.accuracy}', '${widget.accuracy}%'), icon: Icons.gps_fixed_rounded, color: C.mintDark, bg: C.mintBg),
                const SizedBox(width: 10),
                _Stat(label: t('Gün serisi', 'Day streak'), value: '${p.shownStreak}', icon: Icons.local_fire_department_rounded, color: C.orangeDark, bg: const Color(0xFFFFE9D6)),
              ]),
              if (widget.newMedals.isNotEmpty) ...[
                const SizedBox(height: 14),
                _NewMedals(medals: widget.newMedals),
              ],
              AnimatedBuilder(
                animation: Ads.i,
                builder: (_, __) {
                  if (Progress.i.pro || _claimed || !Ads.i.rewardedReady) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Panel(
                      color: C.mintBg,
                      border: const Color(0xFFA6EBD3),
                      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                      child: Row(children: [
                        const Icon(Icons.play_circle_rounded, color: C.mintDark, size: 34),
                        const SizedBox(width: 10),
                        Expanded(child: Text(t('Kısa bir reklam izle, ${widget.xp} XP daha kazan.', 'Watch a short ad and earn ${widget.xp} more XP.'), style: ts(14.5, 800, C.mintDark, 1.3))),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 92,
                          child: PuffButton(color: C.mint, shadow: C.mintDark, height: 44, radius: 14, padding: EdgeInsets.zero, onTap: _busy ? null : _doubleXp, child: Text(t('İZLE', 'WATCH'))),
                        ),
                      ]),
                    ),
                  );
                },
              ),
              const Spacer(),
              PuffButton(color: widget.color, shadow: widget.dark, onTap: () => Navigator.of(context).popUntil((r) => r.isFirst), child: Text(t('DEVAM', 'CONTINUE'))),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _NewMedals extends StatelessWidget {
  const _NewMedals({required this.medals});
  final List<Medal> medals;

  @override
  Widget build(BuildContext context) {
    if (!Progress.i.pro) {
      return GestureDetector(
        onTap: () => openPaywall(context),
        child: Panel(
          color: const Color(0xFFFFF3D1),
          border: const Color(0xFFFFDC85),
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            const Icon(Icons.lock_rounded, color: Color(0xFFE5A100), size: 28),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                medals.length == 1
                    ? t('Yeni bir rozet kazandın! Görmek için Pro’ya geç.', 'You earned a new badge! Go Pro to see it.')
                    : t('${medals.length} yeni rozet kazandın! Görmek için Pro’ya geç.', 'You earned ${medals.length} new badges! Go Pro to see them.'),
                style: ts(14.5, 800, const Color(0xFF6B4B00), 1.3),
              ),
            ),
          ]),
        ),
      );
    }
    return Panel(
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        for (final m in medals.take(3)) Padding(padding: const EdgeInsets.only(right: 10), child: MedalView(medal: m, size: 54)),
        Expanded(
          child: Text(
            medals.length == 1 ? t('Yeni rozet: ${medals.first.title}', 'New badge: ${medals.first.title}') : t('${medals.length} yeni rozet kazandın!', 'You earned ${medals.length} new badges!'),
            style: ts(15, 900, C.ink, 1.25),
          ),
        ),
      ]),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.icon, required this.color, required this.bg});
  final String label, value;
  final IconData icon;
  final Color color, bg;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(18), border: Border.all(color: color, width: 2)),
        child: Column(children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 4),
          Text(value, style: ts(22, 900, color)),
          Text(label, style: ts(12, 800, color)),
        ]),
      ),
    );
  }
}

class FailScreen extends StatelessWidget {
  const FailScreen({super.key, required this.lesson});
  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 20),
          child: Column(children: [
            const Spacer(),
            const Pulsi(size: 220, mood: PulsiMood.sad),
            const SizedBox(height: 12),
            Text(t('Kalpler bitti!', 'Out of hearts!'), style: Txt.h1),
            const SizedBox(height: 8),
            Text(t('Sorun değil. Atlas’a göz at, ritimleri bir daha incele ve yeniden dene.', 'No worries. Check the Atlas, review the rhythms and try again.'), style: Txt.bodySoft, textAlign: TextAlign.center),
            const Spacer(),
            PuffButton(
              onTap: () => Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => LessonScreen(lesson: lesson))),
              child: Text(t('TEKRAR DENE', 'TRY AGAIN')),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
              child: Text(t('ŞİMDİLİK ÇIK', 'LEAVE FOR NOW'), style: ts(15, 900, C.inkSoft, 1, .8)),
            ),
          ]),
        ),
      ),
    );
  }
}
