import 'rhythms.dart';

/// English descriptions of the eleven rhythms added after the original course.
const addedEnglishRhythms = <Rhythm>[
  Rhythm(
    id: 'sinPause',
    name: 'Sinus Pause (Sinus Arrest)',
    group: 'Sinus',
    rate:
        'Depends on the underlying rhythm. There are no beats during the pause.',
    regular: 'Irregular because of a sudden long pause',
    pWave: 'Present in conducted beats and absent during the pause',
    pr: 'Normal in the conducted beats',
    qrs: 'Narrow',
    window: 8,
    summary:
        'The sinus node stops firing for a time. The strip shows a pause without P waves or QRS complexes between otherwise normal sinus beats. In the example the pause is not an exact multiple of the usual P-P interval.',
    clue:
        'Normal sinus beats stop suddenly. Neither a P wave nor a QRS complex appears during the pause, then the rhythm resumes.',
    tips: [
      'Look for a gap with neither a P wave nor a QRS complex.',
      'Compare the pause with the usual P-P interval. An exact multiple points toward sinoatrial exit block.',
      'An escape beat may interrupt the pause without a preceding P wave.',
      'A longer pause can cause dizziness or fainting. Check whether symptoms occurred at the same time.',
    ],
    clinic:
        'Assess symptoms and perfusion. A symptomatic pause may follow the bradycardia pathway. Review medicines and consider sinus node dysfunction.',
    danger: Danger.watch,
    similar: ['sinArr', 'sinBrady', 'mobitz2'],
    tf: [
      ('During sinus arrest, P waves are absent in the pause.', true),
      (
        'A pause from sinus arrest is always an exact multiple of the P-P interval.',
        false,
      ),
    ],
    scenario: Scenario(
      'A patient faints during 4-second pauses. Blood pressure is 80/50, the pulse is 36 bpm and the monitor shows sinus arrest. Which pathway applies?',
      [
        'Follow the bradycardia pathway and prepare to pace',
        'Observe only',
        'Use synchronized cardioversion',
        'Give adenosine 6 mg',
      ],
      'The pause is symptomatic and the patient is unstable. Follow the bradycardia pathway. If atropine is ineffective, prepare for transcutaneous pacing.',
    ),
  ),
  Rhythm(
    id: 'wap',
    name: 'Wandering Atrial Pacemaker',
    group: 'Atrial',
    rate: 'Below 100 bpm',
    regular: 'Slightly irregular',
    pWave: 'At least three different shapes',
    pr: 'Varies as the P-wave shape changes',
    qrs: 'Narrow',
    window: 6,
    summary:
        'The electrical impulse shifts between the sinus node and other sites in the atria. P-wave shapes vary, while the rate stays below 100 bpm.',
    clue:
        'At a rate below 100 bpm, at least three P-wave shapes appear, the beats are unevenly spaced and the QRS complexes are narrow.',
    tips: [
      'Look for at least three distinct P-wave shapes.',
      'Check the rate. A similar pattern above 100 bpm suggests multifocal atrial tachycardia.',
      'The PR interval can change as the impulse starts in a different place.',
      'The rhythm can occur in athletes, older adults and people with chronic obstructive pulmonary disease.',
    ],
    clinic:
        'Treatment is usually unnecessary for the rhythm itself. Assess possible contributing factors such as lung disease, hypoxia and medicines.',
    danger: Danger.safe,
    similar: ['mat', 'sinArr', 'pac'],
    tf: [
      ('The rate in wandering atrial pacemaker is below 100 bpm.', true),
      ('Every P wave has the same shape in wandering atrial pacemaker.', false),
    ],
  ),
  Rhythm(
    id: 'at',
    name: 'Atrial Tachycardia',
    group: 'Atrial',
    rate: '150–250 bpm, often 150–200 bpm',
    regular: 'Regular',
    pWave: 'Present, with a different shape from the sinus P wave',
    pr: 'Short or normal',
    qrs: 'Narrow',
    window: 4,
    summary:
        'One site in the atrium fires rapidly and regularly. The P waves differ from sinus P waves. Some episodes speed up gradually.',
    clue:
        'Fast, regular, narrow complexes. Look for an unusual P wave and a possible gradual increase in rate at the beginning.',
    tips: [
      'P waves may be inverted or peaked compared with sinus beats.',
      'The first few beats can be slower, followed by a steady fast rate.',
      'Look at the P-wave shape as well as the rate and narrow QRS complexes.',
      'Consider medicines such as digoxin and clinical context including lung disease or electrolyte disturbances.',
    ],
    clinic:
        'Assess whether the tachycardia is causing instability. Synchronized cardioversion is used for an unstable regular narrow-complex tachycardia. In a stable patient, adenosine may reveal atrial activity without terminating the atrial rhythm.',
    danger: Danger.watch,
    similar: ['svt', 'sinTachy', 'flutter'],
    tf: [
      (
        'The P wave in atrial tachycardia can look different from a sinus P wave.',
        true,
      ),
      (
        'Every episode of atrial tachycardia has an abrupt start and finish.',
        false,
      ),
    ],
  ),
  Rhythm(
    id: 'pjc',
    name: 'Premature Junctional Contraction',
    group: 'Nodal',
    rate: 'Depends on the underlying rhythm',
    regular: 'Irregular because of the early beat',
    pWave: 'Absent, inverted or hiding just after the QRS',
    pr: 'Absent or shorter than 0.12 s',
    qrs: 'Narrow',
    window: 6,
    summary:
        'An impulse from near the atrioventricular junction produces an early beat. The QRS is narrow, and the P wave may be absent, inverted or visible after the complex.',
    clue:
        'Look for an early, narrow complex in an otherwise regular strip, with no normal P wave just before it.',
    tips: [
      'The early beat usually keeps a narrow QRS.',
      'A retrograde P wave may sit before the QRS, be hidden in it or appear just after it.',
      'If a P wave appears just before the complex, the PR interval is shorter than 0.12 s.',
      'Check the P-wave shape to distinguish it from an early atrial beat.',
    ],
    clinic:
        'An isolated early junctional beat is often harmless. If frequent, assess possible contributors such as digoxin, ischemia or abnormal electrolytes.',
    danger: Danger.safe,
    similar: ['pac', 'pvc', 'junctional'],
    tf: [
      (
        'The early complex in a premature junctional contraction is usually narrow.',
        true,
      ),
      (
        'A normal P wave always precedes a premature junctional contraction.',
        false,
      ),
    ],
  ),
  Rhythm(
    id: 'accJunc',
    name: 'Accelerated Junctional Rhythm',
    group: 'Nodal',
    rate: '60–100 bpm',
    regular: 'Regular',
    pWave: 'Absent or inverted, before or after the QRS',
    pr: 'Absent or shorter than 0.12 s',
    qrs: 'Narrow',
    window: 5,
    summary:
        'The atrioventricular junction fires faster than the sinus node. The complexes are narrow and regular, and the P waves are absent or inverted.',
    clue:
        'Regular narrow complexes at 60–100 bpm, with absent or inverted P waves.',
    tips: [
      'Junctional escape is around 40–60 bpm, while an accelerated junctional rhythm is around 60–100 bpm.',
      'An inverted P wave can appear before or after the QRS.',
      'Possible settings include digoxin toxicity, inferior myocardial infarction, cardiac surgery and myocarditis.',
      'Compare the P waves with normal sinus rhythm. A similar rate does not establish the same origin.',
    ],
    clinic:
        'Review the possible cause, including medicines, ischemia and electrolytes. Assess symptoms and monitor as appropriate.',
    danger: Danger.watch,
    similar: ['junctional', 'nsr', 'svt'],
    tf: [
      ('An accelerated junctional rhythm is usually around 60–100 bpm.', true),
      (
        'A normal upright P wave always precedes every QRS in an accelerated junctional rhythm.',
        false,
      ),
    ],
  ),
  Rhythm(
    id: 'trigeminy',
    name: 'Ventricular Trigeminy',
    group: 'Ventricular',
    rate: 'Variable',
    regular: 'Regularly irregular, with a repeating three-beat pattern',
    pWave: 'Present in the normal beats',
    pr: 'Normal in the normal beats',
    qrs: 'Narrow, narrow, wide',
    window: 7,
    summary:
        'A premature ventricular contraction follows every two normal beats. The strip repeats two narrow complexes and one wide complex.',
    clue:
        'Two narrow complexes followed by an early wide one, repeating across the strip.',
    tips: [
      'Every third beat is a premature ventricular contraction.',
      'In ventricular bigeminy, every second beat is premature.',
      'Some early beats do not produce a palpable pulse. The pulse can be slower than the displayed rate.',
      'Consider ischemia, medication effects and electrolyte disturbances in the clinical context.',
    ],
    clinic:
        'Assess symptoms and compare the electrical and palpable rates. Investigate contributing factors according to the clinical context.',
    danger: Danger.watch,
    similar: ['bigeminy', 'pvc', 'nsvt'],
    tf: [
      (
        'Every third beat in ventricular trigeminy is a premature ventricular contraction.',
        true,
      ),
      (
        'Every second beat in ventricular trigeminy is a premature ventricular contraction.',
        false,
      ),
    ],
  ),
  Rhythm(
    id: 'nsvt',
    name: 'Non-Sustained Ventricular Tachycardia',
    group: 'Ventricular',
    rate: '100–250 bpm during the run',
    regular: 'The run is regular, with a change from the underlying rhythm',
    pWave: 'Not visible during the run',
    pr: 'Not measurable during the run',
    qrs: 'Wide during the run',
    window: 8,
    summary:
        'A run of at least three ventricular beats starts and ends on its own in less than 30 seconds.',
    clue:
        'A short run of fast, wide complexes starts abruptly and then gives way to the underlying rhythm.',
    tips: [
      'Identify at least three consecutive ventricular beats in the run.',
      'A pair of premature ventricular beats is a couplet. Three together form a triplet.',
      'Look for spontaneous termination within 30 seconds.',
      'Record symptoms and timing. An episode can end before the patient is examined.',
    ],
    clinic:
        'Assess the patient and document the run. Check for possible causes including ischemia, electrolyte disorders and medicines. Persistent tachycardia or clinical deterioration requires prompt reassessment.',
    danger: Danger.watch,
    similar: ['vt', 'pvc', 'trigeminy'],
    tf: [
      (
        'Non-sustained ventricular tachycardia ends spontaneously in under 30 seconds.',
        true,
      ),
      (
        'Every run of non-sustained ventricular tachycardia lasts longer than 30 seconds.',
        false,
      ),
    ],
  ),
  Rhythm(
    id: 'aivr',
    name: 'Accelerated Idioventricular Rhythm',
    group: 'Ventricular',
    rate: '40–100 bpm',
    regular: 'Regular',
    pWave: 'Absent or unrelated to the QRS',
    pr: 'Not measurable',
    qrs: 'Wide',
    window: 6,
    summary:
        'A ventricular site fires faster than the usual ventricular escape rate. The complexes are wide and regular. It can occur after reperfusion.',
    clue:
        'Regular wide complexes at 40–100 bpm without a P wave linked to each beat.',
    tips: [
      'The rate is faster than a typical ventricular escape rhythm.',
      'Compare the rate with ventricular tachycardia and check whether P waves are linked to the complexes.',
      'Look at the clinical context, including recent reperfusion after myocardial infarction.',
      'The rhythm is often brief and well tolerated.',
    ],
    clinic:
        'Assess symptoms and hemodynamics. A stable, asymptomatic episode is usually monitored and the clinical context guides further care.',
    danger: Danger.watch,
    similar: ['idio', 'vt', 'paced'],
    tf: [
      (
        'Accelerated idioventricular rhythm can appear after reperfusion.',
        true,
      ),
      (
        'Accelerated idioventricular rhythm usually runs at 150–250 bpm.',
        false,
      ),
    ],
    scenario: Scenario(
      'After percutaneous coronary intervention for a myocardial infarction, the monitor shows a regular wide-complex rhythm at 75 bpm. The patient is comfortable and blood pressure is 120/80. Which approach fits?',
      [
        'Monitor without suppressing the rhythm with an antiarrhythmic',
        'Give a loading dose of amiodarone immediately',
        'Deliver an unsynchronized shock',
        'Use synchronized cardioversion',
      ],
      'This stable patient has a slow accelerated idioventricular rhythm after reperfusion. Monitor the patient and assess the clinical context.',
    ),
  ),
  Rhythm(
    id: 'polyVT',
    name: 'Polymorphic Ventricular Tachycardia',
    group: 'Ventricular',
    rate: '150–250 bpm',
    regular: 'Irregular',
    pWave: 'Not identifiable',
    pr: 'Not measurable',
    qrs: 'Wide, with a shape and direction that change from beat to beat',
    window: 4,
    summary:
        'The shape and direction of the wide, rapid complexes change from beat to beat. When the baseline QT interval is not prolonged, acute ischemia is a common cause.',
    clue:
        'The complexes are rapid and wide, with varying shapes and directions and no clear repeating spindle pattern in this example.',
    tips: [
      'Look for continuous variation in the QRS morphology.',
      'Assess the baseline QT interval before or after an episode. Torsades de Pointes is associated with a prolonged QT interval.',
      'Look for acute ischemia when polymorphic ventricular tachycardia occurs without a prolonged QT interval.',
      'The rhythm can deteriorate into ventricular fibrillation.',
    ],
    clinic:
        'Sustained polymorphic ventricular tachycardia requires an immediate unsynchronized shock. If there is no pulse, start cardiopulmonary resuscitation. After termination, investigate the QT interval and possible acute ischemia.',
    danger: Danger.critical,
    similar: ['torsades', 'vt', 'vf'],
    tf: [
      (
        'A normal baseline QT interval can occur with polymorphic ventricular tachycardia.',
        true,
      ),
      (
        'All QRS complexes have the same shape in polymorphic ventricular tachycardia.',
        false,
      ),
    ],
    scenario: Scenario(
      'A patient has no pulse. The monitor shows rapid, wide complexes that continually change shape. What is the priority?',
      [
        'Start cardiopulmonary resuscitation and deliver an unsynchronized shock',
        'Wait while giving magnesium sulfate',
        'Give adenosine 6 mg',
        'Use synchronized cardioversion',
      ],
      'Pulseless polymorphic ventricular tachycardia is a shockable cardiac arrest rhythm. Use high-quality cardiopulmonary resuscitation and unsynchronized defibrillation.',
    ),
  ),
  Rhythm(
    id: 'agonal',
    name: 'Agonal Rhythm',
    group: 'Cardiac arrest',
    rate: 'Below 20 bpm and progressively slowing in this example',
    regular: 'Irregular',
    pWave: 'Absent',
    pr: 'Not measurable',
    qrs: 'Wide and distorted, with varying shapes',
    window: 8,
    summary:
        'Sparse, slow, distorted ventricular complexes become more widely spaced. In this cardiac arrest example there is no pulse.',
    clue: 'Very slow, uneven, wide complexes that become farther apart.',
    tips: [
      'The complexes are wide and can vary in shape.',
      'The rate is extremely slow and the gaps become longer.',
      'Agonal gasps do not count as normal breathing.',
      'Confirm the clinical picture. The monitor alone does not establish whether there is a pulse.',
    ],
    clinic:
        'If there is no pulse, treat the cardiac arrest according to the non-shockable rhythm pathway. Look for reversible causes.',
    danger: Danger.critical,
    similar: ['idio', 'asystole', 'pea'],
    tf: [
      (
        'An agonal rhythm without a pulse is managed as a non-shockable cardiac arrest rhythm.',
        true,
      ),
      ('An agonal rhythm by itself indicates defibrillation.', false),
    ],
    scenario: Scenario(
      'A patient is unresponsive, with no breathing or pulse. The monitor shows very slow, broad and distorted complexes. What is the priority?',
      [
        'Start cardiopulmonary resuscitation and prepare epinephrine',
        'Deliver an unsynchronized shock',
        'Use synchronized cardioversion',
        'Observe only',
      ],
      'This pulseless agonal rhythm is a non-shockable cardiac arrest rhythm. Follow the non-shockable pathway and look for reversible causes.',
    ),
  ),
  Rhythm(
    id: 'av2to1',
    name: '2:1 Atrioventricular Block',
    group: 'AV block',
    rate: 'Ventricular rate is half the atrial rate, often 40–60 bpm',
    regular: 'The atrial and ventricular intervals are each regular',
    pWave: 'Present. Every second P wave fails to conduct.',
    pr: 'Constant in the conducted beats',
    qrs: 'Narrow or wide',
    window: 6,
    summary:
        'Every second atrial impulse fails to conduct. There are two P waves for each QRS, so the ventricular rate is half the atrial rate.',
    clue:
        'Both the P waves and the complexes are regular, but there are two P waves per QRS.',
    tips: [
      'Follow the P waves across the strip. Only alternate ones are followed by a QRS.',
      'The strip alone does not always distinguish Mobitz I from Mobitz II in 2:1 conduction.',
      'QRS width can suggest the site of the block but does not determine it on its own.',
      'Check the T waves for a hidden nonconducted P wave.',
    ],
    clinic:
        'Assess symptoms, QRS width and perfusion. A wide QRS or symptoms warrant prompt evaluation and readiness to pace under the bradycardia pathway.',
    danger: Danger.watch,
    similar: ['mobitz1', 'mobitz2', 'sinBrady'],
    tf: [
      (
        'In 2:1 atrioventricular block, a QRS follows every second P wave.',
        true,
      ),
      ('Every P wave conducts in 2:1 atrioventricular block.', false),
    ],
    scenario: Scenario(
      'A patient with 2:1 atrioventricular block has wide complexes, a pulse of 38 bpm, blood pressure of 78/44 and altered consciousness. What should the team prepare for?',
      [
        'Transcutaneous pacing',
        'Give atropine and wait without preparing to pace',
        'Give adenosine 6 mg',
        'Deliver an unsynchronized shock',
      ],
      'The patient is unstable. A wide QRS can suggest a block below the atrioventricular node. Prepare for transcutaneous pacing without relying on atropine alone.',
    ),
  ),
];
