import 'package:flutter/material.dart';

import 'l10n.dart';
import 'lesson_copy.dart';
import 'rhythms.dart';
import 'theme.dart';

/// A rhythm name or a sentence containing a rhythm identified by its stable id.
class RhythmNameText extends StatelessWidget {
  const RhythmNameText(
    this.text, {
    super.key,
    this.rhythmId,
    this.additionalRhythmIds = const [],
    this.findMentions = false,
    this.style,
    this.textAlign = TextAlign.start,
  });

  RhythmNameText.rhythm(Rhythm rhythm, {Key? key, TextStyle? style})
    : this(rhythm.name, key: key, rhythmId: rhythm.id, style: style);

  final String text;
  final String? rhythmId;
  final List<String> additionalRhythmIds;
  final bool findMentions;
  final TextStyle? style;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final primary = Text(text, style: style ?? Txt.body, textAlign: textAlign);
    final alias = rhythmId == null || rhythmById(rhythmId!)?.name != text
        ? null
        : rhythmAlias(rhythmId);
    final showAlias =
        alias != null && !text.toLowerCase().contains(alias.toLowerCase());
    final ids = [
      if (rhythmId case final id?) id,
      ...additionalRhythmIds,
      if (findMentions) ...rhythmIdsNamedIn(text),
    ];
    final english = Lang.i.code == 'en'
        ? ''
        : englishRhythmNames(ids, visibleText: text);
    if (english.isEmpty && !showAlias) return primary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: textAlign == TextAlign.center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        primary,
        const SizedBox(height: 2),
        if (showAlias)
          Text(alias, style: ts(14, 800, C.grapeDark), textAlign: textAlign),
        if (english.isNotEmpty)
          Text(
            english,
            style: ts(13, 700, C.englishName),
            textAlign: textAlign,
            textDirection: TextDirection.ltr,
          ),
      ],
    );
  }
}
