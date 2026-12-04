import 'package:flutter/material.dart';

import 'l10n.dart';
import 'rhythms.dart';
import 'theme.dart';

/// A rhythm name or a sentence containing a rhythm identified by its stable id.
class RhythmNameText extends StatelessWidget {
  const RhythmNameText(
    this.text, {
    super.key,
    this.rhythmId,
    this.style,
    this.textAlign = TextAlign.start,
  });

  RhythmNameText.rhythm(Rhythm rhythm, {Key? key, TextStyle? style})
    : this(rhythm.name, key: key, rhythmId: rhythm.id, style: style);

  final String text;
  final String? rhythmId;
  final TextStyle? style;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final english = kEnglishNames[rhythmId];
    final primary = Text(text, style: style ?? Txt.body, textAlign: textAlign);
    if (Lang.i.code == 'en' ||
        english == null ||
        text.toLowerCase() == english.toLowerCase()) {
      return primary;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: textAlign == TextAlign.center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        primary,
        const SizedBox(height: 2),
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
