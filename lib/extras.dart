import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'ads.dart';
import 'audio.dart';
import 'config.dart';
import 'course.dart';
import 'l10n.dart';
import 'lesson_translations.dart';
import 'protocols.dart';
import 'rhythm_name.dart';
import 'rhythms.dart';
import 'screens_lesson.dart';
import 'screens_pro.dart';
import 'state.dart';
import 'strip.dart';
import 'theme.dart';
import 'usage.dart';
import 'usage_events.dart';

// Elde tutma ve Pro özellikleri: günün ritmi, hata defteri, seri kurtarma, meydan okuma,
// canlı vaka, sınav modu, cep kartı ve resüsitasyon protokolü (AHA / ERC).

// ───────────────────────────── Ortak parçalar ─────────────────────────────

void _snack(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(text, style: ts(14, 800, Colors.white)),
    backgroundColor: C.ink,
    behavior: SnackBarBehavior.floating,
  ));
}

/// Paylaşım metnini panoya kopyalar (ek paket gerektirmez, web'de de çalışır).
Future<void> copyShare(BuildContext context, String text, {bool measure = true}) async {
  if (measure) Usage.i.log('share');
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) _snack(context, t('Panoya kopyalandı. İstediğin yere yapıştır.', 'Copied to the clipboard. Paste it anywhere.'));
}

/// Pro sayfası: üyeyse açar, değilse ödeme ekranını gösterir.
void openProPage(BuildContext context, Widget page) {
  Audio.tap();
  if (!Progress.i.pro) {
    openPaywall(context, 'practice_page');
    return;
  }
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
}

/// Alıştırma sekmesindeki kart.
class FeatureCard extends StatelessWidget {
  const FeatureCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
    this.color = C.heart,
    this.bg = C.heartBg,
    this.pro = false,
    this.trailing,
  });

  final IconData icon;
  final String title, body;
  final VoidCallback onTap;
  final Color color, bg;
  final bool pro;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Panel(
        raised: false,
        radius: Corners.card,
        padding: const EdgeInsets.all(Space.md),
        child: Row(children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(Corners.control)),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(child: Text(title, style: Txt.h3)),
              ]),
              const SizedBox(height: 2),
              Text(body, style: Txt.small),
            ]),
          ),
          trailing ?? const Icon(Icons.chevron_right_rounded, color: C.inkSoft, size: 30),
        ]),
      ),
    );
  }
}

/// Seçenek kutusu: 0 boş, 1 seçili, 2 doğru, 3 yanlış, 4 soluk.
class _Choice extends StatelessWidget {
  const _Choice({required this.child, required this.state, required this.onTap, this.padding = const EdgeInsets.all(14)});
  final Widget child;
  final int state;
  final VoidCallback? onTap;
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
          width: double.infinity,
          padding: padding,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: 2.4),
            boxShadow: [BoxShadow(color: border, offset: const Offset(0, 3))],
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Bir sorunun gövdesi (soru metni, şerit ve seçenekler). Ders dışı ekranlar (günün ritmi, sınav) için.
class QuestionView extends StatelessWidget {
  const QuestionView({super.key, required this.q, required this.selected, required this.onSelect, this.reveal = false});
  final Question q;
  final int? selected;
  final ValueChanged<int> onSelect;

  /// true: doğru ve yanlış seçenek renklenir.
  final bool reveal;

  int _state(int i) {
    if (!reveal) return i == selected ? 1 : 0;
    if (i == q.answer) return 2;
    if (i == selected) return 3;
    return 4;
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      RhythmNameText(q.prompt, rhythmId: q.promptRhythmId, style: ts(17, 800, C.ink, 1.35)),
      const SizedBox(height: 14),
      if (q.kind == QKind.strip && q.stripId != null) ...[
        EcgStrip(key: ValueKey('q${q.stripId}${q.seed}'), rhythmId: q.stripId!, seed: q.seed, window: q.window, height: 150, allowZoom: q.window != null),
        const SizedBox(height: 14),
      ],
      for (var i = 0; i < q.options.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: q.kind == QKind.stripPick
              ? _Choice(
                  state: _state(i),
                  onTap: reveal ? null : () => onSelect(i),
                  padding: EdgeInsets.zero,
                  child: Stack(children: [
                    EcgStrip(rhythmId: q.pickIds[i], seed: q.pickSeeds[i], height: 100, animateIn: false, label: false, radius: 14),
                    Positioned(
                      left: 10,
                      top: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                        child: Text(q.options[i], style: ts(14, 900, C.ink, 1)),
                      ),
                    ),
                  ]),
                )
              : _Choice(
                  state: _state(i),
                  onTap: reveal ? null : () => onSelect(i),
                  child: RhythmNameText(q.options[i], rhythmId: q.optionRhythmId(i), findMentions: true, style: ts(16, 800, C.ink, 1.25)),
                ),
        ),
    ]);
  }
}

// ───────────────────────────── Günün ritmi ─────────────────────────────

List<Rhythm> _learnedIdentifiable() =>
    learnedRhythms().map(rhythmById).whereType<Rhythm>().where((r) => r.identifiable).toList();

int _dateSeed(String date) {
  var seed = 7;
  for (final c in date.codeUnits) {
    seed = (seed * 31 + c) & 0x7fffffff;
  }
  return seed;
}

/// O günün sorusu: herkes için tarihten türetilir, gün boyu aynı kalır.
Question? dailyQuestion() {
  final pool = _learnedIdentifiable()..sort((a, b) => a.id.compareTo(b.id));
  if (pool.length < 2) return null;
  final rnd = Random(_dateSeed(Progress.i.today));
  final r = pool[rnd.nextInt(pool.length)];
  return QuizBuilder(pool, rnd).nameFromStrip(r);
}

class DailyRhythmCard extends StatelessWidget {
  const DailyRhythmCard({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Progress.i,
      builder: (context, _) {
        final p = Progress.i;
        if (_learnedIdentifiable().length < 2) return const SizedBox.shrink();
        final done = p.dailyDone;
        return Padding(
          padding: const EdgeInsets.only(bottom: Space.lg),
          child: FeatureCard(
            icon: done ? (p.dailyOk ? Icons.check_circle_rounded : Icons.refresh_rounded) : Icons.today_rounded,
            color: C.grapeDark,
            bg: const Color(0xFFEDE7FF),
            title: t('Günün ritmi', 'Rhythm of the day'),
            body: done
                ? (p.dailyOk ? t('Bugünün ritmini doğru bildin! Yarın yeni bir şerit seni bekliyor.', 'You got today’s right! A new strip arrives tomorrow.') : t('Bugünün ritmi zordu. Yarın yeni bir şeritle tekrar dene.', 'Today’s was a tough one. A new strip arrives tomorrow.'))
                : t('Tek şerit, tek soru. Herkes bugün aynı ritmi çözüyor.', 'One strip, one question. Everyone gets the same rhythm today.'),
            trailing: done
                ? IconButton(
                    tooltip: t('Paylaş', 'Share'),
                    icon: const Icon(Icons.ios_share_rounded, color: C.grapeDark),
                    onPressed: () => copyShare(context, _dailyShareText()),
                  )
                : null,
            onTap: () {
              if (done) {
                copyShare(context, _dailyShareText());
                return;
              }
              final q = dailyQuestion();
              if (q == null) return;
              openProPage(context, DailyRhythmScreen(q: q));
            },
          ),
        );
      },
    );
  }
}

String _dailyShareText() {
  final p = Progress.i;
  final mark = p.dailyOk ? '✅' : '❌';
  return t('{0} günün ritmi {1} · seri: {2} 🔥 Sen de dene!', '{0} rhythm of the day {1} · streak: {2} 🔥 Try it too!', [Cfg.appName, mark, p.shownStreak]);
}

class DailyRhythmScreen extends StatefulWidget {
  const DailyRhythmScreen({super.key, required this.q});
  final Question q;

  @override
  State<DailyRhythmScreen> createState() => _DailyRhythmScreenState();
}

class _DailyRhythmScreenState extends State<DailyRhythmScreen> {
  int? _sel;
  bool _checked = false;

  static const _xpOk = 10;
  static const _xpTry = 2;

  Future<void> _check() async {
    if (_sel == null || _checked) return;
    final ok = _sel == widget.q.answer;
    setState(() => _checked = true);
    if (ok) {
      Audio.correct();
    } else {
      Audio.wrong();
    }
    Progress.i.recordAnswer(widget.q.tag, ok);
    await Progress.i.finishDaily(ok, ok ? _xpOk : _xpTry);
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.q;
    final ok = _sel == q.answer;
    return Scaffold(
      appBar: AppBar(title: Text(t('Günün ritmi', 'Rhythm of the day'), style: Txt.h3), backgroundColor: C.bg),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
          QuestionView(q: q, selected: _sel, reveal: _checked, onSelect: (i) => setState(() => _sel = i)),
          const SizedBox(height: 8),
          if (_checked) ...[
            Text(ok ? t('Doğru! +{0} XP', 'Correct! +{0} XP', [_xpOk]) : t('Bu sefer olmadı. +{0} XP', 'Not this time. +{0} XP', [_xpTry]), style: ts(20, 900, ok ? C.mintDark : C.heartDark)),
            const SizedBox(height: 6),
            RhythmNameText(q.explain, rhythmId: q.explanationRhythmId, style: Txt.bodySoft),
            const SizedBox(height: 16),
            PuffButton(color: C.grape, shadow: C.grapeDark, onTap: () => copyShare(context, _dailyShareText()), child: Text(t('SONUCU PAYLAŞ', 'SHARE RESULT'))),
            const SizedBox(height: 6),
            TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(t('BİTİR', 'DONE'), style: ts(15, 900, C.inkSoft, 1, .8))),
          ] else
            PuffButton(color: C.grape, shadow: C.grapeDark, onTap: _sel == null ? null : _check, child: Text(t('KONTROL ET', 'CHECK'))),
        ]),
      ),
    );
  }
}

// ───────────────────────────── Hata defteri ─────────────────────────────

/// Bugün tekrarı gelmiş ve öğrenilmiş ritimler.
List<String> reviewDueLearned() {
  final learned = learnedRhythms();
  return [for (final id in Progress.i.reviewDue) if (learned.contains(id) && rhythmById(id) != null) id];
}

