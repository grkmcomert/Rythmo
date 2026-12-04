import 'package:flutter/material.dart';
import 'l10n.dart';
import 'rhythm_name.dart';
import 'rhythms.dart';
import 'strip.dart';
import 'theme.dart';

class RhythmComparison extends StatelessWidget {
  const RhythmComparison({super.key, required this.rhythm, required this.other, this.atlasDetail = false});
  final Rhythm rhythm, other;
  final bool atlasDetail;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (atlasDetail)
        Text(t('Benzer ritimle karşılaştırma', 'Similar rhythm comparison'), style: Txt.h3)
      else Text(t('İki şeride bak. Hangi bulgu ritimleri birbirinden ayırıyor?',
          'Study both strips. Which finding changes your interpretation?'), style: Txt.body),
      if (!rhythm.identifiable || !other.identifiable)
        RhythmNameText(t('Nabızsız elektriksel aktivite örneğinde hasta yanıt vermiyor ve nabız alınamıyor. Şeridi bu bulgularla birlikte değerlendir.',
            'In the pulseless electrical activity example the patient is unresponsive and has no pulse. Interpret the strip alongside this finding.'), rhythmId: 'pea', style: Txt.small),
      const SizedBox(height: Space.md),
      LayoutBuilder(builder: (context, constraints) {
        final narrow = constraints.maxWidth < 340 || MediaQuery.textScalerOf(context).scale(15) > 19;
        if (narrow) {
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _sample(rhythm),
            const SizedBox(height: Space.md),
            _sample(other),
          ]);
        }
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: _sample(rhythm)),
          const SizedBox(width: Space.sm),
          Expanded(child: _sample(other)),
        ]);
      }),
      if (!atlasDetail) ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: Text(t('Bulguları karşılaştır', 'Compare the findings'), style: Txt.h3),
        children: [
          for (final r in [rhythm, other])
            Padding(
              padding: const EdgeInsets.only(bottom: Space.md),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                RhythmNameText.rhythm(r, style: Txt.small.copyWith(color: C.englishName)),
                const SizedBox(height: Space.xs),
                RhythmNameText(r.clue, findMentions: true, style: Txt.body),
              ]),
            ),
        ],
      ),
    ]);
  }

  Widget _sample(Rhythm r) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    EcgStrip(rhythmId: r.id, seed: 2, window: 6, height: 104, label: false, animateIn: false),
    const SizedBox(height: Space.sm),
    RhythmNameText.rhythm(r, style: Txt.h3),
    if (atlasDetail) Padding(
      padding: const EdgeInsets.only(top: Space.xs),
      child: RhythmNameText(r.clue, findMentions: true, style: Txt.body),
    ),
  ]);
}
