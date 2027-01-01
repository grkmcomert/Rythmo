import 'package:flutter/material.dart';
import 'audio.dart';
import 'config.dart';
import 'course.dart';
import 'l10n.dart';
import 'protocols.dart';
import 'rhythm_comparison.dart';
import 'rhythm_deep.dart';
import 'rhythm_name.dart';
import 'rhythms.dart';
import 'screens_pro.dart';
import 'sources.dart';
import 'state.dart';
import 'strip.dart';
import 'synth.dart';
import 'theme.dart';

Color dangerColor(Danger d) => d == Danger.safe ? C.mint : (d == Danger.watch ? C.sun : C.heart);
Color dangerDark(Danger d) => d == Danger.safe ? C.mintDark : (d == Danger.watch ? C.sunDark : C.heartDark);
String dangerLabel(Danger d) => d == Danger.safe ? t('Genelde zararsız', 'Usually harmless') : (d == Danger.watch ? t('Dikkat gerekir', 'Needs attention') : t('Kritik', 'Critical'));

/// Kesinlikle zararsız olanlar (normal sinüs ritmi, solunumla değişen sinüs aritmisi) "genelde" denmeden "Zararsız" yazılır;
/// emin olmadığımız ritimler (PAC, 1. derece AV blok) "Genelde zararsız" kalır.
const kHarmlessIds = {'nsr', 'sinArr'};


String? harmlessLabel(Rhythm r) => r.danger == Danger.safe && kHarmlessIds.contains(r.id) ? t('Zararsız', 'Harmless') : null;


/// Atlasın ücretsiz kısmı: sinüs ritimleri.
const _freeAtlasRhythms = {'nsr', 'sinBrady', 'sinTachy', 'sinArr', 'sinPause'};
class DangerChip extends StatelessWidget {
  const DangerChip(this.d, {super.key, this.label});
  final Danger d;

  /// Verilirse varsayılan etiketin yerine gösterilir.
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.xs),
      decoration: BoxDecoration(color: dangerColor(d).withValues(alpha: .12), borderRadius: BorderRadius.circular(Corners.control)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: dangerColor(d), shape: BoxShape.circle)),
        const SizedBox(width: Space.xs),
        Flexible(child: Text(label ?? dangerLabel(d), style: ts(12, 800, C.ink))),
      ]),
    );
  }
}

class AtlasPage extends StatelessWidget {
  const AtlasPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(animation: Progress.i, builder: (context, _) => _build(context));
  }

  Widget _build(BuildContext context) {
    final groups = <String>[];
    for (final r in kRhythms) {
      if (!groups.contains(r.group)) groups.add(r.group);
    }
    final learned = learnedRhythms();
    final have = kRhythms.where((r) => learned.contains(r.id)).length;
    final total = kRhythms.length;
    final children = <Widget>[
      Row(children: [
        Expanded(child: Text(t('Ritim Atlası', 'Rhythm Atlas'), style: Txt.h1)),
        const Sticker('m_book', size: 96, float: true),
      ]),
      const SizedBox(height: Space.sm),
      _CollectionBar(have: have, total: total),
      const SizedBox(height: Space.xl),
    ];
    for (final g in groups) {
      final inGroup = kRhythms.where((x) => x.group == g).toList();
      final got = inGroup.where((r) => learned.contains(r.id)).length;
      children.add(Padding(
        padding: const EdgeInsets.only(top: Space.sm, bottom: Space.md),
        child: Row(children: [
          Expanded(child: Text(g, style: Txt.h3)),
          Text('$got/${inGroup.length}', style: ts(14, 900, C.englishName)),
          if (got == inGroup.length) const Padding(padding: EdgeInsets.only(left: 4), child: Icon(Icons.verified_rounded, color: C.mint, size: 20)),
        ]),
      ));
      for (final r in inGroup) {
        children.add(Padding(padding: const EdgeInsets.only(bottom: Space.md), child: _AtlasTile(r: r, learned: learned.contains(r.id))));
      }
    }
    return ListView(padding: const EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, Space.xl), children: children);
  }
}

/// Koleksiyon ilerlemesi: kaç ritim toplandı.
class _CollectionBar extends StatelessWidget {
  const _CollectionBar({required this.have, required this.total});
  final int have, total;

