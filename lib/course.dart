import 'dart:math';
import 'package:flutter/material.dart';
import 'expanded_locale_codes.dart';
import 'l10n.dart';
import 'rhythm_deep.dart';
import 'rhythm_lesson_cases.dart';
import 'rhythm_lesson_hooks.dart';
import 'rhythms.dart';
import 'sources.dart';
import 'state.dart';
import 'synth.dart';
import 'theme.dart';

// ─────────────────────────── Ders yapısı ───────────────────────────

enum LessonKind { concept, rhythm, review, practice, finalExam, caseDrill }

/// Vaka antrenmanlarının çevirisi tamamlanmış diller.
const kCaseLangs = {'tr', 'en', ...kExpandedLocaleCodes};

/// "Kalp Nasıl Çalışır?" dersinin çevirisi tamamlanmış diller.
const kHeartLessonLangs = {'tr', 'en', ...kExpandedLocaleCodes};

class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.titleEn,
    required this.kind,
    required this.icon,
    this.rhythmIds = const [],
    this.count = 8,
    this.blurb = '',
    this.blurbEn = '',
    this.caseId = '',
    this.since = 0,
  });
  final String id, title, titleEn, blurb, blurbEn;
  final LessonKind kind;
  final IconData icon;

  /// Vaka antrenmanı dersinin vakası (extras.dart'taki kCases kimliği).
  final String caseId;
  final List<String> rhythmIds;
  final int count;

  /// Dersin geldiği içerik sürümü; 0 ilk sürümdeki dersler.
  /// Yeni ders eklerken mağazadaki sürümde kullanılan en büyük sayının bir fazlasını ver; aynı güncellemede
  /// gelen dersler aynı sayıyı alır. [kContentVersion] buradan hesaplanır, eski kullanıcının "Tam Atlas" rozeti
  /// de bu sayıyla korunur (bkz. [atlasDoneAt]).
  final int since;

  /// İlk sürümden sonra eklenen ders. Pro ipuçları ve bölüm sınavları, bunun yüzünden bütün dersleri
  /// bitirmiş eski kullanıcıları geri çevirmez (bkz. [proHintsVisible], [_lateRhythmIds]).
  bool get addedLater => since > 0;

  String? get rhythmId => kind == LessonKind.rhythm ? rhythmIds.firstOrNull : null;
  String get name => rhythmId == null ? t(title, titleEn) : rhythmById(rhythmId!)?.name ?? t(title, titleEn);
  String get desc => t(blurb, blurbEn);

  List<String> get descriptionRhythmIds => switch (id) {
    'p_arrest' => const ['vf', 'vt', 'asystole', 'pea', 'torsades'],
    'p_irreg' => const ['af', 'flutter', 'mat', 'pac', 'sinArr'],
    'p_wide' => const ['pvc', 'vt', 'torsades', 'idio', 'paced'],
    _ => const [],
  };
}

class Unit {
  const Unit(this.title, this.titleEn, this.subtitle, this.subtitleEn, this.color, this.dark, this.allLessons);
  final String title, titleEn, subtitle, subtitleEn;
  final Color color, dark;

  /// Dile bakmadan bütün dersler.
  final List<Lesson> allLessons;

  /// Seçili dilde görünen dersler.
  List<Lesson> get lessons => [
    for (final lesson in allLessons)
      if ((lesson.rhythmId == null || rhythmById(lesson.rhythmId!) != null) &&
          (lesson.kind != LessonKind.caseDrill || kCaseLangs.contains(Lang.i.code)) &&
          (lesson.id != 'c_kalp' || kHeartLessonLangs.contains(Lang.i.code)))
        lesson,
  ];

  String get name => t(title, titleEn);
  String get sub => t(subtitle, subtitleEn);
}

const kUnits = <Unit>[
  Unit('Temeller', 'The Basics', 'Kâğıt, dalgalar, ritim okuma', 'Paper, waves, reading a rhythm', C.grape, C.grapeDark, [
    // Sıra önemli: önce dalgaların adı (P, QRS, R...), sonra kâğıt ve aralıklar, en son hız ve 5 adımlı okuma.
    // Hiçbir ders, henüz öğretilmemiş bir şeyi (ör. R dalgası) sormaz.
    // En başta kalbin kendisi: odacıklar, kapaklar ve kanın yolu. Sonradan eklendi; eski kullanıcıları kilitlemez.
    Lesson(id: 'c_kalp', title: 'EKG Aslında Nedir?', titleEn: 'What an ECG Really Shows', kind: LessonKind.concept, icon: Icons.monitor_heart_rounded, blurb: 'Kalpteki her olay EKG’de hangi dalga?', blurbEn: 'Which ECG wave matches each event in the heart?', since: 3),
    Lesson(id: 'c_dalga', title: 'Bir Atımın Dalgaları', titleEn: 'The Waves of a Beat', kind: LessonKind.concept, icon: Icons.show_chart_rounded, blurb: 'P, QRS, T ve kalbin elektrik yolu', blurbEn: 'P, QRS, T and the heart’s wiring'),
    Lesson(id: 'c_kagit', title: 'EKG Kâğıdı', titleEn: 'The ECG Paper', kind: LessonKind.concept, icon: Icons.grid_on_rounded, blurb: 'Kareler, süre ve aralıklar', blurbEn: 'Squares, time and intervals'),
    Lesson(id: 'c_okuma', title: '5 Adımlı Okuma', titleEn: '5-Step Reading', kind: LessonKind.concept, icon: Icons.checklist_rounded, blurb: 'Hız, düzen, P dalgası, PR aralığı ve QRS', blurbEn: 'Rate, rhythm, P, PR, QRS'),
  ]),
  Unit('Sinüs Ritimleri', 'Sinus Rhythms', 'Her şeyin başladığı yer', 'Where everything starts', C.mint, C.mintDark, [
    Lesson(id: 'r_nsr', title: 'Normal Sinüs Ritmi', titleEn: 'Normal Sinus Rhythm', kind: LessonKind.rhythm, icon: Icons.favorite_rounded, rhythmIds: ['nsr']),
    Lesson(id: 'r_sinBrady', title: 'Sinüs Bradikardisi', titleEn: 'Sinus Bradycardia', kind: LessonKind.rhythm, icon: Icons.slow_motion_video_rounded, rhythmIds: ['sinBrady']),
    Lesson(id: 'r_sinTachy', title: 'Sinüs Taşikardisi', titleEn: 'Sinus Tachycardia', kind: LessonKind.rhythm, icon: Icons.bolt_rounded, rhythmIds: ['sinTachy']),
    Lesson(id: 'r_sinArr', title: 'Sinüs Aritmisi', titleEn: 'Sinus Arrhythmia', kind: LessonKind.rhythm, icon: Icons.air_rounded, rhythmIds: ['sinArr']),
    Lesson(id: 'r_sinPause', title: 'Sinüs Durması (Duraklaması)', titleEn: 'Sinus Pause (Sinus Arrest)', kind: LessonKind.rhythm, icon: Icons.pause_circle_outline_rounded, rhythmIds: ['sinPause'], since: 2),
    Lesson(id: 'v_sinus', title: 'Sinüs Sınavı', titleEn: 'Sinus Quiz', kind: LessonKind.review, icon: Icons.emoji_events_rounded, rhythmIds: ['nsr', 'sinBrady', 'sinTachy', 'sinArr', 'sinPause'], count: 9),
  ]),
  Unit('Atriyal Ritimler', 'Atrial Rhythms', 'Düzensizliğin başladığı yer', 'Where the irregularity begins', C.sky, C.skyDark, [
    Lesson(id: 'r_pac', title: 'Prematüre Atriyal Kontraksiyon', titleEn: 'Premature Atrial Contraction', kind: LessonKind.rhythm, icon: Icons.flash_on_rounded, rhythmIds: ['pac']),
    Lesson(id: 'r_mat', title: 'Multifokal Atriyal Taşikardi', titleEn: 'Multifocal Atrial Tachycardia', kind: LessonKind.rhythm, icon: Icons.shuffle_rounded, rhythmIds: ['mat']),
    Lesson(id: 'r_wap', title: 'Gezgin Atriyal Pacemaker', titleEn: 'Wandering Atrial Pacemaker', kind: LessonKind.rhythm, icon: Icons.explore_rounded, rhythmIds: ['wap'], since: 2),
    Lesson(id: 'r_at', title: 'Atriyal Taşikardi', titleEn: 'Atrial Tachycardia', kind: LessonKind.rhythm, icon: Icons.directions_run_rounded, rhythmIds: ['at'], since: 2),
    Lesson(id: 'r_af', title: 'Atriyal Fibrilasyon', titleEn: 'Atrial Fibrillation', kind: LessonKind.rhythm, icon: Icons.grain_rounded, rhythmIds: ['af']),
    Lesson(id: 'r_flutter', title: 'Atriyal Flutter', titleEn: 'Atrial Flutter', kind: LessonKind.rhythm, icon: Icons.signal_cellular_alt_rounded, rhythmIds: ['flutter']),
    Lesson(id: 'v_atriyal', title: 'Atriyal Ritimler Sınavı', titleEn: 'Atrial Quiz', kind: LessonKind.review, icon: Icons.emoji_events_rounded, rhythmIds: ['pac', 'mat', 'wap', 'at', 'af', 'flutter', 'sinArr'], count: 10),
  ]),
  Unit('Nodal Ritimler', 'Nodal Rhythms', 'AV düğümü ve çevresi', 'The AV node and around it', C.sun, C.sunDark, [
    Lesson(id: 'r_svt', title: 'Supraventriküler Taşikardi', titleEn: 'Supraventricular Tachycardia', kind: LessonKind.rhythm, icon: Icons.speed_rounded, rhythmIds: ['svt']),
    Lesson(id: 'r_junctional', title: 'Junctional (Nodal) Ritim', titleEn: 'Junctional (Nodal) Rhythm', kind: LessonKind.rhythm, icon: Icons.hub_rounded, rhythmIds: ['junctional']),
    Lesson(id: 'r_pjc', title: 'Prematüre Junctional Kontraksiyon', titleEn: 'Premature Junctional Contraction', kind: LessonKind.rhythm, icon: Icons.arrow_circle_right_rounded, rhythmIds: ['pjc'], since: 2),
    Lesson(id: 'r_accJunc', title: 'Akselere Junctional Ritim', titleEn: 'Accelerated Junctional Rhythm', kind: LessonKind.rhythm, icon: Icons.fast_forward_rounded, rhythmIds: ['accJunc'], since: 2),
    Lesson(id: 'v_nodal', title: 'Nodal Ritimler Sınavı', titleEn: 'Nodal Quiz', kind: LessonKind.review, icon: Icons.emoji_events_rounded, rhythmIds: ['svt', 'junctional', 'pjc', 'accJunc', 'sinTachy', 'flutter'], count: 9),
  ]),
  Unit('Ventriküler Ritimler', 'Ventricular Rhythms', 'Geniş QRS bölgesi', 'The wide QRS zone', C.orange, C.orangeDark, [
    Lesson(id: 'r_pvc', title: 'Prematüre Ventriküler Kontraksiyon', titleEn: 'Premature Ventricular Contraction', kind: LessonKind.rhythm, icon: Icons.skip_next_rounded, rhythmIds: ['pvc']),
    Lesson(id: 'r_bigeminy', title: 'Ventriküler Bigemini', titleEn: 'Ventricular Bigeminy', kind: LessonKind.rhythm, icon: Icons.swap_horiz_rounded, rhythmIds: ['bigeminy']),
    Lesson(id: 'r_trigeminy', title: 'Ventriküler Trigemini', titleEn: 'Ventricular Trigeminy', kind: LessonKind.rhythm, icon: Icons.filter_3_rounded, rhythmIds: ['trigeminy'], since: 2),
    Lesson(id: 'r_idio', title: 'İdyoventriküler Ritim', titleEn: 'Idioventricular Rhythm', kind: LessonKind.rhythm, icon: Icons.hourglass_bottom_rounded, rhythmIds: ['idio']),
    Lesson(id: 'r_aivr', title: 'Akselere İdyoventriküler Ritim', titleEn: 'Accelerated Idioventricular Rhythm', kind: LessonKind.rhythm, icon: Icons.restore_rounded, rhythmIds: ['aivr'], since: 2),
    Lesson(id: 'r_vt', title: 'Ventriküler Taşikardi', titleEn: 'Ventricular Tachycardia', kind: LessonKind.rhythm, icon: Icons.warning_amber_rounded, rhythmIds: ['vt']),
    Lesson(id: 'r_nsvt', title: 'Kısa Ventriküler Taşikardi Salvosu', titleEn: 'Non-Sustained Ventricular Tachycardia', kind: LessonKind.rhythm, icon: Icons.stacked_line_chart_rounded, rhythmIds: ['nsvt'], since: 2),
    Lesson(id: 'r_torsades', title: 'Torsades de Pointes', titleEn: 'Torsades de Pointes', kind: LessonKind.rhythm, icon: Icons.cyclone_rounded, rhythmIds: ['torsades']),
    Lesson(id: 'r_polyVT', title: 'Polimorfik Ventriküler Taşikardi', titleEn: 'Polymorphic Ventricular Tachycardia', kind: LessonKind.rhythm, icon: Icons.waves_rounded, rhythmIds: ['polyVT'], since: 2),
    Lesson(id: 'v_ventrikuler', title: 'Ventriküler Ritimler Sınavı', titleEn: 'Ventricular Quiz', kind: LessonKind.review, icon: Icons.emoji_events_rounded, rhythmIds: ['pvc', 'bigeminy', 'trigeminy', 'idio', 'aivr', 'vt', 'nsvt', 'torsades', 'polyVT'], count: 12),
  ]),
  Unit('Kalp Durması', 'Cardiac Arrest', 'Hayat kurtaran ritimler', 'The life-saving trio', C.heart, C.heartDark, [
    Lesson(id: 'r_vf', title: 'Ventriküler Fibrilasyon', titleEn: 'Ventricular Fibrillation', kind: LessonKind.rhythm, icon: Icons.electric_bolt_rounded, rhythmIds: ['vf']),
    Lesson(id: 'r_asystole', title: 'Asistoli', titleEn: 'Asystole', kind: LessonKind.rhythm, icon: Icons.horizontal_rule_rounded, rhythmIds: ['asystole']),
    Lesson(id: 'r_pea', title: 'Nabızsız Elektriksel Aktivite', titleEn: 'Pulseless Electrical Activity', kind: LessonKind.rhythm, icon: Icons.monitor_heart_rounded, rhythmIds: ['pea']),
    Lesson(id: 'r_agonal', title: 'Ağonal Ritim', titleEn: 'Agonal Rhythm', kind: LessonKind.rhythm, icon: Icons.heart_broken_rounded, rhythmIds: ['agonal'], since: 2),
    Lesson(id: 'v_arrest', title: 'Kalp Durması Sınavı', titleEn: 'Cardiac Arrest Quiz', kind: LessonKind.review, icon: Icons.emoji_events_rounded, rhythmIds: ['vf', 'asystole', 'pea', 'agonal', 'vt', 'torsades'], count: 11),
  ]),
  Unit('AV Bloklar ve Pacemaker', 'AV Blocks & Pacemaker', 'Atriyum ile ventrikül küs', 'When atria and ventricles stop talking', C.teal, C.tealDark, [
    Lesson(id: 'r_av1', title: '1. Derece AV Blok', titleEn: '1st-Degree Atrioventricular Block', kind: LessonKind.rhythm, icon: Icons.looks_one_rounded, rhythmIds: ['av1']),
    Lesson(id: 'r_mobitz1', title: '2. Derece AV Blok Mobitz 1 (Wenckebach)', titleEn: '2nd-Degree Atrioventricular Block Mobitz I (Wenckebach)', kind: LessonKind.rhythm, icon: Icons.trending_up_rounded, rhythmIds: ['mobitz1']),
    Lesson(id: 'r_mobitz2', title: '2. Derece AV Blok Mobitz 2', titleEn: '2nd-Degree Atrioventricular Block Mobitz II', kind: LessonKind.rhythm, icon: Icons.content_cut_rounded, rhythmIds: ['mobitz2']),
    Lesson(id: 'r_av2to1', title: '2:1 AV Blok', titleEn: '2:1 Atrioventricular Block', kind: LessonKind.rhythm, icon: Icons.looks_two_rounded, rhythmIds: ['av2to1'], since: 2),
    Lesson(id: 'r_av3', title: '3. Derece (Tam) AV Blok', titleEn: '3rd-Degree (Complete) Atrioventricular Block', kind: LessonKind.rhythm, icon: Icons.link_off_rounded, rhythmIds: ['av3']),
    Lesson(id: 'r_paced', title: 'Pacemaker Ritmi', titleEn: 'Paced Rhythm', kind: LessonKind.rhythm, icon: Icons.memory_rounded, rhythmIds: ['paced']),
    Lesson(id: 'v_blok', title: 'Blok Sınavı', titleEn: 'Block Quiz', kind: LessonKind.review, icon: Icons.emoji_events_rounded, rhythmIds: ['av1', 'mobitz1', 'mobitz2', 'av2to1', 'av3', 'paced'], count: 11),
  ]),
  Unit('Usta Sınavı', 'Master Exam', 'Hepsi bir arada', 'Everything in one', C.grape, C.grapeDark, [
    // Vaka antrenmanları: monitör değişir, kararı kullanıcı verir (ekran: extras.dart CaseScreen).
    Lesson(id: 'case_arrest', title: 'Vaka Antrenmanı 1', titleEn: 'Case Drill 1', kind: LessonKind.caseDrill, icon: Icons.electric_bolt_rounded, caseId: 'arrest', count: 5, blurb: 'Alışveriş merkezinde yığılan adam: kalp durması, şoklar ve dolaşımın geri dönüşü', blurbEn: 'Collapse at the shopping mall: cardiac arrest, shocks and return of circulation'),
    Lesson(id: 'case_nonshock', title: 'Vaka Antrenmanı 2', titleEn: 'Case Drill 2', kind: LessonKind.caseDrill, icon: Icons.hotel_rounded, caseId: 'nonshock', count: 3, blurb: 'Yatağında yanıtsız bulunan hasta: şoklanamayan kalp durması', blurbEn: 'Found unresponsive in bed: non-shockable cardiac arrest'),
    Lesson(id: 'case_torsades', title: 'Vaka Antrenmanı 3', titleEn: 'Case Drill 3', kind: LessonKind.caseDrill, icon: Icons.waves_rounded, caseId: 'torsades', count: 3, blurb: 'Kusma sonrası bayılan kadın: uzun QT ve torsades de pointes', blurbEn: 'Collapse after days of vomiting: long QT and torsades de pointes'),
    Lesson(id: 'case_tachy', title: 'Vaka Antrenmanı 4', titleEn: 'Case Drill 4', kind: LessonKind.caseDrill, icon: Icons.speed_rounded, caseId: 'tachy', count: 4, blurb: 'Ani başlayan çarpıntı: kararlı ve kararsız dar QRS’li taşikardi', blurbEn: 'Sudden palpitations: stable and unstable narrow-complex tachycardia'),
    Lesson(id: 'case_stableVt', title: 'Vaka Antrenmanı 5', titleEn: 'Case Drill 5', kind: LessonKind.caseDrill, icon: Icons.monitor_heart_rounded, caseId: 'stableVt', count: 3, blurb: 'Geniş QRS’li çarpıntı: kararlı ventriküler taşikardi kararsızlaşırsa', blurbEn: 'Wide-complex palpitations: stable ventricular tachycardia that turns unstable'),
    Lesson(id: 'case_rapidAf', title: 'Vaka Antrenmanı 6', titleEn: 'Case Drill 6', kind: LessonKind.caseDrill, icon: Icons.shuffle_rounded, caseId: 'rapidAf', count: 3, blurb: 'Düzensiz hızlı nabız: hızlı atriyal fibrilasyon ve hız kontrolü', blurbEn: 'Fast, irregular pulse: rapid atrial fibrillation and rate control'),
    Lesson(id: 'case_block', title: 'Vaka Antrenmanı 7', titleEn: 'Case Drill 7', kind: LessonKind.caseDrill, icon: Icons.link_off_rounded, caseId: 'block', count: 3, blurb: 'İki kez bayılan hasta: kararsız bradikardi ve kalp pili', blurbEn: 'Two fainting spells: unstable bradycardia and pacing'),
    Lesson(id: 'final', title: 'Büyük Final', titleEn: 'Grand Finale', kind: LessonKind.finalExam, icon: Icons.workspace_premium_rounded, count: 16, blurb: 'Tüm ritimlerden karışık sorular', blurbEn: 'Mixed questions from every rhythm'),
  ]),
];