Lesson reviewLesson(List<String> ids) => Lesson(
      id: 'p_review',
      title: 'Hata Defteri',
      titleEn: 'Mistake Review',
      kind: LessonKind.practice,
      icon: Icons.replay_rounded,
      rhythmIds: ids,
      count: min(10, max(4, ids.length * 2)),
    );

class ReviewDeckCard extends StatelessWidget {
  const ReviewDeckCard({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Progress.i,
      builder: (context, _) {
        if (Progress.i.review.isEmpty) return const SizedBox.shrink();
        final due = reviewDueLearned();
        final waiting = Progress.i.review.length;
        return Padding(
          padding: const EdgeInsets.only(bottom: Space.lg),
          child: FeatureCard(
            icon: Icons.replay_rounded,
            color: C.orangeDark,
            bg: const Color(0xFFFFE9D6),
            title: t('Hata Defteri', 'Mistake Review'),
            body: due.isEmpty
                ? t('Defterinde {0} ritim var. Tekrar günü geldiğinde burada alıştırma yapabilirsin.', 'In your notebook: {0}. They open here when they are due.', [waiting])
                : t('Bugün tekrar edebileceğin {0} ritim var.', 'Due for review today: {0}. Spaced review makes it stick.', [due.length]),
            trailing: due.isEmpty
                ? const Icon(Icons.schedule_rounded, color: C.inkSoft, size: 26)
                : Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: C.orange, borderRadius: BorderRadius.circular(12)),
                    child: Text('${due.length}', style: ts(16, 900, Colors.white, 1)),
                  ),
            onTap: () {
              if (!Progress.i.pro) {
                openPaywall(context, 'review');
                return;
              }
              if (due.isEmpty) {
                _snack(context, t('Bugün tekrar edilecek ritim yok. Yarın tekrar bak.', 'Nothing is due today. Check back tomorrow.'));
                return;
              }
              openProPage(context, LessonScreen(lesson: reviewLesson(due)));
            },
          ),
        );
      },
    );
  }
}

// ───────────────────────────── Seri kurtarma ─────────────────────────────

class StreakRepairBanner extends StatefulWidget {
  const StreakRepairBanner({super.key});

  @override
  State<StreakRepairBanner> createState() => _StreakRepairBannerState();
}

class _StreakRepairBannerState extends State<StreakRepairBanner> {
  bool _busy = false;

  Future<void> _repair() async {
    if (_busy) return;
    final p = Progress.i;
    if (p.pro || kIsWeb) {
      await p.repairStreak();
      Audio.celebrate();
      return;
    }
    setState(() => _busy = true);
    if (!Ads.i.rewardedReady) {
      Ads.i.loadRewarded();
      for (var i = 0; i < 25 && !Ads.i.rewardedReady; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
    }
    if (!mounted) return;
    if (!Ads.i.rewardedReady) {
      setState(() => _busy = false);
      _snack(context, t('Reklam şu an hazır değil, birazdan tekrar dene.', 'No ad is ready right now, try again in a moment.'));
      return;
    }
    final earned = await Ads.i.showRewarded();
    if (earned) {
      await p.repairStreak();
      Audio.celebrate();
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Progress.i,
      builder: (context, _) {
        final p = Progress.i;
        final s = p.repairableStreak;
        if (s == 0) return const SizedBox.shrink();
        final free = p.pro || kIsWeb;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFFFB36B), C.orange]),
              borderRadius: BorderRadius.circular(Corners.card),
              boxShadow: const [BoxShadow(color: C.orangeDark, offset: Offset(0, 4))],
            ),
            child: Row(children: [
              const Icon(Icons.local_fire_department_rounded, color: Colors.white, size: 38),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t('{0} günlük serin dün bozuldu', 'Your {0}-day streak broke yesterday', [s]), style: ts(16, 900, Colors.white, 1.2)),
                  const SizedBox(height: 2),
                  Text(
                    free ? t('Pro ile bugün ücretsiz kurtarabilirsin.', 'With Pro you can rescue it for free today.') : t('Kısa bir reklam izle, serini bugün kurtar.', 'Watch a short ad to rescue it today.'),
                    style: ts(13, 800, const Color(0xF2FFFFFF), 1.25),
                  ),
                ]),
              ),
              const SizedBox(width: 8),
              PuffButton(
                expand: false,
                height: 44,
                radius: 14,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                color: Colors.white,
                shadow: const Color(0xFFE0D2C8),
                onTap: _busy ? null : _repair,
                child: Text(t('KURTAR', 'RESCUE'), style: ts(15, 900, C.orangeDark, 1, .6)),
              ),
            ]),
          ),
        );
      },
    );
  }
}

// ───────────────────────────── Meydan okuma ─────────────────────────────

String challengeText(int score) => t(
      '{0} 60 saniye turunda {1} doğru yaptım. Beni geçebilir misin? 🫀',
      '60-second round on {0}: {1} correct. Can you beat me? 🫀',
      [Cfg.appName, score],
    );

// ───────────────────────────── Resüsitasyon protokolü ─────────────────────────────
// Veriler ve ülke tespiti: lib/protocols.dart

/// Açılışta ülke belirlenemediyse kullanıcıya bir kez sorar.
Future<void> askProtocolCountry(BuildContext context) async {
  if (!needsProtocolCountry) return;
  await Progress.i.setProtocolAsked();
  if (!context.mounted) return;
  await pickProtocolRegion(context, firstAsk: true);
}

/// Ülke (bölge) seçim penceresi. Seçilirse kaydeder ve true döner.
Future<bool> pickProtocolRegion(BuildContext context, {bool firstAsk = false}) async {
  final id = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _RegionSheet(firstAsk: firstAsk),
  );
  if (id == null) return false;
  await Progress.i.setProtocol(id);
  return true;
}

class _RegionSheet extends StatelessWidget {
  const _RegionSheet({required this.firstAsk});
  final bool firstAsk;

  @override
  Widget build(BuildContext context) {
    final cur = currentProtocolRegion?.id;
    return Container(
      height: MediaQuery.of(context).size.height * .86,
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(Corners.pill))),
      child: ListView(padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.xl), children: [
        const SizedBox(height: 12),
        Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: C.line, borderRadius: BorderRadius.circular(3)))),
        Padding(
          padding: const EdgeInsets.only(top: Space.md, bottom: Space.xs),
          child: Row(children: [
            const Icon(Icons.public_rounded, color: C.heart, size: 26),
            const SizedBox(width: 8),
            Expanded(child: Text(t('Hangi ülkedesin?', 'Which country are you in?'), style: Txt.h2)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: Space.sm + Space.xs),
          child: Text(
            firstAsk
                ? t('Ülkeni belirleyemedik. Çalıştığın ülkeyi seçerek ilgili kılavuzu görebilirsin. Seçimini daha sonra Profil’den değiştirebilirsin.',
                    'We couldn’t detect your country. The timing and doses of cardiac arrest drugs follow your country’s guideline; you can change this later in Profile.')
                : t('Kalp durması ilaçlarının zamanı ve dozları ülkenin kılavuzuna göre değişir.', 'The timing and doses of cardiac arrest drugs follow your country’s guideline.'),
            style: Txt.bodySoft,
          ),
        ),
        for (final r in kProtocolRegions.where((r) => !r.isManual)) ...[
          _regionChoice(context, r, r.name, cur),
          const SizedBox(height: 8),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(2, Space.md, 2, Space.sm),
          child: Text(t('Ülken listede yok mu? Kılavuzunu kendin seç', 'Country not listed? Choose your guideline'), style: Txt.h3),
        ),
        for (final r in kProtocolRegions.where((r) => r.isManual)) ...[
          _regionChoice(context, r, guidelineFullName(r.guideline!), cur),
          const SizedBox(height: 8),
        ],
      ]),
    );
  }

  Widget _regionChoice(BuildContext context, ProtocolRegion r, String label, String? cur) {
    final source = r.displaySource;
    return Row(
      key: ValueKey('protocol-region-${r.id}'),
      children: [
        Expanded(
          child: _Choice(
            state: r.id == cur ? 2 : 0,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            onTap: () {
              Audio.tap();
              Navigator.of(context).pop(r.id);
            },
            child: Row(children: [
              RegionFlags(r.id),
              const SizedBox(width: 12),
              Expanded(child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 4,
                children: [
                  Text(label, style: ts(15, 800, C.ink, 1.25)),
                  if (r.guideline case final g?) _GuidelineTag(g, active: r.id == cur),
                ],
              )),
            ]),
          ),
        ),
        if (source != null)
          IconButton(
            tooltip: source.title,
            onPressed: () => openLink(source.url),
            icon: const Icon(Icons.open_in_new_rounded),
          ),
      ],
    );
  }
}

/// Bölgenin bayrakları (bir ya da iki), sabit genişlikte: liste satırlarındaki adlar hizalı kalır.
class RegionFlags extends StatelessWidget {
  const RegionFlags(this.regionId, {super.key, this.size = 22});
  final String regionId;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size * 2.5,
        height: size * 1.3,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(protocolRegionFlags(regionId).map(flagEmoji).join(' '), style: TextStyle(fontSize: size, height: 1.1)),
        ),
      );
}

class _GuidelineTag extends StatelessWidget {
  const _GuidelineTag(this.guideline, {this.active = false});
  final String guideline;
  final bool active;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minWidth: 64),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: active ? C.mint : C.line, borderRadius: BorderRadius.circular(8)),
        child: Text(guidelineName(guideline), textAlign: TextAlign.center, style: ts(12, 900, active ? Colors.white : C.inkSoft, 1)),
      );
}

