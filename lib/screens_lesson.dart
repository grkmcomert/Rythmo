import 'dart:math';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ads.dart';
import 'audio.dart';
import 'badges.dart';
import 'cloud.dart';
import 'course.dart';
import 'game.dart';
import 'l10n.dart';
import 'lesson_translations.dart';
import 'lesson_interactions.dart';
import 'mascot.dart';
import 'lesson_copy.dart';
import 'reminders.dart';
import 'rhythms.dart';
import 'rhythm_name.dart';
import 'screens_atlas.dart';
import 'screens_game.dart';
import 'screens_pro.dart';
import 'state.dart';
import 'strip.dart';
import 'teach.dart';
import 'theme.dart';
import 'usage_events.dart';

part 'first_lesson.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.lesson});
  final Lesson lesson;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late final List<Question> _queue;
  late final Color _color, _dark;
  Rhythm? _rhythm;
  List<TeachPage> _teach = const [];

  /// Yapılandırılmış derslerde öğretim sayfaları ve sorular sırayla gösterilir.
  LessonPlan? _plan;
  int _group = 1; // sıradaki öğretim grubu (0. grup dersin başında gösterilir)
  int _pages = 0; // şimdiye kadar gösterilmesi gereken öğretim sayfası sayısı
  int _page = 0;
  int _i = 0;
  int? _sel;
  final _order = <int>[];
  bool _checked = false;
  bool _ok = false;

  int _revives = 0;
  static const _maxRevives = 2;
  int _hearts = Progress.i.lessonHearts;
  int _correct = 0;
  int _mistakes = 0;
  PulsiMood _mood = PulsiMood.happy;

  // Kombo: üst üste doğru cevaplar XP çarpanını büyütür; yanlış cevap kırar.
  int _combo = 0;
  int _maxCombo = 0;
  int _brokenCombo = 0;
  int _answerXp = 0;
  int _flash = 0;

  /// Animasyonlar: son doğru cevabın XP'si ("+N XP" uçuşu) ve kalp kaybı sayacı (kalp sallanması).
  int _lastGain = 0;
  int _heartHits = 0;
  bool _goldSaved = false;

  /// Ders sonu / kalp bitişi işlenirken ikinci dokunuş yok sayılır (çift XP, çift pencere olmasın).
  bool _busy = false;

  /// Dersten önceki kombo rekoru: sonuçta "rekor!" yalnızca gerçekten kırıldıysa yazılır.
  final int _bestComboBefore = Progress.i.bestCombo;

  bool get _inIntro => _viewing?.intro ?? _page < _pages;
  bool get _guided => widget.lesson.guidedIntro;

  /// Geri ok: daha önce gösterilen sayfalar ve cevaplanan sorular sırayla kaydedilir.
  /// Geri gidince geçmişteki ekran salt okunur gösterilir; İLERİ ile kaldığın yere dönülür.
  final _history = <_Snap>[];
  _Snap? _live; // geçmişe bakarken asıl (kaldığın) durum
  int _rev = 0; // geçmişte hangi ekrandayız
  _Snap? get _viewing => _live == null ? null : _history[_rev];

  _Snap _snap({required bool intro}) => _Snap(intro, _page, _i, _sel, List.of(_order), _checked, _ok, _mood);

  void _apply(_Snap s) {
    _page = s.page;
    _i = s.i;
    _sel = s.sel;
    _order
      ..clear()
      ..addAll(s.order);
    _checked = s.checked;
    _ok = s.ok;
    _mood = s.mood;
  }

  bool get _canGoBack => _live == null ? _history.isNotEmpty : _rev > 0;

  void _goBack() {
    if (_busy || !_canGoBack) return;
    Audio.tap();
    setState(() {
      if (_live == null) {
        _live = _snap(intro: _page < _pages);
        _rev = _history.length - 1;
      } else {
        _rev--;
      }
      _apply(_history[_rev]);
    });
  }

  void _goForward() {
    if (_busy || _live == null) return;
    Audio.tap();
    setState(() {
      if (_rev + 1 < _history.length) {
        _rev++;
        _apply(_history[_rev]);
      } else {
        _apply(_live!);
        _live = null;
      }
    });
  }

  @override
  void initState() {
    super.initState();
    final l = widget.lesson;
    logLessonStart(l);
    _plan = rhythmPlan(l) ?? conceptPlan(l);
    _queue = _plan?.questions ?? buildQuestions(l);
    final plan = _plan;
    if (plan != null) {
      _teach = plan.pages;
      _pages = plan.groups.isEmpty ? 0 : plan.groups.first;
    } else if (l.kind == LessonKind.rhythm) {
      _rhythm = rhythmById(l.rhythmIds.first);
      _pages = _rhythm != null ? 1 : 0;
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
        if (!mounted) return;
        if (l.kind == LessonKind.review || l.kind == LessonKind.finalExam) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(lessonText('Önce bu sınavdaki ritimlerden birinin dersini tamamla.'))));
        }
        Navigator.of(context).pop();
      });
    }
  }

  @override
  void dispose() {
    Audio.duck(false);
    super.dispose();
  }

  /// Pro üyede (ya da Firebase'den sınırsız kalp verilen kullanıcıda) kalp sınırı yok.
  bool get _unlimited => _guided || Progress.i.unlimitedHearts;
  int get _maxHearts => Progress.i.lessonHearts;

  Question get _q => _queue[_i];

  /// Yalnızca testler/tanıtım videosu için: sorunun doğru cevabının ekranda görünen metni.
  @visibleForTesting
  String get debugAnswerText => _q.kind == QKind.order
      ? _q.correctOrder.map((index) => _q.options[index]).join(' → ')
      : _q.options[_q.answer];

  @visibleForTesting
  int get debugAnswerIndex => _q.answer;

  @visibleForTesting
  QKind get debugQuestionKind => _q.kind;

  @visibleForTesting
  int get debugQueueLength => _queue.length;

  bool get _readyToCheck => _q.kind == QKind.order
      ? _order.length == _q.options.length
      : _sel != null;

  void _select(int i) {
    if (_checked) return;
    Audio.tap();
    setState(() {
      if (_q.kind == QKind.order) {
        _order.add(i);
      } else {
        _sel = i;
      }
    });
  }

  void _undoOrder() {
    if (_checked || _order.isEmpty) return;
    Audio.tap();
    setState(_order.removeLast);
  }

  String _feedback(Question q, bool ok) {
    if (ok) return q.explain;
    if (q.kind == QKind.comparison ||
        (widget.lesson.kind == LessonKind.concept && q.kind == QKind.stripPick)) return q.explain;
    if (!_guided && _sel != null) {
      final id = q.pickIds.isNotEmpty ? q.pickIds[_sel!] : q.optionRhythmId(_sel!);
      final picked = id == null ? null : rhythmById(id);
      if (picked != null && picked.clue.isNotEmpty) {
        final choice = t('İşaretlediğin ritim {0}.', 'You chose {0}.', [picked.name]);
        final hint = q.pickIds.isEmpty ? picked.summary : trStripExplanation(picked, q.pickSeeds[_sel!]);
        return '$choice $hint\n\n${q.explain}';
      }
    }
    if (!_guided || q.kind != QKind.trace || q.options.length == 3) return q.explain;
    final picked = BeatPart.values[_sel!];
    final choice = t('Dokunduğun bölüm {0}.', 'You chose {0}.', [picked.title]);
    return '$choice ${picked.event} ${q.explain}';
  }

  void _check() {
    if (_checked || _live != null || _inIntro || !_readyToCheck) return;
    final q = _q;
    final ok = q.kind == QKind.order
        ? listEquals(_order, q.correctOrder)
        : _sel == q.answer;
    var gold = false;
    setState(() {
      _checked = true;
      _ok = ok;
      _flash++;
      _mood = ok ? PulsiMood.cheer : PulsiMood.sad;
      _goldSaved = false;
      if (ok) {
        _correct++;
        _combo++;
        _brokenCombo = 0;
        if (_combo > _maxCombo) _maxCombo = _combo;
        _lastGain = answerXp(_combo);
        _answerXp += _lastGain;
      } else {
        _mistakes++;
        _brokenCombo = _combo;
        _combo = 0;
        if (!_unlimited) {
          _hearts--;
          _heartHits++;
        }
        // Altın kalp: son kalp giderken devreye girer.
        if (!_unlimited && _hearts <= 0 && Progress.i.useGoldHeart()) {
          _hearts = 1;
          gold = true;
          _goldSaved = true;
        }
        if (!q.retry) _queue.add(q.asRetry(reorder: true));
      }
    });
    Progress.i.recordAnswer(q.tag, ok);
    _announceResult(q, ok);
    if (ok) {
      Progress.i.questAdd('correct', 1);
      Progress.i.noteCombo(_combo);
      Audio.combo(_combo);
    } else {
      Audio.wrong();
      if (gold) Future.delayed(const Duration(milliseconds: 350), Audio.chest);
    }
  }

  String _resultTitle(bool ok) {
    if (_guided) return ok ? t('Doğru!', 'Correct') : t('Yanlış', 'Incorrect');
    if (ok) return _q.retry ? lessonText('Bu kez doğru!') : t('Doğru!', 'Correct');
    return lessonText(switch (_q.kind) {
      QKind.measure => 'Birlikte sayalım',
      QKind.comparison || QKind.stripPick => 'Farkı nerede görebilirsin?',
      QKind.trace => 'Şeritte yerini bulalım',
      QKind.order => 'Sırayı kontrol edelim',
      _ => 'Nedenine bakalım',
    });
  }

  /// Ekran okuyucuya odak dışında açılan geri bildirim panelini duyurur.
  void _announceResult(Question q, bool ok) {
    final parts = <String>[
      _resultTitle(ok),
      if (!ok) t('Doğru cevap: {0}', 'Correct answer: {0}', [_rightText(q)]),
      _feedback(q, ok),
    ];
    SemanticsService.sendAnnouncement(View.of(context), parts.join(' '), Directionality.of(context));
  }


  String _rightText(Question q) => switch (q.kind) {
        QKind.stripPick || QKind.comparison => t('Şerit {0}', 'Strip {0}', [q.options[q.answer]]),
        QKind.order => q.correctOrder.map((index) => q.options[index]).join(' → '),
        _ => q.options[q.answer],
      };

  Future<void> _next() async {
    if (_busy || !_checked || _live != null || _inIntro) return;
    _busy = true;
    try {
      await _nextInner();
    } finally {
      _busy = false;
    }
  }

  Future<void> _nextInner() async {
    if (!_unlimited && _hearts <= 0) {
      if (_revives < _maxRevives && !Progress.i.pro && await _adReady()) {
        final watch = await _offerRevive();
        if (watch == true) {
          final earned = await Ads.i.showRewarded();
          if (earned && mounted) {
            setState(() {
              _hearts = 3;
              _revives++;
            });
            await _advance();
            return;
          }
        }
      }
      _fail();
      return;
    }
    await _advance();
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

  /// Kalp sayacına dokununca: kısa bir reklamla +1 kalp (en çok başlangıç kalbi kadar).
  Future<void> _bonusHeart() async {
    if (_unlimited || _hearts >= _maxHearts || _hearts <= 0 || _inIntro) return;
    Audio.tap();
    final ready = Ads.i.rewardedReady;
    if (!ready) Ads.i.loadRewarded();
    final watch = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const HeartIcon(size: 64),
            const SizedBox(height: 10),
            Text(t('Bir kalp daha?', 'One more heart?'), style: Txt.h2),
            const SizedBox(height: 8),
            Text(
              ready
                  ? (proHintsVisible
                      ? t('Kısa bir reklam izle, 1 kalp kazan. Pro’da kalpler sınırsız.', 'Watch a short ad and earn 1 heart. Hearts are unlimited with Pro.')
                      : t('Kısa bir reklam izle, 1 kalp kazan.', 'Watch a short ad and earn 1 heart.'))
                  : (proHintsVisible
                      ? t('Reklam şu an hazır değil, birazdan tekrar dene. Pro’da kalpler sınırsız.', 'No ad is ready right now, try again in a moment. Hearts are unlimited with Pro.')
                      : t('Reklam şu an hazır değil, birazdan tekrar dene.', 'No ad is ready right now, try again in a moment.')),
              style: Txt.bodySoft,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            if (ready) PuffButton(color: C.mint, shadow: C.mintDark, onTap: () => Navigator.of(ctx).pop(true), child: Text(t('REKLAM İZLE (+1 KALP)', 'WATCH AD (+1 HEART)'))),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(t('VAZGEÇ', 'CANCEL'), style: ts(14, 900, C.inkSoft, 1, .8)),
            ),
            if (proHintsVisible)
              TextButton(
              onPressed: () {
                Navigator.of(ctx).pop(false);
                openPaywall(context, 'hearts');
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
      setState(() => _hearts = (_hearts + 1).clamp(0, _maxHearts).toInt());
      Audio.correct();
    }
  }

  Future<void> _advance() async {
    if (_i + 1 >= _queue.length) {
      await _finish();
      return;
    }
    _history.add(_snap(intro: false));
    setState(() {
      _i++;
      _sel = null;
      _order.clear();
      _checked = false;
      _mood = PulsiMood.happy;
      // Sıradaki öğretim grubunun soru sırası geldiyse önce o sayfalar gösterilir.
      final plan = _plan;
      if (plan != null && _group < plan.gates.length && _i == plan.gates[_group]) {
        _pages += plan.groups[_group];
        _group++;
      }
    });
  }

  Future<bool?> _offerRevive() {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Sticker('m_sad', size: 120),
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
    final p = Progress.i;
    final perfect = _mistakes == 0;
    final stars = perfect ? 3 : (_mistakes <= 2 ? 2 : 1);
    final xp = 10 + _answerXp + (perfect ? 10 : 0);
    final record = widget.lesson.kind != LessonKind.practice;
    final firstTime = !p.isDone(widget.lesson.id);
    final before = earnedMedalIds();
    final levelBefore = p.level;
    final streakBefore = p.shownStreak;
    final learnedBefore = learnedRhythms();
    final questsBefore = questsDone;
    p.questAdd('lessons', 1);
    if (perfect) p.questAdd('perfect', 1);
    await p.finishLesson(widget.lesson.id, stars, xp, record: record);
    if (record && firstTime) logLessonDone(widget.lesson);
    Cloud.sync();
    // Bugün çalışıldı: bugünkü hatırlatma iptal, seri metni güncellenir. İlk dersten sonra izin sorulur.
    Reminders.askOnce().then((_) => Reminders.schedule());
    final fresh = earnedMedalIds().difference(before);
    final newMedals = kMedals.where((m) => fresh.contains(m.id)).toList();
    final newRhythms = learnedRhythms().difference(learnedBefore).map(rhythmById).whereType<Rhythm>().toList();
    // Yakın bitiş: bu bölümde kaç ders kaldı?
    int? unitLeft;
    if (record) {
      final u = unitOf(widget.lesson);
      unitLeft = u.lessons.where((l) => !p.isDone(l.id)).length;
    }
    final chest = Random().nextDouble() < chestChance(perfect: perfect, maxCombo: _maxCombo);
    if (!mounted) return;
    Audio.complete();
    final acc = _correct + _mistakes == 0 ? 100 : (_correct * 100 / (_correct + _mistakes)).round();
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (_) => ResultScreen(
        lesson: widget.lesson,
        stars: stars,
        xp: xp,
        accuracy: acc,
        color: _color,
        dark: _dark,
        showStars: record,
        newMedals: newMedals,
        maxCombo: _maxCombo,
        comboRecord: _maxCombo > _bestComboBefore,
        chest: chest,
        levelUp: p.level > levelBefore ? p.level : 0,
        streakUp: p.shownStreak > streakBefore ? p.shownStreak : 0,
        newRhythms: newRhythms,
        unitLeft: unitLeft,
        questsJustDone: questsBefore < 3 && questsDone == 3,
      ),
    ));
  }

  void _fail() {
    if (!mounted) return;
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Sticker('m_sad', size: 120),
            const SizedBox(height: 8),
            Text(t('Dersten çıkmak istiyor musun?', 'Don’t go, the rhythm just started!'), style: Txt.h3, textAlign: TextAlign.center),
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
    final teachingPages = _rhythm == null ? _teach.length : 1;
    final completed = _page + _i + (_checked ? 1 : 0);
    final frac = completed / (teachingPages + _queue.length);
    // iOS'ta kenardan kaydırma ve Android geri tuşu dersi onaysız kapatmasın: önce "çıkılsın mı?" sorulur.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: _scaffold(frac),
    );
  }

  Widget _scaffold(double frac) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 16, 6),
            child: Row(children: [
              IconButton(icon: const Icon(Icons.close_rounded, size: 30, color: C.inkSoft), onPressed: _confirmExit),
              // Bir önceki sayfaya ya da soruya dön.
              if (_canGoBack)
                IconButton(
                  key: const ValueKey('lesson-back'),
                  tooltip: t('Geri', 'Back'),
                  icon: const Icon(Icons.arrow_back_rounded, size: 28, color: C.inkSoft),
                  onPressed: _goBack,
                ),
              Expanded(
                child: LayoutBuilder(builder: (_, c) {
                  final w = c.maxWidth * frac;
                  return Stack(children: [
                    Container(height: 16, decoration: BoxDecoration(color: C.line, borderRadius: BorderRadius.circular(10))),
                    AnimatedContainer(
                      key: const ValueKey('lesson-progress-fill'),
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
              if (_guided)
                Text(_inIntro ? '${_page + 1} / ${_teach.length}' : '${_i + 1} / ${_queue.length}', textDirection: TextDirection.ltr, style: Txt.small.copyWith(color: C.englishName))
              else GestureDetector(
                onTap: _bonusHeart,
                behavior: HitTestBehavior.opaque,
                child: HitShake(
                  id: _heartHits,
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const HeartIcon(size: 28),
                    const SizedBox(width: 4),
                    _unlimited ? const Icon(Icons.all_inclusive_rounded, color: C.heart, size: 24) : Text('$_hearts', style: ts(19, 900, C.heart)),
                    if (!_unlimited) Visibility(visible: _hearts < _maxHearts && _hearts > 0, maintainSize: true, maintainAnimation: true, maintainState: true, child: const Icon(Icons.add_circle_rounded, color: C.mint, size: 18)),
                  ]),
                ),
              ),
            ]),
          ),
          Expanded(
            child: Stack(children: [
              Positioned.fill(child: _inIntro ? _introBody() : _body()),
              if (!_guided && !_inIntro && !reduceMotion && _live == null) ...[
                Positioned.fill(child: AnswerFlash(id: _flash, ok: _ok)),
                if (_checked && _ok) Positioned.fill(child: XpPop(id: _flash, xp: _lastGain, multiplier: comboMultiplier(_combo))),
              ],
            ]),
          ),
          AnimatedSwitcher(
            duration: reduceMotion ? Duration.zero : studyTransition,
            // Geçiş sırasında ekrandan çıkan düğmeler ikinci bir dokunuş almasın.
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.center,
              children: [
                for (final old in previous) ExcludeSemantics(child: IgnorePointer(child: old)),
                if (current != null) current,
              ],
            ),
            transitionBuilder: (child, a) => SlideTransition(
              position: Tween<Offset>(begin: const Offset(0, .35), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOut)),
              child: FadeTransition(opacity: a, child: child),
            ),
            child: KeyedSubtree(key: ValueKey('b$_i$_checked$_page${_live == null ? '' : 'r$_rev'}'), child: _bottom()),
          ),
        ]),
      ),
    );
  }

  Widget _introBody() {
    if (_guided) return _FirstLesson(key: ValueKey('intro-$_page'), page: _teach[_page], map: _page == 0);
    if (_plan == null && _rhythm != null) return RhythmIntro(r: _rhythm!);
    return TeachView(key: ValueKey('t$_page'), page: _teach[_page], color: _color);
  }

  Widget _body() {
    final q = _q;
    return ListView(key: ValueKey(_i), padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.xl), children: [
      if (q.retry)
        Padding(
          padding: const EdgeInsets.only(bottom: Space.sm),
          child: Text(t('Son tur · Bir kez daha', 'Review · One more try'), style: Txt.small.copyWith(color: C.englishName)),
        ),
      Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        Pulsi(size: 64, mood: _mood, animate: !MediaQuery.disableAnimationsOf(context)),
        const SizedBox(width: Space.sm),
        Expanded(child: Bubble(child: RhythmNameText(q.prompt, rhythmId: q.promptRhythmId, findMentions: true, style: ts(17, 800, C.ink, 1.35)))),
      ]),
      const SizedBox(height: Space.lg),
      if (q.kind == QKind.strip) ...[
        EcgStrip(key: ValueKey('s$_i${q.retry}'), rhythmId: q.stripId!, seed: q.seed, window: _guided ? 2.6 : q.window, label: !_guided, height: 160, allowZoom: !_guided),
        const SizedBox(height: 4),
        Center(child: Text(t('Şeridi yeniden çizmek için dokun', 'Tap the strip to redraw it'), style: Txt.small)),
        const SizedBox(height: 12),
      ],
      if (q.kind == QKind.order)
        ReadingOrderChoices(
          choices: q.options, order: _order, checked: _checked,
          onSelect: _select, onUndo: _undoOrder,
        ),
      if (_guided && q.kind == QKind.trace && q.options.length != 3)
        _BeatDiagram(height: 186, focus: _checked ? BeatPart.values[q.answer] : null, choice: _sel,
          recap: _checked, showLetters: false, onTap: _checked ? null : _select)
      else if (q.kind == QKind.trace)
        ReferenceTraceChoices(
          choices: q.options, selected: _sel, revealed: _checked ? q.answer : null,
          onSelect: _select,
        ),
      if (q.kind == QKind.measure) ...[
        ReferenceMeasureStrip(squares: q.markedSquares),
        const SizedBox(height: 16),
      ],
      if (q.kind == QKind.comparison)
        LayoutBuilder(builder: (context, constraints) {
          final first = _stripOption(q, 0, comparison: true);
          final second = _stripOption(q, 1, comparison: true);
          if (constraints.maxWidth < 600) {
            return Column(children: [first, const SizedBox(height: Space.sm), second]);
          }
          return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: first),
            const SizedBox(width: Space.sm),
            Expanded(child: second),
          ]);
        }),
      if (q.kind != QKind.order && q.kind != QKind.trace && q.kind != QKind.comparison)
        for (var i = 0; i < q.options.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: Space.md),
          child: q.kind == QKind.stripPick
              ? _stripOption(q, i)
              : _Opt(
                  key: ValueKey('lesson-option-$i'),
                  state: _stateOf(i),
                  onTap: _checked ? null : () => _select(i),
                  child: Row(children: [
                    _Badge(String.fromCharCode(65 + i), _stateOf(i)),
                    const SizedBox(width: 12),
                    Expanded(child: RhythmNameText(q.options[i], rhythmId: q.optionRhythmId(i), findMentions: true, style: ts(16.5, 800, C.ink, 1.3))),
                  ]),
                ),
        ),
    ]);
  }

  Widget _stripOption(Question q, int index, {bool comparison = false}) {
    final id = q.pickIds[index];
    final state = _stateOf(index);
    final showQt = comparison && q.tag == 'polyVT' && (id == 'torsades' || id == 'polyVT');
    final showPulse = comparison && q.pickIds.contains('pea');
    final hasPulse = !const {'pea', 'asystole', 'vf', 'agonal'}.contains(id);
    return _Opt(
      key: ValueKey('lesson-option-$index'),
      state: state,
      onTap: _checked ? null : () => _select(index),
      padding: EdgeInsets.zero,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Stack(children: [
          EcgStrip(rhythmId: id, seed: q.pickSeeds[index], height: 104, window: widget.lesson.id == 'c_kagit' ? 1.6 : comparison ? 6 : null,
              animateIn: false, label: false, radius: 14, replayOnTap: false, allowZoom: true),
          PositionedDirectional(start: 10, top: 10, child: _Badge(q.options[index], state)),
        ]),
        if (showQt)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(episodeQt(id), style: Txt.small),
          ),
        if (showPulse)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              hasPulse ? t('Nabız var', 'Pulse present') : t('Nabız yok', 'No pulse'),
              style: Txt.small,
            ),
          ),
      ]),
    );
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
    if (_live != null) {
      return _bar(PuffButton(color: _color, shadow: _dark, onTap: _goForward, child: Text(t('İLERİ', 'FORWARD'))));
    }
    if (_inIntro) {
      final shownPage = _page;
      final last = shownPage == _pages - 1;
      return _bar(PuffButton(
        color: _guided ? _dark : _color,
        shadow: _guided ? C.ink : _dark,
        onTap: () {
          if (!_inIntro || _live != null || shownPage != _page) return;
          // Farklı görünümler sayfası geçildi: bu ritim artık varyantlı şeritlerle sorulabilir.
          if (_page < _teach.length && _teach[_page].visual == TeachVisual.variants) Progress.i.markVariantsSeen(_teach[_page].stripId);
          _history.add(_snap(intro: true));
          setState(() => _page++);
        },
        child: Text(_guided ? (last ? t('ŞİMDİ SEN DENE', 'CONTINUE TO QUESTIONS') : t('DEVAM', 'CONTINUE')) : last
            ? (_plan != null && widget.lesson.kind == LessonKind.rhythm
                ? t('SORULARA GEÇ', 'CONTINUE TO QUESTIONS')
                : t('ANLADIM, BAŞLAYALIM', 'GOT IT, LET’S GO'))
            : t('DEVAM', 'CONTINUE')),
      ));
    }
    if (!_checked) {
      return _bar(PuffButton(color: _color, shadow: _dark, onTap: _readyToCheck ? _check : null, child: Text(t('KONTROL ET', 'CHECK'))));
    }
    final q = _q;
    final ok = _ok;
    final right = _rightText(q);
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .55),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
      color: ok ? C.mintBg : C.heartBg,
      child: SafeArea(
        top: false,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Flexible(child: SingleChildScrollView(
            primary: false,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(color: ok ? C.mint : C.heart, shape: BoxShape.circle),
                  child: Icon(ok ? Icons.check_rounded : Icons.close_rounded, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(_resultTitle(ok), style: ts(22, 900, ok ? (_guided ? const Color(0xFF126345) : C.mintDark) : C.heartDark))),
              ]),
              if (ok) ...[
                const SizedBox(height: Space.sm),
                Wrap(
                  spacing: Space.sm,
                  runSpacing: Space.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (_combo >= 2) ComboFlame(combo: _combo),
                    Text('+${answerXp(_combo)} XP', style: ts(16, 900, C.sunDark)),
                  ],
                ),
              ],
              if (ok && _combo >= 3) ...[
                const SizedBox(height: 6),
                Text(
                  _combo == 3 || _combo == 5 || _combo == 8
                      ? t('Üst üste {0} doğru! Artık {1} kat XP kazanıyorsun.', '{0} in a row! XP is now ×{1}', [_combo, comboMultiplier(_combo)])
                      : t('Üst üste {0} doğru, böyle devam!', '{0} in a row, keep going!', [_combo]),
                  style: ts(15, 900, C.orangeDark),
                ),
              ],
              if (!ok && _brokenCombo >= 3) ...[
                const SizedBox(height: 6),
                Text(t('{0} doğru cevaptan sonra kombo bitti.','Your {0}-answer combo broke!', [_brokenCombo]), style: ts(15, 900, C.heartDark)),
              ],
              if (_goldSaved) ...[
                const SizedBox(height: 6),
                Row(children: [
                  const Icon(Icons.favorite_rounded, color: Color(0xFFE5A100), size: 20),
                  const SizedBox(width: 6),
                  Expanded(child: Text(t('Altın kalbin devreye girdi. Derse devam edebilirsin!', 'Your golden heart kicked in and saved the lesson!'), style: ts(15, 900, const Color(0xFF8A6100)))),
                ]),
              ],
              const SizedBox(height: 10),
              if (!ok) ...[
                RhythmNameText(t('Doğru cevap: {0}', 'Correct answer: {0}', [right]), rhythmId: q.optionRhythmId(q.answer), findMentions: true, style: ts(15.5, 900, C.heartDark, 1.3)),
                const SizedBox(height: 4),
                if (q.kind == QKind.order)
                  Text(t('İlk farklı adım: {0}.', 'First step out of place: {0}.', [
                    1 + List.generate(_order.length, (index) => index)
                        .firstWhere((index) => _order[index] != q.correctOrder[index]),
                  ]), style: Txt.small),
              ],
              RhythmNameText(_feedback(q, ok), rhythmId: ok || q.optionRhythmIds.isEmpty ? q.explanationRhythmId : null, findMentions: ok || q.optionRhythmIds.isEmpty, style: ts(14.5, 700, _guided ? C.ink : ok ? C.mintDark : C.heartDark, 1.35)),
            ]),
          )),
          const SizedBox(height: 14),
          PuffButton(color: ok ? C.mint : C.heart, shadow: ok ? C.mintDark : C.heartDark, onTap: _next, child: Text(_guided && _i == _queue.length-1 ? t('DERSİ BİTİR', 'DONE') : t('DEVAM', 'CONTINUE'))),
        ]),
      ),
    );
  }
}