/// Alıştırma turları. Yalnızca öğrenilmiş ritimlerden soru sorulur.
const kPractice = <Lesson>[
  Lesson(id: 'p_mix', title: 'Her Şeyden Biraz', titleEn: 'A Bit of Everything', kind: LessonKind.practice, icon: Icons.casino_rounded, count: 10, blurb: 'Öğrendiğin tüm ritimlerden karışık 10 soru', blurbEn: '10 mixed questions from every rhythm you have learned'),
  Lesson(id: 'p_arrest', title: 'Kalp Durması Turu', titleEn: 'Cardiac Arrest Round', kind: LessonKind.practice, icon: Icons.electric_bolt_rounded, count: 8, blurb: 'Ventriküler fibrilasyon, ventriküler taşikardi, asistoli, nabızsız elektriksel aktivite ve Torsades de Pointes', blurbEn: 'Ventricular fibrillation, ventricular tachycardia, asystole, pulseless electrical activity and Torsades de Pointes', rhythmIds: ['vf', 'vt', 'asystole', 'pea', 'torsades', 'polyVT', 'agonal']),
  Lesson(id: 'p_tachy', title: 'Hızlı Ritimler', titleEn: 'Fast Rhythms', kind: LessonKind.practice, icon: Icons.speed_rounded, count: 8, blurb: 'Taşikardiler: kim hangisi?', blurbEn: 'Tachycardias: which is which?', rhythmIds: ['sinTachy', 'svt', 'flutter', 'af', 'mat', 'vt', 'at', 'polyVT']),
  Lesson(id: 'p_slow', title: 'Yavaş Ritimler ve Bloklar', titleEn: 'Slow Rhythms & Blocks', kind: LessonKind.practice, icon: Icons.slow_motion_video_rounded, count: 8, blurb: 'Bradikardi ve AV bloklar', blurbEn: 'Bradycardia and AV blocks', rhythmIds: ['sinBrady', 'junctional', 'idio', 'av1', 'mobitz1', 'mobitz2', 'av3', 'sinPause', 'av2to1']),
  Lesson(id: 'p_irreg', title: 'Düzensizler', titleEn: 'The Irregulars', kind: LessonKind.practice, icon: Icons.shuffle_rounded, count: 8, blurb: 'Atriyal fibrilasyon, atriyal flutter, multifokal atriyal taşikardi, prematüre atriyal kontraksiyon ve sinüs aritmisi', blurbEn: 'Atrial fibrillation, atrial flutter, multifocal atrial tachycardia, premature atrial contraction and sinus arrhythmia', rhythmIds: ['af', 'flutter', 'mat', 'sinArr', 'pac', 'wap', 'pjc']),
  Lesson(id: 'p_wide', title: 'Geniş QRS Avı', titleEn: 'Wide QRS Hunt', kind: LessonKind.practice, icon: Icons.track_changes_rounded, count: 8, blurb: 'Prematüre ventriküler kontraksiyon, ventriküler taşikardi, Torsades de Pointes, idyoventriküler ritim ve pacemaker ritmi', blurbEn: 'Premature ventricular contraction, ventricular tachycardia, Torsades de Pointes, idioventricular rhythm and paced rhythm', rhythmIds: ['pvc', 'bigeminy', 'vt', 'torsades', 'idio', 'paced', 'trigeminy', 'nsvt', 'aivr', 'polyVT']),
  Lesson(id: 'p_shock', title: 'Şok mu, Değil mi?', titleEn: 'Shock or No Shock?', kind: LessonKind.practice, icon: Icons.monitor_heart_rounded, count: 10, blurb: 'Nabızsız hastada hızlı karar: şoklanabilir ritmi tanı', blurbEn: 'Fast decisions in a pulseless patient: spot the shockable rhythm', rhythmIds: ['vf', 'vt', 'torsades', 'asystole', 'pea', 'idio', 'polyVT', 'agonal']),
];

/// Seçili dilde görünen bütün dersler, sırayla.
List<Lesson> get kAllLessons => [for (final u in kUnits) ...u.lessons];

Unit unitOf(Lesson l) => kUnits.firstWhere((u) => u.lessons.contains(l));

bool isUnlocked(Lesson l) {
  final all = kAllLessons;
  final i = all.indexOf(l);
  if (i <= 0 || Progress.i.isDone(all[i - 1].id)) return true;
  // Sonradan araya ders eklendiyse ya da bu dersten sonrası zaten bitmişse kilit takılmaz:
  // bütün dersleri bitirmiş bir kullanıcı yeni dersin arkasındaki derslerde kilitli kalmamalı.
  for (var j = i + 1; j < all.length; j++) {
    if (Progress.i.isDone(all[j].id)) return true;
  }
  return false;
}

/// İlk [kFreeUnits] bölüm (Temeller + Sinüs Ritimleri) ücretsiz, geri kalanı Rhythmo Pro.
const kFreeUnits = 2;

/// Pro ipuçları (PRO etiketi, kilit, paywall metinleri) ücretsiz bölümler bitene kadar kullanıcıya gösterilmez.
/// Pro üyede zaten hiçbir ipucu çıkmaz.
bool get proHintsVisible {
  if (Progress.i.pro) return false;
  for (var i = 0; i < kFreeUnits && i < kUnits.length; i++) {
    for (final l in kUnits[i].lessons) {
      // Sonradan eklenen ücretsiz dersler Pro ipuçlarını geciktirmez (eski kullanıcılar için).
      if (!l.addedLater && !Progress.i.isDone(l.id)) return false;
    }
  }
  return true;
}

bool isProLocked(Lesson l) => !Progress.i.pro && kUnits.indexOf(unitOf(l)) >= kFreeUnits;

/// Sıradaki ders: en son bitirilen dersin hemen arkasındaki ders.
/// Kullanıcının gerisine sonradan eklenen bir ders onu geriye çekmez; açık görünür ve istediğinde girer.
/// Arkada bitmemiş ders kalmadıysa baştan ilk bitmemiş ders (ör. her şeyi bitirmiş kullanıcıya gelen yeni ders).
Lesson? currentLesson() {
  final all = kAllLessons;
  final last = all.lastIndexWhere((l) => Progress.i.isDone(l.id));
  if (last + 1 < all.length) return all[last + 1];
  for (final l in all) {
    if (!Progress.i.isDone(l.id)) return l;
  }
  return null;
}

/// Kullanıcının çoktan geçtiği yere sonradan eklenmiş, henüz yapılmamış ders: yolda "YENİ" etiketiyle görünür.
/// Sıfırdan başlayan ya da o bölüme henüz gelmemiş kullanıcıda etiket çıkmaz; ders onun için zaten sıradaki derstir.
bool isNewBehind(Lesson l, [Lesson? current]) =>
    l.addedLater && !Progress.i.isDone(l.id) && l != (current ?? currentLesson()) && isUnlocked(l);

Set<String> learnedRhythms() {
  final s = <String>{};
  for (final l in kAllLessons) {
    if (l.kind == LessonKind.rhythm && Progress.i.isDone(l.id)) s.addAll(l.rhythmIds);
  }
  return s;
}

/// Bütün ritimlerin dersi bitti mi? ("Tam Atlas" rozeti; seçili dile göre.)
bool atlasComplete() => learnedRhythms().length >= kRhythms.length;

/// Alıştırma turunda sorulabilecek (öğrenilmiş) ritimler.
List<String> practiceIds(Lesson l) {
  final learned = learnedRhythms();
  final base = l.rhythmIds.isEmpty ? kRhythms.map((r) => r.id).toList() : l.rhythmIds;
  return base.where(learned.contains).toList();
}

/// Alıştırma için en az 2 öğrenilmiş ritim gerekir.
bool practiceReady(Lesson l) => practiceIds(l).length >= 2;

// ─────────────────────────── Soru modeli ───────────────────────────

enum QKind { text, strip, stripPick, order, trace, measure, comparison }

class Question {
  const Question({
    required this.kind,
    required this.prompt,
    required this.options,
    required this.answer,
    required this.explain,
    this.stripId,
    this.seed = 1,
    this.pickIds = const [],
    this.pickSeeds = const [],
    this.optionRhythmIds = const [],
    this.correctOrder = const [],
    this.markedSquares = 0,
    this.promptRhythmId,
    this.explanationRhythmId,
    this.retry = false,
    this.tag,
  });

  final QKind kind;
  final String prompt;
  final List<String> options;
  final int answer;
  final String explain;
  final String? stripId;
  final int seed;
  final List<String> pickIds;
  final List<int> pickSeeds;
  final List<String> optionRhythmIds;
  final List<int> correctOrder;
  final int markedSquares;
  final String? promptRhythmId, explanationRhythmId;
  final bool retry;

  /// Sorunun ait olduğu ritim (zayıf nokta analizi için).
  final String? tag;

