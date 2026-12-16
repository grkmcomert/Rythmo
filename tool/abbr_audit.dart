import 'dart:io';

const rhythmAbbreviations = <String, (String, String)>{
  'NSR': ('Normal sinüs ritmi', 'Normal sinus rhythm'),
  'SB': ('Sinüs bradikardisi', 'Sinus bradycardia'),
  'ST': ('Sinüs taşikardisi', 'Sinus tachycardia'),
  'SA': ('Sinüs aritmisi', 'Sinus arrhythmia'),
  'SP': ('Sinüs durması', 'Sinus pause'),
  'PAC': ('Prematüre atriyal kontraksiyon', 'Premature atrial contraction'),
  'WAP': ('Gezici atriyal pacemaker', 'Wandering atrial pacemaker'),
  'MAT': ('Multifokal atriyal taşikardi', 'Multifocal atrial tachycardia'),
  'AT': ('Atriyal taşikardi', 'Atrial tachycardia'),
  'AF': ('Atriyal fibrilasyon', 'Atrial fibrillation'),
  'AFL': ('Atriyal flutter', 'Atrial flutter'),
  'SVT': ('Supraventriküler taşikardi', 'Supraventricular tachycardia'),
  'JR': ('Kavşak ritmi', 'Junctional rhythm'),
  'PJC': (
    'Prematüre kavşak kontraksiyonu',
    'Premature junctional contraction',
  ),
  'AJR': ('Akselere kavşak ritmi', 'Accelerated junctional rhythm'),
  'PVC': (
    'Prematüre ventriküler kontraksiyon',
    'Premature ventricular contraction',
  ),
  'VB': ('Ventriküler bigemini', 'Ventricular bigeminy'),
  'VTg': ('Ventriküler trigemini', 'Ventricular trigeminy'),
  'NSVT': (
    'Süreksiz ventriküler taşikardi',
    'Non-sustained ventricular tachycardia',
  ),
  'IVR': ('İdyoventriküler ritim', 'Idioventricular rhythm'),
  'AIVR': (
    'Akselere idyoventriküler ritim',
    'Accelerated idioventricular rhythm',
  ),
  'VT': ('Ventriküler taşikardi', 'Ventricular tachycardia'),
  'PMVT': (
    'Polimorfik ventriküler taşikardi',
    'Polymorphic ventricular tachycardia',
  ),
  'TdP': ('Torsades de Pointes', 'Torsades de Pointes'),
  'VF': ('Ventriküler fibrilasyon', 'Ventricular fibrillation'),
  'ASYS': ('Asistoli', 'Asystole'),
  'PEA': ('Nabızsız elektriksel aktivite', 'Pulseless electrical activity'),
  'AGON': ('Agonal ritim', 'Agonal rhythm'),
  'AVB-1': ('Birinci derece AV blok', 'First-degree AV block'),
  'AVB-3': ('Tam AV blok', 'Complete AV block'),
  'PM': ('Pacemaker ritmi', 'Paced rhythm'),
};

