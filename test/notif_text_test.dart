import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/l10n_ready.dart';
import 'package:rythmo/notif_text.dart';

void main() {
  test('Her yayınlanan dilin kendi bildirim metinleri var ve yer tutucular korunur', () {
    final en = NotifText.of('en');
    for (final code in kReadyLangCodes) {
      final n = NotifText.of(code);
      if (code != 'en') expect(identical(n, en), isFalse, reason: '$code İngilizceye düşüyor');
      expect(n.daily, isNotEmpty, reason: code);
      expect(n.back.length, en.back.length, reason: code);
      for (final s in [n.streakTitle, n.lastCallTitle, n.weakTitle]) {
        expect(s, contains('{0}'), reason: '$code: $s');
      }
      for (final s in [n.channel, n.streakBody, n.streakBodyFreeze, n.lastCallBody, n.weakBody, n.questTitle, n.questBody, n.leagueTitle, n.leagueBody]) {
        expect(s.trim(), isNotEmpty, reason: code);
      }
    }
    expect(fillNotif(NotifText.of('tr').streakTitle, [7]), '7 günlük serin tehlikede 🔥');
  });
}
