import 'dart:math';
import 'package:flutter/material.dart';
import 'l10n.dart';
import 'rhythms.dart';
import 'state.dart';
import 'theme.dart';

// ─────────────────────────── Ders yapısı ───────────────────────────

enum LessonKind { concept, rhythm, review, practice, finalExam }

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
  });
  final String id, title, titleEn, blurb, blurbEn;
  final LessonKind kind;
  final IconData icon;
  final List<String> rhythmIds;
  final int count;

  String get name => t(title, titleEn);
  String get desc => t(blurb, blurbEn);
}

class Unit {
  const Unit(this.title, this.titleEn, this.subtitle, this.subtitleEn, this.color, this.dark, this.lessons);
  final String title, titleEn, subtitle, subtitleEn;
  final Color color, dark;
  final List<Lesson> lessons;

  String get name => t(title, titleEn);
  String get sub => t(subtitle, subtitleEn);
}

const kUnits = <Unit>[
  Unit('Temeller', 'The Basics', 'Kağıt, dalgalar, ritim okuma', 'Paper, waves, reading a rhythm', C.grape, C.grapeDark, [
    // Sıra önemli: önce dalgaların adı (P, QRS, R...), sonra kağıt ve aralıklar, en son hız ve 5 adımlı okuma.
    // Hiçbir ders, henüz öğretilmemiş bir şeyi (ör. R dalgası) sormaz.
    Lesson(id: 'c_dalga', title: 'Bir Atımın Dalgaları', titleEn: 'The Waves of a Beat', kind: LessonKind.concept, icon: Icons.show_chart_rounded, blurb: 'P, QRS, T ve kalbin elektrik yolu', blurbEn: 'P, QRS, T and the heart’s wiring'),
    Lesson(id: 'c_kagit', title: 'EKG Kağıdı', titleEn: 'The ECG Paper', kind: LessonKind.concept, icon: Icons.grid_on_rounded, blurb: 'Kareler, süre ve aralıklar', blurbEn: 'Squares, time and intervals'),
    Lesson(id: 'c_okuma', title: '5 Adımlı Okuma', titleEn: '5-Step Reading', kind: LessonKind.concept, icon: Icons.checklist_rounded, blurb: 'Hız, düzen, P, PR, QRS', blurbEn: 'Rate, rhythm, P, PR, QRS'),
  ]),
  Unit('Sinüs Ritimleri', 'Sinus Rhythms', 'Her şeyin başladığı yer', 'Where everything starts', C.mint, C.mintDark, [
    Lesson(id: 'r_nsr', title: 'Normal Sinüs', titleEn: 'Normal Sinus', kind: LessonKind.rhythm, icon: Icons.favorite_rounded, rhythmIds: ['nsr']),
    Lesson(id: 'r_sinBrady', title: 'Sinüs Bradikardisi', titleEn: 'Sinus Bradycardia', kind: LessonKind.rhythm, icon: Icons.slow_motion_video_rounded, rhythmIds: ['sinBrady']),
    Lesson(id: 'r_sinTachy', title: 'Sinüs Taşikardisi', titleEn: 'Sinus Tachycardia', kind: LessonKind.rhythm, icon: Icons.bolt_rounded, rhythmIds: ['sinTachy']),
    Lesson(id: 'r_sinArr', title: 'Sinüs Aritmisi', titleEn: 'Sinus Arrhythmia', kind: LessonKind.rhythm, icon: Icons.air_rounded, rhythmIds: ['sinArr']),
    Lesson(id: 'v_sinus', title: 'Sinüs Sınavı', titleEn: 'Sinus Quiz', kind: LessonKind.review, icon: Icons.emoji_events_rounded, rhythmIds: ['nsr', 'sinBrady', 'sinTachy', 'sinArr'], count: 8),
  ]),
  Unit('Atriyal Ritimler', 'Atrial Rhythms', 'Düzensizliğin başladığı yer', 'Where the irregularity begins', C.sky, C.skyDark, [
    Lesson(id: 'r_pac', title: 'PAC', titleEn: 'PAC', kind: LessonKind.rhythm, icon: Icons.flash_on_rounded, rhythmIds: ['pac']),
    Lesson(id: 'r_mat', title: 'MAT', titleEn: 'MAT', kind: LessonKind.rhythm, icon: Icons.shuffle_rounded, rhythmIds: ['mat']),
    Lesson(id: 'r_af', title: 'Atriyal Fibrilasyon', titleEn: 'Atrial Fibrillation', kind: LessonKind.rhythm, icon: Icons.grain_rounded, rhythmIds: ['af']),
    Lesson(id: 'r_flutter', title: 'Atriyal Flutter', titleEn: 'Atrial Flutter', kind: LessonKind.rhythm, icon: Icons.signal_cellular_alt_rounded, rhythmIds: ['flutter']),
    Lesson(id: 'v_atriyal', title: 'Atriyal Sınav', titleEn: 'Atrial Quiz', kind: LessonKind.review, icon: Icons.emoji_events_rounded, rhythmIds: ['pac', 'mat', 'af', 'flutter', 'sinArr'], count: 9),
  ]),
  Unit('Nodal Ritimler', 'Nodal Rhythms', 'AV nod ve çevresi', 'The AV node and around it', C.sun, C.sunDark, [
    Lesson(id: 'r_svt', title: 'SVT', titleEn: 'SVT', kind: LessonKind.rhythm, icon: Icons.speed_rounded, rhythmIds: ['svt']),
    Lesson(id: 'r_junctional', title: 'Junctional Ritim', titleEn: 'Junctional Rhythm', kind: LessonKind.rhythm, icon: Icons.hub_rounded, rhythmIds: ['junctional']),
    Lesson(id: 'v_nodal', title: 'Nodal Sınav', titleEn: 'Nodal Quiz', kind: LessonKind.review, icon: Icons.emoji_events_rounded, rhythmIds: ['svt', 'junctional', 'sinTachy', 'flutter'], count: 8),
  ]),
  Unit('Ventriküler Ritimler', 'Ventricular Rhythms', 'Geniş QRS bölgesi', 'The wide QRS zone', C.orange, C.orangeDark, [
    Lesson(id: 'r_pvc', title: 'PVC', titleEn: 'PVC', kind: LessonKind.rhythm, icon: Icons.priority_high_rounded, rhythmIds: ['pvc']),
    Lesson(id: 'r_bigeminy', title: 'Ventriküler Bigemini', titleEn: 'Ventricular Bigeminy', kind: LessonKind.rhythm, icon: Icons.swap_horiz_rounded, rhythmIds: ['bigeminy']),
    Lesson(id: 'r_idio', title: 'İdyoventriküler', titleEn: 'Idioventricular', kind: LessonKind.rhythm, icon: Icons.hourglass_bottom_rounded, rhythmIds: ['idio']),
    Lesson(id: 'r_vt', title: 'Ventriküler Taşikardi', titleEn: 'Ventricular Tachycardia', kind: LessonKind.rhythm, icon: Icons.warning_amber_rounded, rhythmIds: ['vt']),
    Lesson(id: 'r_torsades', title: 'Torsades de Pointes', titleEn: 'Torsades de Pointes', kind: LessonKind.rhythm, icon: Icons.cyclone_rounded, rhythmIds: ['torsades']),
    Lesson(id: 'v_ventrikuler', title: 'Ventriküler Sınav', titleEn: 'Ventricular Quiz', kind: LessonKind.review, icon: Icons.emoji_events_rounded, rhythmIds: ['pvc', 'bigeminy', 'idio', 'vt', 'torsades'], count: 10),
  ]),
  Unit('Kalp Durması', 'Cardiac Arrest', 'Hayat kurtaran üçlü', 'The life-saving trio', C.heart, C.heartDark, [
    Lesson(id: 'r_vf', title: 'Ventriküler Fibrilasyon', titleEn: 'Ventricular Fibrillation', kind: LessonKind.rhythm, icon: Icons.electric_bolt_rounded, rhythmIds: ['vf']),
    Lesson(id: 'r_asystole', title: 'Asistoli', titleEn: 'Asystole', kind: LessonKind.rhythm, icon: Icons.horizontal_rule_rounded, rhythmIds: ['asystole']),
    Lesson(id: 'r_pea', title: 'PEA', titleEn: 'PEA', kind: LessonKind.rhythm, icon: Icons.monitor_heart_rounded, rhythmIds: ['pea']),
    Lesson(id: 'v_arrest', title: 'Kalp Durması Sınavı', titleEn: 'Cardiac Arrest Quiz', kind: LessonKind.review, icon: Icons.emoji_events_rounded, rhythmIds: ['vf', 'asystole', 'pea', 'vt', 'torsades'], count: 10),
  ]),
  Unit('AV Bloklar ve Pacemaker', 'AV Blocks & Pacemaker', 'Atriyum ile ventrikül küs', 'When atria and ventricles stop talking', C.teal, C.tealDark, [
    Lesson(id: 'r_av1', title: '1. Derece AV Blok', titleEn: '1st-Degree AV Block', kind: LessonKind.rhythm, icon: Icons.looks_one_rounded, rhythmIds: ['av1']),
    Lesson(id: 'r_mobitz1', title: 'Mobitz 1 (Wenckebach)', titleEn: 'Mobitz I (Wenckebach)', kind: LessonKind.rhythm, icon: Icons.trending_up_rounded, rhythmIds: ['mobitz1']),
    Lesson(id: 'r_mobitz2', title: 'Mobitz 2', titleEn: 'Mobitz II', kind: LessonKind.rhythm, icon: Icons.content_cut_rounded, rhythmIds: ['mobitz2']),
    Lesson(id: 'r_av3', title: 'Tam AV Blok', titleEn: 'Complete AV Block', kind: LessonKind.rhythm, icon: Icons.link_off_rounded, rhythmIds: ['av3']),
    Lesson(id: 'r_paced', title: 'Pacemaker Ritmi', titleEn: 'Paced Rhythm', kind: LessonKind.rhythm, icon: Icons.memory_rounded, rhythmIds: ['paced']),
    Lesson(id: 'v_blok', title: 'Blok Sınavı', titleEn: 'Block Quiz', kind: LessonKind.review, icon: Icons.emoji_events_rounded, rhythmIds: ['av1', 'mobitz1', 'mobitz2', 'av3', 'paced'], count: 10),
  ]),
  Unit('Usta Sınavı', 'Master Exam', 'Hepsi bir arada', 'Everything in one', C.grape, C.grapeDark, [
    Lesson(id: 'final', title: 'Büyük Final', titleEn: 'Grand Finale', kind: LessonKind.finalExam, icon: Icons.workspace_premium_rounded, count: 14, blurb: 'Tüm ritimlerden karışık sorular', blurbEn: 'Mixed questions from every rhythm'),
  ]),
];

