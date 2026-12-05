// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/expanded_locale_codes.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/l10n_ready.dart';
import 'package:rythmo/rhythm_deep_en.dart';
import 'package:rythmo/rhythm_field_en.dart';
import 'package:rythmo/rhythms.dart';
import 'package:rythmo/rhythms_en.dart';

Set<String> _ph(String s) => RegExp(r'\{\d+\}').allMatches(s).map((m) => m[0]!).toSet();

void main() {
  tearDown(() => Lang.i.debugUse('en', const {}));

  test('English source has definitions and learning notes for all 34 rhythm IDs', () {
    expect(enRhythms.map((r) => r.id), orderedEquals(trRhythms.map((r) => r.id)));
    expect(englishDeep.keys, unorderedEquals(kEnglishNames.keys));
    expect(englishShockGuides.keys, unorderedEquals(kShockGuides.keys));
    for (final rhythm in enRhythms) {
      expect(rhythm.name, kEnglishNames[rhythm.id]);
      final notes = englishDeep[rhythm.id]!;
      expect([notes.how, notes.causes, notes.patient], everyElement(isNotEmpty), reason: rhythm.id);
      expect(notes.remember, isNotEmpty, reason: rhythm.id);
      final reference = trRhythms.singleWhere((entry) => entry.id == rhythm.id);
      expect(rhythm.scenario != null, reference.scenario != null, reason: rhythm.id);
      expect(rhythm.field?.shock, reference.field?.shock, reason: rhythm.id);
      expect(rhythm.field!.steps, isNotEmpty, reason: rhythm.id);
      expect(rhythm.field!.avoid, isNotEmpty, reason: rhythm.id);
      expect(rhythm.trap, isNotEmpty, reason: rhythm.id);
      expect(rhythm.variants.length, reference.variants.length, reason: rhythm.id);
    }
  });

  test('Cihaz dili eşleşmesi: bölge/yazı varyantları ve İngilizce yedek', () {
    expect(matchLocale(const Locale('tr', 'TR'), among: kAllLangs), 'tr');
    expect(matchLocale(const Locale('de', 'AT'), among: kAllLangs), 'de');
    expect(matchLocale(const Locale('pt', 'BR'), among: kAllLangs), 'pt-BR');
    expect(matchLocale(const Locale('pt', 'PT'), among: kAllLangs), 'pt-PT');
    expect(matchLocale(const Locale('pt'), among: kAllLangs), 'pt-BR');
    expect(matchLocale(const Locale('zh', 'TW'), among: kAllLangs), 'zh-Hant');
    expect(matchLocale(const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'), among: kAllLangs), 'zh-Hant');
    expect(matchLocale(const Locale('zh', 'CN'), among: kAllLangs), 'zh-Hans');
    expect(matchLocale(const Locale('no'), among: kAllLangs), 'nb');
    expect(matchLocale(const Locale('iw'), among: kAllLangs), 'he');
    expect(matchLocale(const Locale('sw'), among: kAllLangs), isNull, reason: 'Desteklenmeyen dil: uygulama İngilizce açılır');
    expect(matchLocale(const Locale('ur', 'PK'), among: kAllLangs), isNull);
    expect(kAllLangs.length, 33);
    expect(kAllLangs.map((l) => l.code).toSet().length, 33);
    expect(kLangs.map((l) => l.code), containsAll(['en', 'tr']));
    expect(matchLocale(const Locale('de')), kReadyLangCodes.contains('de') ? 'de' : isNull, reason: 'Yayınlanmamış dil seçilmez');
  });

  test('Çoğul kuralları (CLDR)', () {
    expect([1, 2, 5, 21, 22, 25, 11, 12].map((n) => pluralCategory('ru', n)), ['one', 'few', 'many', 'one', 'few', 'many', 'many', 'many']);
    expect([1, 2, 5, 22, 12].map((n) => pluralCategory('pl', n)), ['one', 'few', 'many', 'few', 'many']);
    expect([0, 1, 2, 3, 11, 100].map((n) => pluralCategory('ar', n)), ['zero', 'one', 'two', 'few', 'many', 'other']);
    expect([0, 1, 2].map((n) => pluralCategory('fr', n)), ['one', 'one', 'other']);
    expect(pluralCategory('ja', 1), 'other');
    expect([1, 2, 3, 5].map((n) => pluralCategory('sk', n)), ['one', 'few', 'few', 'other']);
    expect([0, 1, 19, 20, 100, 101].map((n) => pluralCategory('ro', n)), ['few', 'one', 'few', 'other', 'other', 'few']);
  });

  test('t(): yer tutucu, çoğul seçimi ve eksik çeviride İngilizce', () {
    Lang.i.debugUse('ru', {
      keyOf('Finish {0} lessons'): {'one': 'Пройди {0} урок', 'few': 'Пройди {0} урока', 'many': 'Пройди {0} уроков', 'other': 'Пройди {0} урока'},
      keyOf('Level {0}!'): 'Уровень {0}!',
    });
    expect(t('{0} ders bitir', 'Finish {0} lessons', [1]), 'Пройди 1 урок');
    expect(t('{0} ders bitir', 'Finish {0} lessons', [3]), 'Пройди 3 урока');
    expect(t('{0} ders bitir', 'Finish {0} lessons', [5]), 'Пройди 5 уроков');
    expect(t('Seviye {0}!', 'Level {0}!', [7]), 'Уровень 7!');
    expect(t('Bilinmeyen', 'Untranslated {0}', [2]), 'Untranslated 2');
    Lang.i.debugUse('tr', const {});
    expect(t('Seviye {0}!', 'Level {0}!', [7]), 'Seviye 7!');
  });

  test('Ritim içeriği diğer dillerde İngilizce kaynaktan çevrilir, aynı dilde aynı nesneler döner', () {
    final ad = enRhythms.firstWhere((r) => r.id == 'vf');
    Lang.i.debugUse('de', {keyOf(ad.name): 'Kammerflimmern'});
    expect(rhythmById('vf')!.name, 'Kammerflimmern');
    expect(identical(rhythmById('vf'), rhythmById('vf')), isTrue);
    expect(rhythmById('vt')!.name, enRhythms.firstWhere((r) => r.id == 'vt').name, reason: 'Eksik çeviri İngilizceye düşer');
  });

  test('Tam ritim adıyla güncellenen kaynak eski çeviriyi bulur ve yeni çeviriye öncelik verir', () {
    const previous = 'VF or VT? 🤔';
    const current = 'Ventricular fibrillation or ventricular tachycardia? 🤔';
    Lang.i.debugUse('de', {keyOf(previous): 'Gespeicherte Übersetzung'});
    expect(tx(current), 'Gespeicherte Übersetzung');
    Lang.i.debugUse('de', {
      keyOf(previous): 'Gespeicherte Übersetzung',
      keyOf(current): 'Neue Übersetzung',
    });
    expect(tx(current), 'Neue Übersetzung');
  });

  test('Korece flutter sorusu yanlış atriyal hız değerini korur', () {
    final strings = jsonDecode(File('assets/i18n/ko.json').readAsStringSync()) as Map<String, dynamic>;
    Lang.i.debugUse('ko', strings);
    final falseStatements = rhythmById('flutter')!.tf.where((entry) => !entry.$2);
    expect(falseStatements.single.$1, contains('60'));
  });

  final files = Directory('assets/i18n').existsSync()
      ? (Directory('assets/i18n').listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList()..sort((a, b) => a.path.compareTo(b.path)))
      : <File>[];

  test('Her dil dosyası katalogla eksiksiz eşleşir ve yer tutucuları korur', () {
    List<Map<String, dynamic>> readCatalog(String file) =>
        (jsonDecode(File(file).readAsStringSync()) as List).cast<Map<String, dynamic>>();
    final defaultCatalog = readCatalog('i18n/catalog.json');
    final expandedCatalog = readCatalog('i18n/rework_catalog.json');
    final problems = <String>[];
    for (final f in files) {
      final code = f.uri.pathSegments.last.replaceAll('.json', '');
      final isExpanded = kExpandedLocaleCodes.contains(code);
      final src = isExpanded ? expandedCatalog : defaultCatalog;
      expect(kAllLangs.any((l) => l.code == code), isTrue, reason: '$code kLangs içinde yok');
      final m = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      if (isExpanded) expect(m.length, expandedCatalog.length, reason: code);
      for (final e in src) {
        final v = m[e['k']];
        final want = _ph(e['en'] as String);
        final forms = v is String ? [v] : (v is Map ? [for (final x in v.entries) if (x.key != 'one' && x.key != 'zero' && x.key != 'two' && x.key != '_n') x.value as String] : <String>[]);
        if (v == null || forms.isEmpty || forms.any((s) => s.trim().isEmpty)) {
          problems.add('$code ${e['k']} eksik: ${e['en']}');
          continue;
        }
        for (final s in forms) {
          if (!_ph(s).containsAll(want) || !want.containsAll(_ph(s))) problems.add('$code ${e['k']} yer tutucu: $s');
        }
      }
    }
    expect(problems.take(40).toList(), isEmpty);
  });

  test('Mağaza metinleri App Store sınırlarına uyar', () {
    const limits = {'name': 30, 'subtitle': 30, 'keywords': 100, 'promotional_text': 170, 'description': 4000, 'release_notes': 4000};
    final problems = <String>[];
    for (final f in Directory('i18n/store').listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) {
      final loc = f.uri.pathSegments.last;
      final m = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      limits.forEach((k, max) {
        final s = m[k];
        if (s is! String || s.trim().isEmpty || s.runes.length > max) problems.add('$loc $k (${s is String ? s.runes.length : 'yok'}/$max)');
      });
      if ((m['keywords'] as String? ?? '').contains(', ')) problems.add('$loc keywords: virgülden sonra boşluk');
      if ((m['captions'] as List?)?.length != 5) problems.add('$loc captions');
    }
    expect(problems, isEmpty);
  });
}
