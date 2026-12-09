import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/extras.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/protocols.dart';
import 'package:rythmo/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<String> _guideline(WidgetTester tester, {required String lang, String? country, String saved = ''}) async {
  SharedPreferences.setMockInitialValues({'protocol': saved});
  await Progress.i.load();
  Lang.i.debugUse(lang, const {});
  tester.platformDispatcher.localeTestValue = Locale(lang, country);
  addTearDown(tester.platformDispatcher.clearLocaleTestValue);
  return currentProtocol;
}

void main() {
  testWidgets('Japonya ve Kore kullanıcısı AHA’ya düşmez', (tester) async {
    expect(await _guideline(tester, lang: 'ja', country: 'JP'), 'jrc');
    expect(await _guideline(tester, lang: 'ja'), 'jrc'); // cihazda ülke yok: dilden
    expect(await _guideline(tester, lang: 'en', country: 'JP'), 'jrc'); // İngilizce arayüz, Japonya cihazı
    expect(await _guideline(tester, lang: 'ja', country: 'JP', saved: 'aha'), 'jrc'); // eski sürümde AHA'ya dokunmuş
    expect(await _guideline(tester, lang: 'ko'), 'kacpr');
    expect(await _guideline(tester, lang: 'en', country: 'AU', saved: 'aha'), 'anzcor');
    expect(await _guideline(tester, lang: 'ja', country: 'JP', saved: 'us'), 'aha'); // elle seçilen bölgeye dokunulmaz
    expect(await _guideline(tester, lang: 'tr', country: 'TR', saved: 'aha'), 'aha'); // eski açık seçim korunur
    expect(needsProtocolCountry, isFalse);
    await _guideline(tester, lang: 'es');
    expect(needsProtocolCountry, isTrue); // ülke ve dil belirsiz: sorulur
  });

  test('cihaz ülkesi kılavuza eşlenir, bilinmeyen ülke sorulur', () {
    expect(detectProtocolRegion('JP')?.guideline, 'jrc');
    expect(detectProtocolRegion('kr')?.guideline, 'kacpr');
    expect(detectProtocolRegion('au')?.guideline, 'anzcor');
    expect(detectProtocolRegion('nz')?.guideline, 'anzcor');
    expect(detectProtocolRegion('tr')?.guideline, 'erc');
    expect(detectProtocolRegion('gb')?.guideline, 'erc');
    expect(detectProtocolRegion('de')?.guideline, 'erc');
    expect(detectProtocolRegion('us')?.guideline, 'aha');
    expect(detectProtocolRegion('br')?.guideline, 'aha');
    expect(detectProtocolRegion('zz'), isNull);
    expect(detectProtocolRegion(''), isNull);
  });

  test('bölgeler tekil ve her ülke tek bölgede', () {
    final ids = kProtocolRegions.map((r) => r.id).toList();
    expect(ids.toSet().length, ids.length);
    final seen = <String>{};
    for (final r in kProtocolRegions) {
      expect(kGuidelines, contains(r.guideline));
      for (final c in r.countries) {
        expect(c, c.toLowerCase());
        expect(seen.add(c), isTrue, reason: '$c iki bölgede');
      }
    }
  });

  testWidgets('kılavuz elle seçilir: ülke tespitini ezer', (tester) async {
    for (final g in kGuidelines) {
      expect(await _guideline(tester, lang: 'tr', country: 'TR', saved: 'other_$g'), g);
      expect(await _guideline(tester, lang: 'es'), 'aha'); // ülke bilinmiyor, seçim yok: varsayılan
      expect(await _guideline(tester, lang: 'es', saved: 'other_$g'), g);
      expect(needsProtocolCountry, isFalse);
      expect(protocolLabel, contains(guidelineName(g)));
    }
  });

  testWidgets('seçim penceresinde ülkeler ve elle kılavuz seçimi var', (tester) async {
    SharedPreferences.setMockInitialValues({'protocol': ''});
    await Progress.i.load();
    Lang.i.debugUse('tr', const {});
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Builder(builder: (context) => TextButton(onPressed: () => pickProtocolRegion(context), child: const Text('aç'))),
    ));
    await tester.tap(find.text('aç'));
    await tester.pumpAndSettle();
    expect(find.text('Türkiye'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Japan Resuscitation Council'), 200, scrollable: find.byType(Scrollable).last);
    expect(find.text('Ülken listede yok mu? Kılavuzunu kendin seç'), findsOneWidget);
    await tester.tap(find.text('Japan Resuscitation Council'));
    await tester.pumpAndSettle();
    expect(Progress.i.protocol, 'other_jrc');
    expect(currentProtocol, 'jrc');
    expect(protocolLabel, 'Başka bir ülke (JRC)');
  });

  test('her bölgenin bayrağı var; AB bayrağı ve ülke bayrakları doğru', () {
    expect(flagEmoji('tr'), '🇹🇷');
    expect(flagEmoji('eu'), '🇪🇺');
    expect(flagEmoji('JP'), '🇯🇵');
    for (final r in kProtocolRegions) {
      final flags = protocolRegionFlags(r.id);
      expect(flags, isNotEmpty, reason: r.id);
      // Ülkeye bağlı bölgede bayraklar o bölgenin ülkelerinden (Avrupa: AB bayrağı).
      if (!r.isManual && r.id != 'eu') {
        for (final f in flags) {
          expect(r.countries, contains(f), reason: '${r.id}/$f');
        }
      }
    }
    expect(protocolRegionFlags('eu'), ['eu']);
    expect(protocolRegionFlags('other_jrc'), ['jp']);
  });

  test('her kılavuz için bir elle seçim satırı var', () {
    final manual = kProtocolRegions.where((r) => r.isManual).map((r) => r.guideline).toList();
    expect(manual, unorderedEquals(kGuidelines));
    for (final r in kProtocolRegions.where((r) => r.isManual)) {
      expect(r.id, 'other_${r.guideline}');
    }
  });

  test('ülkeler doğru kılavuza gider', () {
    const want = {
      'tr': 'erc', 'de': 'erc', 'fr': 'erc', 'it': 'erc', 'es': 'erc', 'pl': 'erc', 'se': 'erc', 'ua': 'erc', 'gb': 'erc', //
      'ie': 'erc', 'ru': 'erc', 'us': 'aha', 'ca': 'aha', 'mx': 'aha', 'ar': 'aha', 'br': 'aha', 'sa': 'aha', 'eg': 'aha', //
      'in': 'aha', 'cn': 'aha', 'tw': 'aha', 'sg': 'aha', 'jp': 'jrc', 'kr': 'kacpr', 'au': 'anzcor', 'nz': 'anzcor',
    };
    want.forEach((cc, g) => expect(detectProtocolRegion(cc)?.guideline, g, reason: cc));
  });

  test('bulut değerleri: eski aha/erc ve bölge kimlikleri geçerli', () {
    for (final v in ['', 'aha', 'erc', 'jp', 'anz', 'other_erc', 'other_jrc', 'other_kacpr', 'other_anzcor']) {
      expect(isProtocolValue(v), isTrue, reason: v);
    }
    expect(isProtocolValue('xyz'), isFalse);
    expect(isProtocolValue(3), isFalse);
  });

  test('her kılavuzun ilaç zamanlaması dolu; AHA ve ERC tüm satırlarda dolu', () {
    for (final row in kProtocolRows.take(3)) {
      for (final g in kGuidelines) {
        expect(row.values[g], isNotNull, reason: '${row.topic} / $g');
      }
    }
    for (final row in kProtocolRows) {
      expect(row.values['aha'], isNotNull);
      expect(row.values['erc'], isNotNull);
    }
  });
}