class ProtocolScreen extends StatelessWidget {
  const ProtocolScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t('Resüsitasyon protokolü', 'Resuscitation protocol'), style: Txt.h3), backgroundColor: C.bg),
      body: AnimatedBuilder(
        animation: Progress.i,
        builder: (context, _) {
          final region = currentProtocolRegion;
          final cur = currentProtocol;
          // Etkin kılavuz en üstte, diğerleri karşılaştırma için altında.
          final order = [if (cur != null) cur, ...kGuidelines.where((g) => g != cur)];
          return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 28), children: [
            if (cur == null) Text(localProtocolNotice, style: Txt.bodySoft) else Text(
              t('Kalp durması ilaçlarının zamanı ve bazı dozlar ülkenin izlediği kılavuza göre değişir. Çalıştığın ülkeyi seç: kılavuzun burada ve vaka alıştırmalarında öne çıkar. Dersler AHA ve ERC’yi gösterir.',
                  'The timing of cardiac arrest drugs and some doses depend on the guideline your country follows. Pick the country you work in: your guideline is highlighted here and in case drills. Lessons show AHA and ERC.'),
              style: Txt.bodySoft,
            ),
            const SizedBox(height: 14),
            _Choice(
              state: 2,
              onTap: () => pickProtocolRegion(context),
              child: Row(children: [
                if (region == null) const Icon(Icons.public_rounded, color: C.mintDark, size: 26) else RegionFlags(region.id, size: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(region?.name ?? t('Ülke seçilmedi', 'No country selected'), style: ts(15, 900, C.ink, 1.25)),
                    const SizedBox(height: 2),
                    if (cur != null) Text(t('Kılavuz: {0}', 'Guideline: {0}', [guidelineName(cur)]), style: ts(13, 700, C.inkSoft, 1.3)),
                  ]),
                ),
                Flexible(child: Text(t('DEĞİŞTİR', 'CHANGE'), style: ts(13, 900, C.mintDark, 1))),
              ]),
            ),
            const SizedBox(height: 18),
            if (region?.displaySource case final source?)
              TextButton.icon(
                onPressed: () => openLink(source.url),
                icon: const Icon(Icons.open_in_new_rounded),
                label: Text(source.title),
              ),
            if (cur != null) for (final r in kProtocolRows) ...[
              Panel(
                raised: false,
                radius: Corners.card,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(r.topic, style: Txt.h3),
                  for (final g in order)
                    if (g == cur || r.values[g] != null) ...[
                      const SizedBox(height: 6),
                      _protoLine(g, r.values[g] ?? protocolMissing(g), g == cur),
                    ],
                ]),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 6),
            Text(kClinicNote, style: ts(12.5, 700, C.inkSoft, 1.4), textAlign: TextAlign.center),
          ]);
        },
      ),
    );
  }

  Widget _protoLine(String guideline, String text, bool active) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _GuidelineTag(guideline, active: active),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: ts(15, active ? 800 : 700, active ? C.ink : C.inkSoft, 1.35))),
      ]);
}

// ───────────────────────────── Pro araçları (alıştırma sekmesi) ─────────────────────────────

/// Seçili dilde vaka antrenmanı içeriği var mı?
bool get caseSimAvailable => hasCaseLessons(Lang.i.code);

/// Sınav için en az bu kadar öğrenilmiş ritim gerekir.
const kExamMinRhythms = 4;

class ProToolsSection extends StatelessWidget {
  const ProToolsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Progress.i,
      builder: (context, _) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (caseSimAvailable) ...[
          FeatureCard(
            icon: Icons.monitor_heart_rounded,
            pro: true,
            title: t('Vaka Alıştırmaları', 'Case Drills'),
            body: t('Kalp durması, taşikardi ve blok vakalarında monitörü izle ve bir sonraki adıma karar ver.', 'The monitor changes and you make the call: cardiac arrest, tachycardia and block cases.'),
            onTap: () => openProPage(context, const CaseListScreen()),
          ),
          const SizedBox(height: 14),
        ],
        FeatureCard(
          icon: Icons.assignment_turned_in_rounded,
          pro: true,
          color: C.skyDark,
          bg: C.skyBg,
          title: t('Sınav Modu', 'Exam Mode'),
          body: t('12 dakikada 20 soruyu ipucu kullanmadan yanıtla. Geçmek için en az %80 doğru cevap vermelisin.', '20 questions, 12 minutes, no hints. Pass with 80%.'),
          onTap: () {
            if (Progress.i.pro && _learnedIdentifiable().length < kExamMinRhythms) {
              _snack(context, t('Sınav {0} ritim dersinden sonra açılır.', 'The exam opens after {0} rhythm lessons.', [kExamMinRhythms]));
              return;
            }
            openProPage(context, const ExamScreen());
          },
        ),
        const SizedBox(height: 14),
        FeatureCard(
          icon: Icons.style_rounded,
          pro: true,
          color: C.tealDark,
          bg: const Color(0xFFDDF6F4),
          title: t('Cep Kartı', 'Pocket Card'),
          body: t('Öğrendiğin ritimlerin hızını, düzenini, P dalgasını, PR aralığını, QRS kompleksini ve ayırt edici özelliklerini bir arada gör.', 'Rate, regularity, P, PR, QRS and the key point of every rhythm you learned, on one screen.'),
          onTap: () => openProPage(context, const PocketCardScreen()),
        ),
        const SizedBox(height: 14),
      ]),
    );
  }
}

// ───────────────────────────── Sınav modu ─────────────────────────────

class ExamScreen extends StatefulWidget {
  const ExamScreen({super.key});

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  static const _count = 20;
  static const _seconds = 12 * 60;
  static const _passPercent = 80;

  late final List<Question> _qs;
  late final List<int?> _answers;
  int _i = 0;
  int _left = _seconds;
  Timer? _timer;
  bool _done = false;
  int _correct = 0;
  int _xp = 0;

  @override
  void initState() {
    super.initState();
    final pool = _learnedIdentifiable();
    _qs = pool.length < 2 ? const <Question>[] : QuizBuilder(pool).mix(pool, _count);
    _answers = List<int?>.filled(_qs.length, null);
    Audio.duck(true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _done) return;
      setState(() => _left--);
      if (_left <= 0) _finish();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    Audio.duck(false);
    super.dispose();
  }

  Future<void> _finish() async {
    if (_done) return;
    _timer?.cancel();
    var correct = 0;
    for (var k = 0; k < _qs.length; k++) {
      final ok = _answers[k] == _qs[k].answer;
      if (ok) correct++;
      if (_answers[k] != null) Progress.i.recordAnswer(_qs[k].tag, ok);
    }
    final xp = correct * 2 + (_percent(correct) >= _passPercent ? 20 : 0);
    setState(() {
      _done = true;
      _correct = correct;
      _xp = xp;
    });
    if (_percent(correct) >= _passPercent) {
      Audio.complete();
    } else {
      Audio.fail();
    }
    await Progress.i.finishLesson('exam', 0, xp, record: false);
  }

  int _percent(int correct) => _qs.isEmpty ? 0 : (correct * 100 / _qs.length).round();

  void _next() {
    if (_i + 1 >= _qs.length) {
      _finish();
      return;
    }
    Audio.tap();
    setState(() => _i++);
  }

  String get _clock => '${(_left ~/ 60).toString().padLeft(2, '0')}:${(_left % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    if (_qs.isEmpty) {
      return Scaffold(appBar: AppBar(backgroundColor: C.bg), body: Center(child: Text(t('Sınav için yeterli ritim yok.', 'Not enough rhythms for an exam yet.'), style: Txt.body)));
    }
    return Scaffold(
      appBar: AppBar(
        backgroundColor: C.bg,
        title: Text(t('Sınav Modu', 'Exam Mode'), style: Txt.h3),
        actions: [
          if (!_done)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.timer_rounded, color: _left < 60 ? C.heart : C.inkSoft, size: 20),
                  const SizedBox(width: 4),
                  Text(_clock, style: ts(17, 900, _left < 60 ? C.heart : C.ink, 1)),
                ]),
              ),
            ),
        ],
      ),
      body: SafeArea(child: _done ? _result() : _question()),
    );
  }

  Widget _question() {
    final q = _qs[_i];
    return Column(children: [
      LinearProgressIndicator(value: (_i + 1) / _qs.length, color: C.sky, backgroundColor: C.line, minHeight: 6),
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 14, 20, 20), children: [
          Text(t('Soru {0} / {1}', 'Question {0} of {1}', [_i + 1, _qs.length]), style: Txt.small),
          const SizedBox(height: 8),
          QuestionView(key: ValueKey('exam$_i'), q: q, selected: _answers[_i], onSelect: (v) => setState(() => _answers[_i] = v)),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: PuffButton(
          color: C.sky,
          shadow: C.skyDark,
          onTap: _answers[_i] == null ? null : _next,
          child: Text(_i + 1 >= _qs.length ? t('SINAVI BİTİR', 'FINISH EXAM') : t('SONRAKİ', 'NEXT')),
        ),
      ),
    ]);
  }

  Widget _result() {
    final pct = _percent(_correct);
    final pass = pct >= _passPercent;
    final missed = <String>{
      for (var k = 0; k < _qs.length; k++)
        if (_answers[k] != _qs[k].answer && _qs[k].tag != null) _qs[k].tag!,
    }.map(rhythmById).whereType<Rhythm>().toList();
    return ListView(padding: const EdgeInsets.fromLTRB(24, 10, 24, 24), children: [
      // ListView çocuğu tam genişlik alır; Center olmadan maskot ekran genişliğinde çizilir.
      Center(child: Sticker(pass ? 'm_party' : 'm_sad', size: 160, float: true)),
      const SizedBox(height: 8),
      Text(pass ? t('Geçtin!', 'You passed!') : t('Bu sefer geçemedin', 'Not a pass this time'), style: Txt.h1, textAlign: TextAlign.center),
      const SizedBox(height: 6),
      Text(t('{0} / {1} doğru · %{2} · +{3} XP', '{0} of {1} correct · {2}% · +{3} XP', [_correct, _qs.length, pct, _xp]), style: Txt.bodySoft, textAlign: TextAlign.center),
      const SizedBox(height: 18),
      if (missed.isNotEmpty) ...[
        Text(t('Hata defterine eklenenler', 'Added to your mistake review'), style: Txt.h3),
        const SizedBox(height: 8),
        for (final r in missed)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(children: [
              const Icon(Icons.replay_rounded, color: C.orangeDark, size: 20),
              const SizedBox(width: 8),
              Expanded(child: RhythmNameText.rhythm(r, style: ts(15, 800, C.ink, 1.25))),
            ]),
          ),
        const SizedBox(height: 14),
      ],
      PuffButton(color: C.sky, shadow: C.skyDark, onTap: () => Navigator.of(context).pop(), child: Text(t('BİTİR', 'DONE'))),
    ]);
  }
}