/// Alıştırma turları. Yalnızca öğrenilmiş ritimlerden soru sorulur.
const kPractice = <Lesson>[
  Lesson(id: 'p_mix', title: 'Her Şeyden Biraz', titleEn: 'A Bit of Everything', kind: LessonKind.practice, icon: Icons.casino_rounded, count: 10, blurb: 'Öğrendiğin tüm ritimlerden karışık 10 soru', blurbEn: '10 mixed questions from every rhythm you have learned'),
  Lesson(id: 'p_arrest', title: 'Kalp Durması Turu', titleEn: 'Cardiac Arrest Round', kind: LessonKind.practice, icon: Icons.electric_bolt_rounded, count: 8, blurb: 'VF, VT, asistoli, PEA ve torsades', blurbEn: 'VF, VT, asystole, PEA and torsades', rhythmIds: ['vf', 'vt', 'asystole', 'pea', 'torsades']),
  Lesson(id: 'p_tachy', title: 'Hızlı Ritimler', titleEn: 'Fast Rhythms', kind: LessonKind.practice, icon: Icons.speed_rounded, count: 8, blurb: 'Taşikardiler: kim hangisi?', blurbEn: 'Tachycardias: which is which?', rhythmIds: ['sinTachy', 'svt', 'flutter', 'af', 'mat', 'vt']),
  Lesson(id: 'p_slow', title: 'Yavaş Ritimler ve Bloklar', titleEn: 'Slow Rhythms & Blocks', kind: LessonKind.practice, icon: Icons.slow_motion_video_rounded, count: 8, blurb: 'Bradikardi ve AV bloklar', blurbEn: 'Bradycardia and AV blocks', rhythmIds: ['sinBrady', 'junctional', 'idio', 'av1', 'mobitz1', 'mobitz2', 'av3']),
  Lesson(id: 'p_irreg', title: 'Düzensizler', titleEn: 'The Irregulars', kind: LessonKind.practice, icon: Icons.shuffle_rounded, count: 8, blurb: 'AF, flutter, MAT, PAC ve sinüs aritmisi', blurbEn: 'AF, flutter, MAT, PAC and sinus arrhythmia', rhythmIds: ['af', 'flutter', 'mat', 'sinArr', 'pac']),
  Lesson(id: 'p_wide', title: 'Geniş QRS Avı', titleEn: 'Wide QRS Hunt', kind: LessonKind.practice, icon: Icons.track_changes_rounded, count: 8, blurb: 'PVC, VT, torsades, IVR ve pacemaker', blurbEn: 'PVC, VT, torsades, IVR and pacemaker', rhythmIds: ['pvc', 'bigeminy', 'vt', 'torsades', 'idio', 'paced']),
  Lesson(id: 'p_shock', title: 'Şok mu, Değil mi?', titleEn: 'Shock or No Shock?', kind: LessonKind.practice, icon: Icons.monitor_heart_rounded, count: 10, blurb: 'Nabızsız hastada hızlı karar: şoklanabilir ritmi tanı', blurbEn: 'Fast decisions in a pulseless patient: spot the shockable rhythm', rhythmIds: ['vf', 'vt', 'torsades', 'asystole', 'pea', 'idio']),
];