  String? optionRhythmId(int index) => optionRhythmIds.isEmpty ? null : optionRhythmIds[index];

  Question asRetry({bool reorder = false}) {
    // A retry changes option positions while keeping their rhythm IDs and strips aligned.
    // The three trace zones refer to physical positions on the reference beat.
    final indices = List.generate(options.length, (index) => index);
    final stripOptions = kind == QKind.stripPick || kind == QKind.comparison;
    if (reorder && kind != QKind.trace) {
      indices.add(indices.removeAt(0));
    }
    return Question(
        kind: kind,
        prompt: prompt,
        options: stripOptions
            ? options
            : [for (final index in indices) options[index]],
        answer: indices.indexOf(answer),
        explain: explain,
        stripId: stripId,
        seed: seed,
        pickIds: stripOptions
            ? [for (final index in indices) pickIds[index]]
            : pickIds,
        pickSeeds: stripOptions
            ? [for (final index in indices) pickSeeds[index]]
            : pickSeeds,
        optionRhythmIds: optionRhythmIds.isEmpty
            ? const []
            : [for (final index in indices) optionRhythmIds[index]],
        correctOrder: correctOrder.map(indices.indexOf).toList(),
        markedSquares: markedSquares,
        promptRhythmId: promptRhythmId,
        explanationRhythmId: explanationRhythmId,
        retry: true,
        tag: tag,
      );
  }
}

List<String> get _readingSteps => [
  t('Hız', 'Rate'),
  t('Düzen', 'Regularity'),
  t('P dalgası', 'P wave'),
  t('PR aralığı', 'PR interval'),
  t('QRS genişliği', 'QRS width'),
];

Question _orderReadingSteps(Random random, {String? rhythmId}) {
  final steps = _readingSteps;
  final indices = List.generate(steps.length, (index) => index)..shuffle(random);
  if (indices.indexOf(0) == 0 && indices.indexOf(1) == 1) {
    indices.add(indices.removeAt(0));
  }
  return Question(
    kind: QKind.order,
    prompt: t('Ritim okumanın beş adımına sırayla dokun.',
        'Tap the five rhythm-reading steps in order.'),
    options: [for (final index in indices) steps[index]],
    answer: indices.indexOf(0),
    correctOrder: List.generate(steps.length, indices.indexOf),
    explain: t('Önce hıza ve düzene bak. Sonra P dalgasını, PR aralığını ve QRS genişliğini incele.',
        'Start with rate and regularity. Then look at the P wave, PR interval and QRS width.'),
    tag: rhythmId,
  );
}

/// Kanın kalpteki yolu: vücuttan dönen kan nereden nereye gider, sırayla dokun.
Question _orderBloodPath(Random random) {
  final steps = [
    t('Sağ atriyum', 'Right atrium'),
    t('Sağ ventrikül', 'Right ventricle'),
    t('Akciğerler', 'Lungs'),
    t('Sol atriyum', 'Left atrium'),
    t('Sol ventrikül', 'Left ventricle'),
  ];
  final indices = List.generate(steps.length, (index) => index)..shuffle(random);
  if (indices.indexOf(0) == 0 && indices.indexOf(1) == 1) {
    indices.add(indices.removeAt(0));
  }
  return Question(
    kind: QKind.order,
    prompt: t('Vücuttan dönen kanın yolunu sırayla dokun.', 'Tap the path of blood returning from the body, in order.'),
    options: [for (final index in indices) steps[index]],
    answer: indices.indexOf(0),
    correctOrder: List.generate(steps.length, indices.indexOf),
    explain: t('Vücut → sağ atriyum → sağ ventrikül → akciğerler → sol atriyum → sol ventrikül → aort → vücut.',
        'Body → right atrium → right ventricle → lungs → left atrium → left ventricle → aorta → body.'),
  );
}

Question _traceReference({required bool findP, String? rhythmId}) => Question(
  kind: QKind.trace,
  prompt: findP
      ? t('Bu örnek atımda P dalgasının olduğu bölgeye dokun.',
          'Tap the section that contains the P wave in this reference beat.')
      : t('Bu örnek atımda QRS kompleksinin olduğu bölgeye dokun.',
          'Tap the section that contains the QRS complex in this reference beat.'),
  options: [
    t('1. bölge', 'Section 1'),
    t('2. bölge', 'Section 2'),
    t('3. bölge', 'Section 3'),
  ],
  answer: findP ? 0 : 1,
  explain: findP
      ? t('Bu örnekte küçük P dalgası, sivri QRS kompleksinden önce gelir.',
          'In this example, the small P wave comes before the sharp QRS complex.')
      : t('Bu örnekte sivri tepe, QRS kompleksinin bir parçasıdır.',
          'In this example, the sharp peak is part of the QRS complex.'),
  tag: rhythmId,
);

Question _countReferenceSquares(Random random, {String? rhythmId}) {
  final count = 3 + random.nextInt(3);
  final options = [2, 3, 4, 5]..shuffle(random);
  return Question(
    kind: QKind.measure,
    prompt: t('Örnek şeritte iki işaret arasında kaç küçük kare var?',
        'How many small squares are between the two markers on the reference strip?'),
    options: [for (final option in options) '$option'],
    answer: options.indexOf(count),
    markedSquares: count,
    explain: t('İşaretler arasında {0} küçük kare var. Bu kâğıt hızında her küçük kare 0,04 saniye.',
        'There are {0} small squares between the markers. At this paper speed, each small square is 0.04 seconds.', [count]),
    tag: rhythmId,
  );
}

// ─────────────────────────── Soru üretici ───────────────────────────

class QuizBuilder {
  QuizBuilder(this.pool, [Random? r]) : rnd = r ?? Random();
  final List<Rhythm> pool;
  final Random rnd;

  /// Şekil varyantlarıyla çizilebilecek ritimler. Yalnızca varyantları öğretilmiş ritimler buraya girer;
  /// boşsa şeritler her zaman klasik görünümdedir (varyant anlatılmayan diller ve eski kullanıcılar).
  Set<String> varyIds = const {};

  int _seed() => rnd.nextInt(900) + 1;

  /// [r] için şerit tohumu: izin verilmişse rastgele bir varyant, değilse klasik görünüm.
  int _seedFor(Rhythm r) {
    if (r.variants.length > 1 && varyIds.contains(r.id) && Synth.variantCount(r.id) == r.variants.length) {
      return Synth.variantSeed(r.id, rnd.nextInt(r.variants.length), rnd.nextInt(40));
    }
    return _seed();
  }

  List<Rhythm> _others(Rhythm t0, int n, {bool needStrip = false}) {
    bool ok(Rhythm r) => r.id != t0.id && (!needStrip || r.identifiable);
    final out = <Rhythm>[];
    void add(Iterable<Rhythm> src) {
      final l = src.where((r) => ok(r) && !out.contains(r)).toList()..shuffle(rnd);
      for (final r in l) {
        if (out.length < n) out.add(r);
      }
    }

    add(pool.where((r) => t0.similar.contains(r.id)));
    add(pool);
    add(t0.similar.map(rhythmById).whereType<Rhythm>());
    add(kRhythms);
    return out;
  }

  Question nameFromStrip(Rhythm r) {
    final opts = <Rhythm>[r, ..._others(r, 3)]..shuffle(rnd);
    return Question(
      kind: QKind.strip,
      tag: r.id,
      prompt: t('Bu şerit hangi ritmi gösteriyor?', 'Which rhythm does this strip show?'),
      stripId: r.id,
      seed: _seedFor(r),
      options: opts.map((x) => x.name).toList(),
      optionRhythmIds: opts.map((x) => x.id).toList(),
      explanationRhythmId: r.id,
      answer: opts.indexOf(r),
      explain: '${r.name}: ${r.summary}',
    );
  }

  Question stripFromName(Rhythm r) {
    final opts = <Rhythm>[r, ..._others(r, 2, needStrip: true)]..shuffle(rnd);
    return Question(
      kind: QKind.stripPick,
      tag: r.id,
      prompt: t('Hangi şerit {0} ritmine ait?', 'Which strip belongs to {0}?', [r.name]),
      promptRhythmId: r.id,
      explanationRhythmId: r.id,
      options: List.generate(opts.length, (i) => String.fromCharCode(65 + i)),
      answer: opts.indexOf(r),
      pickIds: opts.map((x) => x.id).toList(),
      pickSeeds: opts.map((x) => x.id == r.id ? _seedFor(r) : _seed()).toList(),
      explain: '${r.name}: ${r.tips.first}',
    );
  }

  Question clue(Rhythm r) {
    final opts = <Rhythm>[r, ..._others(r, 3)]..shuffle(rnd);
    return Question(
      kind: QKind.text,
      tag: r.id,
      prompt: t('Hangi ritim tarif ediliyor?', 'Which rhythm is being described?') + '\n\n${r.clue}',
      options: opts.map((x) => x.name).toList(),
      optionRhythmIds: opts.map((x) => x.id).toList(),
      explanationRhythmId: r.id,
      answer: opts.indexOf(r),
      explain: '${r.name}: ${r.summary}',
    );
  }

  Question compareFinding(Rhythm rhythm, Rhythm other) {
    final pair = [rhythm, other]..shuffle(rnd);
    return Question(
      kind: QKind.comparison,
      tag: rhythm.id,
      prompt: t('Hangi şerit bu bulguyla eşleşiyor?', 'Which strip matches this finding?') +
          '\n\n${rhythm.clue}',
      options: const ['A', 'B'],
      answer: pair.indexOf(rhythm),
      pickIds: [for (final entry in pair) entry.id],
      pickSeeds: const [2, 2],
      explanationRhythmId: rhythm.id,
      explain: rhythm.trap,
    );
  }

  Question readingFinding(Rhythm rhythm, int step) {
    List<String> features(Rhythm r) => [r.rate, r.regular, r.pWave, r.pr, r.qrs];
    final correct = features(rhythm)[step];
    final alternatives = {
      for (final r in _others(rhythm, 15)) features(r)[step],
    }..remove(correct);
    final options = [correct, ...alternatives.take(2)]..shuffle(rnd);
    final stepName = _readingSteps[step];
    return Question(
      kind: rhythm.identifiable ? QKind.strip : QKind.text,
      tag: rhythm.id,
      prompt: rhythm.identifiable
          ? t('Bu örnekte hangi gözlem doğru? Ölçüt: {0}.',
              'Which observation fits this example? Check: {0}.', [stepName])
          : t('{0} hakkında hangi gözlem geçerli? Ölçüt: {1}.',
              'Which finding applies to {0}? Check: {1}.', [rhythm.name, stepName]),
      promptRhythmId: rhythm.identifiable ? null : rhythm.id,
      options: options,
      answer: options.indexOf(correct),
      stripId: rhythm.identifiable ? rhythm.id : null,
      seed: 2,
      explain: correct,
    );
  }

  /// Şok türü sorusu, saha sayfasında öğretilen seçenekleri karşılaştırır.
  Question shockKind(Rhythm r) {
    final aSync = t('Asenkron şok: SYNC kapalı', 'Unsynchronized shock: SYNC off');
    final sync = t('Senkronize kardiyoversiyon: SYNC açık', 'Synchronized cardioversion: SYNC on');
    final noShock = t('Şok verme: kaliteli CPR + adrenalin', 'Give high-quality CPR and epinephrine without a shock');
    final watch = t('Şok verme, sadece izle', 'Continue monitoring only');
    final cprFirst = t('Önce 2 dk CPR yap', 'Start with two minutes of CPR');
    final kind = r.field!.shock;
    String prompt, correct, explain;
    List<String> others;
    // VT'de nabza göre cevap değişir; torsades ve polimorfik VT'de nabızsız da kararsız da asenkron.
    final pulseless = kind == 'defib' || ((kind == 'both' || kind == 'poly') && rnd.nextBool());
    switch (kind) {
      case 'cardio':
        prompt = t('Nabzı olan ama tansiyonu düşük ve bilinci bulanık hastada {0}. Şoku nasıl verirsin?',
            'A patient with {0} has a pulse, hypotension and altered consciousness. Which shock mode should you use?', [r.name]);
        correct = sync;
        others = [aSync, watch, cprFirst];
        explain = t(
            'Nabız var ama hasta kararsız: senkronize kardiyoversiyon. SYNC açık olmalı ve cihaz şoku R dalgasına denk getirir. SYNC kapalı şok T dalgasına denk gelip ventriküler fibrilasyon tetikleyebilir.',
            'The tachycardia is causing instability and the patient has a pulse. Use synchronized cardioversion. Delivering the shock on the R wave helps avoid triggering ventricular fibrillation during the vulnerable part of the T wave.');
      case 'none':
        prompt = t('Nabzı olmayan hastada monitörde {0} var. Şok verilir mi?',
            'The monitor shows {0} in a patient with no pulse. Should you shock this rhythm?', [r.name]);
        correct = noShock;
        others = [aSync, sync, t('Adenozin 6 mg ver', 'Give 6 mg of adenosine')];
        explain = t('Bu ritimde şok yoktur: ne defibrilasyon ne kardiyoversiyon. Kaliteli CPR + adrenalin yapılır ve nedeni aranır.',
            'This cardiac arrest rhythm is nonshockable. Give high-quality CPR and epinephrine, and look for reversible causes.');
      default:
        if (pulseless) {
          prompt = t('Nabzı olmayan hastada monitörde {0} var. Şoku nasıl verirsin?',
              'The monitor shows {0} in a patient with no pulse. Which shock mode should you use?', [r.name]);
          correct = aSync;
          others = [sync, noShock, t('Önce adenozin, sonra şok', 'Give adenosine before the shock')];
          explain = t('Nabız yok: defibrilasyon. SYNC kapalı, cihaz hemen şok verir. Şoktan sonra hemen 2 dk CPR.',
              'Turn SYNC off and defibrillate. Resume CPR immediately and reassess after the two-minute cycle.');
        } else if (r.id == 'vt') {
          prompt = t('Nabzı olan ama tansiyonu düşük ve bilinci bulanık hastada monomorfik ventriküler taşikardi var. Şoku nasıl verirsin?',
              'A patient with monomorphic ventricular tachycardia has a pulse, hypotension and altered consciousness. Which shock mode should you use?');
          correct = sync;
          others = [aSync, watch, cprFirst];
          explain = t('Nabız var ama hasta kararsız: senkronize kardiyoversiyon, SYNC açık. Devam eden polimorfik ventriküler taşikardide değişken QRS şekli güvenilir senkronizasyonu engeller ve asenkron şok gerekir.',
              'Use synchronized cardioversion for unstable monomorphic ventricular tachycardia with a pulse. Sustained polymorphic ventricular tachycardia requires an unsynchronized shock because the changing QRS shape prevents reliable synchronization.');
        } else {
          prompt = t('Nabzı olan kararsız hastada {0} devam ediyor. Şoku nasıl verirsin?',
              'The patient has a pulse and is unstable. The monitor still shows {0}. Which shock mode should you use?', [r.name]);
          correct = aSync;
          others = [sync, watch, t('Sadece magnezyum ver', 'Give magnesium alone')];
          explain = t('Değişken QRS şekli güvenilir senkronizasyonu engeller. Ritim devam ediyorsa nabız olsa bile asenkron şoku geciktirme.',
              'Changing QRS shapes prevent reliable synchronization. While the rhythm is sustained, give an immediate unsynchronized shock even when a pulse is present.');
        }
    }
    final opts = [correct, ...others]..shuffle(rnd);
    return Question(kind: QKind.text, tag: r.id, prompt: prompt, promptRhythmId: r.id, options: opts, answer: opts.indexOf(correct), explain: explain);
  }

