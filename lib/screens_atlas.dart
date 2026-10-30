import 'package:flutter/material.dart';
import 'audio.dart';
import 'config.dart';
import 'l10n.dart';
import 'mascot.dart';
import 'rhythms.dart';
import 'screens_pro.dart';
import 'sources.dart';
import 'state.dart';
import 'strip.dart';
import 'theme.dart';

Color dangerColor(Danger d) => d == Danger.safe ? C.mint : (d == Danger.watch ? C.sun : C.heart);
Color dangerDark(Danger d) => d == Danger.safe ? C.mintDark : (d == Danger.watch ? C.sunDark : C.heartDark);
String dangerLabel(Danger d) => d == Danger.safe ? t('Genelde zararsız', 'Usually harmless') : (d == Danger.watch ? t('Dikkat gerekir', 'Needs attention') : t('Kritik', 'Critical'));

class DangerChip extends StatelessWidget {
  const DangerChip(this.d, {super.key});
  final Danger d;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: dangerColor(d).withValues(alpha: .18), borderRadius: BorderRadius.circular(10)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: dangerColor(d), shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(dangerLabel(d), style: ts(12, 800, dangerDark(d))),
      ]),
    );
  }
}

class AtlasPage extends StatelessWidget {
  const AtlasPage({super.key});

  @override
  Widget build(BuildContext context) {
    final groups = <String>[];
    for (final r in kRhythms) {
      if (!groups.contains(r.group)) groups.add(r.group);
    }
    final children = <Widget>[
      Text(t('Ritim Atlası', 'Rhythm Atlas'), style: Txt.h1),
      const SizedBox(height: 4),
      Text(t('Her ritmin canlı şeridi ve kısa özeti burada. Takıldığında bak, ezberleme.', 'Every rhythm with its live strip and a short summary. Look things up here instead of memorizing.'), style: Txt.bodySoft),
      const SizedBox(height: 12),
      const SourcesLink(),
      const SizedBox(height: 18),
    ];
    for (final g in groups) {
      children.add(Padding(padding: const EdgeInsets.only(top: 6, bottom: 10), child: Text(g, style: Txt.h3)));
      for (final r in kRhythms.where((x) => x.group == g)) {
        children.add(Padding(padding: const EdgeInsets.only(bottom: 12), child: _AtlasTile(r: r)));
      }
    }
    return ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 30), children: children);
  }
}

class _AtlasTile extends StatelessWidget {
  const _AtlasTile({required this.r});
  final Rhythm r;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Audio.tap();
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => RhythmDetailScreen(r: r)));
      },
      child: Panel(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          // Tam pencere 128 piksele sıkışınca kompleksler çizgiye dönüyordu; kısa pencere gerçek oranı korur.
          SizedBox(width: 140, child: EcgStrip(rhythmId: r.id, seed: 4, height: 80, animateIn: false, label: false, radius: 14, window: (r.window * 0.6).clamp(2.4, 4.5).toDouble())),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r.name, style: ts(15.5, 900, C.ink, 1.18), maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Text(r.abbr, style: ts(13, 800, C.heart)),
              const SizedBox(height: 6),
              DangerChip(r.danger),
            ]),
          ),
        ]),
      ),
    );
  }
}

class RhythmDetailScreen extends StatelessWidget {
  const RhythmDetailScreen({super.key, required this.r});
  final Rhythm r;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: C.bg,
        surfaceTintColor: C.bg,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.close_rounded, size: 30, color: C.inkSoft), onPressed: () => Navigator.of(context).pop()),
        title: Text(r.abbr, style: ts(20, 900, C.heart)),
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 36), children: [RhythmCard(r: r)]),
    );
  }
}

