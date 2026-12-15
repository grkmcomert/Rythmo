import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'audio.dart';
import 'cloud.dart';
import 'course.dart';
import 'extras.dart';
import 'game.dart';
import 'l10n.dart';
import 'reminders.dart';
import 'rhythm_name.dart';
import 'rhythms.dart';
import 'state.dart';
import 'strip.dart';
import 'theme.dart';

// ───────────────────────────── Küçük parçalar ─────────────────────────────

/// Sayıyı 0'dan hedefe akıtarak gösterir (XP sayacı).
class CountUp extends StatelessWidget {
  const CountUp({super.key, required this.value, required this.style, this.prefix = '', this.ms = 1100});
  final int value;
  final TextStyle style;
  final String prefix;
  final int ms;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: Duration(milliseconds: ms),
      curve: Curves.easeOutCubic,
      builder: (_, v, __) => Text('$prefix${v.round()}', style: style),
    );
  }
}

/// [active] iken çocuğunu ara ara sallar (hazır sandık, dikkat çekme).
class Wiggle extends StatefulWidget {
  const Wiggle({super.key, required this.child, this.active = true});
  final Widget child;
  final bool active;

  @override
  State<Wiggle> createState() => _WiggleState();
}

class _WiggleState extends State<Wiggle> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
    if (widget.active) _c.repeat();
  }

  @override
  void didUpdateWidget(covariant Wiggle old) {
    super.didUpdateWidget(old);
    if (widget.active && !_c.isAnimating) _c.repeat();
    if (!widget.active && _c.isAnimating) _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return widget.child;
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) {
        // Döngünün ilk %35'inde sallan, kalanında dur.
        final v = _c.value < .35 ? sin(_c.value / .35 * pi * 4) * (1 - _c.value / .35) : 0.0;
        return Transform.rotate(angle: v * .22, child: Transform.scale(scale: 1 + v.abs() * .08, child: child));
      },
      child: widget.child,
    );
  }
}

/// Derste kombo göstergesi: alev + sayı + çarpan. Her artışta zıplar.
class ComboFlame extends StatelessWidget {
  const ComboFlame({super.key, required this.combo});
  final int combo;

  @override
  Widget build(BuildContext context) {
    final m = comboMultiplier(combo);
    final hot = m >= 3;
    return TweenAnimationBuilder<double>(
      key: ValueKey(combo),
      tween: Tween(begin: 1.45, end: 1),
      duration: const Duration(milliseconds: 520),
      curve: Curves.elasticOut,
      builder: (_, s, child) => Transform.scale(scale: s, child: child),
      child: Container(
        padding: const EdgeInsets.fromLTRB(6, 3, 8, 3),
        decoration: BoxDecoration(
          color: hot ? C.orange : const Color(0xFFFFE9D6),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: C.orange, width: 2),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.local_fire_department_rounded, size: 18, color: hot ? Colors.white : C.orange),
          Text('$combo', style: ts(15, 900, hot ? Colors.white : C.orangeDark, 1)),
          if (m > 1) ...[const SizedBox(width: 4), Text('×$m', style: ts(13, 900, hot ? Colors.white : C.orangeDark, 1))],
        ]),
      ),
    );
  }
}

/// Ekranı kısa bir an yeşil (doğru) ya da kırmızı (yanlış) parlatır. Her yeni [id]'de yeniden oynar.
class AnswerFlash extends StatelessWidget {
  const AnswerFlash({super.key, required this.id, required this.ok});
  final int id;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    if (id == 0) return const SizedBox.shrink();
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        key: ValueKey(id),
        tween: Tween(begin: 1, end: 0),
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeOut,
        builder: (_, v, __) => Container(
          decoration: BoxDecoration(
            border: Border.all(color: (ok ? C.mint : C.heart).withValues(alpha: .7 * v), width: 10 * v),
            color: (ok ? C.mint : C.heart).withValues(alpha: .10 * v),
          ),
        ),
      ),
    );
  }
}

/// Doğru cevapta ekranın ortasından yukarı süzülen "+N XP". Her yeni [id]'de yeniden oynar; [id] 0 ise görünmez.
class XpPop extends StatelessWidget {
  const XpPop({super.key, required this.id, required this.xp, this.multiplier = 1});
  final int id, xp, multiplier;