class _Opt extends StatelessWidget {
  const _Opt({super.key, required this.child, required this.state, required this.onTap, this.padding = const EdgeInsets.all(Space.md)});
  final Widget child;
  final int state; // 0 boş, 1 seçili, 2 doğru, 3 yanlış, 4 soluk
  final VoidCallback? onTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final border = switch (state) { 1 => C.skyDark, 2 => C.mintDark, 3 => C.heartDark, _ => C.line };
    final bg = switch (state) { 1 => C.skyBg, 2 => C.mintBg, 3 => C.heartBg, _ => Colors.white };
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Corners.card),
      side: BorderSide(color: border, width: state == 0 ? 1 : 2),
    );
    return Semantics(
      button: true,
      selected: state == 1 || state == 3,
      enabled: onTap != null,
      value: switch (state) { 2 => t('Doğru', 'Correct'), 3 => t('Yanlış', 'Incorrect'), _ => null },
      child: Material(
        color: bg,
        shape: shape,
        child: InkWell(
          onTap: onTap,
          customBorder: shape,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Geri ok için bir ekranın kaydı: öğretim sayfası ya da cevaplanmış soru.
class _Snap {
  const _Snap(this.intro, this.page, this.i, this.sel, this.order, this.checked, this.ok, this.mood);
  final bool intro;
  final int page, i;
  final int? sel;
  final List<int> order;
  final bool checked, ok;
  final PulsiMood mood;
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
    this.maxCombo = 0,
    this.comboRecord = false,
    this.chest = false,
    this.levelUp = 0,
    this.streakUp = 0,
    this.newRhythms = const [],
    this.unitLeft,
    this.questsJustDone = false,
  });
  final List<Medal> newMedals;
  final Lesson lesson;
  final int stars, xp, accuracy;
  final Color color, dark;
  final bool showStars;

  /// Derste ulaşılan en uzun kombo.
  final int maxCombo;

  /// Bu derste kombo rekoru kırıldı mı?
  final bool comboRecord;

  /// Sürpriz sandık çıktı mı?
  final bool chest;

  /// Seviye atlandıysa yeni seviye, yoksa 0.
  final int levelUp;

  /// Seri bugün arttıysa yeni seri, yoksa 0.
  final int streakUp;

  /// Bu dersle Atlas koleksiyonuna eklenen ritimler.
  final List<Rhythm> newRhythms;

  /// Bu bölümde kalan ders sayısı (alıştırmada null).
  final int? unitLeft;

  /// Bu dersle günün 3 görevi de bitti mi?
  final bool questsJustDone;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _claimed = false;
  bool _busy = false;
  final _chestKey = GlobalKey<ChestCardState>();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 700), Audio.xp);
    Ads.i.loadRewarded();
    _askReviewOnce();
    WidgetsBinding.instance.addPostFrameCallback((_) => _celebrations());
  }

  /// Yıldızlar ve XP sayacı oturduktan sonra sırayla: seviye atlama, seri kilometre taşı.
  Future<void> _celebrations() async {
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    if (widget.levelUp > 0) {
      await celebrate(
        context,
        icon: Icons.trending_up_rounded,
        color: C.grape,
        title: t('Seviye {0}!', 'Level {0}!', [widget.levelUp]),
        body: t('Çözdüğün sorularla yeni bir seviyeye ulaştın.', 'You levelled up. Your eye gets a little sharper every day.'),
      );
    }
    if (!mounted) return;
    if (widget.streakUp > 0 && isStreakMilestone(widget.streakUp)) {
      await celebrate(
        context,
        icon: Icons.local_fire_department_rounded,
        color: C.orange,
        title: t('{0} günlük seri!', '{0}-day streak!', [widget.streakUp]),
        body: t('{0} gündür ara vermeden çalışıyorsun. Böyle devam!', 'You’ve shown up {0} days in a row. Don’t let this fire go out!', [widget.streakUp]),
      );
    }
  }

  void _continue() {
    final c = _chestKey.currentState;
    // Açılmamış sandık bırakılmaz: ilk dokunuş sandığı açar.
    if (c != null && !c.opened) {
      c.open();
      return;
    }
    Navigator.of(context).popUntil((r) => r.isFirst);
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
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final extras = (widget.newMedals.isNotEmpty ? 1 : 0) +
        (widget.chest ? 1 : 0) +
        (widget.newRhythms.isNotEmpty ? 1 : 0) +
        (widget.unitLeft == 1 ? 1 : 0) +
        (widget.questsJustDone ? 1 : 0);
    final compact = extras > 0;
    final notices = <Widget>[
      if (widget.chest) ChestCard(key: _chestKey),
      if (widget.questsJustDone)
        NoticeBanner(
          icon: Icons.redeem_rounded,
          color: C.sunDark,
          text: t('Günün 3 görevi tamam! Günlük sandığın hazır.', 'All 3 daily quests done! Your daily chest is ready.'),
          onTap: () => showQuests(context),
        ),
      for (final r in widget.newRhythms)
        NoticeBanner(icon: Icons.collections_bookmark_rounded, color: C.grape, rhythmId: r.id, text: t('Atlas koleksiyonuna eklendi: {0}', 'Added to your Atlas collection: {0}', [r.name])),
      if (widget.unitLeft == 1)
        NoticeBanner(icon: Icons.flag_rounded, color: widget.dark, text: t('Bölümü bitirmene sadece 1 ders kaldı!', 'Just 1 lesson left to finish this unit!')),
    ];
    return Scaffold(
      body: Stack(children: [
        if (!reduceMotion) const Positioned.fill(child: Confetti()),
        // DEVAM düğmesi alta sabit: küçük ekranda bildirimler çoğalınca kaydırmanın altında kaybolmasın.
        SafeArea(
          child: Column(children: [
            Expanded(
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 8),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight - 18),
                child: IntrinsicHeight(
                  child: Column(children: [
              const Spacer(),
              if (widget.showStars)
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  for (var i = 0; i < 3; i++)
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: reduceMotion ? Duration.zero : studyTransition,
                      curve: Curves.easeOut,
                      builder: (_, v, __) => Transform.scale(
                        scale: v,
                        child: Icon(Icons.star_rounded, size: i == 1 ? 78 : 62, color: i < widget.stars ? C.sun : C.line),
                      ),
                    ),
                ]),
              const SizedBox(height: 8),
              Sticker(widget.stars == 3 && widget.showStars ? 'm_trophy' : 'm_party', size: compact ? 120 : 170, float: true),
              const SizedBox(height: 8),
              Text(widget.stars == 3 && widget.showStars ? t('Kusursuz!', 'Flawless!') : t('Ders tamam!', 'Lesson complete!'), style: Txt.h1, textAlign: TextAlign.center),
              const SizedBox(height: 4),
              RhythmNameText(widget.lesson.name, rhythmId: widget.lesson.rhythmId, style: Txt.bodySoft, textAlign: TextAlign.center),
              const SizedBox(height: 22),
              Row(children: [
                _Stat(
                  label: t('Kazanılan XP', 'XP earned'),
                  value: '+${widget.xp + (_claimed ? widget.xp : 0)}',
                  count: widget.xp + (_claimed ? widget.xp : 0),
                  icon: Icons.bolt_rounded,
                  color: C.sunDark,
                  bg: const Color(0xFFFFF3D1),
                ),
                const SizedBox(width: 10),
                _Stat(label: t('Doğruluk', 'Accuracy'), value: t('%{0}', '{0}%', [widget.accuracy]), icon: Icons.gps_fixed_rounded, color: C.mintDark, bg: C.mintBg),
                const SizedBox(width: 10),
                _Stat(
                  label: widget.streakUp > 0 ? t('Seri +1!', 'Streak +1!') : t('Gün serisi', 'Day streak'),
                  value: '${p.shownStreak}',
                  icon: Icons.local_fire_department_rounded,
                  color: C.orangeDark,
                  bg: const Color(0xFFFFE9D6),
                  pop: widget.streakUp > 0,
                ),
              ]),
              if (widget.maxCombo >= 3) ...[
                const SizedBox(height: 10),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.local_fire_department_rounded, color: C.orange, size: 20),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      widget.comboRecord
                          ? t('En uzun kombo: {0} (rekor!)', 'Best combo: {0} (record!)', [widget.maxCombo])
                          : t('En uzun kombo: {0}', 'Best combo: {0}', [widget.maxCombo]),
                      style: ts(14.5, 900, C.orangeDark),
                    ),
                  ),
                ]),
              ],
              for (final n in notices) ...[const SizedBox(height: 12), n],
              if (widget.newMedals.isNotEmpty) ...[
                const SizedBox(height: Space.lg),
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
                        Expanded(child: Text(t('Kısa bir reklam izle, {0} XP daha kazan.', 'Watch a short ad and earn {0} more XP.', [widget.xp]), style: ts(14.5, 800, C.mintDark, 1.3))),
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
                  ]),
                ),
              ),
            ),
          ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 6, 24, 16),
              child: PuffButton(color: widget.color, shadow: widget.dark, onTap: _continue, child: Text(t('DEVAM', 'CONTINUE'))),
            ),
          ]),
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
      // Ücretsiz bölümler bitene kadar rozet kilidini belli etme.
      if (!proHintsVisible) return const SizedBox.shrink();
      return GestureDetector(
        onTap: () => openPaywall(context, 'new_badge'),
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
                    : t('{0} yeni rozet kazandın! Görmek için Pro’ya geç.', 'You earned {0} new badges! Go Pro to see them.', [medals.length]),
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
            medals.length == 1 ? t('Yeni rozet: {0}', 'New badge: {0}', [medals.first.title]) : t('{0} yeni rozet kazandın!', 'You earned {0} new badges!', [medals.length]),
            style: ts(15, 900, C.ink, 1.25),
          ),
        ),
      ]),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.icon, required this.color, required this.bg, this.count, this.pop = false});
  final String label, value;
  final IconData icon;
  final Color color, bg;

  /// Verilirse değer 0'dan buna akarak sayılır.
  final int? count;

  /// Değer zıplayarak gelir (seri arttı).
  final bool pop;

  @override
  Widget build(BuildContext context) {
    Widget icn = Icon(icon, color: color, size: 28);
    if (pop) {
      icn = TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 1400),
        curve: Curves.elasticOut,
        builder: (_, v, child) => Transform.scale(scale: .4 + v * .6 + (1 - v).abs() * .3, child: child),
        child: Icon(icon, color: color, size: 32),
      );
    }
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(18), border: Border.all(color: color, width: pop ? 3 : 2)),
        child: Column(children: [
          icn,
          const SizedBox(height: 4),
          count != null ? CountUp(value: count!, prefix: '+', style: ts(22, 900, color)) : Text(value, style: ts(22, 900, color)),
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
          padding: const EdgeInsets.fromLTRB(Space.xl, Space.md, Space.xl, Space.lg),
          child: Column(children: [
            Expanded(
              child: LayoutBuilder(builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Sticker('m_sad', size: 190, float: true),
                    const SizedBox(height: Space.lg),
                    Text(t('Kalpler bitti!', 'Out of hearts!'), style: Txt.h1, textAlign: TextAlign.center),
                    const SizedBox(height: Space.sm),
                    Text(t('Atlas’ta ritimlere yeniden göz at. Hazır olduğunda tekrar dene.', 'No worries. Check the Atlas, review the rhythms and try again.'), style: Txt.bodySoft.copyWith(color: C.englishName), textAlign: TextAlign.center),
                    const SizedBox(height: Space.lg),
                  ]),
                ),
              )),
            ),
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
