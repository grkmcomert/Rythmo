import 'package:flutter/material.dart';
import 'course.dart';
import 'l10n.dart';
import 'rhythms.dart';
import 'state.dart';
import 'theme.dart';

class Medal {
  const Medal(this.id, this.titleTr, this.titleEn, this.descTr, this.descEn, this.icon, this.color, this.dark, this.test, {this.teaser = false, this.secret = false});
  final String id, titleTr, titleEn, descTr, descEn;
  String get title => t(titleTr, titleEn);
  String get desc => t(descTr, descEn);
  final IconData icon;
  final Color color, dark;
  final bool Function(Progress p) test;

  /// Ücretsiz kullanıcıya da görünen ilk rozetler.
  final bool teaser;

  /// Yalnızca kazanılınca listelenir (kurucu üye rozeti gibi).
  final bool secret;
}

bool _done(Progress p, String id) => p.isDone(id);

final List<Medal> kMedals = [
  Medal('first', 'İlk Atım', 'First Beat', 'İlk dersini tamamla.', 'Complete your first lesson.', Icons.favorite_rounded, C.heart, C.heartDark, (p) => p.doneCount >= 1, teaser: true),
  Medal('streak3', 'Isınma Turu', 'Warm-Up', '3 gün üst üste çalış.', 'Study 3 days in a row.', Icons.local_fire_department_rounded, C.orange, C.orangeDark, (p) => p.bestStreak >= 3, teaser: true),
  Medal('perfect1', 'Kusursuz', 'Flawless', 'Bir dersi hiç hata yapmadan bitir.', 'Finish a lesson without a single mistake.', Icons.star_rounded, C.sun, C.sunDark, (p) => p.perfectCount >= 1, teaser: true),
  Medal('streak7', 'Haftalık Ritim', 'Weekly Rhythm', '7 gün üst üste çalış.', 'Study 7 days in a row.', Icons.calendar_month_rounded, C.sky, C.skyDark, (p) => p.bestStreak >= 7),
  Medal('streak30', 'Demir Kalp', 'Iron Heart', '30 gün üst üste çalış.', 'Study 30 days in a row.', Icons.shield_rounded, C.grape, C.grapeDark, (p) => p.bestStreak >= 30),
  Medal('perfect10', 'Titiz Göz', 'Sharp Eye', '10 dersi 3 yıldızla bitir.', 'Finish 10 lessons with 3 stars.', Icons.visibility_rounded, C.mint, C.mintDark, (p) => p.perfectCount >= 10),
  Medal('xp500', 'Yarım Bin', 'Half a Thousand', 'Toplam 500 XP topla.', 'Earn 500 XP in total.', Icons.bolt_rounded, C.sun, C.sunDark, (p) => p.xp >= 500),
  Medal('xp2000', 'Çalışkan Arı', 'Busy Bee', 'Toplam 2000 XP topla.', 'Earn 2000 XP in total.', Icons.rocket_launch_rounded, C.orange, C.orangeDark, (p) => p.xp >= 2000),
  Medal('sinus', 'Sinüs Ustası', 'Sinus Master', 'Sinüs sınavını geç.', 'Pass the sinus quiz.', Icons.waves_rounded, C.mint, C.mintDark, (p) => _done(p, 'v_sinus')),
  Medal('atrial', 'Atriyal Avcı', 'Atrial Hunter', 'Atriyal ritimler sınavını geç.', 'Pass the atrial quiz.', Icons.grain_rounded, C.sky, C.skyDark, (p) => _done(p, 'v_atriyal')),
  Medal('ventr', 'Geniş QRS Avcısı', 'Wide QRS Hunter', 'Ventriküler ritimler sınavını geç.', 'Pass the ventricular quiz.', Icons.track_changes_rounded, C.orange, C.orangeDark, (p) => _done(p, 'v_ventrikuler')),
  Medal('arrest', 'Kalp Durması Kahramanı', 'Arrest Hero', 'Kalp durması sınavını geç.', 'Pass the cardiac arrest quiz.', Icons.electric_bolt_rounded, C.heart, C.heartDark, (p) => _done(p, 'v_arrest')),
  Medal('blocks', 'Blok Bilgesi', 'Block Sage', 'Blok sınavını geç.', 'Pass the block quiz.', Icons.link_off_rounded, C.teal, C.tealDark, (p) => _done(p, 'v_blok')),
  Medal('atlas', 'Tam Atlas', 'Full Atlas', 'Tüm ritim derslerini bitir.', 'Finish every rhythm lesson.', Icons.menu_book_rounded, C.grape, C.grapeDark, (p) => p.atlasEver || learnedRhythms().length >= kRhythms.length),
  Medal('final', 'Usta Ritimci', 'Rhythm Master', 'Büyük finali geç.', 'Pass the grand finale.', Icons.workspace_premium_rounded, C.sun, C.sunDark, (p) => _done(p, 'final')),
  Medal('founder', 'Kurucu Üye', 'Founding Member', 'Kurucu üye teklifiyle Pro oldun.', 'You joined Pro with the founding member offer.', Icons.diamond_rounded, C.heart, C.heartDark, (p) => p.founderEver,
      secret: true),
];

/// Listelenecek rozetler: gizli rozet yalnızca kazanıldıysa görünür.
List<Medal> listedMedals(Set<String> earned) => [for (final m in kMedals) if (!m.secret || earned.contains(m.id)) m];

Set<String> earnedMedalIds([Progress? p]) {
  final pr = p ?? Progress.i;
  return {for (final m in kMedals) if (m.test(pr)) m.id};
}

/// Rozet madalyonu: halkalı, hafif parlak, kilitliyken gri.
class MedalView extends StatelessWidget {
  const MedalView({super.key, required this.medal, this.earned = true, this.locked = false, this.size = 76});
  final Medal medal;
  final bool earned, locked;
  final double size;

  @override
  Widget build(BuildContext context) {
    final on = earned && !locked;
    final c = on ? medal.color : C.lock;
    final d = on ? medal.dark : C.lockDark;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(alignment: Alignment.center, children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: d,
            boxShadow: [BoxShadow(color: d.withValues(alpha: .55), offset: const Offset(0, 4))],
          ),
        ),
        Container(
          width: size - 8,
          height: size - 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color.lerp(c, Colors.white, .28)!, c]),
          ),
        ),
        Container(
          width: size - 22,
          height: size - 22,
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white.withValues(alpha: .5), width: 2)),
          child: Icon(locked ? Icons.lock_rounded : medal.icon, color: Colors.white.withValues(alpha: on ? 1 : .8), size: size * .42),
        ),
      ]),
    );
  }
}