  /// Ritim başına rastgele kaydırma: ilk ifade hep doğru olan olmasın (kullanıcı "Doğru" diyerek kazanamasın).
  /// Aynı kurucuda k=0 ve k=1 yine iki farklı ifadeyi verir.
  final Map<String, int> _tfShift = {};

  Question trueFalse(Rhythm r, int k) {
    final f = r.tf[(k + _tfShift.putIfAbsent(r.id, () => rnd.nextInt(r.tf.length))) % r.tf.length];
    return Question(
      kind: QKind.text,
      tag: r.id,
      prompt: t('Doğru mu, yanlış mı?', 'True or false?') + '\n\n${f.$1}',
      options: [t('Doğru', 'True'), t('Yanlış', 'False')],
      answer: f.$2 ? 0 : 1,
      explanationRhythmId: r.id,
      explain: '${f.$2 ? t('Doğru.', 'True.') : t('Yanlış.', 'False.')} ${r.name}: ${r.summary}',
    );
  }

  /// Vaka (sahada ne yapılır) sorusu. Eski ders akışında yalnızca Pro'da sorulur; yapılandırılmış ders planı
  /// ([rhythmPlan]) herkese aynı dersi verdiği için [always] ile Pro'ya bakmadan sorar.
  Question? scenario(Rhythm r, {bool always = false}) {
    if (!always && !Progress.i.pro) return null;
    final s = r.scenario ?? (always ? rhythmLessonCase(r.id) : null);
    if (s == null) return null;
    final idx = List<int>.generate(s.options.length, (i) => i)..shuffle(rnd);
    return Question(
      kind: QKind.text,
      tag: r.id,
      prompt: s.prompt,
      options: idx.map((i) => s.options[i]).toList(),
      answer: idx.indexOf(0),
      explain: s.explain,
    );
  }

  /// Tek ritim dersi: yalnızca giriş sayfasında öğretilen bilgiler sorulur.
  List<Question> lesson(Rhythm r, Set<String> learned) {
    final qs = <Question>[];
    if (r.identifiable) qs.add(nameFromStrip(r));
    qs.add(clue(r));
    if (r.identifiable) qs.add(stripFromName(r));
    qs.add(trueFalse(r, 0));
    if (r.identifiable) qs.add(nameFromStrip(r));
    qs.add(scenario(r) ?? trueFalse(r, 1));
    final prev = learned.where((id) => id != r.id).map(rhythmById).whereType<Rhythm>().where((x) => x.identifiable).toList();
    if (prev.isNotEmpty) {
      qs.add(nameFromStrip(prev[rnd.nextInt(prev.length)]));
    } else if (r.identifiable) {
      // İlk ritim dersinde tekrar edecek eski ritim yok: aynı soruyu iki kez sormak yerine yeni şeritlerle bir tur daha.
      qs.add(stripFromName(r));
    }
    return qs;
  }

  /// Kalp durması turu: nabızsız hastada monitördeki ritim şoklanabilir mi?
  Question shock(Rhythm r) {
    final yes = kShockableIds.contains(r.id);
    final explain = switch (r.id) {
      'vf' => t('Ventriküler fibrilasyon şoklanabilir ritimdir: hemen asenkron şok, ardından 2 dk CPR.', 'Ventricular fibrillation is shockable: an immediate asynchronous shock, then 2 minutes of CPR.'),
      'vt' => t('Nabızsız ventriküler taşikardi, ventriküler fibrilasyon gibi yönetilir: asenkron şok, ardından 2 dk CPR.', 'Pulseless ventricular tachycardia is managed like ventricular fibrillation: an asynchronous shock, then 2 minutes of CPR.'),
      'torsades' => t('Nabızsız Torsades de Pointes’ta asenkron şok uygulanır, ardından 2 dk CPR yapılır.', 'Pulseless Torsades de Pointes is shocked (asynchronous), then 2 minutes of CPR.'),
      'polyVT' => t('Nabızsız polimorfik ventriküler taşikardi, ventriküler fibrilasyon gibi yönetilir: asenkron şok, ardından 2 dk CPR.', 'Pulseless polymorphic ventricular tachycardia is managed like ventricular fibrillation: an asynchronous shock, then 2 minutes of CPR.'),
      'agonal' => t('Ağonal ritim nabızsızsa nabızsız elektriksel aktivite gibi yönetilir: şok yok, CPR + adrenalin.', 'A pulseless agonal rhythm is managed like pulseless electrical activity: no shock, CPR + epinephrine.'),
      'asystole' => t('Asistoli şoklanmaz: CPR + adrenalin. Kabloları, derivasyonu ve kazancı kontrol et.', 'Asystole is not shocked: CPR + epinephrine. Check the cables, lead and gain.'),
      'pea' => t('Monitörde düzenli bir ritim var ama nabız yok: bu nabızsız elektriksel aktivite. Şok yok, CPR + adrenalin, H’ler ve T’ler.', 'There is an organized rhythm but no pulse: this is pulseless electrical activity. No shock, CPR + epinephrine, the H\'s and T\'s.'),
      'idio' => t('Nabızsız yavaş, geniş bir ritim nabızsız elektriksel aktivite olarak yönetilir: şok yok, CPR + adrenalin.', 'A slow, wide rhythm without a pulse is managed as pulseless electrical activity: no shock, CPR + epinephrine.'),
      _ => '${r.name}: ${r.clinic}',
    };
    return Question(
      kind: QKind.strip,
      tag: r.id,
      prompt: t('Hasta yanıtsız, solunumu yok ve nabız alınamıyor. Monitörde bu ritim var. Şok endike mi?',
          'The patient is unresponsive, not breathing and has no pulse. The monitor shows this rhythm. Is a shock indicated?'),
      stripId: r.id,
      seed: _seedFor(r),
      options: [t('Evet, şok ver', 'Yes, shock'), t('Hayır, şok yok: CPR + adrenalin', 'No shock: CPR + epinephrine')],
      answer: yes ? 0 : 1,
      explain: explain,
    );
  }

  /// Zayıf nokta ağırlığı: hata oranı yükseldikçe ritim daha sık sorulur (en fazla 5 kat). Yeterli veri yoksa 1.
  double _weight(Rhythm r) {
    final v = Progress.i.stats[r.id];
    if (v == null || v[0] + v[1] < 3) return 1.0;
    return 1.0 + 4.0 * v[1] / (v[0] + v[1]);
  }

  /// Ağırlıklı rastgele seçim (hata oranı yüksek ritim daha olası).
  Rhythm pickWeighted(List<Rhythm> xs) {
    final total = xs.fold<double>(0, (a, r) => a + _weight(r));
    var x = rnd.nextDouble() * total;
    for (final r in xs) {
      x -= _weight(r);
      if (x <= 0) return r;
    }
    return xs.last;
  }

  /// Soru sırası: grup başına ağırlıklı sıralama, gruplar arasında sırayla dönme (sınav tek gruba yığılmaz),
  /// ayrıca hata oranı %40 ve üstü olan zayıf ritimler [count] sorunun en az üçte biri kadar öne alınır.
  List<Rhythm> _order(List<Rhythm> rs, int count) {
    List<Rhythm> weighted(List<Rhythm> xs) {
      final keyed = [for (final r in xs) (pow(rnd.nextDouble(), 1 / _weight(r)).toDouble(), r)];
      keyed.sort((a, b) => b.$1.compareTo(a.$1));
      return [for (final k in keyed) k.$2];
    }

    final groups = <String, List<Rhythm>>{};
    for (final r in rs) {
      groups.putIfAbsent(r.group, () => []).add(r);
    }
    final lists = [for (final g in groups.values) weighted(g)]..shuffle(rnd);
    final out = <Rhythm>[];
    for (var i = 0; out.length < rs.length; i++) {
      for (final l in lists) {
        if (i < l.length) out.add(l[i]);
      }
    }
    final weak = out.where((r) => _weight(r) >= 2.6).toList()..shuffle(rnd);
    final front = weak.take(max(1, count ~/ 3)).toList();
    return [...front, ...out.where((r) => !front.contains(r))];
  }

  /// Art arda aynı ritmin sorusu gelmesin: gerekirse sonraki farklı soruyla yer değiştirir.
  void _spread(List<Question> qs) {
    for (var i = 1; i < qs.length; i++) {
      if (qs[i].tag == null || qs[i].tag != qs[i - 1].tag) continue;
      for (var j = i + 1; j < qs.length; j++) {
        if (qs[j].tag != qs[i - 1].tag) {
          final tmp = qs[i];
          qs[i] = qs[j];
          qs[j] = tmp;
          break;
        }
      }
    }
  }

  List<Question> shockDrill(List<Rhythm> rs, int count) {
    final order = _order(rs, count);
    final out = [for (var i = 0; i < count; i++) shock(order[i % order.length])];
    out.shuffle(rnd);
    _spread(out);
    return out;
  }

  /// Birden çok ritimden karışık sorular (sınav, alıştırma, final).
  List<Question> mix(List<Rhythm> rs, int count) {
    final order = _order(rs, count);
    final out = <Question>[];
    for (var i = 0; i < count; i++) {
      final r = order[i % order.length];
      final type = (i ~/ order.length + i) % 4;
      Question q;
      switch (type) {
        case 0:
          q = r.identifiable ? nameFromStrip(r) : clue(r);
          break;
        case 1:
          q = r.identifiable ? stripFromName(r) : trueFalse(r, 0);
          break;
        case 2:
          q = clue(r);
          break;
        default:
          q = scenario(r) ?? (r.identifiable ? nameFromStrip(r) : trueFalse(r, 1));
      }
      out.add(q);
    }
    out.shuffle(rnd);
    _spread(out);
    return out;
  }
}

List<Question> buildQuestions(Lesson l) {
  final learned = learnedRhythms();
  switch (l.kind) {
    case LessonKind.concept:
      return conceptPlan(l)?.questions ?? conceptQuestions(l.id);
    case LessonKind.rhythm:
      final plan = rhythmPlan(l);
      if (plan != null) return plan.questions;
      final r = rhythmById(l.rhythmIds.first)!;
      final ids = {...learned, r.id};
      final pool = ids.map(rhythmById).whereType<Rhythm>().toList();
      return QuizBuilder(pool).lesson(r, learned);
    case LessonKind.practice:
      final ids = practiceIds(l);
      final rs = ids.map(rhythmById).whereType<Rhythm>().toList();
      if (rs.isEmpty) return const [];
      final b = QuizBuilder(rs)..varyIds = _seenVariantIds();
      if (l.id == 'p_shock') return b.shockDrill(rs, l.count);
      return b.mix(rs, l.count);
    case LessonKind.caseDrill:
      // Vaka dersleri soru listesi kullanmaz; CaseScreen kendi adımlarını yürütür.
      return const [];
    case LessonKind.review:
    case LessonKind.finalExam:
      var ids = l.rhythmIds.isEmpty ? kRhythms.map((r) => r.id).toList() : l.rhythmIds;
      // Dersi sonradan eklenen bir ritim, o dersi henüz görmemiş (eski) kullanıcıya sorulmaz.
      final late = _lateRhythmIds();
      final taught = ids.where((id) => learned.contains(id) || !late.contains(id)).toList();
      if (taught.length >= 2) ids = taught;
      final rs = ids.map(rhythmById).whereType<Rhythm>().toList();
      final pool = {...ids, ...learned}.map(rhythmById).whereType<Rhythm>().toList();
      return (QuizBuilder(pool)..varyIds = _seenVariantIds()).mix(rs, l.count);
  }
}

/// Dersi sonradan eklenmiş ritimler.
Set<String> _lateRhythmIds() => {
      for (final u in kUnits)
        for (final l in u.allLessons)
          if (l.kind == LessonKind.rhythm && l.addedLater) ...l.rhythmIds,
    };

/// Seçili dilde varyantı olan ve kullanıcıya gösterilmiş ritimler.
Set<String> _seenVariantIds() => {
  for (final rhythm in kRhythms)
    if (rhythm.variants.isNotEmpty && Progress.i.variantsSeen.contains(rhythm.id)) rhythm.id,
};

/// Şu anki içerik sürümü: derslerdeki en büyük [Lesson.since] (en az 2, ilk göçün sürümü).
final int kContentVersion = kUnits.expand((u) => u.allLessons).fold(2, (v, l) => max(v, l.since));

/// [version] içerik sürümündeki bütün ritim derslerini bitirmiş mi? (Rozet göçü için; dile bakmaz.)
bool atlasDoneAt(int version) {
  for (final u in kUnits) {
    for (final l in u.allLessons) {
      if (l.kind == LessonKind.rhythm && l.since <= version && !Progress.i.isDone(l.id)) return false;
    }
  }
  return true;
}

// ─────────────────────── Ritim dersi: öğretim sayfaları + sorular iç içe ───────────────────────

/// Bir ritim dersinin planı. Sayfalar [groups] boyutlu gruplara ayrılır; g. grup, [gates]\[g\]. sorudan
/// hemen önce gösterilir. Böylece önce biraz öğretilir, 2 soru sorulur, yine öğretilir, yine sorulur.
class LessonPlan {
  const LessonPlan(this.questions, this.pages, this.groups, this.gates);
  final List<Question> questions;
  final List<TeachPage> pages;
  final List<int> groups;
  final List<int> gates;
}