  @override
  Widget build(BuildContext context) {
    final left = total - have;
    return Panel(
      raised: false,
      radius: Corners.card,
      padding: const EdgeInsets.all(Space.lg),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.collections_bookmark_rounded, color: C.grapeDark, size: 24),
          const SizedBox(width: Space.sm),
          Expanded(child: Text(t('Koleksiyon', 'Collection'), style: Txt.h3)),
          Text('$have/$total', style: Txt.h3),
        ]),
        const SizedBox(height: Space.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(Corners.control),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: total == 0 ? 0 : have / total),
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : studyTransition,
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => LinearProgressIndicator(value: v, minHeight: Space.sm, backgroundColor: C.line, valueColor: const AlwaysStoppedAnimation(C.grape)),
          ),
        ),
        if (left <= 3) ...[
          const SizedBox(height: Space.sm),
          Text(
            left == 0
                ? t('Tam koleksiyon! Tüm ritimleri topladın.', 'Full collection! You have collected every rhythm.')
                : enForm(t('Tam koleksiyona sadece {0} ritim kaldı!', 'Only {0} rhythms left for the full collection!', [left]), left,
                    one: 'Only 1 rhythm left for the full collection!'),
            style: Txt.small.copyWith(color: C.englishName),
          ),
        ],
      ]),
    );
  }
}

/// Şok verilen (defibrilasyon) ritimlerin yanındaki elektrik işareti.
class ShockBolt extends StatelessWidget {
  const ShockBolt({super.key, this.size = 20});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: t('Şok verilir', 'Shockable'),
      child: Icon(Icons.electric_bolt_rounded, color: C.sunDark, size: size),
    );
  }
}

class _AtlasTile extends StatelessWidget {
  const _AtlasTile({required this.r, this.learned = true});
  final Rhythm r;

  /// Koleksiyon durumunu metin ve simge bildirir.
  final bool learned;

  @override
  Widget build(BuildContext context) {
    final header = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: RhythmNameText.rhythm(r, style: Txt.h3)),
        const SizedBox(width: Space.sm),
        Icon(learned ? Icons.check_circle_rounded : Icons.chevron_right_rounded,
            color: learned ? C.grapeDark : C.englishName, size: 20,
            semanticLabel: learned ? t('Toplandı', 'Collected') : null),
      ]),
      const SizedBox(height: Space.sm),
      Wrap(spacing: Space.sm, runSpacing: Space.xs, crossAxisAlignment: WrapCrossAlignment.center, children: [
        DangerChip(r.danger, label: harmlessLabel(r)),
        if (isShockable(r.id)) const ShockBolt(),
        if (!learned) Text(t('Toplanmadı', 'Not collected'), style: Txt.small.copyWith(color: C.englishName)),
      ]),
    ]);
    final trace = EcgStrip(rhythmId: r.id, seed: 4, height: 76, animateIn: false,
        label: false, replayOnTap: false, radius: Corners.control,
        window: (r.window * 0.6).clamp(2.4, 4.5).toDouble());
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(Corners.card),
      child: InkWell(
        borderRadius: BorderRadius.circular(Corners.card),
        onTap: () async {
          // Sinüs ritimleri ücretsiz; diğerleri Pro ama listede belirtilmez, dokununca paywall açılır.
          if (!Progress.i.pro && !_freeAtlasRhythms.contains(r.id)) {
            await openPaywall(context, 'atlas');
            if (!context.mounted || !Progress.i.pro) return;
          } else {
            Audio.tap();
          }
          Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => RhythmDetailScreen(r: r)));
        },
        child: Padding(
          padding: const EdgeInsets.all(Space.md),
          child: LayoutBuilder(builder: (context, constraints) {
            final roomy = constraints.maxWidth >= 350 && MediaQuery.textScalerOf(context).scale(16) < 21;
            return roomy
                ? Row(children: [SizedBox(width: 104, child: trace), const SizedBox(width: Space.md), Expanded(child: header)])
                : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [header, const SizedBox(height: Space.md), trace]);
          }),
        ),
      ),
    );
  }
}

class RhythmDetailScreen extends StatefulWidget {
  const RhythmDetailScreen({super.key, required this.r});
  final Rhythm r;

  @override
  State<RhythmDetailScreen> createState() => _RhythmDetailScreenState();
}