  @override
  Widget build(BuildContext context) {
    if (id == 0 || xp <= 0) return const SizedBox.shrink();
    final hot = multiplier > 1;
    return IgnorePointer(
      child: Align(
        alignment: const Alignment(0, -.15),
        child: TweenAnimationBuilder<double>(
          key: ValueKey(id),
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 950),
          curve: Curves.easeOutCubic,
          builder: (_, v, child) {
            final pop = Curves.elasticOut.transform((v * 2.2).clamp(0.0, 1.0).toDouble());
            final fade = v < .65 ? 1.0 : (1 - (v - .65) / .35).clamp(0.0, 1.0).toDouble();
            return Opacity(
              opacity: fade,
              child: Transform.translate(
                offset: Offset(0, -70 * v),
                child: Transform.scale(scale: .5 + .6 * pop, child: child),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: hot ? C.orange : C.sun,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: hot ? C.orangeDark : C.sunDark, offset: const Offset(0, 4))],
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.bolt_rounded, color: Colors.white, size: 22),
              Text('+$xp XP', style: ts(20, 900, Colors.white, 1)),
              if (hot) ...[const SizedBox(width: 6), Text('×$multiplier', style: ts(15, 900, Colors.white, 1))],
            ]),
          ),
        ),
      ),
    );
  }
}

/// Çocuğunu kısa bir an sağa sola sallar ve büyütür (kalp kaybı). Her yeni [id]'de yeniden oynar.
class HitShake extends StatelessWidget {
  const HitShake({super.key, required this.id, required this.child});
  final int id;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (id == 0 || MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      key: ValueKey(id),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 520),
      builder: (_, v, c) {
        final damp = 1 - v;
        return Transform.translate(
          offset: Offset(sin(v * pi * 7) * 9 * damp, 0),
          child: Transform.scale(scale: 1 + .25 * sin(v * pi) * damp, child: c),
        );
      },
      child: child,
    );
  }
}

/// Renkli bilgi şeridi (sonuç ekranı, Atlas, yol).
class NoticeBanner extends StatelessWidget {
  const NoticeBanner({super.key, required this.icon, required this.color, required this.text, this.rhythmId, this.onTap});
  final IconData icon;
  final Color color;
  final String text;
  final String? rhythmId;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Panel(
        color: Color.lerp(color, Colors.white, .86)!,
        border: Color.lerp(color, Colors.white, .45)!,
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Row(children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(width: 10),
          Expanded(child: RhythmNameText(text, rhythmId: rhythmId, style: ts(14.5, 800, Color.lerp(color, Colors.black, .35)!, 1.3))),
          if (onTap != null) Icon(Icons.chevron_right_rounded, color: color, size: 24),
        ]),
      ),
    );
  }
}

/// Açılmış ödülün kartı.
class RewardTile extends StatelessWidget {
  const RewardTile({super.key, required this.reward, this.delay = 0});
  final Reward reward;
  final int delay;

