# Rhythmo başlangıç envanteri

Ölçüm dalı `rework/all-languages`, önceki turun onarımı `ecb553f`. Sayılar bu anı temsil eder. Kısaltma denetimi sözlük ve yer tutucu doğrulaması sağlar. Öneri sütunlarında verilen açılımlar cümlenin bağlamına ve çekimine göre düzenlenir.

## Çeviri kuralları

- `TRANSLATING.md` İngilizce kaynak, Türkçe ikinci referans. Üç parça UTF-8 JSON. Numaralı yer tutucuları koru ve gerekli dillerde CLDR çoğul biçimlerini kullan. Öğrenene doğrudan hitap et ve kısa düğme metni kullan. Marka/ölçü değerleri, doz, süre, doğru şık, nabız ve senkronizasyon ayrımını koru. Mağaza sınırlarını ayrı doğrula. Eski kısaltma talimatı tam ritim adı isteyen yeni yönergeyle değişiyor.
- `QUALITY_REVIEW.md` içindeki `QA_CHECKED` kısmi kalite kaydıdır. `REVIEWED` yayına katılım kapısıdır. Kaynak dillerle birlikte üretim kapsamı kalite kaydından sonra büyümüş. Her dilin tüm klinik metinleri insan denetiminden geçmiş sayılmıyor.
- `YENI_OTURUM_PROMPTU.md` kota, çeviri ve mağaza sınırlarını, Pro ipucu davranışını ve Windows yollarını kaydediyor. Ücretli hizmet veya haricî anahtar kullanılmadı. Bu oturumda mevcut Flutter SDK kullanıldı. Yeni kapsam için yerel araçlar ve kendi kodumuz, var olan yayın kapılarıyla birlikte kullanılıyor.

## Başlangıç ve veri

- `flutter pub get` başarılı. İlk varsayılan analiz 2 hata, 4 uyarı ve 32 bilgi bildirdi. İlk test komutu 35 geçen sonuç ve 4 başarısız olay bildirdi.
- Onarım sonrası 68 test geçiyor. Analiz 0 hata ve 0 uyarı. Flutter 3.50.1 ve mevcut reklam API'si için 32 kullanım ömrü bilgisi görülüyor.
- 34 ritim ve 34 ritim dersi, 11 Türkçeye özel ritim dersi. 3 temel, 6 ünite sınavı, 7 alıştırma ve 1 final.
- `kDeep` 34 ritmin mekanizma, neden, hasta bulguları ve hatırlatma metnini içeriyor. Türkçe 34 saha notu ve 34 karıştırma metni var. 15 ritim Türkçe şekil varyantı taşıyor.
- Ek temel sayfalar, beş adımlı okuma, varyant açıklamaları, karıştırma, hasta bulguları, saha notları ve şok rehberleri Türkçe veri veya Türkçe görünüm koşuluyla sınırlı.
- Katalog geçici üretimde 960 anahtar. Yayındaki katalog dil başına eksiksiz, canlı kaynağa göre dil başına 41 anahtar eksik. Yayın kataloğuna geçici kaynak ölçümü yazılmadı.

## Ders türleri

| Tür | Bugünkü akış |
| --- | --- |
| Temel | Öğretim kartları, sonra metin veya şerit seçenekli kavram soruları. Türkçe üç ek sayfa grubuna sahip. |
| Ritim | Türkçede üç öğretim grubu soru kümeleriyle serpiştirilir. Diğer üretim dilleri eski tanıtım ve soru akışını açar. |
| Ünite sınavı | Ünitenin ritimlerinden karışık metin ve şerit soruları. Sonradan eklenen ritim öğretilene kadar kapsam dışında. |
| Alıştırma | Öğrenilmiş ritimlerden karışık soru, özel şok turunda vaka seçimi. |
| Final | Öğrenilmiş kapsamdan altı ritim ailesini kapsayan 16 soruluk tur. |

Üç render türü `text`, `strip`, `stripPick`. Kullanım biçimleri metin ipucundan ad, şeritten ad, addan şerit, doğru/yanlış, saha vakası ve şok seçimi. Öğretim tarafında kâğıt ve anatomi, düzen, şerit, varyant ve karşılaştırma görselleri var.

## Ekranlar (29)

| Ekran | Dosya ve giriş | Kapsam |
| --- | --- | --- |
| Ana menü, alt gezinme ve ders yolu | `lib/screens_home.dart` · `HomeShell` | ana menü: dokunulmaz |
| Ünite başlığı ve ders düğümü | `lib/screens_home.dart` · `_UnitHeader` | ana menü: dokunulmaz |
| Ders kapak sayfası | `lib/screens_home.dart` · `_LessonSheet` | yeniden çalışma |
| Açılış | `lib/screens_home.dart` · `SplashScreen` | yeniden çalışma |
| İlk karşılama | `lib/screens_home.dart` · `WelcomeScreen` | yeniden çalışma |
| Alıştırmalar | `lib/screens_home.dart` · `PracticePage` | yeniden çalışma |
| Ders akışı | `lib/screens_lesson.dart` · `LessonScreen` | yeniden çalışma |
| Öğretim sayfası | `lib/teach.dart` · `TeachView` | yeniden çalışma |
| Soru ve cevap seçenekleri | `lib/screens_lesson.dart` · `_Opt` | yeniden çalışma |
| Ders geri bildirimi | `lib/screens_lesson.dart` · `_bottom` | yeniden çalışma |
| Ders sonucu ve yeni rozetler | `lib/screens_lesson.dart` · `ResultScreen` | yeniden çalışma |
| Ders başarısızlığı | `lib/screens_lesson.dart` · `FailScreen` | yeniden çalışma |
| Atlas ritim listesi | `lib/screens_atlas.dart` · `AtlasPage` | yeniden çalışma |
| Atlas koleksiyonu | `lib/screens_atlas.dart` · `AtlasPage` | yeniden çalışma |
| Ritim kartı ve dört sekme | `lib/screens_atlas.dart` · `RhythmCard` | yeniden çalışma |
| Ritim detay rotası | `lib/screens_atlas.dart` · `RhythmDetailScreen` | yeniden çalışma |
| Ritim tanıtımı | `lib/screens_atlas.dart` · `RhythmIntro` | yeniden çalışma |
| Kaynaklar | `lib/screens_atlas.dart` · `SourcesScreen` | yeniden çalışma |
| Şerit karşılaştırması | `lib/rhythm_comparison.dart` · `RhythmComparison` | yeniden çalışma |
| Rozetler | `lib/screens_pro.dart` · `BadgesScreen` | yeniden çalışma |
| Zayıf noktalar | `lib/screens_pro.dart` · `WeakSpotsSection` | yeniden çalışma |
| Profil | `lib/screens_profile.dart` · `ProfilePage` | yeniden çalışma |
| Dil seçimi | `lib/lang_picker.dart` · `_LangSheet` | yeniden çalışma |
| Ad seçimi | `lib/names.dart` · `_NameDialog` | yeniden çalışma |
| Sıralama | `lib/screens_board.dart` · `BoardPage` | yeniden çalışma |
| Günlük görevler | `lib/screens_game.dart` · `_QuestSheet` | yeniden çalışma |
| 60 saniye turu | `lib/screens_game.dart` · `BlitzScreen` | yeniden çalışma |
| Başlangıç bildirimleri ve ödül panelleri | `lib/screens_game.dart` · `showStartupNotices` | yeniden çalışma |
| Üyelik ekranı | `lib/screens_pro.dart` · `PaywallScreen` | görsel kapsam, satın alma davranışı korunur |

## Sayısal dil denetimi

`dart tool/rework_audit.dart --catalog=../rework-catalog/catalog.json` ile ölçülen tablo. Bilinen ritim kısaltmaları başlangıç listesi kullanılarak sayılır. Yerel karşılıklar dil incelemesinde ek olarak doğrulanır.

| Dil / kaynak | Kısaltma | Eksik | İngilizceyle aynı | Yer tutucu |
| --- | ---: | ---: | ---: | ---: |
| Dart (`lib/`) | 151 | — | — | — |
| ar | 90 | 41 | 23 | 5 |
| de | 44 | 41 | 23 | 0 |
| es | 13 | 41 | 10 | 0 |
| fr | 2 | 41 | 32 | 0 |
| hi | 107 | 41 | 22 | 0 |
| id | 107 | 41 | 36 | 0 |
| it | 22 | 41 | 21 | 1 |
| ja | 40 | 41 | 24 | 0 |
| ko | 44 | 41 | 23 | 0 |
| nl | 95 | 41 | 39 | 0 |
| pl | 96 | 41 | 25 | 0 |
| pt-BR | 7 | 41 | 21 | 0 |
| ru | 1 | 41 | 2 | 0 |
| sv | 61 | 41 | 29 | 0 |
| zh-Hans | 12 | 41 | 5 | 0 |
| zh-Hant | 94 | 41 | 27 | 0 |

## Ritim adı taşıyan kaynak noktaları (98)

Görünümler, soru üretimi, dinamik metin verileri ve ritim adı alanları birlikte izlenir. Bu satır numaraları başlangıç anına aittir.

- `lib/course.dart:70` `Lesson(id: 'r_nsr', title: 'Normal Sinüs Ritmi', titleEn: 'Normal Sinus', kind: LessonKind.rhythm, icon: Icons.favorite_rounded, rhythmIds: ['nsr']),`
- `lib/course.dart:71` `Lesson(id: 'r_sinBrady', title: 'Sinüs Bradikardisi', titleEn: 'Sinus Bradycardia', kind: LessonKind.rhythm, icon: Icons.slow_motion_video_rounded, rhythmIds: ['sinBrady']),`
- `lib/course.dart:72` `Lesson(id: 'r_sinTachy', title: 'Sinüs Taşikardisi', titleEn: 'Sinus Tachycardia', kind: LessonKind.rhythm, icon: Icons.bolt_rounded, rhythmIds: ['sinTachy']),`
- `lib/course.dart:73` `Lesson(id: 'r_sinArr', title: 'Sinüs Aritmisi', titleEn: 'Sinus Arrhythmia', kind: LessonKind.rhythm, icon: Icons.air_rounded, rhythmIds: ['sinArr']),`
- `lib/course.dart:74` `Lesson(id: 'r_sinPause', title: 'Sinüs Durması (Duraklaması)', titleEn: 'Sinus Pause', kind: LessonKind.rhythm, icon: Icons.pause_circle_outline_rounded, rhythmIds: ['sinPause'], trOnly: true, addedLater: true),`
- `lib/course.dart:78` `Lesson(id: 'r_pac', title: 'Prematüre Atriyal Kontraksiyon', titleEn: 'PAC', kind: LessonKind.rhythm, icon: Icons.flash_on_rounded, rhythmIds: ['pac']),`
- `lib/course.dart:79` `Lesson(id: 'r_mat', title: 'Multifokal Atriyal Taşikardi', titleEn: 'MAT', kind: LessonKind.rhythm, icon: Icons.shuffle_rounded, rhythmIds: ['mat']),`
- `lib/course.dart:80` `Lesson(id: 'r_wap', title: 'Gezgin Atriyal Pacemaker', titleEn: 'Wandering Pacemaker', kind: LessonKind.rhythm, icon: Icons.explore_rounded, rhythmIds: ['wap'], trOnly: true, addedLater: true),`
- `lib/course.dart:81` `Lesson(id: 'r_at', title: 'Atriyal Taşikardi', titleEn: 'Atrial Tachycardia', kind: LessonKind.rhythm, icon: Icons.directions_run_rounded, rhythmIds: ['at'], trOnly: true, addedLater: true),`
- `lib/course.dart:82` `Lesson(id: 'r_af', title: 'Atriyal Fibrilasyon', titleEn: 'Atrial Fibrillation', kind: LessonKind.rhythm, icon: Icons.grain_rounded, rhythmIds: ['af']),`
- `lib/course.dart:83` `Lesson(id: 'r_flutter', title: 'Atriyal Flutter', titleEn: 'Atrial Flutter', kind: LessonKind.rhythm, icon: Icons.signal_cellular_alt_rounded, rhythmIds: ['flutter']),`
- `lib/course.dart:87` `Lesson(id: 'r_svt', title: 'Supraventriküler Taşikardi', titleEn: 'SVT', kind: LessonKind.rhythm, icon: Icons.speed_rounded, rhythmIds: ['svt']),`
- `lib/course.dart:88` `Lesson(id: 'r_junctional', title: 'Junctional (Nodal) Ritim', titleEn: 'Junctional Rhythm', kind: LessonKind.rhythm, icon: Icons.hub_rounded, rhythmIds: ['junctional']),`
- `lib/course.dart:89` `Lesson(id: 'r_pjc', title: 'Prematüre Junctional Kontraksiyon', titleEn: 'PJC', kind: LessonKind.rhythm, icon: Icons.arrow_circle_right_rounded, rhythmIds: ['pjc'], trOnly: true, addedLater: true),`
- `lib/course.dart:90` `Lesson(id: 'r_accJunc', title: 'Akselere Junctional Ritim', titleEn: 'Accelerated Junctional', kind: LessonKind.rhythm, icon: Icons.fast_forward_rounded, rhythmIds: ['accJunc'], trOnly: true, addedLater: true),`
- `lib/course.dart:94` `Lesson(id: 'r_pvc', title: 'Prematüre Ventriküler Kontraksiyon', titleEn: 'PVC', kind: LessonKind.rhythm, icon: Icons.priority_high_rounded, rhythmIds: ['pvc']),`
- `lib/course.dart:95` `Lesson(id: 'r_bigeminy', title: 'Ventriküler Bigemini', titleEn: 'Ventricular Bigeminy', kind: LessonKind.rhythm, icon: Icons.swap_horiz_rounded, rhythmIds: ['bigeminy']),`
- `lib/course.dart:96` `Lesson(id: 'r_trigeminy', title: 'Ventriküler Trigemini', titleEn: 'Ventricular Trigeminy', kind: LessonKind.rhythm, icon: Icons.filter_3_rounded, rhythmIds: ['trigeminy'], trOnly: true, addedLater: true),`
- `lib/course.dart:97` `Lesson(id: 'r_idio', title: 'İdyoventriküler Ritim', titleEn: 'Idioventricular', kind: LessonKind.rhythm, icon: Icons.hourglass_bottom_rounded, rhythmIds: ['idio']),`
- `lib/course.dart:98` `Lesson(id: 'r_aivr', title: 'Akselere İdyoventriküler Ritim', titleEn: 'Accelerated Idioventricular', kind: LessonKind.rhythm, icon: Icons.restore_rounded, rhythmIds: ['aivr'], trOnly: true, addedLater: true),`
- `lib/course.dart:99` `Lesson(id: 'r_vt', title: 'Ventriküler Taşikardi', titleEn: 'Ventricular Tachycardia', kind: LessonKind.rhythm, icon: Icons.warning_amber_rounded, rhythmIds: ['vt']),`
- `lib/course.dart:100` `Lesson(id: 'r_nsvt', title: 'Kısa Ventriküler Taşikardi Salvosu', titleEn: 'Non-Sustained VT', kind: LessonKind.rhythm, icon: Icons.stacked_line_chart_rounded, rhythmIds: ['nsvt'], trOnly: true, addedLater: true),`
- `lib/course.dart:101` `Lesson(id: 'r_torsades', title: 'Torsades de Pointes', titleEn: 'Torsades de Pointes', kind: LessonKind.rhythm, icon: Icons.cyclone_rounded, rhythmIds: ['torsades']),`
- `lib/course.dart:102` `Lesson(id: 'r_polyVT', title: 'Polimorfik Ventriküler Taşikardi', titleEn: 'Polymorphic VT', kind: LessonKind.rhythm, icon: Icons.waves_rounded, rhythmIds: ['polyVT'], trOnly: true, addedLater: true),`
- `lib/course.dart:106` `Lesson(id: 'r_vf', title: 'Ventriküler Fibrilasyon', titleEn: 'Ventricular Fibrillation', kind: LessonKind.rhythm, icon: Icons.electric_bolt_rounded, rhythmIds: ['vf']),`
- `lib/course.dart:107` `Lesson(id: 'r_asystole', title: 'Asistoli', titleEn: 'Asystole', kind: LessonKind.rhythm, icon: Icons.horizontal_rule_rounded, rhythmIds: ['asystole']),`
- `lib/course.dart:108` `Lesson(id: 'r_pea', title: 'Nabızsız Elektriksel Aktivite', titleEn: 'PEA', kind: LessonKind.rhythm, icon: Icons.monitor_heart_rounded, rhythmIds: ['pea']),`
- `lib/course.dart:109` `Lesson(id: 'r_agonal', title: 'Ağonal Ritim', titleEn: 'Agonal Rhythm', kind: LessonKind.rhythm, icon: Icons.heart_broken_rounded, rhythmIds: ['agonal'], trOnly: true, addedLater: true),`
- `lib/course.dart:113` `Lesson(id: 'r_av1', title: '1. Derece AV Blok', titleEn: '1st-Degree AV Block', kind: LessonKind.rhythm, icon: Icons.looks_one_rounded, rhythmIds: ['av1']),`
- `lib/course.dart:114` `Lesson(id: 'r_mobitz1', title: '2. Derece AV Blok Mobitz 1 (Wenckebach)', titleEn: 'Mobitz I (Wenckebach)', kind: LessonKind.rhythm, icon: Icons.trending_up_rounded, rhythmIds: ['mobitz1']),`
- `lib/course.dart:115` `Lesson(id: 'r_mobitz2', title: '2. Derece AV Blok Mobitz 2', titleEn: 'Mobitz II', kind: LessonKind.rhythm, icon: Icons.content_cut_rounded, rhythmIds: ['mobitz2']),`
- `lib/course.dart:116` `Lesson(id: 'r_av2to1', title: '2:1 AV Blok', titleEn: '2:1 AV Block', kind: LessonKind.rhythm, icon: Icons.looks_two_rounded, rhythmIds: ['av2to1'], trOnly: true, addedLater: true),`
- `lib/course.dart:117` `Lesson(id: 'r_av3', title: '3. Derece (Tam) AV Blok', titleEn: 'Complete AV Block', kind: LessonKind.rhythm, icon: Icons.link_off_rounded, rhythmIds: ['av3']),`
- `lib/course.dart:118` `Lesson(id: 'r_paced', title: 'Pacemaker Ritmi', titleEn: 'Paced Rhythm', kind: LessonKind.rhythm, icon: Icons.memory_rounded, rhythmIds: ['paced']),`
- `lib/course.dart:279` `add(t0.similar.map(rhythmById).whereType<Rhythm>());`
- `lib/course.dart:292` `options: opts.map((x) => x.name).toList(),`
- `lib/course.dart:294` `explain: '${r.name}: ${r.summary}',`
- `lib/course.dart:303` `prompt: t('Hangi şerit {0} ritmine ait?', 'Which strip belongs to {0}?', [r.name]),`
- `lib/course.dart:308` `explain: '${r.name}: ${r.tips.first}',`
- `lib/course.dart:318` `options: opts.map((x) => x.name).toList(),`
- `lib/course.dart:320` `explain: '${r.name}: ${r.summary}',`
- `lib/course.dart:338` `prompt = 'Nabzı olan ama tansiyonu düşük ve bilinci bulanık hastada ${r.name}. Şoku nasıl verirsin?';`
- `lib/course.dart:343` `prompt = 'Nabzı olmayan hastada monitörde ${r.name} var. Şok verilir mi?';`
- `lib/course.dart:349` `prompt = 'Nabzı olmayan hastada monitörde ${r.name} var. Şoku nasıl verirsin?';`
- `lib/course.dart:359` `prompt = 'Nabzı olan ama kararsız hastada ${r.name}. Şoku nasıl verirsin?';`
- `lib/course.dart:381` `explain: '${f.$2 ? t('Doğru.', 'True.') : t('Yanlış.', 'False.')} ${r.name}: ${r.summary}',`
- `lib/course.dart:410` `final prev = learned.where((id) => id != r.id).map(rhythmById).whereType<Rhythm>().where((x) => x.identifiable).toList();`
- `lib/course.dart:432` `_ => '${r.name}: ${r.clinic}',`
- `lib/course.dart:550` `final r = rhythmById(l.rhythmIds.first)!;`
- `lib/course.dart:552` `final pool = ids.map(rhythmById).whereType<Rhythm>().toList();`
- `lib/course.dart:556` `final rs = ids.map(rhythmById).whereType<Rhythm>().toList();`
- `lib/course.dart:568` `final rs = ids.map(rhythmById).whereType<Rhythm>().toList();`
- `lib/course.dart:569` `final pool = {...ids, ...learned}.map(rhythmById).whereType<Rhythm>().toList();`
- `lib/course.dart:609` `final r = rhythmById(l.rhythmIds.first);`
- `lib/course.dart:612` `final pool = {...learned, r.id}.map(rhythmById).whereType<Rhythm>().toList();`
- `lib/course.dart:634` `final prev = learned.where((id) => id != r.id).map(rhythmById).whereType<Rhythm>().where((x) => x.identifiable).toList();`
- `lib/course.dart:652` `TeachPage(r.name, [r.summary], visual: TeachVisual.strip, stripId: r.id, seeds: const [2], lead: r.clue, leadTitle: 'Tek cümlede'),`
- `lib/course.dart:678` `final sim = r.similar.map(rhythmById).whereType<Rhythm>().take(3).map((x) => x.name).toList();`
- `lib/rhythm_comparison.dart:24` `Text(atlasDetail ? r.name : r.bilingualName, style: ts(15, 900, C.skyDark)),`
- `lib/rhythm_comparison.dart:34` `ListTile(contentPadding: EdgeInsets.zero, title: Text(r.bilingualName), subtitle: Text(r.clue, style: Txt.body)),`
- `lib/rhythms.dart:79` `required this.abbr,`
- `lib/rhythms.dart:106` `String get englishName => kEnglishNames[id] ?? name;`
- `lib/rhythms.dart:107` `String get bilingualName => Lang.i.code == 'en' || name.toLowerCase() == englishName.toLowerCase()`
- `lib/rhythms.dart:113` `final other = rhythmById(candidate);`
- `lib/rhythms.dart:140` `const kEnglishNames = <String, String>{`
- `lib/rhythms.dart:178` `String? englishNameOf(Rhythm r) => Lang.i.code == 'tr' ? kEnglishNames[r.id] : null;`
- `lib/rhythms.dart:198` `name: tx(r.name),`
- `lib/rhythms.dart:199` `abbr: tx(r.abbr),`
- `lib/rhythms.dart:219` `Rhythm? rhythmById(String id) {`
- `lib/screens_atlas.dart:167` `Text(r.name, style: ts(15.5, 900, C.ink, 1.18), maxLines: 3, overflow: TextOverflow.ellipsis),`
- `lib/screens_atlas.dart:168` `if (englishNameOf(r) != null) ...[`
- `lib/screens_atlas.dart:170` `Text(englishNameOf(r)!, style: ts(12.5, 800, C.inkSoft, 1.2), maxLines: 2, overflow: TextOverflow.ellipsis),`
- `lib/screens_atlas.dart:173` `Text(r.abbr, style: ts(13, 800, C.heart)),`
- `lib/screens_atlas.dart:246` `Text(Lang.i.code == 'tr' ? 'Ritim kartı' : r.abbr, style: ts(20, 900, C.heart)),`
- `lib/screens_atlas.dart:280` `final en = englishNameOf(r);`
- `lib/screens_atlas.dart:299` `Expanded(child: Text(r.name, style: Txt.h2)),`
- `lib/screens_atlas.dart:304` `child: Text(r.abbr, style: ts(14, 900, C.heart)),`
- `lib/screens_atlas.dart:308` `Text(r.name, style: Txt.h2),`
- `lib/screens_game.dart:611` `List<Rhythm> blitzPool() => learnedRhythms().map(rhythmById).whereType<Rhythm>().where((r) => r.identifiable).toList();`
- `lib/screens_game.dart:841` `Text(q.prompt, style: ts(17, 800, C.ink, 1.3)),`
- `lib/screens_game.dart:847` `for (var i = 0; i < q.options.length; i++)`
- `lib/screens_game.dart:851` `text: q.options[i],`
- `lib/screens_home.dart:787` `if (lesson.kind == LessonKind.rhythm) return rhythmById(lesson.rhythmIds.first)?.summary ?? '';`
- `lib/screens_home.dart:819` `Expanded(child: Text(lesson.name, style: Txt.h2)),`
- `lib/screens_lesson.dart:97` `_rhythm = rhythmById(l.rhythmIds.first);`
- `lib/screens_lesson.dart:352` `final newRhythms = learnedRhythms().difference(learnedBefore).map(rhythmById).whereType<Rhythm>().toList();`
- `lib/screens_lesson.dart:512` `Expanded(child: Bubble(child: Text(q.prompt, style: ts(17, 800, C.ink, 1.35)))),`
- `lib/screens_lesson.dart:521` `for (var i = 0; i < q.options.length; i++)`
- `lib/screens_lesson.dart:531` `Positioned(left: 10, top: 10, child: _Badge(q.options[i], _stateOf(i))),`
- `lib/screens_lesson.dart:540` `Expanded(child: Text(q.options[i], style: ts(16.5, 800, C.ink, 1.3))),`
- `lib/screens_lesson.dart:579` `final right = q.kind == QKind.stripPick ? t('Şerit {0}', 'Strip {0}', [q.options[q.answer]]) : q.options[q.answer];`
- `lib/screens_lesson.dart:624` `Text(q.explain, style: ts(14.5, 700, ok ? C.mintDark : C.heartDark, 1.35)),`
- `lib/screens_lesson.dart:842` `NoticeBanner(icon: Icons.collections_bookmark_rounded, color: C.grape, text: t('Atlas koleksiyonuna eklendi: {0}', 'Added to your Atlas collection: {0}', [r.name])),`
- `lib/screens_lesson.dart:879` `Text(widget.lesson.name, style: Txt.bodySoft, textAlign: TextAlign.center),`
- `lib/screens_pro.dart:468` `Expanded(flex: 5, child: Text(rhythmById(e.key)?.name ?? e.key, style: ts(14, 800, C.ink, 1.2), maxLines: 1, overflow: TextOverflow.ellipsis)),`
- `lib/strip.dart:43` `_win = widget.window ?? rhythmById(widget.rhythmId)?.window ?? 5.0;`
- `lib/teach.dart:222` `final r = rhythmById(page.stripId)!;`
- `lib/teach.dart:244` `Text(page.title, style: Txt.h2),`

## Türkçeye bağlı ders noktaları (17)

- `lib/course.dart:55` `List<Lesson> get lessons => Lang.i.code == 'tr' ? allLessons : [for (final l in allLessons) if (!l.trOnly) l];`
- `lib/course.dart:74` `Lesson(id: 'r_sinPause', title: 'Sinüs Durması (Duraklaması)', titleEn: 'Sinus Pause', kind: LessonKind.rhythm, icon: Icons.pause_circle_outline_rounded, rhythmIds: ['sinPause'], trOnly: true, addedLater: true),`
- `lib/course.dart:80` `Lesson(id: 'r_wap', title: 'Gezgin Atriyal Pacemaker', titleEn: 'Wandering Pacemaker', kind: LessonKind.rhythm, icon: Icons.explore_rounded, rhythmIds: ['wap'], trOnly: true, addedLater: true),`
- `lib/course.dart:81` `Lesson(id: 'r_at', title: 'Atriyal Taşikardi', titleEn: 'Atrial Tachycardia', kind: LessonKind.rhythm, icon: Icons.directions_run_rounded, rhythmIds: ['at'], trOnly: true, addedLater: true),`
- `lib/course.dart:89` `Lesson(id: 'r_pjc', title: 'Prematüre Junctional Kontraksiyon', titleEn: 'PJC', kind: LessonKind.rhythm, icon: Icons.arrow_circle_right_rounded, rhythmIds: ['pjc'], trOnly: true, addedLater: true),`
- `lib/course.dart:90` `Lesson(id: 'r_accJunc', title: 'Akselere Junctional Ritim', titleEn: 'Accelerated Junctional', kind: LessonKind.rhythm, icon: Icons.fast_forward_rounded, rhythmIds: ['accJunc'], trOnly: true, addedLater: true),`
- `lib/course.dart:96` `Lesson(id: 'r_trigeminy', title: 'Ventriküler Trigemini', titleEn: 'Ventricular Trigeminy', kind: LessonKind.rhythm, icon: Icons.filter_3_rounded, rhythmIds: ['trigeminy'], trOnly: true, addedLater: true),`
- `lib/course.dart:98` `Lesson(id: 'r_aivr', title: 'Akselere İdyoventriküler Ritim', titleEn: 'Accelerated Idioventricular', kind: LessonKind.rhythm, icon: Icons.restore_rounded, rhythmIds: ['aivr'], trOnly: true, addedLater: true),`
- `lib/course.dart:100` `Lesson(id: 'r_nsvt', title: 'Kısa Ventriküler Taşikardi Salvosu', titleEn: 'Non-Sustained VT', kind: LessonKind.rhythm, icon: Icons.stacked_line_chart_rounded, rhythmIds: ['nsvt'], trOnly: true, addedLater: true),`
- `lib/course.dart:102` `Lesson(id: 'r_polyVT', title: 'Polimorfik Ventriküler Taşikardi', titleEn: 'Polymorphic VT', kind: LessonKind.rhythm, icon: Icons.waves_rounded, rhythmIds: ['polyVT'], trOnly: true, addedLater: true),`
- `lib/course.dart:109` `Lesson(id: 'r_agonal', title: 'Ağonal Ritim', titleEn: 'Agonal Rhythm', kind: LessonKind.rhythm, icon: Icons.heart_broken_rounded, rhythmIds: ['agonal'], trOnly: true, addedLater: true),`
- `lib/course.dart:116` `Lesson(id: 'r_av2to1', title: '2:1 AV Blok', titleEn: '2:1 AV Block', kind: LessonKind.rhythm, icon: Icons.looks_two_rounded, rhythmIds: ['av2to1'], trOnly: true, addedLater: true),`
- `lib/course.dart:582` `Set<String> _seenVariantIds() => Lang.i.code == 'tr' ? Progress.i.variantsSeen : const <String>{};`
- `lib/course.dart:608` `if (Lang.i.code != 'tr' || l.kind != LessonKind.rhythm || l.rhythmIds.isEmpty) return null;`
- `lib/course.dart:679` `bPages.add(TeachPage('Karıştırma!', [r.trap, if (sim.isNotEmpty) 'Sık karıştığı ritimler: ${sim.join(', ')}.']));`
- `lib/course.dart:749` `List<TeachPage> conceptPages(String id) => [..._conceptBase(id), if (Lang.i.code == 'tr') ..._conceptExtra(id)];`
- `lib/course.dart:751` `List<TeachPage> _conceptExtra(String id) {`

## Kısaltma ölçümü (986 oluşum)

<details>
<summary>Konum, kısaltma, özgün metin ve açılım adayları</summary>

```text
Konum	Kısaltma	Metin	Türkçe açılım	İngilizce açılım
lib/course.dart:78	PAC	PAC	prematüre atriyal kontraksiyon	premature atrial contraction
lib/course.dart:79	MAT	MAT	multifokal atriyal taşikardi	multifocal atrial tachycardia
lib/course.dart:87	SVT	SVT	supraventriküler taşikardi	supraventricular tachycardia
lib/course.dart:89	PJC	PJC	prematüre junctional kontraksiyon	premature junctional contraction
lib/course.dart:94	PVC	PVC	prematüre ventriküler kontraksiyon	premature ventricular contraction
lib/course.dart:100	VT	Non-Sustained VT	Non-Sustained ventriküler taşikardi	Non-Sustained ventricular tachycardia
lib/course.dart:102	VT	Polymorphic VT	Polymorphic ventriküler taşikardi	Polymorphic ventricular tachycardia
lib/course.dart:108	PEA	PEA	nabızsız elektriksel aktivite	pulseless electrical activity
lib/course.dart:129	VF	VF, VT, asistoli, PEA ve torsades	ventriküler fibrilasyon, VT, asistoli, PEA ve torsades	ventricular fibrillation, VT, asistoli, PEA ve torsades
lib/course.dart:129	VT	VF, VT, asistoli, PEA ve torsades	VF, ventriküler taşikardi, asistoli, PEA ve torsades	VF, ventricular tachycardia, asistoli, PEA ve torsades
lib/course.dart:129	PEA	VF, VT, asistoli, PEA ve torsades	VF, VT, asistoli, nabızsız elektriksel aktivite ve torsades	VF, VT, asistoli, pulseless electrical activity ve torsades
lib/course.dart:129	VF	VF, VT, asystole, PEA and torsades	ventriküler fibrilasyon, VT, asystole, PEA and torsades	ventricular fibrillation, VT, asystole, PEA and torsades
lib/course.dart:129	VT	VF, VT, asystole, PEA and torsades	VF, ventriküler taşikardi, asystole, PEA and torsades	VF, ventricular tachycardia, asystole, PEA and torsades
lib/course.dart:129	PEA	VF, VT, asystole, PEA and torsades	VF, VT, asystole, nabızsız elektriksel aktivite and torsades	VF, VT, asystole, pulseless electrical activity and torsades
lib/course.dart:132	AF	AF, flutter, MAT, PAC ve sinüs aritmisi	atriyal fibrilasyon, flutter, MAT, PAC ve sinüs aritmisi	atrial fibrillation, flutter, MAT, PAC ve sinüs aritmisi
lib/course.dart:132	MAT	AF, flutter, MAT, PAC ve sinüs aritmisi	AF, flutter, multifokal atriyal taşikardi, PAC ve sinüs aritmisi	AF, flutter, multifocal atrial tachycardia, PAC ve sinüs aritmisi
lib/course.dart:132	PAC	AF, flutter, MAT, PAC ve sinüs aritmisi	AF, flutter, MAT, prematüre atriyal kontraksiyon ve sinüs aritmisi	AF, flutter, MAT, premature atrial contraction ve sinüs aritmisi
lib/course.dart:132	AF	AF, flutter, MAT, PAC and sinus arrhythmia	atriyal fibrilasyon, flutter, MAT, PAC and sinus arrhythmia	atrial fibrillation, flutter, MAT, PAC and sinus arrhythmia
lib/course.dart:132	MAT	AF, flutter, MAT, PAC and sinus arrhythmia	AF, flutter, multifokal atriyal taşikardi, PAC and sinus arrhythmia	AF, flutter, multifocal atrial tachycardia, PAC and sinus arrhythmia
lib/course.dart:132	PAC	AF, flutter, MAT, PAC and sinus arrhythmia	AF, flutter, MAT, prematüre atriyal kontraksiyon and sinus arrhythmia	AF, flutter, MAT, premature atrial contraction and sinus arrhythmia
lib/course.dart:133	PVC	PVC, VT, torsades, IVR ve pacemaker	prematüre ventriküler kontraksiyon, VT, torsades, IVR ve pacemaker	premature ventricular contraction, VT, torsades, IVR ve pacemaker
lib/course.dart:133	VT	PVC, VT, torsades, IVR ve pacemaker	PVC, ventriküler taşikardi, torsades, IVR ve pacemaker	PVC, ventricular tachycardia, torsades, IVR ve pacemaker
lib/course.dart:133	IVR	PVC, VT, torsades, IVR ve pacemaker	PVC, VT, torsades, idyoventriküler ritim ve pacemaker	PVC, VT, torsades, idioventricular rhythm ve pacemaker
lib/course.dart:133	PVC	PVC, VT, torsades, IVR and pacemaker	prematüre ventriküler kontraksiyon, VT, torsades, IVR and pacemaker	premature ventricular contraction, VT, torsades, IVR and pacemaker
lib/course.dart:133	VT	PVC, VT, torsades, IVR and pacemaker	PVC, ventriküler taşikardi, torsades, IVR and pacemaker	PVC, ventricular tachycardia, torsades, IVR and pacemaker
lib/course.dart:133	IVR	PVC, VT, torsades, IVR and pacemaker	PVC, VT, torsades, idyoventriküler ritim and pacemaker	PVC, VT, torsades, idioventricular rhythm and pacemaker
lib/course.dart:424	VF	VF şoklanabilir ritimdir: hemen asenkron şok, ardından 2 dk CPR.	ventriküler fibrilasyon şoklanabilir ritimdir: hemen asenkron şok, ardından 2 dk CPR.	ventricular fibrillation şoklanabilir ritimdir: hemen asenkron şok, ardından 2 dk CPR.
lib/course.dart:424	VF	VF is shockable: an immediate asynchronous shock, then 2 minutes of CPR.	ventriküler fibrilasyon is shockable: an immediate asynchronous shock, then 2 minutes of CPR.	ventricular fibrillation is shockable: an immediate asynchronous shock, then 2 minutes of CPR.
lib/course.dart:425	VT	Nabızsız VT, VF gibi yönetilir: asenkron şok, ardından 2 dk CPR.	Nabızsız ventriküler taşikardi, VF gibi yönetilir: asenkron şok, ardından 2 dk CPR.	Nabızsız ventricular tachycardia, VF gibi yönetilir: asenkron şok, ardından 2 dk CPR.
lib/course.dart:425	VF	Nabızsız VT, VF gibi yönetilir: asenkron şok, ardından 2 dk CPR.	Nabızsız VT, ventriküler fibrilasyon gibi yönetilir: asenkron şok, ardından 2 dk CPR.	Nabızsız VT, ventricular fibrillation gibi yönetilir: asenkron şok, ardından 2 dk CPR.
lib/course.dart:425	VT	Pulseless VT is managed like VF: an asynchronous shock, then 2 minutes of CPR.	Pulseless ventriküler taşikardi is managed like VF: an asynchronous shock, then 2 minutes of CPR.	Pulseless ventricular tachycardia is managed like VF: an asynchronous shock, then 2 minutes of CPR.
lib/course.dart:425	VF	Pulseless VT is managed like VF: an asynchronous shock, then 2 minutes of CPR.	Pulseless VT is managed like ventriküler fibrilasyon: an asynchronous shock, then 2 minutes of CPR.	Pulseless VT is managed like ventricular fibrillation: an asynchronous shock, then 2 minutes of CPR.
lib/course.dart:427	VT	Nabızsız polimorfik VT, VF gibi yönetilir: asenkron şok, ardından 2 dk CPR.	Nabızsız polimorfik ventriküler taşikardi, VF gibi yönetilir: asenkron şok, ardından 2 dk CPR.	Nabızsız polimorfik ventricular tachycardia, VF gibi yönetilir: asenkron şok, ardından 2 dk CPR.
lib/course.dart:427	VF	Nabızsız polimorfik VT, VF gibi yönetilir: asenkron şok, ardından 2 dk CPR.	Nabızsız polimorfik VT, ventriküler fibrilasyon gibi yönetilir: asenkron şok, ardından 2 dk CPR.	Nabızsız polimorfik VT, ventricular fibrillation gibi yönetilir: asenkron şok, ardından 2 dk CPR.
lib/course.dart:427	VT	Pulseless polymorphic VT is managed like VF: an asynchronous shock, then 2 minutes of CPR.	Pulseless polymorphic ventriküler taşikardi is managed like VF: an asynchronous shock, then 2 minutes of CPR.	Pulseless polymorphic ventricular tachycardia is managed like VF: an asynchronous shock, then 2 minutes of CPR.
lib/course.dart:427	VF	Pulseless polymorphic VT is managed like VF: an asynchronous shock, then 2 minutes of CPR.	Pulseless polymorphic VT is managed like ventriküler fibrilasyon: an asynchronous shock, then 2 minutes of CPR.	Pulseless polymorphic VT is managed like ventricular fibrillation: an asynchronous shock, then 2 minutes of CPR.
lib/course.dart:428	PEA	Ağonal ritim nabızsızsa PEA gibi yönetilir: şok yok, CPR + adrenalin.	Ağonal ritim nabızsızsa nabızsız elektriksel aktivite gibi yönetilir: şok yok, CPR + adrenalin.	Ağonal ritim nabızsızsa pulseless electrical activity gibi yönetilir: şok yok, CPR + adrenalin.
lib/course.dart:428	PEA	A pulseless agonal rhythm is managed like PEA: no shock, CPR + epinephrine.	A pulseless agonal rhythm is managed like nabızsız elektriksel aktivite: no shock, CPR + epinephrine.	A pulseless agonal rhythm is managed like pulseless electrical activity: no shock, CPR + epinephrine.
lib/course.dart:430	PEA	Monitörde düzenli bir ritim var ama nabız yok: bu PEA’dır. Şok yok, CPR + adrenalin, H’ler ve T’ler.	Monitörde düzenli bir ritim var ama nabız yok: bu nabızsız elektriksel aktivite’dır. Şok yok, CPR + adrenalin, H’ler ve T’ler.	Monitörde düzenli bir ritim var ama nabız yok: bu pulseless electrical activity’dır. Şok yok, CPR + adrenalin, H’ler ve T’ler.
lib/course.dart:430	PEA	There is an organized rhythm but no pulse: this is PEA. No shock, CPR + epinephrine, the H\'s and T\'s.	There is an organized rhythm but no pulse: this is nabızsız elektriksel aktivite. No shock, CPR + epinephrine, the H\'s and T\'s.	There is an organized rhythm but no pulse: this is pulseless electrical activity. No shock, CPR + epinephrine, the H\'s and T\'s.
lib/course.dart:431	PEA	Nabızsız yavaş, geniş bir ritim PEA olarak yönetilir: şok yok, CPR + adrenalin.	Nabızsız yavaş, geniş bir ritim nabızsız elektriksel aktivite olarak yönetilir: şok yok, CPR + adrenalin.	Nabızsız yavaş, geniş bir ritim pulseless electrical activity olarak yönetilir: şok yok, CPR + adrenalin.
lib/course.dart:431	PEA	A slow, wide rhythm without a pulse is managed as PEA: no shock, CPR + epinephrine.	A slow, wide rhythm without a pulse is managed as nabızsız elektriksel aktivite: no shock, CPR + epinephrine.	A slow, wide rhythm without a pulse is managed as pulseless electrical activity: no shock, CPR + epinephrine.
lib/reminders.dart:28	VF	VF or VT? 🤔	ventriküler fibrilasyon or VT? 🤔	ventricular fibrillation or VT? 🤔
lib/reminders.dart:28	VT	VF or VT? 🤔	VF or ventriküler taşikardi? 🤔	VF or ventricular tachycardia? 🤔
lib/rhythm_comparison.dart:21	PEA	In the PEA example the patient is unresponsive and has no pulse. Interpret the strip alongside this finding.	In the nabızsız elektriksel aktivite example the patient is unresponsive and has no pulse. Interpret the strip alongside this finding.	In the pulseless electrical activity example the patient is unresponsive and has no pulse. Interpret the strip alongside this finding.
lib/rhythms.dart:241	NSR	NSR	normal sinüs ritmi	normal sinus rhythm
lib/rhythms.dart:273	SB	SB	sinüs bradikardisi	sinus bradycardia
lib/rhythms.dart:311	ST	ST	sinüs taşikardisi	sinus tachycardia
lib/rhythms.dart:343	SA	SA	sinüs aritmisi	sinus arrhythmia
lib/rhythms.dart:379	SP	SP	sinüs durması	sinus pause
lib/rhythms.dart:419	PAC	PAC	prematüre atriyal kontraksiyon	premature atrial contraction
lib/rhythms.dart:452	WAP	WAP	gezgin atriyal pacemaker	wandering atrial pacemaker
lib/rhythms.dart:485	MAT	MAT	multifokal atriyal taşikardi	multifocal atrial tachycardia
lib/rhythms.dart:526	AT	AT	atriyal taşikardi	atrial tachycardia
lib/rhythms.dart:576	AF	AF	atriyal fibrilasyon	atrial fibrillation
lib/rhythms.dart:628	AFL	AFL	atriyal flutter	atrial flutter
lib/rhythms.dart:673	SVT	SVT	supraventriküler taşikardi	supraventricular tachycardia
lib/rhythms.dart:716	JR	JR	junctional ritim	junctional rhythm
lib/rhythms.dart:754	PJC	PJC	prematüre junctional kontraksiyon	premature junctional contraction
lib/rhythms.dart:792	AJR	AJR	akselere junctional ritim	accelerated junctional rhythm
lib/rhythms.dart:832	PVC	PVC	prematüre ventriküler kontraksiyon	premature ventricular contraction
lib/rhythms.dart:865	VB	VB	ventriküler bigemini	ventricular bigeminy
lib/rhythms.dart:898	VTg	VTg	ventriküler trigemini	ventricular trigeminy
lib/rhythms.dart:936	NSVT	NSVT	kısa ventriküler taşikardi salvosu	non-sustained ventricular tachycardia
lib/rhythms.dart:969	IVR	IVR	idyoventriküler ritim	idioventricular rhythm
lib/rhythms.dart:1002	AIVR	AIVR	akselere idyoventriküler ritim	accelerated idioventricular rhythm
lib/rhythms.dart:1057	VT	VT	ventriküler taşikardi	ventricular tachycardia
lib/rhythms.dart:1105	PMVT	PMVT	polimorfik ventriküler taşikardi	polymorphic ventricular tachycardia
lib/rhythms.dart:1159	TdP	TdP	torsades de pointes	torsades de pointes
lib/rhythms.dart:1216	VF	VF	ventriküler fibrilasyon	ventricular fibrillation
lib/rhythms.dart:1255	ASYS	ASYS	asistoli	asystole
lib/rhythms.dart:1297	PEA	PEA	nabızsız elektriksel aktivite	pulseless electrical activity
lib/rhythms.dart:1337	AGON	AGON	ağonal ritim	agonal rhythm
lib/rhythms.dart:1377	AVB-1	AVB-1	birinci derece av blok	first-degree av block
lib/rhythms.dart:1521	AVB-3	AVB-3	tam av blok	complete av block
lib/rhythms.dart:1564	PM	PM	pacemaker ritmi	paced rhythm
lib/rhythms_en.dart:9	NSR	NSR	normal sinüs ritmi	normal sinus rhythm
lib/rhythms_en.dart:24	PEA	No treatment needed. But a normal rhythm on the monitor does not mean there is a pulse. Remember PEA.	No treatment needed. But a normal rhythm on the monitor does not mean there is a pulse. Remember nabızsız elektriksel aktivite.	No treatment needed. But a normal rhythm on the monitor does not mean there is a pulse. Remember pulseless electrical activity.
lib/rhythms_en.dart:35	SB	SB	sinüs bradikardisi	sinus bradycardia
lib/rhythms_en.dart:67	ST	ST	sinüs taşikardisi	sinus tachycardia
lib/rhythms_en.dart:93	SA	SA	sinüs aritmisi	sinus arrhythmia
lib/rhythms_en.dart:106	AF	Difference from AF: P waves are present and the irregularity is not random.	Difference from atriyal fibrilasyon: P waves are present and the irregularity is not random.	Difference from atrial fibrillation: P waves are present and the irregularity is not random.
lib/rhythms_en.dart:121	PAC	PAC	prematüre atriyal kontraksiyon	premature atrial contraction
lib/rhythms_en.dart:132	PVC	The beat comes early, followed by a pause that is usually not fully compensatory (shorter than after a PVC).	The beat comes early, followed by a pause that is usually not fully compensatory (shorter than after a prematüre ventriküler kontraksiyon).	The beat comes early, followed by a pause that is usually not fully compensatory (shorter than after a premature ventricular contraction).
lib/rhythms_en.dart:137	AF	Usually harmless. Frequent PACs can be a warning sign for AF or SVT, so look at triggers and symptoms.	Usually harmless. Frequent PACs can be a warning sign for atriyal fibrilasyon or SVT, so look at triggers and symptoms.	Usually harmless. Frequent PACs can be a warning sign for atrial fibrillation or SVT, so look at triggers and symptoms.
lib/rhythms_en.dart:137	SVT	Usually harmless. Frequent PACs can be a warning sign for AF or SVT, so look at triggers and symptoms.	Usually harmless. Frequent PACs can be a warning sign for AF or supraventriküler taşikardi, so look at triggers and symptoms.	Usually harmless. Frequent PACs can be a warning sign for AF or supraventricular tachycardia, so look at triggers and symptoms.
lib/rhythms_en.dart:141	PAC	The early beat in a PAC usually has a narrow QRS.	The early beat in a prematüre atriyal kontraksiyon usually has a narrow QRS.	The early beat in a premature atrial contraction usually has a narrow QRS.
lib/rhythms_en.dart:142	PAC	The early beat in a PAC has a wide, odd-shaped QRS.	The early beat in a prematüre atriyal kontraksiyon has a wide, odd-shaped QRS.	The early beat in a premature atrial contraction has a wide, odd-shaped QRS.
lib/rhythms_en.dart:148	MAT	MAT	multifokal atriyal taşikardi	multifocal atrial tachycardia
lib/rhythms_en.dart:161	AF	Difference from AF: P waves exist, each one just looks different.	Difference from atriyal fibrilasyon: P waves exist, each one just looks different.	Difference from atrial fibrillation: P waves exist, each one just looks different.
lib/rhythms_en.dart:167	MAT	In MAT at least three different P wave shapes are seen.	In multifokal atriyal taşikardi at least three different P wave shapes are seen.	In multifocal atrial tachycardia at least three different P wave shapes are seen.
lib/rhythms_en.dart:168	MAT	In MAT no P wave is ever seen.	In multifokal atriyal taşikardi no P wave is ever seen.	In multifocal atrial tachycardia no P wave is ever seen.
lib/rhythms_en.dart:174	AF	AF	atriyal fibrilasyon	atrial fibrillation
lib/rhythms_en.dart:187	AF	When the rate is uncontrolled it is called AF with rapid ventricular response.	When the rate is uncontrolled it is called atriyal fibrilasyon with rapid ventricular response.	When the rate is uncontrolled it is called atrial fibrillation with rapid ventricular response.
lib/rhythms_en.dart:193	AF	In AF the R-R intervals are irregularly irregular.	In atriyal fibrilasyon the R-R intervals are irregularly irregular.	In atrial fibrillation the R-R intervals are irregularly irregular.
lib/rhythms_en.dart:194	AF	In AF there is a clear P wave before every QRS.	In atriyal fibrilasyon there is a clear P wave before every QRS.	In atrial fibrillation there is a clear P wave before every QRS.
lib/rhythms_en.dart:197	AF	The pulse is 150 and irregular, blood pressure 75/40, with chest pain and confusion. The monitor shows AF. What is your approach?	The pulse is 150 and irregular, blood pressure 75/40, with chest pain and confusion. The monitor shows atriyal fibrilasyon. What is your approach?	The pulse is 150 and irregular, blood pressure 75/40, with chest pain and confusion. The monitor shows atrial fibrillation. What is your approach?
lib/rhythms_en.dart:205	AFL	AFL	atriyal flutter	atrial flutter
lib/rhythms_en.dart:218	SVT	With 2:1 conduction the ventricular rate is ~150 and it gets confused with SVT.	With 2:1 conduction the ventricular rate is ~150 and it gets confused with supraventriküler taşikardi.	With 2:1 conduction the ventricular rate is ~150 and it gets confused with supraventricular tachycardia.
lib/rhythms_en.dart:233	SVT	SVT	supraventriküler taşikardi	supraventricular tachycardia
lib/rhythms_en.dart:253	SVT	SVT starts suddenly and ends suddenly.	supraventriküler taşikardi starts suddenly and ends suddenly.	supraventricular tachycardia starts suddenly and ends suddenly.
lib/rhythms_en.dart:254	SVT	SVT is clearly irregular.	supraventriküler taşikardi is clearly irregular.	supraventricular tachycardia is clearly irregular.
lib/rhythms_en.dart:259	SVT	In stable SVT the first step is a vagal maneuver, then adenosine (rapid IV bolus) if it fails. If unstable, synchronized cardioversion.	In stable supraventriküler taşikardi the first step is a vagal maneuver, then adenosine (rapid IV bolus) if it fails. If unstable, synchronized cardioversion.	In stable supraventricular tachycardia the first step is a vagal maneuver, then adenosine (rapid IV bolus) if it fails. If unstable, synchronized cardioversion.
lib/rhythms_en.dart:265	JR	JR	junctional ritim	junctional rhythm
lib/rhythms_en.dart:294	PVC	PVC	prematüre ventriküler kontraksiyon	premature ventricular contraction
lib/rhythms_en.dart:310	PVC	An occasional PVC is usually harmless. Three or more in a row = VT. In acute MI, frequent PVCs and the "R on T" phenomenon carry a risk of VT/VF.	An occasional prematüre ventriküler kontraksiyon is usually harmless. Three or more in a row = VT. In acute MI, frequent PVCs and the "R on T" phenomenon carry a risk of VT/VF.	An occasional premature ventricular contraction is usually harmless. Three or more in a row = VT. In acute MI, frequent PVCs and the "R on T" phenomenon carry a risk of VT/VF.
lib/rhythms_en.dart:310	VT	An occasional PVC is usually harmless. Three or more in a row = VT. In acute MI, frequent PVCs and the "R on T" phenomenon carry a risk of VT/VF.	An occasional PVC is usually harmless. Three or more in a row = ventriküler taşikardi. In acute MI, frequent PVCs and the "R on T" phenomenon carry a risk of VT/VF.	An occasional PVC is usually harmless. Three or more in a row = ventricular tachycardia. In acute MI, frequent PVCs and the "R on T" phenomenon carry a risk of VT/VF.
lib/rhythms_en.dart:310	VT	An occasional PVC is usually harmless. Three or more in a row = VT. In acute MI, frequent PVCs and the "R on T" phenomenon carry a risk of VT/VF.	An occasional PVC is usually harmless. Three or more in a row = VT. In acute MI, frequent PVCs and the "R on T" phenomenon carry a risk of ventriküler taşikardi/VF.	An occasional PVC is usually harmless. Three or more in a row = VT. In acute MI, frequent PVCs and the "R on T" phenomenon carry a risk of ventricular tachycardia/VF.
lib/rhythms_en.dart:310	VF	An occasional PVC is usually harmless. Three or more in a row = VT. In acute MI, frequent PVCs and the "R on T" phenomenon carry a risk of VT/VF.	An occasional PVC is usually harmless. Three or more in a row = VT. In acute MI, frequent PVCs and the "R on T" phenomenon carry a risk of VT/ventriküler fibrilasyon.	An occasional PVC is usually harmless. Three or more in a row = VT. In acute MI, frequent PVCs and the "R on T" phenomenon carry a risk of VT/ventricular fibrillation.
lib/rhythms_en.dart:314	PVC	The QRS of a PVC is wide.	The QRS of a prematüre ventriküler kontraksiyon is wide.	The QRS of a premature ventricular contraction is wide.
lib/rhythms_en.dart:315	PVC	A PVC is always preceded by a normal P wave.	A prematüre ventriküler kontraksiyon is always preceded by a normal P wave.	A premature ventricular contraction is always preceded by a normal P wave.
lib/rhythms_en.dart:321	VB	VB	ventriküler bigemini	ventricular bigeminy
lib/rhythms_en.dart:324	PVC	Regularly irregular (normal, PVC, normal, PVC)	Regularly irregular (normal, prematüre ventriküler kontraksiyon, normal, PVC)	Regularly irregular (normal, premature ventricular contraction, normal, PVC)
lib/rhythms_en.dart:324	PVC	Regularly irregular (normal, PVC, normal, PVC)	Regularly irregular (normal, PVC, normal, prematüre ventriküler kontraksiyon)	Regularly irregular (normal, PVC, normal, premature ventricular contraction)
lib/rhythms_en.dart:329	PVC	Every normal beat is followed by a PVC: narrow, wide, narrow, wide.	Every normal beat is followed by a prematüre ventriküler kontraksiyon: narrow, wide, narrow, wide.	Every normal beat is followed by a premature ventricular contraction: narrow, wide, narrow, wide.
lib/rhythms_en.dart:330	PVC	One narrow and one wide QRS alternate, every normal beat is followed by a PVC.	One narrow and one wide QRS alternate, every normal beat is followed by a prematüre ventriküler kontraksiyon.	One narrow and one wide QRS alternate, every normal beat is followed by a premature ventricular contraction.
lib/rhythms_en.dart:332	PVC	Every second beat is a PVC.	Every second beat is a prematüre ventriküler kontraksiyon.	Every second beat is a premature ventricular contraction.
lib/rhythms_en.dart:333	PVC	If every third beat is a PVC, it is called trigeminy.	If every third beat is a prematüre ventriküler kontraksiyon, it is called trigeminy.	If every third beat is a premature ventricular contraction, it is called trigeminy.
lib/rhythms_en.dart:341	PVC	In ventricular bigeminy every normal beat is followed by a PVC.	In ventricular bigeminy every normal beat is followed by a prematüre ventriküler kontraksiyon.	In ventricular bigeminy every normal beat is followed by a premature ventricular contraction.
lib/rhythms_en.dart:348	IVR	IVR	idyoventriküler ritim	idioventricular rhythm
lib/rhythms_en.dart:361	AIVR	At 40-100 bpm it is called accelerated idioventricular rhythm (AIVR).	At 40-100 bpm it is called accelerated idioventricular rhythm (akselere idyoventriküler ritim).	At 40-100 bpm it is called accelerated idioventricular rhythm (accelerated idioventricular rhythm).
lib/rhythms_en.dart:364	PEA	Pulse first: if there is no pulse, manage it as PEA (CPR + epinephrine, no shock). With a pulse and symptoms, follow the bradycardia algorithm (atropine, transcutaneous pacing). Do not give antiarrhythmics.	Pulse first: if there is no pulse, manage it as nabızsız elektriksel aktivite (CPR + epinephrine, no shock). With a pulse and symptoms, follow the bradycardia algorithm (atropine, transcutaneous pacing). Do not give antiarrhythmics.	Pulse first: if there is no pulse, manage it as pulseless electrical activity (CPR + epinephrine, no shock). With a pulse and symptoms, follow the bradycardia algorithm (atropine, transcutaneous pacing). Do not give antiarrhythmics.
lib/rhythms_en.dart:375	VT	VT	ventriküler taşikardi	ventricular tachycardia
lib/rhythms_en.dart:386	VT	3 or more PVCs in a row at a rate over 100 = VT.	3 or more PVCs in a row at a rate over 100 = ventriküler taşikardi.	3 or more PVCs in a row at a rate over 100 = ventricular tachycardia.
lib/rhythms_en.dart:387	VT	Treat a wide-complex tachycardia as VT until proven otherwise.	Treat a wide-complex tachycardia as ventriküler taşikardi until proven otherwise.	Treat a wide-complex tachycardia as ventricular tachycardia until proven otherwise.
lib/rhythms_en.dart:389	VT	Pulseless VT is treated like VF: defibrillation.	Pulseless ventriküler taşikardi is treated like VF: defibrillation.	Pulseless ventricular tachycardia is treated like VF: defibrillation.
lib/rhythms_en.dart:389	VF	Pulseless VT is treated like VF: defibrillation.	Pulseless VT is treated like ventriküler fibrilasyon: defibrillation.	Pulseless VT is treated like ventricular fibrillation: defibrillation.
lib/rhythms_en.dart:391	VT	For monomorphic VT: if pulseless, start CPR and defibrillate. With a pulse and hemodynamic instability, use synchronized cardioversion. If stable, consider medication and seek expert support.	For monomorphic ventriküler taşikardi: if pulseless, start CPR and defibrillate. With a pulse and hemodynamic instability, use synchronized cardioversion. If stable, consider medication and seek expert support.	For monomorphic ventricular tachycardia: if pulseless, start CPR and defibrillate. With a pulse and hemodynamic instability, use synchronized cardioversion. If stable, consider medication and seek expert support.
lib/rhythms_en.dart:395	VT	Pulseless VT is treated with asynchronous defibrillation.	Pulseless ventriküler taşikardi is treated with asynchronous defibrillation.	Pulseless ventricular tachycardia is treated with asynchronous defibrillation.
lib/rhythms_en.dart:396	VT	In VT the QRS complexes are narrow.	In ventriküler taşikardi the QRS complexes are narrow.	In ventricular tachycardia the QRS complexes are narrow.
lib/rhythms_en.dart:399	VT	The patient is unconscious, not breathing, and has no pulse. The monitor shows a fast, wide, regular rhythm (VT). What do you do first?	The patient is unconscious, not breathing, and has no pulse. The monitor shows a fast, wide, regular rhythm (ventriküler taşikardi). What do you do first?	The patient is unconscious, not breathing, and has no pulse. The monitor shows a fast, wide, regular rhythm (ventricular tachycardia). What do you do first?
lib/rhythms_en.dart:401	VT	Pulseless VT is managed like VF: high-quality CPR and asynchronous defibrillation.	Pulseless ventriküler taşikardi is managed like VF: high-quality CPR and asynchronous defibrillation.	Pulseless ventricular tachycardia is managed like VF: high-quality CPR and asynchronous defibrillation.
lib/rhythms_en.dart:401	VF	Pulseless VT is managed like VF: high-quality CPR and asynchronous defibrillation.	Pulseless VT is managed like ventriküler fibrilasyon: high-quality CPR and asynchronous defibrillation.	Pulseless VT is managed like ventricular fibrillation: high-quality CPR and asynchronous defibrillation.
lib/rhythms_en.dart:407	TdP	TdP	torsades de pointes	torsades de pointes
lib/rhythms_en.dart:421	VF	It can degenerate into VF.	It can degenerate into ventriküler fibrilasyon.	It can degenerate into ventricular fibrillation.
lib/rhythms_en.dart:441	VF	VF	ventriküler fibrilasyon	ventricular fibrillation
lib/rhythms_en.dart:453	VF	It can be coarse or fine VF.	It can be coarse or fine ventriküler fibrilasyon.	It can be coarse or fine ventricular fibrillation.
lib/rhythms_en.dart:457	VF	Immediate CPR + asynchronous defibrillation. After each shock, 2 minutes of CPR, then a rhythm check. Epinephrine after the second shock; amiodarone or lidocaine if VF persists.	Immediate CPR + asynchronous defibrillation. After each shock, 2 minutes of CPR, then a rhythm check. Epinephrine after the second shock; amiodarone or lidocaine if ventriküler fibrilasyon persists.	Immediate CPR + asynchronous defibrillation. After each shock, 2 minutes of CPR, then a rhythm check. Epinephrine after the second shock; amiodarone or lidocaine if ventricular fibrillation persists.
lib/rhythms_en.dart:461	VF	Defibrillation (a shock) is indicated in VF.	Defibrillation (a shock) is indicated in ventriküler fibrilasyon.	Defibrillation (a shock) is indicated in ventricular fibrillation.
lib/rhythms_en.dart:462	VF	In VF the patient usually has a pulse.	In ventriküler fibrilasyon the patient usually has a pulse.	In ventricular fibrillation the patient usually has a pulse.
lib/rhythms_en.dart:473	ASYS	ASYS	asistoli	asystole
lib/rhythms_en.dart:504	PEA	PEA	nabızsız elektriksel aktivite	pulseless electrical activity
lib/rhythms_en.dart:525	PEA	In PEA an organized rhythm can be seen on the monitor but no pulse is felt.	In nabızsız elektriksel aktivite an organized rhythm can be seen on the monitor but no pulse is felt.	In pulseless electrical activity an organized rhythm can be seen on the monitor but no pulse is felt.
lib/rhythms_en.dart:526	PEA	PEA is a shockable rhythm.	nabızsız elektriksel aktivite is a shockable rhythm.	pulseless electrical activity is a shockable rhythm.
lib/rhythms_en.dart:530	PEA	PEA	nabızsız elektriksel aktivite	pulseless electrical activity
lib/rhythms_en.dart:530	VF	VF	ventriküler fibrilasyon	ventricular fibrillation
lib/rhythms_en.dart:530	SVT	SVT	supraventriküler taşikardi	supraventricular tachycardia
lib/rhythms_en.dart:531	PEA	Organized rhythm + no pulse = PEA. Always look at the patient and check the pulse, not just the monitor.	Organized rhythm + no pulse = nabızsız elektriksel aktivite. Always look at the patient and check the pulse, not just the monitor.	Organized rhythm + no pulse = pulseless electrical activity. Always look at the patient and check the pulse, not just the monitor.
lib/rhythms_en.dart:539	AVB-1	AVB-1	birinci derece av blok	first-degree av block
lib/rhythms_en.dart:619	AVB-3	AVB-3	tam av blok	complete av block
lib/rhythms_en.dart:651	PM	PM	pacemaker ritmi	paced rhythm
assets/i18n/ar.json:1	PVC	غير منتظم بانتظام (طبيعية، PVC، طبيعية، PVC)	غير منتظم بانتظام (طبيعية، prematüre ventriküler kontraksiyon، طبيعية، PVC)	غير منتظم بانتظام (طبيعية، premature ventricular contraction، طبيعية، PVC)
assets/i18n/ar.json:1	PVC	غير منتظم بانتظام (طبيعية، PVC، طبيعية، PVC)	غير منتظم بانتظام (طبيعية، PVC، طبيعية، prematüre ventriküler kontraksiyon)	غير منتظم بانتظام (طبيعية، PVC، طبيعية، premature ventricular contraction)
assets/i18n/ar.json:1	VT	تسرع القلب البطيني أحادي الشكل: VT بلا نبض: إنعاش قلبي رئوي + إزالة رجفان غير متزامنة. ومع وجود نبض لكن غير مستقر: تقويم النظم الكهربائي المتزامن. المستقر: دواء ودعم خبير.	تسرع القلب البطيني أحادي الشكل: ventriküler taşikardi بلا نبض: إنعاش قلبي رئوي + إزالة رجفان غير متزامنة. ومع وجود نبض لكن غير مستقر: تقويم النظم الكهربائي المتزامن. المستقر: دواء ودعم خبير.	تسرع القلب البطيني أحادي الشكل: ventricular tachycardia بلا نبض: إنعاش قلبي رئوي + إزالة رجفان غير متزامنة. ومع وجود نبض لكن غير مستقر: تقويم النظم الكهربائي المتزامن. المستقر: دواء ودعم خبير.
assets/i18n/ar.json:1	PEA	PEA	nabızsız elektriksel aktivite	pulseless electrical activity
assets/i18n/ar.json:1	PAC	غير ضار عادة. PAC المتكررة قد تكون إنذارًا لـ AF أو SVT، فابحث عن المحفزات والأعراض.	غير ضار عادة. prematüre atriyal kontraksiyon المتكررة قد تكون إنذارًا لـ AF أو SVT، فابحث عن المحفزات والأعراض.	غير ضار عادة. premature atrial contraction المتكررة قد تكون إنذارًا لـ AF أو SVT، فابحث عن المحفزات والأعراض.
assets/i18n/ar.json:1	AF	غير ضار عادة. PAC المتكررة قد تكون إنذارًا لـ AF أو SVT، فابحث عن المحفزات والأعراض.	غير ضار عادة. PAC المتكررة قد تكون إنذارًا لـ atriyal fibrilasyon أو SVT، فابحث عن المحفزات والأعراض.	غير ضار عادة. PAC المتكررة قد تكون إنذارًا لـ atrial fibrillation أو SVT، فابحث عن المحفزات والأعراض.
assets/i18n/ar.json:1	SVT	غير ضار عادة. PAC المتكررة قد تكون إنذارًا لـ AF أو SVT، فابحث عن المحفزات والأعراض.	غير ضار عادة. PAC المتكررة قد تكون إنذارًا لـ AF أو supraventriküler taşikardi، فابحث عن المحفزات والأعراض.	غير ضار عادة. PAC المتكررة قد تكون إنذارًا لـ AF أو supraventricular tachycardia، فابحث عن المحفزات والأعراض.
assets/i18n/ar.json:1	SVT	مع توصيل 2:1 يكون معدل البطينين ~150 ويُخلط مع SVT.	مع توصيل 2:1 يكون معدل البطينين ~150 ويُخلط مع supraventriküler taşikardi.	مع توصيل 2:1 يكون معدل البطينين ~150 ويُخلط مع supraventricular tachycardia.
assets/i18n/ar.json:1	VF	إنعاش قلبي رئوي فوري + إزالة رجفان غير متزامنة. بعد كل صدمة دقيقتان من الإنعاش ثم فحص النظم. الإبينفرين بعد الصدمة الثانية؛ والأميودارون أو الليدوكائين إذا استمر VF.	إنعاش قلبي رئوي فوري + إزالة رجفان غير متزامنة. بعد كل صدمة دقيقتان من الإنعاش ثم فحص النظم. الإبينفرين بعد الصدمة الثانية؛ والأميودارون أو الليدوكائين إذا استمر ventriküler fibrilasyon.	إنعاش قلبي رئوي فوري + إزالة رجفان غير متزامنة. بعد كل صدمة دقيقتان من الإنعاش ثم فحص النظم. الإبينفرين بعد الصدمة الثانية؛ والأميودارون أو الليدوكائين إذا استمر ventricular fibrillation.
assets/i18n/ar.json:1	AIVR	عند 40-100 نبضة/دقيقة يسمى النظم البطيني الذاتي المتسارع (AIVR).	عند 40-100 نبضة/دقيقة يسمى النظم البطيني الذاتي المتسارع (akselere idyoventriküler ritim).	عند 40-100 نبضة/دقيقة يسمى النظم البطيني الذاتي المتسارع (accelerated idioventricular rhythm).
assets/i18n/ar.json:1	IVR	IVR	idyoventriküler ritim	idioventricular rhythm
assets/i18n/ar.json:1	SVT	SVT	supraventriküler taşikardi	supraventricular tachycardia
assets/i18n/ar.json:1	VT	تسرع القلب البطيني (VT) بلا نبض يُدبَّر مثل الرجفان البطيني: صدمة غير متزامنة، ثم دقيقتان من الإنعاش القلبي الرئوي.	تسرع القلب البطيني (ventriküler taşikardi) بلا نبض يُدبَّر مثل الرجفان البطيني: صدمة غير متزامنة، ثم دقيقتان من الإنعاش القلبي الرئوي.	تسرع القلب البطيني (ventricular tachycardia) بلا نبض يُدبَّر مثل الرجفان البطيني: صدمة غير متزامنة، ثم دقيقتان من الإنعاش القلبي الرئوي.
assets/i18n/ar.json:1	ASYS	ASYS	asistoli	asystole
assets/i18n/ar.json:1	VF	VF أم VT؟ 🤔	ventriküler fibrilasyon أم VT؟ 🤔	ventricular fibrillation أم VT؟ 🤔
assets/i18n/ar.json:1	VT	VF أم VT؟ 🤔	VF أم ventriküler taşikardi؟ 🤔	VF أم ventricular tachycardia؟ 🤔
assets/i18n/ar.json:1	VT	في VT تكون معقدات QRS ضيقة.	في ventriküler taşikardi تكون معقدات QRS ضيقة.	في ventricular tachycardia تكون معقدات QRS ضيقة.
assets/i18n/ar.json:1	PVC	QRS في PVC عريض.	QRS في prematüre ventriküler kontraksiyon عريض.	QRS في premature ventricular contraction عريض.
assets/i18n/ar.json:1	PM	PM	pacemaker ritmi	paced rhythm
assets/i18n/ar.json:1	PAC	الكافيين والتوتر وقلة النوم قد تزيد PAC.	الكافيين والتوتر وقلة النوم قد تزيد prematüre atriyal kontraksiyon.	الكافيين والتوتر وقلة النوم قد تزيد premature atrial contraction.
assets/i18n/ar.json:1	PAC	النبضة المبكرة في PAC لها QRS عريض غريب الشكل.	النبضة المبكرة في prematüre atriyal kontraksiyon لها QRS عريض غريب الشكل.	النبضة المبكرة في premature atrial contraction لها QRS عريض غريب الشكل.
assets/i18n/ar.json:1	MAT	MAT	multifokal atriyal taşikardi	multifocal atrial tachycardia
assets/i18n/ar.json:1	VT	عامل التسرع بـ QRS عريض على أنه VT حتى يثبت العكس.	عامل التسرع بـ QRS عريض على أنه ventriküler taşikardi حتى يثبت العكس.	عامل التسرع بـ QRS عريض على أنه ventricular tachycardia حتى يثبت العكس.
assets/i18n/ar.json:1	AF	AF	atriyal fibrilasyon	atrial fibrillation
assets/i18n/ar.json:1	PEA	في PEA يُرى نظم منظم على الشاشة لكن لا يُجَس نبض.	في nabızsız elektriksel aktivite يُرى نظم منظم على الشاشة لكن لا يُجَس نبض.	في pulseless electrical activity يُرى نظم منظم على الشاشة لكن لا يُجَس نبض.
assets/i18n/ar.json:1	VF	إزالة الرجفان (الصدمة) مستطبّة في VF.	إزالة الرجفان (الصدمة) مستطبّة في ventriküler fibrilasyon.	إزالة الرجفان (الصدمة) مستطبّة في ventricular fibrillation.
assets/i18n/ar.json:1	VF	قد يتحول إلى VF.	قد يتحول إلى ventriküler fibrilasyon.	قد يتحول إلى ventricular fibrillation.
assets/i18n/ar.json:1	TdP	TdP	torsades de pointes	torsades de pointes
assets/i18n/ar.json:1	MAT	في MAT تُرى ثلاثة أشكال مختلفة على الأقل لموجة P.	في multifokal atriyal taşikardi تُرى ثلاثة أشكال مختلفة على الأقل لموجة P.	في multifocal atrial tachycardia تُرى ثلاثة أشكال مختلفة على الأقل لموجة P.
assets/i18n/ar.json:1	PEA	النبض أولًا: إذا لم يوجد نبض فدبّره كـ PEA (إنعاش قلبي رئوي + إبينفرين، بلا صدمة). ومع وجود نبض وأعراض فاتبع خوارزمية بطء القلب (الأتروبين، التنظيم عبر الجلد). لا تعطِ مضادات اضطراب النظم.	النبض أولًا: إذا لم يوجد نبض فدبّره كـ nabızsız elektriksel aktivite (إنعاش قلبي رئوي + إبينفرين، بلا صدمة). ومع وجود نبض وأعراض فاتبع خوارزمية بطء القلب (الأتروبين، التنظيم عبر الجلد). لا تعطِ مضادات اضطراب النظم.	النبض أولًا: إذا لم يوجد نبض فدبّره كـ pulseless electrical activity (إنعاش قلبي رئوي + إبينفرين، بلا صدمة). ومع وجود نبض وأعراض فاتبع خوارزمية بطء القلب (الأتروبين، التنظيم عبر الجلد). لا تعطِ مضادات اضطراب النظم.
assets/i18n/ar.json:1	VT	VT بلا نبض يُعالج بإزالة الرجفان غير المتزامنة.	ventriküler taşikardi بلا نبض يُعالج بإزالة الرجفان غير المتزامنة.	ventricular tachycardia بلا نبض يُعالج بإزالة الرجفان غير المتزامنة.
assets/i18n/ar.json:1	PVC	3 PVC أو أكثر متتالية بمعدل فوق 100 = VT.	3 prematüre ventriküler kontraksiyon أو أكثر متتالية بمعدل فوق 100 = VT.	3 premature ventricular contraction أو أكثر متتالية بمعدل فوق 100 = VT.
assets/i18n/ar.json:1	VT	3 PVC أو أكثر متتالية بمعدل فوق 100 = VT.	3 PVC أو أكثر متتالية بمعدل فوق 100 = ventriküler taşikardi.	3 PVC أو أكثر متتالية بمعدل فوق 100 = ventricular tachycardia.
assets/i18n/ar.json:1	JR	JR	junctional ritim	junctional rhythm
assets/i18n/ar.json:1	SVT	SVT غير منتظم بوضوح.	supraventriküler taşikardi غير منتظم بوضوح.	supraventricular tachycardia غير منتظم بوضوح.
assets/i18n/ar.json:1	AF	في AF توجد موجة P واضحة قبل كل QRS.	في atriyal fibrilasyon توجد موجة P واضحة قبل كل QRS.	في atrial fibrillation توجد موجة P واضحة قبل كل QRS.
assets/i18n/ar.json:1	PVC	قد لا تُحَس PVC كنبض: قد يكون المعدل المجسوس أقل من معدل الشاشة.	قد لا تُحَس prematüre ventriküler kontraksiyon كنبض: قد يكون المعدل المجسوس أقل من معدل الشاشة.	قد لا تُحَس premature ventricular contraction كنبض: قد يكون المعدل المجسوس أقل من معدل الشاشة.
assets/i18n/ar.json:1	SB	SB	sinüs bradikardisi	sinus bradycardia
assets/i18n/ar.json:1	SA	SA	sinüs aritmisi	sinus arrhythmia
assets/i18n/ar.json:1	PEA	نظم منظم + بلا نبض = PEA. انظر دائمًا إلى المريض وافحص النبض، لا الشاشة فقط.	نظم منظم + بلا نبض = nabızsız elektriksel aktivite. انظر دائمًا إلى المريض وافحص النبض، لا الشاشة فقط.	نظم منظم + بلا نبض = pulseless electrical activity. انظر دائمًا إلى المريض وافحص النبض، لا الشاشة فقط.
assets/i18n/ar.json:1	PVC	تسبق PVC دائمًا موجة P طبيعية.	تسبق prematüre ventriküler kontraksiyon دائمًا موجة P طبيعية.	تسبق premature ventricular contraction دائمًا موجة P طبيعية.
assets/i18n/ar.json:1	AF	عندما لا يُضبط المعدل يسمى AF مع استجابة بطينية سريعة.	عندما لا يُضبط المعدل يسمى atriyal fibrilasyon مع استجابة بطينية سريعة.	عندما لا يُضبط المعدل يسمى atrial fibrillation مع استجابة بطينية سريعة.
assets/i18n/ar.json:1	AF	الفرق عن AF: موجات P موجودة، لكن كلًّا منها يبدو مختلفًا.	الفرق عن atriyal fibrilasyon: موجات P موجودة، لكن كلًّا منها يبدو مختلفًا.	الفرق عن atrial fibrillation: موجات P موجودة، لكن كلًّا منها يبدو مختلفًا.
assets/i18n/ar.json:1	PVC	PVC العرضي غير ضار عادة. ثلاثة أو أكثر متتالية = VT. في احتشاء العضلة القلبية الحاد، PVC المتكررة وظاهرة «R على T» تحمل خطر VT/VF.	prematüre ventriküler kontraksiyon العرضي غير ضار عادة. ثلاثة أو أكثر متتالية = VT. في احتشاء العضلة القلبية الحاد، PVC المتكررة وظاهرة «R على T» تحمل خطر VT/VF.	premature ventricular contraction العرضي غير ضار عادة. ثلاثة أو أكثر متتالية = VT. في احتشاء العضلة القلبية الحاد، PVC المتكررة وظاهرة «R على T» تحمل خطر VT/VF.
assets/i18n/ar.json:1	VT	PVC العرضي غير ضار عادة. ثلاثة أو أكثر متتالية = VT. في احتشاء العضلة القلبية الحاد، PVC المتكررة وظاهرة «R على T» تحمل خطر VT/VF.	PVC العرضي غير ضار عادة. ثلاثة أو أكثر متتالية = ventriküler taşikardi. في احتشاء العضلة القلبية الحاد، PVC المتكررة وظاهرة «R على T» تحمل خطر VT/VF.	PVC العرضي غير ضار عادة. ثلاثة أو أكثر متتالية = ventricular tachycardia. في احتشاء العضلة القلبية الحاد، PVC المتكررة وظاهرة «R على T» تحمل خطر VT/VF.
assets/i18n/ar.json:1	PVC	PVC العرضي غير ضار عادة. ثلاثة أو أكثر متتالية = VT. في احتشاء العضلة القلبية الحاد، PVC المتكررة وظاهرة «R على T» تحمل خطر VT/VF.	PVC العرضي غير ضار عادة. ثلاثة أو أكثر متتالية = VT. في احتشاء العضلة القلبية الحاد، prematüre ventriküler kontraksiyon المتكررة وظاهرة «R على T» تحمل خطر VT/VF.	PVC العرضي غير ضار عادة. ثلاثة أو أكثر متتالية = VT. في احتشاء العضلة القلبية الحاد، premature ventricular contraction المتكررة وظاهرة «R على T» تحمل خطر VT/VF.
assets/i18n/ar.json:1	VT	PVC العرضي غير ضار عادة. ثلاثة أو أكثر متتالية = VT. في احتشاء العضلة القلبية الحاد، PVC المتكررة وظاهرة «R على T» تحمل خطر VT/VF.	PVC العرضي غير ضار عادة. ثلاثة أو أكثر متتالية = VT. في احتشاء العضلة القلبية الحاد، PVC المتكررة وظاهرة «R على T» تحمل خطر ventriküler taşikardi/VF.	PVC العرضي غير ضار عادة. ثلاثة أو أكثر متتالية = VT. في احتشاء العضلة القلبية الحاد، PVC المتكررة وظاهرة «R على T» تحمل خطر ventricular tachycardia/VF.
assets/i18n/ar.json:1	VF	PVC العرضي غير ضار عادة. ثلاثة أو أكثر متتالية = VT. في احتشاء العضلة القلبية الحاد، PVC المتكررة وظاهرة «R على T» تحمل خطر VT/VF.	PVC العرضي غير ضار عادة. ثلاثة أو أكثر متتالية = VT. في احتشاء العضلة القلبية الحاد، PVC المتكررة وظاهرة «R على T» تحمل خطر VT/ventriküler fibrilasyon.	PVC العرضي غير ضار عادة. ثلاثة أو أكثر متتالية = VT. في احتشاء العضلة القلبية الحاد، PVC المتكررة وظاهرة «R على T» تحمل خطر VT/ventricular fibrillation.
assets/i18n/ar.json:1	AF	في AF تكون فترات R-R غير منتظمة كليًا.	في atriyal fibrilasyon تكون فترات R-R غير منتظمة كليًا.	في atrial fibrillation تكون فترات R-R غير منتظمة كليًا.
assets/i18n/ar.json:1	VB	VB	ventriküler bigemini	ventricular bigeminy
assets/i18n/ar.json:1	VF	VF	ventriküler fibrilasyon	ventricular fibrillation
assets/i18n/ar.json:1	ST	ST	sinüs taşikardisi	sinus tachycardia
assets/i18n/ar.json:1	PVC	PVC وVT وTdP وIVR والناظمة	prematüre ventriküler kontraksiyon وVT وTdP وIVR والناظمة	premature ventricular contraction وVT وTdP وIVR والناظمة
assets/i18n/ar.json:1	AF	النبض 150 وغير منتظم، وضغط الدم 75/40، مع ألم صدر وارتباك. تُظهر الشاشة AF. ما نهجك؟	النبض 150 وغير منتظم، وضغط الدم 75/40، مع ألم صدر وارتباك. تُظهر الشاشة atriyal fibrilasyon. ما نهجك؟	النبض 150 وغير منتظم، وضغط الدم 75/40، مع ألم صدر وارتباك. تُظهر الشاشة atrial fibrillation. ما نهجك؟
assets/i18n/ar.json:1	SVT	يبدأ SVT فجأة وينتهي فجأة.	يبدأ supraventriküler taşikardi فجأة وينتهي فجأة.	يبدأ supraventricular tachycardia فجأة وينتهي فجأة.
assets/i18n/ar.json:1	VT	VT	ventriküler taşikardi	ventricular tachycardia
assets/i18n/ar.json:1	PVC	كل نبضة ثانية هي PVC.	كل نبضة ثانية هي prematüre ventriküler kontraksiyon.	كل نبضة ثانية هي premature ventricular contraction.
assets/i18n/ar.json:1	PVC	تتبع كل نبضة طبيعية PVC: ضيق، عريض، ضيق، عريض.	تتبع كل نبضة طبيعية prematüre ventriküler kontraksiyon: ضيق، عريض، ضيق، عريض.	تتبع كل نبضة طبيعية premature ventricular contraction: ضيق، عريض، ضيق، عريض.
assets/i18n/ar.json:1	VT	المريض فاقد الوعي، لا يتنفس، وبلا نبض. تُظهر الشاشة نظمًا سريعًا وعريضًا ومنتظمًا (VT). ماذا تفعل أولًا؟	المريض فاقد الوعي، لا يتنفس، وبلا نبض. تُظهر الشاشة نظمًا سريعًا وعريضًا ومنتظمًا (ventriküler taşikardi). ماذا تفعل أولًا؟	المريض فاقد الوعي، لا يتنفس، وبلا نبض. تُظهر الشاشة نظمًا سريعًا وعريضًا ومنتظمًا (ventricular tachycardia). ماذا تفعل أولًا؟
assets/i18n/ar.json:1	PAC	PAC	prematüre atriyal kontraksiyon	premature atrial contraction
assets/i18n/ar.json:1	PVC	اثنتان من PVC متتاليتان تسميان زوجًا.	اثنتان من prematüre ventriküler kontraksiyon متتاليتان تسميان زوجًا.	اثنتان من premature ventricular contraction متتاليتان تسميان زوجًا.
assets/i18n/ar.json:1	NSR	NSR	normal sinüs ritmi	normal sinus rhythm
assets/i18n/ar.json:1	SA	العقدة SA ← العقدة AV ← هيس ← بركنجي	العقدة sinüs aritmisi ← العقدة AV ← هيس ← بركنجي	العقدة sinus arrhythmia ← العقدة AV ← هيس ← بركنجي
assets/i18n/ar.json:1	PVC	في التوأمية البطينية تتبع كل نبضة طبيعية PVC.	في التوأمية البطينية تتبع كل نبضة طبيعية prematüre ventriküler kontraksiyon.	في التوأمية البطينية تتبع كل نبضة طبيعية premature ventricular contraction.
assets/i18n/ar.json:1	AF	الفرق عن AF: موجات P موجودة وعدم الانتظام ليس عشوائيًا.	الفرق عن atriyal fibrilasyon: موجات P موجودة وعدم الانتظام ليس عشوائيًا.	الفرق عن atrial fibrillation: موجات P موجودة وعدم الانتظام ليس عشوائيًا.
assets/i18n/ar.json:1	PVC	يتناوب QRS ضيق وآخر عريض، وتتبع كل نبضة طبيعية PVC.	يتناوب QRS ضيق وآخر عريض، وتتبع كل نبضة طبيعية prematüre ventriküler kontraksiyon.	يتناوب QRS ضيق وآخر عريض، وتتبع كل نبضة طبيعية premature ventricular contraction.
assets/i18n/ar.json:1	PAC	النبضة المبكرة في PAC لها QRS ضيق عادة.	النبضة المبكرة في prematüre atriyal kontraksiyon لها QRS ضيق عادة.	النبضة المبكرة في premature atrial contraction لها QRS ضيق عادة.
assets/i18n/ar.json:1	VT	VT بلا نبض يُعالج مثل VF: إزالة الرجفان.	ventriküler taşikardi بلا نبض يُعالج مثل VF: إزالة الرجفان.	ventricular tachycardia بلا نبض يُعالج مثل VF: إزالة الرجفان.
assets/i18n/ar.json:1	VF	VT بلا نبض يُعالج مثل VF: إزالة الرجفان.	VT بلا نبض يُعالج مثل ventriküler fibrilasyon: إزالة الرجفان.	VT بلا نبض يُعالج مثل ventricular fibrillation: إزالة الرجفان.
assets/i18n/ar.json:1	AF	AF وAFL وMAT وPAC واضطراب النظم الجيبي	atriyal fibrilasyon وAFL وMAT وPAC واضطراب النظم الجيبي	atrial fibrillation وAFL وMAT وPAC واضطراب النظم الجيبي
assets/i18n/ar.json:1	PEA	يوجد نظم منظم لكن بلا نبض: هذا نشاط كهربائي بلا نبض (PEA). لا صدمة، إنعاش قلبي رئوي + إبينفرين، والبحث في الأسباب العكوسة (Hs وTs).	يوجد نظم منظم لكن بلا نبض: هذا نشاط كهربائي بلا نبض (nabızsız elektriksel aktivite). لا صدمة، إنعاش قلبي رئوي + إبينفرين، والبحث في الأسباب العكوسة (Hs وTs).	يوجد نظم منظم لكن بلا نبض: هذا نشاط كهربائي بلا نبض (pulseless electrical activity). لا صدمة، إنعاش قلبي رئوي + إبينفرين، والبحث في الأسباب العكوسة (Hs وTs).
assets/i18n/ar.json:1	SVT	في SVT المستقر الخطوة الأولى مناورة مبهمية، ثم الأدينوزين (جرعة وريدية سريعة) إن فشلت. وإذا كان غير مستقر فتقويم النظم الكهربائي المتزامن.	في supraventriküler taşikardi المستقر الخطوة الأولى مناورة مبهمية، ثم الأدينوزين (جرعة وريدية سريعة) إن فشلت. وإذا كان غير مستقر فتقويم النظم الكهربائي المتزامن.	في supraventricular tachycardia المستقر الخطوة الأولى مناورة مبهمية، ثم الأدينوزين (جرعة وريدية سريعة) إن فشلت. وإذا كان غير مستقر فتقويم النظم الكهربائي المتزامن.
assets/i18n/ar.json:1	PEA	لا حاجة إلى علاج. لكن النظم الطبيعي على الشاشة لا يعني وجود نبض. تذكّر PEA.	لا حاجة إلى علاج. لكن النظم الطبيعي على الشاشة لا يعني وجود نبض. تذكّر nabızsız elektriksel aktivite.	لا حاجة إلى علاج. لكن النظم الطبيعي على الشاشة لا يعني وجود نبض. تذكّر pulseless electrical activity.
assets/i18n/ar.json:1	PVC	PVC	prematüre ventriküler kontraksiyon	premature ventricular contraction
assets/i18n/ar.json:1	AFL	AFL	atriyal flutter	atrial flutter
assets/i18n/ar.json:1	VF	في VF يكون لدى المريض نبض عادة.	في ventriküler fibrilasyon يكون لدى المريض نبض عادة.	في ventricular fibrillation يكون لدى المريض نبض عادة.
assets/i18n/ar.json:1	PEA	PEA نظم قابل للصدمة.	nabızsız elektriksel aktivite نظم قابل للصدمة.	pulseless electrical activity نظم قابل للصدمة.
assets/i18n/ar.json:1	MAT	في MAT لا تُرى موجة P أبدًا.	في multifokal atriyal taşikardi لا تُرى موجة P أبدًا.	في multifocal atrial tachycardia لا تُرى موجة P أبدًا.
assets/i18n/ar.json:1	SA	بركنجي ← هيس ← العقدة AV ← العقدة SA	بركنجي ← هيس ← العقدة AV ← العقدة sinüs aritmisi	بركنجي ← هيس ← العقدة AV ← العقدة sinus arrhythmia
assets/i18n/ar.json:1	PVC	تأتي النبضة مبكرة، تتبعها وقفة لا تكون تعويضية كاملة عادة (أقصر من الوقفة بعد PVC).	تأتي النبضة مبكرة، تتبعها وقفة لا تكون تعويضية كاملة عادة (أقصر من الوقفة بعد prematüre ventriküler kontraksiyon).	تأتي النبضة مبكرة، تتبعها وقفة لا تكون تعويضية كاملة عادة (أقصر من الوقفة بعد premature ventricular contraction).
assets/i18n/ar.json:1	VT	VT بلا نبض يُدبَّر مثل VF: إنعاش قلبي رئوي عالي الجودة وإزالة رجفان غير متزامنة.	ventriküler taşikardi بلا نبض يُدبَّر مثل VF: إنعاش قلبي رئوي عالي الجودة وإزالة رجفان غير متزامنة.	ventricular tachycardia بلا نبض يُدبَّر مثل VF: إنعاش قلبي رئوي عالي الجودة وإزالة رجفان غير متزامنة.
assets/i18n/ar.json:1	VF	VT بلا نبض يُدبَّر مثل VF: إنعاش قلبي رئوي عالي الجودة وإزالة رجفان غير متزامنة.	VT بلا نبض يُدبَّر مثل ventriküler fibrilasyon: إنعاش قلبي رئوي عالي الجودة وإزالة رجفان غير متزامنة.	VT بلا نبض يُدبَّر مثل ventricular fibrillation: إنعاش قلبي رئوي عالي الجودة وإزالة رجفان غير متزامنة.
assets/i18n/ar.json:1	VF	رجفان بطيني (VF) قابل للصدمة: صدمة غير متزامنة فورًا، ثم دقيقتان من الإنعاش القلبي الرئوي.	رجفان بطيني (ventriküler fibrilasyon) قابل للصدمة: صدمة غير متزامنة فورًا، ثم دقيقتان من الإنعاش القلبي الرئوي.	رجفان بطيني (ventricular fibrillation) قابل للصدمة: صدمة غير متزامنة فورًا، ثم دقيقتان من الإنعاش القلبي الرئوي.
assets/i18n/ar.json:1	AVB-3	AVB-3	tam av blok	complete av block
assets/i18n/ar.json:1	VF	قد يكون VF خشنًا أو ناعمًا.	قد يكون ventriküler fibrilasyon خشنًا أو ناعمًا.	قد يكون ventricular fibrillation خشنًا أو ناعمًا.
assets/i18n/ar.json:1	AVB-1	AVB-1	birinci derece av blok	first-degree av block
assets/i18n/ar.json:1	VF	VF وVT وتوقف الانقباض وPEA وTdP	ventriküler fibrilasyon وVT وتوقف الانقباض وPEA وTdP	ventricular fibrillation وVT وتوقف الانقباض وPEA وTdP
assets/i18n/ar.json:1	PVC	إذا كانت كل نبضة ثالثة هي PVC فتسمى الثلاثية.	إذا كانت كل نبضة ثالثة هي prematüre ventriküler kontraksiyon فتسمى الثلاثية.	إذا كانت كل نبضة ثالثة هي premature ventricular contraction فتسمى الثلاثية.
assets/i18n/ar.json:1	SA	العقدة AV ← العقدة SA ← بركنجي ← هيس	العقدة AV ← العقدة sinüs aritmisi ← بركنجي ← هيس	العقدة AV ← العقدة sinus arrhythmia ← بركنجي ← هيس
assets/i18n/ar.json:1	PEA	النظم البطيء العريض بلا نبض يُدبَّر على أنه نشاط كهربائي بلا نبض (PEA): لا صدمة، إنعاش قلبي رئوي + إبينفرين.	النظم البطيء العريض بلا نبض يُدبَّر على أنه نشاط كهربائي بلا نبض (nabızsız elektriksel aktivite): لا صدمة، إنعاش قلبي رئوي + إبينفرين.	النظم البطيء العريض بلا نبض يُدبَّر على أنه نشاط كهربائي بلا نبض (pulseless electrical activity): لا صدمة، إنعاش قلبي رئوي + إبينفرين.
assets/i18n/de.json:1	VT	Bei monomorpher VT: Pulslose VT: HLW + asynchrone Defibrillation. Mit Puls, aber instabil: synchronisierte Kardioversion. Stabil: Medikamente und fachliche Unterstützung.	Bei monomorpher ventriküler taşikardi: Pulslose VT: HLW + asynchrone Defibrillation. Mit Puls, aber instabil: synchronisierte Kardioversion. Stabil: Medikamente und fachliche Unterstützung.	Bei monomorpher ventricular tachycardia: Pulslose VT: HLW + asynchrone Defibrillation. Mit Puls, aber instabil: synchronisierte Kardioversion. Stabil: Medikamente und fachliche Unterstützung.
assets/i18n/de.json:1	VT	Bei monomorpher VT: Pulslose VT: HLW + asynchrone Defibrillation. Mit Puls, aber instabil: synchronisierte Kardioversion. Stabil: Medikamente und fachliche Unterstützung.	Bei monomorpher VT: Pulslose ventriküler taşikardi: HLW + asynchrone Defibrillation. Mit Puls, aber instabil: synchronisierte Kardioversion. Stabil: Medikamente und fachliche Unterstützung.	Bei monomorpher VT: Pulslose ventricular tachycardia: HLW + asynchrone Defibrillation. Mit Puls, aber instabil: synchronisierte Kardioversion. Stabil: Medikamente und fachliche Unterstützung.
assets/i18n/de.json:1	PEA	PEA	nabızsız elektriksel aktivite	pulseless electrical activity
assets/i18n/de.json:1	SVT	Meist harmlos. Häufige SVES können ein Warnzeichen für VHF oder SVT sein, also achte auf Auslöser und Symptome.	Meist harmlos. Häufige SVES können ein Warnzeichen für VHF oder supraventriküler taşikardi sein, also achte auf Auslöser und Symptome.	Meist harmlos. Häufige SVES können ein Warnzeichen für VHF oder supraventricular tachycardia sein, also achte auf Auslöser und Symptome.
assets/i18n/de.json:1	SVT	Bei 2:1-Überleitung liegt die Kammerfrequenz bei ~150 und wird leicht mit einer SVT verwechselt.	Bei 2:1-Überleitung liegt die Kammerfrequenz bei ~150 und wird leicht mit einer supraventriküler taşikardi verwechselt.	Bei 2:1-Überleitung liegt die Kammerfrequenz bei ~150 und wird leicht mit einer supraventricular tachycardia verwechselt.
assets/i18n/de.json:1	AIVR	Bei 40-100/min spricht man von akzeleriertem idioventrikulärem Rhythmus (AIVR).	Bei 40-100/min spricht man von akzeleriertem idioventrikulärem Rhythmus (akselere idyoventriküler ritim).	Bei 40-100/min spricht man von akzeleriertem idioventrikulärem Rhythmus (accelerated idioventricular rhythm).
assets/i18n/de.json:1	IVR	IVR	idyoventriküler ritim	idioventricular rhythm
assets/i18n/de.json:1	SVT	SVT	supraventriküler taşikardi	supraventricular tachycardia
assets/i18n/de.json:1	VT	Pulslose VT wird wie KF behandelt: ein asynchroner Schock, dann 2 Minuten HLW.	Pulslose ventriküler taşikardi wird wie KF behandelt: ein asynchroner Schock, dann 2 Minuten HLW.	Pulslose ventricular tachycardia wird wie KF behandelt: ein asynchroner Schock, dann 2 Minuten HLW.
assets/i18n/de.json:1	VT	KF oder VT? 🤔	KF oder ventriküler taşikardi? 🤔	KF oder ventricular tachycardia? 🤔
assets/i18n/de.json:1	VT	Bei VT sind die QRS-Komplexe schmal.	Bei ventriküler taşikardi sind die QRS-Komplexe schmal.	Bei ventricular tachycardia sind die QRS-Komplexe schmal.
assets/i18n/de.json:1	MAT	MAT	multifokal atriyal taşikardi	multifocal atrial tachycardia
assets/i18n/de.json:1	VT	Behandle eine Breitkomplex-Tachykardie als VT, bis das Gegenteil bewiesen ist.	Behandle eine Breitkomplex-Tachykardie als ventriküler taşikardi, bis das Gegenteil bewiesen ist.	Behandle eine Breitkomplex-Tachykardie als ventricular tachycardia, bis das Gegenteil bewiesen ist.
assets/i18n/de.json:1	PEA	Bei PEA kann auf dem Monitor ein organisierter Rhythmus zu sehen sein, aber es ist kein Puls tastbar.	Bei nabızsız elektriksel aktivite kann auf dem Monitor ein organisierter Rhythmus zu sehen sein, aber es ist kein Puls tastbar.	Bei pulseless electrical activity kann auf dem Monitor ein organisierter Rhythmus zu sehen sein, aber es ist kein Puls tastbar.
assets/i18n/de.json:1	TdP	TdP	torsades de pointes	torsades de pointes
assets/i18n/de.json:1	MAT	Bei der MAT sieht man mindestens drei verschiedene P-Wellen-Formen.	Bei der multifokal atriyal taşikardi sieht man mindestens drei verschiedene P-Wellen-Formen.	Bei der multifocal atrial tachycardia sieht man mindestens drei verschiedene P-Wellen-Formen.
assets/i18n/de.json:1	PEA	Zuerst den Puls prüfen: Ohne Puls als PEA behandeln (HLW + Adrenalin, kein Schock). Mit Puls und Symptomen dem Bradykardie-Algorithmus folgen (Atropin, transkutanes Pacing). Keine Antiarrhythmika geben.	Zuerst den Puls prüfen: Ohne Puls als nabızsız elektriksel aktivite behandeln (HLW + Adrenalin, kein Schock). Mit Puls und Symptomen dem Bradykardie-Algorithmus folgen (Atropin, transkutanes Pacing). Keine Antiarrhythmika geben.	Zuerst den Puls prüfen: Ohne Puls als pulseless electrical activity behandeln (HLW + Adrenalin, kein Schock). Mit Puls und Symptomen dem Bradykardie-Algorithmus folgen (Atropin, transkutanes Pacing). Keine Antiarrhythmika geben.
assets/i18n/de.json:1	VT	Pulslose VT wird mit asynchroner Defibrillation behandelt.	Pulslose ventriküler taşikardi wird mit asynchroner Defibrillation behandelt.	Pulslose ventricular tachycardia wird mit asynchroner Defibrillation behandelt.
assets/i18n/de.json:1	VT	3 oder mehr VES in Folge mit einer Frequenz über 100 = VT.	3 oder mehr VES in Folge mit einer Frequenz über 100 = ventriküler taşikardi.	3 oder mehr VES in Folge mit einer Frequenz über 100 = ventricular tachycardia.
assets/i18n/de.json:1	JR	JR	junctional ritim	junctional rhythm
assets/i18n/de.json:1	SVT	Eine SVT ist deutlich unregelmäßig.	Eine supraventriküler taşikardi ist deutlich unregelmäßig.	Eine supraventricular tachycardia ist deutlich unregelmäßig.
assets/i18n/de.json:1	SB	SB	sinüs bradikardisi	sinus bradycardia
assets/i18n/de.json:1	SA	SA	sinüs aritmisi	sinus arrhythmia
assets/i18n/de.json:1	PEA	Organisierter Rhythmus + kein Puls = PEA. Schau immer auf den Patienten und taste den Puls, nicht nur auf den Monitor.	Organisierter Rhythmus + kein Puls = nabızsız elektriksel aktivite. Schau immer auf den Patienten und taste den Puls, nicht nur auf den Monitor.	Organisierter Rhythmus + kein Puls = pulseless electrical activity. Schau immer auf den Patienten und taste den Puls, nicht nur auf den Monitor.
assets/i18n/de.json:1	VT	Eine gelegentliche VES ist meist harmlos. Drei oder mehr in Folge = VT. Beim akuten Herzinfarkt bergen häufige VES und das „R-auf-T“-Phänomen ein VT/KF-Risiko.	Eine gelegentliche VES ist meist harmlos. Drei oder mehr in Folge = ventriküler taşikardi. Beim akuten Herzinfarkt bergen häufige VES und das „R-auf-T“-Phänomen ein VT/KF-Risiko.	Eine gelegentliche VES ist meist harmlos. Drei oder mehr in Folge = ventricular tachycardia. Beim akuten Herzinfarkt bergen häufige VES und das „R-auf-T“-Phänomen ein VT/KF-Risiko.
assets/i18n/de.json:1	VT	Eine gelegentliche VES ist meist harmlos. Drei oder mehr in Folge = VT. Beim akuten Herzinfarkt bergen häufige VES und das „R-auf-T“-Phänomen ein VT/KF-Risiko.	Eine gelegentliche VES ist meist harmlos. Drei oder mehr in Folge = VT. Beim akuten Herzinfarkt bergen häufige VES und das „R-auf-T“-Phänomen ein ventriküler taşikardi/KF-Risiko.	Eine gelegentliche VES ist meist harmlos. Drei oder mehr in Folge = VT. Beim akuten Herzinfarkt bergen häufige VES und das „R-auf-T“-Phänomen ein ventricular tachycardia/KF-Risiko.
assets/i18n/de.json:1	VB	VB	ventriküler bigemini	ventricular bigeminy
assets/i18n/de.json:1	ST	ST	sinüs taşikardisi	sinus tachycardia
assets/i18n/de.json:1	VT	VES, VT, Torsades, IVR und Schrittmacher	VES, ventriküler taşikardi, Torsades, IVR und Schrittmacher	VES, ventricular tachycardia, Torsades, IVR und Schrittmacher
assets/i18n/de.json:1	IVR	VES, VT, Torsades, IVR und Schrittmacher	VES, VT, Torsades, idyoventriküler ritim und Schrittmacher	VES, VT, Torsades, idioventricular rhythm und Schrittmacher
assets/i18n/de.json:1	SVT	Eine SVT beginnt plötzlich und endet plötzlich.	Eine supraventriküler taşikardi beginnt plötzlich und endet plötzlich.	Eine supraventricular tachycardia beginnt plötzlich und endet plötzlich.
assets/i18n/de.json:1	VT	VT	ventriküler taşikardi	ventricular tachycardia
assets/i18n/de.json:1	VT	Der Patient ist bewusstlos, atmet nicht und hat keinen Puls. Der Monitor zeigt einen schnellen, breiten, regelmäßigen Rhythmus (VT). Was tust du zuerst?	Der Patient ist bewusstlos, atmet nicht und hat keinen Puls. Der Monitor zeigt einen schnellen, breiten, regelmäßigen Rhythmus (ventriküler taşikardi). Was tust du zuerst?	Der Patient ist bewusstlos, atmet nicht und hat keinen Puls. Der Monitor zeigt einen schnellen, breiten, regelmäßigen Rhythmus (ventricular tachycardia). Was tust du zuerst?
assets/i18n/de.json:1	VT	Pulslose VT wird wie KF behandelt: Defibrillation.	Pulslose ventriküler taşikardi wird wie KF behandelt: Defibrillation.	Pulslose ventricular tachycardia wird wie KF behandelt: Defibrillation.
assets/i18n/de.json:1	MAT	VHF, Vorhofflattern, MAT, SVES und Sinusarrhythmie	VHF, Vorhofflattern, multifokal atriyal taşikardi, SVES und Sinusarrhythmie	VHF, Vorhofflattern, multifocal atrial tachycardia, SVES und Sinusarrhythmie
assets/i18n/de.json:1	PEA	Es gibt einen organisierten Rhythmus, aber keinen Puls: Das ist PEA. Kein Schock, HLW + Adrenalin, an die 4 H und HITS denken.	Es gibt einen organisierten Rhythmus, aber keinen Puls: Das ist nabızsız elektriksel aktivite. Kein Schock, HLW + Adrenalin, an die 4 H und HITS denken.	Es gibt einen organisierten Rhythmus, aber keinen Puls: Das ist pulseless electrical activity. Kein Schock, HLW + Adrenalin, an die 4 H und HITS denken.
assets/i18n/de.json:1	SVT	Bei stabiler SVT ist der erste Schritt ein vagales Manöver, bei Versagen dann Adenosin (schneller i.v.-Bolus). Bei Instabilität synchronisierte Kardioversion.	Bei stabiler supraventriküler taşikardi ist der erste Schritt ein vagales Manöver, bei Versagen dann Adenosin (schneller i.v.-Bolus). Bei Instabilität synchronisierte Kardioversion.	Bei stabiler supraventricular tachycardia ist der erste Schritt ein vagales Manöver, bei Versagen dann Adenosin (schneller i.v.-Bolus). Bei Instabilität synchronisierte Kardioversion.
assets/i18n/de.json:1	PEA	Keine Behandlung nötig. Aber ein normaler Rhythmus auf dem Monitor heißt nicht, dass ein Puls da ist. Denk an PEA.	Keine Behandlung nötig. Aber ein normaler Rhythmus auf dem Monitor heißt nicht, dass ein Puls da ist. Denk an nabızsız elektriksel aktivite.	Keine Behandlung nötig. Aber ein normaler Rhythmus auf dem Monitor heißt nicht, dass ein Puls da ist. Denk an pulseless electrical activity.
assets/i18n/de.json:1	PEA	PEA ist ein schockbarer Rhythmus.	nabızsız elektriksel aktivite ist ein schockbarer Rhythmus.	pulseless electrical activity ist ein schockbarer Rhythmus.
assets/i18n/de.json:1	MAT	Bei der MAT sieht man nie eine P-Welle.	Bei der multifokal atriyal taşikardi sieht man nie eine P-Welle.	Bei der multifocal atrial tachycardia sieht man nie eine P-Welle.
assets/i18n/de.json:1	VT	Pulslose VT wird wie KF behandelt: hochwertige HLW und asynchrone Defibrillation.	Pulslose ventriküler taşikardi wird wie KF behandelt: hochwertige HLW und asynchrone Defibrillation.	Pulslose ventricular tachycardia wird wie KF behandelt: hochwertige HLW und asynchrone Defibrillation.
assets/i18n/de.json:1	VT	KF, VT, Asystolie, PEA und Torsades	KF, ventriküler taşikardi, Asystolie, PEA und Torsades	KF, ventricular tachycardia, Asystolie, PEA und Torsades
assets/i18n/de.json:1	PEA	KF, VT, Asystolie, PEA und Torsades	KF, VT, Asystolie, nabızsız elektriksel aktivite und Torsades	KF, VT, Asystolie, pulseless electrical activity und Torsades
assets/i18n/de.json:1	PEA	Ein langsamer, breiter Rhythmus ohne Puls wird als PEA behandelt: kein Schock, HLW + Adrenalin.	Ein langsamer, breiter Rhythmus ohne Puls wird als nabızsız elektriksel aktivite behandelt: kein Schock, HLW + Adrenalin.	Ein langsamer, breiter Rhythmus ohne Puls wird als pulseless electrical activity behandelt: kein Schock, HLW + Adrenalin.
assets/i18n/es.json:1	SA	El patrón eléctrico normal del corazón: el nodo SA dispara y el impulso baja por la vía de conducción normal.	El patrón eléctrico normal del corazón: el nodo sinüs aritmisi dispara y el impulso baja por la vía de conducción normal.	El patrón eléctrico normal del corazón: el nodo sinus arrhythmia dispara y el impulso baja por la vía de conducción normal.
assets/i18n/es.json:1	SA	El impulso nace en el nodo SA y se propaga por las aurículas: la onda P.	El impulso nace en el nodo sinüs aritmisi y se propaga por las aurículas: la onda P.	El impulso nace en el nodo sinus arrhythmia y se propaga por las aurículas: la onda P.
assets/i18n/es.json:1	TdP	TdP	torsades de pointes	torsades de pointes
assets/i18n/es.json:1	SA	Nodo SA	Nodo sinüs aritmisi	Nodo sinus arrhythmia
assets/i18n/es.json:1	SA	El impulso nace en el nodo SA, se detiene un momento en el nodo AV y luego baja por el haz de His y las fibras de Purkinje hasta los ventrículos.	El impulso nace en el nodo sinüs aritmisi, se detiene un momento en el nodo AV y luego baja por el haz de His y las fibras de Purkinje hasta los ventrículos.	El impulso nace en el nodo sinus arrhythmia, se detiene un momento en el nodo AV y luego baja por el haz de His y las fibras de Purkinje hasta los ventrículos.
assets/i18n/es.json:1	SA	Cuando el nodo SA se calla, el nodo AV toma el relevo (ritmo de escape).	Cuando el nodo sinüs aritmisi se calla, el nodo AV toma el relevo (ritmo de escape).	Cuando el nodo sinus arrhythmia se calla, el nodo AV toma el relevo (ritmo de escape).
assets/i18n/es.json:1	SA	Si el nodo SA se calla, ¿a qué frecuencia aproximada dispara un ritmo de escape del nodo AV / de la unión?	Si el nodo sinüs aritmisi se calla, ¿a qué frecuencia aproximada dispara un ritmo de escape del nodo AV / de la unión?	Si el nodo sinus arrhythmia se calla, ¿a qué frecuencia aproximada dispara un ritmo de escape del nodo AV / de la unión?
assets/i18n/es.json:1	SA	Nodo SA → nodo AV → His → Purkinje	Nodo sinüs aritmisi → nodo AV → His → Purkinje	Nodo sinus arrhythmia → nodo AV → His → Purkinje
assets/i18n/es.json:1	SA	Nodo SA (marcapasos normal)|60-100 lpm	Nodo sinüs aritmisi (marcapasos normal)|60-100 lpm	Nodo sinus arrhythmia (marcapasos normal)|60-100 lpm
assets/i18n/es.json:1	SA	Purkinje → His → nodo AV → nodo SA	Purkinje → His → nodo AV → nodo sinüs aritmisi	Purkinje → His → nodo AV → nodo sinus arrhythmia
assets/i18n/es.json:1	SA	El impulso nace normalmente en el nodo SA, que dispara a 60-100 lpm.	El impulso nace normalmente en el nodo sinüs aritmisi, que dispara a 60-100 lpm.	El impulso nace normalmente en el nodo sinus arrhythmia, que dispara a 60-100 lpm.
assets/i18n/es.json:1	SA	Nodo AV → nodo SA → Purkinje → His	Nodo AV → nodo sinüs aritmisi → Purkinje → His	Nodo AV → nodo sinus arrhythmia → Purkinje → His
assets/i18n/es.json:1	SA	Cuanto más bajo el marcapasos, más lento: nodo SA 60-100, unión 40-60, ventrículos 20-40.	Cuanto más bajo el marcapasos, más lento: nodo sinüs aritmisi 60-100, unión 40-60, ventrículos 20-40.	Cuanto más bajo el marcapasos, más lento: nodo sinus arrhythmia 60-100, unión 40-60, ventrículos 20-40.
assets/i18n/fr.json:1	PM	PM	pacemaker ritmi	paced rhythm
assets/i18n/fr.json:1	TdP	TdP	torsades de pointes	torsades de pointes
assets/i18n/hi.json:1	PVC	नियमित रूप से अनियमित (सामान्य, PVC, सामान्य, PVC)	नियमित रूप से अनियमित (सामान्य, prematüre ventriküler kontraksiyon, सामान्य, PVC)	नियमित रूप से अनियमित (सामान्य, premature ventricular contraction, सामान्य, PVC)
assets/i18n/hi.json:1	PVC	नियमित रूप से अनियमित (सामान्य, PVC, सामान्य, PVC)	नियमित रूप से अनियमित (सामान्य, PVC, सामान्य, prematüre ventriküler kontraksiyon)	नियमित रूप से अनियमित (सामान्य, PVC, सामान्य, premature ventricular contraction)
assets/i18n/hi.json:1	VT	मोनोमॉर्फिक VT में: पल्सलेस VT: CPR + असिंक्रोनस डिफ़ाइब्रिलेशन। पल्स के साथ पर अस्थिर: सिंक्रोनाइज़्ड कार्डियोवर्शन। स्थिर: दवा और विशेषज्ञ सहायता।	मोनोमॉर्फिक ventriküler taşikardi में: पल्सलेस VT: CPR + असिंक्रोनस डिफ़ाइब्रिलेशन। पल्स के साथ पर अस्थिर: सिंक्रोनाइज़्ड कार्डियोवर्शन। स्थिर: दवा और विशेषज्ञ सहायता।	मोनोमॉर्फिक ventricular tachycardia में: पल्सलेस VT: CPR + असिंक्रोनस डिफ़ाइब्रिलेशन। पल्स के साथ पर अस्थिर: सिंक्रोनाइज़्ड कार्डियोवर्शन। स्थिर: दवा और विशेषज्ञ सहायता।
assets/i18n/hi.json:1	VT	मोनोमॉर्फिक VT में: पल्सलेस VT: CPR + असिंक्रोनस डिफ़ाइब्रिलेशन। पल्स के साथ पर अस्थिर: सिंक्रोनाइज़्ड कार्डियोवर्शन। स्थिर: दवा और विशेषज्ञ सहायता।	मोनोमॉर्फिक VT में: पल्सलेस ventriküler taşikardi: CPR + असिंक्रोनस डिफ़ाइब्रिलेशन। पल्स के साथ पर अस्थिर: सिंक्रोनाइज़्ड कार्डियोवर्शन। स्थिर: दवा और विशेषज्ञ सहायता।	मोनोमॉर्फिक VT में: पल्सलेस ventricular tachycardia: CPR + असिंक्रोनस डिफ़ाइब्रिलेशन। पल्स के साथ पर अस्थिर: सिंक्रोनाइज़्ड कार्डियोवर्शन। स्थिर: दवा और विशेषज्ञ सहायता।
assets/i18n/hi.json:1	PEA	PEA	nabızsız elektriksel aktivite	pulseless electrical activity
assets/i18n/hi.json:1	PAC	आमतौर पर हानिरहित। बार-बार PAC AF या SVT की चेतावनी हो सकते हैं, इसलिए ट्रिगर और लक्षण देखें।	आमतौर पर हानिरहित। बार-बार prematüre atriyal kontraksiyon AF या SVT की चेतावनी हो सकते हैं, इसलिए ट्रिगर और लक्षण देखें।	आमतौर पर हानिरहित। बार-बार premature atrial contraction AF या SVT की चेतावनी हो सकते हैं, इसलिए ट्रिगर और लक्षण देखें।
assets/i18n/hi.json:1	AF	आमतौर पर हानिरहित। बार-बार PAC AF या SVT की चेतावनी हो सकते हैं, इसलिए ट्रिगर और लक्षण देखें।	आमतौर पर हानिरहित। बार-बार PAC atriyal fibrilasyon या SVT की चेतावनी हो सकते हैं, इसलिए ट्रिगर और लक्षण देखें।	आमतौर पर हानिरहित। बार-बार PAC atrial fibrillation या SVT की चेतावनी हो सकते हैं, इसलिए ट्रिगर और लक्षण देखें।
assets/i18n/hi.json:1	SVT	आमतौर पर हानिरहित। बार-बार PAC AF या SVT की चेतावनी हो सकते हैं, इसलिए ट्रिगर और लक्षण देखें।	आमतौर पर हानिरहित। बार-बार PAC AF या supraventriküler taşikardi की चेतावनी हो सकते हैं, इसलिए ट्रिगर और लक्षण देखें।	आमतौर पर हानिरहित। बार-बार PAC AF या supraventricular tachycardia की चेतावनी हो सकते हैं, इसलिए ट्रिगर और लक्षण देखें।
assets/i18n/hi.json:1	SVT	2:1 चालन में निलय की दर ~150 होती है और इसे SVT समझ लिया जाता है।	2:1 चालन में निलय की दर ~150 होती है और इसे supraventriküler taşikardi समझ लिया जाता है।	2:1 चालन में निलय की दर ~150 होती है और इसे supraventricular tachycardia समझ लिया जाता है।
assets/i18n/hi.json:1	VF	तुरंत CPR + असिंक्रोनस डिफ़ाइब्रिलेशन। हर शॉक के बाद 2 मिनट CPR, फिर रिदम जाँच। दूसरे शॉक के बाद एपिनेफ्रीन; VF बनी रहे तो एमियोडेरोन या लिडोकेन।	तुरंत CPR + असिंक्रोनस डिफ़ाइब्रिलेशन। हर शॉक के बाद 2 मिनट CPR, फिर रिदम जाँच। दूसरे शॉक के बाद एपिनेफ्रीन; ventriküler fibrilasyon बनी रहे तो एमियोडेरोन या लिडोकेन।	तुरंत CPR + असिंक्रोनस डिफ़ाइब्रिलेशन। हर शॉक के बाद 2 मिनट CPR, फिर रिदम जाँच। दूसरे शॉक के बाद एपिनेफ्रीन; ventricular fibrillation बनी रहे तो एमियोडेरोन या लिडोकेन।
assets/i18n/hi.json:1	AIVR	40-100 धड़कन/मिनट पर इसे एक्सेलरेटेड इडियोवेंट्रिकुलर रिदम (AIVR) कहते हैं।	40-100 धड़कन/मिनट पर इसे एक्सेलरेटेड इडियोवेंट्रिकुलर रिदम (akselere idyoventriküler ritim) कहते हैं।	40-100 धड़कन/मिनट पर इसे एक्सेलरेटेड इडियोवेंट्रिकुलर रिदम (accelerated idioventricular rhythm) कहते हैं।
assets/i18n/hi.json:1	IVR	IVR	idyoventriküler ritim	idioventricular rhythm
assets/i18n/hi.json:1	SA	हृदय का सामान्य विद्युत पैटर्न: SA नोड आवेग छोड़ता है और वह सामान्य मार्ग से आगे बढ़ता है।	हृदय का सामान्य विद्युत पैटर्न: sinüs aritmisi नोड आवेग छोड़ता है और वह सामान्य मार्ग से आगे बढ़ता है।	हृदय का सामान्य विद्युत पैटर्न: sinus arrhythmia नोड आवेग छोड़ता है और वह सामान्य मार्ग से आगे बढ़ता है।
assets/i18n/hi.json:1	SA	आवेग SA नोड में पैदा होता है और अलिंदों में फैलता है: P तरंग।	आवेग sinüs aritmisi नोड में पैदा होता है और अलिंदों में फैलता है: P तरंग।	आवेग sinus arrhythmia नोड में पैदा होता है और अलिंदों में फैलता है: P तरंग।
assets/i18n/hi.json:1	SVT	SVT	supraventriküler taşikardi	supraventricular tachycardia
assets/i18n/hi.json:1	VT	पल्सलेस VT को VF की तरह संभाला जाता है: असिंक्रोनस शॉक, फिर 2 मिनट CPR।	पल्सलेस ventriküler taşikardi को VF की तरह संभाला जाता है: असिंक्रोनस शॉक, फिर 2 मिनट CPR।	पल्सलेस ventricular tachycardia को VF की तरह संभाला जाता है: असिंक्रोनस शॉक, फिर 2 मिनट CPR।
assets/i18n/hi.json:1	VF	पल्सलेस VT को VF की तरह संभाला जाता है: असिंक्रोनस शॉक, फिर 2 मिनट CPR।	पल्सलेस VT को ventriküler fibrilasyon की तरह संभाला जाता है: असिंक्रोनस शॉक, फिर 2 मिनट CPR।	पल्सलेस VT को ventricular fibrillation की तरह संभाला जाता है: असिंक्रोनस शॉक, फिर 2 मिनट CPR।
assets/i18n/hi.json:1	ASYS	ASYS	asistoli	asystole
assets/i18n/hi.json:1	VF	VF या VT? 🤔	ventriküler fibrilasyon या VT? 🤔	ventricular fibrillation या VT? 🤔
assets/i18n/hi.json:1	VT	VF या VT? 🤔	VF या ventriküler taşikardi? 🤔	VF या ventricular tachycardia? 🤔
assets/i18n/hi.json:1	VT	VT में QRS कॉम्प्लेक्स संकरे होते हैं।	ventriküler taşikardi में QRS कॉम्प्लेक्स संकरे होते हैं।	ventricular tachycardia में QRS कॉम्प्लेक्स संकरे होते हैं।
assets/i18n/hi.json:1	PVC	PVC की QRS चौड़ी होती है।	prematüre ventriküler kontraksiyon की QRS चौड़ी होती है।	premature ventricular contraction की QRS चौड़ी होती है।
assets/i18n/hi.json:1	PM	PM	pacemaker ritmi	paced rhythm
assets/i18n/hi.json:1	PAC	कैफ़ीन, तनाव और नींद की कमी PAC बढ़ा सकते हैं।	कैफ़ीन, तनाव और नींद की कमी prematüre atriyal kontraksiyon बढ़ा सकते हैं।	कैफ़ीन, तनाव और नींद की कमी premature atrial contraction बढ़ा सकते हैं।
assets/i18n/hi.json:1	PAC	PAC की जल्दी आई धड़कन में चौड़ी, अजीब आकार की QRS होती है।	prematüre atriyal kontraksiyon की जल्दी आई धड़कन में चौड़ी, अजीब आकार की QRS होती है।	premature atrial contraction की जल्दी आई धड़कन में चौड़ी, अजीब आकार की QRS होती है।
assets/i18n/hi.json:1	MAT	MAT	multifokal atriyal taşikardi	multifocal atrial tachycardia
assets/i18n/hi.json:1	VT	चौड़ी-कॉम्प्लेक्स टैकीकार्डिया को तब तक VT मानें जब तक अन्यथा सिद्ध न हो।	चौड़ी-कॉम्प्लेक्स टैकीकार्डिया को तब तक ventriküler taşikardi मानें जब तक अन्यथा सिद्ध न हो।	चौड़ी-कॉम्प्लेक्स टैकीकार्डिया को तब तक ventricular tachycardia मानें जब तक अन्यथा सिद्ध न हो।
assets/i18n/hi.json:1	AF	AF	atriyal fibrilasyon	atrial fibrillation
assets/i18n/hi.json:1	PEA	PEA में मॉनिटर पर संगठित रिदम दिखती है पर पल्स महसूस नहीं होती।	nabızsız elektriksel aktivite में मॉनिटर पर संगठित रिदम दिखती है पर पल्स महसूस नहीं होती।	pulseless electrical activity में मॉनिटर पर संगठित रिदम दिखती है पर पल्स महसूस नहीं होती।
assets/i18n/hi.json:1	VF	VF में डिफ़ाइब्रिलेशन (शॉक) ज़रूरी है।	ventriküler fibrilasyon में डिफ़ाइब्रिलेशन (शॉक) ज़रूरी है।	ventricular fibrillation में डिफ़ाइब्रिलेशन (शॉक) ज़रूरी है।
assets/i18n/hi.json:1	VF	यह VF में बदल सकती है।	यह ventriküler fibrilasyon में बदल सकती है।	यह ventricular fibrillation में बदल सकती है।
assets/i18n/hi.json:1	TdP	TdP	torsades de pointes	torsades de pointes
assets/i18n/hi.json:1	MAT	MAT में कम से कम तीन अलग P तरंग आकार दिखते हैं।	multifokal atriyal taşikardi में कम से कम तीन अलग P तरंग आकार दिखते हैं।	multifocal atrial tachycardia में कम से कम तीन अलग P तरंग आकार दिखते हैं।
assets/i18n/hi.json:1	PEA	पहले पल्स देखें: पल्स न हो तो इसे PEA की तरह संभालें (CPR + एपिनेफ्रीन, शॉक नहीं)। पल्स हो और लक्षण हों तो ब्रैडीकार्डिया एल्गोरिदम का पालन करें (एट्रोपिन, ट्रांसक्यूटेनियस पेसिंग)। एंटीएरिद्मिक दवाएँ न दें।	पहले पल्स देखें: पल्स न हो तो इसे nabızsız elektriksel aktivite की तरह संभालें (CPR + एपिनेफ्रीन, शॉक नहीं)। पल्स हो और लक्षण हों तो ब्रैडीकार्डिया एल्गोरिदम का पालन करें (एट्रोपिन, ट्रांसक्यूटेनियस पेसिंग)। एंटीएरिद्मिक दवाएँ न दें।	पहले पल्स देखें: पल्स न हो तो इसे pulseless electrical activity की तरह संभालें (CPR + एपिनेफ्रीन, शॉक नहीं)। पल्स हो और लक्षण हों तो ब्रैडीकार्डिया एल्गोरिदम का पालन करें (एट्रोपिन, ट्रांसक्यूटेनियस पेसिंग)। एंटीएरिद्मिक दवाएँ न दें।
assets/i18n/hi.json:1	VT	पल्सलेस VT का इलाज असिंक्रोनस डिफ़ाइब्रिलेशन से होता है।	पल्सलेस ventriküler taşikardi का इलाज असिंक्रोनस डिफ़ाइब्रिलेशन से होता है।	पल्सलेस ventricular tachycardia का इलाज असिंक्रोनस डिफ़ाइब्रिलेशन से होता है।
assets/i18n/hi.json:1	PVC	100 से ऊपर की दर पर लगातार 3 या अधिक PVC = VT।	100 से ऊपर की दर पर लगातार 3 या अधिक prematüre ventriküler kontraksiyon = VT।	100 से ऊपर की दर पर लगातार 3 या अधिक premature ventricular contraction = VT।
assets/i18n/hi.json:1	VT	100 से ऊपर की दर पर लगातार 3 या अधिक PVC = VT।	100 से ऊपर की दर पर लगातार 3 या अधिक PVC = ventriküler taşikardi।	100 से ऊपर की दर पर लगातार 3 या अधिक PVC = ventricular tachycardia।
assets/i18n/hi.json:1	SA	SA नोड	sinüs aritmisi नोड	sinus arrhythmia नोड
assets/i18n/hi.json:1	JR	JR	junctional ritim	junctional rhythm
assets/i18n/hi.json:1	SVT	SVT साफ़ तौर पर अनियमित होती है।	supraventriküler taşikardi साफ़ तौर पर अनियमित होती है।	supraventricular tachycardia साफ़ तौर पर अनियमित होती है।
assets/i18n/hi.json:1	AF	AF में हर QRS से पहले साफ़ P तरंग होती है।	atriyal fibrilasyon में हर QRS से पहले साफ़ P तरंग होती है।	atrial fibrillation में हर QRS से पहले साफ़ P तरंग होती है।
assets/i18n/hi.json:1	PVC	PVC पल्स के रूप में महसूस नहीं हो सकतीं: छूकर गिनी गई दर मॉनिटर की दर से कम हो सकती है।	prematüre ventriküler kontraksiyon पल्स के रूप में महसूस नहीं हो सकतीं: छूकर गिनी गई दर मॉनिटर की दर से कम हो सकती है।	premature ventricular contraction पल्स के रूप में महसूस नहीं हो सकतीं: छूकर गिनी गई दर मॉनिटर की दर से कम हो सकती है।
assets/i18n/hi.json:1	SB	SB	sinüs bradikardisi	sinus bradycardia
assets/i18n/hi.json:1	SA	SA	sinüs aritmisi	sinus arrhythmia
assets/i18n/hi.json:1	PEA	संगठित रिदम + पल्स नहीं = PEA। हमेशा मरीज़ को देखें और पल्स जाँचें, सिर्फ़ मॉनिटर को नहीं।	संगठित रिदम + पल्स नहीं = nabızsız elektriksel aktivite। हमेशा मरीज़ को देखें और पल्स जाँचें, सिर्फ़ मॉनिटर को नहीं।	संगठित रिदम + पल्स नहीं = pulseless electrical activity। हमेशा मरीज़ को देखें और पल्स जाँचें, सिर्फ़ मॉनिटर को नहीं।
assets/i18n/hi.json:1	PVC	PVC से पहले हमेशा सामान्य P तरंग होती है।	prematüre ventriküler kontraksiyon से पहले हमेशा सामान्य P तरंग होती है।	premature ventricular contraction से पहले हमेशा सामान्य P तरंग होती है।
assets/i18n/hi.json:1	AF	जब दर अनियंत्रित हो तो इसे तेज़ वेंट्रिकुलर रिस्पांस वाली AF कहते हैं।	जब दर अनियंत्रित हो तो इसे तेज़ वेंट्रिकुलर रिस्पांस वाली atriyal fibrilasyon कहते हैं।	जब दर अनियंत्रित हो तो इसे तेज़ वेंट्रिकुलर रिस्पांस वाली atrial fibrillation कहते हैं।
assets/i18n/hi.json:1	AF	AF से अंतर: P तरंगें होती हैं, बस हर एक अलग दिखती है।	atriyal fibrilasyon से अंतर: P तरंगें होती हैं, बस हर एक अलग दिखती है।	atrial fibrillation से अंतर: P तरंगें होती हैं, बस हर एक अलग दिखती है।
assets/i18n/hi.json:1	PVC	कभी-कभार की PVC आमतौर पर हानिरहित है। लगातार तीन या अधिक = VT। तीव्र MI में बार-बार PVC और \"R on T\" घटना से VT/VF का जोखिम रहता है।	कभी-कभार की prematüre ventriküler kontraksiyon आमतौर पर हानिरहित है। लगातार तीन या अधिक = VT। तीव्र MI में बार-बार PVC और \"R on T\" घटना से VT/VF का जोखिम रहता है।	कभी-कभार की premature ventricular contraction आमतौर पर हानिरहित है। लगातार तीन या अधिक = VT। तीव्र MI में बार-बार PVC और \"R on T\" घटना से VT/VF का जोखिम रहता है।
assets/i18n/hi.json:1	VT	कभी-कभार की PVC आमतौर पर हानिरहित है। लगातार तीन या अधिक = VT। तीव्र MI में बार-बार PVC और \"R on T\" घटना से VT/VF का जोखिम रहता है।	कभी-कभार की PVC आमतौर पर हानिरहित है। लगातार तीन या अधिक = ventriküler taşikardi। तीव्र MI में बार-बार PVC और \"R on T\" घटना से VT/VF का जोखिम रहता है।	कभी-कभार की PVC आमतौर पर हानिरहित है। लगातार तीन या अधिक = ventricular tachycardia। तीव्र MI में बार-बार PVC और \"R on T\" घटना से VT/VF का जोखिम रहता है।
assets/i18n/hi.json:1	PVC	कभी-कभार की PVC आमतौर पर हानिरहित है। लगातार तीन या अधिक = VT। तीव्र MI में बार-बार PVC और \"R on T\" घटना से VT/VF का जोखिम रहता है।	कभी-कभार की PVC आमतौर पर हानिरहित है। लगातार तीन या अधिक = VT। तीव्र MI में बार-बार prematüre ventriküler kontraksiyon और \"R on T\" घटना से VT/VF का जोखिम रहता है।	कभी-कभार की PVC आमतौर पर हानिरहित है। लगातार तीन या अधिक = VT। तीव्र MI में बार-बार premature ventricular contraction और \"R on T\" घटना से VT/VF का जोखिम रहता है।
assets/i18n/hi.json:1	VT	कभी-कभार की PVC आमतौर पर हानिरहित है। लगातार तीन या अधिक = VT। तीव्र MI में बार-बार PVC और \"R on T\" घटना से VT/VF का जोखिम रहता है।	कभी-कभार की PVC आमतौर पर हानिरहित है। लगातार तीन या अधिक = VT। तीव्र MI में बार-बार PVC और \"R on T\" घटना से ventriküler taşikardi/VF का जोखिम रहता है।	कभी-कभार की PVC आमतौर पर हानिरहित है। लगातार तीन या अधिक = VT। तीव्र MI में बार-बार PVC और \"R on T\" घटना से ventricular tachycardia/VF का जोखिम रहता है।
assets/i18n/hi.json:1	VF	कभी-कभार की PVC आमतौर पर हानिरहित है। लगातार तीन या अधिक = VT। तीव्र MI में बार-बार PVC और \"R on T\" घटना से VT/VF का जोखिम रहता है।	कभी-कभार की PVC आमतौर पर हानिरहित है। लगातार तीन या अधिक = VT। तीव्र MI में बार-बार PVC और \"R on T\" घटना से VT/ventriküler fibrilasyon का जोखिम रहता है।	कभी-कभार की PVC आमतौर पर हानिरहित है। लगातार तीन या अधिक = VT। तीव्र MI में बार-बार PVC और \"R on T\" घटना से VT/ventricular fibrillation का जोखिम रहता है।
assets/i18n/hi.json:1	AF	AF में R-R अंतराल अनियमित रूप से अनियमित होते हैं।	atriyal fibrilasyon में R-R अंतराल अनियमित रूप से अनियमित होते हैं।	atrial fibrillation में R-R अंतराल अनियमित रूप से अनियमित होते हैं।
assets/i18n/hi.json:1	VB	VB	ventriküler bigemini	ventricular bigeminy
assets/i18n/hi.json:1	VF	VF	ventriküler fibrilasyon	ventricular fibrillation
assets/i18n/hi.json:1	ST	ST	sinüs taşikardisi	sinus tachycardia
assets/i18n/hi.json:1	PVC	PVC, VT, टॉरसेड, IVR और पेसमेकर	prematüre ventriküler kontraksiyon, VT, टॉरसेड, IVR और पेसमेकर	premature ventricular contraction, VT, टॉरसेड, IVR और पेसमेकर
assets/i18n/hi.json:1	VT	PVC, VT, टॉरसेड, IVR और पेसमेकर	PVC, ventriküler taşikardi, टॉरसेड, IVR और पेसमेकर	PVC, ventricular tachycardia, टॉरसेड, IVR और पेसमेकर
assets/i18n/hi.json:1	IVR	PVC, VT, टॉरसेड, IVR और पेसमेकर	PVC, VT, टॉरसेड, idyoventriküler ritim और पेसमेकर	PVC, VT, टॉरसेड, idioventricular rhythm और पेसमेकर
assets/i18n/hi.json:1	AF	पल्स 150 और अनियमित है, रक्तचाप 75/40, सीने में दर्द और भ्रम है। मॉनिटर पर AF है। आपका तरीका क्या होगा?	पल्स 150 और अनियमित है, रक्तचाप 75/40, सीने में दर्द और भ्रम है। मॉनिटर पर atriyal fibrilasyon है। आपका तरीका क्या होगा?	पल्स 150 और अनियमित है, रक्तचाप 75/40, सीने में दर्द और भ्रम है। मॉनिटर पर atrial fibrillation है। आपका तरीका क्या होगा?
assets/i18n/hi.json:1	SVT	SVT अचानक शुरू होती है और अचानक खत्म होती है।	supraventriküler taşikardi अचानक शुरू होती है और अचानक खत्म होती है।	supraventricular tachycardia अचानक शुरू होती है और अचानक खत्म होती है।
assets/i18n/hi.json:1	VT	VT	ventriküler taşikardi	ventricular tachycardia
assets/i18n/hi.json:1	PVC	हर दूसरी धड़कन PVC होती है।	हर दूसरी धड़कन prematüre ventriküler kontraksiyon होती है।	हर दूसरी धड़कन premature ventricular contraction होती है।
assets/i18n/hi.json:1	SA	आवेग SA नोड में पैदा होता है, AV नोड में थोड़ी देर रुकता है, फिर हिस बंडल और पर्किंजे तंतुओं से होकर निलयों तक पहुँचता है।	आवेग sinüs aritmisi नोड में पैदा होता है, AV नोड में थोड़ी देर रुकता है, फिर हिस बंडल और पर्किंजे तंतुओं से होकर निलयों तक पहुँचता है।	आवेग sinus arrhythmia नोड में पैदा होता है, AV नोड में थोड़ी देर रुकता है, फिर हिस बंडल और पर्किंजे तंतुओं से होकर निलयों तक पहुँचता है।
assets/i18n/hi.json:1	PVC	हर सामान्य धड़कन के बाद एक PVC आती है: संकरी, चौड़ी, संकरी, चौड़ी।	हर सामान्य धड़कन के बाद एक prematüre ventriküler kontraksiyon आती है: संकरी, चौड़ी, संकरी, चौड़ी।	हर सामान्य धड़कन के बाद एक premature ventricular contraction आती है: संकरी, चौड़ी, संकरी, चौड़ी।
assets/i18n/hi.json:1	VT	मरीज़ बेहोश है, साँस नहीं ले रहा और पल्स नहीं है। मॉनिटर पर तेज़, चौड़ी, नियमित रिदम (VT) है। आप सबसे पहले क्या करते हैं?	मरीज़ बेहोश है, साँस नहीं ले रहा और पल्स नहीं है। मॉनिटर पर तेज़, चौड़ी, नियमित रिदम (ventriküler taşikardi) है। आप सबसे पहले क्या करते हैं?	मरीज़ बेहोश है, साँस नहीं ले रहा और पल्स नहीं है। मॉनिटर पर तेज़, चौड़ी, नियमित रिदम (ventricular tachycardia) है। आप सबसे पहले क्या करते हैं?
assets/i18n/hi.json:1	SA	जब SA नोड शांत हो जाता है, तो AV नोड कमान सँभालता है (एस्केप रिदम)।	जब sinüs aritmisi नोड शांत हो जाता है, तो AV नोड कमान सँभालता है (एस्केप रिदम)।	जब sinus arrhythmia नोड शांत हो जाता है, तो AV नोड कमान सँभालता है (एस्केप रिदम)।
assets/i18n/hi.json:1	SA	अगर SA नोड शांत हो जाए, तो AV नोड / जंक्शनल एस्केप रिदम लगभग किस दर पर चलती है?	अगर sinüs aritmisi नोड शांत हो जाए, तो AV नोड / जंक्शनल एस्केप रिदम लगभग किस दर पर चलती है?	अगर sinus arrhythmia नोड शांत हो जाए, तो AV नोड / जंक्शनल एस्केप रिदम लगभग किस दर पर चलती है?
assets/i18n/hi.json:1	PAC	PAC	prematüre atriyal kontraksiyon	premature atrial contraction
assets/i18n/hi.json:1	PVC	लगातार दो PVC को कपल कहते हैं।	लगातार दो prematüre ventriküler kontraksiyon को कपल कहते हैं।	लगातार दो premature ventricular contraction को कपल कहते हैं।
assets/i18n/hi.json:1	NSR	NSR	normal sinüs ritmi	normal sinus rhythm
assets/i18n/hi.json:1	SA	SA नोड → AV नोड → हिस → पर्किंजे	sinüs aritmisi नोड → AV नोड → हिस → पर्किंजे	sinus arrhythmia नोड → AV नोड → हिस → पर्किंजे
assets/i18n/hi.json:1	PVC	वेंट्रिकुलर बाइजेमिनी में हर सामान्य धड़कन के बाद PVC आती है।	वेंट्रिकुलर बाइजेमिनी में हर सामान्य धड़कन के बाद prematüre ventriküler kontraksiyon आती है।	वेंट्रिकुलर बाइजेमिनी में हर सामान्य धड़कन के बाद premature ventricular contraction आती है।
assets/i18n/hi.json:1	AF	AF से अंतर: P तरंगें मौजूद हैं और अनियमितता यादृच्छिक नहीं है।	atriyal fibrilasyon से अंतर: P तरंगें मौजूद हैं और अनियमितता यादृच्छिक नहीं है।	atrial fibrillation से अंतर: P तरंगें मौजूद हैं और अनियमितता यादृच्छिक नहीं है।
assets/i18n/hi.json:1	PVC	एक संकरी और एक चौड़ी QRS बारी-बारी से आती हैं, हर सामान्य धड़कन के बाद PVC।	एक संकरी और एक चौड़ी QRS बारी-बारी से आती हैं, हर सामान्य धड़कन के बाद prematüre ventriküler kontraksiyon।	एक संकरी और एक चौड़ी QRS बारी-बारी से आती हैं, हर सामान्य धड़कन के बाद premature ventricular contraction।
assets/i18n/hi.json:1	PAC	PAC की जल्दी आई धड़कन में आमतौर पर संकरी QRS होती है।	prematüre atriyal kontraksiyon की जल्दी आई धड़कन में आमतौर पर संकरी QRS होती है।	premature atrial contraction की जल्दी आई धड़कन में आमतौर पर संकरी QRS होती है।
assets/i18n/hi.json:1	VT	पल्सलेस VT का इलाज VF की तरह होता है: डिफ़ाइब्रिलेशन।	पल्सलेस ventriküler taşikardi का इलाज VF की तरह होता है: डिफ़ाइब्रिलेशन।	पल्सलेस ventricular tachycardia का इलाज VF की तरह होता है: डिफ़ाइब्रिलेशन।
assets/i18n/hi.json:1	VF	पल्सलेस VT का इलाज VF की तरह होता है: डिफ़ाइब्रिलेशन।	पल्सलेस VT का इलाज ventriküler fibrilasyon की तरह होता है: डिफ़ाइब्रिलेशन।	पल्सलेस VT का इलाज ventricular fibrillation की तरह होता है: डिफ़ाइब्रिलेशन।
assets/i18n/hi.json:1	AF	AF, फ़्लटर, MAT, PAC और साइनस अरिद्मिया	atriyal fibrilasyon, फ़्लटर, MAT, PAC और साइनस अरिद्मिया	atrial fibrillation, फ़्लटर, MAT, PAC और साइनस अरिद्मिया
assets/i18n/hi.json:1	MAT	AF, फ़्लटर, MAT, PAC और साइनस अरिद्मिया	AF, फ़्लटर, multifokal atriyal taşikardi, PAC और साइनस अरिद्मिया	AF, फ़्लटर, multifocal atrial tachycardia, PAC और साइनस अरिद्मिया
assets/i18n/hi.json:1	PAC	AF, फ़्लटर, MAT, PAC और साइनस अरिद्मिया	AF, फ़्लटर, MAT, prematüre atriyal kontraksiyon और साइनस अरिद्मिया	AF, फ़्लटर, MAT, premature atrial contraction और साइनस अरिद्मिया
assets/i18n/hi.json:1	PEA	रिदम संगठित है पर पल्स नहीं है: यह PEA है। शॉक नहीं, CPR + एपिनेफ्रीन, H और T (उत्क्रमणीय कारण)।	रिदम संगठित है पर पल्स नहीं है: यह nabızsız elektriksel aktivite है। शॉक नहीं, CPR + एपिनेफ्रीन, H और T (उत्क्रमणीय कारण)।	रिदम संगठित है पर पल्स नहीं है: यह pulseless electrical activity है। शॉक नहीं, CPR + एपिनेफ्रीन, H और T (उत्क्रमणीय कारण)।
assets/i18n/hi.json:1	SVT	स्थिर SVT में पहला कदम वेगल मैन्युवर है, विफल होने पर एडेनोसिन (तेज़ IV बोलस)। अस्थिर हो तो सिंक्रोनाइज़्ड कार्डियोवर्शन।	स्थिर supraventriküler taşikardi में पहला कदम वेगल मैन्युवर है, विफल होने पर एडेनोसिन (तेज़ IV बोलस)। अस्थिर हो तो सिंक्रोनाइज़्ड कार्डियोवर्शन।	स्थिर supraventricular tachycardia में पहला कदम वेगल मैन्युवर है, विफल होने पर एडेनोसिन (तेज़ IV बोलस)। अस्थिर हो तो सिंक्रोनाइज़्ड कार्डियोवर्शन।
assets/i18n/hi.json:1	PEA	उपचार की ज़रूरत नहीं। पर मॉनिटर पर सामान्य रिदम का मतलब यह नहीं कि पल्स है। PEA याद रखें।	उपचार की ज़रूरत नहीं। पर मॉनिटर पर सामान्य रिदम का मतलब यह नहीं कि पल्स है। nabızsız elektriksel aktivite याद रखें।	उपचार की ज़रूरत नहीं। पर मॉनिटर पर सामान्य रिदम का मतलब यह नहीं कि पल्स है। pulseless electrical activity याद रखें।
assets/i18n/hi.json:1	PVC	PVC	prematüre ventriküler kontraksiyon	premature ventricular contraction
assets/i18n/hi.json:1	AFL	AFL	atriyal flutter	atrial flutter
assets/i18n/hi.json:1	SA	SA नोड (सामान्य पेसमेकर)|60-100 धड़कन/मिनट	sinüs aritmisi नोड (सामान्य पेसमेकर)|60-100 धड़कन/मिनट	sinus arrhythmia नोड (सामान्य पेसमेकर)|60-100 धड़कन/मिनट
assets/i18n/hi.json:1	VF	VF में मरीज़ की पल्स आमतौर पर होती है।	ventriküler fibrilasyon में मरीज़ की पल्स आमतौर पर होती है।	ventricular fibrillation में मरीज़ की पल्स आमतौर पर होती है।
assets/i18n/hi.json:1	PEA	PEA शॉक देने योग्य रिदम है।	nabızsız elektriksel aktivite शॉक देने योग्य रिदम है।	pulseless electrical activity शॉक देने योग्य रिदम है।
assets/i18n/hi.json:1	MAT	MAT में कभी कोई P तरंग नहीं दिखती।	multifokal atriyal taşikardi में कभी कोई P तरंग नहीं दिखती।	multifocal atrial tachycardia में कभी कोई P तरंग नहीं दिखती।
assets/i18n/hi.json:1	SA	पर्किंजे → हिस → AV नोड → SA नोड	पर्किंजे → हिस → AV नोड → sinüs aritmisi नोड	पर्किंजे → हिस → AV नोड → sinus arrhythmia नोड
assets/i18n/hi.json:1	PVC	धड़कन जल्दी आती है, उसके बाद का ठहराव आमतौर पर पूर्ण प्रतिपूरक नहीं होता (PVC के बाद से छोटा)।	धड़कन जल्दी आती है, उसके बाद का ठहराव आमतौर पर पूर्ण प्रतिपूरक नहीं होता (prematüre ventriküler kontraksiyon के बाद से छोटा)।	धड़कन जल्दी आती है, उसके बाद का ठहराव आमतौर पर पूर्ण प्रतिपूरक नहीं होता (premature ventricular contraction के बाद से छोटा)।
assets/i18n/hi.json:1	VT	पल्सलेस VT को VF की तरह संभाला जाता है: उच्च गुणवत्ता की CPR और असिंक्रोनस डिफ़ाइब्रिलेशन।	पल्सलेस ventriküler taşikardi को VF की तरह संभाला जाता है: उच्च गुणवत्ता की CPR और असिंक्रोनस डिफ़ाइब्रिलेशन।	पल्सलेस ventricular tachycardia को VF की तरह संभाला जाता है: उच्च गुणवत्ता की CPR और असिंक्रोनस डिफ़ाइब्रिलेशन।
assets/i18n/hi.json:1	VF	पल्सलेस VT को VF की तरह संभाला जाता है: उच्च गुणवत्ता की CPR और असिंक्रोनस डिफ़ाइब्रिलेशन।	पल्सलेस VT को ventriküler fibrilasyon की तरह संभाला जाता है: उच्च गुणवत्ता की CPR और असिंक्रोनस डिफ़ाइब्रिलेशन।	पल्सलेस VT को ventricular fibrillation की तरह संभाला जाता है: उच्च गुणवत्ता की CPR और असिंक्रोनस डिफ़ाइब्रिलेशन।
assets/i18n/hi.json:1	SA	आवेग सामान्यतः SA नोड में पैदा होता है, जो 60-100 धड़कन/मिनट पर चलता है।	आवेग सामान्यतः sinüs aritmisi नोड में पैदा होता है, जो 60-100 धड़कन/मिनट पर चलता है।	आवेग सामान्यतः sinus arrhythmia नोड में पैदा होता है, जो 60-100 धड़कन/मिनट पर चलता है।
assets/i18n/hi.json:1	VF	VF में शॉक दिया जाता है: तुरंत असिंक्रोनस शॉक, फिर 2 मिनट CPR।	ventriküler fibrilasyon में शॉक दिया जाता है: तुरंत असिंक्रोनस शॉक, फिर 2 मिनट CPR।	ventricular fibrillation में शॉक दिया जाता है: तुरंत असिंक्रोनस शॉक, फिर 2 मिनट CPR।
assets/i18n/hi.json:1	AVB-3	AVB-3	tam av blok	complete av block
assets/i18n/hi.json:1	VF	यह मोटी (कोर्स) या बारीक (फ़ाइन) VF हो सकती है।	यह मोटी (कोर्स) या बारीक (फ़ाइन) ventriküler fibrilasyon हो सकती है।	यह मोटी (कोर्स) या बारीक (फ़ाइन) ventricular fibrillation हो सकती है।
assets/i18n/hi.json:1	AVB-1	AVB-1	birinci derece av blok	first-degree av block
assets/i18n/hi.json:1	VF	VF, VT, एसिस्टोल, PEA और टॉरसेड	ventriküler fibrilasyon, VT, एसिस्टोल, PEA और टॉरसेड	ventricular fibrillation, VT, एसिस्टोल, PEA और टॉरसेड
assets/i18n/hi.json:1	VT	VF, VT, एसिस्टोल, PEA और टॉरसेड	VF, ventriküler taşikardi, एसिस्टोल, PEA और टॉरसेड	VF, ventricular tachycardia, एसिस्टोल, PEA और टॉरसेड
assets/i18n/hi.json:1	PEA	VF, VT, एसिस्टोल, PEA और टॉरसेड	VF, VT, एसिस्टोल, nabızsız elektriksel aktivite और टॉरसेड	VF, VT, एसिस्टोल, pulseless electrical activity और टॉरसेड
assets/i18n/hi.json:1	PVC	अगर हर तीसरी धड़कन PVC हो, तो इसे ट्राइजेमिनी कहते हैं।	अगर हर तीसरी धड़कन prematüre ventriküler kontraksiyon हो, तो इसे ट्राइजेमिनी कहते हैं।	अगर हर तीसरी धड़कन premature ventricular contraction हो, तो इसे ट्राइजेमिनी कहते हैं।
assets/i18n/hi.json:1	SA	AV नोड → SA नोड → पर्किंजे → हिस	AV नोड → sinüs aritmisi नोड → पर्किंजे → हिस	AV नोड → sinus arrhythmia नोड → पर्किंजे → हिस
assets/i18n/hi.json:1	PEA	बिना पल्स वाली धीमी, चौड़ी रिदम को PEA की तरह संभाला जाता है: शॉक नहीं, CPR + एपिनेफ्रीन।	बिना पल्स वाली धीमी, चौड़ी रिदम को nabızsız elektriksel aktivite की तरह संभाला जाता है: शॉक नहीं, CPR + एपिनेफ्रीन।	बिना पल्स वाली धीमी, चौड़ी रिदम को pulseless electrical activity की तरह संभाला जाता है: शॉक नहीं, CPR + एपिनेफ्रीन।
assets/i18n/hi.json:1	SA	पेसमेकर जितना नीचे, उतना धीमा: SA नोड 60-100, जंक्शन 40-60, निलय 20-40।	पेसमेकर जितना नीचे, उतना धीमा: sinüs aritmisi नोड 60-100, जंक्शन 40-60, निलय 20-40।	पेसमेकर जितना नीचे, उतना धीमा: sinus arrhythmia नोड 60-100, जंक्शन 40-60, निलय 20-40।
assets/i18n/id.json:1	PVC	Tidak teratur secara berpola (normal, PVC, normal, PVC)	Tidak teratur secara berpola (normal, prematüre ventriküler kontraksiyon, normal, PVC)	Tidak teratur secara berpola (normal, premature ventricular contraction, normal, PVC)
assets/i18n/id.json:1	PVC	Tidak teratur secara berpola (normal, PVC, normal, PVC)	Tidak teratur secara berpola (normal, PVC, normal, prematüre ventriküler kontraksiyon)	Tidak teratur secara berpola (normal, PVC, normal, premature ventricular contraction)
assets/i18n/id.json:1	VT	Pada VT monomorfik: VT tanpa nadi: RJP + defibrilasi asinkron. Dengan nadi tetapi tidak stabil: kardioversi tersinkron. Stabil: obat dan dukungan ahli.	Pada ventriküler taşikardi monomorfik: VT tanpa nadi: RJP + defibrilasi asinkron. Dengan nadi tetapi tidak stabil: kardioversi tersinkron. Stabil: obat dan dukungan ahli.	Pada ventricular tachycardia monomorfik: VT tanpa nadi: RJP + defibrilasi asinkron. Dengan nadi tetapi tidak stabil: kardioversi tersinkron. Stabil: obat dan dukungan ahli.
assets/i18n/id.json:1	VT	Pada VT monomorfik: VT tanpa nadi: RJP + defibrilasi asinkron. Dengan nadi tetapi tidak stabil: kardioversi tersinkron. Stabil: obat dan dukungan ahli.	Pada VT monomorfik: ventriküler taşikardi tanpa nadi: RJP + defibrilasi asinkron. Dengan nadi tetapi tidak stabil: kardioversi tersinkron. Stabil: obat dan dukungan ahli.	Pada VT monomorfik: ventricular tachycardia tanpa nadi: RJP + defibrilasi asinkron. Dengan nadi tetapi tidak stabil: kardioversi tersinkron. Stabil: obat dan dukungan ahli.
assets/i18n/id.json:1	PEA	PEA	nabızsız elektriksel aktivite	pulseless electrical activity
assets/i18n/id.json:1	PAC	Biasanya tidak berbahaya. PAC yang sering dapat menjadi tanda peringatan AF atau SVT, jadi telusuri pemicu dan gejala.	Biasanya tidak berbahaya. prematüre atriyal kontraksiyon yang sering dapat menjadi tanda peringatan AF atau SVT, jadi telusuri pemicu dan gejala.	Biasanya tidak berbahaya. premature atrial contraction yang sering dapat menjadi tanda peringatan AF atau SVT, jadi telusuri pemicu dan gejala.
assets/i18n/id.json:1	AF	Biasanya tidak berbahaya. PAC yang sering dapat menjadi tanda peringatan AF atau SVT, jadi telusuri pemicu dan gejala.	Biasanya tidak berbahaya. PAC yang sering dapat menjadi tanda peringatan atriyal fibrilasyon atau SVT, jadi telusuri pemicu dan gejala.	Biasanya tidak berbahaya. PAC yang sering dapat menjadi tanda peringatan atrial fibrillation atau SVT, jadi telusuri pemicu dan gejala.
assets/i18n/id.json:1	SVT	Biasanya tidak berbahaya. PAC yang sering dapat menjadi tanda peringatan AF atau SVT, jadi telusuri pemicu dan gejala.	Biasanya tidak berbahaya. PAC yang sering dapat menjadi tanda peringatan AF atau supraventriküler taşikardi, jadi telusuri pemicu dan gejala.	Biasanya tidak berbahaya. PAC yang sering dapat menjadi tanda peringatan AF atau supraventricular tachycardia, jadi telusuri pemicu dan gejala.
assets/i18n/id.json:1	SVT	Dengan konduksi 2:1 laju ventrikel ~150 dan sering tertukar dengan SVT.	Dengan konduksi 2:1 laju ventrikel ~150 dan sering tertukar dengan supraventriküler taşikardi.	Dengan konduksi 2:1 laju ventrikel ~150 dan sering tertukar dengan supraventricular tachycardia.
assets/i18n/id.json:1	VF	RJP segera + defibrilasi asinkron. Setelah setiap kejut, 2 menit RJP, lalu cek irama. Epinefrin setelah kejut kedua; amiodaron atau lidokain jika VF menetap.	RJP segera + defibrilasi asinkron. Setelah setiap kejut, 2 menit RJP, lalu cek irama. Epinefrin setelah kejut kedua; amiodaron atau lidokain jika ventriküler fibrilasyon menetap.	RJP segera + defibrilasi asinkron. Setelah setiap kejut, 2 menit RJP, lalu cek irama. Epinefrin setelah kejut kedua; amiodaron atau lidokain jika ventricular fibrillation menetap.
assets/i18n/id.json:1	AIVR	Pada 40-100 x/menit disebut irama idioventrikular terakselerasi (AIVR).	Pada 40-100 x/menit disebut irama idioventrikular terakselerasi (akselere idyoventriküler ritim).	Pada 40-100 x/menit disebut irama idioventrikular terakselerasi (accelerated idioventricular rhythm).
assets/i18n/id.json:1	IVR	IVR	idyoventriküler ritim	idioventricular rhythm
assets/i18n/id.json:1	SA	Pola listrik normal jantung: nodus SA melepaskan impuls dan impuls menjalar melalui jalur normal.	Pola listrik normal jantung: nodus sinüs aritmisi melepaskan impuls dan impuls menjalar melalui jalur normal.	Pola listrik normal jantung: nodus sinus arrhythmia melepaskan impuls dan impuls menjalar melalui jalur normal.
assets/i18n/id.json:1	SA	Impuls lahir di nodus SA dan menyebar melalui atrium: gelombang P.	Impuls lahir di nodus sinüs aritmisi dan menyebar melalui atrium: gelombang P.	Impuls lahir di nodus sinus arrhythmia dan menyebar melalui atrium: gelombang P.
assets/i18n/id.json:1	SVT	SVT	supraventriküler taşikardi	supraventricular tachycardia
assets/i18n/id.json:1	VT	VT tanpa nadi ditangani seperti VF: kejut asinkron, lalu 2 menit RJP.	ventriküler taşikardi tanpa nadi ditangani seperti VF: kejut asinkron, lalu 2 menit RJP.	ventricular tachycardia tanpa nadi ditangani seperti VF: kejut asinkron, lalu 2 menit RJP.
assets/i18n/id.json:1	VF	VT tanpa nadi ditangani seperti VF: kejut asinkron, lalu 2 menit RJP.	VT tanpa nadi ditangani seperti ventriküler fibrilasyon: kejut asinkron, lalu 2 menit RJP.	VT tanpa nadi ditangani seperti ventricular fibrillation: kejut asinkron, lalu 2 menit RJP.
assets/i18n/id.json:1	ASYS	ASYS	asistoli	asystole
assets/i18n/id.json:1	VF	VF atau VT? 🤔	ventriküler fibrilasyon atau VT? 🤔	ventricular fibrillation atau VT? 🤔
assets/i18n/id.json:1	VT	VF atau VT? 🤔	VF atau ventriküler taşikardi? 🤔	VF atau ventricular tachycardia? 🤔
assets/i18n/id.json:1	VT	Pada VT kompleks QRS sempit.	Pada ventriküler taşikardi kompleks QRS sempit.	Pada ventricular tachycardia kompleks QRS sempit.
assets/i18n/id.json:1	PVC	QRS pada PVC lebar.	QRS pada prematüre ventriküler kontraksiyon lebar.	QRS pada premature ventricular contraction lebar.
assets/i18n/id.json:1	PM	PM	pacemaker ritmi	paced rhythm
assets/i18n/id.json:1	PAC	Kafein, stres, dan kurang tidur dapat meningkatkan PAC.	Kafein, stres, dan kurang tidur dapat meningkatkan prematüre atriyal kontraksiyon.	Kafein, stres, dan kurang tidur dapat meningkatkan premature atrial contraction.
assets/i18n/id.json:1	PAC	Detak dini pada PAC memiliki QRS lebar dan berbentuk aneh.	Detak dini pada prematüre atriyal kontraksiyon memiliki QRS lebar dan berbentuk aneh.	Detak dini pada premature atrial contraction memiliki QRS lebar dan berbentuk aneh.
assets/i18n/id.json:1	MAT	MAT	multifokal atriyal taşikardi	multifocal atrial tachycardia
assets/i18n/id.json:1	VT	Anggap takikardia QRS lebar sebagai VT sampai terbukti sebaliknya.	Anggap takikardia QRS lebar sebagai ventriküler taşikardi sampai terbukti sebaliknya.	Anggap takikardia QRS lebar sebagai ventricular tachycardia sampai terbukti sebaliknya.
assets/i18n/id.json:1	AF	AF	atriyal fibrilasyon	atrial fibrillation
assets/i18n/id.json:1	PEA	Pada PEA irama terorganisasi terlihat di monitor tetapi nadi tidak teraba.	Pada nabızsız elektriksel aktivite irama terorganisasi terlihat di monitor tetapi nadi tidak teraba.	Pada pulseless electrical activity irama terorganisasi terlihat di monitor tetapi nadi tidak teraba.
assets/i18n/id.json:1	VF	Defibrilasi (kejut) diindikasikan pada VF.	Defibrilasi (kejut) diindikasikan pada ventriküler fibrilasyon.	Defibrilasi (kejut) diindikasikan pada ventricular fibrillation.
assets/i18n/id.json:1	VF	Dapat berubah menjadi VF.	Dapat berubah menjadi ventriküler fibrilasyon.	Dapat berubah menjadi ventricular fibrillation.
assets/i18n/id.json:1	TdP	TdP	torsades de pointes	torsades de pointes
assets/i18n/id.json:1	MAT	Pada MAT terlihat minimal tiga bentuk gelombang P berbeda.	Pada multifokal atriyal taşikardi terlihat minimal tiga bentuk gelombang P berbeda.	Pada multifocal atrial tachycardia terlihat minimal tiga bentuk gelombang P berbeda.
assets/i18n/id.json:1	PEA	Cek nadi dulu: jika tidak ada nadi, tangani sebagai PEA (RJP + epinefrin, tanpa kejut). Jika ada nadi dan bergejala, ikuti algoritma bradikardia (atropin, transcutaneous pacing). Jangan berikan antiaritmia.	Cek nadi dulu: jika tidak ada nadi, tangani sebagai nabızsız elektriksel aktivite (RJP + epinefrin, tanpa kejut). Jika ada nadi dan bergejala, ikuti algoritma bradikardia (atropin, transcutaneous pacing). Jangan berikan antiaritmia.	Cek nadi dulu: jika tidak ada nadi, tangani sebagai pulseless electrical activity (RJP + epinefrin, tanpa kejut). Jika ada nadi dan bergejala, ikuti algoritma bradikardia (atropin, transcutaneous pacing). Jangan berikan antiaritmia.
assets/i18n/id.json:1	VT	VT tanpa nadi diobati dengan defibrilasi asinkron.	ventriküler taşikardi tanpa nadi diobati dengan defibrilasi asinkron.	ventricular tachycardia tanpa nadi diobati dengan defibrilasi asinkron.
assets/i18n/id.json:1	PVC	3 PVC atau lebih berturut-turut dengan laju di atas 100 = VT.	3 prematüre ventriküler kontraksiyon atau lebih berturut-turut dengan laju di atas 100 = VT.	3 premature ventricular contraction atau lebih berturut-turut dengan laju di atas 100 = VT.
assets/i18n/id.json:1	VT	3 PVC atau lebih berturut-turut dengan laju di atas 100 = VT.	3 PVC atau lebih berturut-turut dengan laju di atas 100 = ventriküler taşikardi.	3 PVC atau lebih berturut-turut dengan laju di atas 100 = ventricular tachycardia.
assets/i18n/id.json:1	SA	Nodus SA	Nodus sinüs aritmisi	Nodus sinus arrhythmia
assets/i18n/id.json:1	JR	JR	junctional ritim	junctional rhythm
assets/i18n/id.json:1	SVT	SVT jelas tidak teratur.	supraventriküler taşikardi jelas tidak teratur.	supraventricular tachycardia jelas tidak teratur.
assets/i18n/id.json:1	AF	Pada AF ada gelombang P yang jelas sebelum setiap QRS.	Pada atriyal fibrilasyon ada gelombang P yang jelas sebelum setiap QRS.	Pada atrial fibrillation ada gelombang P yang jelas sebelum setiap QRS.
assets/i18n/id.json:1	PVC	PVC mungkin tidak teraba sebagai nadi: laju yang diraba bisa lebih rendah daripada laju di monitor.	prematüre ventriküler kontraksiyon mungkin tidak teraba sebagai nadi: laju yang diraba bisa lebih rendah daripada laju di monitor.	premature ventricular contraction mungkin tidak teraba sebagai nadi: laju yang diraba bisa lebih rendah daripada laju di monitor.
assets/i18n/id.json:1	SB	SB	sinüs bradikardisi	sinus bradycardia
assets/i18n/id.json:1	SA	SA	sinüs aritmisi	sinus arrhythmia
assets/i18n/id.json:1	PEA	Irama terorganisasi + tanpa nadi = PEA. Selalu lihat pasien dan periksa nadi, bukan hanya monitor.	Irama terorganisasi + tanpa nadi = nabızsız elektriksel aktivite. Selalu lihat pasien dan periksa nadi, bukan hanya monitor.	Irama terorganisasi + tanpa nadi = pulseless electrical activity. Selalu lihat pasien dan periksa nadi, bukan hanya monitor.
assets/i18n/id.json:1	PVC	PVC selalu didahului gelombang P normal.	prematüre ventriküler kontraksiyon selalu didahului gelombang P normal.	premature ventricular contraction selalu didahului gelombang P normal.
assets/i18n/id.json:1	AF	Jika laju tidak terkontrol disebut AF dengan respons ventrikel cepat.	Jika laju tidak terkontrol disebut atriyal fibrilasyon dengan respons ventrikel cepat.	Jika laju tidak terkontrol disebut atrial fibrillation dengan respons ventrikel cepat.
assets/i18n/id.json:1	AF	Beda dengan AF: gelombang P ada, hanya saja bentuk masing-masing berbeda.	Beda dengan atriyal fibrilasyon: gelombang P ada, hanya saja bentuk masing-masing berbeda.	Beda dengan atrial fibrillation: gelombang P ada, hanya saja bentuk masing-masing berbeda.
assets/i18n/id.json:1	PVC	PVC sesekali biasanya tidak berbahaya. Tiga atau lebih berturut-turut = VT. Pada infark miokard akut, PVC yang sering dan fenomena \"R on T\" berisiko menjadi VT/VF.	prematüre ventriküler kontraksiyon sesekali biasanya tidak berbahaya. Tiga atau lebih berturut-turut = VT. Pada infark miokard akut, PVC yang sering dan fenomena \"R on T\" berisiko menjadi VT/VF.	premature ventricular contraction sesekali biasanya tidak berbahaya. Tiga atau lebih berturut-turut = VT. Pada infark miokard akut, PVC yang sering dan fenomena \"R on T\" berisiko menjadi VT/VF.
assets/i18n/id.json:1	VT	PVC sesekali biasanya tidak berbahaya. Tiga atau lebih berturut-turut = VT. Pada infark miokard akut, PVC yang sering dan fenomena \"R on T\" berisiko menjadi VT/VF.	PVC sesekali biasanya tidak berbahaya. Tiga atau lebih berturut-turut = ventriküler taşikardi. Pada infark miokard akut, PVC yang sering dan fenomena \"R on T\" berisiko menjadi VT/VF.	PVC sesekali biasanya tidak berbahaya. Tiga atau lebih berturut-turut = ventricular tachycardia. Pada infark miokard akut, PVC yang sering dan fenomena \"R on T\" berisiko menjadi VT/VF.
assets/i18n/id.json:1	PVC	PVC sesekali biasanya tidak berbahaya. Tiga atau lebih berturut-turut = VT. Pada infark miokard akut, PVC yang sering dan fenomena \"R on T\" berisiko menjadi VT/VF.	PVC sesekali biasanya tidak berbahaya. Tiga atau lebih berturut-turut = VT. Pada infark miokard akut, prematüre ventriküler kontraksiyon yang sering dan fenomena \"R on T\" berisiko menjadi VT/VF.	PVC sesekali biasanya tidak berbahaya. Tiga atau lebih berturut-turut = VT. Pada infark miokard akut, premature ventricular contraction yang sering dan fenomena \"R on T\" berisiko menjadi VT/VF.
assets/i18n/id.json:1	VT	PVC sesekali biasanya tidak berbahaya. Tiga atau lebih berturut-turut = VT. Pada infark miokard akut, PVC yang sering dan fenomena \"R on T\" berisiko menjadi VT/VF.	PVC sesekali biasanya tidak berbahaya. Tiga atau lebih berturut-turut = VT. Pada infark miokard akut, PVC yang sering dan fenomena \"R on T\" berisiko menjadi ventriküler taşikardi/VF.	PVC sesekali biasanya tidak berbahaya. Tiga atau lebih berturut-turut = VT. Pada infark miokard akut, PVC yang sering dan fenomena \"R on T\" berisiko menjadi ventricular tachycardia/VF.
assets/i18n/id.json:1	VF	PVC sesekali biasanya tidak berbahaya. Tiga atau lebih berturut-turut = VT. Pada infark miokard akut, PVC yang sering dan fenomena \"R on T\" berisiko menjadi VT/VF.	PVC sesekali biasanya tidak berbahaya. Tiga atau lebih berturut-turut = VT. Pada infark miokard akut, PVC yang sering dan fenomena \"R on T\" berisiko menjadi VT/ventriküler fibrilasyon.	PVC sesekali biasanya tidak berbahaya. Tiga atau lebih berturut-turut = VT. Pada infark miokard akut, PVC yang sering dan fenomena \"R on T\" berisiko menjadi VT/ventricular fibrillation.
assets/i18n/id.json:1	AF	Pada AF interval R-R tidak teratur total.	Pada atriyal fibrilasyon interval R-R tidak teratur total.	Pada atrial fibrillation interval R-R tidak teratur total.
assets/i18n/id.json:1	VB	VB	ventriküler bigemini	ventricular bigeminy
assets/i18n/id.json:1	VF	VF	ventriküler fibrilasyon	ventricular fibrillation
assets/i18n/id.json:1	ST	ST	sinüs taşikardisi	sinus tachycardia
assets/i18n/id.json:1	PVC	PVC, VT, torsades, IVR, dan pacemaker	prematüre ventriküler kontraksiyon, VT, torsades, IVR, dan pacemaker	premature ventricular contraction, VT, torsades, IVR, dan pacemaker
assets/i18n/id.json:1	VT	PVC, VT, torsades, IVR, dan pacemaker	PVC, ventriküler taşikardi, torsades, IVR, dan pacemaker	PVC, ventricular tachycardia, torsades, IVR, dan pacemaker
assets/i18n/id.json:1	IVR	PVC, VT, torsades, IVR, dan pacemaker	PVC, VT, torsades, idyoventriküler ritim, dan pacemaker	PVC, VT, torsades, idioventricular rhythm, dan pacemaker
assets/i18n/id.json:1	AF	Nadi 150 dan tidak teratur, tekanan darah 75/40, dengan nyeri dada dan bingung. Monitor menunjukkan AF. Bagaimana pendekatanmu?	Nadi 150 dan tidak teratur, tekanan darah 75/40, dengan nyeri dada dan bingung. Monitor menunjukkan atriyal fibrilasyon. Bagaimana pendekatanmu?	Nadi 150 dan tidak teratur, tekanan darah 75/40, dengan nyeri dada dan bingung. Monitor menunjukkan atrial fibrillation. Bagaimana pendekatanmu?
assets/i18n/id.json:1	SVT	SVT mulai tiba-tiba dan berakhir tiba-tiba.	supraventriküler taşikardi mulai tiba-tiba dan berakhir tiba-tiba.	supraventricular tachycardia mulai tiba-tiba dan berakhir tiba-tiba.
assets/i18n/id.json:1	VT	VT	ventriküler taşikardi	ventricular tachycardia
assets/i18n/id.json:1	PVC	Setiap detak kedua adalah PVC.	Setiap detak kedua adalah prematüre ventriküler kontraksiyon.	Setiap detak kedua adalah premature ventricular contraction.
assets/i18n/id.json:1	SA	Impuls lahir di nodus SA, berhenti sebentar di nodus AV, lalu turun melalui berkas His dan serabut Purkinje menuju ventrikel.	Impuls lahir di nodus sinüs aritmisi, berhenti sebentar di nodus AV, lalu turun melalui berkas His dan serabut Purkinje menuju ventrikel.	Impuls lahir di nodus sinus arrhythmia, berhenti sebentar di nodus AV, lalu turun melalui berkas His dan serabut Purkinje menuju ventrikel.
assets/i18n/id.json:1	PVC	Setiap detak normal diikuti PVC: sempit, lebar, sempit, lebar.	Setiap detak normal diikuti prematüre ventriküler kontraksiyon: sempit, lebar, sempit, lebar.	Setiap detak normal diikuti premature ventricular contraction: sempit, lebar, sempit, lebar.
assets/i18n/id.json:1	VT	Pasien tidak sadar, tidak bernapas, dan tidak ada nadi. Monitor menunjukkan irama cepat, lebar, teratur (VT). Apa yang kamu lakukan pertama kali?	Pasien tidak sadar, tidak bernapas, dan tidak ada nadi. Monitor menunjukkan irama cepat, lebar, teratur (ventriküler taşikardi). Apa yang kamu lakukan pertama kali?	Pasien tidak sadar, tidak bernapas, dan tidak ada nadi. Monitor menunjukkan irama cepat, lebar, teratur (ventricular tachycardia). Apa yang kamu lakukan pertama kali?
assets/i18n/id.json:1	SA	Saat nodus SA diam, nodus AV mengambil alih (irama escape).	Saat nodus sinüs aritmisi diam, nodus AV mengambil alih (irama escape).	Saat nodus sinus arrhythmia diam, nodus AV mengambil alih (irama escape).
assets/i18n/id.json:1	SA	Jika nodus SA diam, kira-kira pada laju berapa irama escape nodus AV / junctional menembak?	Jika nodus sinüs aritmisi diam, kira-kira pada laju berapa irama escape nodus AV / junctional menembak?	Jika nodus sinus arrhythmia diam, kira-kira pada laju berapa irama escape nodus AV / junctional menembak?
assets/i18n/id.json:1	PAC	PAC	prematüre atriyal kontraksiyon	premature atrial contraction
assets/i18n/id.json:1	PVC	Dua PVC berturut-turut disebut couplet.	Dua prematüre ventriküler kontraksiyon berturut-turut disebut couplet.	Dua premature ventricular contraction berturut-turut disebut couplet.
assets/i18n/id.json:1	NSR	NSR	normal sinüs ritmi	normal sinus rhythm
assets/i18n/id.json:1	SA	Nodus SA → nodus AV → His → Purkinje	Nodus sinüs aritmisi → nodus AV → His → Purkinje	Nodus sinus arrhythmia → nodus AV → His → Purkinje
assets/i18n/id.json:1	PVC	Pada bigemini ventrikel setiap detak normal diikuti PVC.	Pada bigemini ventrikel setiap detak normal diikuti prematüre ventriküler kontraksiyon.	Pada bigemini ventrikel setiap detak normal diikuti premature ventricular contraction.
assets/i18n/id.json:1	AF	Beda dengan AF: gelombang P ada dan ketidakteraturannya tidak acak.	Beda dengan atriyal fibrilasyon: gelombang P ada dan ketidakteraturannya tidak acak.	Beda dengan atrial fibrillation: gelombang P ada dan ketidakteraturannya tidak acak.
assets/i18n/id.json:1	PVC	Satu QRS sempit dan satu lebar bergantian, setiap detak normal diikuti PVC.	Satu QRS sempit dan satu lebar bergantian, setiap detak normal diikuti prematüre ventriküler kontraksiyon.	Satu QRS sempit dan satu lebar bergantian, setiap detak normal diikuti premature ventricular contraction.
assets/i18n/id.json:1	PAC	Detak dini pada PAC biasanya memiliki QRS sempit.	Detak dini pada prematüre atriyal kontraksiyon biasanya memiliki QRS sempit.	Detak dini pada premature atrial contraction biasanya memiliki QRS sempit.
assets/i18n/id.json:1	VT	VT tanpa nadi diobati seperti VF: defibrilasi.	ventriküler taşikardi tanpa nadi diobati seperti VF: defibrilasi.	ventricular tachycardia tanpa nadi diobati seperti VF: defibrilasi.
assets/i18n/id.json:1	VF	VT tanpa nadi diobati seperti VF: defibrilasi.	VT tanpa nadi diobati seperti ventriküler fibrilasyon: defibrilasi.	VT tanpa nadi diobati seperti ventricular fibrillation: defibrilasi.
assets/i18n/id.json:1	AF	AF, flutter, MAT, PAC, dan aritmia sinus	atriyal fibrilasyon, flutter, MAT, PAC, dan aritmia sinus	atrial fibrillation, flutter, MAT, PAC, dan aritmia sinus
assets/i18n/id.json:1	MAT	AF, flutter, MAT, PAC, dan aritmia sinus	AF, flutter, multifokal atriyal taşikardi, PAC, dan aritmia sinus	AF, flutter, multifocal atrial tachycardia, PAC, dan aritmia sinus
assets/i18n/id.json:1	PAC	AF, flutter, MAT, PAC, dan aritmia sinus	AF, flutter, MAT, prematüre atriyal kontraksiyon, dan aritmia sinus	AF, flutter, MAT, premature atrial contraction, dan aritmia sinus
assets/i18n/id.json:1	PEA	Ada irama terorganisasi tetapi tanpa nadi: ini PEA. Tanpa kejut, RJP + epinefrin, cari H dan T.	Ada irama terorganisasi tetapi tanpa nadi: ini nabızsız elektriksel aktivite. Tanpa kejut, RJP + epinefrin, cari H dan T.	Ada irama terorganisasi tetapi tanpa nadi: ini pulseless electrical activity. Tanpa kejut, RJP + epinefrin, cari H dan T.
assets/i18n/id.json:1	SVT	Pada SVT stabil langkah pertama adalah manuver vagal, lalu adenosin (bolus IV cepat) jika gagal. Jika tidak stabil, kardioversi tersinkron.	Pada supraventriküler taşikardi stabil langkah pertama adalah manuver vagal, lalu adenosin (bolus IV cepat) jika gagal. Jika tidak stabil, kardioversi tersinkron.	Pada supraventricular tachycardia stabil langkah pertama adalah manuver vagal, lalu adenosin (bolus IV cepat) jika gagal. Jika tidak stabil, kardioversi tersinkron.
assets/i18n/id.json:1	PEA	Tidak perlu terapi. Tetapi irama normal di monitor tidak berarti ada nadi. Ingat PEA.	Tidak perlu terapi. Tetapi irama normal di monitor tidak berarti ada nadi. Ingat nabızsız elektriksel aktivite.	Tidak perlu terapi. Tetapi irama normal di monitor tidak berarti ada nadi. Ingat pulseless electrical activity.
assets/i18n/id.json:1	PVC	PVC	prematüre ventriküler kontraksiyon	premature ventricular contraction
assets/i18n/id.json:1	AFL	AFL	atriyal flutter	atrial flutter
assets/i18n/id.json:1	SA	Nodus SA (pacemaker normal)|60-100 x/menit	Nodus sinüs aritmisi (pacemaker normal)|60-100 x/menit	Nodus sinus arrhythmia (pacemaker normal)|60-100 x/menit
assets/i18n/id.json:1	VF	Pada VF pasien biasanya masih ada nadi.	Pada ventriküler fibrilasyon pasien biasanya masih ada nadi.	Pada ventricular fibrillation pasien biasanya masih ada nadi.
assets/i18n/id.json:1	PEA	PEA adalah irama yang dapat di-shock.	nabızsız elektriksel aktivite adalah irama yang dapat di-shock.	pulseless electrical activity adalah irama yang dapat di-shock.
assets/i18n/id.json:1	MAT	Pada MAT gelombang P tidak pernah terlihat.	Pada multifokal atriyal taşikardi gelombang P tidak pernah terlihat.	Pada multifocal atrial tachycardia gelombang P tidak pernah terlihat.
assets/i18n/id.json:1	SA	Purkinje → His → nodus AV → nodus SA	Purkinje → His → nodus AV → nodus sinüs aritmisi	Purkinje → His → nodus AV → nodus sinus arrhythmia
assets/i18n/id.json:1	PVC	Detak muncul dini, diikuti jeda yang biasanya tidak kompensatorik penuh (lebih pendek daripada setelah PVC).	Detak muncul dini, diikuti jeda yang biasanya tidak kompensatorik penuh (lebih pendek daripada setelah prematüre ventriküler kontraksiyon).	Detak muncul dini, diikuti jeda yang biasanya tidak kompensatorik penuh (lebih pendek daripada setelah premature ventricular contraction).
assets/i18n/id.json:1	VT	VT tanpa nadi ditangani seperti VF: RJP berkualitas tinggi dan defibrilasi asinkron.	ventriküler taşikardi tanpa nadi ditangani seperti VF: RJP berkualitas tinggi dan defibrilasi asinkron.	ventricular tachycardia tanpa nadi ditangani seperti VF: RJP berkualitas tinggi dan defibrilasi asinkron.
assets/i18n/id.json:1	VF	VT tanpa nadi ditangani seperti VF: RJP berkualitas tinggi dan defibrilasi asinkron.	VT tanpa nadi ditangani seperti ventriküler fibrilasyon: RJP berkualitas tinggi dan defibrilasi asinkron.	VT tanpa nadi ditangani seperti ventricular fibrillation: RJP berkualitas tinggi dan defibrilasi asinkron.
assets/i18n/id.json:1	SA	Impuls normalnya lahir di nodus SA, yang menembak 60-100 x/menit.	Impuls normalnya lahir di nodus sinüs aritmisi, yang menembak 60-100 x/menit.	Impuls normalnya lahir di nodus sinus arrhythmia, yang menembak 60-100 x/menit.
assets/i18n/id.json:1	VF	VF dapat didefibrilasi: kejut asinkron segera, lalu 2 menit RJP.	ventriküler fibrilasyon dapat didefibrilasi: kejut asinkron segera, lalu 2 menit RJP.	ventricular fibrillation dapat didefibrilasi: kejut asinkron segera, lalu 2 menit RJP.
assets/i18n/id.json:1	AVB-3	AVB-3	tam av blok	complete av block
assets/i18n/id.json:1	VF	Bisa VF kasar atau halus.	Bisa ventriküler fibrilasyon kasar atau halus.	Bisa ventricular fibrillation kasar atau halus.
assets/i18n/id.json:1	AVB-1	AVB-1	birinci derece av blok	first-degree av block
assets/i18n/id.json:1	VF	VF, VT, asistol, PEA, dan torsades	ventriküler fibrilasyon, VT, asistol, PEA, dan torsades	ventricular fibrillation, VT, asistol, PEA, dan torsades
assets/i18n/id.json:1	VT	VF, VT, asistol, PEA, dan torsades	VF, ventriküler taşikardi, asistol, PEA, dan torsades	VF, ventricular tachycardia, asistol, PEA, dan torsades
assets/i18n/id.json:1	PEA	VF, VT, asistol, PEA, dan torsades	VF, VT, asistol, nabızsız elektriksel aktivite, dan torsades	VF, VT, asistol, pulseless electrical activity, dan torsades
assets/i18n/id.json:1	PVC	Jika setiap detak ketiga adalah PVC, disebut trigemini.	Jika setiap detak ketiga adalah prematüre ventriküler kontraksiyon, disebut trigemini.	Jika setiap detak ketiga adalah premature ventricular contraction, disebut trigemini.
assets/i18n/id.json:1	SA	Nodus AV → nodus SA → Purkinje → His	Nodus AV → nodus sinüs aritmisi → Purkinje → His	Nodus AV → nodus sinus arrhythmia → Purkinje → His
assets/i18n/id.json:1	PEA	Irama lambat dan lebar tanpa nadi ditangani sebagai PEA: tanpa kejut, RJP + epinefrin.	Irama lambat dan lebar tanpa nadi ditangani sebagai nabızsız elektriksel aktivite: tanpa kejut, RJP + epinefrin.	Irama lambat dan lebar tanpa nadi ditangani sebagai pulseless electrical activity: tanpa kejut, RJP + epinefrin.
assets/i18n/id.json:1	SA	Makin rendah pacemaker, makin lambat: nodus SA 60-100, junction 40-60, ventrikel 20-40.	Makin rendah pacemaker, makin lambat: nodus sinüs aritmisi 60-100, junction 40-60, ventrikel 20-40.	Makin rendah pacemaker, makin lambat: nodus sinus arrhythmia 60-100, junction 40-60, ventrikel 20-40.
assets/i18n/it.json:1	SA	Il normale schema elettrico del cuore: il nodo SA scarica e l'impulso percorre la via di conduzione normale.	Il normale schema elettrico del cuore: il nodo sinüs aritmisi scarica e l'impulso percorre la via di conduzione normale.	Il normale schema elettrico del cuore: il nodo sinus arrhythmia scarica e l'impulso percorre la via di conduzione normale.
assets/i18n/it.json:1	SA	L'impulso nasce nel nodo SA e si diffonde negli atri: l'onda P.	L'impulso nasce nel nodo sinüs aritmisi e si diffonde negli atri: l'onda P.	L'impulso nasce nel nodo sinus arrhythmia e si diffonde negli atri: l'onda P.
assets/i18n/it.json:1	PM	PM	pacemaker ritmi	paced rhythm
assets/i18n/it.json:1	PEA	Nella PEA sul monitor si può vedere un ritmo organizzato, ma il polso non si sente.	Nella nabızsız elektriksel aktivite sul monitor si può vedere un ritmo organizzato, ma il polso non si sente.	Nella pulseless electrical activity sul monitor si può vedere un ritmo organizzato, ma il polso non si sente.
assets/i18n/it.json:1	TdP	TdP	torsades de pointes	torsades de pointes
assets/i18n/it.json:1	PEA	Prima il polso: se non c'è polso, gestiscilo come PEA (RCP + adrenalina, nessuno shock). Con polso e sintomi, segui l'algoritmo della bradicardia (atropina, pacing transcutaneo). Non somministrare antiaritmici.	Prima il polso: se non c'è polso, gestiscilo come nabızsız elektriksel aktivite (RCP + adrenalina, nessuno shock). Con polso e sintomi, segui l'algoritmo della bradicardia (atropina, pacing transcutaneo). Non somministrare antiaritmici.	Prima il polso: se non c'è polso, gestiscilo come pulseless electrical activity (RCP + adrenalina, nessuno shock). Con polso e sintomi, segui l'algoritmo della bradicardia (atropina, pacing transcutaneo). Non somministrare antiaritmici.
assets/i18n/it.json:1	SA	Nodo SA	Nodo sinüs aritmisi	Nodo sinus arrhythmia
assets/i18n/it.json:1	PEA	Ritmo organizzato + assenza di polso = PEA. Guarda sempre il paziente e controlla il polso, non solo il monitor.	Ritmo organizzato + assenza di polso = nabızsız elektriksel aktivite. Guarda sempre il paziente e controlla il polso, non solo il monitor.	Ritmo organizzato + assenza di polso = pulseless electrical activity. Guarda sempre il paziente e controlla il polso, non solo il monitor.
assets/i18n/it.json:1	SA	L'impulso nasce nel nodo SA, si ferma brevemente nel nodo AV, poi scende lungo il fascio di His e le fibre di Purkinje fino ai ventricoli.	L'impulso nasce nel nodo sinüs aritmisi, si ferma brevemente nel nodo AV, poi scende lungo il fascio di His e le fibre di Purkinje fino ai ventricoli.	L'impulso nasce nel nodo sinus arrhythmia, si ferma brevemente nel nodo AV, poi scende lungo il fascio di His e le fibre di Purkinje fino ai ventricoli.
assets/i18n/it.json:1	SA	Quando il nodo SA tace, interviene il nodo AV (ritmo di scappamento).	Quando il nodo sinüs aritmisi tace, interviene il nodo AV (ritmo di scappamento).	Quando il nodo sinus arrhythmia tace, interviene il nodo AV (ritmo di scappamento).
assets/i18n/it.json:1	SA	Se il nodo SA tace, a che frequenza circa scarica un ritmo di scappamento del nodo AV / giunzionale?	Se il nodo sinüs aritmisi tace, a che frequenza circa scarica un ritmo di scappamento del nodo AV / giunzionale?	Se il nodo sinus arrhythmia tace, a che frequenza circa scarica un ritmo di scappamento del nodo AV / giunzionale?
assets/i18n/it.json:1	SA	Nodo SA → nodo AV → His → Purkinje	Nodo sinüs aritmisi → nodo AV → His → Purkinje	Nodo sinus arrhythmia → nodo AV → His → Purkinje
assets/i18n/it.json:1	PEA	C'è un ritmo organizzato ma niente polso: è una PEA. Nessuno shock, RCP + adrenalina, le I e le T.	C'è un ritmo organizzato ma niente polso: è una nabızsız elektriksel aktivite. Nessuno shock, RCP + adrenalina, le I e le T.	C'è un ritmo organizzato ma niente polso: è una pulseless electrical activity. Nessuno shock, RCP + adrenalina, le I e le T.
assets/i18n/it.json:1	PEA	Nessun trattamento necessario. Ma un ritmo normale sul monitor non significa che ci sia polso. Ricorda la PEA.	Nessun trattamento necessario. Ma un ritmo normale sul monitor non significa che ci sia polso. Ricorda la nabızsız elektriksel aktivite.	Nessun trattamento necessario. Ma un ritmo normale sul monitor non significa che ci sia polso. Ricorda la pulseless electrical activity.
assets/i18n/it.json:1	SA	Nodo SA (pacemaker normale)|60-100 bpm	Nodo sinüs aritmisi (pacemaker normale)|60-100 bpm	Nodo sinus arrhythmia (pacemaker normale)|60-100 bpm
assets/i18n/it.json:1	PEA	La PEA è un ritmo defibrillabile.	La nabızsız elektriksel aktivite è un ritmo defibrillabile.	La pulseless electrical activity è un ritmo defibrillabile.
assets/i18n/it.json:1	SA	Purkinje → His → nodo AV → nodo SA	Purkinje → His → nodo AV → nodo sinüs aritmisi	Purkinje → His → nodo AV → nodo sinus arrhythmia
assets/i18n/it.json:1	SA	Normalmente l'impulso nasce nel nodo SA, che scarica a 60-100 bpm.	Normalmente l'impulso nasce nel nodo sinüs aritmisi, che scarica a 60-100 bpm.	Normalmente l'impulso nasce nel nodo sinus arrhythmia, che scarica a 60-100 bpm.
assets/i18n/it.json:1	PEA	FV, TV, asistolia, PEA e torsione di punta	FV, TV, asistolia, nabızsız elektriksel aktivite e torsione di punta	FV, TV, asistolia, pulseless electrical activity e torsione di punta
assets/i18n/it.json:1	SA	Nodo AV → nodo SA → Purkinje → His	Nodo AV → nodo sinüs aritmisi → Purkinje → His	Nodo AV → nodo sinus arrhythmia → Purkinje → His
assets/i18n/it.json:1	PEA	Un ritmo lento e largo senza polso si gestisce come PEA: nessuno shock, RCP + adrenalina.	Un ritmo lento e largo senza polso si gestisce come nabızsız elektriksel aktivite: nessuno shock, RCP + adrenalina.	Un ritmo lento e largo senza polso si gestisce come pulseless electrical activity: nessuno shock, RCP + adrenalina.
assets/i18n/it.json:1	SA	Più il pacemaker è in basso, più è lento: nodo SA 60-100, giunzione 40-60, ventricoli 20-40.	Più il pacemaker è in basso, più è lento: nodo sinüs aritmisi 60-100, giunzione 40-60, ventricoli 20-40.	Più il pacemaker è in basso, più è lento: nodo sinus arrhythmia 60-100, giunzione 40-60, ventricoli 20-40.
assets/i18n/ja.json:1	PVC	規則的に不規則 (正常、PVC、正常、PVC)	規則的に不規則 (正常、prematüre ventriküler kontraksiyon、正常、PVC)	規則的に不規則 (正常、premature ventricular contraction、正常、PVC)
assets/i18n/ja.json:1	PVC	規則的に不規則 (正常、PVC、正常、PVC)	規則的に不規則 (正常、PVC、正常、prematüre ventriküler kontraksiyon)	規則的に不規則 (正常、PVC、正常、premature ventricular contraction)
assets/i18n/ja.json:1	PEA	PEA	nabızsız elektriksel aktivite	pulseless electrical activity
assets/i18n/ja.json:1	AIVR	40～100回/分なら促進心室固有調律 (AIVR) と呼びます。	40～100回/分なら促進心室固有調律 (akselere idyoventriküler ritim) と呼びます。	40～100回/分なら促進心室固有調律 (accelerated idioventricular rhythm) と呼びます。
assets/i18n/ja.json:1	IVR	IVR	idyoventriküler ritim	idioventricular rhythm
assets/i18n/ja.json:1	SVT	SVT	supraventriküler taşikardi	supraventricular tachycardia
assets/i18n/ja.json:1	ASYS	ASYS	asistoli	asystole
assets/i18n/ja.json:1	VF	VF？それともVT？ 🤔	ventriküler fibrilasyon？それともVT？ 🤔	ventricular fibrillation？それともVT？ 🤔
assets/i18n/ja.json:1	PM	PM	pacemaker ritmi	paced rhythm
assets/i18n/ja.json:1	MAT	MAT	multifokal atriyal taşikardi	multifocal atrial tachycardia
assets/i18n/ja.json:1	AF	AF	atriyal fibrilasyon	atrial fibrillation
assets/i18n/ja.json:1	TdP	TdP	torsades de pointes	torsades de pointes
assets/i18n/ja.json:1	VT	心拍数100超でPVCが3連発以上 = VT。	心拍数100超でPVCが3連発以上 = ventriküler taşikardi。	心拍数100超でPVCが3連発以上 = ventricular tachycardia。
assets/i18n/ja.json:1	JR	JR	junctional ritim	junctional rhythm
assets/i18n/ja.json:1	SB	SB	sinüs bradikardisi	sinus bradycardia
assets/i18n/ja.json:1	SA	SA	sinüs aritmisi	sinus arrhythmia
assets/i18n/ja.json:1	PEA	整ったリズム＋脈なし = PEA。モニターだけでなく、必ず患者さんを見て脈を確認しましょう。	整ったリズム＋脈なし = nabızsız elektriksel aktivite。モニターだけでなく、必ず患者さんを見て脈を確認しましょう。	整ったリズム＋脈なし = pulseless electrical activity。モニターだけでなく、必ず患者さんを見て脈を確認しましょう。
assets/i18n/ja.json:1	VT	ときどき出るPVCは通常無害です。3連発以上 = VT。急性心筋梗塞では、頻発するPVCや「R on T」現象はVT/VFのリスクがあります。	ときどき出るPVCは通常無害です。3連発以上 = ventriküler taşikardi。急性心筋梗塞では、頻発するPVCや「R on T」現象はVT/VFのリスクがあります。	ときどき出るPVCは通常無害です。3連発以上 = ventricular tachycardia。急性心筋梗塞では、頻発するPVCや「R on T」現象はVT/VFのリスクがあります。
assets/i18n/ja.json:1	VB	VB	ventriküler bigemini	ventricular bigeminy
assets/i18n/ja.json:1	VF	VF	ventriküler fibrilasyon	ventricular fibrillation
assets/i18n/ja.json:1	ST	ST	sinüs taşikardisi	sinus tachycardia
assets/i18n/ja.json:1	PVC	PVC、VT、トルサード、IVR、ペースメーカー	prematüre ventriküler kontraksiyon、VT、トルサード、IVR、ペースメーカー	premature ventricular contraction、VT、トルサード、IVR、ペースメーカー
assets/i18n/ja.json:1	VT	PVC、VT、トルサード、IVR、ペースメーカー	PVC、ventriküler taşikardi、トルサード、IVR、ペースメーカー	PVC、ventricular tachycardia、トルサード、IVR、ペースメーカー
assets/i18n/ja.json:1	IVR	PVC、VT、トルサード、IVR、ペースメーカー	PVC、VT、トルサード、idyoventriküler ritim、ペースメーカー	PVC、VT、トルサード、idioventricular rhythm、ペースメーカー
assets/i18n/ja.json:1	VT	VT	ventriküler taşikardi	ventricular tachycardia
assets/i18n/ja.json:1	VT	患者さんは意識がなく、呼吸も脈もありません。モニターには速く、幅の広い、規則的なリズム (VT)。最初にすることは？	患者さんは意識がなく、呼吸も脈もありません。モニターには速く、幅の広い、規則的なリズム (ventriküler taşikardi)。最初にすることは？	患者さんは意識がなく、呼吸も脈もありません。モニターには速く、幅の広い、規則的なリズム (ventricular tachycardia)。最初にすることは？
assets/i18n/ja.json:1	PAC	PAC	prematüre atriyal kontraksiyon	premature atrial contraction
assets/i18n/ja.json:1	NSR	NSR	normal sinüs ritmi	normal sinus rhythm
assets/i18n/ja.json:1	AF	AF、粗動、MAT、PAC、洞不整脈	atriyal fibrilasyon、粗動、MAT、PAC、洞不整脈	atrial fibrillation、粗動、MAT、PAC、洞不整脈
assets/i18n/ja.json:1	MAT	AF、粗動、MAT、PAC、洞不整脈	AF、粗動、multifokal atriyal taşikardi、PAC、洞不整脈	AF、粗動、multifocal atrial tachycardia、PAC、洞不整脈
assets/i18n/ja.json:1	PAC	AF、粗動、MAT、PAC、洞不整脈	AF、粗動、MAT、prematüre atriyal kontraksiyon、洞不整脈	AF、粗動、MAT、premature atrial contraction、洞不整脈
assets/i18n/ja.json:1	PVC	PVC	prematüre ventriküler kontraksiyon	premature ventricular contraction
assets/i18n/ja.json:1	AFL	AFL	atriyal flutter	atrial flutter
assets/i18n/ja.json:1	AVB-3	AVB-3	tam av blok	complete av block
assets/i18n/ja.json:1	VF	粗いVF (coarse VF) と細かいVF (fine VF) があります。	粗いVF (coarse ventriküler fibrilasyon) と細かいVF (fine VF) があります。	粗いVF (coarse ventricular fibrillation) と細かいVF (fine VF) があります。
assets/i18n/ja.json:1	VF	粗いVF (coarse VF) と細かいVF (fine VF) があります。	粗いVF (coarse VF) と細かいVF (fine ventriküler fibrilasyon) があります。	粗いVF (coarse VF) と細かいVF (fine ventricular fibrillation) があります。
assets/i18n/ja.json:1	AVB-1	AVB-1	birinci derece av blok	first-degree av block
assets/i18n/ja.json:1	VF	VF、VT、心静止、PEA、トルサード	ventriküler fibrilasyon、VT、心静止、PEA、トルサード	ventricular fibrillation、VT、心静止、PEA、トルサード
assets/i18n/ja.json:1	VT	VF、VT、心静止、PEA、トルサード	VF、ventriküler taşikardi、心静止、PEA、トルサード	VF、ventricular tachycardia、心静止、PEA、トルサード
assets/i18n/ja.json:1	PEA	VF、VT、心静止、PEA、トルサード	VF、VT、心静止、nabızsız elektriksel aktivite、トルサード	VF、VT、心静止、pulseless electrical activity、トルサード
assets/i18n/ko.json:1	PVC	규칙적으로 불규칙 (정상, PVC, 정상, PVC)	규칙적으로 불규칙 (정상, prematüre ventriküler kontraksiyon, 정상, PVC)	규칙적으로 불규칙 (정상, premature ventricular contraction, 정상, PVC)
assets/i18n/ko.json:1	PVC	규칙적으로 불규칙 (정상, PVC, 정상, PVC)	규칙적으로 불규칙 (정상, PVC, 정상, prematüre ventriküler kontraksiyon)	규칙적으로 불규칙 (정상, PVC, 정상, premature ventricular contraction)
assets/i18n/ko.json:1	VT	단형성 VT에서는 무맥성 VT: 심폐소생술 + 비동기화 제세동. 맥박은 있지만 불안정: 동기화 심장율동전환. 안정적: 약물 치료와 전문가 지원.	단형성 VT에서는 무맥성 ventriküler taşikardi: 심폐소생술 + 비동기화 제세동. 맥박은 있지만 불안정: 동기화 심장율동전환. 안정적: 약물 치료와 전문가 지원.	단형성 VT에서는 무맥성 ventricular tachycardia: 심폐소생술 + 비동기화 제세동. 맥박은 있지만 불안정: 동기화 심장율동전환. 안정적: 약물 치료와 전문가 지원.
assets/i18n/ko.json:1	PEA	PEA	nabızsız elektriksel aktivite	pulseless electrical activity
assets/i18n/ko.json:1	AIVR	40-100회/분이면 가속성 심실고유리듬(AIVR)이라고 해요.	40-100회/분이면 가속성 심실고유리듬(akselere idyoventriküler ritim)이라고 해요.	40-100회/분이면 가속성 심실고유리듬(accelerated idioventricular rhythm)이라고 해요.
assets/i18n/ko.json:1	IVR	IVR	idyoventriküler ritim	idioventricular rhythm
assets/i18n/ko.json:1	SVT	SVT	supraventriküler taşikardi	supraventricular tachycardia
assets/i18n/ko.json:1	ASYS	ASYS	asistoli	asystole
assets/i18n/ko.json:1	PM	PM	pacemaker ritmi	paced rhythm
assets/i18n/ko.json:1	MAT	MAT	multifokal atriyal taşikardi	multifocal atrial tachycardia
assets/i18n/ko.json:1	AF	AF	atriyal fibrilasyon	atrial fibrillation
assets/i18n/ko.json:1	TdP	TdP	torsades de pointes	torsades de pointes
assets/i18n/ko.json:1	VT	심박수 100 초과로 PVC가 3개 이상 연속 = VT.	심박수 100 초과로 PVC가 3개 이상 연속 = ventriküler taşikardi.	심박수 100 초과로 PVC가 3개 이상 연속 = ventricular tachycardia.
assets/i18n/ko.json:1	JR	JR	junctional ritim	junctional rhythm
assets/i18n/ko.json:1	SB	SB	sinüs bradikardisi	sinus bradycardia
assets/i18n/ko.json:1	SA	SA	sinüs aritmisi	sinus arrhythmia
assets/i18n/ko.json:1	PEA	조직화된 리듬 + 맥박 없음 = PEA. 모니터만 보지 말고 항상 환자를 보고 맥박을 확인하세요.	조직화된 리듬 + 맥박 없음 = nabızsız elektriksel aktivite. 모니터만 보지 말고 항상 환자를 보고 맥박을 확인하세요.	조직화된 리듬 + 맥박 없음 = pulseless electrical activity. 모니터만 보지 말고 항상 환자를 보고 맥박을 확인하세요.
assets/i18n/ko.json:1	PVC	PVC 앞에는 항상 정상 P파가 있다.	prematüre ventriküler kontraksiyon 앞에는 항상 정상 P파가 있다.	premature ventricular contraction 앞에는 항상 정상 P파가 있다.
assets/i18n/ko.json:1	VT	가끔 나오는 PVC는 대개 무해해요. 3개 이상 연속이면 = VT. 급성 심근경색에서 잦은 PVC와 “R on T” 현상은 VT/VF 위험이 있어요.	가끔 나오는 PVC는 대개 무해해요. 3개 이상 연속이면 = ventriküler taşikardi. 급성 심근경색에서 잦은 PVC와 “R on T” 현상은 VT/VF 위험이 있어요.	가끔 나오는 PVC는 대개 무해해요. 3개 이상 연속이면 = ventricular tachycardia. 급성 심근경색에서 잦은 PVC와 “R on T” 현상은 VT/VF 위험이 있어요.
assets/i18n/ko.json:1	VT	가끔 나오는 PVC는 대개 무해해요. 3개 이상 연속이면 = VT. 급성 심근경색에서 잦은 PVC와 “R on T” 현상은 VT/VF 위험이 있어요.	가끔 나오는 PVC는 대개 무해해요. 3개 이상 연속이면 = VT. 급성 심근경색에서 잦은 PVC와 “R on T” 현상은 ventriküler taşikardi/VF 위험이 있어요.	가끔 나오는 PVC는 대개 무해해요. 3개 이상 연속이면 = VT. 급성 심근경색에서 잦은 PVC와 “R on T” 현상은 ventricular tachycardia/VF 위험이 있어요.
assets/i18n/ko.json:1	VF	가끔 나오는 PVC는 대개 무해해요. 3개 이상 연속이면 = VT. 급성 심근경색에서 잦은 PVC와 “R on T” 현상은 VT/VF 위험이 있어요.	가끔 나오는 PVC는 대개 무해해요. 3개 이상 연속이면 = VT. 급성 심근경색에서 잦은 PVC와 “R on T” 현상은 VT/ventriküler fibrilasyon 위험이 있어요.	가끔 나오는 PVC는 대개 무해해요. 3개 이상 연속이면 = VT. 급성 심근경색에서 잦은 PVC와 “R on T” 현상은 VT/ventricular fibrillation 위험이 있어요.
assets/i18n/ko.json:1	VB	VB	ventriküler bigemini	ventricular bigeminy
assets/i18n/ko.json:1	VF	VF	ventriküler fibrilasyon	ventricular fibrillation
assets/i18n/ko.json:1	ST	ST	sinüs taşikardisi	sinus tachycardia
assets/i18n/ko.json:1	PVC	PVC, VT, 염전성 심실빈맥, IVR, 인공심박동기	prematüre ventriküler kontraksiyon, VT, 염전성 심실빈맥, IVR, 인공심박동기	premature ventricular contraction, VT, 염전성 심실빈맥, IVR, 인공심박동기
assets/i18n/ko.json:1	VT	PVC, VT, 염전성 심실빈맥, IVR, 인공심박동기	PVC, ventriküler taşikardi, 염전성 심실빈맥, IVR, 인공심박동기	PVC, ventricular tachycardia, 염전성 심실빈맥, IVR, 인공심박동기
assets/i18n/ko.json:1	IVR	PVC, VT, 염전성 심실빈맥, IVR, 인공심박동기	PVC, VT, 염전성 심실빈맥, idyoventriküler ritim, 인공심박동기	PVC, VT, 염전성 심실빈맥, idioventricular rhythm, 인공심박동기
assets/i18n/ko.json:1	VT	VT	ventriküler taşikardi	ventricular tachycardia
assets/i18n/ko.json:1	VT	환자가 의식이 없고, 호흡이 없으며, 맥박도 없어요. 모니터에는 빠르고 넓고 규칙적인 리듬(VT)이 보여요. 가장 먼저 무엇을 할까요?	환자가 의식이 없고, 호흡이 없으며, 맥박도 없어요. 모니터에는 빠르고 넓고 규칙적인 리듬(ventriküler taşikardi)이 보여요. 가장 먼저 무엇을 할까요?	환자가 의식이 없고, 호흡이 없으며, 맥박도 없어요. 모니터에는 빠르고 넓고 규칙적인 리듬(ventricular tachycardia)이 보여요. 가장 먼저 무엇을 할까요?
assets/i18n/ko.json:1	PAC	PAC	prematüre atriyal kontraksiyon	premature atrial contraction
assets/i18n/ko.json:1	PVC	PVC 2개가 연속이면 커플릿(2연발)이라고 해요.	prematüre ventriküler kontraksiyon 2개가 연속이면 커플릿(2연발)이라고 해요.	premature ventricular contraction 2개가 연속이면 커플릿(2연발)이라고 해요.
assets/i18n/ko.json:1	NSR	NSR	normal sinüs ritmi	normal sinus rhythm
assets/i18n/ko.json:1	AF	AF, 조동, MAT, PAC, 동부정맥	atriyal fibrilasyon, 조동, MAT, PAC, 동부정맥	atrial fibrillation, 조동, MAT, PAC, 동부정맥
assets/i18n/ko.json:1	MAT	AF, 조동, MAT, PAC, 동부정맥	AF, 조동, multifokal atriyal taşikardi, PAC, 동부정맥	AF, 조동, multifocal atrial tachycardia, PAC, 동부정맥
assets/i18n/ko.json:1	PAC	AF, 조동, MAT, PAC, 동부정맥	AF, 조동, MAT, prematüre atriyal kontraksiyon, 동부정맥	AF, 조동, MAT, premature atrial contraction, 동부정맥
assets/i18n/ko.json:1	PVC	PVC	prematüre ventriküler kontraksiyon	premature ventricular contraction
assets/i18n/ko.json:1	AFL	AFL	atriyal flutter	atrial flutter
assets/i18n/ko.json:1	VF	VF 환자는 대개 맥박이 있다.	ventriküler fibrilasyon 환자는 대개 맥박이 있다.	ventricular fibrillation 환자는 대개 맥박이 있다.
assets/i18n/ko.json:1	PVC	박동이 일찍 나오고, 이어지는 휴지기는 대개 완전 보상성이 아니에요 (PVC 뒤보다 짧음).	박동이 일찍 나오고, 이어지는 휴지기는 대개 완전 보상성이 아니에요 (prematüre ventriküler kontraksiyon 뒤보다 짧음).	박동이 일찍 나오고, 이어지는 휴지기는 대개 완전 보상성이 아니에요 (premature ventricular contraction 뒤보다 짧음).
assets/i18n/ko.json:1	AVB-3	AVB-3	tam av blok	complete av block
assets/i18n/ko.json:1	AVB-1	AVB-1	birinci derece av blok	first-degree av block
assets/i18n/ko.json:1	VF	VF, VT, 무수축, PEA, 염전성 심실빈맥	ventriküler fibrilasyon, VT, 무수축, PEA, 염전성 심실빈맥	ventricular fibrillation, VT, 무수축, PEA, 염전성 심실빈맥
assets/i18n/ko.json:1	VT	VF, VT, 무수축, PEA, 염전성 심실빈맥	VF, ventriküler taşikardi, 무수축, PEA, 염전성 심실빈맥	VF, ventricular tachycardia, 무수축, PEA, 염전성 심실빈맥
assets/i18n/ko.json:1	PEA	VF, VT, 무수축, PEA, 염전성 심실빈맥	VF, VT, 무수축, nabızsız elektriksel aktivite, 염전성 심실빈맥	VF, VT, 무수축, pulseless electrical activity, 염전성 심실빈맥
assets/i18n/nl.json:1	PVC	Regelmatig onregelmatig (normaal, PVC, normaal, PVC)	Regelmatig onregelmatig (normaal, prematüre ventriküler kontraksiyon, normaal, PVC)	Regelmatig onregelmatig (normaal, premature ventricular contraction, normaal, PVC)
assets/i18n/nl.json:1	PVC	Regelmatig onregelmatig (normaal, PVC, normaal, PVC)	Regelmatig onregelmatig (normaal, PVC, normaal, prematüre ventriküler kontraksiyon)	Regelmatig onregelmatig (normaal, PVC, normaal, premature ventricular contraction)
assets/i18n/nl.json:1	VT	Bij monomorfe VT: VT zonder pols: reanimatie + asynchrone defibrillatie. Met pols maar instabiel: gesynchroniseerde cardioversie. Stabiel: medicatie en deskundige ondersteuning.	Bij monomorfe ventriküler taşikardi: VT zonder pols: reanimatie + asynchrone defibrillatie. Met pols maar instabiel: gesynchroniseerde cardioversie. Stabiel: medicatie en deskundige ondersteuning.	Bij monomorfe ventricular tachycardia: VT zonder pols: reanimatie + asynchrone defibrillatie. Met pols maar instabiel: gesynchroniseerde cardioversie. Stabiel: medicatie en deskundige ondersteuning.
assets/i18n/nl.json:1	VT	Bij monomorfe VT: VT zonder pols: reanimatie + asynchrone defibrillatie. Met pols maar instabiel: gesynchroniseerde cardioversie. Stabiel: medicatie en deskundige ondersteuning.	Bij monomorfe VT: ventriküler taşikardi zonder pols: reanimatie + asynchrone defibrillatie. Met pols maar instabiel: gesynchroniseerde cardioversie. Stabiel: medicatie en deskundige ondersteuning.	Bij monomorfe VT: ventricular tachycardia zonder pols: reanimatie + asynchrone defibrillatie. Met pols maar instabiel: gesynchroniseerde cardioversie. Stabiel: medicatie en deskundige ondersteuning.
assets/i18n/nl.json:1	PEA	PEA	nabızsız elektriksel aktivite	pulseless electrical activity
assets/i18n/nl.json:1	PAC	Meestal onschuldig. Frequente PAC’s kunnen een waarschuwingsteken zijn voor AF of SVT, dus kijk naar uitlokkende factoren en klachten.	Meestal onschuldig. Frequente prematüre atriyal kontraksiyon’s kunnen een waarschuwingsteken zijn voor AF of SVT, dus kijk naar uitlokkende factoren en klachten.	Meestal onschuldig. Frequente premature atrial contraction’s kunnen een waarschuwingsteken zijn voor AF of SVT, dus kijk naar uitlokkende factoren en klachten.
assets/i18n/nl.json:1	AF	Meestal onschuldig. Frequente PAC’s kunnen een waarschuwingsteken zijn voor AF of SVT, dus kijk naar uitlokkende factoren en klachten.	Meestal onschuldig. Frequente PAC’s kunnen een waarschuwingsteken zijn voor atriyal fibrilasyon of SVT, dus kijk naar uitlokkende factoren en klachten.	Meestal onschuldig. Frequente PAC’s kunnen een waarschuwingsteken zijn voor atrial fibrillation of SVT, dus kijk naar uitlokkende factoren en klachten.
assets/i18n/nl.json:1	SVT	Meestal onschuldig. Frequente PAC’s kunnen een waarschuwingsteken zijn voor AF of SVT, dus kijk naar uitlokkende factoren en klachten.	Meestal onschuldig. Frequente PAC’s kunnen een waarschuwingsteken zijn voor AF of supraventriküler taşikardi, dus kijk naar uitlokkende factoren en klachten.	Meestal onschuldig. Frequente PAC’s kunnen een waarschuwingsteken zijn voor AF of supraventricular tachycardia, dus kijk naar uitlokkende factoren en klachten.
assets/i18n/nl.json:1	SVT	Bij 2:1-geleiding is de kamerfrequentie ~150 en wordt het verward met SVT.	Bij 2:1-geleiding is de kamerfrequentie ~150 en wordt het verward met supraventriküler taşikardi.	Bij 2:1-geleiding is de kamerfrequentie ~150 en wordt het verward met supraventricular tachycardia.
assets/i18n/nl.json:1	VF	Start onmiddellijk met reanimatie en defibrilleer ongesynchroniseerd. Reanimeer na elke schok 2 minuten en controleer daarna het ritme. Volgens het ACLS-algoritme (AHA) wordt adrenaline na de tweede schok toegediend. Als VF aanhoudt, wordt amiodaron of lidocaïne gegeven.	Start onmiddellijk met reanimatie en defibrilleer ongesynchroniseerd. Reanimeer na elke schok 2 minuten en controleer daarna het ritme. Volgens het ACLS-algoritme (AHA) wordt adrenaline na de tweede schok toegediend. Als ventriküler fibrilasyon aanhoudt, wordt amiodaron of lidocaïne gegeven.	Start onmiddellijk met reanimatie en defibrilleer ongesynchroniseerd. Reanimeer na elke schok 2 minuten en controleer daarna het ritme. Volgens het ACLS-algoritme (AHA) wordt adrenaline na de tweede schok toegediend. Als ventricular fibrillation aanhoudt, wordt amiodaron of lidocaïne gegeven.
assets/i18n/nl.json:1	AIVR	Bij 40-100/min heet het versneld idioventriculair ritme (AIVR).	Bij 40-100/min heet het versneld idioventriculair ritme (akselere idyoventriküler ritim).	Bij 40-100/min heet het versneld idioventriculair ritme (accelerated idioventricular rhythm).
assets/i18n/nl.json:1	IVR	IVR	idyoventriküler ritim	idioventricular rhythm
assets/i18n/nl.json:1	SVT	SVT	supraventriküler taşikardi	supraventricular tachycardia
assets/i18n/nl.json:1	VT	VT zonder pols wordt behandeld als VF: een asynchrone shock, daarna 2 minuten reanimatie.	ventriküler taşikardi zonder pols wordt behandeld als VF: een asynchrone shock, daarna 2 minuten reanimatie.	ventricular tachycardia zonder pols wordt behandeld als VF: een asynchrone shock, daarna 2 minuten reanimatie.
assets/i18n/nl.json:1	VF	VT zonder pols wordt behandeld als VF: een asynchrone shock, daarna 2 minuten reanimatie.	VT zonder pols wordt behandeld als ventriküler fibrilasyon: een asynchrone shock, daarna 2 minuten reanimatie.	VT zonder pols wordt behandeld als ventricular fibrillation: een asynchrone shock, daarna 2 minuten reanimatie.
assets/i18n/nl.json:1	ASYS	ASYS	asistoli	asystole
assets/i18n/nl.json:1	VF	VF of VT? 🤔	ventriküler fibrilasyon of VT? 🤔	ventricular fibrillation of VT? 🤔
assets/i18n/nl.json:1	VT	VF of VT? 🤔	VF of ventriküler taşikardi? 🤔	VF of ventricular tachycardia? 🤔
assets/i18n/nl.json:1	VT	Bij VT zijn de QRS-complexen smal.	Bij ventriküler taşikardi zijn de QRS-complexen smal.	Bij ventricular tachycardia zijn de QRS-complexen smal.
assets/i18n/nl.json:1	PVC	Het QRS van een PVC is breed.	Het QRS van een prematüre ventriküler kontraksiyon is breed.	Het QRS van een premature ventricular contraction is breed.
assets/i18n/nl.json:1	PM	PM	pacemaker ritmi	paced rhythm
assets/i18n/nl.json:1	PAC	Cafeïne, stress en slaapgebrek kunnen PAC’s doen toenemen.	Cafeïne, stress en slaapgebrek kunnen prematüre atriyal kontraksiyon’s doen toenemen.	Cafeïne, stress en slaapgebrek kunnen premature atrial contraction’s doen toenemen.
assets/i18n/nl.json:1	PAC	De vroege slag bij een PAC heeft een breed, vreemd gevormd QRS.	De vroege slag bij een prematüre atriyal kontraksiyon heeft een breed, vreemd gevormd QRS.	De vroege slag bij een premature atrial contraction heeft een breed, vreemd gevormd QRS.
assets/i18n/nl.json:1	MAT	MAT	multifokal atriyal taşikardi	multifocal atrial tachycardia
assets/i18n/nl.json:1	VT	Behandel een tachycardie met breed complex als VT tot het tegendeel is bewezen.	Behandel een tachycardie met breed complex als ventriküler taşikardi tot het tegendeel is bewezen.	Behandel een tachycardie met breed complex als ventricular tachycardia tot het tegendeel is bewezen.
assets/i18n/nl.json:1	AF	AF	atriyal fibrilasyon	atrial fibrillation
assets/i18n/nl.json:1	PEA	Bij PEA is op de monitor een georganiseerd ritme te zien maar voel je geen pols.	Bij nabızsız elektriksel aktivite is op de monitor een georganiseerd ritme te zien maar voel je geen pols.	Bij pulseless electrical activity is op de monitor een georganiseerd ritme te zien maar voel je geen pols.
assets/i18n/nl.json:1	VF	Defibrillatie (een shock) is geïndiceerd bij VF.	Defibrillatie (een shock) is geïndiceerd bij ventriküler fibrilasyon.	Defibrillatie (een shock) is geïndiceerd bij ventricular fibrillation.
assets/i18n/nl.json:1	VF	Het kan overgaan in VF.	Het kan overgaan in ventriküler fibrilasyon.	Het kan overgaan in ventricular fibrillation.
assets/i18n/nl.json:1	TdP	TdP	torsades de pointes	torsades de pointes
assets/i18n/nl.json:1	MAT	Bij MAT zie je minstens drie verschillende P-top-vormen.	Bij multifokal atriyal taşikardi zie je minstens drie verschillende P-top-vormen.	Bij multifocal atrial tachycardia zie je minstens drie verschillende P-top-vormen.
assets/i18n/nl.json:1	PEA	Eerst de pols: is er geen pols, behandel dan als PEA (reanimatie + adrenaline, geen shock). Met pols en klachten volg je het bradycardiealgoritme (atropine, transcutane pacing). Geef geen antiaritmica.	Eerst de pols: is er geen pols, behandel dan als nabızsız elektriksel aktivite (reanimatie + adrenaline, geen shock). Met pols en klachten volg je het bradycardiealgoritme (atropine, transcutane pacing). Geef geen antiaritmica.	Eerst de pols: is er geen pols, behandel dan als pulseless electrical activity (reanimatie + adrenaline, geen shock). Met pols en klachten volg je het bradycardiealgoritme (atropine, transcutane pacing). Geef geen antiaritmica.
assets/i18n/nl.json:1	VT	VT zonder pols wordt behandeld met asynchrone defibrillatie.	ventriküler taşikardi zonder pols wordt behandeld met asynchrone defibrillatie.	ventricular tachycardia zonder pols wordt behandeld met asynchrone defibrillatie.
assets/i18n/nl.json:1	PVC	3 of meer PVC’s achter elkaar met een frequentie boven 100 = VT.	3 of meer prematüre ventriküler kontraksiyon’s achter elkaar met een frequentie boven 100 = VT.	3 of meer premature ventricular contraction’s achter elkaar met een frequentie boven 100 = VT.
assets/i18n/nl.json:1	VT	3 of meer PVC’s achter elkaar met een frequentie boven 100 = VT.	3 of meer PVC’s achter elkaar met een frequentie boven 100 = ventriküler taşikardi.	3 of meer PVC’s achter elkaar met een frequentie boven 100 = ventricular tachycardia.
assets/i18n/nl.json:1	JR	JR	junctional ritim	junctional rhythm
assets/i18n/nl.json:1	SVT	SVT is duidelijk onregelmatig.	supraventriküler taşikardi is duidelijk onregelmatig.	supraventricular tachycardia is duidelijk onregelmatig.
assets/i18n/nl.json:1	AF	Bij AF is er een duidelijke P-top vóór elk QRS.	Bij atriyal fibrilasyon is er een duidelijke P-top vóór elk QRS.	Bij atrial fibrillation is er een duidelijke P-top vóór elk QRS.
assets/i18n/nl.json:1	PVC	De PVC’s worden misschien niet als pols gevoeld: de gevoelde frequentie kan lager zijn dan de monitorfrequentie.	De prematüre ventriküler kontraksiyon’s worden misschien niet als pols gevoeld: de gevoelde frequentie kan lager zijn dan de monitorfrequentie.	De premature ventricular contraction’s worden misschien niet als pols gevoeld: de gevoelde frequentie kan lager zijn dan de monitorfrequentie.
assets/i18n/nl.json:1	SB	SB	sinüs bradikardisi	sinus bradycardia
assets/i18n/nl.json:1	SA	SA	sinüs aritmisi	sinus arrhythmia
assets/i18n/nl.json:1	PEA	Georganiseerd ritme + geen pols = PEA. Kijk altijd naar de patiënt en controleer de pols, niet alleen de monitor.	Georganiseerd ritme + geen pols = nabızsız elektriksel aktivite. Kijk altijd naar de patiënt en controleer de pols, niet alleen de monitor.	Georganiseerd ritme + geen pols = pulseless electrical activity. Kijk altijd naar de patiënt en controleer de pols, niet alleen de monitor.
assets/i18n/nl.json:1	PVC	Aan een PVC gaat altijd een normale P-top vooraf.	Aan een prematüre ventriküler kontraksiyon gaat altijd een normale P-top vooraf.	Aan een premature ventricular contraction gaat altijd een normale P-top vooraf.
assets/i18n/nl.json:1	AF	Als de frequentie niet onder controle is, heet het AF met snelle ventriculaire respons.	Als de frequentie niet onder controle is, heet het atriyal fibrilasyon met snelle ventriculaire respons.	Als de frequentie niet onder controle is, heet het atrial fibrillation met snelle ventriculaire respons.
assets/i18n/nl.json:1	AF	Verschil met AF: er zijn wel P-toppen, ze zien er alleen allemaal anders uit.	Verschil met atriyal fibrilasyon: er zijn wel P-toppen, ze zien er alleen allemaal anders uit.	Verschil met atrial fibrillation: er zijn wel P-toppen, ze zien er alleen allemaal anders uit.
assets/i18n/nl.json:1	PVC	Een incidentele PVC is meestal onschuldig. Drie of meer achter elkaar = VT. Bij een acuut MI geven frequente PVC’s en het ‘R-op-T’-fenomeen risico op VT/VF.	Een incidentele prematüre ventriküler kontraksiyon is meestal onschuldig. Drie of meer achter elkaar = VT. Bij een acuut MI geven frequente PVC’s en het ‘R-op-T’-fenomeen risico op VT/VF.	Een incidentele premature ventricular contraction is meestal onschuldig. Drie of meer achter elkaar = VT. Bij een acuut MI geven frequente PVC’s en het ‘R-op-T’-fenomeen risico op VT/VF.
assets/i18n/nl.json:1	VT	Een incidentele PVC is meestal onschuldig. Drie of meer achter elkaar = VT. Bij een acuut MI geven frequente PVC’s en het ‘R-op-T’-fenomeen risico op VT/VF.	Een incidentele PVC is meestal onschuldig. Drie of meer achter elkaar = ventriküler taşikardi. Bij een acuut MI geven frequente PVC’s en het ‘R-op-T’-fenomeen risico op VT/VF.	Een incidentele PVC is meestal onschuldig. Drie of meer achter elkaar = ventricular tachycardia. Bij een acuut MI geven frequente PVC’s en het ‘R-op-T’-fenomeen risico op VT/VF.
assets/i18n/nl.json:1	PVC	Een incidentele PVC is meestal onschuldig. Drie of meer achter elkaar = VT. Bij een acuut MI geven frequente PVC’s en het ‘R-op-T’-fenomeen risico op VT/VF.	Een incidentele PVC is meestal onschuldig. Drie of meer achter elkaar = VT. Bij een acuut MI geven frequente prematüre ventriküler kontraksiyon’s en het ‘R-op-T’-fenomeen risico op VT/VF.	Een incidentele PVC is meestal onschuldig. Drie of meer achter elkaar = VT. Bij een acuut MI geven frequente premature ventricular contraction’s en het ‘R-op-T’-fenomeen risico op VT/VF.
assets/i18n/nl.json:1	VT	Een incidentele PVC is meestal onschuldig. Drie of meer achter elkaar = VT. Bij een acuut MI geven frequente PVC’s en het ‘R-op-T’-fenomeen risico op VT/VF.	Een incidentele PVC is meestal onschuldig. Drie of meer achter elkaar = VT. Bij een acuut MI geven frequente PVC’s en het ‘R-op-T’-fenomeen risico op ventriküler taşikardi/VF.	Een incidentele PVC is meestal onschuldig. Drie of meer achter elkaar = VT. Bij een acuut MI geven frequente PVC’s en het ‘R-op-T’-fenomeen risico op ventricular tachycardia/VF.
assets/i18n/nl.json:1	VF	Een incidentele PVC is meestal onschuldig. Drie of meer achter elkaar = VT. Bij een acuut MI geven frequente PVC’s en het ‘R-op-T’-fenomeen risico op VT/VF.	Een incidentele PVC is meestal onschuldig. Drie of meer achter elkaar = VT. Bij een acuut MI geven frequente PVC’s en het ‘R-op-T’-fenomeen risico op VT/ventriküler fibrilasyon.	Een incidentele PVC is meestal onschuldig. Drie of meer achter elkaar = VT. Bij een acuut MI geven frequente PVC’s en het ‘R-op-T’-fenomeen risico op VT/ventricular fibrillation.
assets/i18n/nl.json:1	AF	Bij AF zijn de R-R-intervallen onregelmatig onregelmatig.	Bij atriyal fibrilasyon zijn de R-R-intervallen onregelmatig onregelmatig.	Bij atrial fibrillation zijn de R-R-intervallen onregelmatig onregelmatig.
assets/i18n/nl.json:1	VB	VB	ventriküler bigemini	ventricular bigeminy
assets/i18n/nl.json:1	VF	VF	ventriküler fibrilasyon	ventricular fibrillation
assets/i18n/nl.json:1	ST	ST	sinüs taşikardisi	sinus tachycardia
assets/i18n/nl.json:1	PVC	PVC, VT, torsades, IVR en pacemaker	prematüre ventriküler kontraksiyon, VT, torsades, IVR en pacemaker	premature ventricular contraction, VT, torsades, IVR en pacemaker
assets/i18n/nl.json:1	VT	PVC, VT, torsades, IVR en pacemaker	PVC, ventriküler taşikardi, torsades, IVR en pacemaker	PVC, ventricular tachycardia, torsades, IVR en pacemaker
assets/i18n/nl.json:1	IVR	PVC, VT, torsades, IVR en pacemaker	PVC, VT, torsades, idyoventriküler ritim en pacemaker	PVC, VT, torsades, idioventricular rhythm en pacemaker
assets/i18n/nl.json:1	AF	De pols is 150 en onregelmatig, bloeddruk 75/40, met pijn op de borst en verwardheid. De monitor toont AF. Wat is je aanpak?	De pols is 150 en onregelmatig, bloeddruk 75/40, met pijn op de borst en verwardheid. De monitor toont atriyal fibrilasyon. Wat is je aanpak?	De pols is 150 en onregelmatig, bloeddruk 75/40, met pijn op de borst en verwardheid. De monitor toont atrial fibrillation. Wat is je aanpak?
assets/i18n/nl.json:1	SVT	SVT begint plotseling en eindigt plotseling.	supraventriküler taşikardi begint plotseling en eindigt plotseling.	supraventricular tachycardia begint plotseling en eindigt plotseling.
assets/i18n/nl.json:1	VT	VT	ventriküler taşikardi	ventricular tachycardia
assets/i18n/nl.json:1	PVC	Elke tweede slag is een PVC.	Elke tweede slag is een prematüre ventriküler kontraksiyon.	Elke tweede slag is een premature ventricular contraction.
assets/i18n/nl.json:1	PVC	Op elke normale slag volgt een PVC: smal, breed, smal, breed.	Op elke normale slag volgt een prematüre ventriküler kontraksiyon: smal, breed, smal, breed.	Op elke normale slag volgt een premature ventricular contraction: smal, breed, smal, breed.
assets/i18n/nl.json:1	VT	De patiënt is bewusteloos, ademt niet en heeft geen pols. De monitor toont een snel, breed, regelmatig ritme (VT). Wat doe je eerst?	De patiënt is bewusteloos, ademt niet en heeft geen pols. De monitor toont een snel, breed, regelmatig ritme (ventriküler taşikardi). Wat doe je eerst?	De patiënt is bewusteloos, ademt niet en heeft geen pols. De monitor toont een snel, breed, regelmatig ritme (ventricular tachycardia). Wat doe je eerst?
assets/i18n/nl.json:1	PAC	PAC	prematüre atriyal kontraksiyon	premature atrial contraction
assets/i18n/nl.json:1	PVC	Twee PVC’s achter elkaar heten een couplet.	Twee prematüre ventriküler kontraksiyon’s achter elkaar heten een couplet.	Twee premature ventricular contraction’s achter elkaar heten een couplet.
assets/i18n/nl.json:1	NSR	NSR	normal sinüs ritmi	normal sinus rhythm
assets/i18n/nl.json:1	PVC	Bij ventriculaire bigeminie volgt op elke normale slag een PVC.	Bij ventriculaire bigeminie volgt op elke normale slag een prematüre ventriküler kontraksiyon.	Bij ventriculaire bigeminie volgt op elke normale slag een premature ventricular contraction.
assets/i18n/nl.json:1	AF	Verschil met AF: P-toppen zijn aanwezig en de onregelmatigheid is niet willekeurig.	Verschil met atriyal fibrilasyon: P-toppen zijn aanwezig en de onregelmatigheid is niet willekeurig.	Verschil met atrial fibrillation: P-toppen zijn aanwezig en de onregelmatigheid is niet willekeurig.
assets/i18n/nl.json:1	PVC	Een smal en een breed QRS wisselen elkaar af, op elke normale slag volgt een PVC.	Een smal en een breed QRS wisselen elkaar af, op elke normale slag volgt een prematüre ventriküler kontraksiyon.	Een smal en een breed QRS wisselen elkaar af, op elke normale slag volgt een premature ventricular contraction.
assets/i18n/nl.json:1	PAC	De vroege slag bij een PAC heeft meestal een smal QRS.	De vroege slag bij een prematüre atriyal kontraksiyon heeft meestal een smal QRS.	De vroege slag bij een premature atrial contraction heeft meestal een smal QRS.
assets/i18n/nl.json:1	VT	VT zonder pols wordt behandeld als VF: defibrillatie.	ventriküler taşikardi zonder pols wordt behandeld als VF: defibrillatie.	ventricular tachycardia zonder pols wordt behandeld als VF: defibrillatie.
assets/i18n/nl.json:1	VF	VT zonder pols wordt behandeld als VF: defibrillatie.	VT zonder pols wordt behandeld als ventriküler fibrilasyon: defibrillatie.	VT zonder pols wordt behandeld als ventricular fibrillation: defibrillatie.
assets/i18n/nl.json:1	AF	AF, flutter, MAT, PAC en sinusaritmie	atriyal fibrilasyon, flutter, MAT, PAC en sinusaritmie	atrial fibrillation, flutter, MAT, PAC en sinusaritmie
assets/i18n/nl.json:1	MAT	AF, flutter, MAT, PAC en sinusaritmie	AF, flutter, multifokal atriyal taşikardi, PAC en sinusaritmie	AF, flutter, multifocal atrial tachycardia, PAC en sinusaritmie
assets/i18n/nl.json:1	PAC	AF, flutter, MAT, PAC en sinusaritmie	AF, flutter, MAT, prematüre atriyal kontraksiyon en sinusaritmie	AF, flutter, MAT, premature atrial contraction en sinusaritmie
assets/i18n/nl.json:1	PEA	Er is een georganiseerd ritme maar geen pols: dit is PEA. Geen shock, reanimatie + adrenaline, de H’s en T’s.	Er is een georganiseerd ritme maar geen pols: dit is nabızsız elektriksel aktivite. Geen shock, reanimatie + adrenaline, de H’s en T’s.	Er is een georganiseerd ritme maar geen pols: dit is pulseless electrical activity. Geen shock, reanimatie + adrenaline, de H’s en T’s.
assets/i18n/nl.json:1	SVT	Bij stabiele SVT is de eerste stap een vagale manoeuvre, daarna adenosine (snelle IV-bolus) als dat niet lukt. Bij instabiliteit gesynchroniseerde cardioversie.	Bij stabiele supraventriküler taşikardi is de eerste stap een vagale manoeuvre, daarna adenosine (snelle IV-bolus) als dat niet lukt. Bij instabiliteit gesynchroniseerde cardioversie.	Bij stabiele supraventricular tachycardia is de eerste stap een vagale manoeuvre, daarna adenosine (snelle IV-bolus) als dat niet lukt. Bij instabiliteit gesynchroniseerde cardioversie.
assets/i18n/nl.json:1	PEA	Een normaal sinusritme heeft op zichzelf geen behandeling nodig. Een normaal ritme op de monitor bevestigt echter niet dat de patiënt een pols heeft. Denk aan PEA.	Een normaal sinusritme heeft op zichzelf geen behandeling nodig. Een normaal ritme op de monitor bevestigt echter niet dat de patiënt een pols heeft. Denk aan nabızsız elektriksel aktivite.	Een normaal sinusritme heeft op zichzelf geen behandeling nodig. Een normaal ritme op de monitor bevestigt echter niet dat de patiënt een pols heeft. Denk aan pulseless electrical activity.
assets/i18n/nl.json:1	PVC	PVC	prematüre ventriküler kontraksiyon	premature ventricular contraction
assets/i18n/nl.json:1	AFL	AFL	atriyal flutter	atrial flutter
assets/i18n/nl.json:1	VF	Bij VF heeft de patiënt meestal een pols.	Bij ventriküler fibrilasyon heeft de patiënt meestal een pols.	Bij ventricular fibrillation heeft de patiënt meestal een pols.
assets/i18n/nl.json:1	PEA	PEA is een defibrilleerbaar ritme.	nabızsız elektriksel aktivite is een defibrilleerbaar ritme.	pulseless electrical activity is een defibrilleerbaar ritme.
assets/i18n/nl.json:1	MAT	Bij MAT zie je nooit een P-top.	Bij multifokal atriyal taşikardi zie je nooit een P-top.	Bij multifocal atrial tachycardia zie je nooit een P-top.
assets/i18n/nl.json:1	PVC	De slag komt vroeg, gevolgd door een pauze die meestal niet volledig compenserend is (korter dan na een PVC).	De slag komt vroeg, gevolgd door een pauze die meestal niet volledig compenserend is (korter dan na een prematüre ventriküler kontraksiyon).	De slag komt vroeg, gevolgd door een pauze die meestal niet volledig compenserend is (korter dan na een premature ventricular contraction).
assets/i18n/nl.json:1	VT	VT zonder pols wordt behandeld als VF: hoogwaardige reanimatie en asynchrone defibrillatie.	ventriküler taşikardi zonder pols wordt behandeld als VF: hoogwaardige reanimatie en asynchrone defibrillatie.	ventricular tachycardia zonder pols wordt behandeld als VF: hoogwaardige reanimatie en asynchrone defibrillatie.
assets/i18n/nl.json:1	VF	VT zonder pols wordt behandeld als VF: hoogwaardige reanimatie en asynchrone defibrillatie.	VT zonder pols wordt behandeld als ventriküler fibrilasyon: hoogwaardige reanimatie en asynchrone defibrillatie.	VT zonder pols wordt behandeld als ventricular fibrillation: hoogwaardige reanimatie en asynchrone defibrillatie.
assets/i18n/nl.json:1	VF	VF is defibrilleerbaar: direct een asynchrone shock, daarna 2 minuten reanimatie.	ventriküler fibrilasyon is defibrilleerbaar: direct een asynchrone shock, daarna 2 minuten reanimatie.	ventricular fibrillation is defibrilleerbaar: direct een asynchrone shock, daarna 2 minuten reanimatie.
assets/i18n/nl.json:1	AVB-3	AVB-3	tam av blok	complete av block
assets/i18n/nl.json:1	VF	Het kan grof of fijn VF zijn.	Het kan grof of fijn ventriküler fibrilasyon zijn.	Het kan grof of fijn ventricular fibrillation zijn.
assets/i18n/nl.json:1	AVB-1	AVB-1	birinci derece av blok	first-degree av block
assets/i18n/nl.json:1	VF	VF, VT, asystolie, PEA en torsades	ventriküler fibrilasyon, VT, asystolie, PEA en torsades	ventricular fibrillation, VT, asystolie, PEA en torsades
assets/i18n/nl.json:1	VT	VF, VT, asystolie, PEA en torsades	VF, ventriküler taşikardi, asystolie, PEA en torsades	VF, ventricular tachycardia, asystolie, PEA en torsades
assets/i18n/nl.json:1	PEA	VF, VT, asystolie, PEA en torsades	VF, VT, asystolie, nabızsız elektriksel aktivite en torsades	VF, VT, asystolie, pulseless electrical activity en torsades
assets/i18n/nl.json:1	PVC	Als elke derde slag een PVC is, heet het trigeminie.	Als elke derde slag een prematüre ventriküler kontraksiyon is, heet het trigeminie.	Als elke derde slag een premature ventricular contraction is, heet het trigeminie.
assets/i18n/nl.json:1	PEA	Een traag, breed ritme zonder pols wordt behandeld als PEA: geen shock, reanimatie + adrenaline.	Een traag, breed ritme zonder pols wordt behandeld als nabızsız elektriksel aktivite: geen shock, reanimatie + adrenaline.	Een traag, breed ritme zonder pols wordt behandeld als pulseless electrical activity: geen shock, reanimatie + adrenaline.
assets/i18n/pl.json:1	PVC	Regularnie nieregularny (prawidłowe, PVC, prawidłowe, PVC)	Regularnie nieregularny (prawidłowe, prematüre ventriküler kontraksiyon, prawidłowe, PVC)	Regularnie nieregularny (prawidłowe, premature ventricular contraction, prawidłowe, PVC)
assets/i18n/pl.json:1	PVC	Regularnie nieregularny (prawidłowe, PVC, prawidłowe, PVC)	Regularnie nieregularny (prawidłowe, PVC, prawidłowe, prematüre ventriküler kontraksiyon)	Regularnie nieregularny (prawidłowe, PVC, prawidłowe, premature ventricular contraction)
assets/i18n/pl.json:1	VT	W monomorficznym VT: VT bez tętna: RKO + defibrylacja niezsynchronizowana. Z tętnem, ale niestabilny: kardiowersja zsynchronizowana. Stabilny: leki i wsparcie specjalisty.	W monomorficznym ventriküler taşikardi: VT bez tętna: RKO + defibrylacja niezsynchronizowana. Z tętnem, ale niestabilny: kardiowersja zsynchronizowana. Stabilny: leki i wsparcie specjalisty.	W monomorficznym ventricular tachycardia: VT bez tętna: RKO + defibrylacja niezsynchronizowana. Z tętnem, ale niestabilny: kardiowersja zsynchronizowana. Stabilny: leki i wsparcie specjalisty.
assets/i18n/pl.json:1	VT	W monomorficznym VT: VT bez tętna: RKO + defibrylacja niezsynchronizowana. Z tętnem, ale niestabilny: kardiowersja zsynchronizowana. Stabilny: leki i wsparcie specjalisty.	W monomorficznym VT: ventriküler taşikardi bez tętna: RKO + defibrylacja niezsynchronizowana. Z tętnem, ale niestabilny: kardiowersja zsynchronizowana. Stabilny: leki i wsparcie specjalisty.	W monomorficznym VT: ventricular tachycardia bez tętna: RKO + defibrylacja niezsynchronizowana. Z tętnem, ale niestabilny: kardiowersja zsynchronizowana. Stabilny: leki i wsparcie specjalisty.
assets/i18n/pl.json:1	PEA	PEA	nabızsız elektriksel aktivite	pulseless electrical activity
assets/i18n/pl.json:1	PAC	Zwykle nieszkodliwe. Częste PAC mogą być sygnałem ostrzegawczym przed AF lub SVT, więc zwróć uwagę na czynniki wyzwalające i objawy.	Zwykle nieszkodliwe. Częste prematüre atriyal kontraksiyon mogą być sygnałem ostrzegawczym przed AF lub SVT, więc zwróć uwagę na czynniki wyzwalające i objawy.	Zwykle nieszkodliwe. Częste premature atrial contraction mogą być sygnałem ostrzegawczym przed AF lub SVT, więc zwróć uwagę na czynniki wyzwalające i objawy.
assets/i18n/pl.json:1	AF	Zwykle nieszkodliwe. Częste PAC mogą być sygnałem ostrzegawczym przed AF lub SVT, więc zwróć uwagę na czynniki wyzwalające i objawy.	Zwykle nieszkodliwe. Częste PAC mogą być sygnałem ostrzegawczym przed atriyal fibrilasyon lub SVT, więc zwróć uwagę na czynniki wyzwalające i objawy.	Zwykle nieszkodliwe. Częste PAC mogą być sygnałem ostrzegawczym przed atrial fibrillation lub SVT, więc zwróć uwagę na czynniki wyzwalające i objawy.
assets/i18n/pl.json:1	SVT	Zwykle nieszkodliwe. Częste PAC mogą być sygnałem ostrzegawczym przed AF lub SVT, więc zwróć uwagę na czynniki wyzwalające i objawy.	Zwykle nieszkodliwe. Częste PAC mogą być sygnałem ostrzegawczym przed AF lub supraventriküler taşikardi, więc zwróć uwagę na czynniki wyzwalające i objawy.	Zwykle nieszkodliwe. Częste PAC mogą być sygnałem ostrzegawczym przed AF lub supraventricular tachycardia, więc zwróć uwagę na czynniki wyzwalające i objawy.
assets/i18n/pl.json:1	SVT	Przy przewodzeniu 2:1 częstość komór wynosi ~150 i łatwo pomylić go z SVT.	Przy przewodzeniu 2:1 częstość komór wynosi ~150 i łatwo pomylić go z supraventriküler taşikardi.	Przy przewodzeniu 2:1 częstość komór wynosi ~150 i łatwo pomylić go z supraventricular tachycardia.
assets/i18n/pl.json:1	VF	Natychmiast rozpocznij RKO i wykonaj defibrylację niezsynchronizowaną. Po każdym wyładowaniu prowadź RKO przez 2 minuty, a następnie oceń rytm. W algorytmie ACLS (AHA) adrenalinę podaje się po drugim wyładowaniu. Jeśli VF się utrzymuje, stosuje się amiodaron lub lidokainę.	Natychmiast rozpocznij RKO i wykonaj defibrylację niezsynchronizowaną. Po każdym wyładowaniu prowadź RKO przez 2 minuty, a następnie oceń rytm. W algorytmie ACLS (AHA) adrenalinę podaje się po drugim wyładowaniu. Jeśli ventriküler fibrilasyon się utrzymuje, stosuje się amiodaron lub lidokainę.	Natychmiast rozpocznij RKO i wykonaj defibrylację niezsynchronizowaną. Po każdym wyładowaniu prowadź RKO przez 2 minuty, a następnie oceń rytm. W algorytmie ACLS (AHA) adrenalinę podaje się po drugim wyładowaniu. Jeśli ventricular fibrillation się utrzymuje, stosuje się amiodaron lub lidokainę.
assets/i18n/pl.json:1	AIVR	Przy 40-100/min nazywa się go przyspieszonym rytmem idiowentrykularnym (AIVR).	Przy 40-100/min nazywa się go przyspieszonym rytmem idiowentrykularnym (akselere idyoventriküler ritim).	Przy 40-100/min nazywa się go przyspieszonym rytmem idiowentrykularnym (accelerated idioventricular rhythm).
assets/i18n/pl.json:1	IVR	IVR	idyoventriküler ritim	idioventricular rhythm
assets/i18n/pl.json:1	SVT	SVT	supraventriküler taşikardi	supraventricular tachycardia
assets/i18n/pl.json:1	VT	VT bez tętna leczy się jak VF: wstrząs niezsynchronizowany, potem 2 minuty RKO.	ventriküler taşikardi bez tętna leczy się jak VF: wstrząs niezsynchronizowany, potem 2 minuty RKO.	ventricular tachycardia bez tętna leczy się jak VF: wstrząs niezsynchronizowany, potem 2 minuty RKO.
assets/i18n/pl.json:1	VF	VT bez tętna leczy się jak VF: wstrząs niezsynchronizowany, potem 2 minuty RKO.	VT bez tętna leczy się jak ventriküler fibrilasyon: wstrząs niezsynchronizowany, potem 2 minuty RKO.	VT bez tętna leczy się jak ventricular fibrillation: wstrząs niezsynchronizowany, potem 2 minuty RKO.
assets/i18n/pl.json:1	ASYS	ASYS	asistoli	asystole
assets/i18n/pl.json:1	VF	VF czy VT? 🤔	ventriküler fibrilasyon czy VT? 🤔	ventricular fibrillation czy VT? 🤔
assets/i18n/pl.json:1	VT	VF czy VT? 🤔	VF czy ventriküler taşikardi? 🤔	VF czy ventricular tachycardia? 🤔
assets/i18n/pl.json:1	VT	W VT zespoły QRS są wąskie.	W ventriküler taşikardi zespoły QRS są wąskie.	W ventricular tachycardia zespoły QRS są wąskie.
assets/i18n/pl.json:1	PVC	QRS w PVC jest szeroki.	QRS w prematüre ventriküler kontraksiyon jest szeroki.	QRS w premature ventricular contraction jest szeroki.
assets/i18n/pl.json:1	PM	PM	pacemaker ritmi	paced rhythm
assets/i18n/pl.json:1	PAC	Kofeina, stres i brak snu mogą nasilać PAC.	Kofeina, stres i brak snu mogą nasilać prematüre atriyal kontraksiyon.	Kofeina, stres i brak snu mogą nasilać premature atrial contraction.
assets/i18n/pl.json:1	PAC	Wczesne pobudzenie w PAC ma szeroki, dziwnie ukształtowany QRS.	Wczesne pobudzenie w prematüre atriyal kontraksiyon ma szeroki, dziwnie ukształtowany QRS.	Wczesne pobudzenie w premature atrial contraction ma szeroki, dziwnie ukształtowany QRS.
assets/i18n/pl.json:1	MAT	MAT	multifokal atriyal taşikardi	multifocal atrial tachycardia
assets/i18n/pl.json:1	VT	Częstoskurcz z szerokimi zespołami QRS traktuj jak VT, dopóki nie zostanie ustalone inne rozpoznanie.	Częstoskurcz z szerokimi zespołami QRS traktuj jak ventriküler taşikardi, dopóki nie zostanie ustalone inne rozpoznanie.	Częstoskurcz z szerokimi zespołami QRS traktuj jak ventricular tachycardia, dopóki nie zostanie ustalone inne rozpoznanie.
assets/i18n/pl.json:1	AF	AF	atriyal fibrilasyon	atrial fibrillation
assets/i18n/pl.json:1	PEA	W PEA na monitorze widać zorganizowany rytm, ale tętno nie jest wyczuwalne.	W nabızsız elektriksel aktivite na monitorze widać zorganizowany rytm, ale tętno nie jest wyczuwalne.	W pulseless electrical activity na monitorze widać zorganizowany rytm, ale tętno nie jest wyczuwalne.
assets/i18n/pl.json:1	VF	W VF wskazana jest defibrylacja (wstrząs).	W ventriküler fibrilasyon wskazana jest defibrylacja (wstrząs).	W ventricular fibrillation wskazana jest defibrylacja (wstrząs).
assets/i18n/pl.json:1	VF	Może przejść w VF.	Może przejść w ventriküler fibrilasyon.	Może przejść w ventricular fibrillation.
assets/i18n/pl.json:1	TdP	TdP	torsades de pointes	torsades de pointes
assets/i18n/pl.json:1	MAT	W MAT widoczne są co najmniej trzy różne kształty załamka P.	W multifokal atriyal taşikardi widoczne są co najmniej trzy różne kształty załamka P.	W multifocal atrial tachycardia widoczne są co najmniej trzy różne kształty załamka P.
assets/i18n/pl.json:1	PEA	Najpierw tętno: jeśli go nie ma, postępuj jak w PEA (RKO + adrenalina, bez wstrząsu). Przy wyczuwalnym tętnie i objawach postępuj według algorytmu bradykardii (atropina, stymulacja przezskórna). Nie podawaj leków antyarytmicznych.	Najpierw tętno: jeśli go nie ma, postępuj jak w nabızsız elektriksel aktivite (RKO + adrenalina, bez wstrząsu). Przy wyczuwalnym tętnie i objawach postępuj według algorytmu bradykardii (atropina, stymulacja przezskórna). Nie podawaj leków antyarytmicznych.	Najpierw tętno: jeśli go nie ma, postępuj jak w pulseless electrical activity (RKO + adrenalina, bez wstrząsu). Przy wyczuwalnym tętnie i objawach postępuj według algorytmu bradykardii (atropina, stymulacja przezskórna). Nie podawaj leków antyarytmicznych.
assets/i18n/pl.json:1	VT	VT bez tętna leczy się defibrylacją niezsynchronizowaną.	ventriküler taşikardi bez tętna leczy się defibrylacją niezsynchronizowaną.	ventricular tachycardia bez tętna leczy się defibrylacją niezsynchronizowaną.
assets/i18n/pl.json:1	PVC	3 lub więcej PVC z rzędu przy częstości powyżej 100 = VT.	3 lub więcej prematüre ventriküler kontraksiyon z rzędu przy częstości powyżej 100 = VT.	3 lub więcej premature ventricular contraction z rzędu przy częstości powyżej 100 = VT.
assets/i18n/pl.json:1	VT	3 lub więcej PVC z rzędu przy częstości powyżej 100 = VT.	3 lub więcej PVC z rzędu przy częstości powyżej 100 = ventriküler taşikardi.	3 lub więcej PVC z rzędu przy częstości powyżej 100 = ventricular tachycardia.
assets/i18n/pl.json:1	JR	JR	junctional ritim	junctional rhythm
assets/i18n/pl.json:1	SVT	SVT jest wyraźnie nieregularny.	supraventriküler taşikardi jest wyraźnie nieregularny.	supraventricular tachycardia jest wyraźnie nieregularny.
assets/i18n/pl.json:1	AF	W AF przed każdym QRS jest wyraźny załamek P.	W atriyal fibrilasyon przed każdym QRS jest wyraźny załamek P.	W atrial fibrillation przed każdym QRS jest wyraźny załamek P.
assets/i18n/pl.json:1	PVC	PVC może nie być wyczuwalne jako tętno: częstość wyczuwana palpacyjnie może być niższa niż na monitorze.	prematüre ventriküler kontraksiyon może nie być wyczuwalne jako tętno: częstość wyczuwana palpacyjnie może być niższa niż na monitorze.	premature ventricular contraction może nie być wyczuwalne jako tętno: częstość wyczuwana palpacyjnie może być niższa niż na monitorze.
assets/i18n/pl.json:1	SB	SB	sinüs bradikardisi	sinus bradycardia
assets/i18n/pl.json:1	SA	SA	sinüs aritmisi	sinus arrhythmia
assets/i18n/pl.json:1	PEA	Zorganizowany rytm + brak tętna = PEA. Zawsze patrz na pacjenta i sprawdzaj tętno, nie tylko monitor.	Zorganizowany rytm + brak tętna = nabızsız elektriksel aktivite. Zawsze patrz na pacjenta i sprawdzaj tętno, nie tylko monitor.	Zorganizowany rytm + brak tętna = pulseless electrical activity. Zawsze patrz na pacjenta i sprawdzaj tętno, nie tylko monitor.
assets/i18n/pl.json:1	PVC	PVC jest zawsze poprzedzone prawidłowym załamkiem P.	prematüre ventriküler kontraksiyon jest zawsze poprzedzone prawidłowym załamkiem P.	premature ventricular contraction jest zawsze poprzedzone prawidłowym załamkiem P.
assets/i18n/pl.json:1	AF	Gdy częstość jest niekontrolowana, mówi się o AF z szybką czynnością komór.	Gdy częstość jest niekontrolowana, mówi się o atriyal fibrilasyon z szybką czynnością komór.	Gdy częstość jest niekontrolowana, mówi się o atrial fibrillation z szybką czynnością komór.
assets/i18n/pl.json:1	AF	Różnica względem AF: załamki P istnieją, każdy tylko wygląda inaczej.	Różnica względem atriyal fibrilasyon: załamki P istnieją, każdy tylko wygląda inaczej.	Różnica względem atrial fibrillation: załamki P istnieją, każdy tylko wygląda inaczej.
assets/i18n/pl.json:1	PVC	Pojedyncze PVC jest zwykle nieszkodliwe. Trzy lub więcej z rzędu = VT. W ostrym zawale częste PVC i zjawisko „R na T” niosą ryzyko VT/VF.	Pojedyncze prematüre ventriküler kontraksiyon jest zwykle nieszkodliwe. Trzy lub więcej z rzędu = VT. W ostrym zawale częste PVC i zjawisko „R na T” niosą ryzyko VT/VF.	Pojedyncze premature ventricular contraction jest zwykle nieszkodliwe. Trzy lub więcej z rzędu = VT. W ostrym zawale częste PVC i zjawisko „R na T” niosą ryzyko VT/VF.
assets/i18n/pl.json:1	VT	Pojedyncze PVC jest zwykle nieszkodliwe. Trzy lub więcej z rzędu = VT. W ostrym zawale częste PVC i zjawisko „R na T” niosą ryzyko VT/VF.	Pojedyncze PVC jest zwykle nieszkodliwe. Trzy lub więcej z rzędu = ventriküler taşikardi. W ostrym zawale częste PVC i zjawisko „R na T” niosą ryzyko VT/VF.	Pojedyncze PVC jest zwykle nieszkodliwe. Trzy lub więcej z rzędu = ventricular tachycardia. W ostrym zawale częste PVC i zjawisko „R na T” niosą ryzyko VT/VF.
assets/i18n/pl.json:1	PVC	Pojedyncze PVC jest zwykle nieszkodliwe. Trzy lub więcej z rzędu = VT. W ostrym zawale częste PVC i zjawisko „R na T” niosą ryzyko VT/VF.	Pojedyncze PVC jest zwykle nieszkodliwe. Trzy lub więcej z rzędu = VT. W ostrym zawale częste prematüre ventriküler kontraksiyon i zjawisko „R na T” niosą ryzyko VT/VF.	Pojedyncze PVC jest zwykle nieszkodliwe. Trzy lub więcej z rzędu = VT. W ostrym zawale częste premature ventricular contraction i zjawisko „R na T” niosą ryzyko VT/VF.
assets/i18n/pl.json:1	VT	Pojedyncze PVC jest zwykle nieszkodliwe. Trzy lub więcej z rzędu = VT. W ostrym zawale częste PVC i zjawisko „R na T” niosą ryzyko VT/VF.	Pojedyncze PVC jest zwykle nieszkodliwe. Trzy lub więcej z rzędu = VT. W ostrym zawale częste PVC i zjawisko „R na T” niosą ryzyko ventriküler taşikardi/VF.	Pojedyncze PVC jest zwykle nieszkodliwe. Trzy lub więcej z rzędu = VT. W ostrym zawale częste PVC i zjawisko „R na T” niosą ryzyko ventricular tachycardia/VF.
assets/i18n/pl.json:1	VF	Pojedyncze PVC jest zwykle nieszkodliwe. Trzy lub więcej z rzędu = VT. W ostrym zawale częste PVC i zjawisko „R na T” niosą ryzyko VT/VF.	Pojedyncze PVC jest zwykle nieszkodliwe. Trzy lub więcej z rzędu = VT. W ostrym zawale częste PVC i zjawisko „R na T” niosą ryzyko VT/ventriküler fibrilasyon.	Pojedyncze PVC jest zwykle nieszkodliwe. Trzy lub więcej z rzędu = VT. W ostrym zawale częste PVC i zjawisko „R na T” niosą ryzyko VT/ventricular fibrillation.
assets/i18n/pl.json:1	AF	W AF odstępy R-R są nieregularnie nieregularne.	W atriyal fibrilasyon odstępy R-R są nieregularnie nieregularne.	W atrial fibrillation odstępy R-R są nieregularnie nieregularne.
assets/i18n/pl.json:1	VB	VB	ventriküler bigemini	ventricular bigeminy
assets/i18n/pl.json:1	VF	VF	ventriküler fibrilasyon	ventricular fibrillation
assets/i18n/pl.json:1	ST	ST	sinüs taşikardisi	sinus tachycardia
assets/i18n/pl.json:1	PVC	PVC, VT, torsades, IVR i stymulator	prematüre ventriküler kontraksiyon, VT, torsades, IVR i stymulator	premature ventricular contraction, VT, torsades, IVR i stymulator
assets/i18n/pl.json:1	VT	PVC, VT, torsades, IVR i stymulator	PVC, ventriküler taşikardi, torsades, IVR i stymulator	PVC, ventricular tachycardia, torsades, IVR i stymulator
assets/i18n/pl.json:1	IVR	PVC, VT, torsades, IVR i stymulator	PVC, VT, torsades, idyoventriküler ritim i stymulator	PVC, VT, torsades, idioventricular rhythm i stymulator
assets/i18n/pl.json:1	AF	Tętno wynosi 150 i jest nieregularne, ciśnienie 75/40, z bólem w klatce piersiowej i splątaniem. Monitor pokazuje AF. Jakie jest postępowanie?	Tętno wynosi 150 i jest nieregularne, ciśnienie 75/40, z bólem w klatce piersiowej i splątaniem. Monitor pokazuje atriyal fibrilasyon. Jakie jest postępowanie?	Tętno wynosi 150 i jest nieregularne, ciśnienie 75/40, z bólem w klatce piersiowej i splątaniem. Monitor pokazuje atrial fibrillation. Jakie jest postępowanie?
assets/i18n/pl.json:1	SVT	SVT zaczyna się nagle i nagle kończy.	supraventriküler taşikardi zaczyna się nagle i nagle kończy.	supraventricular tachycardia zaczyna się nagle i nagle kończy.
assets/i18n/pl.json:1	VT	VT	ventriküler taşikardi	ventricular tachycardia
assets/i18n/pl.json:1	PVC	Co drugie uderzenie to PVC.	Co drugie uderzenie to prematüre ventriküler kontraksiyon.	Co drugie uderzenie to premature ventricular contraction.
assets/i18n/pl.json:1	PVC	Po każdym prawidłowym uderzeniu następuje PVC: wąski, szeroki, wąski, szeroki.	Po każdym prawidłowym uderzeniu następuje prematüre ventriküler kontraksiyon: wąski, szeroki, wąski, szeroki.	Po każdym prawidłowym uderzeniu następuje premature ventricular contraction: wąski, szeroki, wąski, szeroki.
assets/i18n/pl.json:1	VT	Pacjent jest nieprzytomny, nie oddycha i nie ma tętna. Monitor pokazuje szybki, szeroki, regularny rytm (VT). Co robisz najpierw?	Pacjent jest nieprzytomny, nie oddycha i nie ma tętna. Monitor pokazuje szybki, szeroki, regularny rytm (ventriküler taşikardi). Co robisz najpierw?	Pacjent jest nieprzytomny, nie oddycha i nie ma tętna. Monitor pokazuje szybki, szeroki, regularny rytm (ventricular tachycardia). Co robisz najpierw?
assets/i18n/pl.json:1	PAC	PAC	prematüre atriyal kontraksiyon	premature atrial contraction
assets/i18n/pl.json:1	PVC	Dwa PVC z rzędu nazywa się parą.	Dwa prematüre ventriküler kontraksiyon z rzędu nazywa się parą.	Dwa premature ventricular contraction z rzędu nazywa się parą.
assets/i18n/pl.json:1	NSR	NSR	normal sinüs ritmi	normal sinus rhythm
assets/i18n/pl.json:1	SA	Węzeł SA → węzeł AV → His → Purkinje	Węzeł sinüs aritmisi → węzeł AV → His → Purkinje	Węzeł sinus arrhythmia → węzeł AV → His → Purkinje
assets/i18n/pl.json:1	PVC	W bigeminii komorowej po każdym prawidłowym uderzeniu następuje PVC.	W bigeminii komorowej po każdym prawidłowym uderzeniu następuje prematüre ventriküler kontraksiyon.	W bigeminii komorowej po każdym prawidłowym uderzeniu następuje premature ventricular contraction.
assets/i18n/pl.json:1	AF	Różnica względem AF: załamki P są obecne, a nieregularność nie jest przypadkowa.	Różnica względem atriyal fibrilasyon: załamki P są obecne, a nieregularność nie jest przypadkowa.	Różnica względem atrial fibrillation: załamki P są obecne, a nieregularność nie jest przypadkowa.
assets/i18n/pl.json:1	PVC	Na przemian wąski i szeroki QRS, po każdym prawidłowym uderzeniu następuje PVC.	Na przemian wąski i szeroki QRS, po każdym prawidłowym uderzeniu następuje prematüre ventriküler kontraksiyon.	Na przemian wąski i szeroki QRS, po każdym prawidłowym uderzeniu następuje premature ventricular contraction.
assets/i18n/pl.json:1	PAC	Wczesne pobudzenie w PAC zwykle ma wąski QRS.	Wczesne pobudzenie w prematüre atriyal kontraksiyon zwykle ma wąski QRS.	Wczesne pobudzenie w premature atrial contraction zwykle ma wąski QRS.
assets/i18n/pl.json:1	VT	VT bez tętna leczy się jak VF: defibrylacją.	ventriküler taşikardi bez tętna leczy się jak VF: defibrylacją.	ventricular tachycardia bez tętna leczy się jak VF: defibrylacją.
assets/i18n/pl.json:1	VF	VT bez tętna leczy się jak VF: defibrylacją.	VT bez tętna leczy się jak ventriküler fibrilasyon: defibrylacją.	VT bez tętna leczy się jak ventricular fibrillation: defibrylacją.
assets/i18n/pl.json:1	AF	AF, trzepotanie, MAT, PAC i arytmia zatokowa	atriyal fibrilasyon, trzepotanie, MAT, PAC i arytmia zatokowa	atrial fibrillation, trzepotanie, MAT, PAC i arytmia zatokowa
assets/i18n/pl.json:1	MAT	AF, trzepotanie, MAT, PAC i arytmia zatokowa	AF, trzepotanie, multifokal atriyal taşikardi, PAC i arytmia zatokowa	AF, trzepotanie, multifocal atrial tachycardia, PAC i arytmia zatokowa
assets/i18n/pl.json:1	PAC	AF, trzepotanie, MAT, PAC i arytmia zatokowa	AF, trzepotanie, MAT, prematüre atriyal kontraksiyon i arytmia zatokowa	AF, trzepotanie, MAT, premature atrial contraction i arytmia zatokowa
assets/i18n/pl.json:1	PEA	Jest zorganizowany rytm, ale brak tętna: to PEA. Bez wstrząsu, RKO + adrenalina, 4H i 4T.	Jest zorganizowany rytm, ale brak tętna: to nabızsız elektriksel aktivite. Bez wstrząsu, RKO + adrenalina, 4H i 4T.	Jest zorganizowany rytm, ale brak tętna: to pulseless electrical activity. Bez wstrząsu, RKO + adrenalina, 4H i 4T.
assets/i18n/pl.json:1	SVT	W stabilnym SVT pierwszym krokiem jest próba wagalna, potem adenozyna (szybki bolus dożylny), jeśli zawiedzie. Jeśli niestabilny, kardiowersja zsynchronizowana.	W stabilnym supraventriküler taşikardi pierwszym krokiem jest próba wagalna, potem adenozyna (szybki bolus dożylny), jeśli zawiedzie. Jeśli niestabilny, kardiowersja zsynchronizowana.	W stabilnym supraventricular tachycardia pierwszym krokiem jest próba wagalna, potem adenozyna (szybki bolus dożylny), jeśli zawiedzie. Jeśli niestabilny, kardiowersja zsynchronizowana.
assets/i18n/pl.json:1	PEA	Prawidłowy rytm zatokowy sam w sobie nie wymaga leczenia. Prawidłowy zapis na monitorze nie potwierdza jednak obecności tętna. Pamiętaj o PEA.	Prawidłowy rytm zatokowy sam w sobie nie wymaga leczenia. Prawidłowy zapis na monitorze nie potwierdza jednak obecności tętna. Pamiętaj o nabızsız elektriksel aktivite.	Prawidłowy rytm zatokowy sam w sobie nie wymaga leczenia. Prawidłowy zapis na monitorze nie potwierdza jednak obecności tętna. Pamiętaj o pulseless electrical activity.
assets/i18n/pl.json:1	PVC	PVC	prematüre ventriküler kontraksiyon	premature ventricular contraction
assets/i18n/pl.json:1	AFL	AFL	atriyal flutter	atrial flutter
assets/i18n/pl.json:1	VF	W VF pacjent zwykle ma tętno.	W ventriküler fibrilasyon pacjent zwykle ma tętno.	W ventricular fibrillation pacjent zwykle ma tętno.
assets/i18n/pl.json:1	PEA	PEA jest rytmem do defibrylacji.	nabızsız elektriksel aktivite jest rytmem do defibrylacji.	pulseless electrical activity jest rytmem do defibrylacji.
assets/i18n/pl.json:1	MAT	W MAT nigdy nie widać załamka P.	W multifokal atriyal taşikardi nigdy nie widać załamka P.	W multifocal atrial tachycardia nigdy nie widać załamka P.
assets/i18n/pl.json:1	SA	Purkinje → His → węzeł AV → węzeł SA	Purkinje → His → węzeł AV → węzeł sinüs aritmisi	Purkinje → His → węzeł AV → węzeł sinus arrhythmia
assets/i18n/pl.json:1	PVC	Pobudzenie pojawia się wcześnie, po nim następuje przerwa, która zwykle nie jest w pełni wyrównawcza (krótsza niż po PVC).	Pobudzenie pojawia się wcześnie, po nim następuje przerwa, która zwykle nie jest w pełni wyrównawcza (krótsza niż po prematüre ventriküler kontraksiyon).	Pobudzenie pojawia się wcześnie, po nim następuje przerwa, która zwykle nie jest w pełni wyrównawcza (krótsza niż po premature ventricular contraction).
assets/i18n/pl.json:1	VT	W VT bez tętna postępuje się tak jak w VF: wysokiej jakości RKO i defibrylacja niezsynchronizowana.	W ventriküler taşikardi bez tętna postępuje się tak jak w VF: wysokiej jakości RKO i defibrylacja niezsynchronizowana.	W ventricular tachycardia bez tętna postępuje się tak jak w VF: wysokiej jakości RKO i defibrylacja niezsynchronizowana.
assets/i18n/pl.json:1	VF	W VT bez tętna postępuje się tak jak w VF: wysokiej jakości RKO i defibrylacja niezsynchronizowana.	W VT bez tętna postępuje się tak jak w ventriküler fibrilasyon: wysokiej jakości RKO i defibrylacja niezsynchronizowana.	W VT bez tętna postępuje się tak jak w ventricular fibrillation: wysokiej jakości RKO i defibrylacja niezsynchronizowana.
assets/i18n/pl.json:1	VF	VF to rytm do defibrylacji: natychmiastowy wstrząs niezsynchronizowany, potem 2 minuty RKO.	ventriküler fibrilasyon to rytm do defibrylacji: natychmiastowy wstrząs niezsynchronizowany, potem 2 minuty RKO.	ventricular fibrillation to rytm do defibrylacji: natychmiastowy wstrząs niezsynchronizowany, potem 2 minuty RKO.
assets/i18n/pl.json:1	VF	Może to być VF grubofalowe lub drobnofalowe.	Może to być ventriküler fibrilasyon grubofalowe lub drobnofalowe.	Może to być ventricular fibrillation grubofalowe lub drobnofalowe.
assets/i18n/pl.json:1	VF	VF, VT, asystolia, PEA i torsade de pointes	ventriküler fibrilasyon, VT, asystolia, PEA i torsade de pointes	ventricular fibrillation, VT, asystolia, PEA i torsade de pointes
assets/i18n/pl.json:1	VT	VF, VT, asystolia, PEA i torsade de pointes	VF, ventriküler taşikardi, asystolia, PEA i torsade de pointes	VF, ventricular tachycardia, asystolia, PEA i torsade de pointes
assets/i18n/pl.json:1	PEA	VF, VT, asystolia, PEA i torsade de pointes	VF, VT, asystolia, nabızsız elektriksel aktivite i torsade de pointes	VF, VT, asystolia, pulseless electrical activity i torsade de pointes
assets/i18n/pl.json:1	PVC	Jeśli PVC jest co trzecim uderzeniem, to trigeminia.	Jeśli prematüre ventriküler kontraksiyon jest co trzecim uderzeniem, to trigeminia.	Jeśli premature ventricular contraction jest co trzecim uderzeniem, to trigeminia.
assets/i18n/pl.json:1	SA	Węzeł AV → węzeł SA → Purkinje → His	Węzeł AV → węzeł sinüs aritmisi → Purkinje → His	Węzeł AV → węzeł sinus arrhythmia → Purkinje → His
assets/i18n/pl.json:1	PEA	Wolny, szeroki rytm bez tętna traktuje się jak PEA: bez wstrząsu, RKO + adrenalina.	Wolny, szeroki rytm bez tętna traktuje się jak nabızsız elektriksel aktivite: bez wstrząsu, RKO + adrenalina.	Wolny, szeroki rytm bez tętna traktuje się jak pulseless electrical activity: bez wstrząsu, RKO + adrenalina.
assets/i18n/pt-BR.json:1	SA	O impulso nasce no nó sinusal (SA) e se espalha pelos átrios: a onda P.	O impulso nasce no nó sinusal (sinüs aritmisi) e se espalha pelos átrios: a onda P.	O impulso nasce no nó sinusal (sinus arrhythmia) e se espalha pelos átrios: a onda P.
assets/i18n/pt-BR.json:1	TdP	TdP	torsades de pointes	torsades de pointes
assets/i18n/pt-BR.json:1	SA	Nó sinusal (SA)	Nó sinusal (sinüs aritmisi)	Nó sinusal (sinus arrhythmia)
assets/i18n/pt-BR.json:1	SA	O impulso nasce no nó sinusal (SA), faz uma breve pausa no nó AV e depois desce pelo feixe de His e pelas fibras de Purkinje até os ventrículos.	O impulso nasce no nó sinusal (sinüs aritmisi), faz uma breve pausa no nó AV e depois desce pelo feixe de His e pelas fibras de Purkinje até os ventrículos.	O impulso nasce no nó sinusal (sinus arrhythmia), faz uma breve pausa no nó AV e depois desce pelo feixe de His e pelas fibras de Purkinje até os ventrículos.
assets/i18n/pt-BR.json:1	SA	Nó SA → nó AV → His → Purkinje	Nó sinüs aritmisi → nó AV → His → Purkinje	Nó sinus arrhythmia → nó AV → His → Purkinje
assets/i18n/pt-BR.json:1	SA	Purkinje → His → nó AV → nó SA	Purkinje → His → nó AV → nó sinüs aritmisi	Purkinje → His → nó AV → nó sinus arrhythmia
assets/i18n/pt-BR.json:1	SA	Nó AV → nó SA → Purkinje → His	Nó AV → nó sinüs aritmisi → Purkinje → His	Nó AV → nó sinus arrhythmia → Purkinje → His
assets/i18n/ru.json:1	TdP	TdP	torsades de pointes	torsades de pointes
assets/i18n/sv.json:1	VT	Vid monomorf VT: Pulslös VT: HLR och osynkroniserad defibrillering. Vid puls och instabilitet: synkroniserad elkonvertering. Vid stabilt tillstånd: läkemedel och stöd av specialist.	Vid monomorf ventriküler taşikardi: Pulslös VT: HLR och osynkroniserad defibrillering. Vid puls och instabilitet: synkroniserad elkonvertering. Vid stabilt tillstånd: läkemedel och stöd av specialist.	Vid monomorf ventricular tachycardia: Pulslös VT: HLR och osynkroniserad defibrillering. Vid puls och instabilitet: synkroniserad elkonvertering. Vid stabilt tillstånd: läkemedel och stöd av specialist.
assets/i18n/sv.json:1	VT	Vid monomorf VT: Pulslös VT: HLR och osynkroniserad defibrillering. Vid puls och instabilitet: synkroniserad elkonvertering. Vid stabilt tillstånd: läkemedel och stöd av specialist.	Vid monomorf VT: Pulslös ventriküler taşikardi: HLR och osynkroniserad defibrillering. Vid puls och instabilitet: synkroniserad elkonvertering. Vid stabilt tillstånd: läkemedel och stöd av specialist.	Vid monomorf VT: Pulslös ventricular tachycardia: HLR och osynkroniserad defibrillering. Vid puls och instabilitet: synkroniserad elkonvertering. Vid stabilt tillstånd: läkemedel och stöd av specialist.
assets/i18n/sv.json:1	PEA	PEA	nabızsız elektriksel aktivite	pulseless electrical activity
assets/i18n/sv.json:1	SVT	Oftast ofarligt. Täta SVES kan vara ett varningstecken för FF eller SVT, så leta efter utlösande faktorer och symtom.	Oftast ofarligt. Täta SVES kan vara ett varningstecken för FF eller supraventriküler taşikardi, så leta efter utlösande faktorer och symtom.	Oftast ofarligt. Täta SVES kan vara ett varningstecken för FF eller supraventricular tachycardia, så leta efter utlösande faktorer och symtom.
assets/i18n/sv.json:1	SVT	Vid 2:1-överledning är kammarfrekvensen ~150 och förväxlas med SVT.	Vid 2:1-överledning är kammarfrekvensen ~150 och förväxlas med supraventriküler taşikardi.	Vid 2:1-överledning är kammarfrekvensen ~150 och förväxlas med supraventricular tachycardia.
assets/i18n/sv.json:1	VF	Starta HLR och defibrillera osynkroniserat direkt. Ge HLR i 2 minuter efter varje stöt och kontrollera sedan rytmen. Enligt ACLS-algoritmen (AHA) ges adrenalin efter den andra stöten. Om VF kvarstår ges amiodaron eller lidokain.	Starta HLR och defibrillera osynkroniserat direkt. Ge HLR i 2 minuter efter varje stöt och kontrollera sedan rytmen. Enligt ACLS-algoritmen (AHA) ges adrenalin efter den andra stöten. Om ventriküler fibrilasyon kvarstår ges amiodaron eller lidokain.	Starta HLR och defibrillera osynkroniserat direkt. Ge HLR i 2 minuter efter varje stöt och kontrollera sedan rytmen. Enligt ACLS-algoritmen (AHA) ges adrenalin efter den andra stöten. Om ventricular fibrillation kvarstår ges amiodaron eller lidokain.
assets/i18n/sv.json:1	AIVR	Vid 40-100/min kallas den accelererad idioventrikulär rytm (AIVR).	Vid 40-100/min kallas den accelererad idioventrikulär rytm (akselere idyoventriküler ritim).	Vid 40-100/min kallas den accelererad idioventrikulär rytm (accelerated idioventricular rhythm).
assets/i18n/sv.json:1	IVR	IVR	idyoventriküler ritim	idioventricular rhythm
assets/i18n/sv.json:1	SVT	SVT	supraventriküler taşikardi	supraventricular tachycardia
assets/i18n/sv.json:1	VT	Pulslös VT handläggs som VF: en asynkron chock, sedan 2 minuters HLR.	Pulslös ventriküler taşikardi handläggs som VF: en asynkron chock, sedan 2 minuters HLR.	Pulslös ventricular tachycardia handläggs som VF: en asynkron chock, sedan 2 minuters HLR.
assets/i18n/sv.json:1	VF	Pulslös VT handläggs som VF: en asynkron chock, sedan 2 minuters HLR.	Pulslös VT handläggs som ventriküler fibrilasyon: en asynkron chock, sedan 2 minuters HLR.	Pulslös VT handläggs som ventricular fibrillation: en asynkron chock, sedan 2 minuters HLR.
assets/i18n/sv.json:1	VF	VF eller VT? 🤔	ventriküler fibrilasyon eller VT? 🤔	ventricular fibrillation eller VT? 🤔
assets/i18n/sv.json:1	VT	VF eller VT? 🤔	VF eller ventriküler taşikardi? 🤔	VF eller ventricular tachycardia? 🤔
assets/i18n/sv.json:1	VT	Vid VT är QRS-komplexen smala.	Vid ventriküler taşikardi är QRS-komplexen smala.	Vid ventricular tachycardia är QRS-komplexen smala.
assets/i18n/sv.json:1	PM	PM	pacemaker ritmi	paced rhythm
assets/i18n/sv.json:1	MAT	MAT	multifokal atriyal taşikardi	multifocal atrial tachycardia
assets/i18n/sv.json:1	VT	Behandla en bred-QRS-takykardi som VT tills motsatsen är bevisad.	Behandla en bred-QRS-takykardi som ventriküler taşikardi tills motsatsen är bevisad.	Behandla en bred-QRS-takykardi som ventricular tachycardia tills motsatsen är bevisad.
assets/i18n/sv.json:1	PEA	Vid PEA ses en organiserad rytm på monitorn men ingen puls kan kännas.	Vid nabızsız elektriksel aktivite ses en organiserad rytm på monitorn men ingen puls kan kännas.	Vid pulseless electrical activity ses en organiserad rytm på monitorn men ingen puls kan kännas.
assets/i18n/sv.json:1	VF	Defibrillering (chock) är indicerad vid VF.	Defibrillering (chock) är indicerad vid ventriküler fibrilasyon.	Defibrillering (chock) är indicerad vid ventricular fibrillation.
assets/i18n/sv.json:1	VF	Den kan degenerera till VF.	Den kan degenerera till ventriküler fibrilasyon.	Den kan degenerera till ventricular fibrillation.
assets/i18n/sv.json:1	TdP	TdP	torsades de pointes	torsades de pointes
assets/i18n/sv.json:1	MAT	Vid MAT ses minst tre olika P-vågsformer.	Vid multifokal atriyal taşikardi ses minst tre olika P-vågsformer.	Vid multifocal atrial tachycardia ses minst tre olika P-vågsformer.
assets/i18n/sv.json:1	PEA	Puls först: om puls saknas, handlägg som PEA (HLR + adrenalin, ingen chock). Med puls och symtom, följ bradykardialgoritmen (atropin, transkutan pacing). Ge inte antiarytmika.	Puls först: om puls saknas, handlägg som nabızsız elektriksel aktivite (HLR + adrenalin, ingen chock). Med puls och symtom, följ bradykardialgoritmen (atropin, transkutan pacing). Ge inte antiarytmika.	Puls först: om puls saknas, handlägg som pulseless electrical activity (HLR + adrenalin, ingen chock). Med puls och symtom, följ bradykardialgoritmen (atropin, transkutan pacing). Ge inte antiarytmika.
assets/i18n/sv.json:1	VT	Pulslös VT behandlas med asynkron defibrillering.	Pulslös ventriküler taşikardi behandlas med asynkron defibrillering.	Pulslös ventricular tachycardia behandlas med asynkron defibrillering.
assets/i18n/sv.json:1	VT	3 eller fler VES i rad med frekvens över 100 = VT.	3 eller fler VES i rad med frekvens över 100 = ventriküler taşikardi.	3 eller fler VES i rad med frekvens över 100 = ventricular tachycardia.
assets/i18n/sv.json:1	JR	JR	junctional ritim	junctional rhythm
assets/i18n/sv.json:1	SVT	SVT är tydligt oregelbunden.	supraventriküler taşikardi är tydligt oregelbunden.	supraventricular tachycardia är tydligt oregelbunden.
assets/i18n/sv.json:1	SB	SB	sinüs bradikardisi	sinus bradycardia
assets/i18n/sv.json:1	SA	SA	sinüs aritmisi	sinus arrhythmia
assets/i18n/sv.json:1	PEA	Organiserad rytm + ingen puls = PEA. Titta alltid på patienten och kontrollera pulsen, inte bara monitorn.	Organiserad rytm + ingen puls = nabızsız elektriksel aktivite. Titta alltid på patienten och kontrollera pulsen, inte bara monitorn.	Organiserad rytm + ingen puls = pulseless electrical activity. Titta alltid på patienten och kontrollera pulsen, inte bara monitorn.
assets/i18n/sv.json:1	VT	Enstaka VES är oftast ofarliga. Tre eller fler i rad = VT. Vid akut hjärtinfarkt medför täta VES och ”R på T”-fenomenet risk för VT/VF.	Enstaka VES är oftast ofarliga. Tre eller fler i rad = ventriküler taşikardi. Vid akut hjärtinfarkt medför täta VES och ”R på T”-fenomenet risk för VT/VF.	Enstaka VES är oftast ofarliga. Tre eller fler i rad = ventricular tachycardia. Vid akut hjärtinfarkt medför täta VES och ”R på T”-fenomenet risk för VT/VF.
assets/i18n/sv.json:1	VT	Enstaka VES är oftast ofarliga. Tre eller fler i rad = VT. Vid akut hjärtinfarkt medför täta VES och ”R på T”-fenomenet risk för VT/VF.	Enstaka VES är oftast ofarliga. Tre eller fler i rad = VT. Vid akut hjärtinfarkt medför täta VES och ”R på T”-fenomenet risk för ventriküler taşikardi/VF.	Enstaka VES är oftast ofarliga. Tre eller fler i rad = VT. Vid akut hjärtinfarkt medför täta VES och ”R på T”-fenomenet risk för ventricular tachycardia/VF.
assets/i18n/sv.json:1	VF	Enstaka VES är oftast ofarliga. Tre eller fler i rad = VT. Vid akut hjärtinfarkt medför täta VES och ”R på T”-fenomenet risk för VT/VF.	Enstaka VES är oftast ofarliga. Tre eller fler i rad = VT. Vid akut hjärtinfarkt medför täta VES och ”R på T”-fenomenet risk för VT/ventriküler fibrilasyon.	Enstaka VES är oftast ofarliga. Tre eller fler i rad = VT. Vid akut hjärtinfarkt medför täta VES och ”R på T”-fenomenet risk för VT/ventricular fibrillation.
assets/i18n/sv.json:1	VB	VB	ventriküler bigemini	ventricular bigeminy
assets/i18n/sv.json:1	VF	VF	ventriküler fibrilasyon	ventricular fibrillation
assets/i18n/sv.json:1	ST	ST	sinüs taşikardisi	sinus tachycardia
assets/i18n/sv.json:1	VT	VES, VT, torsades, IVR och pacemaker	VES, ventriküler taşikardi, torsades, IVR och pacemaker	VES, ventricular tachycardia, torsades, IVR och pacemaker
assets/i18n/sv.json:1	IVR	VES, VT, torsades, IVR och pacemaker	VES, VT, torsades, idyoventriküler ritim och pacemaker	VES, VT, torsades, idioventricular rhythm och pacemaker
assets/i18n/sv.json:1	SVT	SVT börjar plötsligt och slutar plötsligt.	supraventriküler taşikardi börjar plötsligt och slutar plötsligt.	supraventricular tachycardia börjar plötsligt och slutar plötsligt.
assets/i18n/sv.json:1	VT	VT	ventriküler taşikardi	ventricular tachycardia
assets/i18n/sv.json:1	VT	Patienten är medvetslös, andas inte och saknar puls. Monitorn visar en snabb, bred, regelbunden rytm (VT). Vad gör du först?	Patienten är medvetslös, andas inte och saknar puls. Monitorn visar en snabb, bred, regelbunden rytm (ventriküler taşikardi). Vad gör du först?	Patienten är medvetslös, andas inte och saknar puls. Monitorn visar en snabb, bred, regelbunden rytm (ventricular tachycardia). Vad gör du först?
assets/i18n/sv.json:1	NSR	NSR	normal sinüs ritmi	normal sinus rhythm
assets/i18n/sv.json:1	VT	Pulslös VT behandlas som VF: defibrillering.	Pulslös ventriküler taşikardi behandlas som VF: defibrillering.	Pulslös ventricular tachycardia behandlas som VF: defibrillering.
assets/i18n/sv.json:1	VF	Pulslös VT behandlas som VF: defibrillering.	Pulslös VT behandlas som ventriküler fibrilasyon: defibrillering.	Pulslös VT behandlas som ventricular fibrillation: defibrillering.
assets/i18n/sv.json:1	MAT	FF, fladder, MAT, SVES och sinusarytmi	FF, fladder, multifokal atriyal taşikardi, SVES och sinusarytmi	FF, fladder, multifocal atrial tachycardia, SVES och sinusarytmi
assets/i18n/sv.json:1	PEA	Det finns en organiserad rytm men ingen puls: detta är PEA. Ingen chock, HLR + adrenalin, 4 H och 4 T.	Det finns en organiserad rytm men ingen puls: detta är nabızsız elektriksel aktivite. Ingen chock, HLR + adrenalin, 4 H och 4 T.	Det finns en organiserad rytm men ingen puls: detta är pulseless electrical activity. Ingen chock, HLR + adrenalin, 4 H och 4 T.
assets/i18n/sv.json:1	SVT	Vid stabil SVT är en vagal manöver första steget. Om det inte hjälper ges adenosin som snabb intravenös bolus. Vid instabilitet görs synkroniserad elkonvertering.	Vid stabil supraventriküler taşikardi är en vagal manöver första steget. Om det inte hjälper ges adenosin som snabb intravenös bolus. Vid instabilitet görs synkroniserad elkonvertering.	Vid stabil supraventricular tachycardia är en vagal manöver första steget. Om det inte hjälper ges adenosin som snabb intravenös bolus. Vid instabilitet görs synkroniserad elkonvertering.
assets/i18n/sv.json:1	PEA	Normal sinusrytm i sig behöver ingen behandling. En normal rytm på monitorn bekräftar däremot inte att patienten har puls. Kom ihåg PEA.	Normal sinusrytm i sig behöver ingen behandling. En normal rytm på monitorn bekräftar däremot inte att patienten har puls. Kom ihåg nabızsız elektriksel aktivite.	Normal sinusrytm i sig behöver ingen behandling. En normal rytm på monitorn bekräftar däremot inte att patienten har puls. Kom ihåg pulseless electrical activity.
assets/i18n/sv.json:1	VF	Vid VF har patienten oftast puls.	Vid ventriküler fibrilasyon har patienten oftast puls.	Vid ventricular fibrillation har patienten oftast puls.
assets/i18n/sv.json:1	PEA	PEA är en defibrillerbar rytm.	nabızsız elektriksel aktivite är en defibrillerbar rytm.	pulseless electrical activity är en defibrillerbar rytm.
assets/i18n/sv.json:1	MAT	Vid MAT syns aldrig någon P-våg.	Vid multifokal atriyal taşikardi syns aldrig någon P-våg.	Vid multifocal atrial tachycardia syns aldrig någon P-våg.
assets/i18n/sv.json:1	VT	Pulslös VT handläggs som VF: högkvalitativ HLR och asynkron defibrillering.	Pulslös ventriküler taşikardi handläggs som VF: högkvalitativ HLR och asynkron defibrillering.	Pulslös ventricular tachycardia handläggs som VF: högkvalitativ HLR och asynkron defibrillering.
assets/i18n/sv.json:1	VF	Pulslös VT handläggs som VF: högkvalitativ HLR och asynkron defibrillering.	Pulslös VT handläggs som ventriküler fibrilasyon: högkvalitativ HLR och asynkron defibrillering.	Pulslös VT handläggs som ventricular fibrillation: högkvalitativ HLR och asynkron defibrillering.
assets/i18n/sv.json:1	VF	VF är defibrillerbart: omedelbar asynkron chock, sedan 2 minuters HLR.	ventriküler fibrilasyon är defibrillerbart: omedelbar asynkron chock, sedan 2 minuters HLR.	ventricular fibrillation är defibrillerbart: omedelbar asynkron chock, sedan 2 minuters HLR.
assets/i18n/sv.json:1	AVB-3	AVB-3	tam av blok	complete av block
assets/i18n/sv.json:1	VF	Det kan vara grovt eller fint VF.	Det kan vara grovt eller fint ventriküler fibrilasyon.	Det kan vara grovt eller fint ventricular fibrillation.
assets/i18n/sv.json:1	AVB-1	AVB-1	birinci derece av blok	first-degree av block
assets/i18n/sv.json:1	VF	VF, VT, asystoli, PEA och torsades	ventriküler fibrilasyon, VT, asystoli, PEA och torsades	ventricular fibrillation, VT, asystoli, PEA och torsades
assets/i18n/sv.json:1	VT	VF, VT, asystoli, PEA och torsades	VF, ventriküler taşikardi, asystoli, PEA och torsades	VF, ventricular tachycardia, asystoli, PEA och torsades
assets/i18n/sv.json:1	PEA	VF, VT, asystoli, PEA och torsades	VF, VT, asystoli, nabızsız elektriksel aktivite och torsades	VF, VT, asystoli, pulseless electrical activity och torsades
assets/i18n/sv.json:1	PEA	En långsam, bred rytm utan puls handläggs som PEA: ingen chock, HLR + adrenalin.	En långsam, bred rytm utan puls handläggs som nabızsız elektriksel aktivite: ingen chock, HLR + adrenalin.	En långsam, bred rytm utan puls handläggs som pulseless electrical activity: ingen chock, HLR + adrenalin.
assets/i18n/zh-Hans.json:1	PEA	PEA	nabızsız elektriksel aktivite	pulseless electrical activity
assets/i18n/zh-Hans.json:1	AIVR	心率 40-100 次/分时，称为加速性室性自主心律（AIVR）。	心率 40-100 次/分时，称为加速性室性自主心律（akselere idyoventriküler ritim）。	心率 40-100 次/分时，称为加速性室性自主心律（accelerated idioventricular rhythm）。
assets/i18n/zh-Hans.json:1	IVR	IVR	idyoventriküler ritim	idioventricular rhythm
assets/i18n/zh-Hans.json:1	PEA	PEA 时监护仪上可见规整的心律，但触不到脉搏。	nabızsız elektriksel aktivite 时监护仪上可见规整的心律，但触不到脉搏。	pulseless electrical activity 时监护仪上可见规整的心律，但触不到脉搏。
assets/i18n/zh-Hans.json:1	TdP	TdP	torsades de pointes	torsades de pointes
assets/i18n/zh-Hans.json:1	PEA	先摸脉搏：无脉时按 PEA 处理（心肺复苏 + 肾上腺素，不电击）。有脉且有症状时，按心动过缓流程处理（阿托品、经皮起搏）。不要使用抗心律失常药。	先摸脉搏：无脉时按 nabızsız elektriksel aktivite 处理（心肺复苏 + 肾上腺素，不电击）。有脉且有症状时，按心动过缓流程处理（阿托品、经皮起搏）。不要使用抗心律失常药。	先摸脉搏：无脉时按 pulseless electrical activity 处理（心肺复苏 + 肾上腺素，不电击）。有脉且有症状时，按心动过缓流程处理（阿托品、经皮起搏）。不要使用抗心律失常药。
assets/i18n/zh-Hans.json:1	PEA	规整心律 + 无脉搏 = PEA。一定要看患者、摸脉搏，而不只是看监护仪。	规整心律 + 无脉搏 = nabızsız elektriksel aktivite。一定要看患者、摸脉搏，而不只是看监护仪。	规整心律 + 无脉搏 = pulseless electrical activity。一定要看患者、摸脉搏，而不只是看监护仪。
assets/i18n/zh-Hans.json:1	PEA	有组织的心律但没有脉搏：这是 PEA。不电击，心肺复苏 + 肾上腺素，排查“H 和 T”。	有组织的心律但没有脉搏：这是 nabızsız elektriksel aktivite。不电击，心肺复苏 + 肾上腺素，排查“H 和 T”。	有组织的心律但没有脉搏：这是 pulseless electrical activity。不电击，心肺复苏 + 肾上腺素，排查“H 和 T”。
assets/i18n/zh-Hans.json:1	PEA	无需治疗。但监护仪上显示正常心律并不代表有脉搏。别忘了 PEA。	无需治疗。但监护仪上显示正常心律并不代表有脉搏。别忘了 nabızsız elektriksel aktivite。	无需治疗。但监护仪上显示正常心律并不代表有脉搏。别忘了 pulseless electrical activity。
assets/i18n/zh-Hans.json:1	PEA	PEA 是可电击心律。	nabızsız elektriksel aktivite 是可电击心律。	pulseless electrical activity 是可电击心律。
assets/i18n/zh-Hans.json:1	PEA	室颤、室速、心搏停止、PEA 和尖端扭转	室颤、室速、心搏停止、nabızsız elektriksel aktivite 和尖端扭转	室颤、室速、心搏停止、pulseless electrical activity 和尖端扭转
assets/i18n/zh-Hans.json:1	PEA	缓慢、宽大且无脉搏的心律按 PEA 处理：不电击，心肺复苏 + 肾上腺素。	缓慢、宽大且无脉搏的心律按 nabızsız elektriksel aktivite 处理：不电击，心肺复苏 + 肾上腺素。	缓慢、宽大且无脉搏的心律按 pulseless electrical activity 处理：不电击，心肺复苏 + 肾上腺素。
assets/i18n/zh-Hant.json:1	PVC	規則的不規則（正常、PVC、正常、PVC）	規則的不規則（正常、prematüre ventriküler kontraksiyon、正常、PVC）	規則的不規則（正常、premature ventricular contraction、正常、PVC）
assets/i18n/zh-Hant.json:1	PVC	規則的不規則（正常、PVC、正常、PVC）	規則的不規則（正常、PVC、正常、prematüre ventriküler kontraksiyon）	規則的不規則（正常、PVC、正常、premature ventricular contraction）
assets/i18n/zh-Hant.json:1	VT	單形性心室心搏過速：無脈搏 VT：CPR + 非同步電擊去顫。有脈搏但不穩定：同步心臟整流。穩定：藥物治療並尋求專家支援。	單形性心室心搏過速：無脈搏 ventriküler taşikardi：CPR + 非同步電擊去顫。有脈搏但不穩定：同步心臟整流。穩定：藥物治療並尋求專家支援。	單形性心室心搏過速：無脈搏 ventricular tachycardia：CPR + 非同步電擊去顫。有脈搏但不穩定：同步心臟整流。穩定：藥物治療並尋求專家支援。
assets/i18n/zh-Hant.json:1	PEA	PEA	nabızsız elektriksel aktivite	pulseless electrical activity
assets/i18n/zh-Hant.json:1	PAC	通常無害。頻繁的 PAC 可能是 AF 或 SVT 的警訊，所以要留意誘因和症狀。	通常無害。頻繁的 prematüre atriyal kontraksiyon 可能是 AF 或 SVT 的警訊，所以要留意誘因和症狀。	通常無害。頻繁的 premature atrial contraction 可能是 AF 或 SVT 的警訊，所以要留意誘因和症狀。
assets/i18n/zh-Hant.json:1	AF	通常無害。頻繁的 PAC 可能是 AF 或 SVT 的警訊，所以要留意誘因和症狀。	通常無害。頻繁的 PAC 可能是 atriyal fibrilasyon 或 SVT 的警訊，所以要留意誘因和症狀。	通常無害。頻繁的 PAC 可能是 atrial fibrillation 或 SVT 的警訊，所以要留意誘因和症狀。
assets/i18n/zh-Hant.json:1	SVT	通常無害。頻繁的 PAC 可能是 AF 或 SVT 的警訊，所以要留意誘因和症狀。	通常無害。頻繁的 PAC 可能是 AF 或 supraventriküler taşikardi 的警訊，所以要留意誘因和症狀。	通常無害。頻繁的 PAC 可能是 AF 或 supraventricular tachycardia 的警訊，所以要留意誘因和症狀。
assets/i18n/zh-Hant.json:1	SVT	2:1 傳導時心室率約 150，容易和 SVT 混淆。	2:1 傳導時心室率約 150，容易和 supraventriküler taşikardi 混淆。	2:1 傳導時心室率約 150，容易和 supraventricular tachycardia 混淆。
assets/i18n/zh-Hant.json:1	VF	立即 CPR + 非同步電擊去顫。每次電擊後 CPR 2 分鐘，再檢查心律。第二次電擊後給腎上腺素；VF 持續時給 Amiodarone 或 Lidocaine。	立即 CPR + 非同步電擊去顫。每次電擊後 CPR 2 分鐘，再檢查心律。第二次電擊後給腎上腺素；ventriküler fibrilasyon 持續時給 Amiodarone 或 Lidocaine。	立即 CPR + 非同步電擊去顫。每次電擊後 CPR 2 分鐘，再檢查心律。第二次電擊後給腎上腺素；ventricular fibrillation 持續時給 Amiodarone 或 Lidocaine。
assets/i18n/zh-Hant.json:1	AIVR	40-100 次/分時稱為加速性心室自主心律（AIVR）。	40-100 次/分時稱為加速性心室自主心律（akselere idyoventriküler ritim）。	40-100 次/分時稱為加速性心室自主心律（accelerated idioventricular rhythm）。
assets/i18n/zh-Hant.json:1	IVR	IVR	idyoventriküler ritim	idioventricular rhythm
assets/i18n/zh-Hant.json:1	SVT	SVT	supraventriküler taşikardi	supraventricular tachycardia
assets/i18n/zh-Hant.json:1	VT	無脈搏 VT 的處置與 VF 相同：非同步電擊，接著 CPR 2 分鐘。	無脈搏 ventriküler taşikardi 的處置與 VF 相同：非同步電擊，接著 CPR 2 分鐘。	無脈搏 ventricular tachycardia 的處置與 VF 相同：非同步電擊，接著 CPR 2 分鐘。
assets/i18n/zh-Hant.json:1	VF	無脈搏 VT 的處置與 VF 相同：非同步電擊，接著 CPR 2 分鐘。	無脈搏 VT 的處置與 ventriküler fibrilasyon 相同：非同步電擊，接著 CPR 2 分鐘。	無脈搏 VT 的處置與 ventricular fibrillation 相同：非同步電擊，接著 CPR 2 分鐘。
assets/i18n/zh-Hant.json:1	ASYS	ASYS	asistoli	asystole
assets/i18n/zh-Hant.json:1	VF	VF 還是 VT？🤔	ventriküler fibrilasyon 還是 VT？🤔	ventricular fibrillation 還是 VT？🤔
assets/i18n/zh-Hant.json:1	VT	VF 還是 VT？🤔	VF 還是 ventriküler taşikardi？🤔	VF 還是 ventricular tachycardia？🤔
assets/i18n/zh-Hant.json:1	VT	在 VT 中，QRS 波群是窄的。	在 ventriküler taşikardi 中，QRS 波群是窄的。	在 ventricular tachycardia 中，QRS 波群是窄的。
assets/i18n/zh-Hant.json:1	PVC	PVC 的 QRS 是寬的。	prematüre ventriküler kontraksiyon 的 QRS 是寬的。	premature ventricular contraction 的 QRS 是寬的。
assets/i18n/zh-Hant.json:1	PM	PM	pacemaker ritmi	paced rhythm
assets/i18n/zh-Hant.json:1	PAC	咖啡因、壓力和睡眠不足會讓 PAC 增加。	咖啡因、壓力和睡眠不足會讓 prematüre atriyal kontraksiyon 增加。	咖啡因、壓力和睡眠不足會讓 premature atrial contraction 增加。
assets/i18n/zh-Hant.json:1	PAC	PAC 中提早出現的心跳是寬而怪異的 QRS。	prematüre atriyal kontraksiyon 中提早出現的心跳是寬而怪異的 QRS。	premature atrial contraction 中提早出現的心跳是寬而怪異的 QRS。
assets/i18n/zh-Hant.json:1	MAT	MAT	multifokal atriyal taşikardi	multifocal atrial tachycardia
assets/i18n/zh-Hant.json:1	VT	寬 QRS 心搏過速，在證明不是之前都當作 VT 處理。	寬 QRS 心搏過速，在證明不是之前都當作 ventriküler taşikardi 處理。	寬 QRS 心搏過速，在證明不是之前都當作 ventricular tachycardia 處理。
assets/i18n/zh-Hant.json:1	AF	AF	atriyal fibrilasyon	atrial fibrillation
assets/i18n/zh-Hant.json:1	PEA	在 PEA 中，監視器上可見有組織的心律，但摸不到脈搏。	在 nabızsız elektriksel aktivite 中，監視器上可見有組織的心律，但摸不到脈搏。	在 pulseless electrical activity 中，監視器上可見有組織的心律，但摸不到脈搏。
assets/i18n/zh-Hant.json:1	VF	VF 適用電擊去顫（電擊）。	ventriküler fibrilasyon 適用電擊去顫（電擊）。	ventricular fibrillation 適用電擊去顫（電擊）。
assets/i18n/zh-Hant.json:1	VF	它可能惡化成 VF。	它可能惡化成 ventriküler fibrilasyon。	它可能惡化成 ventricular fibrillation。
assets/i18n/zh-Hant.json:1	TdP	TdP	torsades de pointes	torsades de pointes
assets/i18n/zh-Hant.json:1	MAT	在 MAT 中可見至少三種不同形狀的 P 波。	在 multifokal atriyal taşikardi 中可見至少三種不同形狀的 P 波。	在 multifocal atrial tachycardia 中可見至少三種不同形狀的 P 波。
assets/i18n/zh-Hant.json:1	PEA	先摸脈搏：沒有脈搏時按 PEA 處置（CPR + 腎上腺素，不電擊）。有脈搏且有症狀時，依照心搏過緩流程（Atropine、經皮心臟節律調節）。不要給抗心律不整藥。	先摸脈搏：沒有脈搏時按 nabızsız elektriksel aktivite 處置（CPR + 腎上腺素，不電擊）。有脈搏且有症狀時，依照心搏過緩流程（Atropine、經皮心臟節律調節）。不要給抗心律不整藥。	先摸脈搏：沒有脈搏時按 pulseless electrical activity 處置（CPR + 腎上腺素，不電擊）。有脈搏且有症狀時，依照心搏過緩流程（Atropine、經皮心臟節律調節）。不要給抗心律不整藥。
assets/i18n/zh-Hant.json:1	VT	無脈搏 VT 以非同步電擊去顫治療。	無脈搏 ventriküler taşikardi 以非同步電擊去顫治療。	無脈搏 ventricular tachycardia 以非同步電擊去顫治療。
assets/i18n/zh-Hant.json:1	PVC	連續 3 個或以上的 PVC，心率超過 100 = VT。	連續 3 個或以上的 prematüre ventriküler kontraksiyon，心率超過 100 = VT。	連續 3 個或以上的 premature ventricular contraction，心率超過 100 = VT。
assets/i18n/zh-Hant.json:1	VT	連續 3 個或以上的 PVC，心率超過 100 = VT。	連續 3 個或以上的 PVC，心率超過 100 = ventriküler taşikardi。	連續 3 個或以上的 PVC，心率超過 100 = ventricular tachycardia。
assets/i18n/zh-Hant.json:1	JR	JR	junctional ritim	junctional rhythm
assets/i18n/zh-Hant.json:1	SVT	SVT 明顯不規則。	supraventriküler taşikardi 明顯不規則。	supraventricular tachycardia 明顯不規則。
assets/i18n/zh-Hant.json:1	AF	在 AF 中，每個 QRS 前都有清楚的 P 波。	在 atriyal fibrilasyon 中，每個 QRS 前都有清楚的 P 波。	在 atrial fibrillation 中，每個 QRS 前都有清楚的 P 波。
assets/i18n/zh-Hant.json:1	PVC	PVC 可能摸不到脈搏：觸診的心率可能比監視器上的低。	prematüre ventriküler kontraksiyon 可能摸不到脈搏：觸診的心率可能比監視器上的低。	premature ventricular contraction 可能摸不到脈搏：觸診的心率可能比監視器上的低。
assets/i18n/zh-Hant.json:1	SB	SB	sinüs bradikardisi	sinus bradycardia
assets/i18n/zh-Hant.json:1	SA	SA	sinüs aritmisi	sinus arrhythmia
assets/i18n/zh-Hant.json:1	PEA	有組織的心律 + 沒有脈搏 = PEA。一定要看病人、摸脈搏，不能只看監視器。	有組織的心律 + 沒有脈搏 = nabızsız elektriksel aktivite。一定要看病人、摸脈搏，不能只看監視器。	有組織的心律 + 沒有脈搏 = pulseless electrical activity。一定要看病人、摸脈搏，不能只看監視器。
assets/i18n/zh-Hant.json:1	PVC	PVC 之前一定有一個正常的 P 波。	prematüre ventriküler kontraksiyon 之前一定有一個正常的 P 波。	premature ventricular contraction 之前一定有一個正常的 P 波。
assets/i18n/zh-Hant.json:1	AF	心率未受控制時，稱為 AF 合併快速心室反應。	心率未受控制時，稱為 atriyal fibrilasyon 合併快速心室反應。	心率未受控制時，稱為 atrial fibrillation 合併快速心室反應。
assets/i18n/zh-Hant.json:1	AF	和 AF 的差別：P 波存在，只是每個長得不一樣。	和 atriyal fibrilasyon 的差別：P 波存在，只是每個長得不一樣。	和 atrial fibrillation 的差別：P 波存在，只是每個長得不一樣。
assets/i18n/zh-Hant.json:1	PVC	偶發的 PVC 通常無害。連續三個或以上 = VT。在急性心肌梗塞時，頻繁的 PVC 和「R on T」現象有發生 VT/VF 的風險。	偶發的 prematüre ventriküler kontraksiyon 通常無害。連續三個或以上 = VT。在急性心肌梗塞時，頻繁的 PVC 和「R on T」現象有發生 VT/VF 的風險。	偶發的 premature ventricular contraction 通常無害。連續三個或以上 = VT。在急性心肌梗塞時，頻繁的 PVC 和「R on T」現象有發生 VT/VF 的風險。
assets/i18n/zh-Hant.json:1	VT	偶發的 PVC 通常無害。連續三個或以上 = VT。在急性心肌梗塞時，頻繁的 PVC 和「R on T」現象有發生 VT/VF 的風險。	偶發的 PVC 通常無害。連續三個或以上 = ventriküler taşikardi。在急性心肌梗塞時，頻繁的 PVC 和「R on T」現象有發生 VT/VF 的風險。	偶發的 PVC 通常無害。連續三個或以上 = ventricular tachycardia。在急性心肌梗塞時，頻繁的 PVC 和「R on T」現象有發生 VT/VF 的風險。
assets/i18n/zh-Hant.json:1	PVC	偶發的 PVC 通常無害。連續三個或以上 = VT。在急性心肌梗塞時，頻繁的 PVC 和「R on T」現象有發生 VT/VF 的風險。	偶發的 PVC 通常無害。連續三個或以上 = VT。在急性心肌梗塞時，頻繁的 prematüre ventriküler kontraksiyon 和「R on T」現象有發生 VT/VF 的風險。	偶發的 PVC 通常無害。連續三個或以上 = VT。在急性心肌梗塞時，頻繁的 premature ventricular contraction 和「R on T」現象有發生 VT/VF 的風險。
assets/i18n/zh-Hant.json:1	VT	偶發的 PVC 通常無害。連續三個或以上 = VT。在急性心肌梗塞時，頻繁的 PVC 和「R on T」現象有發生 VT/VF 的風險。	偶發的 PVC 通常無害。連續三個或以上 = VT。在急性心肌梗塞時，頻繁的 PVC 和「R on T」現象有發生 ventriküler taşikardi/VF 的風險。	偶發的 PVC 通常無害。連續三個或以上 = VT。在急性心肌梗塞時，頻繁的 PVC 和「R on T」現象有發生 ventricular tachycardia/VF 的風險。
assets/i18n/zh-Hant.json:1	VF	偶發的 PVC 通常無害。連續三個或以上 = VT。在急性心肌梗塞時，頻繁的 PVC 和「R on T」現象有發生 VT/VF 的風險。	偶發的 PVC 通常無害。連續三個或以上 = VT。在急性心肌梗塞時，頻繁的 PVC 和「R on T」現象有發生 VT/ventriküler fibrilasyon 的風險。	偶發的 PVC 通常無害。連續三個或以上 = VT。在急性心肌梗塞時，頻繁的 PVC 和「R on T」現象有發生 VT/ventricular fibrillation 的風險。
assets/i18n/zh-Hant.json:1	AF	在 AF 中，R-R 間距是完全不規則的。	在 atriyal fibrilasyon 中，R-R 間距是完全不規則的。	在 atrial fibrillation 中，R-R 間距是完全不規則的。
assets/i18n/zh-Hant.json:1	VB	VB	ventriküler bigemini	ventricular bigeminy
assets/i18n/zh-Hant.json:1	VF	VF	ventriküler fibrilasyon	ventricular fibrillation
assets/i18n/zh-Hant.json:1	ST	ST	sinüs taşikardisi	sinus tachycardia
assets/i18n/zh-Hant.json:1	PVC	PVC、VT、尖端扭轉型心室頻脈、IVR 與心律調節器	prematüre ventriküler kontraksiyon、VT、尖端扭轉型心室頻脈、IVR 與心律調節器	premature ventricular contraction、VT、尖端扭轉型心室頻脈、IVR 與心律調節器
assets/i18n/zh-Hant.json:1	VT	PVC、VT、尖端扭轉型心室頻脈、IVR 與心律調節器	PVC、ventriküler taşikardi、尖端扭轉型心室頻脈、IVR 與心律調節器	PVC、ventricular tachycardia、尖端扭轉型心室頻脈、IVR 與心律調節器
assets/i18n/zh-Hant.json:1	IVR	PVC、VT、尖端扭轉型心室頻脈、IVR 與心律調節器	PVC、VT、尖端扭轉型心室頻脈、idyoventriküler ritim 與心律調節器	PVC、VT、尖端扭轉型心室頻脈、idioventricular rhythm 與心律調節器
assets/i18n/zh-Hant.json:1	AF	脈搏 150 且不規則，血壓 75/40，伴隨胸痛和意識混亂。監視器顯示 AF。你的處置是？	脈搏 150 且不規則，血壓 75/40，伴隨胸痛和意識混亂。監視器顯示 atriyal fibrilasyon。你的處置是？	脈搏 150 且不規則，血壓 75/40，伴隨胸痛和意識混亂。監視器顯示 atrial fibrillation。你的處置是？
assets/i18n/zh-Hant.json:1	SVT	SVT 突然開始，也突然結束。	supraventriküler taşikardi 突然開始，也突然結束。	supraventricular tachycardia 突然開始，也突然結束。
assets/i18n/zh-Hant.json:1	VT	VT	ventriküler taşikardi	ventricular tachycardia
assets/i18n/zh-Hant.json:1	PVC	每隔一跳就是一個 PVC。	每隔一跳就是一個 prematüre ventriküler kontraksiyon。	每隔一跳就是一個 premature ventricular contraction。
assets/i18n/zh-Hant.json:1	PVC	每個正常心跳後面都接著一個 PVC：窄、寬、窄、寬。	每個正常心跳後面都接著一個 prematüre ventriküler kontraksiyon：窄、寬、窄、寬。	每個正常心跳後面都接著一個 premature ventricular contraction：窄、寬、窄、寬。
assets/i18n/zh-Hant.json:1	VT	病人沒有意識、沒有呼吸、也沒有脈搏。監視器顯示快速、寬且規則的心律（VT）。你第一步要做什麼？	病人沒有意識、沒有呼吸、也沒有脈搏。監視器顯示快速、寬且規則的心律（ventriküler taşikardi）。你第一步要做什麼？	病人沒有意識、沒有呼吸、也沒有脈搏。監視器顯示快速、寬且規則的心律（ventricular tachycardia）。你第一步要做什麼？
assets/i18n/zh-Hant.json:1	PAC	PAC	prematüre atriyal kontraksiyon	premature atrial contraction
assets/i18n/zh-Hant.json:1	PVC	連續兩個 PVC 稱為成對（couplet）。	連續兩個 prematüre ventriküler kontraksiyon 稱為成對（couplet）。	連續兩個 premature ventricular contraction 稱為成對（couplet）。
assets/i18n/zh-Hant.json:1	NSR	NSR	normal sinüs ritmi	normal sinus rhythm
assets/i18n/zh-Hant.json:1	PVC	在心室二聯律中，每個正常心跳後面都接著一個 PVC。	在心室二聯律中，每個正常心跳後面都接著一個 prematüre ventriküler kontraksiyon。	在心室二聯律中，每個正常心跳後面都接著一個 premature ventricular contraction。
assets/i18n/zh-Hant.json:1	AF	和 AF 的差別：有 P 波，而且不規則並非隨機。	和 atriyal fibrilasyon 的差別：有 P 波，而且不規則並非隨機。	和 atrial fibrillation 的差別：有 P 波，而且不規則並非隨機。
assets/i18n/zh-Hant.json:1	PVC	一個窄 QRS 和一個寬 QRS 交替出現，每個正常心跳後面都接著一個 PVC。	一個窄 QRS 和一個寬 QRS 交替出現，每個正常心跳後面都接著一個 prematüre ventriküler kontraksiyon。	一個窄 QRS 和一個寬 QRS 交替出現，每個正常心跳後面都接著一個 premature ventricular contraction。
assets/i18n/zh-Hant.json:1	PAC	PAC 中提早出現的心跳通常是窄 QRS。	prematüre atriyal kontraksiyon 中提早出現的心跳通常是窄 QRS。	premature atrial contraction 中提早出現的心跳通常是窄 QRS。
assets/i18n/zh-Hant.json:1	VT	無脈搏 VT 的治療和 VF 一樣：電擊去顫。	無脈搏 ventriküler taşikardi 的治療和 VF 一樣：電擊去顫。	無脈搏 ventricular tachycardia 的治療和 VF 一樣：電擊去顫。
assets/i18n/zh-Hant.json:1	VF	無脈搏 VT 的治療和 VF 一樣：電擊去顫。	無脈搏 VT 的治療和 ventriküler fibrilasyon 一樣：電擊去顫。	無脈搏 VT 的治療和 ventricular fibrillation 一樣：電擊去顫。
assets/i18n/zh-Hant.json:1	AF	AF、心房撲動、MAT、PAC 與竇性心律不整	atriyal fibrilasyon、心房撲動、MAT、PAC 與竇性心律不整	atrial fibrillation、心房撲動、MAT、PAC 與竇性心律不整
assets/i18n/zh-Hant.json:1	MAT	AF、心房撲動、MAT、PAC 與竇性心律不整	AF、心房撲動、multifokal atriyal taşikardi、PAC 與竇性心律不整	AF、心房撲動、multifocal atrial tachycardia、PAC 與竇性心律不整
assets/i18n/zh-Hant.json:1	PAC	AF、心房撲動、MAT、PAC 與竇性心律不整	AF、心房撲動、MAT、prematüre atriyal kontraksiyon 與竇性心律不整	AF、心房撲動、MAT、premature atrial contraction 與竇性心律不整
assets/i18n/zh-Hant.json:1	PEA	有規律的心律但沒有脈搏：這是 PEA。不電擊，CPR + 腎上腺素，找出 5H5T。	有規律的心律但沒有脈搏：這是 nabızsız elektriksel aktivite。不電擊，CPR + 腎上腺素，找出 5H5T。	有規律的心律但沒有脈搏：這是 pulseless electrical activity。不電擊，CPR + 腎上腺素，找出 5H5T。
assets/i18n/zh-Hant.json:1	SVT	穩定的 SVT，第一步是迷走神經刺激法，無效時再給 Adenosine（快速 IV 推注）。不穩定時同步心臟整流。	穩定的 supraventriküler taşikardi，第一步是迷走神經刺激法，無效時再給 Adenosine（快速 IV 推注）。不穩定時同步心臟整流。	穩定的 supraventricular tachycardia，第一步是迷走神經刺激法，無效時再給 Adenosine（快速 IV 推注）。不穩定時同步心臟整流。
assets/i18n/zh-Hant.json:1	PEA	不需治療。但監視器上出現正常心律，不代表病人有脈搏。記住 PEA。	不需治療。但監視器上出現正常心律，不代表病人有脈搏。記住 nabızsız elektriksel aktivite。	不需治療。但監視器上出現正常心律，不代表病人有脈搏。記住 pulseless electrical activity。
assets/i18n/zh-Hant.json:1	PVC	PVC	prematüre ventriküler kontraksiyon	premature ventricular contraction
assets/i18n/zh-Hant.json:1	AFL	AFL	atriyal flutter	atrial flutter
assets/i18n/zh-Hant.json:1	VF	在 VF 中，病人通常有脈搏。	在 ventriküler fibrilasyon 中，病人通常有脈搏。	在 ventricular fibrillation 中，病人通常有脈搏。
assets/i18n/zh-Hant.json:1	PEA	PEA 是可電擊心律。	nabızsız elektriksel aktivite 是可電擊心律。	pulseless electrical activity 是可電擊心律。
assets/i18n/zh-Hant.json:1	MAT	在 MAT 中永遠看不到 P 波。	在 multifokal atriyal taşikardi 中永遠看不到 P 波。	在 multifocal atrial tachycardia 中永遠看不到 P 波。
assets/i18n/zh-Hant.json:1	PVC	這次心跳提早出現，之後的停頓通常不是完全代償性的（比 PVC 之後的短）。	這次心跳提早出現，之後的停頓通常不是完全代償性的（比 prematüre ventriküler kontraksiyon 之後的短）。	這次心跳提早出現，之後的停頓通常不是完全代償性的（比 premature ventricular contraction 之後的短）。
assets/i18n/zh-Hant.json:1	VT	無脈搏 VT 的處置和 VF 一樣：高品質 CPR 與非同步電擊去顫。	無脈搏 ventriküler taşikardi 的處置和 VF 一樣：高品質 CPR 與非同步電擊去顫。	無脈搏 ventricular tachycardia 的處置和 VF 一樣：高品質 CPR 與非同步電擊去顫。
assets/i18n/zh-Hant.json:1	VF	無脈搏 VT 的處置和 VF 一樣：高品質 CPR 與非同步電擊去顫。	無脈搏 VT 的處置和 ventriküler fibrilasyon 一樣：高品質 CPR 與非同步電擊去顫。	無脈搏 VT 的處置和 ventricular fibrillation 一樣：高品質 CPR 與非同步電擊去顫。
assets/i18n/zh-Hant.json:1	VF	VF 是可電擊心律：立即給予非同步電擊，接著 CPR 2 分鐘。	ventriküler fibrilasyon 是可電擊心律：立即給予非同步電擊，接著 CPR 2 分鐘。	ventricular fibrillation 是可電擊心律：立即給予非同步電擊，接著 CPR 2 分鐘。
assets/i18n/zh-Hant.json:1	AVB-3	AVB-3	tam av blok	complete av block
assets/i18n/zh-Hant.json:1	VF	可能是粗顫或細顫 VF。	可能是粗顫或細顫 ventriküler fibrilasyon。	可能是粗顫或細顫 ventricular fibrillation。
assets/i18n/zh-Hant.json:1	AVB-1	AVB-1	birinci derece av blok	first-degree av block
assets/i18n/zh-Hant.json:1	VF	VF、VT、心搏停止、PEA 與尖端扭轉型心室頻脈	ventriküler fibrilasyon、VT、心搏停止、PEA 與尖端扭轉型心室頻脈	ventricular fibrillation、VT、心搏停止、PEA 與尖端扭轉型心室頻脈
assets/i18n/zh-Hant.json:1	VT	VF、VT、心搏停止、PEA 與尖端扭轉型心室頻脈	VF、ventriküler taşikardi、心搏停止、PEA 與尖端扭轉型心室頻脈	VF、ventricular tachycardia、心搏停止、PEA 與尖端扭轉型心室頻脈
assets/i18n/zh-Hant.json:1	PEA	VF、VT、心搏停止、PEA 與尖端扭轉型心室頻脈	VF、VT、心搏停止、nabızsız elektriksel aktivite 與尖端扭轉型心室頻脈	VF、VT、心搏停止、pulseless electrical activity 與尖端扭轉型心室頻脈
assets/i18n/zh-Hant.json:1	PVC	如果每第三跳是 PVC，就稱為三聯律。	如果每第三跳是 prematüre ventriküler kontraksiyon，就稱為三聯律。	如果每第三跳是 premature ventricular contraction，就稱為三聯律。
assets/i18n/zh-Hant.json:1	PEA	緩慢、寬 QRS 且無脈搏的心律按 PEA 處置：不電擊，CPR + 腎上腺素。	緩慢、寬 QRS 且無脈搏的心律按 nabızsız elektriksel aktivite 處置：不電擊，CPR + 腎上腺素。	緩慢、寬 QRS 且無脈搏的心律按 pulseless electrical activity 處置：不電擊，CPR + 腎上腺素。
```

</details>