class _RhythmDetailScreenState extends State<RhythmDetailScreen> {
  @override
  void initState() {
    super.initState();
    // Farklı görünümler kartta gösterildi: bu ritim artık varyantlı şeritlerle sorulabilir.
    if (widget.r.variants.length > 1) Progress.i.markVariantsSeen(widget.r.id);
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.r;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: C.bg,
        surfaceTintColor: C.bg,
        elevation: 0,
        leading: BackButton(color: C.englishName),
        title: Row(mainAxisSize: MainAxisSize.min, children: [
          Flexible(child: Text(t('Ritim kartı', 'Rhythm card'), style: Txt.h3)),
          if (isShockable(r.id)) ...[const SizedBox(width: Space.xs), const ShockBolt(size: 22)],
        ]),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.lg, Space.xl),
        children: [RhythmCard(r: r, fieldIncluded: _freeAtlasRhythms.contains(r.id))],
      ),
    );
  }
}

/// Ritmin tam kartı. Üstte şerit, ad ve özet; altında dört sekme: Tanı, Anla, Sahada, Kaynak.
/// Türkçe arayüzde ritmin İngilizce tam adı da Türkçe adın altında gösterilir.
/// [showClue] açıkken tek cümlelik tarif de gösterilir (derste sorulan her şey burada öğretilir).
class RhythmCard extends StatefulWidget {
  const RhythmCard({
    super.key,
    required this.r,
    this.showClue = false,
    this.fieldIncluded = false,
  });
  final Rhythm r;
  final bool showClue;
  final bool fieldIncluded;

  @override
  State<RhythmCard> createState() => _RhythmCardState();
}

enum _CardTab { identify, understand, field, sources }

class _RhythmCardState extends State<RhythmCard> {
  _CardTab _tab = _CardTab.identify;

  void _go(_CardTab tab) {
    Audio.tap();
    setState(() => _tab = tab);
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.r;
    return AnimatedBuilder(
      animation: Progress.i,
      builder: (context, _) {
        final canReadField = widget.fieldIncluded || Progress.i.pro;
        final showField = canReadField;
        final deep = r.field == null ? null : rhythmDeepFor(r.id);
        final tabs = <(_CardTab, String, IconData)>[
          (_CardTab.identify, t('Tanı', 'Identify'), Icons.visibility_rounded),
          if (deep != null) (_CardTab.understand, t('Anla', 'Understand'), Icons.lightbulb_rounded),
          if (showField) (_CardTab.field, t('Sahada', 'Field'), Icons.medical_services_rounded),
          (_CardTab.sources, t('Kaynak', 'Sources'), Icons.verified_rounded),
        ];
        final cur = tabs.any((x) => x.$1 == _tab) ? _tab : _CardTab.identify;
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          RhythmNameText.rhythm(r, style: Txt.h2),
          const SizedBox(height: Space.sm),
          DangerChip(r.danger, label: harmlessLabel(r)),
          const SizedBox(height: Space.lg),
          EcgStrip(rhythmId: r.id, sweep: true, height: 164, seed: 2),
          const SizedBox(height: Space.lg),
          _CardTabBar(tabs: tabs, current: cur, onTap: _go),
          const SizedBox(height: Space.lg),
          if (cur == _CardTab.identify) ..._identify(r),
          if (cur == _CardTab.understand && deep != null) ..._understand(deep),
          if (cur == _CardTab.field) ..._field(r, canRead: canReadField),
          if (cur == _CardTab.sources) ..._sources(r),
        ]);
      },
    );
  }

  List<Widget> _identify(Rhythm r) => [
        RhythmNameText(r.summary, findMentions: true, style: Txt.body),
        const SizedBox(height: Space.lg),
        if (widget.showClue) ...[
          _Callout(title: t('Tek cümlede', 'In one sentence'), text: r.clue),
          const SizedBox(height: Space.md),
        ],
        _SectionCard(
          title: t('Ölçütler', 'Criteria'),
          icon: Icons.straighten_rounded,
          child: Column(children: [
            _Row(t('Hız', 'Rate'), r.rate),
            _Row(t('Düzen', 'Regularity'), r.regular),
            _Row(t('P dalgası', 'P wave'), r.pWave),
            _Row(t('PR aralığı', 'PR interval'), r.pr),
            _Row('QRS', r.qrs, last: true),
          ]),
        ),
        const SizedBox(height: 12),
        _SectionCard(title: t('Nasıl ayırt edersin?', 'How do you tell it apart?'), icon: Icons.visibility_rounded, child: _Bullets(r.tips)),
        if (r.comparison != null) ...[
          const SizedBox(height: 12),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(t('Şeritleri karşılaştır', 'Compare the strips'), style: Txt.h3),
            children: [
              RhythmComparison(rhythm: r, other: r.comparison!, atlasDetail: true),
              const SizedBox(height: Space.sm),
              RhythmNameText(r.trap, findMentions: true, style: Txt.body),
            ],
          ),
        ] else if (r.trap.isNotEmpty) ...[const SizedBox(height: 12), _Callout(title: t('Karıştırma!', 'Avoid this mix-up'), text: r.trap)],
        if (r.variants.length > 1) ...[const SizedBox(height: 12), _VariantsPanel(r: r)],
        const SizedBox(height: 14),
        _SourceNote(keys: criteriaKeysFor(r.id), onTap: () => _go(_CardTab.sources)),
      ];

  List<Widget> _understand(RhythmDeep d) => [
      _Callout(title: t('Aklında tut', 'Remember'), text: d.remember, tone: _CalloutTone.mint),
      const SizedBox(height: 12),
      _SectionCard(title: t('Nasıl oluşur?', 'How does it happen?'), icon: Icons.account_tree_rounded, child: _Bullets(d.how)),
      const SizedBox(height: 12),
      _SectionCard(title: d.causesTitle, icon: Icons.help_outline_rounded, child: _Bullets(d.causes)),
      const SizedBox(height: 12),
      _SectionCard(title: t('Hastada ne görürsün?', 'What might you see in the patient?'), icon: Icons.personal_injury_rounded, child: _Bullets(d.patient)),
    ];

  List<Widget> _field(Rhythm r, {required bool canRead}) => [
        _FieldPanel(r: r, canRead: canRead),
        const SizedBox(height: 14),
        _SourceNote(keys: managementKeysFor(r.id), onTap: () => _go(_CardTab.sources)),
      ];

  List<Widget> _sources(Rhythm r) => [
        VerifyPanel(r: r),
        const SizedBox(height: 12),
        SourcesPanel(sources: sourcesFor(r.id), initiallyOpen: true),
      ];
}

