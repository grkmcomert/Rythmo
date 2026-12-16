import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/course.dart';
import 'package:rythmo/expanded_locale_codes.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/l10n_ready.dart';
import 'package:rythmo/lesson_copy.dart';
import 'package:rythmo/rhythms.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> readMap(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

// Compare doses as a multiset: word order and decimal punctuation vary.
final _dose = RegExp(r'(\d+(?:[.,]\d+)?)\s*(mg(?:/kg)?|J)\b');
List<String> _amounts(String text) => [
  for (final match in _dose.allMatches(text))
    '${match[1]!.replaceAll(',', '.')}${match[2]}',
]..sort();

void main() {
  final catalog =
      (jsonDecode(File('i18n/rework_catalog.json').readAsStringSync()) as List)
          .cast<Map<String, dynamic>>();
  final drafts = <String, Map<String, Object?>>{};
  const newlyPublished = {
    'bn', 'ca', 'cs', 'da', 'el', 'fi', 'he', 'hr', 'hu', 'ms',
    'nb', 'pt-PT', 'ro', 'sk', 'sl', 'th', 'uk', 'ur', 'vi',
  };
  Map<String, Object?> localeStrings(String code) =>
      drafts[code] ?? readMap('assets/i18n/$code.json');
  setUpAll(() {
    for (final code in kDraftCatalogCodes) {
      drafts[code] = {
        for (final part in ['ui', 'course', 'rhythms'])
          ...readMap('i18n/work/$code/$part.json'),
      };
    }
    installLocaleReview(drafts);
  });
  tearDownAll(() {
    installLocaleReview({});
    Lang.i.debugUse('en', {});
  });

  test('Taslaklar yayın dil seçimini etkilemez', () {
    expect(kLangs.map((l) => l.code), orderedEquals(kReadyLangCodes));
    expect(kDraftCatalogCodes.intersection(kReadyLangCodes.toSet()), isEmpty);
    expect(
      kAllLangs.map((l) => l.code),
      unorderedEquals([...kReadyLangCodes, ...kDraftCatalogCodes]),
    );
  });

  test('Kararsız ve nabızlı hasta ile ventriküler fibrilasyonda SYNC yönü', () {
    const actions = {
      'bn': ('SYNC চালু', 'SYNC বন্ধ'),
      'ca': ('activa el SYNC', 'desactiva el SYNC'),
      'cs': ('zapni režim SYNC', 'vypni režim SYNC'),
      'da': ('slå SYNC til', 'slå SYNC fra'),
      'el': ('ενεργοποίησε το SYNC', 'απενεργοποίησε το SYNC'),
      'fi': ('ota SYNC käyttöön', 'poista SYNC käytöstä'),
      'he': ('הפעילו את SYNC', 'כבו את SYNC'),
      'hr': ('uključi SYNC', 'isključi SYNC'),
      'hu': ('kapcsold be a SYNC', 'kapcsold ki a SYNC'),
      'ms': ('hidupkan SYNC', 'matikan SYNC'),
      'nb': ('slår du på SYNC', 'slår du av SYNC'),
      'pt-PT': ('ativa o SYNC', 'desativa o SYNC'),
      'ro': ('activează modul SYNC', 'dezactivează modul SYNC'),
      'sk': ('zapni režim SYNC', 'vypni režim SYNC'),
      'sl': ('vklopi SYNC', 'izklopi SYNC'),
      'th': ('เปิด SYNC', 'ปิด SYNC'),
      'uk': ('увімкни SYNC', 'вимкни SYNC'),
      'ur': ('SYNC آن', 'SYNC بند'),
      'vi': ('bật SYNC', 'tắt SYNC'),
    };
    for (final entry in actions.entries) {
      final strings = localeStrings(entry.key);
      final (enable, disable) = entry.value;
      expect(strings['5ddaf458'], contains(enable), reason: entry.key);
      // In Thai the word for "on" (เปิด) contains the letters in "off" (ปิด).
      // In Catalan the reverse overlap occurs in activa/desactiva.
      if (!enable.contains(disable)) {
        expect(strings['5ddaf458'], isNot(contains(disable)), reason: entry.key);
      }
      expect(strings['3db0455b'], contains(disable), reason: entry.key);
      if (!disable.contains(enable)) {
        expect(strings['3db0455b'], isNot(contains(enable)), reason: entry.key);
      }
    }
  });

  test('Klinik vakalarda potasyum sonucu kalsiyum tedavisine dönüşmez', () {
    const terms = {
      'bn': (potassium: 'পটাশিয়াম', calcium: 'ক্যালসিয়াম'),
      'he': (potassium: 'אשלגן', calcium: 'סידן'),
      'th': (potassium: 'โพแทสเซียม', calcium: 'แคลเซียม'),
      'uk': (potassium: 'калі', calcium: 'кальці'),
      'ur': (potassium: 'پوٹاشیم', calcium: 'کیلشیم'),
      'vi': (potassium: 'kali', calcium: 'canxi'),
    };
    for (final MapEntry(key: code, value: words) in terms.entries) {
      final strings = localeStrings(code);
      for (final key in ['8b60b733', '37ad88e8', '0975b847', 'c979da3f']) {
        final value = (strings[key] as String).toLowerCase();
        expect(value, contains(words.potassium), reason: '$code/$key');
        expect(value, isNot(contains(words.calcium)), reason: '$code/$key');
      }
      expect(strings['656df4cd'], contains(words.calcium), reason: code);
    }
  });

  test('Sürekli polimorfik ventriküler taşikardide asenkron şok', () {
    const unsynchronized = {
      'bn': 'অসিঙ্ক্রোনাইজড', 'ca': 'no sincronitzada',
      'cs': 'nesynchronizovaný', 'da': 'usynkroniseret',
      'el': 'μη συγχρονισμένη', 'fi': 'synkronoimaton',
      'he': 'לא מסונכרן', 'hr': 'nesinkronizirani',
      'hu': 'nem szinkronizált', 'ms': 'tidak segerak',
      'nb': 'usynkronisert', 'pt-PT': 'não sincronizado',
      'ro': 'nesincronizat', 'sk': 'nesynchronizovaný',
      'sl': 'nesinhronizirani', 'th': 'ไม่ซิงโครไนซ์',
      'uk': 'несинхронізований', 'ur': 'غیر سنکرونائزڈ',
      'vi': 'không đồng bộ',
    };
    expect(unsynchronized.keys, unorderedEquals(newlyPublished));
    for (final code in newlyPublished) {
      for (final key in ['88e0a320', '36dbef34']) {
        expect(localeStrings(code)[key], contains(unsynchronized[code]!),
            reason: '$code/$key');
      }
    }
  });

  test('Taslak önizleme kayıtlı dilin üzerine yazmaz', () async {
    SharedPreferences.setMockInitialValues({'lang': 'tr'});
    final prefs = await SharedPreferences.getInstance();
    for (final code in kDraftCatalogCodes) {
      await Lang.i.set(code);
      expect(Lang.i.code, code);
      expect(prefs.getString('lang'), 'tr');
      final names = readMap('i18n/terms/$code.json')['names'] as Map;
      for (final rhythm in kRhythms) {
        expect(rhythm.name, names[rhythm.id], reason: '$code/${rhythm.id}');
      }
    }
    await Lang.i.load();
    expect(Lang.i.code, 'tr');
  });

  for (final locale in kAllLangs) {
    final code = locale.code;
    test('$code · Tam ders kataloğu ve 34 ayrı ritim adı', () {
      final terms = readMap('i18n/terms/$code.json');
      final names = (terms['names'] as Map).cast<String, String>();
      expect(names.keys, unorderedEquals(kEnglishNames.keys));
      expect(
        names.values.map((n) => n.trim().toLowerCase()).toSet(),
        hasLength(34),
      );
      expect(terms['sources'], isNotEmpty);
      for (final source in terms['sources']) {
        expect(Uri.parse(source).hasAuthority, isTrue);
      }
      final strings =
          drafts[code] ??
          (['tr', 'en'].contains(code)
              ? <String, dynamic>{}
              : readMap('assets/i18n/$code.json'));
      Lang.i.debugUse(code, strings);
      String translated(String key) {
        final entry = catalog.firstWhere((row) => row['k'] == key);
        if (code == 'tr' || code == 'en') return entry[code] as String;
        return strings[key] as String;
      }

      // Quiz distractors are intentionally false. Never merge them with
      // the matching clinical statements during translation.
      for (final (first, second) in [
        ('4662f61d', '4854bb2d'), // Wide vs narrow escape complexes.
        ('46e1a235', '2c7ff025'), // Wide vs narrow 2:1 block.
        ('52004ae9', '333c3a7e'), // Asystole.
        ('add7411a', '487c43db'), // Pulseless electrical activity.
        ('d11ea283', 'ad1348ea'), // Shockable vs non-shockable.
        ('9edeb435', '4e8b66ef'), // Pulse present vs absent.
        ('64c04580', '26eefa8e'), // Indications for epinephrine.
        ('9625f12b', '6656c2c0'), // Second vs third shock.
        ('c2c6d371', '924300ca'), // Synchronization on vs off.
        ('e2523e25', 'ef89a603'), // QRS duration threshold.
      ]) {
        expect(
          translated(first).trim().toLowerCase(),
          isNot(translated(second).trim().toLowerCase()),
          reason: '$code/$first/$second',
        );
      }
      if (code == 'tr') {
        expect(rhythmAlias('av3'), 'Tam kalp bloğu');
        expect(rhythmAlias('junctional'), 'Kavşak kaçış ritmi');
        expect(rhythmAlias('idio'), 'Ventriküler kaçış ritmi');
      }
      expect(rhythmAlias('av2to1'), isNull);
      expect(rhythmAlias('accJunc'), isNull);
      expect(kRhythms, hasLength(34));
      expect(
        kAllLessons.where((l) => l.kind == LessonKind.rhythm),
        hasLength(34),
      );
      expect(
        kAllLessons.where((l) => l.kind == LessonKind.caseDrill),
        isNotEmpty,
      );
      for (final rhythm in kRhythms) {
        expect(rhythm.name, names[rhythm.id], reason: '$code/${rhythm.id}');
        expect(rhythm.field, isNotNull);
      }
      if (code == 'en' || code == 'tr') return;
      expect(strings.length, catalog.length);
      for (final row in catalog) {
        final key = row['k'] as String;
        final value = strings[key];
        final source = row['en'] as String;
        final forms = value is Map ? value : {'other': value};
        expect(forms.containsKey('other'), isTrue, reason: '$code/$key');
        for (final form in forms.entries) {
          if (form.key == '_n') continue;
          final text = form.value as String;
          if (text.trim().isEmpty || text.contains('�')) fail('$code/$key');
          if (drafts.containsKey(code)) {
            if (_dose.hasMatch(source) || _dose.hasMatch(text)) {
              expect(_amounts(text), _amounts(source), reason: '$code/$key');
            }
            for (final separator in ['|', '\n']) {
              if (separator.allMatches(source).length !=
                  separator.allMatches(text).length) {
                fail('$code/$key · invalid separator count');
              }
            }
          }
          if (!['one', 'two', 'zero'].contains(form.key)) {
            final fields = RegExp(r'\{\d+\}');
            Set<String> tags(String s) =>
                fields.allMatches(s).map((m) => m[0]!).toSet();
            if (tags(source).difference(tags(text)).isNotEmpty ||
                tags(text).difference(tags(source)).isNotEmpty)
              fail('$code/$key · $text');
          }
        }
      }
    });
  }
}