/// Yapılandırılmış içeriğe sahip ritimler için plan.
LessonPlan? rhythmPlan(Lesson l) {
  if (l.kind != LessonKind.rhythm || l.rhythmIds.isEmpty) return null;
  final r = rhythmById(l.rhythmIds.first);
  if (r == null || r.field == null) return null;
  final learned = learnedRhythms();
  final pool = {...learned, r.id}.map(rhythmById).whereType<Rhythm>().toList();
  final b = QuizBuilder(pool);
  // Ücretsiz ve Pro kullanıcı aynı dersi alır: Pro sınırı ünite bazlıdır (sinüs ritimlerinden sonrası), ders içeriği değil.
  final content = rhythmTeachGroups(r, withField: true);
  final opening = content[0], identification = content[1], field = content[2];
  final pages = <TeachPage>[];
  final qs = <Question>[];
  final groups = <int>[];
  final gates = <int>[];
  var measureOnBreak = true;
  void teach(Iterable<TeachPage> authoredPages) {
    // Keep a teaching section, its illustration and its explanations together.
    final section = authoredPages.toList();
    for (var start = 0; start < section.length; start += 2) {
      final end = min(start + 2, section.length);
      gates.add(qs.length);
      groups.add(end - start);
      pages.addAll(section.getRange(start, end));
      if (end < section.length) {
        qs.add(measureOnBreak
            ? _countReferenceSquares(b.rnd, rhythmId: r.id)
            : _traceReference(findP: false, rhythmId: r.id));
        measureOnBreak = !measureOnBreak;
      }
    }
  }

  teach(opening.take(1));
  qs.add(_traceReference(findP: true, rhythmId: r.id));
  qs.add(b.clue(r));
  teach(opening.skip(1).take(2));
  qs.add(_orderReadingSteps(b.rnd, rhythmId: r.id));
  for (var factor = 0; factor < _readingSteps.length; factor++) {
    qs.add(b.readingFinding(r, factor));
  }
  teach(opening.skip(3));
  qs.add(_traceReference(findP: false, rhythmId: r.id));
  final comparison = identification.indexWhere((page) => page.visual == TeachVisual.compare);
  teach(comparison < 0 ? identification : identification.take(comparison));
  qs.add(b.trueFalse(r, 0));
  if (r.identifiable) {
    b.varyIds = {r.id};
    qs.add(b.nameFromStrip(r));
  }
  final other = r.comparison;
  if (other != null) {
    teach(identification.skip(comparison).take(1));
    qs.add(b.compareFinding(r, other));
    teach(identification.skip(comparison + 1));
  }
  qs.add(_countReferenceSquares(b.rnd, rhythmId: r.id));
  teach(field);
  qs.add(b.scenario(r, always: true) ?? b.trueFalse(r, 1));
  if (r.field!.shock.isNotEmpty) qs.add(b.shockKind(r));
  if (r.identifiable) qs.add(b.nameFromStrip(r));
  final prev = learned.where((id) => id != r.id).map(rhythmById).whereType<Rhythm>().where((x) => x.identifiable).toList();
  if (prev.isNotEmpty) {
    // Tekrar sorusunda eski ritimler klasik görünümle sorulur (onların varyantları burada öğretilmedi).
    b.varyIds = const {};
    qs.add(b.nameFromStrip(b.pickWeighted(prev)));
  } else if (r.identifiable) {
    qs.add(b.stripFromName(r));
  }

  return LessonPlan(qs, pages, groups, gates);
}

LessonPlan? conceptPlan(Lesson lesson) {
  if (lesson.kind != LessonKind.concept) return null;
  final rawPages = conceptPages(lesson.id);
  final random = Random();
  final questions = [
    ...conceptQuestions(lesson.id),
    switch (lesson.id) {
      'c_kalp' => _orderBloodPath(random),
      'c_dalga' => _traceReference(findP: true),
      'c_kagit' => _countReferenceSquares(random),
      _ => _orderReadingSteps(random),
    },
  ];
  final pages = rawPages;
  final groups = <int>[];
  for (var start = 0; start < pages.length; start += 2) {
    groups.add(min(2, pages.length - start));
  }
  while (questions.length < groups.length) {
    questions.add(_countReferenceSquares(random));
  }
  return LessonPlan(questions, pages, groups, List.generate(groups.length, (index) => index));
}

/// Ritim için öğretim sayfaları, soru aralarında gösterilecek gruplar halinde.
/// Grup 1: tanış ve 5 adımda oku. Grup 2: ayırt etme, farklı görünümler, tuzak. Grup 3: sahada ne yapılır (+ şok rehberi).
List<List<TeachPage>> rhythmTeachGroups(Rhythm r, {required bool withField}) {
  final deep = r.field == null ? null : rhythmDeepFor(r.id);
  final a = <TeachPage>[
    TeachPage(r.name, const [], titleRhythmId: r.id, visual: TeachVisual.strip, stripId: r.id, seeds: const [2], lead: rhythmLessonHook(r.id)),
    TeachPage(t('Ritmi tanı', 'Meet the rhythm'), [r.summary], image: _unitArt(r)),
    TeachPage(
      t('5 adımda oku', 'Read the rhythm in five steps'),
      const [],
      steps: [
        t('Hız: {0}', 'Rate: {0}', [r.rate]),
        t('Düzen: {0}', 'Regularity: {0}', [r.regular]),
        t('P dalgası: {0}', 'P wave: {0}', [r.pWave]),
        t('PR aralığı: {0}', 'PR interval: {0}', [r.pr]),
        t('QRS: {0}', 'QRS: {0}', [r.qrs]),
      ],
      visual: TeachVisual.strip,
      stripId: r.id,
      seeds: const [2],
    ),
    // Ritmin neden böyle göründüğü: ezberletmek yerine mekanizmayı anlat.
    if (deep != null) TeachPage(t('Nasıl oluşur?', 'How does it happen?'), deep.how,
        lead: deep.remember, leadTitle: t('Aklında tut', 'Remember'), recall: true, image: lessonArt('conduction')),
  ];
  final bPages = <TeachPage>[TeachPage(t('Ayırt etme ipuçları', 'Recognition tips'), r.tips, image: lessonArt('look'))];
  if (r.variants.length > 1) {
    bPages.add(TeachPage(
      t('Farklı görünümler', 'Rhythm variants'),
      [
        t('Aynı ritim her zaman aynı görünmez. Soruları çözerken bu şekillerin hepsiyle karşılaşabilirsin.',
            'A rhythm can look different from one strip to the next. You can see these patterns in the questions.'),
      ],
      visual: TeachVisual.variants,
      stripId: r.id,
      seeds: [for (var k = 0; k < r.variants.length; k++) Synth.variantSeed(r.id, k)],
      variants: r.variants,
    ));
  }
  if (r.trap.isNotEmpty) {
    final sim = r.similar.map(rhythmById).whereType<Rhythm>().take(3).map((x) => x.name).toList();
    bPages.add(TeachPage(t('Karıştırma!', 'Avoid this mix-up'), [
      r.trap,
      if (sim.isNotEmpty) t('Kolay karışan ritimler: {0}.', 'Rhythms that look similar: {0}.', [sim.join(', ')]),
    ], image: lessonArt('twins')));
  }
  if (r.comparison != null) {
    bPages.add(TeachPage(t('Şeritleri karşılaştır', 'Compare the strips'), const [], visual: TeachVisual.compare, stripId: r.id));
  }
  if (deep != null) {
    bPages.add(TeachPage(deep.causesTitle, deep.causes, image: _causesArt(r.id)));
    bPages.add(TeachPage(t('Hastada ne görürsün?', 'What might you see in the patient?'), deep.patient, image: _patientArt(r.id)));
  }
  final groups = [a, bPages];
  final f = r.field;
  if (withField && f != null) {
    final guide = shockGuideFor(f.shock);
    groups.add([
      TeachPage(
        t('Sahada ne yapılır?', 'What do you do in the field?'),
        [
          for (final x in f.avoid) t('Dikkat: {0}', 'Watch for this: {0}', [x]),
        ],
        steps: f.steps,
        footnotes: [
          t('Dayanak: {0}.', 'Sources: {0}.', [shortLine(managementKeysFor(r.id))]),
          kClinicNote,
        ],
        lead: f.key,
        leadTitle: t('Kilit bilgi', 'Key point'),
        image: _fieldArt(r.id),
      ),
      if (guide != null)
        TeachPage(
          shockGuideTitle(f.shock),
          guide.points,
          lead: guide.rule,
          leadTitle: t('Kural', 'Rule'),
          image: _shockArt(f.shock),
        ),
    ]);
  }
  return groups;
}

// ─────────────────────────── Temel konular: öğretim sayfaları ───────────────────────────

/// [heart]: "EKG aslında nedir?" videosu (ecg_video.dart); sahne adı [TeachPage.stripId] içinde.
enum TeachVisual { none, paper, anatomy, regular, irregular, both, strip, variants, compare, heart }

class TeachPage {
  const TeachPage(
    this.title,
    this.points, {
    this.visual = TeachVisual.none,
    this.rows = const [],
    this.steps = const [],
    this.footnotes = const [],
    this.stripId = '',
    this.seeds = const [],
    this.variants = const [],
    this.lead = '',
    this.leadTitle = '',
    this.titleRhythmId,
    this.recall = false,
    this.image = '',
  });
  final String title;
  final String? titleRhythmId;
  final List<String> points;
  final List<String> steps;
  final List<String> footnotes;
  final TeachVisual visual;

  /// [TeachVisual.strip] ve [TeachVisual.variants] için: ritim, tohumlar ve örnek açıklamaları.
  final String stripId;
  final List<int> seeds;
  final List<RhythmVariant> variants;

  /// Sayfanın en üstünde vurgulanan kilit bilgi ([leadTitle] başlığıyla).
  final String lead, leadTitle;
  final bool recall;

  /// "sol|sağ" biçiminde tablo satırları.
  final List<String> rows;

  /// Sayfanın başındaki yazısız çizim (assets/images/lesson/<ad>.webp). Boşsa çizim yok.
  final String image;
}

/// Ders çizimi: yazısız olduğu için hiçbir dilde çeviri gerekmez.
String lessonArt(String name) => 'assets/images/lesson/$name.webp';

/// Ritmin bölümüne göre "Ritmi tanı" sayfasının çizimi.
String _unitArt(Rhythm r) {
  if (r.id == 'paced') return lessonArt('pacer');
  final unit = kUnits.indexWhere((u) => u.allLessons.any((l) => l.kind == LessonKind.rhythm && l.rhythmIds.contains(r.id)));
  return lessonArt(switch (unit) {
    2 => 'atria',
    3 => 'avnode',
    4 => 'ventricles',
    5 => 'cpr',
    6 => 'block',
    _ => 'conduction',
  });
}

const _slowIds = {'sinBrady', 'junctional', 'idio', 'av1', 'mobitz1', 'mobitz2', 'av2to1', 'av3', 'sinPause'};
const _fastIds = {'sinTachy', 'svt', 'at', 'vt', 'nsvt'};
const _irregularIds = {'af', 'flutter', 'mat', 'pac', 'pvc', 'bigeminy', 'trigeminy', 'sinArr', 'wap', 'pjc'};
const _arrestIds = {'vf', 'asystole', 'pea', 'agonal', 'torsades', 'polyVT'};

/// "Hastada ne görürsün?" çizimi: yavaş, hızlı, düzensiz ritim ya da kalp durması.
String _patientArt(String id) => lessonArt(_slowIds.contains(id)
    ? 'pt_slow'
    : _fastIds.contains(id)
        ? 'pt_fast'
        : _irregularIds.contains(id)
            ? 'pt_irregular'
            : _arrestIds.contains(id)
                ? 'case_arrest'
                : 'patient');

/// "Sahada ne yapılır?" çizimi.
String _fieldArt(String id) => lessonArt(_arrestIds.contains(id)
    ? 'field'
    : _slowIds.contains(id)
        ? 'field_iv'
        : _fastIds.contains(id) || _irregularIds.contains(id)
            ? 'field_monitor'
            : 'field_oxygen');

/// Nedenler sayfasının çizimi.
String _causesArt(String id) => lessonArt(_slowIds.contains(id)
    ? 'calm_heart'
    : _fastIds.contains(id)
        ? 'fast_heart'
        : 'causes');

/// Şok rehberi türüne göre çizim: şok, senkron kardiyoversiyon ya da kalp masajı.
String _shockArt(String kind) => lessonArt(switch (kind) {
  'cardio' => 'cardio',
  'none' => 'cpr',
  _ => 'shock',
});

/// Additional practice is available in the two source languages.
List<TeachPage> conceptPages(String id) => [
  ..._conceptBase(id),
  if (kRhythms.any((r) => r.field != null)) ..._conceptExtra(id),
];