/// Ritmin tam kartı: canlı şerit, özellik tablosu, ipuçları ve saha notu.
/// [showClue] açıkken tek cümlelik tarif de gösterilir (derste sorulan her şey burada öğretilir).
class RhythmCard extends StatelessWidget {
  const RhythmCard({super.key, required this.r, this.showClue = false});
  final Rhythm r;
  final bool showClue;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      EcgStrip(rhythmId: r.id, sweep: true, height: 176, seed: 2),
      const SizedBox(height: 16),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Text(r.name, style: Txt.h2)),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(color: C.heartBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: C.heart, width: 2)),
          child: Text(r.abbr, style: ts(14, 900, C.heart)),
        ),
      ]),
      const SizedBox(height: 8),
      DangerChip(r.danger),
      const SizedBox(height: 10),
      Text(r.summary, style: Txt.body),
      if (showClue) ...[
        const SizedBox(height: 14),
        Panel(
          color: const Color(0xFFFFF3D1),
          border: const Color(0xFFFFDC85),
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t('Tek cümlede', 'In one sentence'), style: ts(14, 900, const Color(0xFF8A6100))),
            const SizedBox(height: 4),
            Text(r.clue, style: ts(15.5, 800, C.ink, 1.35)),
          ]),
        ),
      ],
      const SizedBox(height: 16),
      Panel(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(children: [
          _Row(t('Hız', 'Rate'), r.rate),
          _Row(t('Düzen', 'Regularity'), r.regular),
          _Row(t('P dalgası', 'P wave'), r.pWave),
          _Row(t('PR aralığı', 'PR interval'), r.pr),
          _Row('QRS', r.qrs, last: true),
        ]),
      ),
      const SizedBox(height: 16),
      Panel(
        color: C.skyBg,
        border: const Color(0xFFBFE6F6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.visibility_rounded, color: C.skyDark, size: 22),
            const SizedBox(width: 8),
            Text(t('Nasıl ayırt edersin?', 'How do you tell it apart?'), style: ts(17, 900, C.skyDark)),
          ]),
          const SizedBox(height: 10),
          for (final tip in r.tips)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Padding(padding: EdgeInsets.only(top: 2), child: Icon(Icons.check_circle_rounded, color: C.skyDark, size: 20)),
                const SizedBox(width: 8),
                Expanded(child: Text(tip, style: Txt.body)),
              ]),
            ),
        ]),
      ),
      const SizedBox(height: 16),
      FieldPanel(r: r),
      const SizedBox(height: 16),
      SourcesPanel(sources: sourcesFor(r.id)),
    ]);
  }
}

/// Ritmin dayandığı kılavuzlar; her satır DOI bağlantısını açar. Pro kilidinden bağımsız, herkes görür.
/// Kartta kapalı başlar, başlığa dokununca açılır.
class SourcesPanel extends StatefulWidget {
  const SourcesPanel({super.key, required this.sources, this.initiallyOpen = false});
  final List<Source> sources;
  final bool initiallyOpen;

  @override
  State<SourcesPanel> createState() => _SourcesPanelState();
}

class _SourcesPanelState extends State<SourcesPanel> {
  late bool _open = widget.initiallyOpen;

  @override
  Widget build(BuildContext context) {
    final sources = widget.sources;
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            Audio.tap();
            setState(() => _open = !_open);
          },
          child: Row(children: [
            const Icon(Icons.menu_book_rounded, color: C.grapeDark, size: 22),
            const SizedBox(width: 8),
            Expanded(child: Text('${t('Kaynaklar', 'Sources')} (${sources.length})', style: ts(17, 900, C.grapeDark))),
            AnimatedRotation(
              turns: _open ? .5 : 0,
              duration: const Duration(milliseconds: 200),
              child: const Icon(Icons.expand_more_rounded, color: C.grapeDark, size: 26),
            ),
          ]),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: !_open
              ? const SizedBox(width: double.infinity)
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const SizedBox(height: 4),
                  Text(t('Bu bilgiler aşağıdaki kılavuzlara dayanır. Açmak için dokun.', 'This information is based on the guidelines below. Tap to open.'), style: Txt.small),
                  const SizedBox(height: 8),
                  for (var i = 0; i < sources.length; i++) _SourceRow(s: sources[i], last: i == sources.length - 1),
                ]),
        ),
      ]),
    );
  }
}

class _SourceRow extends StatelessWidget {
  const _SourceRow({required this.s, this.last = false});
  final Source s;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Audio.tap();
        openLink(s.url);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(border: last ? null : const Border(bottom: BorderSide(color: C.line, width: 1.5))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.title, style: ts(14, 800, C.ink, 1.3)),
              const SizedBox(height: 3),
              Text(s.cite, style: ts(12.5, 700, C.inkSoft, 1.3)),
              const SizedBox(height: 2),
              Text('doi:${s.doi}', style: ts(12.5, 800, C.skyDark, 1.3)),
            ]),
          ),
          const SizedBox(width: 8),
          const Padding(padding: EdgeInsets.only(top: 2), child: Icon(Icons.open_in_new_rounded, color: C.skyDark, size: 18)),
        ]),
      ),
    );
  }
}