/// On narrow or enlarged layouts labels keep their text size across two rows.
class _CardTabBar extends StatelessWidget {
  const _CardTabBar({required this.tabs, required this.current, required this.onTap});
  final List<(_CardTab, String, IconData)> tabs;
  final _CardTab current;
  final ValueChanged<_CardTab> onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final compact = constraints.maxWidth < 340 || MediaQuery.textScalerOf(context).scale(14) > 17;
      final columns = compact ? 2 : tabs.length;
      final width = (constraints.maxWidth - Space.xs * (columns - 1)) / columns;
      return Wrap(spacing: Space.xs, runSpacing: Space.xs, children: [
        for (final (tab, label, icon) in tabs)
          SizedBox(
            width: width,
            child: Semantics(
              selected: tab == current,
              child: TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: tab == current ? C.heartDark : C.englishName,
                  backgroundColor: tab == current ? C.heartBg : Colors.white,
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: Space.xs, vertical: Space.sm),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Corners.control)),
                  animationDuration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : studyTransition,
                ),
                onPressed: () => onTap(tab),
                child: _TabLabel(icon: icon, label: label),
              ),
            ),
          ),
      ]);
    });
  }
}

/// Sekme yazısı: sığarsa simgenin yanında tek satır; sığmazsa simge üstte, yazı tek satırda küçülür.
/// Uzun dillerde ("Comprendre", "Sur le terrain") kelime ortadan bölünmez.
class _TabLabel extends StatelessWidget {
  const _TabLabel({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final style = DefaultTextStyle.of(context).style;
      final tp = TextPainter(
        text: TextSpan(text: label, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final fits = tp.width + 16 + Space.xs <= c.maxWidth;
      final text = FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1, softWrap: false));
      if (fits) {
        return Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, size: 16), const SizedBox(width: Space.xs), Flexible(child: text)]);
      }
      return Column(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 16), const SizedBox(height: 2), text]);
    });
  }
}

