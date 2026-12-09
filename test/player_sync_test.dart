import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/cloud.dart';
import 'package:rythmo/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('A console XP reduction survives reopening and preserves offline rewards', () async {
    SharedPreferences.setMockInitialValues({'xp': 160, 'goldHearts': 3});
    final p = Progress.i;
    await p.load();
    final edits = Cloud.playerEdits(
      {'xp': 20, 'goldHearts': 1},
      {'xp': 150, 'goldHearts': 1},
      {'xp': p.xp, 'goldHearts': p.goldHearts},
    );
    expect(edits, {'xp': 20});
    await p.adminApply(edits);
    await p.load();
    expect(p.xp, 20);
    expect(p.goldHearts, 3);
    expect(Cloud.playerEdits({'xp': 20}, {'xp': 20}, {'xp': 25}), isEmpty);
  });

  test('First sync accepts existing progress but expires daily and weekly totals', () {
    final remote = {'xp': 40, 'weekXp': 12, 'week': 'previous', 'todayXp': 6, 'day': 'yesterday'};
    final local = {'xp': 80, 'weekXp': 0, 'week': 'current', 'todayXp': 0, 'day': 'today'};
    expect(Cloud.playerEdits(remote, {}, local), {'xp': 40});
  });
}
