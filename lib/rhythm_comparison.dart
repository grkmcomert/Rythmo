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
      for (final r in [rhythm, other]) ...[
        const SizedBox(height: 12),
        RhythmNameText.rhythm(r, style: ts(15, 900, C.ink)),
        const SizedBox(height: 4),
        EcgStrip(rhythmId: r.id, seed: 2, window: 6, height: 110, label: false, animateIn: false),
        if (atlasDetail) Padding(padding: const EdgeInsets.only(top: 6), child: RhythmNameText(r.clue, findMentions: true, style: Txt.body)),
      ],
      if (!atlasDetail) ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: Text(t('Bulguları karşılaştır', 'Compare the findings'), style: Txt.h3),
        children: [
          for (final r in [rhythm, other])
            ListTile(contentPadding: EdgeInsets.zero, title: RhythmNameText.rhythm(r), subtitle: RhythmNameText(r.clue, findMentions: true, style: Txt.body)),
        ],
      ),
    ]);
  }
}
