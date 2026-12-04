import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/rhythms.dart';
import 'package:rythmo/rhythm_name.dart';
import 'package:rythmo/screens_atlas.dart';
import 'package:rythmo/rhythm_deep.dart';
import 'package:rythmo/sources.dart';
import 'package:rythmo/state.dart';

void main() {
  testWidgets('Ritim kartı adı ve Tanı, Anla, Sahada, Kaynak sekmelerini gösterir', (tester) async {
    Lang.i.code = 'tr';
    Progress.i.pro = true;
    addTearDown(() {
      Lang.i.code = 'en';
      Progress.i.pro = false;
    });
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 850);
    addTearDown(tester.view.reset);
    final r = rhythmById('af')!;
    await tester.pumpWidget(MaterialApp(home: RhythmDetailScreen(r: r)));
    expect(find.text(r.name), findsOneWidget);
    final name = find.widgetWithText(RhythmNameText, r.name);
    expect(find.descendant(of: name, matching: find.text(r.englishName)), findsOneWidget);
    expect(find.text(r.variants.last.note), findsOneWidget);
    for (final (tab, content) in [
      ('Anla', kDeep[r.id]!.remember),
      ('Sahada', r.field!.key),
      ('Kaynak', sourcesFor(r.id).last.title),
      ('Tanı', r.variants.last.note),
    ]) {
      final tabFinder = find.text(tab);
      await tester.ensureVisible(tabFinder);
      await tester.tap(tabFinder);
      await tester.pump();
      expect(find.text(content), findsWidgets, reason: tab);
    }
    expect(tester.takeException(), isNull);
  });
}