/// Atlas başında ve profilde: tüm kaynakların listesine götüren bağlantı.
class SourcesLink extends StatelessWidget {
  const SourcesLink({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => openSources(context),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.menu_book_rounded, color: C.grapeDark, size: 18),
        const SizedBox(width: 6),
        Flexible(child: Text(t('Kaynaklar ve tıbbi referanslar', 'Sources and medical references'), style: ts(14, 900, C.grapeDark))),
        const Icon(Icons.chevron_right_rounded, color: C.grapeDark, size: 20),
      ]),
    );
  }
}

void openSources(BuildContext context) {
  Audio.tap();
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SourcesScreen()));
}

class SourcesScreen extends StatelessWidget {
  const SourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.bg,
      appBar: AppBar(
        backgroundColor: C.bg,
        surfaceTintColor: C.bg,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.close_rounded, size: 30, color: C.inkSoft), onPressed: () => Navigator.of(context).pop()),
        title: Text(t('Kaynaklar', 'Sources'), style: ts(20, 900, C.heart)),
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 36), children: [
        Text(
          t('${Cfg.appName}\'daki ritim ölçütleri, ayırt etme ipuçları ve saha yaklaşımları aşağıdaki uluslararası kılavuzlardan ve makalelerden derlenmiştir. Her ritmin kartında o ritme ait kaynaklar ayrıca listelenir.',
              'The rhythm criteria, recognition tips and field management in ${Cfg.appName} are drawn from the international guidelines and papers below. Each rhythm card also lists its own sources.'),
          style: Txt.body,
        ),
        const SizedBox(height: 16),
        SourcesPanel(sources: kSources.values.toList(), initiallyOpen: true),
        const SizedBox(height: 16),
        Text(kClinicNote, style: ts(12.5, 700, C.inkSoft, 1.4)),
      ]),
    );
  }
}

/// "Sahada ne yapılır?" kutusu. Tedavi bilgisi Rythmo Pro içeriğidir.
class FieldPanel extends StatelessWidget {
  const FieldPanel({super.key, required this.r});
  final Rhythm r;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Progress.i,
      builder: (context, _) {
        final pro = Progress.i.pro;
        return GestureDetector(
          onTap: pro ? null : () => openPaywall(context),
          child: Panel(
            color: C.heartBg,
            border: const Color(0xFFFFC3CF),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.medical_services_rounded, color: C.heartDark, size: 22),
                const SizedBox(width: 8),
                Flexible(child: Text(t('Sahada ne yapılır?', 'What do you do in the field?'), style: ts(17, 900, C.heartDark))),
                if (!pro) ...[const SizedBox(width: 8), const ProTag(small: true)],
              ]),
              const SizedBox(height: 8),
              if (pro)
                Text(r.clinic, style: Txt.body)
              else
                Row(children: [
                  const Icon(Icons.lock_rounded, color: C.heartDark, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      t('Bu ritimde sahada nasıl yaklaşılacağı (ilaç, şok, pacing) ve vaka soruları ${Cfg.appName} Pro ile açılır.',
                          'How to manage this rhythm in the field (drugs, shocks, pacing) and the case questions unlock with ${Cfg.appName} Pro.'),
                      style: ts(14.5, 800, C.heartDark, 1.35),
                    ),
                  ),
                ]),
              const SizedBox(height: 10),
              Text(kClinicNote, style: ts(12.5, 700, C.inkSoft, 1.35)),
            ]),
          ),
        );
      },
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.last = false});
  final String label, value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(border: last ? null : const Border(bottom: BorderSide(color: C.line, width: 1.5))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 92, child: Text(label, style: Txt.small)),
        Expanded(child: Text(value, style: ts(15, 800, C.ink, 1.3))),
      ]),
    );
  }
}

/// Ders girişinde Pulsi'nin sunduğu "yeni ritim" sayfası.
class RhythmIntro extends StatelessWidget {
  const RhythmIntro({super.key, required this.r});
  final Rhythm r;

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
      Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        const Pulsi(size: 84, mood: PulsiMood.cheer),
        const SizedBox(width: 4),
        Expanded(child: Bubble(child: Text(t('Yeni ritim zamanı! Her şeyi iyi oku, sonra seni sınayacağım.', 'New rhythm time! Read everything carefully, then I’ll quiz you.'), style: ts(15.5, 800, C.ink, 1.3)))),
      ]),
      const SizedBox(height: 16),
      RhythmCard(r: r, showClue: true),
    ]);
  }
}