  @override
  Widget build(BuildContext context) {
    final r = reward;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 650 + delay),
      curve: Interval(delay / (650 + delay), 1, curve: Curves.elasticOut),
      builder: (_, v, child) => Transform.scale(scale: v, child: child),
      child: Panel(
        color: r.jackpot ? const Color(0xFFFFF3D1) : Colors.white,
        border: r.jackpot ? C.sun : Color.lerp(r.color, Colors.white, .5)!,
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Row(children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: r.color, shape: BoxShape.circle),
            child: Icon(r.icon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r.title, style: ts(19, 900, r.color, 1.1)),
              const SizedBox(height: 2),
              Text(r.desc, style: ts(13, 800, C.inkSoft, 1.25)),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ───────────────────────────── Sürpriz sandık ─────────────────────────────

/// Ders sonunda çıkan sürpriz sandık. Dokununca açılır, ödül hemen hesaba geçer.
class ChestCard extends StatefulWidget {
  const ChestCard({super.key, this.onOpened});
  final ValueChanged<Reward>? onOpened;

  @override
  State<ChestCard> createState() => ChestCardState();
}

class ChestCardState extends State<ChestCard> {
  Reward? _reward;
  bool get opened => _reward != null;

  Future<void> open() async {
    if (_reward != null) return;
    final r = rollChest();
    setState(() => _reward = r);
    Audio.chest(jackpot: r.jackpot);
    await r.apply();
    widget.onOpened?.call(r);
  }

  @override
  Widget build(BuildContext context) {
    final r = _reward;
    if (r != null) return RewardTile(reward: r);
    return GestureDetector(
      onTap: open,
      child: Panel(
        color: const Color(0xFFFFF3D1),
        border: const Color(0xFFFFDC85),
        padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
        child: Row(children: [
          const Wiggle(child: Sticker('m_chest', size: 64)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t('Sürpriz sandık!', 'Surprise chest!'), style: ts(18, 900, const Color(0xFF8A6100), 1.1)),
              Text(t('Ödülünü görmek için sandığa dokun.', 'What’s inside? Tap to open.'), style: ts(13.5, 800, const Color(0xFF8A6100), 1.25)),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ───────────────────────────── Kutlama ─────────────────────────────

/// Büyük kutlama penceresi: seviye atlama, seri kilometre taşı, lig terfisi.
Future<void> celebrate(BuildContext context, {required IconData icon, required Color color, required String title, required String body, bool confetti = true}) {
  if (confetti) {
    Audio.celebrate();
  } else {
    Audio.tap();
  }
  final reduceMotion = MediaQuery.disableAnimationsOf(context);
  final duration = reduceMotion ? Duration.zero : studyTransition;
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: const Color(0x99140F22),
    transitionDuration: duration,
    transitionBuilder: (_, a, __, child) => FadeTransition(
      opacity: a,
      child: child,
    ),
    pageBuilder: (ctx, _, __) => Stack(children: [
      if (confetti && !reduceMotion) const Positioned.fill(child: Confetti()),
      Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 28),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)),
            clipBehavior: Clip.antiAlias,
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 26, 22, 20),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: duration,
                    curve: Curves.easeOut,
                    builder: (_, v, child) => Transform.scale(scale: v, child: child),
                    child: Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(color: color, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Color.lerp(color, Colors.black, .25)!, offset: const Offset(0, 6))]),
                      child: Icon(icon, color: Colors.white, size: 62),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(title, style: Txt.h1, textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text(body, style: Txt.bodySoft, textAlign: TextAlign.center),
                  const SizedBox(height: 20),
                  PuffButton(color: color, shadow: Color.lerp(color, Colors.black, .25)!, onTap: () => Navigator.of(ctx).pop(), child: Text(t('SÜPER!', 'AWESOME!'))),
                ]),
              ),
            ),
          ),
        ),
      ),
    ]),
  );
}

/// Açılışta bir kez: seri korumanın devreye girdiği ve lig değişimi haberleri.
Future<void> showStartupNotices(BuildContext context) async {
  final p = Progress.i;
  if (p.freezeUsed > 0 && context.mounted) {
    final n = p.freezeUsed;
    p.freezeUsed = 0;
    await celebrate(
      context,
      icon: Icons.ac_unit_rounded,
      color: C.sky,
      title: t('Serin kurtarıldı!', 'Streak saved!'),
      body: enForm(
        t('Çalışmadığın günler için {0} seri koruma kullandın. {1} günlük serini sürdürmek için bugün bir ders tamamla.',
            'You missed a day, but {0} streak freeze kicked in. Your {1}-day streak lives on. Do a lesson today too!', [n, p.shownStreak]),
        n,
        other: 'You missed $n days, but $n streak freezes kicked in. Your ${p.shownStreak}-day streak lives on. Do a lesson today too!',
      ),
      confetti: false,
    );
  }
  if (p.leagueChange != 0 && context.mounted) {
    final up = p.leagueChange > 0;
    final lg = currentLeague;
    await p.ackLeague();
    if (!context.mounted) return;
    await celebrate(
      context,
      icon: up ? Icons.emoji_events_rounded : Icons.trending_down_rounded,
      color: up ? lg.color : C.inkSoft,
      title: up ? t('Bir üst lige çıktın: {0}!', 'Promoted to {0}!', [lg.name]) : t('Bu haftaki ligin: {0}', 'Dropped to {0}', [lg.name]),
      body: up
          ? t('Geçen hafta {0} XP kazandın. Bu hafta daha güçlü rakiplerle yarışacaksın.', 'You earned {0} XP last week. Tougher rivals await in your new league!', [p.lastWeekXp])
          : t('Geçen hafta {0} XP kazandın. Bu hafta puan toplayarak yeniden yükselebilirsin.', 'You earned {0} XP last week. Push a bit harder this week and climb back!', [p.lastWeekXp]),
      confetti: up,
    );
  }
}

