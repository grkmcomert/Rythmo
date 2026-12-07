import 'dart:math';
import 'package:flutter/material.dart';
import 'l10n.dart';
import 'state.dart';
import 'theme.dart';

// ───────────────────────────── Kombo ─────────────────────────────

/// Üst üste doğru cevap çarpanı: 3'te x2, 5'te x3, 8'de x4.
int comboMultiplier(int combo) => combo >= 8 ? 4 : (combo >= 5 ? 3 : (combo >= 3 ? 2 : 1));

/// Her doğru cevabın XP'si (kombo çarpanıyla).
int answerXp(int combo) => 2 * comboMultiplier(combo);

// ───────────────────────────── Seri ─────────────────────────────

const kStreakMilestones = [3, 7, 14, 30, 50, 100, 200, 365];

bool isStreakMilestone(int s) => kStreakMilestones.contains(s) || (s > 365 && s % 100 == 0);

// ───────────────────────────── Sandık ─────────────────────────────

enum RewardKind { xp, freeze, goldHeart }

class Reward {
  const Reward(this.kind, this.amount, {this.jackpot = false});
  final RewardKind kind;
  final int amount;
  final bool jackpot;

  String get title => switch (kind) {
        RewardKind.xp => '+$amount XP',
        RewardKind.freeze => t('Seri Koruma', 'Streak Freeze'),
        RewardKind.goldHeart => t('Altın Kalp', 'Golden Heart'),
      };

  String get desc => switch (kind) {
        RewardKind.xp => jackpot ? t('BÜYÜK İKRAMİYE!', 'JACKPOT!') : t('Bonus XP kazandın.', 'Bonus XP added to your total.'),
        RewardKind.freeze => t('Bir gün ara verirsen serin bozulmaz, seri koruman devreye girer.', 'Miss a day and your streak freezes instead of breaking.'),
        RewardKind.goldHeart => t('Kalplerin bitince devreye girer, dersin yarıda kalmaz.', 'Kicks in when you run out of hearts and saves the lesson.'),
      };

  IconData get icon => switch (kind) {
        RewardKind.xp => Icons.bolt_rounded,
        RewardKind.freeze => Icons.ac_unit_rounded,
        RewardKind.goldHeart => Icons.favorite_rounded,
      };

  Color get color => switch (kind) {
        RewardKind.xp => C.sunDark,
        RewardKind.freeze => C.skyDark,
        RewardKind.goldHeart => const Color(0xFFE5A100),
      };

  Future<void> apply() => Progress.i.grant(
        xp: kind == RewardKind.xp ? amount : 0,
        freeze: kind == RewardKind.freeze ? amount : 0,
        goldHeart: kind == RewardKind.goldHeart ? amount : 0,
        chest: true,
      );
}

/// Yalnızca testler/tanıtım videosu için: bir sonraki sandığın ödülünü sabitler.
@visibleForTesting
Reward? debugNextReward;

/// Ders sonu sandığı: çoğunlukla XP, bazen seri koruma ya da altın kalp, nadiren büyük ikramiye.
/// Dolu olan ödül (koruma / altın kalp) yerine XP verilir ki sandık hiç boş çıkmasın.
Reward rollChest([Random? rnd]) {
  final fixed = debugNextReward;
  if (fixed != null) {
    debugNextReward = null;
    return fixed;
  }
  final r = (rnd ?? Random()).nextDouble();
  final p = Progress.i;
  if (r < 0.06) return const Reward(RewardKind.xp, 75, jackpot: true);
  if (r < 0.26) return p.goldHearts < Progress.maxGoldHearts ? const Reward(RewardKind.goldHeart, 1) : const Reward(RewardKind.xp, 25);
  if (r < 0.44) return p.freezes < Progress.maxFreezes ? const Reward(RewardKind.freeze, 1) : const Reward(RewardKind.xp, 30);
  if (r < 0.70) return const Reward(RewardKind.xp, 40);
  return const Reward(RewardKind.xp, 20);
}