/// Kartın bütün bölümlerinin ortak görünümü: beyaz kutu, solda küçük simge, başlık, madde işaretli içerik.
class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.icon, required this.child, this.trailing});
  final String title;
  final IconData icon;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Panel(
      raised: false,
      radius: Corners.card,
      padding: const EdgeInsets.all(Space.lg),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(color: C.heartBg, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: C.heart, size: 18),
          ),
          const SizedBox(width: 10),
          Flexible(child: Text(title, style: ts(16.5, 900, C.ink))),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ]),
        const SizedBox(height: Space.md),
        child,
      ]),
    );
  }
}

class _Bullets extends StatelessWidget {
  const _Bullets(this.items);
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (var i = 0; i < items.length; i++)
        Padding(
          padding: EdgeInsets.only(bottom: i == items.length - 1 ? 0 : 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Padding(padding: EdgeInsets.only(top: 8), child: Icon(Icons.circle, size: 6, color: C.heart)),
            const SizedBox(width: 10),
            Expanded(child: RhythmNameText(items[i], findMentions: true, style: Txt.body)),
          ]),
        ),
    ]);
  }
}

enum _CalloutTone { sun, mint }

/// Dikkat çekilecek kısa not (karıştırma uyarısı, tek cümlelik tarif, akılda tutma ipucu).
class _Callout extends StatelessWidget {
  const _Callout({required this.title, required this.text, this.tone = _CalloutTone.sun});
  final String title, text;
  final _CalloutTone tone;

  @override
  Widget build(BuildContext context) {
    final mint = tone == _CalloutTone.mint;
    final dark = mint ? C.mintDark : const Color(0xFF8A6100);
    return Panel(
      color: mint ? C.mintBg : const Color(0xFFFFF3D1),
      border: mint ? const Color(0xFFB7E8C5) : const Color(0xFFFFDC85),
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: ts(13.5, 900, dark)),
        const SizedBox(height: 4),
        RhythmNameText(text, findMentions: true, style: ts(15.5, 800, C.ink, 1.35)),
      ]),
    );
  }
}

/// Bölümün altında tek satırlık dayanak notu. Dokununca Kaynak sekmesine götürür.
class _SourceNote extends StatelessWidget {
  const _SourceNote({required this.keys, required this.onTap});
  final List<String> keys;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (keys.isEmpty) return const SizedBox.shrink();
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(padding: EdgeInsets.only(top: 1), child: Icon(Icons.verified_rounded, color: C.mintDark, size: 16)),
        const SizedBox(width: 6),
        Expanded(child: Text('${t('Dayanak', 'Based on')}: ${shortLine(keys)}', style: ts(12.5, 800, C.inkSoft, 1.3))),
        const Icon(Icons.chevron_right_rounded, color: C.inkSoft, size: 18),
      ]),
    );
  }
}

/// Ritmin farklı görünümleri: her varyant kendi şeridi ve notuyla (yalnızca varyant içeriği olan dillerde).
class _VariantsPanel extends StatelessWidget {
  const _VariantsPanel({required this.r});
  final Rhythm r;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: t('Farklı görünümler', 'Rhythm variants'),
      icon: Icons.auto_awesome_motion_rounded,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(t('Aynı ritim her zaman aynı görünmez.', 'The same rhythm can look different.'), style: Txt.small),
        for (var k = 0; k < r.variants.length; k++) ...[
          const SizedBox(height: 14),
          RhythmNameText(r.variants[k].name, findMentions: true, style: ts(15.5, 900, C.ink)),
          const SizedBox(height: 6),
          EcgStrip(key: ValueKey('vg${r.id}$k'), rhythmId: r.id, seed: Synth.variantSeed(r.id, k), height: 110, label: false, animateIn: false),
          const SizedBox(height: 6),
          RhythmNameText(r.variants[k].note, findMentions: true, style: Txt.body),
        ],
      ]),
    );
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
    final duration = MediaQuery.disableAnimationsOf(context) ? Duration.zero : studyTransition;
    return Panel(
      raised: false,
      radius: Corners.card,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        TextButton(
          onPressed: () {
            Audio.tap();
            setState(() => _open = !_open);
          },
          style: TextButton.styleFrom(
            foregroundColor: C.englishName,
            minimumSize: const Size(48, 48),
            padding: EdgeInsets.zero,
          ),
          child: Row(children: [
            const Icon(Icons.menu_book_rounded, color: C.heart, size: 22),
            const SizedBox(width: Space.sm),
            Expanded(child: Text('${t('Kaynaklar', 'Sources')} (${sources.length})', style: Txt.h3)),
            AnimatedRotation(
              turns: _open ? .5 : 0,
              duration: duration,
              child: const Icon(Icons.expand_more_rounded, color: C.inkSoft, size: 26),
            ),
          ]),
        ),
        AnimatedSize(
          duration: duration,
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: !_open
              ? const SizedBox(width: double.infinity)
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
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
              Text(s.cite, style: Txt.small.copyWith(color: C.englishName)),
              const SizedBox(height: 2),
              Text('doi:${s.doi}', style: Txt.small.copyWith(color: C.englishName)),
            ]),
          ),
          const SizedBox(width: 8),
          const Padding(padding: EdgeInsets.only(top: 2), child: Icon(Icons.open_in_new_rounded, color: C.englishName, size: 18)),
        ]),
      ),
    );
  }
}

