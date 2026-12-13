import 'package:flutter/material.dart';
import 'l10n.dart';
import 'strip.dart';
import 'theme.dart';

/// The ECG time axis retains its direction in right-to-left interface locales.
class ReferenceTraceChoices extends StatelessWidget {
  const ReferenceTraceChoices({
    super.key,
    required this.choices,
    required this.selected,
    required this.revealed,
    required this.onSelect,
  });

  final List<String> choices;
  final int? selected, revealed;
  final ValueChanged<int> onSelect;

  // Boundaries between the P wave, QRS complex and T wave of Synth.cleanBeat.
  static const _edges = [.12, .42, .63, .94];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const frame = EcgStrip.frameWidth;
        final plotWidth = constraints.maxWidth - 2 * frame;
        return Stack(
          children: [
            const EcgStrip.referenceBeat(),
            for (var index = 0; index < choices.length; index++)
              Positioned(
                left: frame + plotWidth * _edges[index],
                width: plotWidth * (_edges[index + 1] - _edges[index]),
                top: frame,
                bottom: frame,
                child: _section(index),
              ),
          ],
        );
      },
    );
  }

  Widget _section(int index) {
    final selectedHere = selected == index;
    final correctHere = revealed == index;
    final color = correctHere
        ? C.mint
        : selectedHere
        ? (revealed == null ? C.sun : C.heart)
        : Colors.white70;
    return Semantics(
      key: ValueKey('reference-zone-$index'),
      label: choices[index],
      button: true,
      selected: selectedHere,
      enabled: revealed == null,
      onTap: revealed == null ? () => onSelect(index) : null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          excludeFromSemantics: true,
          onTap: revealed == null ? () => onSelect(index) : null,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: correctHere || selectedHere
                  ? color.withValues(alpha: .20)
                  : null,
              border: Border.all(color: color),
            ),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: correctHere || (selectedHere && revealed != null)
                    ? Icon(
                        correctHere ? Icons.check_rounded : Icons.close_rounded,
                        color: color,
                      )
                    : ExcludeSemantics(
                        child: Text('${index + 1}', style: ts(16, 900, color)),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ReferenceMeasureStrip extends StatelessWidget {
  const ReferenceMeasureStrip({super.key, required this.squares});
  final int squares;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: t(
        'Şeritte başlangıç ve bitiş işareti',
        'Start and end markers on the strip',
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const frame = EcgStrip.frameWidth;
          const start = .20;
          final plotWidth = constraints.maxWidth - 2 * frame;
          final end = start + squares * .04;
          return Stack(
            children: [
              const EcgStrip.referenceBeat(),
              for (final fraction in [start, end])
                Positioned(
                  left: frame + plotWidth * fraction - 1,
                  top: 28,
                  bottom: 10,
                  child: const ColoredBox(
                    color: C.sun,
                    child: SizedBox(width: 2),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class ReadingOrderChoices extends StatelessWidget {
  const ReadingOrderChoices({
    super.key,
    required this.choices,
    required this.order,
    required this.checked,
    required this.onSelect,
    required this.onUndo,
  });

  final List<String> choices;
  final List<int> order;
  final bool checked;
  final ValueChanged<int> onSelect;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < choices.length; index++)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: OutlinedButton(
              onPressed: checked || order.contains(index)
                  ? null
                  : () => onSelect(index),
              child: Text(
                order.contains(index)
                    ? '${order.indexOf(index) + 1}. ${choices[index]}'
                    : choices[index],
              ),
            ),
          ),
        if (!checked)
          TextButton.icon(
            onPressed: order.isEmpty ? null : onUndo,
            icon: const Icon(Icons.undo_rounded),
            label: Text(t('Son adımı geri al', 'Undo last step')),
          ),
      ],
    );
  }
}
