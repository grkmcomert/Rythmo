# Rhythmo translation brief

Rhythmo is a gamified app that teaches ECG (EKG) rhythm recognition the fun way, like a language-learning game:
bite-sized lessons, live monitor strips, quizzes, XP, combos, surprise chests, daily quests, weekly leagues, a
60-second challenge, streaks, badges and a heart-shaped mascot coach called **Pulsi**. Audience: nursing and medical
students, paramedics/EMTs, anyone preparing for ACLS. The marketing message everywhere: **you learn by playing, and it is fun**.

Source language is English (`en`). Turkish (`tr`) is given as a second reference written by the same author.

The 16 expanded translation languages use `i18n/rework_catalog.json`. The `part` field gives the destination file for each entry. Generate a fresh catalogue for comparison with `flutter test tool/i18n_catalog_test.dart --dart-define=CATALOG_OUTPUT_DIR=build/rework-catalog`. The historical batch files under `i18n/source` still serve locales outside the expanded course.

## Files

- Input for an expanded language: `i18n/rework_catalog.json`, filtered by `part` for `ui`, `course` and `rhythms`.
  Each entry: `k` (key), `en` (source), `tr` (reference), `ctx` (where it is used: `file.dart:line` or a description).
  When the meaning or length budget of a short string is unclear, open the file/line in `lib/` to see the UI around it.
- Output: `i18n/work/<code>/ui.json`, `course.json`, `rhythms.json`: a JSON object `{ "<k>": "<translation>" }`
  with **every** key of the matching source file and nothing else. UTF-8, valid JSON (escape `"` and newlines as `\n`).
- Store output: `i18n/work/<code>/store/<storeLocale>.json` (same shape as `i18n/store/en-US.json`).
- Glossary: `i18n/work/<code>/glossary.md` (see below).
- Validate from the repository root with `dart tool/i18n_validate.dart <code>` and `dart tool/rework_audit.dart --lang=<code>`.
  It must end with `0 hata` (0 errors). Warnings list strings left identical to English: each must be intentional.
- Edit translations under `i18n/work/<code>/`. Use `dart tool/i18n_apply.dart --app-only` to rebuild the active app assets after validation. Then run `dart tool/i18n_validate.dart <code> --final`.
- The old ChatGPT batch manifest uses historical keys. Use the expanded catalogue and the part files above when updating one of the 16 active translations.

## Format rules

- Placeholders `{0}`, `{1}` … must all be kept (order may change to fit grammar). Never translate or renumber them.
  Values are numbers or already-translated names (rhythm name, league name, the app name "Rhythmo").
- Plurals: if a string has a number placeholder and your language needs different forms, the value may be an object
  `{"one": "...", "few": "...", "many": "...", "other": "..."}` using CLDR integer categories for your language
  (only categories your language uses; `other` is required). The count is the first integer argument; add `"_n": 1`
  to use argument `{1}` instead. Use plain strings when one form works.
- Keep `\n` line breaks exactly as in the source. Keep emoji.
- Do not translate: Rhythmo, Pulsi, Pro (the subscription name), XP, ECG lead "II", URLs, "×2" style multipliers.
- ALL-CAPS strings are button labels: keep them in capitals in scripts that have letter case; keep them short.
- Match length roughly: buttons, chips, tab labels and titles must stay short (at most ~130% of the English length).
- Tone: friendly, encouraging, playful, addressing the learner directly as a game would (use the informal "you" where
  that is natural for a learning game in your language, e.g. de "du", fr "tu", es "tú"; use the natural polite
  register where informal sounds wrong, e.g. ja/ko). Be consistent across the whole app.
- Numbers: use your language's decimal separator (0.20 s becomes 0,20 s where comma is standard). Keep every number,
  range and unit value exactly. `bpm` becomes the standard local abbreviation (e.g. "/min", "lpm", "уд/мин").

## Medical accuracy (most important)

Clinical content (`rhythms.json`, `course.json`, and medical strings in `ui.json`) must be **exactly** as correct as the
English. A wrong translation here can teach a dangerous mistake.

- Use the standard clinical terminology used in your language's medical education and resuscitation guidelines
  (ERC/AHA translations, national cardiology societies, nursing curricula). Never invent literal calques.