final List<Lesson> kAllLessons = [for (final u in kUnits) ...u.lessons];

Unit unitOf(Lesson l) => kUnits.firstWhere((u) => u.lessons.contains(l));

bool isUnlocked(Lesson l) {
  final i = kAllLessons.indexOf(l);
  return i <= 0 || Progress.i.isDone(kAllLessons[i - 1].id);
}

/// İlk [kFreeUnits] bölüm (Temeller + Sinüs Ritimleri) ücretsiz, geri kalanı Rythmo Pro.
const kFreeUnits = 2;

/// Pro ipuçları (PRO etiketi, kilit, paywall metinleri) ücretsiz bölümler bitene kadar kullanıcıya gösterilmez.
/// Pro üyede zaten hiçbir ipucu çıkmaz.
bool get proHintsVisible {
  if (Progress.i.pro) return false;
  for (var i = 0; i < kFreeUnits && i < kUnits.length; i++) {
    for (final l in kUnits[i].lessons) {
      if (!Progress.i.isDone(l.id)) return false;
    }
  }
  return true;
}

bool isProLocked(Lesson l) => !Progress.i.pro && kUnits.indexOf(unitOf(l)) >= kFreeUnits;

/// Sıradaki (bitmemiş) ilk ders.
Lesson? currentLesson() {
  for (final l in kAllLessons) {
    if (!Progress.i.isDone(l.id)) return l;
  }
  return null;
}

