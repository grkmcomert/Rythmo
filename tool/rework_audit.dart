import 'dart:convert';
import 'dart:io';

import 'abbr_audit.dart';
import '../lib/expanded_locale_codes.dart';
import 'locale_review.dart' show readDrafts;

const _unchangedWords = {
  'Rhythmo',
  'Pulsi',
  'Pro',
  'XP',
  'P',
  'PR',
  'QRS',
  'QT',
  'R',
  'T',
  'J',
  's',
  'min',
  'mg',
  'g',
  'ECG',
  'CPR',
  'IV',
  'Lead II',
  'II   25 mm/s',
  'Atlas',
  'Torsades de Pointes',
  'Wenckebach',
};
const _pluralCategories = {'zero', 'one', 'two', 'few', 'many', 'other'};
final _placeholder = RegExp(r'\{\d+\}');
final _quantities = RegExp(
  r'^[\d\s.,%~≈<>≤≥=×+/:{}–—−-]+(?:\s+(?:mg|g|J|s|min|bpm|mm/s|mV))?$',
);

String _language(File file) =>
    file.uri.pathSegments.last.replaceFirst('.json', '');
bool _canStayEnglish(String text) =>
    _unchangedWords.contains(text) ||
    _quantities.hasMatch(text) ||
    Uri.tryParse(text)?.scheme == 'https';

Map<String, int> _placeholders(String value) {
  final bag = <String, int>{};
  for (final match in _placeholder.allMatches(value)) {
    bag.update(match[0]!, (count) => count + 1, ifAbsent: () => 1);
  }
  return bag;
}

bool _samePlaceholders(Map<String, int> required, String value) {
  final actual = _placeholders(value);
  return required.length == actual.length &&
      required.entries.every((entry) => actual[entry.key] == entry.value);
}

void main(List<String> args) {
  var catalogPath = 'i18n/rework_catalog.json';
  String? selectedLanguage;
  for (final arg in args) {
    if (arg.startsWith('--catalog=')) {
      catalogPath = arg.substring('--catalog='.length);
    } else if (arg.startsWith('--lang=')) {
      selectedLanguage = arg.substring('--lang='.length);
    } else {
      stderr.writeln(
        'Usage: dart tool/rework_audit.dart [--catalog=PATH] [--lang=CODE]',
      );
      exitCode = 64;
      return;
    }
  }
  final catalog = (jsonDecode(File(catalogPath).readAsStringSync()) as List)
      .cast<Map<String, Object?>>();
  final assets = auditFiles('assets/i18n', '.json')
      .where(
        (file) =>
            selectedLanguage == null || _language(file) == selectedLanguage,
      )
      .toList();
  final drafts = readDrafts(
    kDraftCatalogCodes.where(
      (c) => selectedLanguage == null || c == selectedLanguage,
    ),
    catalog,
  );
  if (assets.isEmpty && drafts.isEmpty) {
    stderr.writeln('No matching language assets.');
    exitCode = 64;
    return;
  }
  final hits = findRhythmAbbreviations().toList();
  final dartHits = hits.where((hit) => hit.path.startsWith('lib/')).length;
  var failed = dartHits != 0;
  stdout.writeln(
    '| Dil / kaynak | Kısaltma | Eksik | İngilizceyle aynı | Yer tutucu |',
  );
  stdout.writeln('| --- | ---: | ---: | ---: | ---: |');
  stdout.writeln('| Dart (`lib/`) | $dartHits | — | — | — |');
  for (final code in {...assets.map(_language), ...drafts.keys}) {
    final values =
        drafts[code] ??
        (jsonDecode(File('assets/i18n/$code.json').readAsStringSync()) as Map)
            .cast<String, Object?>();
    var abbreviationCount = drafts.containsKey(code)
        ? 0
        : hits.where((hit) => hit.path == 'assets/i18n/$code.json').length;
    var missing = 0, identical = 0, mismatch = 0;
    for (final entry in catalog) {
      final english = entry['en'] as String;
      final value = values[entry['k']];
      final forms = <Object?>[];
      if (value is String) {
        forms.add(value);
      } else if (value is Map) {
        forms.addAll(
          value.entries
              .where((entry) => entry.key != '_n')
              .map((entry) => entry.value),
        );
        if (!value.containsKey('other')) forms.add(null);
      }
      if (forms.isEmpty ||
          forms.any((form) => form is! String || form.trim().isEmpty)) {
        missing++;
        continue;
      }
      if (!_canStayEnglish(english) &&
          forms.any((form) => (form as String).trim() == english.trim())) {
        identical++;
      }
      final expected = _placeholders(english);
      if (drafts.containsKey(code)) {
        for (final text in forms.cast<String>()) {
          abbreviationCount += rhythmAbbreviationMatches(
            text,
            locale: code,
          ).length;
        }
      }
      final invalidPlural =
          value is Map &&
          (expected.isEmpty ||
              value.entries.any((entry) {
                if (entry.key != '_n')
                  return !_pluralCategories.contains(entry.key);
                return entry.value is! int ||
                    !expected.containsKey('{${entry.value}}');
              }));
      if (invalidPlural ||
          forms.any((form) => !_samePlaceholders(expected, form as String)))
        mismatch++;
    }
    stdout.writeln(
      '| $code | $abbreviationCount | $missing | $identical | $mismatch |',
    );
    failed |= abbreviationCount + missing + identical + mismatch != 0;
  }
  if (failed) exitCode = 1;
}
