import 'dart:math';
import 'package:flutter/material.dart';
import 'expanded_locale_codes.dart';
import 'l10n.dart';
import 'lesson_translations.dart';
import 'lesson_copy.dart';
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

bool hasCaseLessons(String code) => kCaseLangs.contains(code) || reviewingLocale(code);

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
  /// bitirmiş eski kullanıcıları geri çevirmez (bkz. [proHintsVisible]).
  bool get addedLater => since > 0;

  bool get guidedIntro => _isGuidedIntro(id);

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
          (lesson.kind != LessonKind.caseDrill || hasCaseLessons(Lang.i.code)) &&
          (lesson.id != 'c_kalp' || kHeartLessonLangs.contains(Lang.i.code) || reviewingLocale(Lang.i.code)))
        lesson,
  ];

  String get name => t(title, titleEn);
  String get sub => t(subtitle, subtitleEn);
}

const kUnits = <Unit>[
  Unit('Temeller', 'The Basics', 'Kâğıt, dalgalar, ritim okuma', 'Paper, waves, reading a rhythm', C.grape, C.grapeDark, [
    // Sıra önemli: önce dalgaların adı (P, QRS, R...), sonra kâğıt ve aralıklar, en son hız ve 5 adımlı okuma.
    // Hiçbir ders, henüz öğretilmemiş bir şeyi (ör. R dalgası) sormaz.
    Lesson(id: 'c_kalp', title: 'EKG’ye İlk Bakış', titleEn: 'A first look at the ECG', kind: LessonKind.concept, icon: Icons.monitor_heart_rounded, blurb: 'Bir atımı baştan sona oku. Her bölümde kalpte ne olduğunu öğren, sonra şeritte kendin bul.', blurbEn: 'Follow a heartbeat from start to finish. Learn what happens in the heart and find each part on the strip.', since: 3),
    Lesson(id: 'c_kagit', title: 'EKG Kâğıdı', titleEn: 'The ECG Paper', kind: LessonKind.concept, icon: Icons.grid_on_rounded, blurb: 'Kareler, süre ve aralıklar', blurbEn: 'Squares, time and intervals'),
    Lesson(id: 'c_okuma', title: '5 Adımlı Okuma', titleEn: '5-Step Reading', kind: LessonKind.concept, icon: Icons.checklist_rounded, blurb: 'Hız → Düzen → P → PR → QRS', blurbEn: 'Rate, rhythm, P, PR, QRS'),
  ]),
  Unit('Sinüs Ritimleri', 'Sinus Rhythms', 'Sinüs düğümü hızını nasıl değiştirir?', 'Where everything starts', C.mint, C.mintDark, [
    Lesson(id: 'r_nsr', title: 'Normal Sinüs Ritmi', titleEn: 'Normal Sinus Rhythm', kind: LessonKind.rhythm, icon: Icons.favorite_rounded, rhythmIds: ['nsr']),
    Lesson(id: 'r_sinBrady', title: 'Sinüs Bradikardisi', titleEn: 'Sinus Bradycardia', kind: LessonKind.rhythm, icon: Icons.slow_motion_video_rounded, rhythmIds: ['sinBrady']),
    Lesson(id: 'r_sinTachy', title: 'Sinüs Taşikardisi', titleEn: 'Sinus Tachycardia', kind: LessonKind.rhythm, icon: Icons.bolt_rounded, rhythmIds: ['sinTachy']),
    Lesson(id: 'r_sinArr', title: 'Sinüs Aritmisi', titleEn: 'Sinus Arrhythmia', kind: LessonKind.rhythm, icon: Icons.air_rounded, rhythmIds: ['sinArr']),
    Lesson(id: 'r_sinPause', title: 'Sinüs Duraklaması (Sinüs Arresti)', titleEn: 'Sinus Pause (Sinus Arrest)', kind: LessonKind.rhythm, icon: Icons.pause_circle_outline_rounded, rhythmIds: ['sinPause'], since: 2),
    Lesson(id: 'v_sinus', title: 'Sinüs Sınavı', titleEn: 'Sinus Quiz', kind: LessonKind.review, icon: Icons.emoji_events_rounded, rhythmIds: ['nsr', 'sinBrady', 'sinTachy', 'sinArr', 'sinPause'], count: 9),
  ]),
  Unit('Atriyal Ritimler', 'Atrial Rhythms', 'P dalgalarını ve atım aralıklarını karşılaştır', 'Where the irregularity begins', C.sky, C.skyDark, [
    Lesson(id: 'r_pac', title: 'Prematüre Atriyal Kontraksiyon', titleEn: 'Premature Atrial Contraction', kind: LessonKind.rhythm, icon: Icons.flash_on_rounded, rhythmIds: ['pac']),
    Lesson(id: 'r_mat', title: 'Multifokal Atriyal Taşikardi', titleEn: 'Multifocal Atrial Tachycardia', kind: LessonKind.rhythm, icon: Icons.shuffle_rounded, rhythmIds: ['mat']),
    Lesson(id: 'r_wap', title: 'Gezici Atriyal Pacemaker', titleEn: 'Wandering Atrial Pacemaker', kind: LessonKind.rhythm, icon: Icons.explore_rounded, rhythmIds: ['wap'], since: 2),
    Lesson(id: 'r_at', title: 'Atriyal Taşikardi', titleEn: 'Atrial Tachycardia', kind: LessonKind.rhythm, icon: Icons.directions_run_rounded, rhythmIds: ['at'], since: 2),
    Lesson(id: 'r_af', title: 'Atriyal Fibrilasyon', titleEn: 'Atrial Fibrillation', kind: LessonKind.rhythm, icon: Icons.grain_rounded, rhythmIds: ['af']),
    Lesson(id: 'r_flutter', title: 'Atriyal Flutter', titleEn: 'Atrial Flutter', kind: LessonKind.rhythm, icon: Icons.signal_cellular_alt_rounded, rhythmIds: ['flutter']),
    Lesson(id: 'v_atriyal', title: 'Atriyal Ritimler Sınavı', titleEn: 'Atrial Quiz', kind: LessonKind.review, icon: Icons.emoji_events_rounded, rhythmIds: ['pac', 'mat', 'wap', 'at', 'af', 'flutter', 'sinArr'], count: 10),
  ]),
  Unit('Nodal Ritimler', 'Nodal Rhythms', 'AV düğümü ve çevresi', 'The AV node and around it', C.sun, C.sunDark, [
    Lesson(id: 'r_svt', title: 'Supraventriküler Taşikardi', titleEn: 'Supraventricular Tachycardia', kind: LessonKind.rhythm, icon: Icons.speed_rounded, rhythmIds: ['svt']),
    Lesson(id: 'r_junctional', title: 'Kavşak (Nodal) Ritmi', titleEn: 'Junctional (Nodal) Rhythm', kind: LessonKind.rhythm, icon: Icons.hub_rounded, rhythmIds: ['junctional']),
    Lesson(id: 'r_pjc', title: 'Prematüre Kavşak Kontraksiyonu', titleEn: 'Premature Junctional Contraction', kind: LessonKind.rhythm, icon: Icons.arrow_circle_right_rounded, rhythmIds: ['pjc'], since: 2),
    Lesson(id: 'r_accJunc', title: 'Akselere Kavşak Ritmi', titleEn: 'Accelerated Junctional Rhythm', kind: LessonKind.rhythm, icon: Icons.fast_forward_rounded, rhythmIds: ['accJunc'], since: 2),
    Lesson(id: 'v_nodal', title: 'Nodal Ritimler Sınavı', titleEn: 'Nodal Quiz', kind: LessonKind.review, icon: Icons.emoji_events_rounded, rhythmIds: ['svt', 'junctional', 'pjc', 'accJunc', 'sinTachy', 'flutter'], count: 9),
  ]),
  Unit('Ventriküler Ritimler', 'Ventricular Rhythms', 'Erken atımdan hızlı atım dizilerine', 'The wide QRS zone', C.orange, C.orangeDark, [
    Lesson(id: 'r_pvc', title: 'Prematüre Ventriküler Kontraksiyon', titleEn: 'Premature Ventricular Contraction', kind: LessonKind.rhythm, icon: Icons.skip_next_rounded, rhythmIds: ['pvc']),
    Lesson(id: 'r_bigeminy', title: 'Ventriküler Bigemini', titleEn: 'Ventricular Bigeminy', kind: LessonKind.rhythm, icon: Icons.swap_horiz_rounded, rhythmIds: ['bigeminy']),
    Lesson(id: 'r_trigeminy', title: 'Ventriküler Trigemini', titleEn: 'Ventricular Trigeminy', kind: LessonKind.rhythm, icon: Icons.filter_3_rounded, rhythmIds: ['trigeminy'], since: 2),
    Lesson(id: 'r_idio', title: 'İdyoventriküler Ritim', titleEn: 'Idioventricular Rhythm', kind: LessonKind.rhythm, icon: Icons.hourglass_bottom_rounded, rhythmIds: ['idio']),
    Lesson(id: 'r_aivr', title: 'Akselere İdyoventriküler Ritim', titleEn: 'Accelerated Idioventricular Rhythm', kind: LessonKind.rhythm, icon: Icons.restore_rounded, rhythmIds: ['aivr'], since: 2),
    Lesson(id: 'r_vt', title: 'Ventriküler Taşikardi', titleEn: 'Ventricular Tachycardia', kind: LessonKind.rhythm, icon: Icons.warning_amber_rounded, rhythmIds: ['vt']),
    Lesson(id: 'r_nsvt', title: 'Süreksiz Ventriküler Taşikardi', titleEn: 'Non-Sustained Ventricular Tachycardia', kind: LessonKind.rhythm, icon: Icons.stacked_line_chart_rounded, rhythmIds: ['nsvt'], since: 2),
    Lesson(id: 'r_torsades', title: 'Torsades de Pointes', titleEn: 'Torsades de Pointes', kind: LessonKind.rhythm, icon: Icons.cyclone_rounded, rhythmIds: ['torsades']),
    Lesson(id: 'r_polyVT', title: 'Polimorfik Ventriküler Taşikardi', titleEn: 'Polymorphic Ventricular Tachycardia', kind: LessonKind.rhythm, icon: Icons.waves_rounded, rhythmIds: ['polyVT'], since: 2),
    Lesson(id: 'v_ventrikuler', title: 'Ventriküler Ritimler Sınavı', titleEn: 'Ventricular Quiz', kind: LessonKind.review, icon: Icons.emoji_events_rounded, rhythmIds: ['pvc', 'bigeminy', 'trigeminy', 'idio', 'aivr', 'vt', 'nsvt', 'torsades', 'polyVT'], count: 12),
  ]),
  Unit('Kalp Durması', 'Cardiac Arrest', 'Nabız yokken şeridi nasıl yorumlarsın?', 'The life-saving trio', C.heart, C.heartDark, [
    Lesson(id: 'r_vf', title: 'Ventriküler Fibrilasyon', titleEn: 'Ventricular Fibrillation', kind: LessonKind.rhythm, icon: Icons.electric_bolt_rounded, rhythmIds: ['vf']),
    Lesson(id: 'r_asystole', title: 'Asistoli', titleEn: 'Asystole', kind: LessonKind.rhythm, icon: Icons.horizontal_rule_rounded, rhythmIds: ['asystole']),
    Lesson(id: 'r_pea', title: 'Nabızsız Elektriksel Aktivite', titleEn: 'Pulseless Electrical Activity', kind: LessonKind.rhythm, icon: Icons.monitor_heart_rounded, rhythmIds: ['pea']),
    Lesson(id: 'r_agonal', title: 'Agonal Ritim', titleEn: 'Agonal Rhythm', kind: LessonKind.rhythm, icon: Icons.heart_broken_rounded, rhythmIds: ['agonal'], since: 2),
    Lesson(id: 'v_arrest', title: 'Kalp Durması Sınavı', titleEn: 'Cardiac Arrest Quiz', kind: LessonKind.review, icon: Icons.emoji_events_rounded, rhythmIds: ['vf', 'asystole', 'pea', 'agonal', 'vt', 'torsades'], count: 11),
  ]),
  Unit('AV Bloklar ve Pacemaker', 'AV Blocks & Pacemaker', 'Hangi uyarılar karıncıklara ulaşıyor?', 'When atria and ventricles stop talking', C.teal, C.tealDark, [
    Lesson(id: 'r_av1', title: '1. Derece Atriyoventriküler Blok', titleEn: '1st-Degree Atrioventricular Block', kind: LessonKind.rhythm, icon: Icons.looks_one_rounded, rhythmIds: ['av1']),
    Lesson(id: 'r_mobitz1', title: '2. Derece Atriyoventriküler Blok Mobitz I (Wenckebach)', titleEn: '2nd-Degree Atrioventricular Block Mobitz I (Wenckebach)', kind: LessonKind.rhythm, icon: Icons.trending_up_rounded, rhythmIds: ['mobitz1']),
    Lesson(id: 'r_mobitz2', title: '2. Derece Atriyoventriküler Blok Mobitz II', titleEn: '2nd-Degree Atrioventricular Block Mobitz II', kind: LessonKind.rhythm, icon: Icons.content_cut_rounded, rhythmIds: ['mobitz2']),
    Lesson(id: 'r_av2to1', title: '2:1 Atriyoventriküler Blok', titleEn: '2:1 Atrioventricular Block', kind: LessonKind.rhythm, icon: Icons.looks_two_rounded, rhythmIds: ['av2to1'], since: 2),
    Lesson(id: 'r_av3', title: '3. Derece (Tam) Atriyoventriküler Blok', titleEn: '3rd-Degree (Complete) Atrioventricular Block', kind: LessonKind.rhythm, icon: Icons.link_off_rounded, rhythmIds: ['av3']),
    Lesson(id: 'r_paced', title: 'Kalp Pili Ritmi (Pacemaker Ritmi)', titleEn: 'Paced Rhythm', kind: LessonKind.rhythm, icon: Icons.memory_rounded, rhythmIds: ['paced']),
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
  Lesson(id: 'p_tachy', title: 'Hızlı Ritimler', titleEn: 'Fast Rhythms', kind: LessonKind.practice, icon: Icons.speed_rounded, count: 8, blurb: 'Hızlı ritimleri birbirinden ayır', blurbEn: 'Tachycardias: which is which?', rhythmIds: ['sinTachy', 'svt', 'flutter', 'af', 'mat', 'vt', 'at', 'polyVT']),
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
    this.window,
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
  final double? window;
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
        window: window,
        promptRhythmId: promptRhythmId,
        explanationRhythmId: explanationRhythmId,
        retry: true,
        tag: tag,
      );
  }
}