const _localizedAliases = <String, Map<String, String>>{
  'de': {
    'SR': 'NSR',
    'SVES': 'PAC',
    'VES': 'PVC',
    'VHF': 'AF',
    'VHFL': 'AFL',
    'KF': 'VF',
    'ASY': 'ASYS',
    'AVB I°': 'AVB-1',
    'AVB III°': 'AVB-3',
    'SM': 'PM',
  },
  'es': {
    'RSN': 'NSR',
    'BS': 'SB',
    'TS': 'ST',
    'AS': 'SA',
    'ESA': 'PAC',
    'TAM': 'MAT',
    'FA': 'AF',
    'FLA': 'AFL',
    'TSV': 'SVT',
    'RJ': 'JR',
    'ESV': 'PVC',
    'BV': 'VB',
    'RIV': 'IVR',
    'TV': 'VT',
    'FV': 'VF',
    'ASIST': 'ASYS',
    'AESP': 'PEA',
    'BAV-1': 'AVB-1',
    'BAV-3': 'AVB-3',
    'MP': 'PM',
  },
  'fr': {
    'RS': 'NSR',
    'BS': 'SB',
    'TS': 'ST',
    'AS': 'SA',
    'ESA': 'PAC',
    'TAM': 'MAT',
    'FA': 'AF',
    'TSV': 'SVT',
    'RJ': 'JR',
    'ESV': 'PVC',
    'BV': 'VB',
    'RIV': 'IVR',
    'TV': 'VT',
    'FV': 'VF',
    'ASY': 'ASYS',
    'AESP': 'PEA',
    'BAV1': 'AVB-1',
    'BAV3': 'AVB-3',
  },
  'it': {
    'RS': 'NSR',
    'BS': 'SB',
    'TS': 'ST',
    'AS': 'SA',
    'ESA': 'PAC',
    'TAM': 'MAT',
    'FA': 'AF',
    'FLA': 'AFL',
    'TSV': 'SVT',
    'RG': 'JR',
    'ESV': 'PVC',
    'BGV': 'VB',
    'RIV': 'IVR',
    'TV': 'VT',
    'FV': 'VF',
    'ASY': 'ASYS',
    'AESP': 'PEA',
    'BAV-1': 'AVB-1',
    'BAV-3': 'AVB-3',
  },
  'pt-BR': {
    'RSN': 'NSR',
    'BS': 'SB',
    'TS': 'ST',
    'AS': 'SA',
    'ESA': 'PAC',
    'TAM': 'MAT',
    'FA': 'AF',
    'FLA': 'AFL',
    'TSV': 'SVT',
    'RJ': 'JR',
    'ESV': 'PVC',
    'BV': 'VB',
    'RIV': 'IVR',
    'TV': 'VT',
    'FV': 'VF',
    'AESP': 'PEA',
    'BAV-1': 'AVB-1',
    'BAVT': 'AVB-3',
    'MP': 'PM',
  },
  'zh-Hans': {
    '窦律': 'NSR',
    '窦缓': 'SB',
    '窦速': 'ST',
    '窦不齐': 'SA',
    '房早': 'PAC',
    '多源房速': 'MAT',
    '房颤': 'AF',
    '房扑': 'AFL',
    '室上速': 'SVT',
    '交界律': 'JR',
    '室早': 'PVC',
    '室速': 'VT',
    '室颤': 'VF',
    'Ⅰ°AVB': 'AVB-1',
    'Ⅲ°AVB': 'AVB-3',
  },
  'sv': {'SVES': 'PAC', 'VES': 'PVC', 'FF': 'AF', 'FFL': 'AFL', 'ASY': 'ASYS'},
  'pl': {'AVB I': 'AVB-1', 'AVB III': 'AVB-3'},
  'ru': {
    'НСР': 'NSR',
    'СБ': 'SB',
    'СТ': 'ST',
    'Син. аритмия': 'SA',
    'ПЭС': 'PAC',
    'МПТ': 'MAT',
    'ФП': 'AF',
    'ТП': 'AFL',
    'НЖТ': 'SVT',
    'УР': 'JR',
    'ЖЭС': 'PVC',
    'ЖБ': 'VB',
    'ИВР': 'IVR',
    'УИВР': 'AIVR',
    'ЖТ': 'VT',
    'ФЖ': 'VF',
    'БПЭА': 'PEA',
    'ЭАБП': 'PEA',
    'АВБ I': 'AVB-1',
    'АВБ III': 'AVB-3',
    'ЭКС': 'PM',
  },
};

final _abbreviationsByLocale = <String, RegExp>{};
RegExp _abbreviationsFor(
  String locale,
) => _abbreviationsByLocale.putIfAbsent(locale, () {
  final tokens = [
    ...rhythmAbbreviations.keys,
    ...?_localizedAliases[locale]?.keys,
  ];
  final alternatives = tokens.map(RegExp.escape).join('|');
  return RegExp(
    '(?<![\\p{Script=Latin}\\p{Script=Cyrillic}\\p{N}_])($alternatives)(?=s?(?![\\p{Script=Latin}\\p{Script=Cyrillic}\\p{N}_]))',
    unicode: true,
  );
});
final _node = RegExp(
  r'^[-\s]*(?:nod|düğüm|uzel|uzlu|নোড|نوڈ)',
  caseSensitive: false,
);
final _nodeBefore = RegExp(
  r'(?:node|nòdul)\s+$',
  unicode: true,
  caseSensitive: false,
);
/// "ST" bir ölçüm olarak (ST segmenti) dillerdeki karşılıklarıyla: ST-Strecke, ST-sträcka, ST 段, ST部分, ST 분절, ST खंड,
/// ST-szakasz, ST সেগমেন্ট, ST سیگمنٹ, Segmen ST, Odcinek ST, Сегмент ST, قطعة ST, Úsek ST, Τμήμα ST, מקטע ST, Đoạn ST.
final _segmentAfter = RegExp(
  r'^[-\s]*(?:segment|strecke|sträcka|szakasz|段|部分|분절|खंड|সেগমেন্ট|سیگمنٹ)',
  caseSensitive: false,
);
final _segmentBefore = RegExp(
  r'(?:segmen\p{L}*|odcin\p{L}*|сегмент\p{L}*|قطعة|úsek\p{L}*|τμήμα|מקטע|đoạn)\s+$',
  unicode: true,
  caseSensitive: false,
);
final _clock = RegExp(r'\d(?:\s|\u00a0)*$');