/// Bir bilginin dayandığı kılavuzları küçük etiketler olarak gösterir. Etikete dokununca kılavuz açılır.
class SourceChips extends StatelessWidget {
  const SourceChips({super.key, required this.keys, this.label});
  final List<String> keys;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final valid = [for (final k in keys) if (kSources.containsKey(k)) k];
    if (valid.isEmpty) return const SizedBox.shrink();
    return Wrap(spacing: 6, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
      if (label != null) Text('$label:', style: ts(12.5, 800, C.inkSoft)),
      for (final k in valid)
        GestureDetector(
          onTap: () {
            Audio.tap();
            openLink(kSources[k]!.url);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: C.line, width: 2)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.verified_rounded, color: C.mintDark, size: 15),
              const SizedBox(width: 4),
              Flexible(child: Text(sourceShort(k) ?? kSources[k]!.title, style: ts(12.5, 800, C.grapeDark))),
            ]),
          ),
        ),
    ]);
  }
}

/// "Bilgi doğruluğu": kartın hangi bölümünün hangi kılavuza dayandığını tek bakışta gösterir.
/// Hiçbir hekim onayı iddia etmez; yalnızca [Cfg.clinicalReview] doluysa gözden geçirme satırı çıkar.
class VerifyPanel extends StatelessWidget {
  const VerifyPanel({super.key, required this.r});
  final Rhythm r;

  @override
  Widget build(BuildContext context) {
    final f = r.field;
    final shock = shockKeysFor(r.id);
    final rows = <(String, List<String>)>[
      (t('Ölçütler ve ayırt etme ipuçları', 'Criteria and recognition tips'), criteriaKeysFor(r.id)),
      (t('Sahada ne yapılır?', 'What do you do in the field?'), managementKeysFor(r.id)),
      if (f != null && f.shock.isNotEmpty && shock.isNotEmpty) (t('Şok ve kardiyoversiyon', 'Shock and cardioversion'), shock),
    ];
    return _SectionCard(
      title: t('Bilgi doğruluğu', 'Where this information comes from'),
      icon: Icons.verified_rounded,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          t('Her bölümün dayandığı kılavuzu burada bulabilirsin. Yayıncı sayfasını açmak için kılavuza dokun.',
              'Each part of this card is based on the guidelines below. Tap a label to open the guideline on the publisher’s page.'),
          style: Txt.small,
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < rows.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: i == rows.length - 1 ? 0 : 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(rows[i].$1, style: ts(14, 900, C.ink)),
              const SizedBox(height: 6),
              SourceChips(keys: rows[i].$2),
            ]),
          ),
        if (Cfg.clinicalReview.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text('${t('Klinik gözden geçirme', 'Clinical review')}: ${Cfg.clinicalReview}', style: ts(13, 800, C.mintDark, 1.3)),
        ],
      ]),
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
          t('{0}\'daki ritim ölçütleri, ayırt etme ipuçları ve saha yaklaşımları aşağıdaki uluslararası kılavuzlardan ve makalelerden derlenmiştir. Her ritmin kartında o ritme ait kaynaklar ayrıca listelenir.',
              'The rhythm criteria, recognition tips and field management in {0} are drawn from the international guidelines and papers below. Each rhythm card also lists its own sources.', [Cfg.appName]),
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

