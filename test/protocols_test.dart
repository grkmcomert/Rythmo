import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/expanded_locale_codes.dart';
import 'package:rythmo/extras.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/protocols.dart';
import 'package:rythmo/rhythms.dart';
import 'package:rythmo/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<String?> _guideline(WidgetTester tester, {required String lang, String? country, String saved = ''}) async {
  SharedPreferences.setMockInitialValues({'protocol': saved});
  await Progress.i.load();
  Lang.i.debugUse(lang, const {});
  tester.platformDispatcher.localeTestValue = Locale(lang, country);
  addTearDown(tester.platformDispatcher.clearLocaleTestValue);
  return currentProtocol;
}

void main() {
  testWidgets('Saha dersleri seçilen protokolü izler, eksik dozları tahmin etmez', (tester) async {
    for (final region in ['us', 'eu', 'anz', 'kr', 'jp', 'no']) {
      final guideline = await _guideline(tester, lang: 'en', saved: region);
      for (final id in ['vf', 'asystole', 'agonal', 'sinBrady']) {
        final steps = rhythmById(id)!.field!.steps;
        final index = id == 'vf' ? 5 : 2;
        expect(steps[index], contains('mg'));
        final line = fieldLessonSteps(id, steps)[index];
        expect(line, contains(protocolLabel));
        if (guideline == null) {
          expect(line, contains(localProtocolNotice));
        } else {
          final row = kProtocolRows[id == 'vf' ? 0 : id == 'sinBrady' ? 3 : 1];
          expect(line, contains(row.values[guideline] ?? protocolMissing(guideline)));
        }
      }
    }
  });
  testWidgets('19 çalışma ülkesi, doz tablosu ve vaka notu dil değişiminden bağımsız', (tester) async {
    const countries = {
      'bn': 'bd', 'ca': 'es', 'cs': 'cz', 'da': 'dk', 'el': 'gr',
      'fi': 'fi', 'he': 'il', 'hr': 'hr', 'hu': 'hu', 'ms': 'my',
      'nb': 'no', 'pt-PT': 'pt', 'ro': 'ro', 'sk': 'sk', 'sl': 'si',
      'th': 'th', 'uk': 'ua', 'ur': 'pk', 'vi': 'vn',
    };
    expect(kAllLangs.map((lang) => lang.code), containsAll(countries.keys));
    await _guideline(tester, lang: 'uk', country: 'DE');
    expect(currentProtocol, 'erc');
    for (final entry in countries.entries) {
      final id = entry.value;
      final region = detectProtocolRegion(id.toUpperCase())!;
      expect(region.id, id);
      expect(protocolRegionFlags(id), [id]);
      expect(region.countryName, isNotEmpty);
      expect(Uri.parse(region.source!.url).scheme, 'https');
      await Progress.i.setProtocol(id);
      final ui = jsonDecode(File('i18n/work/${entry.key}/ui.json').readAsStringSync()) as Map<String, dynamic>;
      Lang.i.debugUse(entry.key, ui);
      await Progress.i.load();
      expect(currentProtocolRegion, same(region));
      expect(protocolLabel, contains(region.name));
      expect(needsProtocolCountry, isFalse);
      if (region.guideline == null) {
        expect(protocolNote(), localProtocolNotice);
      } else {
        expect(protocolNote(), contains(guidelineName(region.guideline!)));
        expect(kProtocolRows.every((r) => r.values[currentProtocol] != null), isTrue);
      }
      await Progress.i.setProtocol('other_aha');
      Lang.i.debugUse('en', const {});
      await Progress.i.load();
      expect(currentProtocolRegion?.id, 'other_aha');
      expect(protocolNote(), contains('AHA'));
    }
  });

  testWidgets('taslak dillerde dar ekran ve büyük yazıyla ülke seçimi', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => Lang.i.debugUse('en', const {}));
    await _guideline(tester, lang: 'en', country: 'ZZ');
    for (final code in kDraftCatalogCodes) {
      final ui = jsonDecode(File('i18n/work/$code/ui.json').readAsStringSync()) as Map<String, dynamic>;
      Lang.i.debugUse(code, ui);
      await tester.pumpWidget(MaterialApp(
        key: ValueKey(code),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.5)),
          child: Directionality(
            textDirection: Lang.i.rtl ? TextDirection.rtl : TextDirection.ltr,
            child: child!,
          ),
        ),
        home: const ProtocolScreen(),
      ));
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(ProtocolScreen));
      final choice = pickProtocolRegion(context, firstAsk: true);
      await tester.pumpAndSettle();
      final row = find.byKey(const ValueKey('protocol-region-tr'));
      await tester.scrollUntilVisible(row, 200, scrollable: find.byType(Scrollable).last);
      await tester.pumpAndSettle();
      expect(row.hitTestable(), findsOneWidget, reason: code);
      expect(tester.takeException(), isNull, reason: code);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(await choice, isFalse);
    }
  });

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

  test('yerel ALS belgeleri ait oldukları ülkeye bağlanır', () {
    final greece = detectProtocolRegion('GR')!;
    expect(greece.guideline, 'erc');
    expect(Uri.parse(greece.source!.url).host, 'eekaa.org');

    for (final (country, host, expectedGuideline) in [
      ('FI', 'www.kaypahoito.fi', 'erc'),
      ('MY', 'www.moh.gov.my', 'aha'),
      ('TH', 'thaicpr.org', 'aha'),
      ('IL', 'www.mdais.org', 'aha'),
      ('BD', 'hospitaldghs.gov.bd', 'aha'),
      ('NO', 'www.nrr.org', 'nrr'),
    ]) {
      final region = detectProtocolRegion(country)!;
      expect(region.id, country.toLowerCase());
      expect(region.guideline, expectedGuideline, reason: country);
      expect(Uri.parse(region.source!.url).host, host, reason: country);
    }
  });

  test('İspanya kaynağı arayüz diline göre açılır', () {
    final spain = detectProtocolRegion('ES')!;
    expect(spain.id, 'es');
    expect(spain.guideline, 'erc');
    addTearDown(() => Lang.i.debugUse('en', const {}));
    Lang.i.debugUse('ca', const {});
    expect(spain.displaySource!.url, endsWith('/catala2025/'));
    Lang.i.debugUse('es', const {});
    expect(spain.displaySource!.url, endsWith('/guias-erc-2025-en-castellano/'));
  });

  test('bölgeler tekil ve her ülke tek bölgede', () {
    final ids = kProtocolRegions.map((r) => r.id).toList();
    expect(ids.toSet().length, ids.length);
    final seen = <String>{};
    for (final r in kProtocolRegions) {
      if (r.guideline == null) {
        expect(r.isManual, isFalse);
        expect(r.countryName, isNotEmpty);
      } else {
        expect(kGuidelines, contains(r.guideline));
      }
      for (final c in r.countries) {
        expect(c, c.toLowerCase());
        expect(seen.add(c), isTrue, reason: '$c iki bölgede');
      }
    }
  });

  testWidgets('kılavuz elle seçilir: ülke tespitini ezer', (tester) async {
    for (final g in kGuidelines) {
      expect(await _guideline(tester, lang: 'tr', country: 'TR', saved: 'other_$g'), g);
      expect(await _guideline(tester, lang: 'es'), isNull); // Ülke bilinmiyorsa kılavuz varsayılmaz.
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
    final manualHeading = find.text('Ülken listede yok mu? Kılavuzunu kendin seç');
    await tester.scrollUntilVisible(manualHeading, 200);
    expect(manualHeading.hitTestable(), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Japan Resuscitation Council'), 200);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Japan Resuscitation Council'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Japan Resuscitation Council'));
    await tester.pumpAndSettle();
    expect(Progress.i.protocol, 'other_jrc');
    expect(currentProtocol, 'jrc');
    expect(protocolLabel, 'Başka bir ülke (JRC)');
  });

  testWidgets('ülke bilinmiyorsa ilk seçimde Vietnam ve sağlık kaynağı görünür', (tester) async {
    await _guideline(tester, lang: 'en', country: 'ZZ');
    await tester.pumpWidget(MaterialApp(
      home: Builder(builder: (context) => TextButton(
        onPressed: () => askProtocolCountry(context),
        child: const Text('Open'),
      )),
    ));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Which country are you in?'), findsOneWidget);
    final vietnam = find.byKey(const ValueKey('protocol-region-vn'));
    await tester.scrollUntilVisible(vietnam, 300);
    expect(find.descendant(of: vietnam, matching: find.byType(IconButton)), findsOneWidget);
    await tester.tap(find.text('Việt Nam'));
    await tester.pumpAndSettle();
    expect(Progress.i.protocol, 'vn');
    expect(currentProtocol, 'aha');
    expect(needsProtocolCountry, isFalse);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Which country are you in?'), findsNothing);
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
      'tr': 'erc', 'de': 'erc', 'fr': 'erc', 'it': 'erc', 'es': 'erc', 'pl': 'erc', 'se': 'erc', 'ua': 'erc', 'no': 'nrr', 'fi': 'erc', 'hu': 'erc', 'my': 'aha', 'pk': 'aha', 'bd': 'aha', 'th': 'aha', 'il': 'aha', 'vn': 'aha', 'hr': 'erc', 'si': 'erc', 'gb': 'erc', //
      'ie': 'erc', 'ru': 'erc', 'us': 'aha', 'ca': 'aha', 'mx': 'aha', 'ar': 'aha', 'br': 'aha', 'sa': 'aha', 'eg': 'aha', //
      'in': 'aha', 'cn': 'aha', 'tw': 'aha', 'sg': 'aha', 'jp': 'jrc', 'kr': 'kacpr', 'au': 'anzcor', 'nz': 'anzcor',
    };
    want.forEach((cc, g) => expect(detectProtocolRegion(cc)!.guideline, g, reason: cc));
  });

  test('bulut değerleri: eski aha/erc ve bölge kimlikleri geçerli', () {
    for (final v in ['', 'aha', 'erc', 'jp', 'anz', 'other_erc', 'other_jrc', 'other_kacpr', 'other_anzcor']) {
      expect(isProtocolValue(v), isTrue, reason: v);
    }
    expect(isProtocolValue('xyz'), isFalse);
    expect(isProtocolValue(3), isFalse);
  });

  test('her kılavuz tüm satırlarda eksiksiz dolu; hiçbir bölgede null kılavuz yok', () {
    for (final r in kProtocolRegions) {
      expect(r.guideline, isNotNull, reason: r.id);
    }
    for (final row in kProtocolRows) {
      for (final g in kGuidelines) {
        expect(row.values[g], isNotNull, reason: '${row.topic} / $g');
      }
    }
  });
}