Set<String> learnedRhythms() {
  final s = <String>{};
  for (final l in kAllLessons) {
    if (l.kind == LessonKind.rhythm && Progress.i.isDone(l.id)) s.addAll(l.rhythmIds);
  }
  return s;
}

/// Alıştırma turunda sorulabilecek (öğrenilmiş) ritimler.
List<String> practiceIds(Lesson l) {
  final learned = learnedRhythms();
  final base = l.rhythmIds.isEmpty ? kRhythms.map((r) => r.id).toList() : l.rhythmIds;
  return base.where(learned.contains).toList();
}

/// Alıştırma için en az 2 öğrenilmiş ritim gerekir.
bool practiceReady(Lesson l) => practiceIds(l).length >= 2;

// ─────────────────────────── Soru modeli ───────────────────────────

enum QKind { text, strip, stripPick }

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
  final bool retry;

  /// Sorunun ait olduğu ritim (zayıf nokta analizi için).
  final String? tag;

  Question asRetry() => Question(
        kind: kind,
        prompt: prompt,
        options: options,
        answer: answer,
        explain: explain,
        stripId: stripId,
        seed: seed,
        pickIds: pickIds,
        pickSeeds: pickSeeds,
        retry: true,
        tag: tag,
      );
}

// ─────────────────────────── Soru üretici ───────────────────────────