// ───────────────────────────── Cep kartı ─────────────────────────────

class PocketCardScreen extends StatelessWidget {
  const PocketCardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final learned = learnedRhythms();
    final all = learned.isEmpty ? kRhythms : kRhythms.where((r) => learned.contains(r.id)).toList();
    return Scaffold(
      appBar: AppBar(title: Text(t('Cep Kartı', 'Pocket Card'), style: Txt.h3), backgroundColor: C.bg),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        itemCount: all.length + 1,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          if (i == all.length) return Text(kClinicNote, style: ts(12.5, 700, C.inkSoft, 1.4), textAlign: TextAlign.center);
          final r = all[i];
          final color = switch (r.danger) { Danger.critical => C.heart, Danger.watch => C.orange, Danger.safe => C.mint };
          return Panel(
            raised: false,
            radius: Corners.card,
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(width: 10, height: 10, margin: const EdgeInsets.only(top: 6), decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                const SizedBox(width: 8),
                Expanded(child: RhythmNameText.rhythm(r, style: Txt.h3)),
                if (isShockable(r.id)) const Icon(Icons.electric_bolt_rounded, color: C.sunDark, size: 22),
              ]),
              const SizedBox(height: 8),
              _row(t('Hız', 'Rate'), r.rate),
              _row(t('Düzen', 'Regularity'), r.regular),
              _row(t('P dalgası', 'P wave'), r.pWave),
              _row(t('PR aralığı', 'PR interval'), r.pr),
              _row(t('QRS genişliği', 'QRS width'), r.qrs),
              if (r.field != null) ...[
                const SizedBox(height: 6),
                Text(r.field!.key, style: ts(14, 800, C.ink, 1.35)),
              ],
            ]),
          );
        },
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 3),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 104, child: Text(label, style: ts(13, 900, C.inkSoft, 1.3))),
          Expanded(child: Text(value, style: ts(13.5, 700, C.ink, 1.3))),
        ]),
      );
}

// ───────────────────────────── Vaka antrenmanları ─────────────────────────────

class CaseStage {
  const CaseStage({required this.stripId, required this.status, required this.question, required this.options, required this.explain, this.protocolNote = false});
  final String stripId;
  final String status, question, explain;

  /// İlk seçenek doğrudur; ekranda karıştırılır.
  final List<String> options;

  /// Açıklamanın altında seçili resüsitasyon protokolüne göre ilaç zamanlaması gösterilir.
  final bool protocolNote;
}

class CaseStudy {
  const CaseStudy(this.id, this.title, this.subtitle, this.icon, this.stages);
  final String id, title, subtitle;
  final IconData icon;
  final List<CaseStage> stages;
}

const trCasePrep = {
  'arrest': [
    'Önce hastaya bak. Nabız yoksa sıradaki kararı ritim belirler. Ventriküler fibrilasyonda cihazın şoku eşleştirebileceği bir R dalgası yok. Bu yüzden defibrilasyon uygulanır ve hemen iki dakika CPR’a dönülür.',
    'İki dakika geçince ritim yeniden değerlendirilir. İlk şok işe yaramadıysa hâlâ şok gerektiren bir ritim görüyor olabilirsin. Ekip damar yolunu veya kemik içi erişimi CPR sürerken hazırlayabilir.',
    'Şoklara rağmen ritim sürüyorsa ekip ritmi düzeltmeye yardımcı bir ilaç, yani antiaritmik düşünebilir. Bu durumda amiodaron ya da lidokain seçenekler arasındadır. İlaç, şokun ve CPR’ın yerini tutmaz.',
    'Bir QRS gördüğünde karıncıkların uyarıldığını biliyorsun. Peki kan da pompalanıyor mu? Organize ritim geri geldiğinde ekip nabzı en fazla 10 saniyede kontrol eder.',
    'Nabız geri dönünce solunumu, kandaki oksijen düzeyini ve tansiyonu yeniden değerlendir. Şimdi kalbin neden durduğunu da araştırmak gerekiyor. Kalbe farklı açılardan bakan 12 derivasyonlu EKG burada işe yarar.',
  ],
  'tachy': [
    'Hız tek başına acil şok kararı verdirmiyor. Düzenli ve dar QRS’li taşikardide dolaşım yeterliyse önce vagal manevra denenebilir. Modifiye Valsalva, AV düğümünden iletimi kısa süreliğine yavaşlatan bir örnek.',
    'Manevradan sonra iki şeyi yeniden kontrol et. Ritim sürüyor mu? Hasta hâlâ stabil mi? İkisine de evet diyorsan uygun hastada ekip AV düğümünden iletimi kısa süreliğine durduran adenozini değerlendirebilir.',
    'Önceki tansiyonla şimdikini karşılaştır. Nabız varken bu düzenli taşikardi dolaşımı bozuyorsa ekip şoku R dalgasına denk getirir. Buna senkronize kardiyoversiyon denir.',
    'Atak bitince hastanın tansiyonunu ve ritmini tekrar kontrol et. Yeni bir atağı fark etmek için izlem, nedenini araştırmak için 12 derivasyonlu EKG ve uzman değerlendirmesi gerekir.',
  ],
  'block': [
    'P’leri ve QRS’leri ayrı ayrı izle. Birbirinden bağımsız ilerliyorlarsa tam blok olabilir. Karıncıklar dolaşımı sürdüremeyecek kadar yavaşsa ekip ciltteki pedler aracılığıyla geçici pil desteği vermeye hazırlanır.',
    'Her pil uyarısından sonra QRS gelmesi elektriksel yanıtı gösterir. Bir de her uyarıyla aynı anda kasıkta nabız alınıyor mu ve tansiyon ölçülebiliyor mu diye bak. Kasıktaki nabza femoral nabız denir.',
    'Pil uyarıları göğüs kaslarını da kasabilir. Bilinci açık bir hastada bu ağrılı olabilir. Dolaşım desteği sürerken ekip ağrıyı gidermeyi ve kardiyolojiyle uzun vadeli tedaviyi planlar.',
  ],
  'nonshock': [
    'Düz çizgi gördüğünde bağlantıları ve başka bir derivasyonu kontrol et. Asistolide şok uygulanmaz. Ekip CPR’ı sürdürür ve mümkün olduğunca erken adrenalin verir.',
    'Monitör değişti. Hastanın nabzı da geri döndü mü? Organize elektriksel etkinliğe rağmen nabız yoksa CPR sürer. Ekip oksijen eksikliği, kan kaybı gibi düzeltilebilecek nedenleri araştırır.',
    'Böbrekler kandaki fazla potasyumu uzaklaştırır. Diyaliz aksadığında potasyum birikebilir. Yüksek potasyuma hiperkalemi, düşük potasyuma hipokalemi denir. 6,5 mmol/L ve üzeri ağır yüksekliktir.',
  ],
  'torsades': [
    'Şeritte geniş komplekslerin yönü ve boyu değişiyor. Devam eden bu ritimde şoku R dalgasıyla güvenle eşleştirmek mümkün olmaz. Nabız da yoksa ekip defibrilasyon ve CPR uygular.',
    'Şimdi atakların kendiliğinden bitip bitmediğine dikkat et. Uzun QT ile birlikte tekrarlayan torsades ataklarında ekip yeni atakları önlemek için magnezyum sülfat düşünebilir.',
    'QTc, kalp hızına göre düzeltilmiş QT süresidir. Bazı ilaçlar bu süreyi uzatır. Kusmayla potasyum ve magnezyum kaybı da riski artırır. Yeni bir atağı önlemek için ikisini de hesaba kat.',
  ],
  'stableVt': [
    'Kalp krizi öyküsü, hızlı ve düzenli geniş QRS’ler ventriküler taşikardiyi düşündürür. Hasta stabilken ekip 12 derivasyonlu EKG çekip uzman desteği isteyebilir. Dolaşım bozulursa zaman kaybetmemek için defibrilatör hazır tutulur.',
    'Bu hastanın nabzı var ve dolaşımı yeterli. Uzman amiodaron seçerse ilaç damar yolundan belli bir süreye yayılarak verilir. Buna infüzyon denir. Bu sırada tansiyon yakından izlenir.',
    'Başlangıçtaki tansiyonu hatırla. Nabız devam etse bile tek biçimli taşikardi dolaşımı bozuyorsa ekip ilacın bitmesini beklemeden şoku R dalgasına denk getirir.',
  ],
  'rapidAf': [
    'Çarpıntının başladığı anla ritmin değiştiği an farklı olabilir. Başlangıç belirsizse ve hasta stabilse ekip hızı kontrol eder ve pıhtıya bağlı inme riskini değerlendirir. Pıhtı oluşumunu azaltan ilaçlara antikoagülan denir.',
    'Ejeksiyon fraksiyonu, karıncığın her kasılmada içindeki kanın ne kadarını dışarı attığını gösterir. %20 çok düşük bir değer. Hızı yavaşlatan bazı ilaçlar, özellikle diltiazem ve verapamil, kasılmayı daha da zayıflatabilir.',
    'Tansiyon ve solunum önceki adıma göre nasıl değişti? Hızlı ritim dolaşımı bozduğunda öncelik değişir. Nabız varsa bu ritimde ekip acil senkronize kardiyoversiyon uygular.',
  ],
};