// ───────────────────────────── Günlük görevler ─────────────────────────────

/// Üst çubuktaki görev sandığı düğmesi: kaç görev bittiğini gösterir, hepsi bitince sallanır.
class QuestButton extends StatelessWidget {
  const QuestButton({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Progress.i,
      builder: (context, _) {
        final done = questsDone;
        final ready = questChestReady;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => showQuests(context),
          child: SizedBox(
            width: 44,
            height: 38,
            child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
              Wiggle(active: ready, child: const Sticker('m_chest', size: 48)),
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(color: ready ? C.heart : (done == 3 ? C.mint : C.grape), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white, width: 1.5)),
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.3,
                    child: Text(ready ? '!' : '$done/3', style: ts(10.5, 900, Colors.white, 1)),
                  ),
                ),
              ),
            ]),
          ),
        );
      },
    );
  }
}

Future<void> showQuests(BuildContext context) {
  Audio.tap();
  return showModalBottomSheet<void>(context: context, backgroundColor: Colors.transparent, isScrollControlled: true, builder: (_) => const _QuestSheet());
}

class _QuestSheet extends StatefulWidget {
  const _QuestSheet();
  @override
  State<_QuestSheet> createState() => _QuestSheetState();
}

class _QuestSheetState extends State<_QuestSheet> {
  List<Reward>? _opened;

  Future<void> _open() async {
    final rewards = questChestRewards();
    setState(() => _opened = rewards);
    Audio.chest(jackpot: true);
    for (final r in rewards) {
      await r.apply();
    }
    await Progress.i.claimQuestChest();
  }

  String _untilMidnight() {
    final n = DateTime.now();
    final left = DateTime(n.year, n.month, n.day + 1).difference(n);
    return t('{0} sa {1} dk', '{0}h {1}m', [left.inHours, left.inMinutes % 60]);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Progress.i,
      builder: (context, _) {
        final qs = todayQuests;
        final ready = questChestReady;
        final claimed = Progress.i.questDate == Progress.i.today && Progress.i.questClaimed;
        return Container(
          padding: EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.lg + MediaQuery.paddingOf(context).bottom),
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(Corners.pill))),
          // Büyük yazı boyutunda küçük ekrana sığmazsa kaydırılır (taşmaz).
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: C.line, borderRadius: BorderRadius.circular(3)))),
            const SizedBox(height: 16),
            Row(children: [
              const Sticker('m_chest', size: 56),
              const SizedBox(width: 6),
              Expanded(child: Text(t('Günlük görevler', 'Daily quests'), style: Txt.h2)),
              const Icon(Icons.schedule_rounded, size: 18, color: C.englishName),
              const SizedBox(width: Space.xs),
              Text(_untilMidnight(), style: Txt.small.copyWith(color: C.englishName)),
            ]),
            const SizedBox(height: 4),
            Text(t('Günlük sandığı açmak için üç görevi de tamamla.', 'Finish all three to open the daily chest.'), style: Txt.bodySoft),
            const SizedBox(height: 14),
            for (final q in qs) ...[_QuestRow(q: q), const SizedBox(height: 10)],
            const SizedBox(height: 6),
            if (_opened != null) ...[
              for (var i = 0; i < _opened!.length; i++) ...[RewardTile(reward: _opened![i], delay: i * 250), const SizedBox(height: 8)],
            ] else if (ready)
              Wiggle(
                active: !MediaQuery.disableAnimationsOf(context),
                child: PuffButton(
                  color: C.sun,
                  shadow: C.sunDark,
                  onTap: _open,
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.redeem_rounded, color: Color(0xFF3A2A00)),
                    const SizedBox(width: 8),
                    Text(t('SANDIĞI AÇ', 'OPEN THE CHEST'), style: Txt.btn.copyWith(color: const Color(0xFF3A2A00))),
                  ]),
                ),
              )
            else
              NoticeBanner(
                icon: claimed ? Icons.check_circle_rounded : Icons.lock_clock_rounded,
                color: claimed ? C.mintDark : C.grape,
                text: claimed
                    ? t('Bugünün sandığı açıldı. Yeni görevler {0} sonra!', 'Today’s chest is open. New quests in {0}!', [_untilMidnight()])
                    : t('Sandıkta bonus XP ve seri koruma ya da altın kalp var.', 'The chest holds bonus XP plus a streak freeze or a golden heart.'),
              ),
          ]),
          ),
        );
      },
    );
  }
}