/// "Sahada ne yapılır?" kutusu.
class _FieldPanel extends StatelessWidget {
  const _FieldPanel({required this.r, required this.canRead});
  final Rhythm r;
  final bool canRead;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: canRead ? null : () => openPaywall(context, 'atlas_section'),
      child: _SectionCard(
        title: t('Sahada ne yapılır?', 'What do you do in the field?'),
        icon: Icons.medical_services_rounded,
        trailing: canRead ? null : const ProTag(small: true),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (canRead)
            (r.field != null ? _FieldBody(id: r.id, f: r.field!) : RhythmNameText(r.clinic, findMentions: true, style: Txt.body))
          else
            Row(children: [
              const Icon(Icons.lock_rounded, color: C.heartDark, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  t('Saha notlarını (ilaç, şok ve kalp uyarımı) ve vaka sorularını {0} Pro ile aç.',
                      'How to manage this rhythm in the field (drugs, shocks, pacing) and the case questions unlock with {0} Pro.', [Cfg.appName]),
                  style: ts(14.5, 800, C.heartDark, 1.35),
                ),
              ),
            ]),
          const SizedBox(height: 12),
          Text(kClinicNote, style: ts(12.5, 700, C.inkSoft, 1.35)),
        ]),
      ),
    );
  }
}

/// Saha notu gövdesi: önce kilit bilgi, sonra sırayla adımlar, en sonda sık yapılan hatalar.
class _FieldBody extends StatelessWidget {
  const _FieldBody({required this.id, required this.f});
  final String id;
  final FieldNote f;

  @override
  Widget build(BuildContext context) {
    final guide = shockGuideFor(f.shock);
    final steps = fieldLessonSteps(id, f.steps);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: C.heartBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFFFC3CF), width: 2)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t('Kilit bilgi', 'Key point'), style: ts(13, 900, C.heartDark)),
          const SizedBox(height: 4),
          RhythmNameText(f.key, findMentions: true, style: ts(16, 900, C.ink, 1.35)),
        ]),
      ),
      if (guide != null) ...[const SizedBox(height: 12), _ShockBox(kind: f.shock, guide: guide)],
      const SizedBox(height: 12),
        for (var i = 0; i < steps.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 26, child: Text('${i + 1}.', style: ts(15, 900, C.heartDark))),
              Expanded(child: RhythmNameText(steps[i], findMentions: true, style: Txt.body)),
          ]),
        ),
      if (f.avoid.isNotEmpty) const SizedBox(height: 4),
      for (final a in f.avoid)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Padding(padding: EdgeInsets.only(top: 1), child: Icon(Icons.warning_amber_rounded, color: C.heartDark, size: 19)),
            const SizedBox(width: 6),
            Expanded(child: RhythmNameText(a, findMentions: true, style: ts(14.5, 800, C.heartDark, 1.35))),
          ]),
        ),
    ]);
  }
}

/// "Şok mu, kardiyoversiyon mu?" kutusu: önce tek cümlelik kural, sonra ayrıntılar.
class _ShockBox extends StatelessWidget {
  const _ShockBox({required this.kind, required this.guide});
  final String kind;
  final ShockGuide guide;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFFFFF3D1), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFFFDC85), width: 2)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(shockGuideTitle(kind), style: ts(13, 900, const Color(0xFF8A6100))),
        const SizedBox(height: 4),
        RhythmNameText(guide.rule, findMentions: true, style: ts(15.5, 900, C.ink, 1.35)),
        const SizedBox(height: 8),
        for (final x in guide.points)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Padding(padding: EdgeInsets.only(top: 7), child: Icon(Icons.circle, size: 6, color: Color(0xFF8A6100))),
              const SizedBox(width: 8),
              Expanded(child: RhythmNameText(x, findMentions: true, style: Txt.body)),
            ]),
          ),
      ]),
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

/// Dersin başında ritim kartının ayırıcı bulguyla açılan görünümü.
class RhythmIntro extends StatelessWidget {
  const RhythmIntro({super.key, required this.r});
  final Rhythm r;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.xl),
      children: [RhythmCard(r: r, showClue: true)],
    );
  }
}