class QuizBuilder {
  QuizBuilder(this.pool, [Random? r]) : rnd = r ?? Random();
  final List<Rhythm> pool;
  final Random rnd;

  int _seed() => rnd.nextInt(900) + 1;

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
      seed: _seed(),
      options: opts.map((x) => x.name).toList(),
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
      options: List.generate(opts.length, (i) => String.fromCharCode(65 + i)),
      answer: opts.indexOf(r),
      pickIds: opts.map((x) => x.id).toList(),
      pickSeeds: opts.map((_) => _seed()).toList(),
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
      answer: opts.indexOf(r),
      explain: '${r.name}: ${r.summary}',
    );
  }

  Question trueFalse(Rhythm r, int k) {
    final f = r.tf[k % r.tf.length];
    return Question(
      kind: QKind.text,
      tag: r.id,
      prompt: t('Doğru mu, yanlış mı?', 'True or false?') + '\n\n${f.$1}',
      options: [t('Doğru', 'True'), t('Yanlış', 'False')],
      answer: f.$2 ? 0 : 1,
      explain: '${f.$2 ? t('Doğru.', 'True.') : t('Yanlış.', 'False.')} ${r.name}: ${r.summary}',
    );
  }

  /// Vaka (sahada ne yapılır) soruları Pro içeriğidir; tedavi bilgisi yalnızca Pro'da öğretilir.
  Question? scenario(Rhythm r) {
    final s = r.scenario;
    if (s == null || !Progress.i.pro) return null;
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
    const shockable = {'vf', 'vt', 'torsades'};
    final yes = shockable.contains(r.id);
    final explain = switch (r.id) {
      'vf' => t('VF şoklanabilir ritimdir: hemen asenkron şok, ardından 2 dk CPR.', 'VF is shockable: an immediate asynchronous shock, then 2 minutes of CPR.'),
      'vt' => t('Nabızsız VT, VF gibi yönetilir: asenkron şok, ardından 2 dk CPR.', 'Pulseless VT is managed like VF: an asynchronous shock, then 2 minutes of CPR.'),
      'torsades' => t('Nabızsız torsades şoklanır (asenkron), ardından 2 dk CPR.', 'Pulseless torsades is shocked (asynchronous), then 2 minutes of CPR.'),
      'asystole' => t('Asistoli şoklanmaz: CPR + adrenalin. Kabloları, derivasyonu ve kazancı kontrol et.', 'Asystole is not shocked: CPR + epinephrine. Check the cables, lead and gain.'),
      'pea' => t('Monitörde düzenli bir ritim var ama nabız yok: bu PEA’dır. Şok yok, CPR + adrenalin, H’ler ve T’ler.', 'There is an organized rhythm but no pulse: this is PEA. No shock, CPR + epinephrine, the H\'s and T\'s.'),
      'idio' => t('Nabızsız yavaş, geniş bir ritim PEA olarak yönetilir: şok yok, CPR + adrenalin.', 'A slow, wide rhythm without a pulse is managed as PEA: no shock, CPR + epinephrine.'),
      _ => '${r.name}: ${r.clinic}',
    };
    return Question(
      kind: QKind.strip,
      tag: r.id,
      prompt: t('Hasta yanıtsız, solunumu yok ve nabız alınamıyor. Monitörde bu ritim var. Şok endike mi?',
          'The patient is unresponsive, not breathing and has no pulse. The monitor shows this rhythm. Is a shock indicated?'),
      stripId: r.id,
      seed: _seed(),
      options: [t('Evet, şok ver', 'Yes, shock'), t('Hayır, şok yok: CPR + adrenalin', 'No shock: CPR + epinephrine')],
      answer: yes ? 0 : 1,
      explain: explain,
    );
  }

  List<Question> shockDrill(List<Rhythm> rs, int count) {
    final order = [...rs]..shuffle(rnd);
    final out = [for (var i = 0; i < count; i++) shock(order[i % order.length])];
    out.shuffle(rnd);
    return out;
  }

  /// Birden çok ritimden karışık sorular (sınav, alıştırma, final).
  List<Question> mix(List<Rhythm> rs, int count) {
    final order = [...rs]..shuffle(rnd);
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
    return out;
  }
}