List<CaseStudy> get kCases => [
      CaseStudy('arrest', t('Alışveriş merkezinde yığılan adam', 'Collapse at the shopping mall'), t('Kalp durması, şoklar ve dolaşımın geri dönüşü', 'Cardiac arrest, shocks and return of circulation'), Icons.electric_bolt_rounded, [
        CaseStage(
          stripId: 'vf',
          status: t('55 yaşında erkek yere yığılıyor. Yanıtsız, normal solunumu yok, nabız alınamıyor. CPR başladı, pedler takıldı.', 'A 55-year-old man collapses. He is unresponsive, not breathing normally and has no pulse. CPR has started and the pads are on.'),
          question: t('Bu ritimde hangi müdahale önceliklidir?', 'The monitor shows this rhythm. What is your first move?'),
          options: [
            t('Asenkron şok (SYNC kapalı), hemen ardından 2 dakika CPR', 'Unsynchronized shock (SYNC off), then 2 minutes of CPR right away'),
            t('Senkronize kardiyoversiyon (SYNC açık)', 'Synchronized cardioversion (SYNC on)'),
            t('Önce damar yolu aç ve adrenalin ver, sonra şok', 'Get IV access and give epinephrine first, then shock'),
            t('Şok vermeden iki dakika daha CPR yap', 'Continue CPR for two more minutes without a shock'),
          ],
          explain: t('Bu ventriküler fibrilasyon: şoklanabilir. Gecikmeden defibrilasyon yapılır, şoktan sonra nabzı kontrol etmeden 2 dakika CPR sürer. Ventriküler fibrilasyonda cihaz R dalgası bulamadığı için SYNC kapalıdır.',
              'This is ventricular fibrillation: shockable. Defibrillate without delay, then continue CPR for 2 minutes without a pulse check. SYNC stays off because the device cannot find an R wave in ventricular fibrillation.'),
        ),
        CaseStage(
          stripId: 'vf',
          status: t('2 dakikalık CPR bitti. Ritim kontrolünde ventriküler fibrilasyon sürüyor.', 'Two minutes of CPR are done. The rhythm check still shows ventricular fibrillation.'),
          question: t('Bu bulgulara göre sıradaki müdahale ne olmalıdır?', 'Based on these findings, what is the next step?'),
          options: [
            t('İkinci şoku ver ve hemen CPR’a dön. Bu sırada damar yolu veya kemik içi erişim sağla', 'Give the 2nd shock and resume CPR at once; meanwhile get IV or IO access'),
            t('Şok vermeden CPR’a devam et', 'Continue CPR without a shock'),
            t('SYNC’i aç ve şoku tekrarla', 'Turn SYNC on and repeat the shock'),
            t('Şoku erteleyip adenozin ver', 'Delay the shock and give adenosine'),
          ],
          explain: t('Ritim hâlâ şoklanabilir: her ritim kontrolünde şok, ardından hemen 2 dakika CPR. Göğüs basısına verilen aralar mümkün olduğunca kısa tutulur.',
              'The rhythm is still shockable: shock at each rhythm check, then 2 minutes of CPR at once. Keep pauses in compressions as short as possible.'),
          protocolNote: true,
        ),
        CaseStage(
          stripId: 'vf',
          status: t('Üçüncü şoktan sonra CPR sürüyor. Ventriküler fibrilasyon devam ediyor.', 'The 3rd shock has been given and CPR continues. Ventricular fibrillation persists.'),
          question: t('Şoka dirençli ventriküler fibrilasyonda hangi antiaritmik düşünülebilir?', 'Which antiarrhythmic can be considered for shock-refractory ventricular fibrillation?'),
          options: [
            t('Amiodaron veya lidokain', 'Amiodarone or lidocaine'),
            t('Atropin', 'Atropine'),
            t('Adenozin', 'Adenosine'),
            t('Verapamil', 'Verapamil'),
          ],
          explain: t('Şoka dirençli ventriküler fibrilasyonda amiodaron 300 mg ya da lidokain devreye girer. Seçtiğin ülkenin kılavuzuna göre kesin zamanlama ve tekrar dozu aşağıdaki notta.',
              'For shock-refractory ventricular fibrillation, amiodarone 300 mg or lidocaine comes into play. Check the protocol note below for the exact timing and repeat dose in your region.'),
          protocolNote: true,
        ),
        CaseStage(
          stripId: 'nsr',
          status: t('2 dakika sonraki ritim kontrolünde monitörde düzenli, dar QRS’li bir ritim görünüyor.', 'At the next rhythm check the monitor shows a regular, narrow-complex rhythm.'),
          question: t('Dolaşımın geri dönüp dönmediğini nasıl kontrol edersin?', 'What do you do?'),
          options: [
            t('Nabzı kontrol et (en fazla 10 saniye)', 'Check for a pulse (no more than 10 seconds)'),
            t('Ritim düzeldi, CPR’ı bırakıp izle', 'The rhythm is fixed, stop CPR and watch'),
            t('Bir şok daha ver', 'Give one more shock'),
            t('Senkronize kardiyoversiyon yap', 'Perform synchronized cardioversion'),
          ],
          explain: t('Düzenli bir ritim nabız olduğunu kanıtlamaz. Nabız yoksa bu nabızsız elektriksel aktivitedir: şok verilmez, CPR ve adrenalinle devam edilir.',
              'An organized rhythm does not prove a pulse. Without a pulse this is pulseless electrical activity: no shock, continue CPR and epinephrine.'),
        ),
        CaseStage(
          stripId: 'nsr',
          status: t('Belirgin nabız var. Kan basıncı 96/60, oksijen satürasyonu %90.', 'There is a clear pulse. Blood pressure is 96/60 and oxygen saturation is 90%.'),
          question: t('Dolaşım geri döndükten sonra hastaya nasıl yaklaşılmalıdır?', 'Circulation is back. What is the next priority?'),
          options: [
            t('Hava yolunu, solunumu ve dolaşımı değerlendir, oksijeni ayarla, 12 derivasyonlu EKG çek ve nedeni araştır', 'ABCDE assessment, titrate oxygen, record a 12-lead ECG, look for the cause'),
            t('Hemen bir doz daha adrenalin ver', 'Give another 1 mg of epinephrine right away'),
            t('Amiodaronu tekrarla', 'Repeat amiodarone 300 mg'),
            t('CPR’a 2 dakika daha devam et', 'Continue CPR for 2 more minutes'),
          ],
          explain: t('Dolaşım geri dönünce kalp durması ilaçları kesilir. Normal satürasyon hedeflenir (aşırı oksijenden kaçınılır), kan basıncı desteklenir, 12 derivasyonlu EKG ile koroner tıkanıklık aranır.',
              'Once circulation returns, arrest drugs stop. Aim for normal oxygen saturation without excess oxygen, support blood pressure and look for coronary occlusion on a 12-lead ECG.'),
        ),
      ]),
      CaseStudy('tachy', t('Ani başlayan çarpıntı', 'Sudden palpitations'), t('Stabil ve instabil hastada dar QRS’li taşikardi', 'Stable and unstable narrow-complex tachycardia'), Icons.speed_rounded, [
        CaseStage(
          stripId: 'svt',
          status: t('28 yaşında kadın, ani başlayan çarpıntı. Bilinci açık, kan basıncı 118/76, göğüs ağrısı yok. Nabız dakikada 190, düzenli.', 'A 28-year-old woman with sudden palpitations. She is alert, blood pressure 118/76, no chest pain. Heart rate 190 per minute and regular.'),
          question: t('Hastanın dolaşımı şu an yeterli. Önce hangi yöntemi denersin?', 'She is stable. What do you try first?'),
          options: [
            t('Modifiye Valsalva manevrası', 'Modified Valsalva maneuver'),
            t('Senkronize kardiyoversiyon', 'Synchronized cardioversion'),
            t('Asenkron şok', 'Unsynchronized shock'),
            t('Atropin', 'Atropine 1 mg'),
          ],
          explain: t('Stabil hastada düzenli, dar QRS’li taşikardide önce vagal manevra denenir. Modifiye Valsalva: yarı oturur pozisyonda 15 saniye üfle, sonra hemen sırtüstü yatır ve bacakları kaldır.',
              'For a stable, regular, narrow-complex tachycardia, try a vagal maneuver first. Modified Valsalva: strain for 15 seconds semi-recumbent, then lie flat at once with the legs raised.'),
        ),
        CaseStage(
          stripId: 'svt',
          status: t('Valsalva işe yaramadı. Ritim sürüyor, hastanın durumu hâlâ stabil.', 'Valsalva did not work. The rhythm continues and she is still stable.'),
          question: t('Manevraya rağmen ritim değişmedi. Sıradaki seçenek hangisi?', 'Next step?'),
          options: [
            t('Damar yolundan adenozin', 'Adenosine 6 mg rapid IV push with an immediate flush; 12 mg if needed'),
            t('Damar yolundan amiodaron', 'Amiodarone 300 mg rapid push'),
            t('Adrenalin', 'Epinephrine 1 mg'),
            t('Hemen asenkron şok', 'Immediate unsynchronized shock'),
          ],
          explain: t('Adenozin geniş bir damardan hızla verilir, ardından damar yolu serum fizyolojikle yıkanır. Birkaç saniyelik duraklama ve göğüste sıkışma hissi beklenen etkilerdir; hastayı önceden uyar.',
              'Give adenosine fast through a large vein and flush it in. A pause of a few seconds and chest tightness are expected; warn the patient beforehand.'),
        ),
        CaseStage(
          stripId: 'svt',
          status: t('Bu sırada hasta terliyor, kan basıncı 74/40 ve bilinci bulanıklaşıyor.', 'Meanwhile she becomes sweaty, blood pressure drops to 74/40 and she grows confused.'),
          question: t('Taşikardiye bağlı bu kötüleşmede hangi müdahale önceliklidir?', 'What do you do now?'),
          options: [
            t('Senkronize kardiyoversiyon (SYNC açık), mümkünse sedasyonla', 'Synchronized cardioversion (SYNC on), with sedation if possible'),
            t('Asenkron şok (SYNC kapalı)', 'Unsynchronized shock (SYNC off)'),
            t('Sadece sıvı verip izle', 'Give fluids only and observe'),
            t('Adenozinin etkisini 10 dakika bekle', 'Wait 10 minutes for adenosine to work'),
          ],
          explain: t('Bu düzenli, dar QRS’li taşikardi dolaşımı bozduğu için senkronize kardiyoversiyon uygulanır. SYNC kapalı şok T dalgasına denk gelip ventriküler fibrilasyon tetikleyebilir.',
              'An unstable tachycardia with a pulse needs synchronized cardioversion. A shock with SYNC off can land on the T wave and trigger ventricular fibrillation.'),
        ),
        CaseStage(
          stripId: 'nsr',
          status: t('Şoktan sonra monitörde sinüs ritmi var, kan basıncı 112/70.', 'After the shock the monitor shows sinus rhythm and blood pressure is 112/70.'),
          question: t('Sinüs ritmi sağlandıktan sonra ne yapılmalıdır?', 'Then?'),
          options: [
            t('12 derivasyonlu EKG çek, izle ve uzman değerlendirmesi iste', 'Record a 12-lead ECG, monitor and arrange specialist review'),
            t('Bir şok daha ver', 'Give one more shock'),
            t('Adenozin ver', 'Give adenosine 12 mg'),
            t('CPR başlat', 'Start CPR'),
          ],
          explain: t('Ritim döndükten sonra 12 derivasyonlu EKG ile altta yatan neden (ör. ön uyarılma) aranır ve hasta izlenir.',
              'Once the rhythm converts, a 12-lead ECG looks for an underlying cause such as pre-excitation, and the patient stays monitored.'),
        ),
      ]),
      CaseStudy('block', t('İki kez bayılan hasta', 'Two fainting spells'), t('Kararsız bradikardi ve kalp pili', 'Unstable bradycardia and pacing'), Icons.link_off_rounded, [
        CaseStage(
          stripId: 'av3',
          status: t('72 yaşında erkek, bugün iki kez bayılmış. Nabız dakikada 34, kan basıncı 78/44, soğuk ve terli.', 'A 72-year-old man fainted twice today. Heart rate 34 per minute, blood pressure 78/44, cold and sweaty.'),
          question: t('Bu hastada hangi tedavi için gecikmeden hazırlık yapılmalıdır?', 'What is the rhythm and your priority?'),
          options: [
            t('Cilt üzerinden geçici kalp pili uygulaması', 'Complete AV block, unstable: prepare transcutaneous pacing and do not let atropine delay it'),
            t('Müdahale etmeden izlem', 'First-degree AV block: just observe'),
            t('Asenkron şok ver', 'Give an unsynchronized shock'),
            t('Adenozin ver', 'Give adenosine 6 mg'),
          ],
          explain: t('P dalgaları ve QRS’ler birbirinden bağımsız: tam AV blok. Atropin denenebilir ama geniş QRS’li blokta çoğu zaman etkisizdir; pacing ya da adrenalin infüzyonu gerekir.',
              'P waves and QRS complexes are independent: complete AV block. Atropine may be tried but often fails in a wide-complex block; pacing or an epinephrine infusion is needed.'),
          protocolNote: true,
        ),
        CaseStage(
          stripId: 'paced',
          status: t('Cilt üzerinden geçici kalp pili uygulaması başladı. Her uyarı çizgisinin ardından geniş bir QRS görünüyor.', 'Transcutaneous pacing has started. A wide QRS follows every pacing spike.'),
          question: t('Pil uyarılarının etkili bir dolaşım sağladığını nasıl doğrularsın?', 'How do you confirm real capture?'),
          options: [
            t('Uyarılarla eş zamanlı femoral nabız ve kan basıncı olup olmadığını kontrol ederim', 'Also feel the femoral pulse: electrical capture must come with a pulse'),
            t('Yalnızca uyarı çizgilerini sayarım', 'Seeing pacing spikes on the monitor is enough'),
            t('Pili kapatıp hastanın kendi ritmini incelerim', 'Switch pacing off and look at the underlying rhythm'),
            t('Göğüs kaslarının kasılmasını yeterli kabul ederim', 'Checking the carotid pulse is enough'),
          ],
          explain: t('Ekrandaki QRS yalnızca elektriksel yakalamayı gösterir. Kas kasılmaları karotis nabzını yanıltabildiği için femoral nabızla mekanik yakalama doğrulanır.',
              'A QRS on screen only shows electrical capture. Muscle twitching can mimic a carotid pulse, so confirm mechanical capture at the femoral pulse.'),
        ),
        CaseStage(
          stripId: 'paced',
          status: t('Nabız dakikada 70, kan basıncı 104/62. Hasta göğsündeki yanmadan ve kasılmalardan şikâyetçi.', 'Pulse 70 per minute, blood pressure 104/62. He complains of chest burning and twitching.'),
          question: t('Dolaşım düzeldiğine göre hastanın ağrısı ve tedavinin devamı için ne yapılmalıdır?', 'Now?'),
          options: [
            t('Ağrıyı gider, gerekirse sedasyon uygula ve kalıcı tedavi için kardiyolojiye danış', 'Give analgesia and sedation and call cardiology for a definitive solution'),
            t('Geçici pili hemen kapat', 'Switch pacing off at once'),
            t('Asenkron şok ver', 'Give an unsynchronized shock'),
            t('Adenozin ver', 'Give adenosine'),
          ],
          explain: t('Nabız ve tansiyon düzeldiği için pil işe yarıyor. Pili aniden kapatmak dolaşımı yeniden bozabilir. Ekip hastanın ağrısını giderir, gerekirse sakinleştirici uygular ve kalıcı tedavi için kardiyolojiye danışır.',
              'Transcutaneous pacing is painful and needs analgesia and sedation. It is a temporary bridge; arrange specialist review for transvenous or permanent pacing.'),
        ),
      ]),
      CaseStudy('nonshock', t('Yatağında yanıtsız bulunan hasta', 'Found unresponsive in bed'), t('Şoklanamayan kalp durması ve geri döndürülebilir nedenler', 'Non-shockable arrest and reversible causes'), Icons.hotel_rounded, [
        CaseStage(
          stripId: 'asystole',
          status: t('78 yaşında kadın, servis yatağında yanıtsız bulundu. Solunum ve nabız yok. CPR başladı, monitör bağlandı.', 'A 78-year-old woman is found unresponsive in her ward bed. No breathing, no pulse. CPR has started and the monitor is on.'),
          question: t('Bu ritimde CPR’a ek olarak hangi müdahale önceliklidir?', 'The monitor shows this rhythm. What do you do?'),
          options: [
            t('CPR’ı sürdür ve en kısa sürede adrenalin ver', 'No shock: continue CPR and give epinephrine 1 mg as soon as possible'),
            t('Hemen asenkron şok ver', 'Give an unsynchronized shock right away'),
            t('Atropin ver', 'Give atropine 1 mg'),
            t('Senkronize kardiyoversiyon yap', 'Perform synchronized cardioversion'),
          ],
          explain: t('Asistoli şoklanamaz. CPR kesintisiz sürer, adrenalin 1 mg damar ya da kemik içi yol açılır açılmaz verilir; güncel kılavuzların tümü bu adımda aynıdır. Atropin kalp durmasında artık önerilmez. Kabloları ve kazancı kontrol et: ince ventriküler fibrilasyon düz çizgi gibi görünebilir.',
              'Asystole is not shockable. CPR continues without pauses and epinephrine 1 mg is given as soon as IV or IO access is ready; all current guidelines agree here. Atropine is no longer recommended in cardiac arrest. Check the leads and gain: fine ventricular fibrillation can look like a flat line.'),
        ),
        CaseStage(
          stripId: 'pea',
          status: t('2 dakika sonraki ritim kontrolünde düzenli, dar QRS’li bir ritim var ama nabız alınamıyor.', 'At the next rhythm check there is a regular, narrow-complex rhythm, but no pulse.'),
          question: t('Nabız hâlâ alınamıyorsa hangi yaklaşım uygundur?', 'If there is still no pulse, what is the right approach?'),
          options: [
            t('CPR’a devam et ve düzeltilebilecek nedenleri araştır', 'Continue CPR and look for reversible causes'),
            t('Ritim düzeldi, CPR’ı bırak ve izle', 'The rhythm is fixed, stop CPR and watch'),
            t('Asenkron şok ver', 'Give an unsynchronized shock'),
            t('Adenozin ver', 'Give adenosine'),
          ],
          explain: t('Monitördeki düzenli ritim kalbin pompaladığını göstermez. Nabızsız elektriksel aktivitede şok verilmez; asıl tedavi nedeni bulup düzeltmektir.',
              'An organized rhythm on the monitor does not mean the heart is pumping. Pulseless electrical activity is not shocked; the real treatment is finding and fixing the cause.'),
        ),
        CaseStage(
          stripId: 'pea',
          status: t('Yakını, hastanın son diyaliz seansına gidemediğini söylüyor. Kan potasyumu 7,8 mmol/L.', 'She is on dialysis and missed her last session. Blood potassium is 7.8 mmol/L.'),
          question: t('Kalp durmasının en olası geri döndürülebilir nedeni hangisidir?', 'What is the most likely reversible cause of the cardiac arrest?'),
          options: [
            t('Hiperkalemi', 'Hyperkalemia'),
            t('Hipokalemi', 'Hypokalemia'),
            t('Hipotermi', 'Hypothermia'),
            t('Hipovolemi', 'Hypovolemia'),
          ],
          explain: t('Potasyum düzeyinin 7,8 mmol/L olması ağır hiperkalemiyi gösterir. Diyaliz seansının atlanması bu bulguyu destekler. CPR sürerken kalp kasını korumak için damardan kalsiyum, potasyumu hücre içine çekmek için insülin ve glukoz verilir; kalıcı çözüm diyalizdir.',
              'A potassium level of 7.8 mmol/L shows severe hyperkalemia, matching the missed dialysis session. While CPR continues, IV calcium protects the heart muscle and insulin with glucose shifts potassium into cells; dialysis is the definitive fix.'),
        ),
      ]),
      CaseStudy('torsades', t('Kusma sonrası bayılan kadın', 'Collapse after days of vomiting'), t('Uzun QT ve torsades de pointes', 'Long QT and torsades de pointes'), Icons.waves_rounded, [
        CaseStage(
          stripId: 'torsades',
          status: t('45 yaşındaki hasta birkaç gündür kusuyor. Ondansetron ve azitromisin kullanıyor. Aniden yığılıyor, nabız yok. Pedler takıldı.', 'A 45-year-old woman has been vomiting for days and is taking ondansetron and azithromycin. She suddenly collapses with no pulse. The pads are on.'),
          question: t('Bu ritimde hangi müdahale önceliklidir?', 'The monitor shows this rhythm. What is your first move?'),
          options: [
            t('Asenkron şok (defibrilasyon), ardından CPR', 'Unsynchronized shock (defibrillation), then CPR'),
            t('Senkronize kardiyoversiyon', 'Synchronized cardioversion'),
            t('Önce amiodaron ver', 'Amiodarone 300 mg first'),
            t('Adenozin', 'Adenosine 6 mg'),
          ],
          explain: t('Nabızsız polimorf ventriküler taşikardi, ventriküler fibrilasyon gibi tedavi edilir: hemen defibrilasyon. Sürekli değişen QRS’ye cihaz senkronize olamaz.',
              'Pulseless polymorphic ventricular tachycardia is treated like ventricular fibrillation: defibrillate at once. The device cannot synchronize to a constantly changing QRS.'),
        ),
        CaseStage(
          stripId: 'torsades',
          status: t('Şoktan sonra nabız ve sinüs ritmi geri geliyor. QT aralığı uzun. Kısa taşikardi atakları tekrarlıyor ve her biri kendiliğinden sonlanıyor.', 'After the shock the rhythm briefly settles, then the same twisting rhythm returns.'),
          question: t('Yeni atakları önlemek için hangi ilaç düşünülebilir?', 'Which drug comes first?'),
          options: [
            t('Damar yolundan magnezyum sülfat', 'Magnesium sulfate 2 g IV'),
            t('Amiodaron', 'Amiodarone 300 mg'),
            t('Prokainamid infüzyonu', 'Procainamide infusion'),
            t('Adenozin', 'Adenosine 12 mg'),
          ],
          explain: t('QT uzamasıyla ilişkili tekrarlayan torsades de pointes ataklarında magnezyum düşünülebilir. Amiodaron ve prokainamid QT’yi daha da uzatıp tabloyu kötüleştirebilir.',
              'Magnesium is the first drug for torsades de pointes. Amiodarone and procainamide lengthen the QT further and can make it worse.'),
        ),
        CaseStage(
          stripId: 'nsr',
          status: t('Sinüs ritmi geri döndü, nabız var. QTc 560 ms, potasyum 3,0 mmol/L.', 'Sinus rhythm is back with a pulse. QTc is 560 ms and potassium is 3.0 mmol/L.'),
          question: t('Yeni bir atağı önlemek için hangi yaklaşım uygundur?', 'How do you prevent a recurrence?'),
          options: [
            t('QT uzatan ilaçları kes, potasyum ve magnezyumu yerine koy, monitörde izle', 'Stop QT-prolonging drugs, replace potassium and magnesium, keep her on the monitor'),
            t('Azitromisine devam et', 'Continue azithromycin'),
            t('Amiodaron infüzyonu başla', 'Start an amiodarone infusion'),
            t('Ritim döndü, taburcu et', 'The rhythm is back, discharge her'),
          ],
          explain: t('Kusmaya bağlı düşük potasyum ve magnezyum, QT uzatan iki ilaçla birleşince torsades tetiklenmiş. Tetikleyicileri kaldırmak tekrarı önler.',
              'Low potassium and magnesium from vomiting, combined with two QT-prolonging drugs, triggered the torsades. Removing the triggers prevents a recurrence.'),
        ),
      ]),
      CaseStudy('stableVt', t('Geniş QRS’li çarpıntı', 'Wide-complex palpitations'), t('Ventriküler taşikardide hastanın durumu kötüleşirse', 'Stable ventricular tachycardia that turns unstable'), Icons.monitor_heart_rounded, [
        CaseStage(
          stripId: 'vt',
          status: t('Daha önce kalp krizi geçirmiş 62 yaşındaki erkek hasta çarpıntıyla başvuruyor. Bilinci açık, kan basıncı 128/80. Nabız dakikada 160, düzenli, QRS geniş.', 'A 62-year-old man with a previous heart attack reports palpitations. He is alert, blood pressure 128/80. Heart rate 160 per minute, regular, with wide QRS complexes.'),
          question: t('Dolaşımı stabil olan bu hastada geniş QRS’li taşikardiye ilk yaklaşım nasıl olmalıdır?', 'He is stable. What is the safest assumption and first step?'),
          options: [
            t('Ventriküler taşikardi kabul et: 12 derivasyonlu EKG çek, uzman çağır, defibrilatörü hazır tut', 'Assume ventricular tachycardia: record a 12-lead ECG, call an expert, keep the defibrillator ready'),
            t('Supraventriküler kabul et ve verapamil ver', 'Assume a supraventricular rhythm and give verapamil'),
            t('Hemen asenkron şok ver', 'Give an unsynchronized shock right away'),
            t('Atropin ver', 'Give atropine 1 mg'),
          ],
          explain: t('Kalp hastalığı olan birinde düzenli, geniş QRS’li taşikardi aksi kanıtlanana dek ventriküler taşikardidir. Verapamil bu hastada kollapsa yol açabilir.',
              'In someone with heart disease, a regular wide-complex tachycardia is ventricular tachycardia until proven otherwise. Verapamil can cause collapse in this patient.'),
        ),
        CaseStage(
          stripId: 'vt',
          status: t('Hastanın bilinci açık, tansiyonu değişmedi. Uzman bu hasta için ilaçla ritim kontrolüne karar veriyor.', 'He is still stable. The expert decides on drug treatment.'),
          question: t('Bu hastada hangi ilaç ve uygulama şekli uygundur?', 'Which option fits?'),
          options: [
            t('Damar yoluyla yavaş amiodaron infüzyonu', 'IV amiodarone as a slow infusion'),
            t('Damar yolundan adrenalin', 'Epinephrine 1 mg bolus'),
            t('Verapamil', 'Verapamil 5 mg'),
            t('Atropin', 'Atropine 0.5 mg'),
          ],
          explain: t('Hastanın nabzı var ve dolaşımı hâlâ yeterli. Stabil ventriküler taşikardide amiodaron puşe değil yavaş infüzyonla verilir: AHA’da 10 dakikada 150 mg, ERC’de 10-20 dakikada 300 mg. İnfüzyon sırasında ritmi ve kan basıncını yakından izle.',
              'The patient has a pulse and remains stable. In stable ventricular tachycardia amiodarone is given as a slow infusion, not pushed: 150 mg over 10 minutes under AHA, 300 mg over 10–20 minutes under ERC. Watch the rhythm and blood pressure closely during the infusion.'),
        ),
        CaseStage(
          stripId: 'vt',
          status: t('İnfüzyon sırasında terliyor, kan basıncı 78/46 ve göğüs ağrısı başlıyor.', 'During the infusion he becomes sweaty, blood pressure falls to 78/46 and chest pain starts.'),
          question: t('Taşikardiye bağlı bu kötüleşmede hangi müdahale önceliklidir?', 'What do you do now?'),
          options: [
            t('Senkronize kardiyoversiyon, mümkünse sedasyonla', 'Synchronized cardioversion, with sedation if possible'),
            t('Asenkron şok (SYNC kapalı)', 'Unsynchronized shock (SYNC off)'),
            t('İnfüzyonun bitmesini bekle', 'Wait for the infusion to finish'),
            t('Adenozin ver', 'Give adenosine 6 mg'),
          ],
          explain: t('Nabızlı monomorfik ventriküler taşikardi dolaşımı bozduğunda gecikmeden senkronize kardiyoversiyon uygulanır. Nabız kaybolursa artık kalp durması algoritmasına geçilir.',
              'An unstable tachycardia with a pulse needs synchronized cardioversion without delay. If the pulse is lost, switch to the cardiac arrest algorithm.'),
        ),
      ]),
      CaseStudy('rapidAf', t('Düzensiz hızlı nabız', 'Fast, irregular pulse'), t('Hızlı atriyal fibrilasyon ve hız kontrolü', 'Rapid atrial fibrillation and rate control'), Icons.shuffle_rounded, [
        CaseStage(
          stripId: 'af',
          status: t('70 yaşında kadın, iki gündür çarpıntısı var. Bilinci açık, kan basıncı 132/84. Nabız dakikada 150, tamamen düzensiz.', 'A 70-year-old woman has had palpitations for two days. She is alert, blood pressure 132/84. Heart rate 150 per minute and irregularly irregular.'),
          question: t('Başlangıç zamanı kesin bilinmeyen atriyal fibrilasyonda hasta stabil ve antikoagülan kullanmıyor. İlk yaklaşım ne olmalıdır?', 'She is stable. What is the first goal?'),
          options: [
            t('Hızı kontrol et ve inme riskine göre pıhtı önleyici tedaviyi değerlendir', 'Control the rate (for example with a beta blocker) and plan anticoagulation by stroke risk'),
            t('Hemen senkronize kardiyoversiyon', 'Immediate synchronized cardioversion'),
            t('Adenozin', 'Adenosine 6 mg'),
            t('Asenkron şok', 'Unsynchronized shock'),
          ],
          explain: t('Stabil hastada önce hız kontrolü yapılır. 48 saatten uzun süren ya da süresi bilinmeyen fibrilasyonda antikoagülasyon olmadan ritim çevirmek inme riski taşır.',
              'In a stable patient, control the rate first. Converting the rhythm without anticoagulation carries a stroke risk when fibrillation has lasted over 48 hours or for an unknown time.'),
        ),
        CaseStage(
          stripId: 'af',
          status: t('Hastanın ejeksiyon fraksiyonu %20. Kan basıncı normal ve akut kalp yetersizliği bulgusu yok.', 'She has severe heart failure with an ejection fraction of 20%.'),
          question: t('Kalbin kasılma gücünü daha da azaltabileceği için hangi ilaçlardan kaçınırsın?', 'Which do you avoid for rate control?'),
          options: [
            t('Diltiazem ya da verapamil', 'Diltiazem or verapamil'),
            t('Dozu dikkatle ayarlanan beta bloker', 'A carefully titrated beta blocker'),
            t('Digoksin', 'Digoxin'),
            t('Amiodaron', 'Amiodarone'),
          ],
          explain: t('Diltiazem ve verapamil kalbin kasılma gücünü azaltır; düşük ejeksiyon fraksiyonunda kalp yetersizliğini ağırlaştırabilir.',
              'Diltiazem and verapamil weaken the heart’s contraction; with a low ejection fraction they can worsen heart failure.'),
        ),
        CaseStage(
          stripId: 'af',
          status: t('Bir saat sonra hızlı ritim sürüyor. Kan basıncı 76/40 mmHg’ye düştü. Hasta nefes almakta zorlanıyor ve akciğerlerinde sıvı birikimini düşündüren sesler duyuluyor.', 'An hour later blood pressure is 76/40, she is breathless and has crackles in her lungs.'),
          question: t('Bu bulgulara göre sıradaki müdahale ne olmalıdır?', 'What do you do now?'),
          options: [
            t('Senkronize kardiyoversiyon, mümkünse sedasyonla', 'Synchronized cardioversion, with sedation if possible'),
            t('Asenkron şok (SYNC kapalı)', 'Unsynchronized shock (SYNC off)'),
            t('Diltiazem ver', 'Give diltiazem'),
            t('Adenozin', 'Adenosine 12 mg'),
          ],
          explain: t('Hızlı fibrilasyonda şok ve akciğer ödemi gelişirse senkronize kardiyoversiyon gerekir. Antikoagülasyona mümkün olan en kısa sürede başlanır.',
              'Rapid fibrillation that turns unstable with shock and pulmonary edema needs synchronized cardioversion. Start anticoagulation as soon as possible.'),
        ),
      ]),
    ];

