import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'ads.dart';
import 'audio.dart';
import 'badges.dart';
import 'cloud.dart';
import 'config.dart';
import 'course.dart';
import 'extras.dart';
import 'l10n.dart';
import 'lang_picker.dart';
import 'names.dart';
import 'protocols.dart';
import 'reminders.dart';
import 'rhythms.dart';
import 'screens_atlas.dart';
import 'screens_home.dart';
import 'screens_pro.dart';
import 'state.dart';
import 'theme.dart';
import 'usage.dart';

List<String> get _titles => [
      t('Kalp Dinleyicisi', 'Heart Listener'),
      t('Ritim Çırağı', 'Rhythm Apprentice'),
      t('EKG Stajyeri', 'ECG Intern'),
      t('Monitör Avcısı', 'Monitor Hunter'),
      t('Ritim Ustası', 'Rhythm Master'),
      t('Efsane Paramedik', 'Legendary Medic'),
    ];

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  /// Dil değişti: tüm ekranları yeni dilde yeniden kur.
  void _reload(BuildContext context) {
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(fadeRoute(const HomeShell(initialTab: 4)), (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Progress.i,
      builder: (context, _) {
        final p = Progress.i;
        final title = _titles[(p.level - 1).clamp(0, _titles.length - 1).toInt()];
        final learned = learnedRhythms().length;
        final earned = earnedMedalIds();
        final shown = p.pro ? earned.length : kMedals.where((m) => m.teaser && earned.contains(m.id)).length;
        // Rozet ekranıyla aynı payda: ücretsiz kullanıcı yalnızca ücretsiz rozetleri görür.
        final medalTotal = p.pro ? kMedals.length : kMedals.where((m) => m.teaser).length;
        // Ad değiştirme Pro özelliği; Pro ipuçları gizliyken dokunulunca hiçbir şey olmayan kalem gösterilmez.
        final canEditName = p.pro || proHintsVisible;
        return ListView(padding: const EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, Space.xl), children: [
          if (!kIsWeb && (p.pro || proHintsVisible)) ...[_ProCard(pro: p.pro), const SizedBox(height: 16)],
          Panel(
            raised: false,
            radius: Corners.card,
            padding: const EdgeInsets.all(Space.lg),
            child: Column(children: [
              const Sticker('m_doctor', size: 110, float: true),
              const SizedBox(height: Space.sm),
              GestureDetector(
                onTap: !canEditName
                    ? null
                    : () async {
                        if (await changeName(context)) Audio.tap();
                      },
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Flexible(child: Text(p.name.isEmpty ? '-' : p.name, style: Txt.h2, overflow: TextOverflow.ellipsis)),
                  if (canEditName) ...[
                    const SizedBox(width: 6),
                    p.pro ? const Icon(Icons.edit_rounded, size: 18, color: C.inkSoft) : const ProTag(small: true),
                  ],
                ]),
              ),
              if (p.pro && !kIsWeb) ...[const SizedBox(height: 6), const ProTag()],
              const SizedBox(height: 2),
              Text('$title  ·  ${t('Seviye', 'Level')} ${p.level}', style: Txt.bodySoft.copyWith(color: C.englishName), textAlign: TextAlign.center),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(value: p.levelXp / 120, minHeight: 12, backgroundColor: C.line, valueColor: const AlwaysStoppedAnimation(C.heart)),
              ),
              const SizedBox(height: 6),
              Text(t('Sonraki seviyeye doğru: {0}/120 XP', '{0}/120 XP to the next level', [p.levelXp]), style: Txt.small.copyWith(color: C.englishName), textAlign: TextAlign.center),
            ]),
          ),
          const SizedBox(height: 16),
          Row(children: [
            _Tile(Icons.bolt_rounded, C.sunDark, '${p.xp}', t('Toplam XP', 'Total XP')),
            const SizedBox(width: 12),
            _Tile(Icons.local_fire_department_rounded, C.orange, '${p.shownStreak}', t('Gün serisi', 'Day streak')),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            _Tile(Icons.check_circle_rounded, C.mintDark, '${p.doneCount}/${kAllLessons.length}', t('Ders', 'Lessons')),
            const SizedBox(width: 12),
            _Tile(Icons.monitor_heart_rounded, C.heart, '$learned/${kRhythms.length}', t('Öğrenilen ritim', 'Rhythms learned')),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            _Tile(Icons.whatshot_rounded, C.orangeDark, '${p.bestCombo}', t('En uzun kombo', 'Best combo')),
            const SizedBox(width: 12),
            _Tile(Icons.timer_rounded, C.heartDark, '${p.blitzBest}', t('60 saniye rekoru', '60s record')),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            _Tile(Icons.ac_unit_rounded, C.skyDark, '${p.freezes}/${Progress.maxFreezes}', t('Seri koruma', 'Streak freezes')),
            const SizedBox(width: 12),
            _Tile(Icons.favorite_rounded, const Color(0xFFE5A100), '${p.goldHearts}/${Progress.maxGoldHearts}', t('Altın kalp', 'Golden hearts')),
          ]),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () {
              Audio.tap();
              Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const BadgesScreen()));
            },
            child: Panel(
              raised: false,
              radius: Corners.card,
              child: Row(children: [
                const Icon(Icons.military_tech_rounded, color: C.sunDark, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Wrap(spacing: Space.sm, runSpacing: Space.xs, crossAxisAlignment: WrapCrossAlignment.center, children: [
                      Text(t('Rozetler', 'Badges'), style: Txt.h3),
                      if (proHintsVisible) const ProTag(),
                    ]),
                    Text((p.pro || !proHintsVisible) ? t('Kazandığın rozetler: {0}/{1}', '{0}/{1} earned', [shown, medalTotal]) : t('Koleksiyon Pro ile açılır', 'The collection unlocks with Pro'), style: Txt.small),
                  ]),
                ),
                const Icon(Icons.chevron_right_rounded, color: C.inkSoft, size: 28),
              ]),
            ),
          ),
          const SizedBox(height: 22),
          Text(t('Ayarlar', 'Settings'), style: Txt.h3),
          const SizedBox(height: 10),
          Panel(
            raised: false,
            radius: Corners.card,
            padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md),
            child: Row(children: [
              const Icon(Icons.language_rounded, color: C.inkSoft, size: 26),
              const SizedBox(width: 12),
              Expanded(child: Text(t('Dil', 'Language'), style: Txt.body)),
              LangButton(onChanged: () => _reload(context)),
            ]),
          ),
          const SizedBox(height: 12),
          Panel(
            raised: false,
            radius: Corners.card,
            padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.sm),
            child: Column(children: [
              _Switch(t('Ses efektleri', 'Sound effects'), Icons.volume_up_rounded, p.sfx, (v) => p.setFlag('sfx', v)),
              if (p.sfx) _Slide(value: p.sfxVol, onChanged: (v) => p.setVolume('sfxVol', v), onEnd: (_) => Audio.tap()),
              _Switch(t('Müzik', 'Music'), Icons.music_note_rounded, p.music, (v) => Audio.setMusic(v)),
              if (p.music)
                _Slide(
                  value: p.musicVol,
                  onChanged: (v) {
                    p.setVolume('musicVol', v);
                    Audio.applyMusicVolume();
                  },
                ),
              _Switch(t('Titreşim', 'Vibration'), Icons.vibration_rounded, p.haptics, (v) => p.setFlag('haptics', v)),
              _Switch(kIsWeb ? t('Sekme açıkken hatırlat (19:00)', 'Remind while this tab is open (7 PM)') : t('Günlük hatırlatma (19:00)', 'Daily reminder (7 PM)'), Icons.notifications_active_rounded, p.reminders, (v) => Reminders.setEnabled(v), last: kIsWeb),
              if (!kIsWeb)
                AnimatedBuilder(
                  animation: Usage.i,
                  builder: (_, __) => _Switch(t('Kullanım istatistiklerini paylaş', 'Share usage statistics'), Icons.insights_rounded, Usage.i.on, (v) => Usage.i.choose(v), last: true),
                ),
            ]),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ProtocolScreen())),
            child: Panel(
              raised: false,
              radius: Corners.card,
              padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md),
              child: Row(children: [
                const Icon(Icons.rule_rounded, color: C.inkSoft, size: 26),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t('Resüsitasyon protokolü', 'Resuscitation protocol'), style: Txt.body),
                    Text(protocolLabel, style: Txt.small),
                  ]),
                ),
                const Icon(Icons.chevron_right_rounded, color: C.inkSoft, size: 28),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          Center(child: TextButton(onPressed: () => openSources(context), child: Text(t('Kaynaklar ve tıbbi referanslar', 'Sources and medical references'), style: ts(14, 800, C.inkSoft)))),
          if (Cfg.privacyUrl.isNotEmpty)
            Center(child: TextButton(onPressed: () => openLink(Cfg.privacyUrl), child: Text(t('Gizlilik Politikası', 'Privacy Policy'), style: ts(14, 800, C.inkSoft)))),
          AnimatedBuilder(
            animation: Ads.i,
            builder: (_, __) => Ads.i.privacyOptionsRequired && !p.pro
                ? Center(child: TextButton(onPressed: Ads.i.showPrivacyOptions, child: Text(t('Reklam gizlilik tercihleri', 'Ad privacy choices'), style: ts(14, 800, C.inkSoft))))
                : const SizedBox.shrink(),
          ),
          Center(
            child: TextButton(
              onPressed: () => _confirmReset(context),
              child: Text(t('İLERLEMEYİ VE SIRALAMA KAYDIMI SİL', 'DELETE MY PROGRESS AND LEADERBOARD ENTRY'), style: ts(13, 900, C.heart, 1, .6), textAlign: TextAlign.center),
            ),
          ),
          if (Cloud.uid != null)
            Center(
              child: TextButton(
                onPressed: () => copyShare(context, Cloud.uid!, measure: false),
                child: Text('${t('Destek kimliği', 'Support ID')}: ${Cloud.uid!.substring(0, 8)}…', style: ts(12.5, 800, C.inkSoft)),
              ),
            ),
          const SizedBox(height: 6),
          Text(kClinicNote, style: ts(12.5, 700, C.inkSoft, 1.4), textAlign: TextAlign.center),
        ]);
      },
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Sticker('m_sad', size: 110),
            const SizedBox(height: 8),
            Text(t('İlerlemeni silmek istiyor musun?', 'Delete everything?'), style: Txt.h3),
            const SizedBox(height: 8),
            Text(
              t('XP’n, serin, tamamladığın dersler ve sıralama kaydın silinecek. Bu işlem geri alınamaz. Pro üyeliğin devam eder.', 'Your XP, streak, finished lessons and leaderboard entry are deleted. There is no undo. Your Pro membership is not affected.'),
              style: Txt.bodySoft,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            PuffButton(onTap: () => Navigator.of(ctx).pop(false), child: Text(t('VAZGEÇ', 'CANCEL'))),
            const SizedBox(height: 6),
            TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(t('EVET, SİL', 'YES, DELETE'), style: ts(14, 900, C.heart, 1, .8))),
          ]),
        ),
      ),
    );
    if (yes == true) {
      await Cloud.deleteMine();
      await Progress.i.reset();
      await Usage.i.reset();
    }
  }
}

