import 'package:flutter_test/flutter_test.dart';

import '../tool/abbr_audit.dart';

void main() {
  test('Uygulama kaynaklarında ritim adları kısaltılmaz', () {
    final hits = findRhythmAbbreviations(assets: false);
    expect(
      hits.map((hit) => '${hit.path}:${hit.line} ${hit.token}: ${hit.text}'),
      isEmpty,
    );
  });

  test('Dil dosyalarında ritim adları kısaltılmaz', () {
    final hits = findRhythmAbbreviations(dart: false);
    expect(
      hits.map((hit) => '${hit.path}:${hit.line} ${hit.token}: ${hit.text}'),
      isEmpty,
    );
  });

  test('Anatomi, ölçüm ve saat kullanımı ritim adından ayrılır', () {
    expect(
      rhythmAbbreviationMatches(
        'SA nod, SA node, ST segment, segmento ST, ST-Strecke, Сегмент ST, ST 段, 7 PM',
      ),
      isEmpty,
    );
    final matches = rhythmAbbreviationMatches('SA, ST, PM, AF’de, PEAについて');
    expect(matches.map((match) => match[0]), ['SA', 'ST', 'PM', 'AF', 'PEA']);
  });

  test('Almanca klinik kısaltmalar ilgili dil kapsamına girer', () {
    final matches = rhythmAbbreviationMatches(
      'VES, VHF, KF und AVB III°',
      locale: 'de',
    );
    expect(matches.map((match) => match[0]), ['VES', 'VHF', 'KF', 'AVB III°']);
  });
}
