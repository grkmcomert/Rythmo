import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/course.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/rhythms.dart';
import 'package:rythmo/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Temeller ve Sinüs Ritimleri ücretsiz; Pro ipuçları bu bölümler bitene kadar gizli', () async {
    SharedPreferences.setMockInitialValues({});
    await Progress.i.load();
    Progress.i.pro = false;
    Progress.i.stars.clear();

    expect(kFreeUnits, 2);
    expect(kUnits[1].name.toLowerCase(), contains('sin'));
    expect(isProLocked(kUnits[1].lessons.first), isFalse);
    expect(isProLocked(kUnits[2].lessons.first), isTrue);
    expect(proHintsVisible, isFalse);

    // Ücretsiz bölümlerin hepsi bitmeden ipucu yok.
    for (final l in kUnits[0].lessons) {
      Progress.i.stars[l.id] = 3;
    }
    expect(proHintsVisible, isFalse);

    for (final l in kUnits[1].lessons) {
      Progress.i.stars[l.id] = 3;
    }
    expect(proHintsVisible, isTrue);

    Progress.i.pro = true;
    expect(proHintsVisible, isFalse);
  });

  test('Şok verilen ritimler: VF, VT, Torsades, Polimorfik VT', () {
    // Polimorfik VT yalnızca Türkçe içerikte var; dil Türkçeyken bütün şoklanabilir ritimler bulunur.
    Lang.i.code = 'tr';
    addTearDown(() => Lang.i.code = 'en');
    expect(kShockableIds, {'vf', 'vt', 'torsades', 'polyVT'});
    for (final r in kRhythms) {
      expect(isShockable(r.id), kShockableIds.contains(r.id));
    }
    for (final id in kShockableIds) {
      expect(rhythmById(id), isNotNull);
    }
  });
}