List<Question> buildQuestions(Lesson l) {
  final learned = learnedRhythms();
  switch (l.kind) {
    case LessonKind.concept:
      return conceptQuestions(l.id);
    case LessonKind.rhythm:
      final r = rhythmById(l.rhythmIds.first)!;
      final ids = {...learned, r.id};
      final pool = ids.map(rhythmById).whereType<Rhythm>().toList();
      return QuizBuilder(pool).lesson(r, learned);
    case LessonKind.practice:
      final ids = practiceIds(l);
      final rs = ids.map(rhythmById).whereType<Rhythm>().toList();
      if (rs.isEmpty) return const [];
      if (l.id == 'p_shock') return QuizBuilder(rs).shockDrill(rs, l.count);
      return QuizBuilder(rs).mix(rs, l.count);
    case LessonKind.review:
    case LessonKind.finalExam:
      final ids = l.rhythmIds.isEmpty ? kRhythms.map((r) => r.id).toList() : l.rhythmIds;
      final rs = ids.map(rhythmById).whereType<Rhythm>().toList();
      final pool = {...ids, ...learned}.map(rhythmById).whereType<Rhythm>().toList();
      return QuizBuilder(pool).mix(rs, l.count);
  }
}

// ─────────────────────────── Temel konular: öğretim sayfaları ───────────────────────────

enum TeachVisual { none, paper, anatomy, regular, irregular, both }

class TeachPage {
  const TeachPage(this.title, this.points, {this.visual = TeachVisual.none, this.rows = const []});
  final String title;
  final List<String> points;
  final TeachVisual visual;

  /// "sol|sağ" biçiminde tablo satırları.
  final List<String> rows;
}