- Preserve meaning precisely: numbers, rates, durations, doses, drug names (local INN spelling: adrenaline/epinephrine
  as used locally, amiodarone, lidocaine, atropine, adenosine, magnesium sulfate), "shock / no shock",
  "asynchronous defibrillation" vs "synchronized cardioversion", "stable" vs "unstable", "with / without a pulse".
- True/false statements (`ctx` says the correct answer) must keep the same truth value after translation.
- Case questions: the option marked `(CORRECT)` must remain the only correct option; wrong options must stay wrong.
- Spell out rhythm names everywhere, including the Atlas, questions, lesson titles and practice descriptions. Keep established measurement and anatomy terms such as P, PR, QRS and QT.
- Mnemonics such as "the H's and T's" (reversible causes of cardiac arrest): use the established local form if one
  exists; otherwise translate descriptively, keeping all listed causes.
- If you are unsure of a term, prefer the term used in your national resuscitation council's guideline translation.

## Glossary (write first, then use consistently)

Create `i18n/work/<code>/glossary.md` with your chosen translation for each term before translating:
ECG/EKG, rhythm strip, small square, large square, heart rate, bpm, regular, irregular, irregularly irregular,
P wave, PR interval, QRS complex, narrow/wide QRS, QT interval, T wave, depolarization, repolarization, SA node,
AV node, bundle of His, bundle branches, Purkinje fibers, escape rhythm, normal sinus rhythm, sinus bradycardia,
sinus tachycardia, sinus arrhythmia, premature atrial contraction (PAC), multifocal atrial tachycardia (MAT),
atrial fibrillation, atrial flutter, flutter waves / sawtooth, supraventricular tachycardia (SVT), junctional rhythm,
premature ventricular contraction (PVC), ventricular bigeminy, idioventricular rhythm, ventricular tachycardia,
torsades de pointes, ventricular fibrillation, asystole, pulseless electrical activity (PEA), first-degree AV block,
Mobitz I (Wenckebach), Mobitz II, complete (third-degree) AV block, paced rhythm, pacemaker spike, cardiac arrest,
pulse, pulseless, CPR, defibrillation, asynchronous shock, synchronized cardioversion, transcutaneous pacing,
epinephrine/adrenaline, amiodarone, lidocaine, atropine, adenosine, magnesium sulfate, vagal maneuvers,
hemodynamically stable/unstable, hypotension, H's and T's, ACLS; game terms: lesson, unit, quiz, hearts, golden heart,
streak, streak freeze, combo, surprise chest, daily quests, league (Bronze, Silver, Gold, Diamond), badge, level,
leaderboard, Atlas, collection, practice, 60-second round.

## App Store text (ASO)

For each store locale assigned to you, write `store/<storeLocale>.json` from `i18n/store/en-US.json` (the Turkish
`tr.json` shows how the author localizes rather than translates). This is **localization for search**, not literal
translation:

- `name` at most 30 chars: `Rhythmo: <how people in this market would search "ECG rhythm game">`.
- `subtitle` at most 30 chars: the playful promise (learn ECG by playing).
- `keywords` at most 100 chars, comma-separated, **no space after commas**, no duplicates, do not repeat words already
  in name/subtitle, no competitor brand names. Use the terms real users in this market type into the App Store
  (both the local word and the commonly searched abbreviation, e.g. ECG/EKG/ЭКГ/心电图), plus audience terms
  (nursing, paramedic, ACLS, medical student…). Prefer high-intent single words.
- `promotional_text` at most 170, `description` at most 4000, `release_notes` at most 4000: keep the structure,
  sections and every feature of the English text; emphasise playing and fun. Keep both URLs unchanged. Write the
  subscription terms paragraph in the standard legal phrasing used for App Store subscriptions in that language.
  Keep the education-only disclaimer.
- `captions`: 5 `[title, subtitle]` pairs for the 5 screenshots (title at most 32 chars, subtitle at most 48; shorter
  is better, they are printed large on the image). Same meaning as the English captions, punchy and fun.
- Regional variants (es-ES/es-MX, fr-FR/fr-CA): adapt vocabulary and keywords to each market.