class _QuestRow extends StatelessWidget {
  const _QuestRow({required this.q});
  final Quest q;

  @override
  Widget build(BuildContext context) {
    final done = q.done;
    final frac = q.target == 0 ? 1.0 : q.value / q.target;
    return Panel(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      color: done ? C.mintBg : Colors.white,
      border: done ? const Color(0xFFA6EBD3) : C.line,
      child: Row(children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: done ? C.mint : C.grape, borderRadius: BorderRadius.circular(12)),
          child: Icon(done ? Icons.check_rounded : q.icon, color: Colors.white, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(q.title, style: ts(15.5, 900, C.ink, 1.2)),
            const SizedBox(height: 6),
            Row(children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: frac.clamp(0.0, 1.0).toDouble()),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, __) => LinearProgressIndicator(value: v, minHeight: 9, backgroundColor: C.line, valueColor: AlwaysStoppedAnimation(done ? C.mint : C.sun)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text('${q.value}/${q.target}', style: ts(12.5, 900, done ? C.mintDark : C.inkSoft)),
            ]),
          ]),
        ),
      ]),
    );
  }
}

// ───────────────────────────── Lig ─────────────────────────────

class LeagueCard extends StatelessWidget {
  const LeagueCard({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Progress.i,
      builder: (context, _) {
        final p = Progress.i;
        final li = p.league.clamp(0, kLeagues.length - 1);
        final lg = kLeagues[li];
        final top = li == kLeagues.length - 1;
        final xp = p.shownWeekXp;
        final promote = Progress.promoteXp[li];
        final demote = Progress.demoteXp[li];
        final String msg;
        if (top) {
          msg = t('Zirvedesin! Elmas\'ta kalmak için haftayı en az {0} XP ile bitir.', 'You’re at the top! Finish the week with at least {0} XP to stay in Diamond.', [demote]);
        } else if (xp >= promote) {
          msg = t('Üst lige çıkmayı garantiledin! Gelecek haftaki ligin: {0}.', 'Promotion secured! You move up to {0} when the week ends.', [kLeagues[li + 1].name]);
        } else {
          msg = t('Sonraki lig: {1}. Yükselmek için bu hafta {0} XP daha kazan.', '{0} more XP this week for {1}.', [promote - xp, kLeagues[li + 1].name]);
        }
        final danger = li > 0 && xp < demote;
        return Panel(
          color: Color.lerp(lg.color, Colors.white, .82)!,
          border: lg.color,
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(color: lg.color, shape: BoxShape.circle, boxShadow: [BoxShadow(color: lg.dark, offset: const Offset(0, 3))]),
                child: const Icon(Icons.shield_rounded, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(lg.name, style: ts(19, 900, lg.dark, 1.1)),
                  Text(t('Bu hafta: {0} XP', 'This week: {0} XP', [xp]), style: ts(13.5, 800, C.inkSoft)),
                ]),
              ),
              for (var i = 0; i < kLeagues.length; i++)
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Icon(Icons.shield_rounded, size: i == li ? 24 : 18, color: i <= li ? kLeagues[i].color : C.lock),
                ),
            ]),
            if (!top) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: (xp / promote).clamp(0.0, 1.0).toDouble()),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, __) => LinearProgressIndicator(value: v, minHeight: 12, backgroundColor: Colors.white, valueColor: AlwaysStoppedAnimation(lg.dark)),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(msg, style: ts(13.5, 800, C.ink, 1.3)),
            if (danger) ...[
              const SizedBox(height: 6),
              Row(children: [
                const Icon(Icons.warning_amber_rounded, color: C.heart, size: 18),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    t('Haftayı {0} XP’nin altında bitirirsen bir alt lige düşersin. Alt lig: {1}.', 'Finish the week under {0} XP and you drop to {1}.', [demote, kLeagues[li - 1].name]),
                    style: ts(13, 900, C.heartDark, 1.3),
                  ),
                ),
              ]),
            ],
          ]),
        );
      },
    );
  }
}