List<TeachPage> _conceptExtra(String id) {
  switch (id) {
    case 'c_dalga':
      return [
        TeachPage(
          t('Şeritte bir atımı bul', 'Find one beat on the strip'),
          [
            t('Önce şeritteki en yüksek, sivri çizgiyi bul: bu R dalgasıdır, yani QRS’in tepesi.',
                'In this example the tallest sharp peak is the R wave, part of the QRS complex.'),
            t('Ondan hemen önce gelen küçük, yuvarlak tümsek P dalgasıdır.',
                'The small, rounded bump before it is the P wave.'),
            t('R’dan sonra gelen daha geniş, yuvarlak tümsek T dalgasıdır.',
                'The broader rounded bump after it is the T wave.'),
            t('Bir atımı bu üç işaretle (P, R, T) tanıyabiliyorsan ritim okumanın yarısı bitti.',
                'Use P, R and T to pick out the same landmarks on the next beat.'),
          ],
          visual: TeachVisual.strip,
          stripId: 'nsr',
          seeds: [2],
        ),
        TeachPage(
          t('EKG elektriği gösterir', 'An ECG shows electrical activity'),
          image: lessonArt('electrodes'),
          [
            t('EKG, kalbin elektriksel aktivitesini çizer; kasılmayı değil.',
              'The ECG records electrical activity. Check mechanical contraction separately.'),
            t('Elektrik olması kalbin kan pompaladığı anlamına gelmez. Şeritte düzenli bir ritim görüp nabız bulamıyorsan bu nabızsız elektriksel aktivitedir.',
              'Organized electrical activity can be present without a palpable pulse. This is called pulseless electrical activity.'),
            t('Bu yüzden monitöre bakmadan önce ve baktıktan sonra hastaya ve nabza bak.',
              'Assess the patient and their pulse before and after interpreting the monitor.'),
          ],
        ),
      ];
    case 'c_kagit':
      return [
        TeachPage(
          t('Şeritte ölç', 'Measure on the strip'),
          [
            t('Bir aralığı ölçerken dalganın başladığı yerden bittiği yere kadar küçük kareleri say.',
                'Count the small squares between the start and end points of the interval.'),
            t('Her küçük kare 0,04 sn: 3 kare 0,12 sn, 5 kare 0,20 sn eder.',
                'At 25 mm/s each small square is 0.04 s. Three squares are 0.12 s and five are 0.20 s.'),
            t('Örnek: PR 4 küçük kare ise 4 × 0,04 = 0,16 sn. Bu normaldir (0,12-0,20 sn).',
                'Four small squares give a PR interval of 4 × 0.04 = 0.16 s, within the usual 0.12–0.20 s range.'),
            t('Örnek: QRS 4 küçük kare ise 0,16 sn. Bu geniş bir QRS’tir (0,12 sn ve üstü).',
                'Four small squares give a QRS duration of 0.16 s, which is wide (0.12 s or more).'),
            t('Kâğıt standart olarak 25 mm/sn akar. Bazı cihazlar 50 mm/sn kullanır; o zaman her küçük kare 0,02 sn eder. Hesaplamadan önce kâğıt hızını kontrol et.',
                'Check the paper speed before calculating. At 50 mm/s each small square is 0.02 s.'),
          ],
          visual: TeachVisual.paper,
        ),
      ];
    case 'c_okuma':
      return [
        TeachPage(
          t('Örnek: baştan sona oku', 'Worked example: read the whole strip'),
          [
            t('1. Hız: iki R dalgası arası yaklaşık 4 büyük kare, 300-150-100-75: hız 75/dk, normal.',
                '1. Rate. There are about four large squares between R waves. Read 300, 150, 100, 75. The rate is about 75 bpm.'),
            t('2. Düzen: R-R aralıkları eşit, ritim düzenli.', '2. Regularity. The R-R intervals are equal, so the rhythm is regular.'),
            t('3. P dalgası: her QRS’den önce geliyor ve hep aynı şekilde.', '3. P wave. A P wave of the same shape precedes each QRS.'),
            t('4. PR aralığı: 3-5 küçük kare arasında, yani 0,12-0,20 sn: normal.', '4. PR interval. It spans three to five small squares, or 0.12–0.20 s.'),
            t('5. QRS: ince ve sivri, dar.', '5. QRS width. The complexes are sharp and narrow.'),
            t('Sonuç: normal sinüs ritmi. Beş sorunun cevabı ritmin adını verdi.', 'Together, the five observations point to normal sinus rhythm.'),
          ],
          visual: TeachVisual.strip,
          stripId: 'nsr',
          seeds: [5],
        ),
        TeachPage(
          t('Sık yapılan hatalar', 'Common mistakes'),
          image: lessonArt('twins'),
          [
            t('Yalnızca hıza bakıp ritme karar verme: hız tek başına ritmin adını koydurmaz.', 'Use rate alongside the other findings when naming the rhythm.'),
            t('Sırayı atlama. P dalgasını aramadan QRS’in dar olması ritmi açıklamaz.', 'Work through the steps. Check the P waves even when the QRS is narrow.'),
            t('Şeridin bir kısmına bakıp bırakma: bazı ritimlerde düzensizlik şeridin sadece bir yerinde ortaya çıkar.',
                'Review the whole strip. Some rhythms show an irregularity only in part of the recording.'),
            t('Şerit hastayı değil elektriği anlatır: önce hasta, sonra monitör.', 'Start with the patient. Then interpret the electrical activity on the monitor.'),
          ],
        ),
      ];
  }
  return const [];
}

List<TeachPage> _conceptBase(String id) {
  switch (id) {
    // 1. ders: "EKG aslında nedir?" Kalpteki her olayın EKG'de hangi dalgaya denk geldiği (heart_cycle.dart).
    // Her sayfada aynı canlı kalp ve şerit; sayfanın evresi şeritte renklenir ve yavaş akar.
    case 'c_kalp':
      return [
        TeachPage(
          t('Kalbin haritası', 'A map of the heart'),
          [
            t('Kalbin dört odacığı var: üstte iki atriyum, altta iki ventrikül.', 'The heart has four chambers: two atria on top and two ventricles below.'),
            t('Sağ taraf vücuttan dönen oksijensiz kanı akciğerlere gönderir.', 'The right side sends oxygen-poor blood from the body to the lungs.'),
            t('Sol taraf akciğerlerden gelen oksijenli kanı aortla bütün vücuda pompalar.', 'The left side pumps oxygen-rich blood from the lungs through the aorta to the whole body.'),
            t('Kapaklar kanın hep aynı yöne akmasını sağlar.', 'The valves keep blood flowing in one direction.'),
          ],
          image: 'assets/images/lesson/heart_ekg_1.jpg',
          lead: t('Çizimde kalbin sağ tarafı solda durur, çünkü hastaya karşıdan bakıyorsun.',
              'In the drawing the right side of the heart is on your left, because you are facing the patient.'),
          leadTitle: t('Dikkat', 'Heads-up'),
        ),
        TeachPage(
          t('Kalbin elektrik yolu', 'The heart’s wiring'),
          [
            t('Her atım SA düğümünde başlar. SA düğümü kalbin doğal pilidir.', 'Every beat starts in the SA node, the heart’s natural pacemaker.'),
            t('Sinyal iki atriyuma yayılır ve AV düğümüne ulaşır.', 'The signal spreads across both atria and reaches the AV node.'),
            t('AV düğümünden His demetine, sağ ve sol dala, oradan Purkinje liflerine iner.',
                'From the AV node it runs down the bundle of His, the right and left bundle branches and into the Purkinje fibers.'),
            t('Kalp kası, elektrik sinyali ulaşınca kasılır.', 'Heart muscle squeezes when an electrical signal reaches it.'),
            t('Kasın elektriğinin boşalıp kasılmayı başlatmasına depolarizasyon, kasın yeniden şarj olmasına repolarizasyon denir.',
                'The signal activating the muscle is called depolarization. The muscle recharging is called repolarization.'),
          ],
          image: 'assets/images/lesson/heart_ekg_2.jpg',
          lead: t('EKG kasılmanın kendisini değil, onu başlatan elektriği gösterir.', 'The ECG does not show the squeeze itself, but the electricity that starts it.'),
          leadTitle: t('Aklında tut', 'Remember'),
        ),
        TeachPage(
          t('P dalgası', 'The P wave'),
          [
            t('P dalgası: atriyal depolarizasyon (elektrik boşalması).', 'P wave: atrial depolarization (electrical discharge).'),
            t('SA düğümü ateşler ve sinyal iki atriyuma dalga gibi yayılır.', 'The SA node fires and the signal spreads across both atria like a wave.'),
            t('Atriyumlar kasılır. Kan triküspit ve mitral kapaklardan geçip ventriküllere dolar.',
                'The atria squeeze. Blood passes the tricuspid and mitral valves and fills the ventricles.'),
          ],
          image: 'assets/images/lesson/heart_ekg_3.jpg',
          lead: t('P küçük bir dalgadır, çünkü atriyumların kası incedir.', 'The P wave is small because the atrial muscle is thin.'),
          leadTitle: t('Neden küçük?', 'Why so small?'),
        ),
        TeachPage(
          t('PR segmenti: AV düğümünde bekleme', 'PR segment: the pause in the AV node'),
          [
            t('P dalgasından sonraki düz çizgi PR segmentidir.', 'The flat line after the P wave is the PR segment.'),
            t('Sinyal AV düğümünde kısa bir süre bekletilir.', 'The signal is held for a moment in the AV node.'),
            t('Bu bekleme, atriyumlara kanı ventriküllere boşaltacak zaman kazandırır.', 'This pause gives the atria time to empty their blood into the ventricles.'),
            t('Çizgi düzdür, çünkü AV düğümündeki sinyal cilt yüzeyinden görülemeyecek kadar küçüktür.',
                'The line is flat because the signal in the AV node is too small to see from the skin.'),
          ],
          image: 'assets/images/lesson/heart_ekg_4.jpg',
          lead: t('PR aralığı P dalgasının başından QRS’in başına kadar ölçülür. Normalde 0,12-0,20 sn’dir.',
              'The PR interval runs from the start of the P wave to the start of the QRS. It is normally 0.12-0.20 s.'),
          leadTitle: t('PR aralığı', 'PR interval'),
        ),
        TeachPage(
          t('QRS kompleksi', 'The QRS complex'),
          [
            t('QRS kompleksi: ventriküler depolarizasyon (elektrik boşalması).', 'QRS complex: ventricular depolarization (electrical discharge).'),
            t('Sinyal His demeti, dallar ve Purkinje lifleriyle çok hızlı iner ve ventrikülleri septumdan dışa doğru uyarır.',
                'The signal races down the bundle of His, the bundle branches and the Purkinje fibers and activates the ventricles from the septum outward.'),
            t('Ventriküller kasılmaya başlar. Kan geri kaçmasın diye triküspit ve mitral kapak kapanır.',
                'The ventricles start to squeeze. The tricuspid and mitral valves shut so blood cannot flow back.'),
            t('Atriyumlar da bu sırada yeniden şarj olur, ama bu küçük sinyal QRS’in içinde gizlenir.',
                'The atria recharge at the same time, but that small signal is hidden inside the QRS.'),
          ],
          image: 'assets/images/lesson/heart_ekg_5.jpg',
          lead: t('QRS en büyük dalgadır, çünkü ventriküllerin kası en kalındır.', 'The QRS is the biggest wave because the ventricles have the most muscle.'),
          leadTitle: t('Neden büyük?', 'Why so big?'),
        ),
        TeachPage(
          t('ST segmenti: kan pompalanıyor', 'ST segment: blood is pumped out'),
          [
            t('QRS’ten sonraki düz bölüm ST segmentidir.', 'The flat part after the QRS is the ST segment.'),
            t('Bütün ventrikül kasının elektriği boşalmış durumdadır. Kas boyunca yük farkı olmadığı için çizgi düzdür.',
                'All of the ventricular muscle is activated. With no difference in charge across the muscle, the line stays flat.'),
            t('Ventriküller en güçlü hâlinde kasılır. Aort ve pulmoner kapak açılır, kan aorta ve pulmoner artere atılır.',
                'The ventricles squeeze at full strength. The aortic and pulmonary valves open and blood is pushed into the aorta and the pulmonary artery.'),
          ],
          image: 'assets/images/lesson/heart_ekg_6.jpg',
          lead: t('ST segmenti normalde taban çizgisiyle aynı hizadadır. Yükselmesi ya da çökmesi kalp kasında iskemiye işaret edebilir.',
              'The ST segment normally sits level with the baseline. If it rises or drops, it can point to ischemia in the heart muscle.'),
          leadTitle: t('Neden önemli?', 'Why it matters'),
        ),
        TeachPage(
          t('T dalgası', 'The T wave'),
          [
            t('T dalgası: ventriküler repolarizasyon (yeniden şarj olma).', 'T wave: ventricular repolarization (recharging).'),
            t('Ventriküller yeniden şarj olur ve gevşer.', 'The ventricles recharge and relax.'),
            t('Aort ve pulmoner kapak kapanır, kanın ventriküllere geri dönmesi engellenir.',
                'The aortic and pulmonary valves close, so blood cannot flow back into the ventricles.'),
            t('Gevşeyen ventriküller bir sonraki atım için yeniden dolmaya başlar. Atriyumlar da dolmaya devam eder.',
                'As they relax, the ventricles start filling again for the next beat. The atria keep filling too.'),
          ],
          image: 'assets/images/lesson/heart_ekg_7.jpg',
          lead: t('Yeniden şarj, elektrik boşalmasının tersi yönde ilerler. Bu yüzden T dalgası normalde QRS ile aynı yöne bakar.',
              'Recharging travels in the opposite direction to activation. That is why the T wave normally points the same way as the QRS.'),
          leadTitle: t('Neden yukarı bakar?', 'Why does it point up?'),
        ),
        TeachPage(
          t('Hepsi bir arada', 'Putting it together'),
          [
            t('P: atriyumlar kasılır, ventriküller dolar.', 'P: the atria squeeze and the ventricles fill.'),
            t('PR: AV düğümü sinyali bekletir.', 'PR: the AV node holds the signal.'),
            t('QRS: ventriküllerin elektriği boşalır ve kasılmaya başlarlar.', 'QRS: the ventricles activate and start to squeeze.'),
            t('ST segmenti: ventriküller kanı aorta ve pulmoner artere pompalar.', 'ST segment: the ventricles pump blood into the aorta and the pulmonary artery.'),
            t('T: ventriküller gevşer ve yeniden dolar.', 'T: the ventricles relax and fill again.'),
            t('TP: kalp dinlenir, kan atriyumlardan ventriküllere akar.', 'TP: the heart rests and blood flows from the atria into the ventricles.'),
            t('Dinlenme hâlinde bu döngü dakikada 60-100 kez tekrarlanır.', 'At rest this cycle repeats 60-100 times a minute.'),
          ],
          image: 'assets/images/lesson/heart_ekg_8.jpg',
        ),
      ];
    // 1. ders: dalgaların adı. Kare, saniye ya da hız yok; sadece "hangi dalga ne demek".
    case 'c_dalga':
      return [
        TeachPage(
          t('Bir atımın hikâyesi', 'The story of one beat'),
          [
            t('Elektrik önce atriyumları, sonra ventrikülleri harekete geçirir.', 'The electrical signal first activates the atria, then the ventricles.'),
            t('P dalgası: atriyumların elektriksel aktivasyonu (atriyal depolarizasyon).', 'P wave: electrical activation of the atria (atrial depolarization).'),
            t('QRS kompleksi: ventriküllerin elektriksel aktivasyonu (ventriküler depolarizasyon).', 'QRS complex: electrical activation of the ventricles (ventricular depolarization).'),
            t('T dalgası: ventriküllerin yeniden şarj olması (ventriküler repolarizasyon).', 'T wave: the ventricles recharging (ventricular repolarization).'),
          ],
          visual: TeachVisual.anatomy,
        ),
        TeachPage(
          t('QRS’in parçaları', 'The parts of the QRS'),
          [
            t('Q dalgası: R’dan önceki ilk negatif (aşağı) sapma.', 'Q wave: the first negative (downward) deflection before the R.'),
            t('R dalgası: ilk pozitif (yukarı) sapma.', 'R wave: the first positive (upward) deflection.'),
            t('S dalgası: R’dan sonraki negatif sapma.', 'S wave: the negative deflection after the R.'),
            t('Üçü de her ritimde görünmeyebilir ama topluca QRS kompleksi denir.', 'You may not see all three in every rhythm, but together they are called the QRS complex.'),
          ],
          visual: TeachVisual.anatomy,
        ),
        TeachPage(
          t('Kalbin elektrik yolu', 'The heart’s wiring'),
          image: lessonArt('conduction'),
          [
            t('Uyarı sinüs düğümünde doğar ve atriyumlara yayılır: P dalgası.', 'The impulse is born in the SA node and spreads through the atria: the P wave.'),
            t('AV düğümünde kısa bir süre bekler: P dalgası ile QRS arasındaki kısa düz çizgi bu beklemedir.', 'It pauses briefly in the AV node: the short flat line between the P wave and the QRS is this pause.'),
            t('His demeti, dal ve Purkinje lifleriyle ventriküllere iner: QRS kompleksi.', 'It travels down the bundle of His, the bundle branches and the Purkinje fibers to the ventricles: the QRS complex.'),
            t('Üstteki merkez susarsa alttaki devreye girer (kaçış ritmi). Aşağı indikçe hız düşer:', 'If the upper pacemaker goes silent, a lower one takes over (an escape rhythm). The lower it is, the slower it fires:'),
          ],
          rows: [
            t('Sinüs düğümü (normal pacemaker)|60-100/dk', 'SA node (normal pacemaker)|60-100 bpm'),
            t('AV düğümü / kavşak (junctional)|40-60/dk', 'AV node / junction|40-60 bpm'),
            t('Ventriküller|20-40/dk', 'Ventricles|20-40 bpm'),
          ],
        ),
      ];
    // 2. ders: kâğıt. Dalgalar artık biliniyor, aralıklar kare cinsinden anlatılabilir.
    case 'c_kagit':
      return [
        TeachPage(
          t('EKG kâğıdı bir harita', 'The ECG paper is a map'),
          image: lessonArt('calipers'),
          [
            t('Yatay eksen zamanı, dikey eksen voltajı gösterir.', 'Time runs from left to right, electrical strength (voltage) goes up and down. The heart draws its path across this map.'),
            t('Beş küçük kare, bir büyük kareye eşittir.', 'Small squares come in groups of 5. A square with thick edges is a large square: 5 small = 1 large.'),
            t('Standart kâğıt hızı 25 mm/sn. Karelerin süresine sıradaki bölümde bak.', 'The paper normally runs at 25 mm/s. No need to memorize it, the time of each square is ready on the next page.'),
          ],
          visual: TeachVisual.paper,
        ),
        TeachPage(
          t('Karelerin süresi', 'How long each square lasts'),
          image: lessonArt('hourglass'),
          [
            t('Aşağıdaki dört satırı bir kez oku. Sonrası bir oyun gibi akıp gidiyor.', 'Read these four lines once. After that it all flows like a game.'),
          ],
          rows: [
            t('1 küçük kare|0,04 sn', '1 small square|0.04 s'),
            t('1 büyük kare (5 küçük)|0,20 sn', '1 large square (5 small)|0.20 s'),
            t('5 büyük kare|1 sn', '5 large squares|1 s'),
            t('30 büyük kare|6 sn', '30 large squares|6 s'),
          ],
        ),
        TeachPage(
          t('Aralıklar ve normal değerler', 'Intervals and normal values'),
          [
            t('PR aralığı: P dalgasının başlangıcından QRS’in başlangıcına kadar. Normali 0,12-0,20 sn (3-5 küçük kare).', 'PR interval: from the start of the P wave to the start of the QRS. Normal is 0.12-0.20 s (3-5 small squares).'),
            t('QRS süresi: normalde 0,12 sn’den kısadır (3 küçük kareden az). Buna dar QRS denir.', 'QRS duration: normally shorter than 0.12 s (less than 3 small squares). This is called a narrow QRS.'),
            t('0,12 sn ve üstü QRS geniştir: ventriküler köken ya da iletim bozukluğu düşündürür.', 'A QRS of 0.12 s or more is wide: it suggests a ventricular origin or a conduction problem.'),
            t('QT aralığı: QRS’in başlangıcından T dalgasının sonuna kadar. Kalp hızıyla değişir; normal hızda kabaca iki R dalgası arasındaki mesafenin yarısından kısadır. Uzun QT, torsades de pointes riskini artırır.',
                'QT interval: from the start of the QRS to the end of the T wave. It changes with heart rate; at normal rates it is roughly shorter than half the distance between two R waves. A long QT raises the risk of torsades de pointes.'),
          ],
          visual: TeachVisual.anatomy,
        ),
      ];
    // 3. ders: ritmi okumak. Hız burada, R dalgası ve büyük kare artık biliniyorken öğretilir. Önce göz, sonra (isteyene) dizi.
    case 'c_okuma':
      return [
        TeachPage(
          t('Her ritme aynı sırayla bak', 'Look at every rhythm in the same order'),
          image: lessonArt('steps'),
          [
            t('1. Hız', '1. Rate'),
            t('2. Düzen (ritim düzenli mi?)', '2. Regularity (is the rhythm regular?)'),
            t('3. P dalgası', '3. P wave'),
            t('4. PR aralığı', '4. PR interval'),
            t('5. QRS genişliği', '5. QRS width'),
            t('Sırayı hep aynı tutarsan hiçbir ipucunu kaçırmazsın.', 'If you always keep the same order, you will never miss a clue.'),
          ],
        ),
        TeachPage(
          t('Kalp hızı: 300 kuralı', 'Heart rate: the 300 rule'),
          image: lessonArt('gauge'),
          [
            t('Önce gözünle bak: R dalgaları sık sık geliyorsa kalp hızlı, araları açıksa yavaş. Çoğu zaman bu kadarı yeter.',
                'Start with your eyes: R waves close together mean a fast heart, far apart mean a slow one. Most of the time that is all you need.'),
            t('Sayı lazımsa: iki R dalgası arasındaki büyük kareleri say ve şu diziden oku: 300, 150, 100, 75, 60, 50. Bölme yok, hesap yok.',
                'Need a number? Count the large squares between two R waves and read it off this list: 300, 150, 100, 75, 60, 50. No dividing, no maths.'),
          ],
          visual: TeachVisual.regular,
          rows: [
            t('1 büyük kare|300/dk', '1 large square|300 bpm'),
            t('2 büyük kare|150/dk', '2 large squares|150 bpm'),
            t('3 büyük kare|100/dk', '3 large squares|100 bpm'),
            t('4 büyük kare|75/dk', '4 large squares|75 bpm'),
            t('5 büyük kare|60/dk', '5 large squares|60 bpm'),
            t('6 büyük kare|50/dk', '6 large squares|50 bpm'),
          ],
        ),
        TeachPage(
          t('Hız ve düzen', 'Rate and regularity'),
          image: lessonArt('metronome'),
          [
            t('Hız 60’ın altındaysa bradikardi, 60-100 arasıysa normal, 100’ün üstündeyse taşikardi denir.', 'A rate below 60 is called bradycardia, 60-100 is normal, and above 100 is called tachycardia.'),
            t('R-R aralıkları eşitse ritim düzenlidir.', 'If the R-R intervals are equal, the rhythm is regular.'),
            t('Aralıklar birbirinden farklıysa düzensizdir. Hiçbir örüntü yoksa buna düzensiz düzensiz denir.', 'If the intervals differ, it is irregular. If there is no pattern at all, it is called irregularly irregular.'),
            t('Düzensiz ritimde daha da kolay: 6 saniyelik şeritte kaç QRS var? Say, sonuna sıfır ekle. 8 QRS → 80/dk.', 'Irregular rhythm is even easier: count the QRS complexes in a 6-second strip and add a zero. 8 QRS → 80 bpm.'),
          ],
          visual: TeachVisual.both,
        ),
        TeachPage(
          t('P dalgası, PR ve QRS', 'P wave, PR and QRS'),
          image: lessonArt('look'),
          [
            t('P dalgası var mı? Her QRS’den önce mi geliyor?', 'Is there a P wave? Does it come before every QRS?'),
            t('PR 0,20 sn’den uzunsa AV iletim yavaşlamıştır.', 'If the PR is longer than 0.20 s, AV conduction is slowed.'),
            t('QRS 0,12 sn’den kısaysa dar, 0,12 sn ve üstüyse geniştir.', 'A QRS shorter than 0.12 s is narrow, 0.12 s or more is wide.'),
            t('Bu beş adımın cevapları ritmin adını koydurur.', 'The answers to these five steps give you the name of the rhythm.'),
          ],
        ),
        TeachPage(
          t('Önce hasta, sonra monitör', 'Patient first, then the monitor'),
          image: lessonArt('patientFirst'),
          [
            t('Monitörde ne görürsen gör, önce hastaya bak: bilinç, solunum, nabız.', 'Whatever the monitor shows, look at the patient first: consciousness, breathing, pulse.'),
            t('Nabız yoksa bu bir kalp durmasıdır; ritim yalnızca hangi yoldan gideceğini belirler.', 'No pulse means cardiac arrest; the rhythm only decides which path you take.'),
            t('Nabız varsa sor: hasta kararlı mı, kararsız mı?', 'If there is a pulse, ask: is the patient stable or unstable?'),
            t('Kararsızlık belirtileri: hipotansiyon, bilinç bulanıklığı, şok bulguları (soğuk, soluk, terli cilt), iskemik göğüs ağrısı, akut kalp yetmezliği.',
                'Signs of instability: hypotension, altered consciousness, signs of shock (cold, pale, sweaty skin), ischemic chest pain, acute heart failure.'),
            t('Aynı ritim kararlı hastada beklemeye, kararsız hastada acil müdahaleye karar verdirir.', 'The same rhythm can mean "watch and wait" in a stable patient and "act now" in an unstable one.'),
          ],
        ),
      ];
  }
  return const [];
}

