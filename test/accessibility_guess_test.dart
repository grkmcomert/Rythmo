import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/rhythms.dart';
import 'package:rythmo/state.dart';
import 'package:rythmo/strip.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Şeridin ekran okuyucu metni ölçütleri verir, ritmin adını vermez', () {
    for (final code in ['tr', 'en']) {
      Lang.i.code = code;
      for (final r in kRhythms) {
        final label = stripSemanticsLabel(r.id);
        expect(label, contains(r.qrs), reason: '${r.id} ($code)');
        expect(label.toLowerCase(), isNot(contains(r.englishName.toLowerCase())), reason: '${r.id} ($code) adı söylüyor');
        if (code == 'tr') {
          expect(label.toLowerCase(), isNot(contains(r.name.toLowerCase())), reason: '${r.id} adı söylüyor');
        }
      }
    }
  });

  test('Doğru tahmin ritmi yarın tekrar sorulacak şekilde hata defterine yazar', () async {
    SharedPreferences.setMockInitialValues({});
    await Progress.i.load();
    Progress.i.review.clear();
    Progress.i.recordAnswer('af', true);
    expect(Progress.i.review.containsKey('af'), isFalse);
    Progress.i.noteGuess('af');
    expect(Progress.i.review['af']?.$1, 0);
    expect(Progress.i.reviewDue, isNot(contains('af')), reason: 'bugün değil, yarın gelir');
  });
}
