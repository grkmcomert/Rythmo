import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/l10n_key.dart';

void main() {
  test('translation keys match published assets on native and web', () {
    const publishedKeys = {
      'Atlas': '734f216c',
      'Rhythm card': 'd2597bb5',
      'Undo last step': '559bfb51',
      'Your progress is saved in this browser.': '818d3379',
    };
    publishedKeys.forEach((source, key) => expect(keyOf(source), key));
  });
}