Iterable<RegExpMatch> rhythmAbbreviationMatches(
  String value, {
  String locale = '',
}) sync* {
  for (final match in _abbreviationsFor(locale).allMatches(value)) {
    final before = value.substring(0, match.start);
    final after = value.substring(match.end);
    final exempt = switch (match[0]) {
      'SA' => _node.hasMatch(after) || _nodeBefore.hasMatch(before),
      'ST' => _segmentAfter.hasMatch(after) || _segmentBefore.hasMatch(before),
      'PM' => _clock.hasMatch(before),
      '房颤' || '房扑' || '室颤' => after.startsWith('动'),
      '房早' || '室早' => after.startsWith('期'),
      _ => false,
    };
    if (!exempt) yield match;
  }
}

typedef AbbreviationHit = ({
  String path,
  int line,
  String token,
  String text,
  String turkishSuggestion,
  String englishSuggestion,
});

List<File> auditFiles(String path, String suffix) =>
    Directory(path)
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith(suffix))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));

Iterable<AbbreviationHit> findRhythmAbbreviations({
  bool dart = true,
  bool assets = true,
}) sync* {
  for (final file in [
    if (dart) ...auditFiles('lib', '.dart'),
    if (assets) ...auditFiles('assets/i18n', '.json'),
  ]) {
    final source = file.readAsStringSync();
    final path = file.path.replaceAll('\\', '/');
    final locale = path.endsWith('.json')
        ? file.uri.pathSegments.last.split('.').first
        : '';
    for (final (value, offset) in _StringScanner(
      source,
      isDart: path.endsWith('.dart'),
    ).scan()) {
      for (final match in rhythmAbbreviationMatches(value, locale: locale)) {
        final token = match[0]!;
        final canonical = _localizedAliases[locale]?[token] ?? token;
        final (tr, en) = rhythmAbbreviations[canonical]!;
        final line =
            '\n'.allMatches(source.substring(0, offset + match.start)).length +
            1;
        yield (
          path: path,
          line: line,
          token: token,
          text: value,
          turkishSuggestion: value.replaceRange(
            match.start,
            match.end,
            tr.toLowerCase(),
          ),
          englishSuggestion: value.replaceRange(
            match.start,
            match.end,
            en.toLowerCase(),
          ),
        );
      }
    }
  }
}

/// Reads source spans of quoted text and descends into Dart interpolations.
/// Escapes stay in the span so source offsets remain accurate.
class _StringScanner {
  _StringScanner(this.source, {required this.isDart});

  final String source;
  final bool isDart;
  int index = 0;
  final _identifier = RegExp(r'[A-Za-z0-9_]');

  Iterable<(String, int)> scan({bool interpolation = false}) sync* {
    var braces = interpolation ? 1 : 0;
    while (index < source.length) {
      final character = source[index];
      if (isDart && source.startsWith('//', index)) {
        final end = source.indexOf('\n', index);
        index = end < 0 ? source.length : end;
      } else if (isDart && source.startsWith('/*', index)) {
        _blockComment();
      } else if (character == '"' || character == "'") {
        yield* _quoted(character);
      } else {
        index++;
        if (interpolation && character == '{') braces++;
        if (interpolation && character == '}' && --braces == 0) return;
      }
    }
  }

  void _blockComment() {
    var depth = 1;
    index += 2;
    while (index < source.length && depth > 0) {
      if (source.startsWith('/*', index)) {
        depth++;
        index += 2;
      } else if (source.startsWith('*/', index)) {
        depth--;
        index += 2;
      } else {
        index++;
      }
    }
  }

  Iterable<(String, int)> _quoted(String quote) sync* {
    final raw =
        isDart &&
        index > 0 &&
        source[index - 1] == 'r' &&
        (index == 1 || !_identifier.hasMatch(source[index - 2]));
    final triple = quote * 3;
    final delimiter = isDart && source.startsWith(triple, index)
        ? triple
        : quote;
    index += delimiter.length;
    var start = index;
    while (index < source.length) {
      if (source.startsWith(delimiter, index)) {
        if (index > start) yield (source.substring(start, index), start);
        index += delimiter.length;
        return;
      }
      final character = source[index];
      if (!raw && character == '\\') {
        index += 2;
      } else if (isDart && !raw && character == r'$') {
        if (index > start) yield (source.substring(start, index), start);
        if (source.startsWith(r'${', index)) {
          index += 2;
          yield* scan(interpolation: true);
        } else {
          index++;
          while (index < source.length && _identifier.hasMatch(source[index])) {
            index++;
          }
        }
        start = index;
      } else {
        index++;
      }
    }
  }
}

void main(List<String> args) {
  final sourceOnly = args.contains('--source');
  final assetsOnly = args.contains('--assets');
  final hits = findRhythmAbbreviations(
    dart: !assetsOnly,
    assets: !sourceOnly,
  ).toList();
  for (final hit in hits) {
    stdout.writeln(
      '${hit.path}:${hit.line}\t${hit.token}\t${hit.text}\t${hit.turkishSuggestion}\t${hit.englishSuggestion}',
    );
  }
  stderr.writeln('${hits.length} rhythm abbreviation occurrences');
  if (hits.isNotEmpty) exitCode = 1;
}