// ───────────────────────────── 60 saniye modu ─────────────────────────────

/// 60 saniye turunda sorulabilecek ritimler: öğrenilmiş ve şeritten tanınabilenler.
List<Rhythm> blitzPool() => learnedRhythms().map(rhythmById).whereType<Rhythm>().where((r) => r.identifiable).toList();

bool get blitzReady => blitzPool().length >= 2;

class BlitzScreen extends StatefulWidget {
  const BlitzScreen({super.key});
  @override
  State<BlitzScreen> createState() => _BlitzScreenState();
}

class _BlitzScreenState extends State<BlitzScreen> {
  static const _len = 60.0;
  static const _penalty = 3.0;
  final _rnd = Random();
  late final List<Rhythm> _pool = blitzPool();
  late final QuizBuilder _qb = QuizBuilder(_pool, _rnd);
  int _phase = 0; // 0 giriş, 1 oyun, 2 sonuç
  double _left = _len;
  Timer? _tm;
  Timer? _nextQuestion;
  double _penalties = 0;
  Question? _q;
  String? _lastId;
  int _qn = 0;
  int? _picked;
  bool _lock = false;
  int _score = 0, _combo = 0, _maxCombo = 0;
  int _flash = 0;
  bool _flashOk = true;
  int _xp = 0;
  bool _record = false;
  int _prevBest = 0;

  /// Yalnızca testler/tanıtım videosu için: sorunun doğru cevabının metni.
  @visibleForTesting
  String get debugAnswerText => _q == null ? '' : _q!.options[_q!.answer];

  @override
  void initState() {
    super.initState();
    Audio.duck(true);
  }

  @override
  void dispose() {
    _tm?.cancel();
    _nextQuestion?.cancel();
    Audio.duck(false);
    super.dispose();
  }