CaseStudy? caseById(String id) {
  for (final c in kCases) {
    if (c.id == id) return c;
  }
  return null;
}

/// Yoldaki vaka antrenmanı düğümünü açar (Pro kilidi yol ile aynı kurala uyar).
void openCaseLesson(BuildContext context, Lesson lesson) {
  final study = caseById(lesson.caseId);
  if (study == null) return;
  if (isProLocked(lesson)) {
    openPaywall(context, 'locked_lesson');
    return;
  }
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => CaseScreen(study: study, lesson: lesson)));
}

class CaseListScreen extends StatelessWidget {
  const CaseListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cases = kCases;
    return Scaffold(
      appBar: AppBar(title: Text(t('Vaka Alıştırmaları', 'Case Drills'), style: Txt.h3), backgroundColor: C.bg),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 28), children: [
        Text(t('Monitör vaka boyunca değişir. Her adımda tek karar ver, gerekçesini hemen gör.', 'The monitor changes during the case. Make one decision per step and see the reasoning right away.'), style: Txt.bodySoft),
        const SizedBox(height: 14),
        for (final c in cases) ...[
          FeatureCard(
            icon: c.icon,
            title: c.title,
            body: c.subtitle,
            onTap: () {
              Audio.tap();
              Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => CaseScreen(study: c)));
            },
          ),
          const SizedBox(height: 12),
        ],
        TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ProtocolScreen())),
          child: Text(t('Protokol: {0}', 'Protocol: {0}', [protocolLabel]), style: ts(14, 800, C.inkSoft)),
        ),
      ]),
    );
  }
}