List<String> get readingStepLabels => [
  t('Hız', 'Rate'),
  t('Düzen', 'Regularity'),
  t('P dalgası', 'P wave'),
  t('PR aralığı', 'PR interval'),
  t('QRS genişliği', 'QRS width'),
];

Question _orderReadingSteps(Random random, {String? rhythmId}) {
  final steps = readingStepLabels;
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

Question _traceReference({required bool findP, String? rhythmId}) => Question(
  kind: QKind.trace,
  prompt: findP
      ? t('Bu normal atımda P dalgasının olduğu bölgeye dokun.',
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
  final seconds = (count * .04).toStringAsFixed(2).replaceAll('.', ',');
  return Question(
    kind: QKind.measure,
    prompt: t('Örnek şeritte iki işaret arasında kaç küçük kare var?',
        'How many small squares are between the two markers on the reference strip?'),
    options: [for (final option in options) '$option'],
    answer: options.indexOf(count),
    markedSquares: count,
    explain: t('İlk sarı çizgide sıfırdan başla. Her boşlukta bir sayı ilerle. İkinci çizgiye kadar {0} küçük kare var. Bu da {0} × 0,04 = $seconds saniye eder.',
        'There are {0} small squares between the markers. At this paper speed, each small square is 0.04 seconds.', [count]),
    tag: rhythmId,
  );
}

// ─────────────────────────── Soru üretici ───────────────────────────

String trStripExplanation(Rhythm rhythm, int seed) {
  if (rhythm.id == 'agonal') return rhythm.tips.first;
  if (rhythm.variants.isEmpty) return lessonText(trRhythmExamples[rhythm.id]!.reading);
  return rhythm.variants[Synth.variantOf(rhythm.id, seed)].note;
}

class QuizBuilder {
  QuizBuilder(this.pool, [Random? r]) : rnd = r ?? Random();
  final List<Rhythm> pool;
  final Random rnd;

  /// Şekil varyantlarıyla çizilebilecek ritimler. Yalnızca varyantları öğretilmiş ritimler buraya girer;
  /// boşsa şeritler her zaman klasik görünümdedir (varyant anlatılmayan diller ve eski kullanıcılar).
  Set<String> varyIds = const {};

  int _seed(Rhythm rhythm) {
    if (rhythm.id == 'mat') {
      // Rastgele kısa kesitlerde tanı için gereken üç P biçimi bir arada olmayabilir.
      const samples = [1, 2, 11, 12, 13];
      return samples[rnd.nextInt(samples.length)];
    }
    return rnd.nextInt(900) + 1;
  }

  /// [r] için şerit tohumu: izin verilmişse rastgele bir varyant, değilse klasik görünüm.
  int _seedFor(Rhythm r) {
    if (r.variants.length > 1 && varyIds.contains(r.id) && Synth.variantCount(r.id) == r.variants.length) {
      // The third example is junctional tachycardia, above the accelerated rhythm range.
      final count = r.id == 'accJunc' ? 2 : r.variants.length;
      return Synth.variantSeed(r.id, rnd.nextInt(count), rnd.nextInt(40));
    }
    return _seed(r);
  }

  List<Rhythm> _others(Rhythm t0, int n, {bool needStrip = false}) {
    final out = <Rhythm>[];
    bool ok(Rhythm r) {
      if (r.id == t0.id || (needStrip && !r.identifiable)) return false;
      // A parent diagnosis and its subtypes can both describe the same strip.
      const groups = [
        {'vt', 'nsvt', 'polyVT', 'torsades'},
        {'pvc', 'bigeminy', 'trigeminy', 'nsvt'},
        {'svt', 'at', 'sinTachy'},
        {'svt', 'flutter'},
        {'svt', 'mat'},
        {'svt', 'af'},
        {'at', 'mat'},
        {'junctional', 'accJunc'},
        {'idio', 'aivr', 'agonal'},
        {'av2to1', 'mobitz1'},
        {'av2to1', 'mobitz2'},
      ];
      return r.identifiable && !groups.any((g) => g.contains(r.id) && (g.contains(t0.id) || out.any((x) => g.contains(x.id))));
    }
    void add(Iterable<Rhythm> src) {
      final l = src.where((r) => ok(r) && !out.contains(r)).toList()..shuffle(rnd);
      for (final r in l) {
        if (out.length < n && ok(r)) out.add(r);
      }
    }

    add(pool.where((r) => t0.similar.contains(r.id)));
    add(pool);
    return out;
  }

  Question nameFromStrip(Rhythm r, {bool poolOnly = false}) {
    final opts = <Rhythm>[r, ..._others(r, 3)]..shuffle(rnd);
    if (opts.length == 1 && !poolOnly) return readingFinding(r, rnd.nextInt(5));
    final seed = _seedFor(r);
    return Question(
      kind: QKind.strip,
      tag: r.id,
      prompt: Lang.i.code == 'tr' && (r.id == 'torsades' || r.id == 'polyVT')
          ? r.id == 'torsades'
              ? 'Atak öncesinde QT uzundu. Bu bilgiyle birlikte şeridi nasıl yorumlarsın?'
              : 'Atak öncesinde QT normaldi. Bu bilgiyle birlikte şeridi nasıl yorumlarsın?'
          : [
              if (r.id == 'torsades' || r.id == 'polyVT') episodeQt(r.id),
              t('Bu şeritte hangi ritmi görüyorsun?', 'Which rhythm does this strip show?'),
            ].join('\n'),
      stripId: r.id,
      seed: seed,
      options: opts.map((x) => x.name).toList(),
      optionRhythmIds: opts.map((x) => x.id).toList(),
      explanationRhythmId: r.id,
      answer: opts.indexOf(r),
      explain: '${r.name}. ${trStripExplanation(r, seed)}',
    );
  }

  Question stripFromName(Rhythm r) {
    final opts = <Rhythm>[r, ..._others(r, 2, needStrip: true)]..shuffle(rnd);
    if (opts.length == 1) return readingFinding(r, rnd.nextInt(5));
    final seeds = opts.map((x) => x.id == r.id ? _seedFor(r) : _seed(x)).toList();
    final answer = opts.indexOf(r);
    return Question(
      kind: QKind.stripPick,
      tag: r.id,
      prompt: t('Hangi şerit bu ritme ait?\n{0}', 'Which strip belongs to {0}?', [r.name]),
      promptRhythmId: r.id,
      explanationRhythmId: r.id,
      options: List.generate(opts.length, (i) => String.fromCharCode(65 + i)),
      answer: answer,
      pickIds: opts.map((x) => x.id).toList(),
      pickSeeds: seeds,
      explain: '${r.name}. ${trStripExplanation(r, seeds[answer])}',
    );
  }

  Question clue(Rhythm r) {
    final opts = <Rhythm>[r, ..._others(r, 3)]..shuffle(rnd);
    if (opts.length == 1) return readingFinding(r, rnd.nextInt(5));
    return Question(
      kind: QKind.text,
      tag: r.id,
      prompt: t('Bu bulgular en çok hangi ritmi düşündürür?', 'Which rhythm is being described?') + '\n\n${r.clue}',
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
      prompt: lessonText(trComparisonPrompts[rhythm.id]!),
      options: const ['A', 'B'],
      answer: pair.indexOf(rhythm),
      pickIds: [for (final entry in pair) entry.id],
      pickSeeds: const [2, 2],
      explanationRhythmId: rhythm.id,
      explain: rhythm.trap,
    );
  }

  // Bulgular ders şeridine ait. Hız alıştırmasında ikinci bir kesit de kullanılır.
  Question readingFinding(Rhythm rhythm, int step) {
    final id = rhythm.id;
    final early = const {'pac', 'pjc', 'pvc', 'bigeminy', 'trigeminy'}.contains(id);
    final absent = id == 'asystole' || id == 'vf';
    final focus = early ? lessonText('Erken atımlarda') : id == 'nsvt' ? lessonText('Hızlı atım dizisinde') : lessonText('Bu şeritte');

    Question ask(String prompt, String right, List<String> wrong, {String? why, double? window, int seed = 2}) {
      final options = [right, ...wrong]..shuffle(rnd);
      return Question(
        kind: rhythm.identifiable ? QKind.strip : QKind.text,
        tag: id,
        stripId: rhythm.identifiable ? id : null,
        window: window,
        seed: seed,
        prompt: prompt,
        options: options,
        answer: options.indexOf(right),
        explain: why ?? trStripSteps(id)[step],
      );
    }

    if (id == 'pea') {
      return switch (step) {
        0 => ask(lessonText('Monitörde dakikada 70 düzenli QRS var ancak nabız alınamıyor. 70/dk hangi değeri gösterir?'),
            lessonText('Ventriküllerin elektriksel uyarılma hızını'), [lessonText('Hissedilen nabız hızını'), lessonText('Solunum hızını')],
            why: lessonText('Her QRS karıncıkların bir kez uyarıldığını gösterir. Bu hastada dakikada 70 elektriksel uyarı var ama elle hissedilen bir nabız yok.')),
        1 => ask(lessonText('Organize ve düzenli bir ritim görüldüğünde dolaşımın geri döndüğünü nasıl doğrularsın?'),
            lessonText('Nabzı kontrol ederim.'), [lessonText('R-R aralıklarını ölçerim.'), lessonText('P dalgalarını sayarım.')], why: rhythm.summary),
        2 => ask(lessonText('Her QRS’den önce P dalgası görülüyor ancak nabız alınamıyor. P dalgası neyi gösterir?'),
            lessonText('Atriyumların elektriksel olarak uyarıldığını'), [lessonText('Ventriküllerin elektriksel olarak uyarıldığını'), lessonText('Ventriküllerin elektriksel olarak toparlandığını')],
            why: lessonText('P dalgası atriyal depolarizasyonu gösterir. Dolaşım ayrıca değerlendirilir.')),
        3 => ask(lessonText('Nabız alınamayan bir hastada PR aralığı 0,16 saniye. Bu ölçüm neyi gösterir?'),
            lessonText('PR aralığının normal sınırlar içinde olduğunu'), [lessonText('PR aralığının uzadığını'), lessonText('PR aralığının kısaldığını')],
            why: lessonText('Normal PR aralığı 0,12–0,20 saniyedir. Bu değerin normal olması etkili dolaşımı kanıtlamaz.')),
        _ => ask(lessonText('Nabızsız elektriksel aktivitede QRS genişliği için hangisi doğrudur?'),
            lessonText('Dar da geniş de olabilir.'), [lessonText('Yalnızca dar olabilir.'), lessonText('Yalnızca geniş olabilir.')],
            why: lessonText('QRS genişliği altta yatan ritme bağlıdır. Tanı için organize elektriksel aktiviteye rağmen nabız alınamaması gerekir.')),
      };
    }

    if (step == 0) {
      if (absent) {
        return ask(lessonText('Bu şeritte ventrikül hızı neden ölçülemiyor?'), lessonText('QRS kompleksleri seçilemiyor.'),
            [lessonText('QRS kompleksleri çok sık geliyor.'), lessonText('QRS kompleksleri çok seyrek geliyor.')]);
      }
      if (const {'av2to1', 'av3', 'mobitz1', 'mobitz2'}.contains(id)) {
        return ask(lessonText('Bu şeritte ventrikül hızı atriyum hızına göre nasıldır?'), lessonText('Daha düşük'),
            [lessonText('Aynı'), lessonText('Daha yüksek')]);
      }
      if (trSixSecondQrs[id] case final exampleCount?) {
        final count = switch (id) { 'af' => 8, 'mat' => 11, _ => exampleCount };
        final wrongCounts = [count - 2, count - 1, count + 1, count + 2]..shuffle(rnd);
        return ask(lessonText('Bu kesit altı saniye sürüyor. QRS’leri sayınca ortalama karıncık hızını yaklaşık kaç atım/dk buluyorsun?'),
            '${count * 10}', [for (final n in wrongCounts.take(2)) '${n * 10}'], window: 6, seed: 1,
            why: lessonText('Bu kesitte {0} QRS var. Bir dakikada on tane altı saniyelik kesit olduğu için {0} × 10 = {1} atım/dk bulursun.', [count, count * 10]));
      }
      final slow = lessonText('60/dk’nın altında'), normal = lessonText('60–100/dk'), fast = lessonText('100/dk’nın üzerinde');
      final rate = switch (id) {
        'sinBrady' || 'junctional' || 'idio' || 'agonal' => slow,
        'nsr' || 'flutter' || 'accJunc' || 'aivr' || 'av1' || 'paced' => normal,
        _ => fast,
      };
      return ask("$focus ${lessonText('ventrikül hızı hangi aralıktadır?')}", rate, [slow, normal, fast]..remove(rate));
    }

    if (step == 1) {
      if (absent) {
        final flat = lessonText('Çizgi neredeyse düz kalıyor.');
        final waves = lessonText('Çizgi düzensiz biçimde dalgalanıyor.');
        return ask(lessonText('Şeridi soldan sağa izle. Çizginin hareketini nasıl tarif edersin?'),
            id == 'vf' ? waves : flat, [id == 'vf' ? flat : waves, lessonText('Aynı dalgalar eşit aralıklarla tekrarlanıyor.')]);
      }
      if (id == 'at') {
        return ask(lessonText('İlk birkaç atımda R tepeleri arasındaki süre nasıl değişiyor?'),
            lessonText('Giderek kısalıyor.'), [lessonText('Giderek uzuyor.'), lessonText('Baştan sona aynı kalıyor.')]);
      }
      if (id == 'agonal') {
        return ask(lessonText('Bu seyrek atımların biçimini nasıl tarif edersin?'),
            lessonText('Geniş ve birbirinden farklı'), [lessonText('Dar ve birbirinin aynı'), lessonText('Geniş ve birbirinin aynı')]);
      }
      if (id == 'torsades') {
        return ask(lessonText('Bu şeritte QRS genliği nasıl değişiyor?'), lessonText('Döngüsel olarak artıp azalıyor.'),
            [lessonText('Baştan sona sabit kalıyor.'), lessonText('Şerit boyunca yalnızca azalıyor.')]);
      }
      final regular = lessonText('Yaklaşık eşit'), irregular = lessonText('Atımdan atıma değişiyor'), none = lessonText('QRS seçilemediği için ölçülemiyor');
      final pattern = switch (id) {
        'sinArr' || 'sinPause' || 'pac' || 'wap' || 'mat' || 'af' || 'pjc' || 'pvc' ||
        'bigeminy' || 'trigeminy' || 'nsvt' || 'polyVT' || 'mobitz1' || 'mobitz2' => irregular,
        _ => regular,
      };
      return ask(lessonText('Şeridi baştan sona izle. QRS’ler arasındaki süreler nasıl?'),
          pattern, [regular, irregular, none]..remove(pattern));
    }

    if (step == 2) {
      if (id == 'mat' || id == 'wap') {
        return ask(lessonText('Bu ritmin tanısı için aynı derivasyonda en az kaç farklı P dalgası biçimi aranır?'), '3',
            ['2', '4']);
      }
      if (id == 'av3' || id == 'mobitz1' || id == 'mobitz2' || id == 'av2to1') {
        final block = lessonText('P dalgalarının yalnızca bir kısmı ventriküllere iletiliyor.');
        final independent = lessonText('P dalgaları ve QRS kompleksleri birbirinden bağımsız.');
        return ask(lessonText('P dalgaları ile QRS kompleksleri arasındaki ilişki nasıldır?'),
            id == 'av3' ? independent : block,
            [id == 'av3' ? block : independent, lessonText('Her P dalgasını ona bağlı bir QRS izliyor.')]);
      }
      final before = lessonText('QRS’nin hemen önünde'), after = lessonText('QRS’nin hemen arkasında, ters yönde'), missing = lessonText('Ayrı bir P dalgası seçilemiyor');
      final p = switch (id) {
        'junctional' || 'pjc' => after,
        'nsr' || 'sinBrady' || 'sinTachy' || 'sinArr' || 'sinPause' || 'pac' ||
        'at' || 'accJunc' || 'av1' => before,
        _ => missing,
      };
      return ask("$focus ${lessonText('P dalgasını nerede görüyorsun?')}", p, [before, after, missing]..remove(p));
    }

    if (step == 3) {
      if (absent) {
        return ask(lessonText('Bu kayıtta PR aralığına neden bir değer veremiyorsun?'),
            lessonText('P dalgasını ve ona bağlı QRS’yi seçemiyorum.'),
            [lessonText('İki R tepesi birbirine çok yakın.'), lessonText('T dalgasının sonu görünmüyor.')]);
      }
      if (id == 'av1' || id == 'nsr' || id == 'accJunc') {
        final short = lessonText('0,12 sn’den kısa'), normal = lessonText('0,12–0,20 sn'), long = lessonText('0,20 sn’den uzun');
        final duration = id == 'av1' ? long : id == 'accJunc' ? short : normal;
        return ask(lessonText('Bu şeritte PR süresi hangi aralıktadır?'), duration, [short, normal, long]..remove(duration), window: 1.6);
      }
      if (id == 'av3') {
        return ask(lessonText('Bu şeritte neden sabit bir PR aralığı yok?'), lessonText('Atriyumlar ve ventriküller bağımsız çalışıyor.'),
            [lessonText('P dalgaları seçilemiyor.'), lessonText('QRS kompleksleri seçilemiyor.')]);
      }
      final fixed = lessonText('Yaklaşık sabit'), variable = lessonText('Atımdan atıma değişiyor'), missing = lessonText('Ölçülebilir bir PR aralığı yok');
      final pr = switch (id) {
        'wap' || 'mat' || 'mobitz1' => variable,
        'sinBrady' || 'sinTachy' || 'sinArr' || 'sinPause' || 'pac' || 'at' || 'mobitz2' || 'av2to1' => fixed,
        _ => missing,
      };
      return ask(id == 'pac' ? lessonText('Sadece erken gelen iki atımı karşılaştır. PR aralıkları nasıl?') : "$focus ${lessonText('PR aralığı nasıl değerlendirilebilir?')}", pr, [fixed, variable, missing]..remove(pr));
    }

    final narrow = lessonText('Dar (0,12 sn’den kısa)'), wide = lessonText('Geniş (0,12 sn veya daha uzun)'), none = lessonText('QRS seçilemiyor');
    final width = switch (id) {
      'asystole' || 'vf' => none,
      'pvc' || 'bigeminy' || 'trigeminy' || 'nsvt' || 'idio' || 'aivr' || 'vt' || 'polyVT' ||
      'torsades' || 'agonal' || 'av3' || 'paced' => wide,
      _ => narrow,
    };
    return ask("$focus ${lessonText('QRS genişliği nasıl değerlendirilir?')}", width, [narrow, wide, none]..remove(width));
  }

  /// Şok türü sorusu, saha sayfasında öğretilen seçenekleri karşılaştırır.
  Question shockKind(Rhythm r) {
    final aSync = t('Asenkron şok (SYNC kapalı)', 'Unsynchronized shock: SYNC off');
    final sync = t('Senkronize kardiyoversiyon (SYNC açık)', 'Synchronized cardioversion: SYNC on');
    final noShock = t('Şok verme, kaliteli CPR uygula ve adrenalin ver', 'Give high-quality CPR and epinephrine without a shock');
    final watch = t('Şok verme, sadece izle', 'Continue monitoring only');
    final cprFirst = t('Şoku erteleyip önce 2 dakika CPR yap', 'Start with two minutes of CPR');
    final kind = r.field!.shock;
    String prompt, correct, explain;
    // VT'de nabza göre cevap değişir; torsades ve polimorfik VT'de nabızsız da kararsız da asenkron.
    final pulseless = kind == 'defib' || ((kind == 'both' || kind == 'poly') && rnd.nextBool());
    switch (kind) {
      case 'cardio':
        prompt = t('Monitörde {0} görülüyor. Taşikardi hastada hipotansiyona ve bilinç bulanıklığına yol açıyor. Nabız var. Şoku nasıl verirsin?',
            'A patient with {0} has a pulse, hypotension and altered consciousness. Which shock mode should you use?', [r.name]);
        correct = sync;
        explain = t(
            'Taşikardi dolaşımı bozuyor ve nabız var. Uygun tedavi senkronize kardiyoversiyon. SYNC açık olmalı ve cihaz şoku R dalgasına denk getirir. SYNC kapalı şok T dalgasına denk gelip ventriküler fibrilasyon tetikleyebilir.',
            'The tachycardia is causing instability and the patient has a pulse. Use synchronized cardioversion. Delivering the shock on the R wave helps avoid triggering ventricular fibrillation during the vulnerable part of the T wave.');
      case 'none':
        prompt = t('Nabzı olmayan hastanın monitöründe {0} görülüyor. Şok verilir mi, hangi müdahale yapılır?',
            'The monitor shows {0} in a patient with no pulse. Should you shock this rhythm?', [r.name]);
        correct = noShock;
        explain = t('Bu ritimde şok verilmez. Kaliteli CPR sürdürülür, adrenalin verilir ve geri döndürülebilir nedenler araştırılır.',
            'This cardiac arrest rhythm is nonshockable. Give high-quality CPR and epinephrine, and look for reversible causes.');
      default:
        if (pulseless) {
          prompt = t('Nabzı olmayan hastanın monitöründe {0} görülüyor. Defibrilatör hazır. Şoku nasıl verirsin?',
              'The monitor shows {0} in a patient with no pulse. Which shock mode should you use?', [r.name]);
          correct = aSync;
          explain = t('Bu ritimde nabız yoksa SYNC kapatılarak defibrilasyon uygulanır. Şoktan hemen sonra 2 dakika CPR yapılır.',
              'Turn SYNC off and defibrillate. Resume CPR immediately and reassess after the two-minute cycle.');
        } else if (r.id == 'vt') {
          prompt = t('Nabzı olan ama tansiyonu düşük ve bilinci bulanık hastada monomorfik ventriküler taşikardi var. Şoku nasıl verirsin?',
              'A patient with monomorphic ventricular tachycardia has a pulse, hypotension and altered consciousness. Which shock mode should you use?');
          correct = sync;
          explain = t('Taşikardi dolaşımı bozuyor ve nabız var. SYNC açılarak senkronize kardiyoversiyon uygulanır. Devam eden polimorfik ventriküler taşikardide değişken QRS şekli güvenilir senkronizasyonu engeller ve asenkron şok gerekir.',
              'Use synchronized cardioversion for unstable monomorphic ventricular tachycardia with a pulse. Sustained polymorphic ventricular tachycardia requires an unsynchronized shock because the changing QRS shape prevents reliable synchronization.');
        } else {
          prompt = t('Monitörde {0} devam ediyor. Hastanın nabzı var ancak kan basıncı düşüyor. Şoku nasıl verirsin?',
              'The patient has a pulse and is unstable. The monitor still shows {0}. Which shock mode should you use?', [r.name]);
          correct = aSync;
          explain = t('Değişken QRS şekli güvenilir senkronizasyonu engeller. Ritim devam ediyorsa nabız olsa bile asenkron şoku geciktirme.',
              'Changing QRS shapes prevent reliable synchronization. While the rhythm is sustained, give an immediate unsynchronized shock even when a pulse is present.');
        }
    }
    final opts = [aSync, sync, kind == 'none' ? noShock : watch,
      kind == 'none' ? lessonText('Yalnızca ritim değişirse CPR’a başla') : cprFirst]..shuffle(rnd);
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
      'agonal' => t('Agonal ritim nabızsızsa nabızsız elektriksel aktivite gibi yönetilir: şok yok, CPR + adrenalin.', 'A pulseless agonal rhythm is managed like pulseless electrical activity: no shock, CPR + epinephrine.'),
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
      options: [t('Evet, defibrilasyon uygula', 'Yes, shock'), t('Hayır, CPR uygula ve adrenalin ver', 'No shock: CPR + epinephrine')],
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
          q = r.identifiable ? stripFromName(r) : readingFinding(r, rnd.nextInt(5));
          break;
        case 2:
          q = clue(r);
          break;
        default:
          q = scenario(r) ?? readingFinding(r, rnd.nextInt(5));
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
      final ids = l.rhythmIds.isEmpty ? kRhythms.map((r) => r.id) : l.rhythmIds;
      final rs = ids.where(learned.contains).map(rhythmById).whereType<Rhythm>().toList();
      if (rs.isEmpty) return const [];
      return (QuizBuilder(rs)..varyIds = _seenVariantIds()).mix(rs, l.count);
  }
}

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

  final other = r.comparison!;
  final compare = identification.indexWhere((page) => page.visual == TeachVisual.compare);
  teach(opening.take(2));
  final example = trRhythmExamples[r.id]!;
  final calculation = trWorkedAnswers[r.id];
  qs.add(_tq(lessonText(example.prompt), lessonText(example.right), [lessonText(example.wrong)],
      lessonText(calculation ?? example.reading),
      strip: r.identifiable && calculation == null && r.id != 'nsvt' ? r.id : null, seed: 2, tag: r.id));
  teach(opening.skip(2));
  if (r.id == 'nsr') qs.add(_orderReadingSteps(b.rnd, rhythmId: r.id));
  final checks = switch (r.id) {
    'pea' => [0, 3, 4],
    'vf' || 'asystole' => [1, 0, 3],
    'mobitz1' || 'mobitz2' || 'av2to1' || 'av3' || 'av1' ||
    'mat' || 'wap' || 'at' || 'accJunc' || 'nsr' => [0, 1, 2, 3],
    _ => [0, 1, 2, 4],
  };
  for (final step in checks.take(2)) {
    qs.add(b.readingFinding(r, step));
  }
  teach(identification.take(compare));
  for (final step in checks.skip(2)) {
    qs.add(b.readingFinding(r, step));
  }
  teach([identification[compare]]);
  qs.add(b.compareFinding(r, other));
  teach(identification.skip(compare + 1));
  final (prompt, right, wrong, why) = _patientExample(r.id);
  qs.add(_tq(lessonText(prompt), lessonText(right), [lessonText(wrong)], lessonText(why), tag: r.id));
  teach(field);
  qs.add(b.scenario(r, always: true) ?? b.clue(r));
  if (r.field!.shock.isNotEmpty) qs.add(b.shockKind(r));
  if (r.identifiable) {
    b.varyIds = {r.id};
    final target = learned.contains(other.id) && other.identifiable && b.rnd.nextBool() ? other : r;
    final diagnosis = b.nameFromStrip(target, poolOnly: true);
    if (diagnosis.options.length > 1) qs.add(diagnosis);
  }
  return LessonPlan(qs, pages, groups, gates);
}

(String, String, String, String) _patientExample(String id) => switch (id) {
    'sinTachy' => (
      'Ateşi yükselen bir hastanın sinüs hızı 115/dk oldu. Bu iki bulgu nasıl ilişkili olabilir?',
      'Ateş, sinüs düğümünün daha sık uyarı çıkarmasına yol açmış olabilir.',
      'Hız 100/dk’yı geçtiğine göre uyarılar başka bir odaktan geliyor.',
      'Ateş sırasında kalp daha hızlı çalışabilir. Hız artarken her QRS’nin önünde aynı biçimde P görmen sinüs kökenini destekler.',
    ),
    'sinPause' => (
      'Hasta dün iki kez gözünün karardığını söylüyor. Gün boyu alınan kayıtta birkaç duraklama var. Hangi iki zamanı karşılaştırırsın?',
      'Göz kararmasının başladığı anla duraklamanın başladığı anı',
      'En uzun duraklamayla en kısa duraklamanın saatini',
      'Bir duraklamanın hastayı nasıl etkilediğini anlamak için şikâyetin saatini kayda işaretle. Belirti ile duraklamanın aynı ana denk gelmesi aralarındaki ilişkiyi destekler.',
    ),
    'junctional' => (
      'Hastanın hızı 46/dk. Her dar QRS’nin arkasında ters bir P var. Sinüs bradikardisiyle ayrımda hangi bilgi daha yararlı?',
      'P’nin QRS’den sonra gelmesi ve ters olması',
      'Hızın 60/dk’nın altında olması',
      'İki ritim de yavaş olabilir. Sinüs uyarısı önce kulakçıkları harekete geçirir. Kavşaktan gelen uyarı önce karıncıklara ulaşırsa P’yi QRS’nin arkasında görebilirsin.',
    ),
    'idio' => (
      'Hastanın bilinci açık. Monitörde dakikada 30 geniş QRS sayıyorsun. Bu yavaş atımların görevi ne olabilir?',
      'Üst merkezlerden uyarı gelmediğinde kalbin atmasını sürdürmek',
      'Her sinüs atımının arasına fazladan bir atım eklemek',
      'Kaçış atımı, beklenen uyarı geciktiğinde ortaya çıkar. Erken atımsa beklediğin zamandan önce gelir. İkisini ayırırken genişliğin yanında zamanlamaya da bak.',
    ),
    'av3' => (
      'Bayılan hastanın kaydında dakikada 76 P ve 34 QRS var. Neden yalnızca 76 sayısını iletmek yanıltıcı olur?',
      '76 kulakçık hızıdır. Karıncıklar dakikada yalnızca 34 kez uyarılıyor.',
      '76 karıncık hızıdır. P’ler yalnızca kaçış atımlarını gösterir.',
      'Tam blokta P sayısı sana karıncık hızını vermez. P’leri ve QRS’leri ayrı sayıp iki hızı da bildir. Dolaşım için ayrıca hastanın nabzına ve tansiyonuna bak.',
    ),
    'sinBrady' => (
      'Ritim yavaşladığı sırada hastanın gözü kararıyor. Bu iki bulgu arasında nasıl bir bağ olabilir?',
      'Beyne giden kan kısa süreliğine azalmış olabilir.',
      'Kalp yavaşladıkça beyne daha çok kan gider.',
      'Her atımda pompalanan kan miktarı aynı kalsa bile atım sayısı azalınca bir dakikada pompalanan kan azalır. Bu da baş dönmesine veya bayılmaya yol açabilir.',
    ),
    'bigeminy' => (
      'Monitörde bir dakikada 80 QRS saydın. Her ikinci atım erken geliyor. Yalnızca bu erken atımları bilekten hissedemiyorsan bir dakikada kaç nabız sayarsın?',
      '40', '80',
      'Her ikilinin yalnızca ilk atımı bilekte hissedilirse nabız sayısı QRS sayısının yarısı çıkar. Erken atımda kalp yeterince dolmadığı için nabız dalgası zayıf kalabilir.',
    ),
    'trigeminy' => (
      'Dokuz QRS’nin her üçüncüsü erken geliyor. Yalnızca erken atımlar bilekten hissedilemiyorsa aynı sürede kaç nabız sayarsın?',
      '6', '3',
      'Her üçlüde iki normal atım ve bir erken atım var. Erken atımlar bilekte hissedilmiyorsa her üçlü için iki nabız sayarsın. Önce kaç üçlü olduğunu bul, sonra bu sayıyı ikiyle çarp.',
    ),
    'pjc' => (
      'Hasta tek bir vuruntu hissediyor. Tam o sırada bir dar QRS erken geliyor, hemen arkasında ters bir P var. Bu atımın erken olduğunu nasıl gösterirsin?',
      'Önceki düzenli aralığı kullanıp beklenen R’nin yerini bulurum.',
      'Yalnızca ters P’nin ne kadar derin olduğuna bakarım.',
      'Bir atımın nereden çıktığı ile ne zaman geldiği ayrı sorular. P’nin yönü kaynağa, önceki R tepeleri arasındaki uzaklık ise sıradaki atımın zamanına dair ipucu verir.',
    ),
    'pvc' => (
      'Hasta kalbinin teklediğini söylüyor. Erken atımın iki yanındaki normal R’lerin arası sekiz büyük kare. Normalde iki R arası dört büyük kareyse bu süre kaç normal aralığa eşit?',
      'İki (8 ÷ 4)', 'Bir (4 ÷ 4)',
      'Erken atımın iki yanındaki normal R’leri başlangıç ve bitiş olarak al. Aradaki toplam süreyi olağan R aralığına böl. İki tam aralık bulursan erken atımdan sonraki bekleme, önceki kısalmayı telafi etmiş demektir.',
    ),
    'pac' => (
      'Hasta “Kalbim bir atım atladı” diyor. Şeritte o sırada erken bir atım görüyorsun. Bu mümkün mü?',
      'Evet, erken atım hastaya bir atım eksikmiş gibi gelebilir.',
      'Hayır, bu hissin oluşması için şeritte bir QRS eksik olmalı.',
      'Hastanın hissettiğiyle şeritte saydığın atımlar bire bir örtüşmeyebilir. Erken atımı bulmak için önceki atımlara bakıp sıradakinin ne zaman gelmesini beklediğini düşün.',
    ),
    'asystole' => (
      'Ekip canlandırmayı sürdürürken bir derivasyonda düz çizgi, diğerinde belirgin QRS’ler görüyorsun. İlk kayıttan ne sonuç çıkarabilirsin?',
      'Tek başına asistoliyi doğrulamıyor. Bağlantıları kontrol etmek gerekir.',
      'Bir derivasyondaki düz çizgi asistoliyi kanıtlıyor.',
      'Aynı kalbin elektriksel etkinliğine farklı açılardan bakıyorsun. Bir kanalda sinyal kaybolduğunda diğer kaydı ve elektrot bağlantılarını kontrol etmek, kayıt sorununu fark etmene yardımcı olur.',
    ),
    'pea' => (
      'Ciddi kan kaybından sonra hasta yanıtsız. Düzenli QRS’ler görülmesine rağmen nabız alınamıyor. Kan kaybı bu tabloyu nasıl açıklayabilir?',
      'Kalbe dönen kan, etkili dolaşım için yetersiz kalmış olabilir.',
      'Kan kaybı olduğunda her QRS mutlaka genişler.',
      'Kalbin her atımda ileri gönderebileceği kan, önce kalbe dönmek zorunda. Ağır kan kaybında elektriksel uyarı sürse bile yeterli kan pompalanamayabilir.',
    ),
    'agonal' => (
      'Hasta yanıtsız, nabız alınamıyor. Arada bir iç çeker gibi soluyor. Bu solukları nasıl yorumlarsın?',
      'Bunlar agonal soluklar olabilir. Normal solunum sayılmaz.',
      'Aralıklı soluklar dolaşımın geri döndüğünü gösterir.',
      'Agonal solunum, aralıklı ve iç çeker gibi görünen soluklardır. Monitörde seyrek kompleksler, hastada da bu soluklar görülebilir. İkisi de etkili dolaşımı kanıtlamaz.',
    ),
    'vf' => (
      'Hasta yanıt vermiyor, normal solumuyor ve nabız alınamıyor. Monitörde hareket görmen neyi değiştirir?',
      'Kalp durması bulguları hâlâ geçerli.',
      'Çizgi hareket ettiğine göre dolaşım sürüyor.',
      'Monitör elektriksel etkinliği gösterir. Çizginin hareket etmesi kalbin kan pompaladığını kanıtlamaz.',
    ),
    'torsades' => (
      'Birkaç gündür kusan bir hastada QT uzamış. Kusma öyküsü bu ritmi araştırırken neden önemli?',
      'Kusmayla potasyum ve magnezyum kaybedilmiş olabilir.',
      'Kusma, QT aralığının yanlış yerden ölçüldüğünü gösterir.',
      'Uzun süren kusma potasyum ve magnezyum kaybına yol açabilir. Bu minerallerin düşüklüğü karıncıkların elektriksel toparlanmasını etkileyebilir ve uzun QT zemininde atak riskini artırabilir.',
    ),
    'polyVT' => (
      'Göğüs ağrısı olan hastada QRS biçimi atımdan atıma değişen hızlı bir ritim başlıyor. Önceki kayıtta QT normal. Hangi olasılığı araştırırsın?',
      'Kalp kasına yeterince kan gitmemesini',
      'Şekil değiştiği için QT’nin mutlaka uzun olduğunu',
      'Kalp kasına yeterince kan gitmemesine iskemi denir. Polimorfik ventriküler taşikardide atak öncesi QT normalse iskemiyi araştırırız. Göğüs ağrısı da bu olasılığı destekler.',
    ),
    'vt' => (
      'Monitörde hızlı, geniş QRS’ler var. Hastanın nabzı olup olmadığını şeritten anlayabilir misin?',
      'Hayır, hastanın nabzını ayrıca kontrol etmek gerekir.',
      'Evet, her QRS bir nabız oluşturur.',
      'Karıncıkların elektriksel olarak uyarıldığını görebilirsin. Her uyarının etkili bir kasılma oluşturup oluşturmadığını şeritten anlayamazsın.',
    ),
    'paced' => (
      'Pil uyarısından sonra bir QRS gördün. Bundan hangi sonucu çıkarabilirsin?',
      'Karıncıklar pil uyarısına elektriksel yanıt vermiş.',
      'Hastanın kan basıncı normal.',
      'Pil uyarısını izleyen QRS, elektriksel yanıtı gösterir. Dolaşımın yeterli olup olmadığını hastada değerlendirirsin.',
    ),
    'av2to1' => (
      'Hastanın şeridinde her iki P’den biri iletiliyor. İletilen atımlarda PR hep aynı. Bu kayıt Mobitz II demek için yeterli mi?',
      'Hayır. Art arda iletilen iki uyarının PR sürelerini karşılaştıramıyorum.',
      'Evet. İletilen atımlarda PR’nin aynı olması yeterli.',
      'Her ikinci uyarı iletilmediğinde art arda iki iletilmiş atım bulamazsın. Bu yüzden PR’nin bir sonraki atımda uzayıp uzamayacağını göremezsin. Gördüğün oranı 2:1 olarak bildir.',
    ),
    'mobitz2' => (
      'Hasta şu an kendini iyi hissediyor. Bazı P dalgalarının ardından QRS gelmemesi yine de önemli mi?',
      'Evet, daha az uyarı iletilirse karıncık hızı düşebilir.',
      'Hayır, P dalgaları düzenliyse karıncık hızı da korunur.',
      'Kulakçıkların hızını P dalgalarından, karıncıkların hızını QRS’lerden okursun. İletilmeyen P sayısı arttıkça aynı sürede daha az QRS görürsün.',
    ),
    'mat' => (
      'Kronik akciğer hastalığı olan birinin nefes darlığı arttığında bu ritim başlıyor. İki bulguyu hangi durum açıklayabilir?',
      'Oksijen düzeyinin düşmesi', 'Her uyarının artık sinüs düğümünden çıkması',
      'Akciğer hastalığı ağırlaştığında kandaki oksijen düzeyi düşebilir. Oksijen yetersizliği birden çok kulakçık odağının uyarı çıkarmasını kolaylaştırabilir.',
    ),
    'at' => (
      'Hasta çarpıntısı başlarken hızın yavaş yavaş arttığını söylüyor. Kayıttaki hangi değişim bu tarife uyar?',
      'R aralıklarının önce kısalıp sonra sabit kalması', 'R aralıklarının giderek uzaması',
      'Atımlar sıklaştıkça aralarında daha az zaman kalır. Başlangıçtaki R aralıklarını karşılaştırarak hastanın tarif ettiği hızlanmayı kayıtta da arayabilirsin.',
    ),
    'af' => (
      'Monitörde bir dakikada 120 QRS var. Aynı anda bilekten 104 nabız sayılıyor. Aradaki fark neyle açıklanabilir?',
      'Bazı atımlar bilekte hissedilemeyecek kadar zayıf olabilir.', 'Bilekteki her nabız iki QRS’ye karşılık gelir.',
      'İki atım birbirine çok yakınsa karıncıkların dolması için daha az zaman kalır. Bazı atımları bilekte hissedemeyebilirsin. Monitördeki hızla elle sayılan nabız arasındaki bu farka nabız açığı denir.',
    ),
    'flutter' => (
      'Hastanın kulakçık hızı 300/dk olarak kaldı. İletim 2:1’den 4:1’e geçti. Çarpıntısı hafifleyen bu hastada karıncık hızı nasıl değişti?',
      '150/dk’dan 75/dk’ya düştü.', '75/dk’dan 150/dk’ya çıktı.',
      'Kulakçık hızını sabit tut. İletim 2:1 iken uyarıların yarısı, 4:1 iken dörtte biri karıncıklara ulaşır. Oran böyle değiştiğinde aynı sürede yarısı kadar QRS sayarsın.',
    ),
    'nsvt' => (
      'Hasta çarpıntı sırasında başının döndüğünü söylüyor. Şimdi ritmi ve tansiyonu normal. Önceki kayıttan hangi bilgiyi korumak önemli?',
      'Hızlı dizinin başladığı ve bittiği anları', 'Sadece şu anki normal ritmin hızını',
      'Kısa bir atak sen hastayı değerlendirene kadar bitebilir. Başlangıç ve bitiş anlarını kaydedersen atağın süresini bulabilir, hastanın şikâyetiyle aynı zamana denk gelip gelmediğini kontrol edebilirsin.',
    ),
    'svt' => (
      'İki hasta da çarpıntı tarif ediyor. Hangisinde dolaşımın bozulduğunu düşündüren daha güçlü bir ipucu var?',
      'Tansiyonu düşen ve bilinci bulanıklaşan hastada',
      'Çarpıntısını daha belirgin hisseden hastada',
      'Çarpıntının ne kadar rahatsız edici olduğu, organlara ne kadar kan gittiğini söylemez. Tansiyon düşüklüğü ve bilinç değişikliği bu yüzden önemli.',
    ),
    'nsr' => (
      'Göğüs ağrısı olan bir hastada normal sinüs ritmi gördün. Ağrıyı nasıl yorumlarsın?',
      'Ağrının nedenini ayrıca araştırmak gerekir.',
      'Ritim normal olduğuna göre kalple ilgili bir sorunu dışlayabilirim.',
      'Ritim şeridi uyarının nereden çıktığını ve nasıl iletildiğini gösterir. Kalp kasına yeterince kan gidip gitmediğini tek başına göstermez.',
    ),
    'sinArr' => (
      'Genç bir hastanın R aralıkları nefes alırken kısalıyor, verirken uzuyor. Bu sırada P’ler aynı kalıyor. Ne değişiyor?',
      'Sinüs düğümünün uyarı gönderme sıklığı',
      'Her atımda uyarının çıktığı yer',
      'Nefes alırken iki sinüs uyarısı arasındaki süre kısalabilir. Uyarı aynı yerden çıktığı için P dalgalarının biçimi korunur.',
    ),
    'av1' => (
      'Altı saniyelik şeritte sekiz P var. PR uzun, ama her P’yi bir QRS izliyor. Kaç uyarı karıncıklara ulaşmış?',
      'Sekizi de', 'Dördü',
      'İletim gecikse bile her P’ye bir QRS karşılık geliyorsa kulakçık ve karıncık hızları aynıdır. Uzun PR tek başına atım kaybı anlamına gelmez.',
    ),
    'mobitz1' => (
      'Baş dönmesi olan hastanın şeridinde PR giderek uzuyor. Bir P’den sonra QRS gelmiyor. O anda ne oldu?',
      'Kulakçık uyarıldı ama o uyarı karıncığa ulaşmadı.',
      'Sinüs düğümü o atımda uyarı göndermedi.',
      'P dalgası kulakçıkların uyarıldığını gösterir. Sorun uyarının karıncığa geçişinde. İletim aksadığında iki karıncık atımı arasındaki süre uzar.',
    ),
    'aivr' => (
      'Kalp krizi geçiren bir hastanın tıkalı damarı açıldı. Hız 75/dk, QRS geniş ve tansiyon normal. Bu ritmin ortaya çıkmasını ne açıklayabilir?',
      'Kalp kasına yeniden kan ulaşması',
      'Kalp hızının 100/dk’yı aşması',
      'Tıkalı bir damar açılıp kan akışı yeniden başladığında karıncıktaki bir odak geçici olarak hızlanabilir. Kan akışının geri gelmesine reperfüzyon denir.',
    ),
    'accJunc' => (
      'Hız 80/dk, QRS dar. Hasta kendini iyi hissediyor. Sinüs ritmiyle kavşak ritmini ayırmak için nereye bakarsın?',
      'P dalgasının yönüne ve QRS’ye göre yerine',
      'Yalnızca bir dakikadaki QRS sayısına',
      'Kalp hızı 80/dk iken her iki ritim de mümkün. Bu örnekte QRS’nin hemen önündeki ters P ve kısa PR, uyarının kavşaktan çıktığını düşündürüyor.',
    ),
    'wap' => (
      'Üç farklı biçimde P görüyorsun. Hastanın hiç çarpıntı hissetmemesi bu bulguyla çelişir mi?',
      'Hayır, bu ritim hiçbir yakınmaya yol açmayabilir.',
      'Evet, hasta bu ritmi mutlaka hisseder.',
      'Hasta bu ritmi fark etmeyebilir. Şeridi okurken gördüğün bulguları, hastayı değerlendirirken de yakınmalarını ve dolaşımını dikkate al.',
    ),
    _ => throw ArgumentError.value(id, 'id', 'Hasta örneği bulunamadı'),
  };

bool _isGuidedIntro(String id) => id == 'c_kalp';

/// Şemadaki ve dokunma alanlarındaki sıra soldan sağa aynıdır.
enum BeatPart { p, pr, qrs, st, t, tp }

extension BeatText on BeatPart {
  String get title => switch (this) {
    BeatPart.p => t('P dalgası', 'P wave'),
    BeatPart.pr => t('PR segmenti', 'PR segment'),
    BeatPart.qrs => t('QRS kompleksi', 'QRS complex'),
    BeatPart.st => t('ST segmenti', 'ST segment'),
    BeatPart.t => t('T dalgası', 'T wave'),
    BeatPart.tp => t('TP segmenti', 'TP segment'),
  };

  String get clue => switch (this) {
    BeatPart.p => t('İlk küçük, yuvarlak dalgayı bul. Kulakçıkların elektrikle uyarılmasına atriyal depolarizasyon diyoruz.', 'Find the first small, rounded wave. It shows atrial depolarization.'),
    BeatPart.pr => t('PR segmenti P’nin bitiminden QRS’e kadar sürer. PR aralığına P dalgası da dahildir.', 'The PR segment runs from the end of P to the start of QRS. The PR interval includes the P wave too.'),
    BeatPart.qrs => t('Karıncıkların uyarılmasına ventriküler depolarizasyon denir. Bu örnekte Q aşağı iner, R yukarı çıkar, S tekrar aşağı iner. Üçü birlikte tek bir karıncık uyarısını gösterir.', 'Watch the ventricles depolarize. Here Q dips, R rises and S dips again.'),
    BeatPart.st => t('Sivri QRS’nin bittiği yere bak. Oradan T dalgasının başladığı yere kadar uzanan bölüme ST segmenti denir.', 'Look at the flat line between the sharp complex and the broad wave.'),
    BeatPart.t => t('QRS’ten sonraki geniş dalgayı bul. Karıncıkların elektriksel olarak toparlanmasına ventriküler repolarizasyon diyoruz.', 'The broad wave after QRS shows ventricular repolarization.'),
    BeatPart.tp => t('T’nin bittiği yerden sonraki P’ye kadar çizgiyi izle. ST segmentinin yukarıda mı aşağıda mı kaldığını anlamak için onu bu düz bölümle karşılaştırabilirsin.', 'The TP segment is the isoelectric baseline on the ECG. Use it to assess elevation or depression of the ST segment.'),
  };

  String get event => switch (this) {
    BeatPart.p => t('Elektrik sinyali kalbin üst odacıklarına (atriyumlara) yayılır. Ardından bu odacıklar kasılıp kanı alt odacıklara iter.', 'The P wave is atrial depolarization: the signal spreads through the atria, they squeeze and top up the ventricles.'),
    BeatPart.pr => t('Sinyal, AV düğümü denen geçiş noktasında yavaşlar. Böylece alt odacıklar kanla dolmak için zaman kazanır.', 'The signal slows at the AV node, giving the ventricles time to fill.'),
    BeatPart.qrs => t('Sinyal alt odacıklara (ventriküllere) yayılır. Ardından bu odacıklar kasılmaya başlar.', 'The impulse spreads through the lower chambers (ventricles). They then begin to contract.'),
    BeatPart.st => t('Elektrik sinyali alt odacıkların kasına yayılmıştır. Bu sırada kasılan odacıklar kanı akciğerlere ve vücuda pompalar.', 'The ventricular muscle is now activated. The ventricles contract, pumping blood to the lungs and the body.'),
    BeatPart.t => t('Alt odacıkların kas hücreleri elektriksel olarak toparlanır. Böylece bir sonraki sinyale hazır hâle gelirler.', 'The ventricular muscle cells recover electrically, ready for the next signal.'),
    BeatPart.tp => t('Bu örnekte T dalgası bittiğinde EKG temel çizgiye döner. Yeni P dalgasına kadar belirgin bir dalga görülmez.', 'Here the ECG returns to baseline at the end of T. No distinct wave appears until the next P.'),
  };

  String get task => switch (this) {
    BeatPart.p => t('Sinyalin üst odacıklara yayıldığını gösteren dalgaya dokun.', 'Tap the wave that shows electrical activation of the upper chambers.'),
    BeatPart.pr => t('Sinyalin AV düğümünde yavaşladığı sıradaki düz bölüme dokun.', 'Tap the flat section where the signal slows at the AV node.'),
    BeatPart.qrs => t('Alt odacıklara yayılan elektrik sinyalini gösteren bölüme dokun.', 'Tap the part that shows the signal spreading through the lower chambers.'),
    BeatPart.st => t('Alt odacıklar kanı pompalarken QRS’ten sonra gelen düz bölümü bul.', 'Find the flat section after QRS while the ventricles pump blood.'),
    BeatPart.t => t('Alt odacıkların elektriksel olarak toparlandığını gösteren dalgaya dokun.', 'Tap the wave that shows electrical recovery of the ventricles.'),
    BeatPart.tp => t('T dalgası bittikten sonra, yeni atımdan önceki düz bölümü bul.', 'Find the flat section after T and before the next beat.'),
  };

  String get feedback => switch (this) {
    BeatPart.p => t('İlk küçük dalga, üst odacıkların elektriksel olarak uyarıldığını gösterir.', 'P wave: electrical activation of the atria (atrial depolarization).'),
    BeatPart.pr => t('PR segmenti P’nin sonunda başlar. PR aralığı ise P’nin başından QRS’in başına kadar ölçülür.', 'The PR segment starts at the end of P. Measure the PR interval from the start of P to the start of QRS.'),
    BeatPart.qrs => t('Bu örnekteki sivri bölümün tamamı QRS’tir. Yüksek tepeye R denir.', 'In this example the tallest sharp peak is the R wave, part of the QRS complex.'),
    BeatPart.st => t('ST segmenti QRS’in bittiği yerde başlar ve T dalgasına kadar sürer.', 'The ST segment extends from the end of QRS to the start of T.'),
    BeatPart.t => t('T dalgası alt odacıkların bir sonraki sinyale hazırlandığını gösterir.', 'T wave: the ventricles recharging (ventricular repolarization).'),
    BeatPart.tp => t('TP segmentinin ardından yeni bir P dalgasıyla döngü tekrar başlar.', 'After the TP segment, a new P wave starts the next cycle.'),
  };
  String get label => this == BeatPart.pr && Lang.i.code == 'de' ? 'PQ' : name.toUpperCase();

  TeachPage get page => TeachPage(title, [event], lead: clue, beatPart: this,
      details: this == BeatPart.qrs ? [_conceptBase('c_dalga')[1]] : const []);
  Question get question => Question(
    kind: QKind.trace,
    prompt: task,
    options: [for (final part in BeatPart.values) part.title],
    answer: index,
    explain: feedback,
  );
}

LessonPlan? conceptPlan(Lesson lesson) {
  if (lesson.kind != LessonKind.concept) return null;
  if (lesson.guidedIntro) {
    final pages = conceptPages(lesson.id);
    final heart = conceptQuestions(lesson.id);
    final waves = conceptQuestions('c_dalga');
    // Circulation, conduction, P–PR–QRS, recovery, then a complete strip.
    final blocks = [
      (2, [
        heart.first,
        _tq(lessonText('Akciğerlerde oksijen alan kan kalbe döndü. Vücuda gitmeden önce hangi iki odacıktan geçecek?'),
            lessonText('Sol kulakçık → Sol karıncık'), [lessonText('Sağ kulakçık → Sağ karıncık'), lessonText('Sol karıncık → Sol kulakçık')],
            lessonText('Kanı önce kulakçık karşılar, sonra karıncık pompalar. Sağ taraf kanı akciğerlere göndermişti. Akciğerlerden dönen kanı ise sol taraf vücuda gönderir.')),
      ]),
      (2, [
        ...heart.skip(2).take(2),
        _tq(lessonText('Uyarı AV düğümünden geçerken yavaşlıyor. Bu kısa gecikme ne işe yarıyor?'),
            lessonText('Karıncıkların kanla dolmasına zaman tanıyor.'), [lessonText('Kulakçıkların yeni bir uyarı başlatmasını sağlıyor.')],
            lessonText('Önce kulakçıklar kasılıp kanı karıncıklara gönderir. Uyarı karıncıklara biraz gecikerek ulaşınca karıncıklar dolduktan sonra kasılır.')),
        _tq(lessonText('Bir kalp hücresi uyarıldıktan sonra yeniden uyarılmaya hazırlanıyor. Bu toparlanmaya ne diyoruz?'),
            lessonText('Repolarizasyon'), [lessonText('Depolarizasyon')],
            lessonText('Uyarılma depolarizasyon, ardından gelen elektriksel toparlanma repolarizasyondur. Birazdan ikisini de şeritte göreceksin.')),
        _tq(lessonText('Monitörde düzenli elektrik sinyalleri görüyorsun. Kalbin kan pompaladığından emin olmak için neyi kontrol edersin?'),
            lessonText('Hastanın nabzını'), [lessonText('Çizginin ne kadar yükseldiğini')],
            lessonText('EKG elektrik sinyallerini kaydeder. Her sinyalin kanı ileri itecek kadar güçlü bir kasılmaya yol açtığını şeritten anlayamazsın.')),
      ]),
      (3, [
        heart[4],
        _tq(lessonText('P dalgası yeni başladı. Uyarı şu anda nereye yayılıyor?'),
            lessonText('Kulakçıklara'), [lessonText('Karıncıklara')],
            lessonText('P, kulakçıkların elektriksel olarak uyarıldığını gösterir. Karıncıklar uyarıldığında QRS’yi göreceksin.')),
        heart[8], heart[5],
        _tq(lessonText('QRS’nin içindeki Q, R ve S’yi ayrı ayrı gördün. Kaç karıncık uyarısı sayarsın?'),
            lessonText('Bir'), [lessonText('İki'), lessonText('Üç')],
            lessonText('Çizgi yön değiştirse de Q, R ve S aynı uyarının parçaları. Birlikte tek bir QRS oluştururlar.')),
        waves[3],
      ]),
      (3, [heart[7], heart[6], waves[2], heart[9]]),
      (1, [_traceReference(findP: true), heart.last]),
    ];
    final questions = <Question>[];
    final gates = <int>[];
    for (final (_, checks) in blocks) {
      gates.add(questions.length);
      questions.addAll(checks);
    }
    return LessonPlan(questions, pages, [for (final block in blocks) block.$1], gates);
  }
  final rawPages = conceptPages(lesson.id);
  final random = Random();
  if (lesson.id == 'c_kagit') {
    final checks = conceptQuestions(lesson.id);
    return LessonPlan([
      ...checks.take(2),
      _tq(lessonText('Bir arkadaşın yüksek bir dalganın daha uzun sürdüğünü söylüyor. Süreyi karşılaştırmak için neyi ölçersin?'),
          lessonText('Başlangıçla bitiş arasındaki yatay kareleri'), [lessonText('Taban çizgisinden tepeye kadar olan dikey kareleri')],
          lessonText('Parmağını soldan sağa götürürken zaman ilerler. Çok yüksek bir dalga yatayda tek kareye sığabilir ve alçak bir dalgadan daha kısa sürebilir.')),
      _countReferenceSquares(random),
      checks[3],
      _tq(lessonText('Bir arkadaşın PR ölçerken P dalgasının bittiği yerden başladı. Neyi ölçmüş oldu?'),
          lessonText('PR segmentini'), [lessonText('PR aralığını'), lessonText('QRS süresini')],
          lessonText('P’nin sonundan QRS’nin başına kadar olan bölüm PR segmentidir. PR aralığını ölçerken P dalgasını da sayman gerekir.')),
      ...checks.skip(4),
      _tq(lessonText('QRS’nin başladığı yerden saymaya başladın ama T dalgası bitene kadar devam ettin. Hangi aralığı ölçtün?'),
          lessonText('QT aralığını'), [lessonText('PR aralığını'), lessonText('Yalnızca QRS süresini')],
          lessonText('Başlangıç noktası QRS ile aynı. Fark, nerede durduğun. QRS bitince durursan uyarılma süresini, T’nin sonuna kadar gidersen toparlanmayı da içeren QT’yi ölçersin.')),
      _tq(lessonText('Başka bir kayıtta kâğıt hızı 50 mm/sn. Bu kayıtta dört küçük kare kaplayan QRS kaç saniye sürüyor?'),
          lessonText('0,08 saniye'), [lessonText('0,16 saniye'), lessonText('0,32 saniye')],
          lessonText('Bu kayıtta bir saniyeye 50 küçük kare sığıyor. Bir kare 1 ÷ 50 = 0,02 saniye, dört kare 4 × 0,02 = 0,08 saniye.')),
      _tq(lessonText('25 mm/sn hızda PR de QRS de tam üç küçük kare sürüyor. Nasıl yorumlarsın?'),
          lessonText('PR normal, QRS geniş.'), [lessonText('İkisi de normal.'), lessonText('PR uzun, QRS dar.')],
          lessonText('3 × 0,04 = 0,12 saniye. PR için normal aralığın alt sınırındasın. QRS içinse tam bu değerde genişlik sınırına ulaştın.')),
    ], rawPages, [2, 1, 1], [0, 4, 9]);
  }
  if (lesson.id == 'c_okuma') {
    final checks = conceptQuestions(lesson.id);
    return LessonPlan([
      _orderReadingSteps(random),
      checks[3], checks[4],
      ...checks.skip(1).take(2),
      checks[5],
      _tq(lessonText('Bu şerit altı saniyelik. QRS’leri sayıp ortalama hızı bulabilir misin?'),
          lessonText('90/dk'), [lessonText('54/dk'), lessonText('150/dk')],
          lessonText('Şeritte dokuz QRS var. Altı saniyeden bir dakikaya geçmek için 10 ile çarp. 9 × 10 = 90/dk. Aralıklar değiştiği için bu bir tahmin.'), strip: 'af', seed: 2, window: 6),
      checks[6],
      _tq(lessonText('Altı saniyede on P ve beş QRS saydın. Kulakçıklarla karıncıkların hızları nasıl?'),
          lessonText('Kulakçıklar 100/dk, karıncıklar 50/dk'), [lessonText('Kulakçıklar 50/dk, karıncıklar 100/dk'), lessonText('İkisi de 100/dk')],
          lessonText('İki ayrı sayım yap. P’ler kulakçıklara ait, dolayısıyla 10 × 10 = 100/dk. QRS’ler karıncıklara ait, yani 5 × 10 = 50/dk.')),
      ...checks.skip(7),
      _tq(lessonText('Şeridi baştan sona oku. Hangi yorum gördüklerinle uyuşuyor?'),
          lessonText('Ritim düzenli, hız 60/dk’nın altında. Her QRS’den önce benzer bir P var.'),
          [lessonText('Ritim düzenli, hız 100/dk’nın üzerinde. Her QRS’den önce benzer bir P var.'),
           lessonText('Hız 60/dk’nın altında. Ritim düzensiz ve P dalgaları seçilmiyor.')],
          lessonText('R tepelerinin arasında yaklaşık yedi büyük kare var. 300 ÷ 7 yaklaşık 43 eder. Aralıklar birbirine eşit. Her dar QRS’nin önünde küçük bir P var ve PR değişmiyor.'),
          strip: 'sinBrady', seed: 2),
      _tq(lessonText('Hız 75/dk ve QRS dar. Normal sinüs ritmi diyebilmek için hangi bilgi hâlâ eksik?'),
          lessonText('Ritmin düzeni, P dalgaları ve PR aralığı'), [lessonText('Yalnızca R dalgasının yüksekliği'), lessonText('Yalnızca şeritteki atım sayısı')],
          lessonText('Hız ve genişlik beş adımdan yalnızca ikisi. R aralıklarını karşılaştır, her QRS’den önce benzer bir P ara ve PR’yi ölç.')),
    ], rawPages, [2, 1, 1, 1, 2], [0, 3, 7, 9, 11]);
  }
  final questions = [...conceptQuestions(lesson.id), _traceReference(findP: true)];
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
  final reading = lessonText(trRhythmExamples[r.id]!.reading);
  final a = <TeachPage>[
    TeachPage(r.name, [reading], titleRhythmId: r.id, visual: TeachVisual.strip, stripId: r.id, seeds: const [2], lead: rhythmLessonHook(r.id)),
    TeachPage(t('Ritmi tanı', 'Meet the rhythm'), [r.summary], image: _unitArt(r)),
    TeachPage(
      t('5 adımda oku', 'Read the rhythm in five steps'),
      const [],
      lead: r.id == 'pea'
          ? lessonText('Bu hastada nabız alınamıyor. Aşağıdaki ölçümler sadece bu örneğin elektriksel etkinliğini anlatıyor.')
          : '',
      steps: trStripSteps(r.id),
      visual: TeachVisual.strip,
      stripId: r.id,
      seeds: const [2],
    ),
    // Ritmin neden böyle göründüğü: ezberletmek yerine mekanizmayı anlat.
    if (deep != null) TeachPage(t('Nasıl oluşur?', 'How does it happen?'), deep.how,
        lead: deep.remember, leadTitle: t('Aklında tut', 'Remember'), recall: true, image: lessonArt('conduction')),
  ];
  final bPages = <TeachPage>[
    TeachPage(t('Ayırt etme ipuçları', 'Recognition tips'), r.tips,
        visual: TeachVisual.strip,
        stripId: r.id, seeds: const [2]),
  ];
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
  if (r.comparison != null) {
    bPages.add(TeachPage(t('Şeritleri karşılaştır', 'Compare the strips'), [r.trap], visual: TeachVisual.compare, stripId: r.id));
  }
  if (deep != null) {
    bPages.add(TeachPage(deep.causesTitle, deep.causes, image: _causesArt(r.id)));
    bPages.add(TeachPage(t('Hastada ne görürsün?', 'What might you see in the patient?'), deep.patient,
        lead: lessonText(_patientExample(r.id).$4), image: _patientArt(r.id)));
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
        stripId: r.id,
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
    this.beatPart,
    this.markedSquares = 0,
    this.details = const [],
  });
  final String title;
  final String? titleRhythmId;
  final List<String> points;
  final List<String> steps;
  final List<String> footnotes;
  final TeachVisual visual;
  final BeatPart? beatPart;
  final int markedSquares;
  final List<TeachPage> details;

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
            t('Şimdi bir sonraki atıma geç. Q, R ve S aynı kompleksin parçaları. Atımları sayarken bu üç parçayı bir kez say.',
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
            t('EKG, yani elektrokardiyogram, cildine yapıştırılan küçük algılayıcılarla kalbin elektriksel etkinliğini kaydeder. Bu algılayıcılara elektrot denir.',
              'The ECG records electrical activity. Check mechanical contraction separately.'),
            t('Aynı atımı farklı açılardan izleyebilirsin. Her bir bakış açısına derivasyon denir. Şeridin köşesindeki II, hangi açıdan baktığını gösterir.',
              'Organized electrical activity can be present without a palpable pulse. This is called pulseless electrical activity.'),
            t('Düzenli bir çizgi görsen bile kanın dolaştığından emin olamazsın. Bunun için hastanın nabzını da kontrol etmen gerekir.',
              'Assess the patient and their pulse before and after interpreting the monitor.'),
          ],
        ),
      ];
    case 'c_kagit':
      return [
        TeachPage(
          t('Aynı süre, iki farklı ölçüm', 'Measure on the strip'),
          [
            t('Diyelim ki bir şeritte hem PR aralığı hem de QRS dört küçük kare sürüyor. İkisine de normal diyebilir misin?',
                'Count the small squares between the start and end points of the interval.'),
            t('Kâğıt hızı 25 mm/sn ise her küçük kare 0,04 sn sürer. 3 kare 0,12 sn, 5 kare 0,20 sn eder.',
                'At 25 mm/s each small square is 0.04 s. Three squares are 0.12 s and five are 0.20 s.'),
            t('PR için 4 × 0,04 = 0,16 saniye buldun. Üç ile beş kare arasında kaldığın için bu süre normal.',
                'Four small squares give a PR interval of 4 × 0.04 = 0.16 s, within the usual 0.12–0.20 s range.'),
            t('QRS de 0,16 saniye sürdü. Bu kez üç karelik sınırı geçtin. Aynı süreye rağmen QRS geniş.',
                'Four small squares give a QRS duration of 0.16 s, which is wide (0.12 s or more).'),
            t('Kâğıt hızı iki katına çıkarsa aynı sürede iki kat fazla kare geçer. 50 mm/sn hızda bir küçük kare 0,02 saniyedir. Dört kare bu kez 0,08 saniye sürer.',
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
            t('1. İki R tepesi arasında yaklaşık dört büyük kare var. 300 ÷ 4 = 75 atım/dk.',
                '1. Rate. There are about four large squares between R waves. Read 300, 150, 100, 75. The rate is about 75 bpm.'),
            t('2. Düzen: R-R aralıkları eşit, ritim düzenli.', '2. Regularity. The R-R intervals are equal, so the rhythm is regular.'),
            t('3. P dalgası: her QRS’den önce geliyor ve hep aynı şekilde.', '3. P wave. A P wave of the same shape precedes each QRS.'),
            t('4. PR aralığı: 3-5 küçük kare arasında, yani 0,12-0,20 sn: normal.', '4. PR interval. It spans three to five small squares, or 0.12–0.20 s.'),
            t('5. QRS’nin başından sonuna kadar üç küçük kareden az yer var. QRS dar.', '5. QRS width. The complexes are sharp and narrow.'),
            t('Bu bulgular birlikte normal sinüs ritmini destekliyor. Yalnızca hızı bilseydin P ile QRS arasındaki ilişkiyi kaçırırdın.', 'Together, the five observations point to normal sinus rhythm.'),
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
            t('İki şeritte de hız 75/dk ve QRS dar olabilir. Birinde her QRS’den önce aynı P’yi görürken diğerinde P’leri seçemeyebilirsin.', 'Work through the steps. Check the P waves even when the QRS is narrow.'),
            t('Şeridin bir kısmına bakıp bırakma: bazı ritimlerde düzensizlik şeridin sadece bir yerinde ortaya çıkar.',
                'Review the whole strip. Some rhythms show an irregularity only in part of the recording.'),
            t('Şeritten elektriksel etkinliği okuyabilirsin. Dolaşımı değerlendirmek için hastaya da bakman gerekir.', 'Start with the patient. Then interpret the electrical activity on the monitor.'),
          ],
        ),
      ];
  }
  return const [];
}