  void _start() {
    if (_phase == 1 || _pool.length < 2) return;
    setState(() {
      _phase = 1;
      _penalties = 0;
      _left = _len;
      _score = 0;
      _combo = 0;
      _maxCombo = 0;
      _record = false;
      _prevBest = Progress.i.blitzBest;
    });
    _next();
    _tm?.cancel();
    _tm = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!mounted) return;
      // Geciken karelerde atlanan tikleri de say, küsurat hatası birikmesin.
      setState(() => _left = _len - timer.tick / 10 - _penalties);
      if (_left <= 0) _end();
    });
  }

  void _next() {
    var r = _pool[_rnd.nextInt(_pool.length)];
    if (_pool.length > 1) {
      while (r.id == _lastId) {
        r = _pool[_rnd.nextInt(_pool.length)];
      }
    }
    _lastId = r.id;
    setState(() {
      _q = _rnd.nextInt(4) == 0 ? _qb.clue(r) : _qb.nameFromStrip(r);
      _qn++;
      _picked = null;
      _lock = false;
    });
  }

  void _answer(int i) {
    final q = _q;
    if (_lock || q == null || _phase != 1) return;
    final ok = i == q.answer;
    Progress.i.recordAnswer(q.tag, ok);
    setState(() {
      _lock = true;
      _picked = i;
      _flash++;
      _flashOk = ok;
      if (ok) {
        _score++;
        _combo++;
        if (_combo > _maxCombo) _maxCombo = _combo;
      } else {
        _combo = 0;
        _penalties += _penalty;
        _left -= _penalty;
      }
    });
    if (ok) {
      Audio.combo(_combo);
      Progress.i.noteCombo(_combo);
      Progress.i.questAdd('correct', 1);
    } else {
      Audio.wrong();
    }
    if (_left <= 0) {
      _end();
      return;
    }
    _nextQuestion = Timer(Duration(milliseconds: ok ? 260 : 650), () {
      if (mounted && _phase == 1) _next();
    });
  }

  Future<void> _end() async {
    if (_phase != 1) return;
    _tm?.cancel();
    _nextQuestion?.cancel();
    final lastQuestion = _qn;
    final xp = 5 + _score * 2 + (_maxCombo >= 8 ? 10 : 0);
    setState(() {
      _phase = 2;
      _left = 0;
      _xp = xp;
    });
    final record = await Progress.i.finishBlitz(_score, xp);
    Cloud.sync();
    Reminders.schedule();
    if (!mounted || _phase != 2 || _qn != lastQuestion) return;
    if (record && _score > 0) {
      Audio.celebrate();
    } else {
      Audio.complete();
    }
    setState(() => _record = record && _score > 0);
  }

  @override
  Widget build(BuildContext context) {
    final frac = (_left / _len).clamp(0.0, 1.0).toDouble();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final barColor = _left <= 10 && _phase == 1 ? C.heartDark : C.heart;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(children: [
        if (_phase == 2 && _record && !reduceMotion) const Positioned.fill(child: Confetti()),
        SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 16, 6),
              child: Row(children: [
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 30, color: C.inkSoft),
                  onPressed: () {
                    _tm?.cancel();
                    _nextQuestion?.cancel();
                    Navigator.of(context).pop();
                  },
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(Corners.control),
                    child: LinearProgressIndicator(value: _phase == 0 ? 1 : frac, minHeight: Space.sm, backgroundColor: C.line, valueColor: AlwaysStoppedAnimation(barColor)),
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(Icons.timer_rounded, color: C.inkSoft, size: 24),
                const SizedBox(width: 2),
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 36),
                  child: Text('${_left.ceil().clamp(0, 99)}', style: ts(19, 900, _left <= 10 && _phase == 1 ? C.heartDark : C.ink)),
                ),
              ]),
            ),
            Expanded(child: switch (_phase) { 0 => _intro(), 1 => _game(), _ => _result() }),
          ]),
        ),
        if (_phase == 1 && !reduceMotion) Positioned.fill(child: AnswerFlash(id: _flash, ok: _flashOk)),
      ]),
    );
  }

  Widget _intro() {
    return ListView(padding: const EdgeInsets.fromLTRB(20, 16, 20, 20), children: [
      Row(children: [
        const Sticker('m_flame', size: 104, float: true),
        const SizedBox(width: 6),
        Expanded(
          child: Bubble(
            child: Text(
              t('60 saniyede tanıyabildiğin kadar ritim tanı. Her yanlış cevapta süren 3 saniye kısalır. Art arda doğru cevap vererek kombo yapabilirsin.', 'Name as many rhythms as you can in 60 seconds! A wrong answer costs 3 seconds, so build combos!'),
              style: ts(16, 800, C.ink, 1.3),
            ),
          ),
        ),
      ]),
      const SizedBox(height: 22),
      Panel(
        color: const Color(0xFFFFF3D1),
        border: const Color(0xFFFFDC85),
        child: Row(children: [
          const Icon(Icons.emoji_events_rounded, color: C.sunDark, size: 36),
          const SizedBox(width: 12),
          Expanded(child: Text(t('Rekorun', 'Your record'), style: ts(17, 900, const Color(0xFF8A6100)))),
          Text('${Progress.i.blitzBest}', style: ts(30, 900, C.sunDark)),
        ]),
      ),
      const SizedBox(height: 12),
      Text(t('Bu turda öğrendiğin {0} ritimden sorular var. Yeni ritimler öğrendikçe onlar da tura eklenir.', 'Questions come from the {0} rhythms you have learned. More lessons, tougher rounds!', [_pool.length]), style: Txt.bodySoft),
      const SizedBox(height: 24),
      PuffButton(color: C.heart, shadow: C.heartDark, onTap: _pool.length >= 2 ? _start : null, child: Text(t('BAŞLA', 'START'))),
    ]);
  }

  Widget _game() {
    final q = _q;
    if (q == null) return const SizedBox.shrink();
    return ListView(key: ValueKey('blitz-$_qn'), padding: const EdgeInsets.fromLTRB(20, 6, 20, 20), children: [
      Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
        Text(t('Skor', 'Score'), style: Txt.small),
        TweenAnimationBuilder<double>(
          key: ValueKey(_score),
          tween: Tween(begin: 1.4, end: 1),
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : studyTransition,
          curve: Curves.easeOut,
          builder: (_, s, child) => Transform.scale(scale: s, child: child),
          child: Text('$_score', style: ts(30, 900, C.heart, 1)),
        ),
        if (_combo >= 2) ComboFlame(combo: _combo),
        if (_picked != null && _picked != q.answer) ...[
          Text('-3 ${t('sn', 's')}', style: ts(18, 900, C.heart)),
        ],
      ]),
      const SizedBox(height: 10),
      RhythmNameText(q.prompt, rhythmId: q.promptRhythmId, findMentions: true, style: ts(17, 800, C.ink, 1.3)),
      const SizedBox(height: 12),
      if (q.kind == QKind.strip) ...[
        EcgStrip(key: ValueKey('b$_qn'), rhythmId: q.stripId!, seed: q.seed, window: q.window, height: 150, animateIn: false),
        const SizedBox(height: 12),
      ],
      for (var i = 0; i < q.options.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _BlitzOpt(
            text: q.options[i],
            rhythmId: q.optionRhythmId(i),
            state: _picked == null ? 0 : (i == q.answer ? 2 : (i == _picked ? 3 : 4)),
            onTap: () => _answer(i),
          ),
        ),
    ]);
  }

  Widget _result() {
    return ListView(padding: const EdgeInsets.fromLTRB(24, 10, 24, 24), children: [
      Center(child: Sticker(_record ? 'm_trophy' : _score > 0 ? 'm_party' : 'm_sad', size: 170, float: true)),
      const SizedBox(height: 8),
      Text(_record ? t('YENİ REKOR!', 'NEW RECORD!') : t('Süre doldu!', 'Time’s up!'), style: Txt.h1, textAlign: TextAlign.center),
      const SizedBox(height: 4),
      Text(
        _record
            ? t('Önceki rekorun {0}. Şimdi {1} puana ulaştın!', 'Your old record was {0}. The bar is now {1}!', [_prevBest, _score])
            : t('Rekorun {0}. {1} doğru daha ve yeni rekor senin!', 'Your record is {0}. {1} more and the record is yours!', [Progress.i.blitzBest, max(1, Progress.i.blitzBest - _score + 1)]),
        style: Txt.bodySoft,
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 18),
      Row(children: [
        _Mini(t('Skor', 'Score'), _score, Icons.monitor_heart_rounded, C.heart),
        const SizedBox(width: 10),
        _Mini(t('En uzun kombo', 'Best combo'), _maxCombo, Icons.local_fire_department_rounded, C.orangeDark),
        const SizedBox(width: 10),
        _Mini('XP', _xp, Icons.bolt_rounded, C.sunDark, prefix: '+'),
      ]),
      if (_record) ...[const SizedBox(height: 14), const ChestCard()],
      const SizedBox(height: 22),
      PuffButton(color: C.heart, shadow: C.heartDark, onTap: _start, child: Text(t('BİR DAHA!', 'AGAIN!'))),
      if (_score > 0) ...[
        const SizedBox(height: 10),
        PuffButton(
          color: C.grape,
          shadow: C.grapeDark,
          onTap: () => copyShare(context, challengeText(_score)),
          child: Text(t('ARKADAŞINA MEYDAN OKU', 'CHALLENGE A FRIEND')),
        ),
      ],
      const SizedBox(height: 6),
      TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(t('BİTİR', 'DONE'), style: ts(15, 900, C.inkSoft, 1, .8))),
    ]);
  }
}