class CaseScreen extends StatefulWidget {
  const CaseScreen({super.key, required this.study, this.lesson});
  final CaseStudy study;

  /// Yoldan açıldıysa ders: bitince yıldız kaydedilir ve yol ilerler.
  final Lesson? lesson;

  @override
  State<CaseScreen> createState() => _CaseScreenState();
}

class _CaseScreenState extends State<CaseScreen> {
  final _rnd = Random();
  int _stage = 0;
  int? _sel;
  bool _checked = false;
  int _correct = 0;
  bool _done = false;
  late List<int> _order;
  final _missedStages = <int>[];

  @override
  void initState() {
    super.initState();
    _shuffle();
    Audio.duck(true);
    final lesson = widget.lesson;
    if (lesson != null) logLessonStart(lesson);
  }

  @override
  void dispose() {
    Audio.duck(false);
    super.dispose();
  }

  void _shuffle() {
    _order = List<int>.generate(widget.study.stages[_stage].options.length, (i) => i)..shuffle(_rnd);
  }

  void _check() {
    if (_sel == null || _checked) return;
    final ok = _order[_sel!] == 0;
    if (!ok) _missedStages.add(_stage);
    setState(() {
      _checked = true;
      if (ok) _correct++;
    });
    if (ok) {
      Audio.correct();
    } else {
      Audio.wrong();
    }
  }