class _Slide extends StatelessWidget {
  const _Slide({required this.value, required this.onChanged, this.onEnd});
  final double value;
  final ValueChanged<double> onChanged;
  final ValueChanged<double>? onEnd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 38, bottom: 4),
      child: SliderTheme(
        data: SliderTheme.of(context).copyWith(activeTrackColor: C.heart, inactiveTrackColor: C.line, thumbColor: C.heart, overlayColor: const Color(0x22FF4D6D), trackHeight: 6),
        child: Slider(value: value, onChanged: onChanged, onChangeEnd: onEnd),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.icon, this.color, this.value, this.label);
  final IconData icon;
  final Color color;
  final String value, label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Panel(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(value, style: ts(20, 900, C.ink, 1.1)),
              Text(label, style: ts(12, 800, C.inkSoft, 1.2)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Switch extends StatelessWidget {
  const _Switch(this.label, this.icon, this.value, this.onChanged, {this.last = false});
  final String label;
  final IconData icon;
  final bool value, last;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(border: last ? null : const Border(bottom: BorderSide(color: C.line, width: 1.5))),
      child: Row(children: [
        Icon(icon, color: C.inkSoft, size: 26),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: Txt.body)),
        Switch(
          value: value,
          activeThumbColor: Colors.white,
          activeTrackColor: C.mint,
          inactiveThumbColor: Colors.white,
          inactiveTrackColor: C.lock,
          onChanged: (v) {
            onChanged(v);
            if (v) Audio.tap();
          },
        ),
      ]),
    );
  }
}

class _ProCard extends StatelessWidget {
  const _ProCard({required this.pro});
  final bool pro;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: pro ? null : () => openPaywall(context, 'profile'),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF3A1230), Color(0xFF0E0F24)]),
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [BoxShadow(color: Color(0xFF070C1C), offset: Offset(0, 5))],
        ),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Wrap(spacing: Space.sm, runSpacing: Space.xs, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Text('${Cfg.appName} Pro', style: ts(21, 900, Colors.white)),
                const ProTag(),
              ]),
              const SizedBox(height: 4),
              Text(
                pro
                    ? t('Pro üyeliğin etkin. Tüm içeriği reklamsız kullanabilirsin.', 'Your membership is active. Everything is unlocked, no ads.')
                    : t('Saha notları, tüm bölümler, sınırsız kalp ve reklamsız deneyim.', 'Field notes, all units, unlimited hearts and no ads.'),
                style: ts(13.5, 700, const Color(0xCCFFFFFF), 1.3),
              ),
            ]),
          ),
          Icon(pro ? Icons.verified_rounded : Icons.chevron_right_rounded, color: const Color(0xFFFFC53D), size: 32),
        ]),
      ),
    );
  }
}