/// Günlük görev sandığı: her zaman dolu, öncelik seri koruma ya da altın kalp.
List<Reward> questChestRewards([Random? rnd]) {
  final p = Progress.i;
  final out = <Reward>[const Reward(RewardKind.xp, 50)];
  if (p.freezes < Progress.maxFreezes && (p.goldHearts >= Progress.maxGoldHearts || (rnd ?? Random()).nextBool())) {
    out.add(const Reward(RewardKind.freeze, 1));
  } else if (p.goldHearts < Progress.maxGoldHearts) {
    out.add(const Reward(RewardKind.goldHeart, 1));
  } else {
    out.add(const Reward(RewardKind.xp, 30));
  }
  return out;
}

/// Ders sonunda sandık çıkma ihtimali. İlk ders garantili (kanca), kusursuz ders ve uzun kombo şansı artırır.
double chestChance({required bool perfect, required int maxCombo}) {
  if (Progress.i.chestsOpened == 0) return 1;
  var c = 0.25;
  if (perfect) c += 0.15;
  if (maxCombo >= 8) c += 0.10;
  return c;
}

// ───────────────────────────── Günlük görevler ─────────────────────────────

class Quest {
  const Quest(this.key, this.target);
  final String key;
  final int target;

  int get value => min(Progress.i.questValue(key), target);
  bool get done => Progress.i.questValue(key) >= target;

  String get title => switch (key) {
        'correct' => t('{0} doğru cevap ver', 'Get {0} answers right', [target]),
        'combo' => t('Üst üste {0} doğru cevap ver','Hit a {0}-answer combo', [target]),
        'perfect' => t('Bir dersi kusursuz bitir', 'Finish a lesson flawlessly'),
        'lessons' => t('{0} ders bitir', 'Finish {0} lessons', [target]),
        'xp' => t('{0} XP kazan', 'Earn {0} XP', [target]),
        'blitz' => t('60 saniyelik bir tur oyna', 'Play a 60-second round'),
        _ => key,
      };

  IconData get icon => switch (key) {
        'correct' => Icons.check_circle_rounded,
        'combo' => Icons.local_fire_department_rounded,
        'perfect' => Icons.star_rounded,
        'lessons' => Icons.school_rounded,
        'xp' => Icons.bolt_rounded,
        'blitz' => Icons.timer_rounded,
        _ => Icons.flag_rounded,
      };
}

const _questPool = <String, List<int>>{
  'correct': [10, 15, 20],
  'combo': [4, 6, 8],
  'perfect': [1],
  'lessons': [2, 3],
  'xp': [40, 60, 80],
  'blitz': [1],
};

/// O günün 3 görevi: tarihten türetilir, gün boyu değişmez, herkes aynı gün aynı görevleri görür.
List<Quest> questsFor(String date) {
  var seed = 17;
  for (final c in date.codeUnits) {
    seed = (seed * 31 + c) & 0x7fffffff;
  }
  final rnd = Random(seed);
  final keys = _questPool.keys.toList()..shuffle(rnd);
  return [
    for (final k in keys.take(3)) Quest(k, _questPool[k]![rnd.nextInt(_questPool[k]!.length)]),
  ];
}

List<Quest> get todayQuests => questsFor(Progress.i.today);

int get questsDone => todayQuests.where((q) => q.done).length;

bool get questChestReady => questsDone == 3 && !(Progress.i.questDate == Progress.i.today && Progress.i.questClaimed);

// ───────────────────────────── Lig ─────────────────────────────

class League {
  const League(this.tr, this.en, this.color, this.dark);
  final String tr, en;
  final Color color, dark;
  String get name => t(tr, en);
}

const kLeagues = [
  League('Bronz Lig', 'Bronze League', Color(0xFFE09A5B), Color(0xFFB8733A)),
  League('Gümüş Lig', 'Silver League', Color(0xFFB8C2D4), Color(0xFF8D98AD)),
  League('Altın Lig', 'Gold League', C.sun, C.sunDark),
  League('Elmas Lig', 'Diamond League', C.sky, C.skyDark),
];

League get currentLeague => kLeagues[Progress.i.league.clamp(0, kLeagues.length - 1)];