class _Mini extends StatelessWidget {
  const _Mini(this.label, this.value, this.icon, this.color, {this.prefix = ''});
  final String label, prefix;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(color: Color.lerp(color, Colors.white, .88), borderRadius: BorderRadius.circular(18), border: Border.all(color: color, width: 2)),
        child: Column(children: [
          Icon(icon, color: color, size: 26),
          CountUp(value: value, prefix: prefix, style: ts(22, 900, color)),
          Text(label, style: ts(11.5, 800, color), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
        ]),
      ),
    );
  }
}

class _BlitzOpt extends StatelessWidget {
  const _BlitzOpt({required this.text, this.rhythmId, required this.state, required this.onTap});
  final String text;
  final String? rhythmId;
  final int state; // 0 boş, 2 doğru, 3 yanlış, 4 soluk
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final border = switch (state) { 2 => C.mint, 3 => C.heart, _ => C.line };
    final bg = switch (state) { 2 => C.mintBg, 3 => C.heartBg, _ => Colors.white };
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 120),
        opacity: state == 4 ? .5 : 1,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: 2.4),
            boxShadow: [BoxShadow(color: border, offset: const Offset(0, 3))],
          ),
          child: RhythmNameText(text, rhythmId: rhythmId, findMentions: true, style: ts(16, 800, C.ink, 1.25)),
        ),
      ),
    );
  }
}