  Future<void> _next() async {
    if (_stage + 1 >= widget.study.stages.length) {
      final xp = 5 + _correct * 3;
      final total = widget.study.stages.length;
      final stars = _correct == total ? 3 : (_correct >= total - 1 ? 2 : 1);
      setState(() => _done = true);
      Audio.complete();
      final lesson = widget.lesson;
      if (lesson != null) {
        final firstTime = !Progress.i.isDone(lesson.id);
        await Progress.i.finishLesson(lesson.id, stars, xp);
        if (firstTime) logLessonDone(lesson);
      } else {
        await Progress.i.finishLesson('case_${widget.study.id}', 0, xp, record: false);
      }
      return;
    }
    Audio.tap();
    setState(() {
      _stage++;
      _sel = null;
      _checked = false;
      _shuffle();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.study.title, style: Txt.h3), backgroundColor: C.bg),
      body: SafeArea(child: _done ? _result() : _body()),
    );
  }

  Widget _body() {
    final s = widget.study.stages[_stage];
    final total = widget.study.stages.length;
    return Column(children: [
      LinearProgressIndicator(value: (_stage + (_checked ? 1 : 0)) / total, color: C.heart, backgroundColor: C.line, minHeight: 6),
      Expanded(
        child: ListView(key: ValueKey(_stage), padding: const EdgeInsets.fromLTRB(20, 14, 20, 20), children: [
          Text(t('Adım {0} / {1}', 'Step {0} of {1}', [_stage + 1, total]), style: Txt.small),
          const SizedBox(height: 8),
          Text(lessonText(_stage == 0 ? 'Vakaya başlamadan önce' : 'Bu adımda neye bakacaksın?'), style: Txt.h3),
          const SizedBox(height: Space.sm),
          Text(lessonText(trCasePrep[widget.study.id]![_stage]), style: Txt.body),
          const SizedBox(height: Space.md),
          if (_stage == 0) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(Corners.card),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.asset(
                  // Çarpıntı vakası (28 yaşında kadın) evde nabzını tutan genç kadın çizimini kullanır.
                  lessonArt(widget.study.id == 'tachy' ? 'pt_fast' : 'case_${widget.study.id}'),
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                  errorBuilder: (context, error, stack) => const SizedBox.shrink(),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          EcgStrip(key: ValueKey('case$_stage'), rhythmId: s.stripId, seed: 3 + _stage, height: 140, sweep: true),
          const SizedBox(height: 12),
          Panel(
            raised: false,
            radius: Corners.card,
            color: const Color(0xFFFFF3E6),
            border: const Color(0xFFFFD9B3),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.person_rounded, color: C.orangeDark, size: 24),
              const SizedBox(width: 10),
              Expanded(child: Text(s.status, style: ts(15, 700, C.ink, 1.4))),
            ]),
          ),
          const SizedBox(height: 14),
          Row(children: [
            Sticker(!_checked ? 'm_doctor' : _order[_sel!] == 0 ? 'm_party' : 'm_book', size: 52),
            const SizedBox(width: Space.sm),
            Expanded(child: Text(s.question, style: ts(18, 900, C.ink, 1.3))),
          ]),
          const SizedBox(height: 12),
          for (var i = 0; i < _order.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _Choice(
                state: !_checked ? (i == _sel ? 1 : 0) : (_order[i] == 0 ? 2 : (i == _sel ? 3 : 4)),
                onTap: _checked ? null : () => setState(() => _sel = i),
                child: Text(s.options[_order[i]], style: ts(15.5, 800, C.ink, 1.3)),
              ),
            ),
          if (_checked) ...[
            const SizedBox(height: 4),
            Text(_order[_sel!] == 0 ? t('Doğru karar!', 'Right call!') : t('Doğru karar başkaydı.', 'The right call was different.'), style: ts(19, 900, _order[_sel!] == 0 ? C.mintDark : C.heartDark)),
            const SizedBox(height: 6),
            Text(s.explain, style: ts(15, 700, C.ink, 1.4)),
            if (s.protocolNote) ...[
              const SizedBox(height: 8),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.rule_rounded, color: C.skyDark, size: 20),
                const SizedBox(width: 6),
                Expanded(child: Text(protocolNote(), style: ts(14, 800, C.skyDark, 1.35))),
              ]),
            ],
          ],
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: _checked
            ? PuffButton(color: C.heart, shadow: C.heartDark, onTap: _next, child: Text(_stage + 1 >= total ? t('VAKAYI BİTİR', 'FINISH CASE') : t('DEVAM', 'CONTINUE')))
            : PuffButton(color: C.heart, shadow: C.heartDark, onTap: _sel == null ? null : _check, child: Text(t('KARARIMI VER', 'MAKE THE CALL'))),
      ),
    ]);
  }

  Widget _result() {
    final total = widget.study.stages.length;
    return ListView(padding: const EdgeInsets.fromLTRB(24, 10, 24, 24), children: [
      Center(child: Sticker(_correct == total ? 'm_trophy' : 'm_doctor', size: 160, float: true)),
      const SizedBox(height: 8),
      Text(t('Vaka tamam', 'Case complete'), style: Txt.h1, textAlign: TextAlign.center),
      for (final index in _missedStages)
        ExpansionTile(
          title: Text(widget.study.stages[index].question, style: Txt.h3),
          childrenPadding: const EdgeInsets.only(bottom: Space.md),
          children: [
            Text(widget.study.stages[index].options.first, style: Txt.h3),
            const SizedBox(height: Space.sm),
            Text(widget.study.stages[index].explain, style: Txt.body),
          ],
        ),
      const SizedBox(height: 6),
      Text(t('{0} / {1} doğru karar · +{2} XP', '{0} of {1} right calls · +{2} XP', [_correct, total, 5 + _correct * 3]), style: Txt.bodySoft, textAlign: TextAlign.center),
      const SizedBox(height: 18),
      Text(kClinicNote, style: ts(12.5, 700, C.inkSoft, 1.4), textAlign: TextAlign.center),
      const SizedBox(height: 18),
      PuffButton(color: C.heart, shadow: C.heartDark, onTap: () => Navigator.of(context).pop(), child: Text(t('BİTİR', 'DONE'))),
    ]);
  }
}