List<TeachPage> conceptPages(String id) {
  switch (id) {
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
          [
            t('Uyarı SA nodda doğar ve atriyumlara yayılır: P dalgası.', 'The impulse is born in the SA node and spreads through the atria: the P wave.'),
            t('AV nodda kısa bir süre bekler: P dalgası ile QRS arasındaki kısa düz çizgi bu beklemedir.', 'It pauses briefly in the AV node: the short flat line between the P wave and the QRS is this pause.'),
            t('His demeti, dal ve Purkinje lifleriyle ventriküllere iner: QRS kompleksi.', 'It travels down the bundle of His, the bundle branches and the Purkinje fibers to the ventricles: the QRS complex.'),
            t('Üstteki merkez susarsa alttaki devreye girer (kaçış ritmi). Aşağı indikçe hız düşer:', 'If the upper pacemaker goes silent, a lower one takes over (an escape rhythm). The lower it is, the slower it fires:'),
          ],
          rows: [
            t('SA nod (normal pacemaker)|60-100/dk', 'SA node (normal pacemaker)|60-100 bpm'),
            t('AV nod / kavşak (junctional)|40-60/dk', 'AV node / junction|40-60 bpm'),
            t('Ventriküller|20-40/dk', 'Ventricles|20-40 bpm'),
          ],
        ),
      ];
    // 2. ders: kağıt. Dalgalar artık biliniyor, aralıklar kare cinsinden anlatılabilir.
    case 'c_kagit':
      return [
        TeachPage(
          t('EKG kağıdı bir harita', 'The ECG paper is a map'),
          [
            t('Soldan sağa zaman akar, aşağıdan yukarı elektrik gücü (voltaj) çıkar. Kalbin çizdiği yol bu haritada ilerler.', 'Time runs from left to right, electrical strength (voltage) goes up and down. The heart draws its path across this map.'),
            t('Küçük kareler 5\'erli gruplanır. Kalın çizgili kareye büyük kare denir: 5 küçük = 1 büyük.', 'Small squares come in groups of 5. A square with thick edges is a large square: 5 small = 1 large.'),
            t('Kağıt standart olarak 25 mm/sn hızla akar. Bunu ezberlemene gerek yok, karelerin süresi bir sonraki sayfada hazır.', 'The paper normally runs at 25 mm/s. No need to memorize it, the time of each square is ready on the next page.'),
          ],
          visual: TeachVisual.paper,
        ),
        TeachPage(
          t('Karelerin süresi', 'How long each square lasts'),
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
          [
            t('P dalgası var mı? Her QRS’den önce mi geliyor?', 'Is there a P wave? Does it come before every QRS?'),
            t('PR 0,20 sn’den uzunsa AV iletim yavaşlamıştır.', 'If the PR is longer than 0.20 s, AV conduction is slowed.'),
            t('QRS 0,12 sn’den kısaysa dar, 0,12 sn ve üstüyse geniştir.', 'A QRS shorter than 0.12 s is narrow, 0.12 s or more is wide.'),
            t('Bu beş adımın cevapları ritmin adını koydurur.', 'The answers to these five steps give you the name of the rhythm.'),
          ],
        ),
        TeachPage(
          t('Önce hasta, sonra monitör', 'Patient first, then the monitor'),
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
        _tq(t('Kalbin normal pacemaker’ı hangisidir?', 'What is the heart’s normal pacemaker?'), t('SA nod', 'SA node'),
            [t('AV nod', 'AV node'), t('Purkinje lifleri', 'Purkinje fibers'), t('His demeti', 'Bundle of His')],
            t('Uyarı normalde SA nodda doğar ve 60-100/dk hızında ateşler.', 'The impulse is normally born in the SA node, which fires at 60-100 bpm.')),
        _tq(t('Uyarı kalpte hangi yolu izler?', 'Which path does the impulse take through the heart?'), t('SA nod → AV nod → His → Purkinje', 'SA node → AV node → His → Purkinje'),
            [t('AV nod → SA nod → Purkinje → His', 'AV node → SA node → Purkinje → His'), t('Purkinje → His → AV nod → SA nod', 'Purkinje → His → AV node → SA node')],
            t('Uyarı SA nodda doğar, AV nodda kısa bir süre bekler, sonra His demeti ve Purkinje lifleriyle ventriküllere iner.',
                'The impulse is born in the SA node, pauses briefly in the AV node, then travels down the bundle of His and the Purkinje fibers to the ventricles.')),
        _tq(t('SA nod susarsa AV nod / kavşak kaçış ritmi yaklaşık hangi hızda çalışır?', 'If the SA node goes silent, at about what rate does an AV node / junctional escape rhythm fire?'), t('40-60/dk', '40-60 bpm'),
            [t('60-100/dk', '60-100 bpm'), t('20-40/dk', '20-40 bpm'), t('150-250/dk', '150-250 bpm')],
            t('Aşağı indikçe hız düşer: SA nod 60-100, kavşak 40-60, ventriküller 20-40.', 'The lower the pacemaker, the slower: SA node 60-100, junction 40-60, ventricles 20-40.')),
      ];
    case 'c_kagit':
      return [
        _tq(t('EKG kağıdında yatay eksende 1 küçük kare kaç saniyedir?', 'On the ECG paper, how many seconds is 1 small square on the horizontal axis?'), t('0,04 sn', '0.04 s'),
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
        _tq(t('5 adımlı ritim okumada doğru sıra hangisidir?', 'What is the correct order in 5-step rhythm reading?'), t('Hız, düzen, P, PR, QRS', 'Rate, regularity, P, PR, QRS'),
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
            [t('Ritmin adını koymak', 'Name the rhythm'), t('PR aralığını ölçmek', 'Measure the PR interval'), t('Kağıt hızını kontrol etmek', 'Check the paper speed')],
            t('Önce hasta, sonra monitör. Nabız yoksa kalp durmasıdır.', 'Patient first, then the monitor. No pulse means cardiac arrest.')),
      ];
  }
  return const [];
}
