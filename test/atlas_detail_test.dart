import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/rhythms.dart';
import 'package:rythmo/screens_atlas.dart';
import 'package:rythmo/sources.dart';
import 'package:rythmo/state.dart';

void main() {
  testWidgets('Ritim detayındaki kart içerikleri dokunmadan okunur', (tester) async {
    Lang.i.code = 'tr';
    Progress.i.pro = true;
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 850);
    addTearDown(tester.view.reset);
    final r = rhythmById('af')!;
    await tester.pumpWidget(MaterialApp(home: RhythmDetailScreen(r: r)));
    expect(find.text(r.name), findsOneWidget);
    expect(find.text(r.englishName), findsNothing);
    for (final content in [r.variants.last.note, r.comparison!.clue, r.field!.key, sourcesFor(r.id).last.title]) {
      await tester.scrollUntilVisible(find.text(content), 250, scrollable: find.byType(Scrollable).first);
      expect(find.text(content), findsWidgets);
    }
  });
}