List<TeachPage> _conceptBase(String id) {
  switch (id) {
    case 'c_kalp':
      final waves = _conceptBase('c_dalga');
      final extra = _conceptExtra('c_dalga');
      return [
        TeachPage(t('Kalbin dört odacığı', 'The four chambers of the heart'), [
          t('Üstteki iki kulakçığa atriyum, alttaki iki karıncığa ventrikül denir.', 'The heart has four chambers: two atria on top and two ventricles below.'),
        ], lead: t('Kalbe önden bakıyorsun. Kişinin sağı senin solunda. Bir numaraya dokun ve odacığın görevini gör.', 'You are facing the heart, so the patient’s right is on your left. Tap a number to explore a chamber.'), image: 'assets/images/lesson/heart_ekg_1.jpg'),
        TeachPage(t('Kanın izlediği yol', 'The path of blood'), [
          t('Bir damla kanı vücuttan başlayarak takip et. Kan, akciğerlerde oksijen alıp vücuda geri döner.', 'Follow a drop of blood from the body to the lungs, where it picks up oxygen, and back.'),
        ], steps: [t('Vücut', 'Body'), t('Sağ kulakçık', 'Right atrium'), t('Sağ karıncık', 'Right ventricle'), t('Akciğerler', 'Lungs'), t('Sol kulakçık', 'Left atrium'), t('Sol karıncık', 'Left ventricle'), t('Yeniden vücut', 'To the body')], rows: [
          t('Oksijeni azalan kan kalbe döner.', 'Oxygen-poor blood returns to the heart.'),
          t('Vücuttan gelen kanı alır.', 'Receives blood from the body and passes it to the right ventricle.'),
          t('Kanı akciğerlere pompalar.', 'Pumps blood to the lungs to pick up oxygen.'),
          t('Kan burada oksijen alır.', 'Blood picks up oxygen here.'),
          t('Akciğerlerden gelen kanı alır.', 'Receives blood from the lungs and passes it to the left ventricle.'),
          t('Kanı vücuda pompalar.', 'Pumps oxygen-rich blood to the body.'),
          t('Kan dokulara oksijen verir. Döngü başa döner.', 'Blood delivers oxygen to the tissues. The cycle repeats.'),
        ], lead: t('Sağ karıncık kanı akciğerlere, sol karıncık vücuda gönderir.', 'The right ventricle pumps blood to the lungs and the left ventricle pumps it to the body.')),
        TeachPage(t('Atımı başlatan sinyal', 'The signal that starts a heartbeat'), [
          t('Kanın izlediği yolu gördün. Peki kulakçıklar ve karıncıklar ne zaman kasılacaklarını nasıl biliyor? Bu kez kanı değil, kasılmayı başlatan uyarıyı takip edelim.', 'Follow the electrical signal. The labels mark two nodes in different parts of the right atrium.'),
          t('Sağ kulakçığın üst kısmında sinüs düğümünü bul. Şemada burayı SA düğümü olarak görüyorsun. Uyarı buradan çıkıp iki kulakçığa yayılır. Atımları sinüs düğümü başlattığında buna sinüs ritmi diyoruz.', 'In sinus rhythm the impulse starts at the sinus node high in the right atrium and spreads through both atria.'),
          t('Şimdi AV işaretine bak. Uyarı burada, yani atriyoventriküler düğümde yavaşlar. Bu kısa gecikme karıncıkların kanla dolmasına zaman tanır.', 'The impulse slows at the AV node low in the right atrium near the wall between the atria. This gives the ventricles time to fill.'),
        ], details: [waves.last], rows: [t('Sinyal başlar', 'The signal starts'), t('Sinyal yavaşlar', 'The signal slows')], lead: t('Sarı yolu izle. Uyarı AV düğümünden sonra His demetine, oradan sağ ve sol dallara, ardından Purkinje liflerine geçerek karıncıklara yayılır.', 'From the AV node the signal follows the yellow branches to both ventricles.'), image: 'assets/images/lesson/heart_ekg_2.jpg'),
        TeachPage(t('Kalpten çizgiye', 'From heart to tracing'), [
          t('Bileğinde hissettiğin nabız, kalbin kanı pompalamasıyla oluşur. EKG’de gördüğün çizgi ise kasılmayı başlatan elektriksel uyarıyı ve ardından gelen toparlanmayı gösterir.', 'The ECG records the heart’s electrical signals. A signal activates the muscle before it contracts.'),
          t('Kalp kası hücresi önce elektriksel olarak uyarılır. Buna depolarizasyon denir. Ardından yeni bir uyarıya hazır hâle gelir. Bu toparlanmanın adı da repolarizasyon.', 'The signal activating the muscle is called depolarization. The muscle recharging is called repolarization.'),
        ], details: [extra.last], lead: t('Soldan sağa oku. Çizginin kıvrıldığı yerlere dalga, iki dalga arasındaki bölüme segment denir. Dalgaların arasında çizgi düzleştiğinde kalp kasılmayı sürdürebilir.', 'Read from left to right. Deflections are waves. The line between waves is a segment. The heart keeps working along the flat sections.')),
        for (final part in BeatPart.values) part.page,
        TeachPage(t('Bir atımı birlikte okuyalım', 'Let’s read one heartbeat'), [
          t('Önce sivri QRS’yi bul. Solunda P, sağında T var. Şimdi bir sonraki atıma geç. Q, R ve S birlikte tek bir kompleks oluşturur. Atımları sayarken her QRS’yi bir kez say.', 'Find the sharp QRS first. P is on its left, T on its right. Trace the flat sections between them.'),
        ], details: [waves.first, extra.first], lead: t('Her bölümün adını ve kalpte ne olduğunu görmek için şeride dokun. Hazır olduğunda sorulara geç. Bu derste yanlış cevap kalp götürmez.', 'Tap the strip to see what each part means. Start the questions when ready. Mistakes cost no hearts in this lesson.'), recall: true),
      ];
    case 'c_dalga':
      return [
        TeachPage(
          t('Bir atımın hikâyesi', 'The story of one beat'),
          [
            t('Elektrik önce atriyumları, sonra ventrikülleri harekete geçirir.', 'The electrical signal first activates the atria, then the ventricles.'),
            t('P dalgası: atriyumların elektriksel aktivasyonu (atriyal depolarizasyon).', 'P wave: electrical activation of the atria (atrial depolarization).'),
            t('QRS kompleksi: ventriküllerin elektriksel aktivasyonu (ventriküler depolarizasyon).', 'QRS complex: electrical activation of the ventricles (ventricular depolarization).'),
            t('T dalgası karıncıkların elektriksel olarak toparlandığını gösterir. Buna ventriküler repolarizasyon denir.', 'T wave: the ventricles recharging (ventricular repolarization).'),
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
            t('Uyarı sağ kulakçıktaki sinüs düğümünden çıkar ve iki kulakçığa yayılır.', 'The impulse is born in the SA node and spreads through the atria: the P wave.'),
            t('Kulakçıklar kasılıp kanı karıncıklara iterken uyarı AV düğümünde yavaşlar.', 'It pauses briefly in the AV node: the short flat line between the P wave and the QRS is this pause.'),
            t('Uyarı buradan His demeti ve dalları üzerinden Purkinje liflerine ulaşır. Bu lifler uyarıyı karıncık kasına hızla dağıtır.', 'It travels down the bundle of His, the bundle branches and the Purkinje fibers to the ventricles: the QRS complex.'),
            t('Sinüs düğümünden zamanında uyarı gelmezse başka bir merkez atımı başlatabilir. Buna kaçış atımı diyoruz. Örneğin AV kavşağı bu işi üstlendiğinde genellikle dakikada 40–60 atımlık bir kaçış ritmi oluşur.', 'If the upper pacemaker goes silent, a lower one takes over (an escape rhythm). The lower it is, the slower it fires:'),
          ],
          rows: [
            t('Sinüs düğümü|60-100/dk', 'SA node (normal pacemaker)|60-100 bpm'),
            t('AV kavşağı|40-60/dk', 'AV node / junction|40-60 bpm'),
            t('Ventriküller|20-40/dk', 'Ventricles|20-40 bpm'),
          ],
        ),
      ];
    // 2. ders: kâğıt. Dalgalar artık biliniyor, aralıklar kare cinsinden anlatılabilir.
    case 'c_kagit':
      return [
        TeachPage(
          t('Süreyi nasıl ölçersin?', 'The ECG paper is a map'),
          image: lessonArt('calipers'),
          [
            t('Parmağını soldan sağa kaydırdığında zaman ilerler. Yukarı doğru çıktığında ise sinyalin yüksekliğini, yani voltajı ölçersin.', 'Time runs from left to right, electrical strength (voltage) goes up and down. The heart draws its path across this map.'),
            t('Yan yana iki kalın çizgi arasına bak. Arada beş küçük kare var. Bu beşinin toplamı bir büyük kare.', 'Small squares come in groups of 5. A square with thick edges is a large square: 5 small = 1 large.'),
            t('Önce kâğıt hızını kontrol et. 25 mm/sn demek, bir saniyede 25 küçük kare, yani beş büyük kare ilerlemek demek.', 'The paper normally runs at 25 mm/s. No need to memorize it, the time of each square is ready on the next page.'),
          ],
          visual: TeachVisual.paper,
        ),
        TeachPage(
          t('Karelerin süresi', 'How long each square lasts'),

          markedSquares: 4,
          [
            lessonText('Soldaki sarı çizgiden başlayıp sağdakine kadar ilerle. İki çizgi arasına kaç küçük kare sığıyor?'),
            lessonText('Arada dört kare var. Beş saydıysan çizgileri saymış olabilirsin. Süreyi bulmak için aradaki boşlukları sayıyoruz.'),
            lessonText('Bir küçük kare 1 ÷ 25 = 0,04 saniye. İşaretlediğimiz bölüm 4 × 0,04 = 0,16 saniye sürüyor. Bir kare daha ilerlesen bir büyük kareyi tamamlardın. 5 × 0,04 = 0,20 saniye.'),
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
            t('PR aralığını ölçerken P’nin başından QRS’nin başına kadar say. P’nin bittiği yerden başlarsan yalnızca PR segmentini ölçersin. Erişkinde normal PR aralığı 0,12–0,20 saniye, yani 25 mm/sn hızda 3–5 küçük karedir.', 'PR interval: from the start of the P wave to the start of the QRS. Normal is 0.12-0.20 s (3-5 small squares).'),
            t('QRS’nin ilk sapmasından bittiği yere kadar yatayda say. Üç küçük kareden azsa QRS dardır. Tepe ne kadar yüksek olursa olsun süreyi yataydan ölç.', 'QRS duration: normally shorter than 0.12 s (less than 3 small squares). This is called a narrow QRS.'),
            t('Tam üç küçük kare 0,12 saniye eder. Bu sınırda ve üzerinde QRS geniştir. Aynı süre PR için normal aralığın alt sınırıdır.', 'A QRS of 0.12 s or more is wide: it suggests a ventricular origin or a conduction problem.'),
            t('T dalgasının sonuna kadar sayarsan farklı bir süre ölçersin. QRS’nin başından T’nin sonuna kadar geçen süreye QT aralığı denir. QT’yi yorumlarken kalp hızını da hesaba katarız.',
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
            t('1. Hız. Bir dakikada kaç QRS bekliyorsun?', '1. Rate'),
            t('2. Düzen. Bir R tepesinden diğerine kadar geçen süre hep aynı mı?', '2. Regularity (is the rhythm regular?)'),
            t('3. P dalgası. Her QRS’nin önünde benzer bir P var mı? Her P’yi bir QRS izliyor mu?', '3. P wave'),
            t('4. PR aralığı. P’nin başlangıcından QRS’nin başlangıcına kadar kaç küçük kare var? Bu sayı değişiyor mu?', '4. PR interval'),
            t('5. QRS genişliği. QRS’nin kendisi kaç küçük kare sürüyor?', '5. QRS width'),
            t('Birazdan aynı şeridi bu beş soruyla okuyacağız. İlk işin yan yana iki R tepesi bulmak.', 'If you always keep the same order, you will never miss a clue.'),
          ],
        ),
        TeachPage(
          t('Kalp hızı: 300 kuralı', 'Heart rate: the 300 rule'),
          image: lessonArt('gauge'),
          [
            lessonText('Önce birkaç R tepesinin arasını karşılaştır. Aralıklar birbirine yakınsa ve kâğıt hızı 25 mm/sn ise 300 kuralını kullanabilirsin.'),
            lessonText('Bir saniyede beş büyük kare ilerliyorsun. Bir dakikada 5 × 60 = 300 kare eder. Burada iki R tepesi arasında yaklaşık dört büyük kare var. Dakikada 300 ÷ 4 = 75 atım bekleriz.'),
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
            t('Dinlenen bir erişkinde dakikada 60–100 atım olağan aralıktır. 60’ın altına bradikardi, 100’ün üstüne taşikardi diyoruz.', 'A rate below 60 is called bradycardia, 60-100 is normal, and above 100 is called tachycardia.'),
            t('İki R tepesi arasındaki uzaklığı bir kâğıdın kenarına işaretle. Kâğıdı bir sonraki tepeye kaydır. İşaretler her seferinde tepelerle örtüşüyorsa ritim düzenli.', 'If the R-R intervals are equal, the rhythm is regular.'),
            t('R-R aralıkları belirgin ölçüde değişiyorsa ritim düzensizdir. Değişimler belirli bir örüntü izlemiyorsa ritim tamamen düzensizdir.', 'If the intervals differ, it is irregular. If there is no pattern at all, it is called irregularly irregular.'),
            t('Alttaki şerit altı saniye, yani 30 büyük kare. Soldan sağa sayınca sekiz QRS bulacaksın. Bir dakikada on tane altı saniye var. Ortalama hız yaklaşık 8 × 10 = 80/dk. Tek bir kısa aralığı seçseydin hız gereğinden yüksek çıkardı.', 'Irregular rhythm is even easier: count the QRS complexes in a 6-second strip and add a zero. 8 QRS → 80 bpm.'),
          ],
          visual: TeachVisual.both,
        ),
        TeachPage(
          t('P dalgası, PR ve QRS', 'P wave, PR and QRS'),
          image: lessonArt('look'),
          [
            t('Önce her QRS’nin soluna bakıp P’yi ara. Sonra şeridi bir de P’leri izleyerek oku. Arkasından QRS gelmeyen bir P var mı?', 'Is there a P wave? Does it come before every QRS?'),
            t('Her QRS’nin önünde ona ait bir P görebiliyorsan PR’yi ölç. Süre 0,20 saniyeyi aşıyorsa uyarı karıncıklara gecikerek ulaşıyor. İlişkili bir P bulamıyorsan PR’ye bir değer verme.', 'If the PR is longer than 0.20 s, AV conduction is slowed.'),
            t('QRS 0,12 sn’den kısaysa dar, 0,12 sn ve üstüyse geniştir.', 'A QRS shorter than 0.12 s is narrow, 0.12 s or more is wide.'),
            t('P’leri ve QRS’leri ayrı ayrı da say. Altı saniyede sekiz P ve dört QRS varsa kulakçık hızı yaklaşık 80/dk, karıncık hızı 40/dk’dır.', 'The answers to these five steps give you the name of the rhythm.'),
          ],
        ),
        TeachPage(
          t('Önce hasta, sonra monitör', 'Patient first, then the monitor'),
          image: lessonArt('patientFirst'),
          [
            t('Monitörde ne görürsen gör, önce hastaya bak: bilinç, solunum, nabız.', 'Whatever the monitor shows, look at the patient first: consciousness, breathing, pulse.'),
            t('Hasta yanıtsızsa, normal solumuyorsa ve nabız alınamıyorsa kalp durması söz konusudur. Kalp masajı ve solunuma desteği içeren canlandırma uygulamalarına CPR denir.', 'No pulse means cardiac arrest; the rhythm only decides which path you take.'),
            t('Nabız varsa organlara yeterli kan gidip gitmediğini değerlendir. Dolaşımı yeterli olan hastaya stabil, dolaşımı bozulan hastaya kararsız ya da instabil denir.', 'If there is a pulse, ask: is the patient stable or unstable?'),
            t('Düşük tansiyon (hipotansiyon), bilinç bulanıklığı, soğuk ve terli cilt önemli uyarılardır. Kalp kasına yeterli kan gitmediğinde ortaya çıkan göğüs ağrısı (iskemik ağrı) ve akut kalp yetersizliği de bu gruba girer.',
                'Signs of instability: hypotension, altered consciousness, signs of shock (cold, pale, sweaty skin), ischemic chest pain, acute heart failure.'),
            t('Örneğin tansiyonu 75/40 mmHg olan ve bilinci bulanıklaşan bir hastada dolaşım bozulmuş olabilir. Monitörde düzenli bir ritim görmen bu bulguları geçersiz kılmaz.', 'The same rhythm can mean "watch and wait" in a stable patient and "act now" in an unstable one.'),
          ],
        ),
      ];
  }
  return const [];
}

final Random _r = Random();

Question _tq(String prompt, String right, List<String> wrong, String explain, {String? strip, int seed = 3, String? tag, double? window}) {
  final all = <String>[right, ...wrong]..shuffle(_r);
  return Question(
    kind: strip == null ? QKind.text : QKind.strip,
    tag: tag,
    prompt: prompt,
    stripId: strip,
    window: window,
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
      return [
        _tq(t('Kalbin alttaki odacıklarından her birine ne denir?', 'What are the two lower chambers called?'), t('Ventrikül', 'Ventricles'), [t('Atriyum', 'Atria')],
            t('Atriyumlar üstte kanı karşılar. Alttaki ventriküller kanı kalpten dışarı pompalar.', 'The upper chambers, the atria, receive blood. The lower chambers, the ventricles, pump it out.')),
        _tq(t('Sağ karıncıktan çıkan kan önce nereye gider?', 'Where does the right ventricle send blood?'), t('Akciğerlere', 'To the lungs'), [t('Vücut dokularına', 'To the body')],
            t('Vücuda kanı sol karıncık gönderir. Sağ karıncık ise kanı oksijen alması için akciğerlere yollar.', 'The right ventricle pumps blood to the lungs and the left ventricle pumps it to the body.')),
        _tq(t('Normal sinüs ritminde elektrik sinyali nerede başlar?', 'Where does the electrical impulse start in normal sinus rhythm?'), t('SA düğümünde', 'SA node'), [t('AV düğümünde', 'AV node')],
            t('AV düğümü gelen sinyali yavaşlatır. Sinyali başlatan, sağ kulakçıktaki SA düğümüdür.', 'The AV node slows the signal. The SA node in the right atrium starts it.')),
        _tq(t('EKG neyi kaydeder?', 'What does an ECG record?'), t('Kalbin elektrik sinyallerini', 'The heart’s electrical activity'), [t('Kalbin pompaladığı kan miktarını', 'The volume of blood pumped')],
            t('EKG pompalanan kan miktarını ölçmez. Çizgi, kasılmayı başlatan elektrik etkinliğini ve toparlanmayı gösterir.', 'The ECG records electrical activation and recovery, not the amount of blood pumped.')),
        for (final part in [BeatPart.p, BeatPart.qrs, BeatPart.t, BeatPart.st, BeatPart.pr, BeatPart.tp])
          part.question,
        _tq(t('Bu şeritte kaç QRS kompleksi var?', 'How many QRS complexes can you see on this strip?'),
            '3', ['2', '4'], t('Her QRS kompleksini bir kez say. Bu örnekte üç ayrı R tepesi, dolayısıyla üç QRS kompleksi var.', 'Count each sharp group once. Q, R and S belong together. Three R peaks mark three QRS complexes here.'),
            strip: 'nsr', seed: 5),
      ];
    case 'c_dalga':
      return [
        _tq(t('P dalgası neyi temsil eder?', 'What does the P wave represent?'), t('Atriyal depolarizasyon', 'Atrial depolarization'),
            [t('Ventriküler depolarizasyon', 'Ventricular depolarization'), t('Ventriküler repolarizasyon', 'Ventricular repolarization'), t('Atriyal repolarizasyon', 'The signal spreading to the ventricles')],
            t('P dalgası oluşurken uyarı iki kulakçığa yayılır. “Atriyal” kulakçıklarla ilgili, “depolarizasyon” ise elektriksel uyarılma demek.', 'P: the two atria being electrically activated.')),
        _tq(t('QRS kompleksi neyi temsil eder?', 'What does the QRS complex represent?'), t('Ventriküler depolarizasyon', 'Ventricular depolarization'),
            [t('Atriyal depolarizasyon', 'Atrial depolarization'), t('Ventriküler repolarizasyon', 'Ventricular repolarization'), t('Atriyal repolarizasyon', 'Atrial repolarization')],
            t('P sırasında kulakçıklar uyarılmıştı. QRS sırasında sıra karıncıklarda. Karıncıkların uyarılmasına ventriküler depolarizasyon diyoruz.', 'QRS: the ventricles being activated rapidly.')),
        _tq(t('T dalgası neyi temsil eder?', 'What does the T wave represent?'), t('Ventriküler repolarizasyon', 'Ventricular repolarization'),
            [t('Atriyal depolarizasyon', 'Atrial depolarization'), t('Ventriküler depolarizasyon', 'Ventricular depolarization'), t('Atriyal repolarizasyon', 'Atrial repolarization')],
            t('T dalgası, ventrikül kası hücrelerinin elektriksel olarak toparlanmasını gösterir.', 'T: the ventricles recharging.')),
        _tq(t('QRS içindeki ilk pozitif (yukarı) sapma hangisidir?', 'Which is the first positive (upward) deflection in the QRS?'), t('R dalgası', 'R wave'),
            [t('Q dalgası', 'Q wave'), t('S dalgası', 'S wave'), t('P dalgası', 'P wave')],
            t('R ilk pozitif sapmadır. R’den önceki negatif sapmaya Q, R’den sonrakine S denir.', 'Q: first negative deflection. R: first positive deflection. S: negative deflection after the R.')),
        _tq(t('Normalde kalp ritmini hangi yapı başlatır?', 'What is the heart’s normal pacemaker?'), t('Sinüs düğümü', 'SA node'),
            [t('AV düğümü', 'AV node'), t('Purkinje lifleri', 'Purkinje fibers'), t('His demeti', 'Bundle of His')],
            t('Erişkinde sinüs düğümü istirahatte normalde dakikada 60–100 uyarı üretir.', 'The impulse is normally born in the SA node, which fires at 60-100 bpm.')),
        _tq(t('Uyarı kalpte hangi yolu izler?', 'Which path does the impulse take through the heart?'), t('Sinüs düğümü → AV düğümü → His → Purkinje', 'SA node → AV node → His → Purkinje'),
            [t('AV düğümü → sinüs düğümü → Purkinje → His', 'AV node → SA node → Purkinje → His'), t('Purkinje → His → AV düğümü → sinüs düğümü', 'Purkinje → His → AV node → SA node')],
            t('Uyarı sinüs düğümünde doğar, AV düğümünde kısa bir süre bekler, sonra His demeti ve Purkinje lifleriyle ventriküllere iner.',
                'The impulse is born in the SA node, pauses briefly in the AV node, then travels down the bundle of His and the Purkinje fibers to the ventricles.')),
        _tq(t('Erişkinde kavşak kaçış ritminin tipik hız aralığı nedir?', 'If the SA node goes silent, at about what rate does an AV node / junctional escape rhythm fire?'), t('40-60/dk', '40-60 bpm'),
            [lessonText('70–90/dk'), lessonText('20–35/dk'), t('150-250/dk', '150-250 bpm')],
            t('Aşağı indikçe hız düşer: sinüs düğümü 60-100, kavşak 40-60, ventriküller 20-40.', 'The lower the pacemaker, the slower: SA node 60-100, junction 40-60, ventricles 20-40.')),
      ];
    case 'c_kagit':
      return [
        _tq(t('Kâğıt hızı 25 mm/sn ise yatayda bir küçük kare kaç saniyeyi gösterir?', 'On the ECG paper, how many seconds is 1 small square on the horizontal axis?'), t('0,04 sn', '0.04 s'),
            [t('0,20 sn', '0.20 s'), t('0,10 sn', '0.10 s'), t('1 sn', '1 s')], t('Bir saniye 25 küçük kareye denk geliyor. Tek karenin süresi 1 ÷ 25 = 0,04 saniye. 0,20 saniye bulduysan bir büyük kareyi hesapladın.', 'At the standard speed, 1 small square is 0.04 seconds.')),
        _tq(t('Kâğıt hızı 25 mm/sn ise yatayda bir büyük kare kaç saniyeyi gösterir?', 'How many seconds is 1 large square (5 small squares)?'), t('0,20 sn', '0.20 s'),
            [t('0,04 sn', '0.04 s'), t('0,40 sn', '0.40 s'), t('1 sn', '1 s')], t('5 × 0,04 = 0,20 sn. 5 büyük kare tam 1 saniye eder.', '5 × 0.04 = 0.20 s. 5 large squares make exactly 1 second.')),
        _tq(t('Kâğıt hızı 25 mm/sn ise yatayda beş büyük kare kaç saniyeyi gösterir?', 'How long are 5 large squares?'), t('1 sn', '1 s'),
            [t('0,20 sn', '0.20 s'), t('0,40 sn', '0.40 s'), t('0,04 sn', '0.04 s')], t('Bir büyük kare 0,20 saniyedir. Beş büyük kare 1 saniye eder.', 'Third line of the table: 5 large squares are exactly 1 second.')),
        _tq(t('Erişkinlerde normal PR aralığı kaç saniyedir?', 'What is the normal PR interval?'), t('0,12–0,20 sn', '0.12-0.20 s (3-5 small squares)'),
            [t('0,04-0,08 sn', '0.04-0.08 s'), lessonText('0,24–0,32 sn'), lessonText('0,36–0,44 sn')],
            t('PR normalde 3-5 küçük karedir: 0,12-0,20 sn.', 'The PR is normally 3-5 small squares: 0.12-0.20 s.')),
        _tq(t('Bu şeritte QRS süresi hangi aralıktadır?', 'How is the QRS on this strip?'), t('Dar (0,12 sn’den kısa)', 'Narrow (shorter than 0.12 s)'),
            [t('Geniş (0,12 sn veya daha uzun)', 'Wide (0.12 s or more)')], t('R’nin hemen solundaki küçük çukurdan sağdaki çukurun sonuna kadar yatayda say. Üç küçük kare dolmadan QRS bitiyor.', 'The QRS is thin and sharp: narrow. It travels the normal pathway.'),
            strip: 'nsr', seed: 7, window: 1.6),
        _pick(t('Hangi şeritte QRS geniş?', 'Which strip has a wide QRS?'), 'idio', ['nsr', 'sinBrady'],
            t('25 mm/sn hızda geniş QRS yatayda en az üç küçük kareyi kaplar.', 'A wide QRS looks thick and broad. On the other strips the QRS is thin and sharp.')),
      ];
    case 'c_okuma':
      return [
        _tq(t('Bu derste öğretilen beş adımlı ritim değerlendirmesinin sırası hangisidir?', 'What is the correct order in 5-step rhythm reading?'), t('Hız → Düzen → P → PR → QRS', 'Rate, regularity, P, PR, QRS'),
            [t('QRS → PR → P → Düzen → Hız', 'QRS, PR, P, regularity, rate'), t('P → QRS → Hız → Düzen → PR', 'P, QRS, rate, regularity, PR'), t('Düzen → PR → QRS → Hız → P', 'Regularity, PR, QRS, rate, P')],
            t('Sıra: hız, düzen, P dalgası, PR aralığı, QRS genişliği.', 'The order: rate, regularity, P wave, PR interval, QRS width.')),
        _pick(t('Hangi şeritte kalp hızı 100/dk’nın üzerindedir?', 'Which strip shows tachycardia (a fast heart)?'), 'sinTachy', ['nsr', 'sinBrady'],
            t('25 mm/sn hızda düzenli bir ritimde R-R aralığı üç büyük kareden kısaysa hız 100/dk’nın üzerindedir.', 'In tachycardia the R waves are crowded together: the rate is above 100.')),
        _pick(t('Hangi şeritte kalp hızı 60/dk’nın altındadır?', 'Which strip shows bradycardia (a slow heart)?'), 'sinBrady', ['nsr', 'sinTachy'],
            t('25 mm/sn hızda düzenli bir ritimde R-R aralığı beş büyük kareden uzunsa hız 60/dk’nın altındadır.', 'In bradycardia the R waves are far apart: the rate is below 60.')),
        _tq(t('Bu şeritte ardışık iki R dalgası arasında yaklaşık kaç büyük kare var?', 'About how many large squares are between two consecutive R waves on this strip?'), '4',
            ['2', '6', '8'], lessonText('İlk R tepesini başlangıç kabul et. Sonraki R’ye kadar çizgileri değil, aralarındaki boşlukları say. Yaklaşık dört büyük kare var.'),
            strip: 'nsr', seed: 5),
        _tq(t('Kâğıt hızı 25 mm/sn ve R-R aralığı dört büyük kare ise kalp hızı kaçtır?', 'R-R is 4 large squares. Read it off the list: heart rate?'), t('75/dk', '75 bpm'),
            [t('40/dk', '40 bpm'), t('110/dk', '110 bpm'), t('160/dk', '160 bpm')], lessonText('Bu düzenli ritimde kalp hızını bulmak için 300’ü büyük kare sayısına böleriz. 300 ÷ 4 = 75/dk.'),
            strip: 'nsr', seed: 5),
        _pick(t('Hangi şeritte R-R aralıkları belirli bir örüntü olmadan değişiyor?', 'Which strip is irregularly irregular (random R-R intervals)?'), 'af', ['nsr', 'sinTachy'],
            t('Aralıklar tamamen rastgele, hiçbir örüntü yok. Diğer şeritlerde R dalgaları düzenli.', 'The intervals are completely random, with no pattern. In the other strips the R waves are regular.')),
        _tq(t('Erişkin bir hastada 0,26 saniyelik PR aralığı nasıl değerlendirilir?', 'The PR interval is 0.26 s. What do you say about this PR?'), t('Normalden uzun', 'Longer than normal'),
            [t('Normal', 'Normal'), t('Normalden kısa', 'Shorter than normal'), t('Ölçülemez', 'Cannot be measured')],
            t('PR 0,20 sn’den uzunsa AV iletim yavaşlamıştır.', 'If the PR is longer than 0.20 s, AV conduction is slowed.')),
        _tq(lessonText('Hangi hastada dolaşımın bozulmuş olabileceğini düşündüren iki bulgu bir arada?'), lessonText('Tansiyonu 75/40 mmHg olan ve bilinci bulanıklaşan hastada'),
            [lessonText('Tansiyonu normal olan ve soruları yanıtlayan hastada'), lessonText('Nabzı 80/dk olan ve rahat soluyan hastada'), lessonText('Ritmi düzenli olan ve elleri sıcak olan hastada')],
            t('Dolaşım bozulduğunda tansiyon düşebilir, hastanın bilinci bulanıklaşabilir. Tek başına kalp hızı, organlara yeterli kan gidip gitmediğini göstermez.', 'Instability: hypotension, altered consciousness, signs of shock, ischemic chest pain, acute heart failure.')),
        _tq(t('Monitörde ani bir ritim değişikliği gördüğünde öncelikle ne yaparsın?', 'You see a rhythm on the monitor. What do you do first?'), t('Hastanın bilincini, solunumunu ve nabzını değerlendiririm', 'Look at the patient: consciousness, breathing, pulse'),
            [t('Ritmi tanımlarım', 'Name the rhythm'), t('PR aralığını ölçerim', 'Measure the PR interval'), t('Kâğıt hızını kontrol ederim', 'Check the paper speed')],
            t('Önce hasta, sonra monitör. Nabız yoksa kalp durmasıdır.', 'Patient first, then the monitor. No pulse means cardiac arrest.')),
      ];
  }
  return const [];
}