final Random _r = Random();

Question _tq(String prompt, String right, List<String> wrong, String explain, {String? strip, int seed = 3}) {
  final all = <String>[right, ...wrong]..shuffle(_r);
  return Question(
    kind: strip == null ? QKind.text : QKind.strip,
    prompt: prompt,
    stripId: strip,
    seed: seed,
    options: all,
    answer: all.indexOf(right),
    explain: explain,
  );
}

/// Şerit seçtiren soru: sayı yok, göz var.
Question _pick(String prompt, String rightId, List<String> wrongIds, String explain) {
  final ids = <String>[rightId, ...wrongIds]..shuffle(_r);
  return Question(
    kind: QKind.stripPick,
    prompt: prompt,
    options: List.generate(ids.length, (i) => String.fromCharCode(65 + i)),
    answer: ids.indexOf(rightId),
    pickIds: ids,
    pickSeeds: [for (var i = 0; i < ids.length; i++) _r.nextInt(900) + 1],
    explain: explain,
  );
}

/// Yalnızca öğretim sayfalarında (ve önceki derslerde) anlatılan bilgiler sorulur. Hesap azdır, şerite bakmak çoktur.
List<Question> conceptQuestions(String id) {
  switch (id) {
    case 'c_kalp':
      final la = t('Sol atriyum', 'Left atrium');
      return [
        _tq(t('EKG aslında neyi çizer?', 'What does the ECG actually draw?'), t('Kalbin elektriksel etkinliğini', 'The heart’s electrical activity'),
            [t('Kanın akış hızını', 'How fast the blood flows'), t('Kalbin sesini', 'The sound of the heart'), t('Kandaki oksijen miktarını', 'The amount of oxygen in the blood')],
            t('EKG, kalp kasını kasılmaya başlatan elektrik sinyalini çizer. Kasılmanın kendisini değil, onu başlatan elektriği görürsün.',
                'The ECG draws the electrical signal that makes the heart muscle squeeze. You see the electricity that starts the squeeze, not the squeeze itself.')),
        _tq(t('P dalgası sırasında kalpte ne olur?', 'What happens in the heart during the P wave?'),
            t('Atriyumlar kasılır, ventriküller dolar', 'The atria squeeze and the ventricles fill'),
            [t('Ventriküller kasılır, kan aorta atılır', 'The ventricles squeeze and blood is pushed into the aorta'), t('Ventriküller gevşer', 'The ventricles relax'), t('Kalp tamamen durur', 'The heart stops completely')],
            t('P dalgası atriyal depolarizasyondur: sinyal atriyumlara yayılır, atriyumlar kasılır ve kanı ventriküllere doldurur.',
                'The P wave is atrial depolarization: the signal spreads through the atria, they squeeze and top up the ventricles.')),
        _tq(t('QRS kompleksi neyi temsil eder?', 'What does the QRS complex represent?'), t('Ventriküler depolarizasyon', 'Ventricular depolarization'),
            [t('Atriyal depolarizasyon', 'Atrial depolarization'), t('Ventriküler repolarizasyon', 'Ventricular repolarization'), t('Kanın akciğerlerde oksijen alması', 'Blood picking up oxygen in the lungs')],
            t('QRS: sinyal ventriküllere ulaşır, iki ventrikül birlikte kasılır ve kanı akciğerlere ve vücuda gönderir.',
                'QRS: the signal reaches the ventricles, both squeeze together and send blood to the lungs and the body.')),
        _tq(t('T dalgası sırasında ventriküller ne yapar?', 'What do the ventricles do during the T wave?'), t('Yeniden şarj olur ve gevşer', 'They recharge and relax'),
            [t('Güçlüce kasılır', 'They squeeze hard'), t('Elektriği ilk kez boşalır', 'They are electrically activated for the first time'), t('Kanı atriyumlara geri pompalar', 'They pump blood back into the atria')],
            t('T dalgası ventriküler repolarizasyondur: ventriküller yeniden şarj olur, gevşer ve bir sonraki atım için dolmaya başlar.',
                'The T wave is ventricular repolarization: the ventricles recharge, relax and start filling for the next beat.')),
        _tq(t('Sağ ventrikül kanı nereye gönderir?', 'Where does the right ventricle send blood?'), t('Akciğerlere', 'To the lungs'),
            [t('Aorta ve bütün vücuda', 'Into the aorta and the whole body'), t('Sol atriyuma', 'To the left atrium'), t('Sağ atriyuma geri', 'Back to the right atrium')],
            t('Sağ ventrikül kanı akciğer atardamarıyla akciğerlere gönderir; orada kan oksijen alır.',
                'The right ventricle sends blood up the pulmonary artery to the lungs, where it picks up oxygen.')),
        _tq(t('Akciğerlerde oksijen alan kan kalbe nereden girer?', 'Where does blood that has picked up oxygen in the lungs enter the heart?'), la,
            [t('Sağ atriyum', 'Right atrium'), t('Sağ ventrikül', 'Right ventricle'), t('Sol ventrikül', 'Left ventricle')],
            t('Akciğer toplardamarları oksijenli kanı sol atriyuma getirir. Oradan sol ventriküle, sonra aorta gider.',
                'The pulmonary veins bring oxygen-rich blood into the left atrium. From there it goes to the left ventricle, then into the aorta.')),
        _tq(t('EKG’deki en büyük dalga hangisidir?', 'Which is the biggest wave on the ECG?'), t('QRS, çünkü ventriküllerin kası en büyüktür', 'QRS, because the ventricles have the most muscle'),
            [t('P, çünkü atriyumlar önce kasılır', 'P, because the atria squeeze first'), t('T, çünkü kalp gevşerken daha çok elektrik üretir', 'T, because the heart makes more electricity while relaxing')],
            t('Ne kadar çok kasın elektriği boşalırsa dalga o kadar büyük olur. Ventriküllerin kası atriyumlarınkinden çok daha kalındır.',
                'The more muscle is activated, the bigger the wave. The ventricles have far more muscle than the atria.')),
        _tq(t('Atriyumların repolarizasyonu EKG’de neden ayrı bir dalga olarak görülmez?', 'Why is atrial repolarization not seen as a separate wave on the ECG?'),
            t('QRS kompleksinin içinde gizlenir', 'It is hidden inside the QRS complex'),
            [t('Hiç gerçekleşmez', 'It never happens'), t('T dalgasının ta kendisidir', 'It is the T wave itself'), t('P dalgasından önce olur', 'It happens before the P wave')],
            t('Atriyumlar, ventriküllerin elektriği boşalırken yeniden şarj olur. Bu küçük sinyal büyük QRS’in içinde kaybolur.',
                'The atria recharge while the ventricles are being activated. That small signal is lost inside the big QRS.')),
        _tq(t('Her kalp atımı nerede başlar?', 'Where does every heartbeat start?'), t('SA düğümü', 'SA node'),
            [t('AV düğümü', 'AV node'), t('Purkinje lifleri', 'Purkinje fibers'), t('Sol ventrikül', 'Left ventricle')],
            t('SA düğümü kalbin doğal pilidir. Sinyal oradan atriyumlara, AV düğümüne ve ventriküllere yayılır.',
                'The SA node is the heart’s natural pacemaker. The signal spreads from there to the atria, the AV node and the ventricles.')),
        _tq(t('P dalgasından sonraki düz PR segmentinde ne olur?', 'What happens during the flat PR segment after the P wave?'),
            t('AV düğümü sinyali kısa bir süre bekletir', 'The AV node holds the signal for a moment'),
            [t('Ventriküller kanı aorta pompalar', 'The ventricles pump blood into the aorta'), t('Kalpte hiç elektrik yoktur', 'There is no electricity in the heart at all'),
              t('Ventriküller yeniden şarj olur', 'The ventricles recharge')],
            t('PR segmentinde sinyal AV düğümünde bekletilir. Bu sırada atriyumlar kanı ventriküllere boşaltır.',
                'During the PR segment the signal is held in the AV node. Meanwhile the atria empty their blood into the ventricles.')),
        _tq(t('ST segmenti sırasında ventriküller ne yapar?', 'What are the ventricles doing during the ST segment?'),
            t('Kasılı hâldedir ve kanı aorta ve pulmoner artere pompalar', 'They are squeezing and pumping blood into the aorta and the pulmonary artery'),
            [t('Gevşer ve dolar', 'They relax and fill'), t('Elektrik sinyalini bekler', 'They wait for the electrical signal'), t('Atriyumlara kan gönderir', 'They send blood to the atria')],
            t('ST segmentinde bütün ventrikül kasının elektriği boşalmıştır. Ventriküller kasılıdır ve kan aorta ve pulmoner artere atılır.',
                'During the ST segment all of the ventricular muscle is activated. The ventricles are squeezing and blood is pushed into the aorta and the pulmonary artery.')),
      ];
    case 'c_dalga':
      return [
        _tq(t('P dalgası neyi temsil eder?', 'What does the P wave represent?'), t('Atriyal depolarizasyon', 'Atrial depolarization'),
            [t('Ventriküler depolarizasyon', 'Ventricular depolarization'), t('Ventriküler repolarizasyon', 'Ventricular repolarization'), t('Sinyalin ventriküle yayılmasını', 'The signal spreading to the ventricles')],
            t('P: iki atriyumun elektriksel olarak aktive olması.', 'P: the two atria being electrically activated.')),
        _tq(t('QRS kompleksi neyi temsil eder?', 'What does the QRS complex represent?'), t('Ventriküler depolarizasyon', 'Ventricular depolarization'),
            [t('Atriyal depolarizasyon', 'Atrial depolarization'), t('Ventriküler repolarizasyon', 'Ventricular repolarization'), t('Atriyal repolarizasyon', 'Atrial repolarization')],
            t('QRS: ventriküllerin hızla aktive olması.', 'QRS: the ventricles being activated rapidly.')),
        _tq(t('T dalgası neyi temsil eder?', 'What does the T wave represent?'), t('Ventriküler repolarizasyon', 'Ventricular repolarization'),
            [t('Atriyal depolarizasyon', 'Atrial depolarization'), t('Ventriküler depolarizasyon', 'Ventricular depolarization'), t('Atriyal repolarizasyon', 'Atrial repolarization')],
            t('T: ventriküllerin yeniden şarj olması.', 'T: the ventricles recharging.')),
        _tq(t('QRS içindeki ilk pozitif (yukarı) sapma hangisidir?', 'Which is the first positive (upward) deflection in the QRS?'), t('R dalgası', 'R wave'),
            [t('Q dalgası', 'Q wave'), t('S dalgası', 'S wave'), t('P dalgası', 'P wave')],
            t('Q: ilk negatif sapma. R: ilk pozitif sapma. S: R’dan sonraki negatif sapma.', 'Q: first negative deflection. R: first positive deflection. S: negative deflection after the R.')),
        _tq(t('Kalbin normal pacemaker’ı hangisidir?', 'What is the heart’s normal pacemaker?'), t('Sinüs düğümü', 'SA node'),
            [t('AV düğümü', 'AV node'), t('Purkinje lifleri', 'Purkinje fibers'), t('His demeti', 'Bundle of His')],
            t('Uyarı normalde sinüs düğümünde doğar ve 60-100/dk hızında ateşler.', 'The impulse is normally born in the SA node, which fires at 60-100 bpm.')),
        _tq(t('Uyarı kalpte hangi yolu izler?', 'Which path does the impulse take through the heart?'), t('Sinüs düğümü → AV düğümü → His → Purkinje', 'SA node → AV node → His → Purkinje'),
            [t('AV düğümü → sinüs düğümü → Purkinje → His', 'AV node → SA node → Purkinje → His'), t('Purkinje → His → AV düğümü → sinüs düğümü', 'Purkinje → His → AV node → SA node')],
            t('Uyarı sinüs düğümünde doğar, AV düğümünde kısa bir süre bekler, sonra His demeti ve Purkinje lifleriyle ventriküllere iner.',
                'The impulse is born in the SA node, pauses briefly in the AV node, then travels down the bundle of His and the Purkinje fibers to the ventricles.')),
        _tq(t('Sinüs düğümü susarsa AV düğümü / kavşak kaçış ritmi yaklaşık hangi hızda çalışır?', 'If the SA node goes silent, at about what rate does an AV node / junctional escape rhythm fire?'), t('40-60/dk', '40-60 bpm'),
            [t('60-100/dk', '60-100 bpm'), t('20-40/dk', '20-40 bpm'), t('150-250/dk', '150-250 bpm')],
            t('Aşağı indikçe hız düşer: sinüs düğümü 60-100, kavşak 40-60, ventriküller 20-40.', 'The lower the pacemaker, the slower: SA node 60-100, junction 40-60, ventricles 20-40.')),
      ];
    case 'c_kagit':
      return [
        _tq(t('EKG kâğıdında yatay eksende 1 küçük kare kaç saniyedir?', 'On the ECG paper, how many seconds is 1 small square on the horizontal axis?'), t('0,04 sn', '0.04 s'),
            [t('0,20 sn', '0.20 s'), t('0,10 sn', '0.10 s'), t('1 sn', '1 s')], t('Standart hızda 1 küçük kare 0,04 saniyedir.', 'At the standard speed, 1 small square is 0.04 seconds.')),
        _tq(t('1 büyük kare (5 küçük kare) kaç saniyedir?', 'How many seconds is 1 large square (5 small squares)?'), t('0,20 sn', '0.20 s'),
            [t('0,04 sn', '0.04 s'), t('0,40 sn', '0.40 s'), t('1 sn', '1 s')], t('5 × 0,04 = 0,20 sn. 5 büyük kare tam 1 saniye eder.', '5 × 0.04 = 0.20 s. 5 large squares make exactly 1 second.')),
        _tq(t('5 büyük kare kaç saniye eder?', 'How long are 5 large squares?'), t('1 sn', '1 s'),
            [t('0,20 sn', '0.20 s'), t('0,40 sn', '0.40 s'), t('0,04 sn', '0.04 s')], t('Tablodaki üçüncü satır: 5 büyük kare tam 1 saniye.', 'Third line of the table: 5 large squares are exactly 1 second.')),
        _tq(t('Normal PR aralığı nedir?', 'What is the normal PR interval?'), t('0,12-0,20 sn (3-5 küçük kare)', '0.12-0.20 s (3-5 small squares)'),
            [t('0,04-0,08 sn', '0.04-0.08 s'), t('0,20-0,40 sn', '0.20-0.40 s'), t('0,40-0,60 sn', '0.40-0.60 s')],
            t('PR normalde 3-5 küçük karedir: 0,12-0,20 sn.', 'The PR is normally 3-5 small squares: 0.12-0.20 s.')),
        _tq(t('Bu şeritte QRS nasıl?', 'How is the QRS on this strip?'), t('Dar (0,12 sn’den kısa)', 'Narrow (shorter than 0.12 s)'),
            [t('Geniş (0,12 sn ve üstü)', 'Wide (0.12 s or more)')], t('QRS ince ve sivri: dar. Normal iletim yolundan geliyor.', 'The QRS is thin and sharp: narrow. It travels the normal pathway.'),
            strip: 'nsr', seed: 7),
        _pick(t('Hangi şeritte QRS geniş?', 'Which strip has a wide QRS?'), 'vt', ['nsr', 'sinBrady'],
            t('Geniş QRS kalın ve yayvan görünür. Diğer şeritlerde QRS ince ve sivri.', 'A wide QRS looks thick and broad. On the other strips the QRS is thin and sharp.')),
        _tq(t('Bu şeritte QRS nasıl?', 'How is the QRS on this strip?'), t('Geniş (0,12 sn ve üstü)', 'Wide (0.12 s or more)'),
            [t('Dar (0,12 sn’den kısa)', 'Narrow (shorter than 0.12 s)')], t('QRS kalın ve geniş: ventriküler köken ya da iletim bozukluğu düşündürür.', 'The QRS is thick and wide: it suggests a ventricular origin or a conduction problem.'),
            strip: 'vt', seed: 7),
      ];
    case 'c_okuma':
      return [
        _tq(t('5 adımlı ritim okumada doğru sıra hangisidir?', 'What is the correct order in 5-step rhythm reading?'), t('Hız, düzen, P dalgası, PR aralığı ve QRS', 'Rate, regularity, P, PR, QRS'),
            [t('QRS, PR, P, düzen, hız', 'QRS, PR, P, regularity, rate'), t('P, QRS, hız, düzen, PR', 'P, QRS, rate, regularity, PR'), t('Düzen, PR, QRS, hız, P', 'Regularity, PR, QRS, rate, P')],
            t('Sıra: hız, düzen, P dalgası, PR aralığı, QRS genişliği.', 'The order: rate, regularity, P wave, PR interval, QRS width.')),
        _pick(t('Hangi şerit taşikardiyi (hızlı kalbi) gösteriyor?', 'Which strip shows tachycardia (a fast heart)?'), 'sinTachy', ['nsr', 'sinBrady'],
            t('Taşikardide R dalgaları birbirine çok yakın: hız 100’ün üstünde.', 'In tachycardia the R waves are crowded together: the rate is above 100.')),
        _pick(t('Hangi şerit bradikardiyi (yavaş kalbi) gösteriyor?', 'Which strip shows bradycardia (a slow heart)?'), 'sinBrady', ['nsr', 'sinTachy'],
            t('Bradikardide R dalgaları birbirinden uzak: hız 60’ın altında.', 'In bradycardia the R waves are far apart: the rate is below 60.')),
        _tq(t('Bu şeritte iki ardışık R dalgası arası yaklaşık kaç büyük kare?', 'About how many large squares are between two consecutive R waves on this strip?'), '4',
            ['2', '6', '8'], t('Bu şeritteki her kare bir büyük kare (küçük kareler çizilmiyor). İki R dalgası arası 4 büyük kare.', 'Every square on this strip is a large square (small squares are not drawn). Two R waves are 4 large squares apart.'),
            strip: 'nsr', seed: 5),
        _tq(t('R-R arası 4 büyük kare. Diziden oku: kalp hızı?', 'R-R is 4 large squares. Read it off the list: heart rate?'), t('75/dk', '75 bpm'),
            [t('40/dk', '40 bpm'), t('110/dk', '110 bpm'), t('160/dk', '160 bpm')], t('300, 150, 100, 75: dördüncü sayı 75.', '300, 150, 100, 75: the fourth number is 75.'),
            strip: 'nsr', seed: 5),
        _pick(t('Hangi şerit düzensiz düzensiz (R-R aralıkları rastgele)?', 'Which strip is irregularly irregular (random R-R intervals)?'), 'af', ['nsr', 'sinTachy'],
            t('Aralıklar tamamen rastgele, hiçbir örüntü yok. Diğer şeritlerde R dalgaları düzenli.', 'The intervals are completely random, with no pattern. In the other strips the R waves are regular.')),
        _tq(t('PR aralığı 0,26 sn. Bu PR için ne söylersin?', 'The PR interval is 0.26 s. What do you say about this PR?'), t('Normalden uzun', 'Longer than normal'),
            [t('Normal', 'Normal'), t('Normalden kısa', 'Shorter than normal'), t('Ölçülemez', 'Cannot be measured')],
            t('PR 0,20 sn’den uzunsa AV iletim yavaşlamıştır.', 'If the PR is longer than 0.20 s, AV conduction is slowed.')),
        _tq(t('Hangisi kararsızlık belirtisi DEĞİLDİR?', 'Which of these is NOT a sign of instability?'), t('Bilinç açık, tansiyon normal', 'Alert, normal blood pressure'),
            [t('Tansiyon 75/40', 'Blood pressure 75/40'), t('Bilinç bulanıklığı', 'Altered consciousness'), t('İskemik göğüs ağrısı', 'Ischemic chest pain')],
            t('Kararsızlık: hipotansiyon, bilinç bulanıklığı, şok bulguları, iskemik göğüs ağrısı, akut kalp yetmezliği.', 'Instability: hypotension, altered consciousness, signs of shock, ischemic chest pain, acute heart failure.')),
        _tq(t('Monitörde bir ritim gördün. İlk yapacağın nedir?', 'You see a rhythm on the monitor. What do you do first?'), t('Hastaya bak: bilinç, solunum, nabız', 'Look at the patient: consciousness, breathing, pulse'),
            [t('Ritmin adını koymak', 'Name the rhythm'), t('PR aralığını ölçmek', 'Measure the PR interval'), t('Kâğıt hızını kontrol etmek', 'Check the paper speed')],
            t('Önce hasta, sonra monitör. Nabız yoksa kalp durmasıdır.', 'Patient first, then the monitor. No pulse means cardiac arrest.')),
      ];
  }
  return const [];
}
