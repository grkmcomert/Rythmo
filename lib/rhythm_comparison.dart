import 'package:flutter/material.dart';
import 'l10n.dart';
import 'lesson_copy.dart';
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
      const SizedBox(height: Space.md),
      LayoutBuilder(builder: (context, constraints) {
        final narrow = constraints.maxWidth < 600 || MediaQuery.textScalerOf(context).scale(15) > 19;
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
    ]);
  }

  Widget _sample(Rhythm r) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    EcgStrip(rhythmId: r.id, seed: 2, window: 6, height: 104, label: false, animateIn: false, allowZoom: true),
    const SizedBox(height: Space.sm),
    RhythmNameText.rhythm(r, style: Txt.h3),
    if (rhythm.id == 'pea')
      Text(r.id == 'pea' ? t('Nabız yok', 'No pulse') : t('Nabız var', 'Pulse present'), style: Txt.small),
    if (rhythm.id == 'polyVT' && (r.id == 'torsades' || r.id == 'polyVT'))
      Text(episodeQt(r.id), style: Txt.small),
  ]);
}
