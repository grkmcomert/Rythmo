import 'rhythms.dart';

const englishShockGuides = <String, ShockGuide>{
  'defib': ShockGuide(
    'With no pulse and a shockable rhythm, defibrillate with SYNC off.',
    [
      'Shockable arrest rhythms are ventricular fibrillation and pulseless ventricular tachycardia.',
      'Use unsynchronized mode. The defibrillator does not wait for an R wave.',
      'Ventricular fibrillation has no organized QRS complex to synchronize with.',
      'For biphasic defibrillation, follow the manufacturer’s energy recommendation and your local protocol.',
      'Resume CPR immediately after the shock and reassess after the two-minute cycle.',
    ],
  ),
  'cardio': ShockGuide(
    'If the tachycardia is causing instability and a pulse is present, use synchronized cardioversion for this rhythm.',
    [
      'Look for hypotension, impaired consciousness, signs of shock, ischemic chest discomfort or acute heart failure due to the tachycardia.',
      'Turn on SYNC and verify the marker on each R wave.',
      'Hold the shock button until the defibrillator delivers the shock on the next marked beat.',
      'Synchronizing to the R wave helps avoid delivering the shock during the vulnerable part of the T wave.',
      'Sedate whenever feasible without delaying urgent treatment.',
      'Recheck the SYNC mode and markers before delivering a repeat shock.',
      'Follow the current protocol for the rhythm and device. Initial biphasic energy in the 2025 American Heart Association adult algorithm is 200 J for atrial fibrillation or atrial flutter, and 100 J for a narrow-complex tachycardia or monomorphic ventricular tachycardia.',
    ],
  ),
  'both': ShockGuide(
    'Check the pulse first. Defibrillate if there is no pulse. For unstable monomorphic ventricular tachycardia with a pulse, use synchronized cardioversion.',
    [
      'No pulse: turn SYNC off, defibrillate and immediately resume CPR for two minutes.',
      'Pulse with instability: turn SYNC on, verify the R-wave markers and hold the button until the synchronized shock is delivered.',
      'Pulse without instability: monitor, obtain a 12-lead ECG and IV access, and seek expert support.',
      'Sustained polymorphic ventricular tachycardia needs an immediate unsynchronized shock. Changing QRS shapes prevent reliable synchronization.',
      'If ventricular fibrillation develops, turn SYNC off before delivering the unsynchronized shock.',
    ],
  ),
  'poly': ShockGuide(
    'Treat sustained polymorphic ventricular tachycardia with an immediate unsynchronized shock.',
    [
      'With no pulse, start CPR and deliver an unsynchronized shock with SYNC off.',
      'Deliver the unsynchronized shock even when a pulse is present. The changing QRS shape makes synchronization unreliable.',
      'Between episodes, check whether the QT interval is prolonged. Magnesium can be considered for recurring episodes associated with a prolonged QT interval.',
    ],
  ),
  'none': ShockGuide('This cardiac arrest rhythm is nonshockable.', [
    'Defibrillation treats ventricular fibrillation and pulseless ventricular tachycardia.',
    'Give high-quality CPR and epinephrine, and look for reversible causes.',
    'If the rhythm changes to ventricular fibrillation or pulseless ventricular tachycardia, deliver an unsynchronized shock.',
  ]),
};

/// English source for the field panels, pending the same clinical review as the
/// Turkish panels. Local protocols and the references shown with each card apply.
const englishField = <String, FieldNote>{
  'nsr': FieldNote(
    'The rhythm is normal. Check the patient and confirm the pulse separately.',
    [
      'Assess symptoms, consciousness, breathing and blood pressure.',
      'Palpate and count the pulse. Compare it with the rate shown on the monitor.',
      'If the patient is unwell, check other possible causes such as breathing problems, bleeding or abnormal blood glucose.',
    ],
    [
      'A normal-looking rhythm does not prove that the patient has a pulse. A patient without a pulse may have pulseless electrical activity.',
    ],
  ),
  'sinBrady': FieldNote(
    'Assess whether the slow rhythm is causing symptoms or reduced perfusion.',
    [
      'Look for dizziness, syncope, chest pain, hypotension or altered consciousness.',
      'Monitor if there are no symptoms. A slow pulse can be normal during sleep or in trained athletes.',
      'When bradycardia causes instability, follow the bradycardia pathway. Adult atropine intravenously: 1 mg every 3–5 minutes under AHA, 0.5 mg under ERC, up to 3 mg in total in both. Follow your local protocol.',
      'If atropine is ineffective, prepare for transcutaneous pacing or the appropriate epinephrine or dopamine infusion under the clinical protocol.',
      'Consider beta blockers, calcium channel blockers, digoxin, hypothermia, hypoxia and myocardial infarction.',
    ],
    [
      'Assess the patient before treating an isolated number.',
      'Prepare to pace promptly if atropine is ineffective.',
    ],
  ),
  'sinTachy': FieldNote(
    'Look for the condition driving the sinus rate and address it.',
    [
      'Check for fever, pain, blood loss, hypovolemia, hypoxia, anxiety, hypoglycemia, medicines or drugs and pulmonary embolism.',
      'Manage the cause as appropriate, including oxygen for hypoxemia, fluid when indicated, analgesia or treatment of fever.',
      'The rate often falls as the underlying problem improves.',
      'Reassess a rate above 150 bpm or an abrupt onset for another rhythm, such as supraventricular tachycardia or atrial flutter.',
    ],
    [
      'Avoid treating sinus tachycardia with adenosine or vagal maneuvers.',
      'Suppressing the rate in a bleeding patient can mask a sign of shock.',
    ],
  ),
  'sinArr': FieldNote(
    'Respiratory sinus arrhythmia is usually a normal variant.',
    [
      'Document the pattern if the patient is stable.',
      'Check whether the rate rises with inspiration and falls with expiration.',
      'Confirm that the P waves keep the same shape and the complexes stay narrow.',
    ],
    [
      'Distinguish this pattern from atrial fibrillation.',
      'Asymptomatic respiratory sinus arrhythmia does not require medication.',
    ],
  ),
  'sinPause': FieldNote(
    'A short pause may be harmless. Syncope or a prolonged symptomatic pause needs evaluation using the bradycardia pathway.',
    [
      'Assess dizziness, syncope, consciousness and perfusion.',
      'Monitor short asymptomatic pauses in the appropriate context, including sleep, athletic training and vagal tone.',
      'For symptomatic bradycardia with instability, follow the bradycardia pathway and prepare to pace if indicated.',
      'Review beta blockers, calcium channel blockers and digoxin, and consider sinus node dysfunction.',
    ],
    [
      'Assess responsiveness and pulse when a pause appears. The monitor cannot establish cardiac arrest by itself.',
      'Loss of consciousness during a pause requires prompt evaluation.',
    ],
  ),
  'pac': FieldNote(
    'Occasional premature atrial beats are often harmless. Ask about triggers and symptoms.',
    [
      'Ask about palpitations and dizziness.',
      'Review caffeine, smoking, stress, sleep loss, oxygenation and electrolytes.',
      'For frequent early atrial beats, a 12-lead ECG helps assess the rhythm and possible associated atrial arrhythmias.',
      'An isolated early beat generally needs no immediate treatment if the patient is stable.',
    ],
    [
      'Check the shape of the P wave and the width and direction of the early complex before assigning its origin.',
    ],
  ),
  'wap': FieldNote(
    'P-wave shapes vary while the rate stays below 100 bpm. Treatment of the rhythm itself is usually unnecessary.',
    [
      'Monitor if the patient is stable.',
      'Check for contributing factors such as chronic obstructive pulmonary disease, hypoxia and medication effects.',
      'If the rate rises above 100 bpm with the same atrial pattern, reassess for multifocal atrial tachycardia and check oxygenation.',
    ],
    [
      'Cardioversion and antiarrhythmic suppression are usually unnecessary.',
      'A rate in the normal range does not rule out an underlying cause.',
    ],
  ),
  'mat': FieldNote(
    'Focus on breathing, oxygenation and the underlying cause. Cardioversion does not correct the multiple atrial foci.',
    [
      'Assess respiration for hypoxia and an exacerbation of chronic obstructive pulmonary disease.',
      'When supplemental oxygen is indicated in a patient at risk of hypercapnia, the example uses an oxygen saturation target of approximately 88–92%. Follow local guidance.',
      'Have electrolyte abnormalities, including magnesium or potassium, assessed and corrected.',
      'The treating clinician decides on rate control. The initial priority is the underlying condition.',
    ],
    [
      'Multiple atrial foci are not treated by terminating a single re-entry circuit.',
      'Look for distinct P waves when distinguishing it from atrial fibrillation.',
    ],
  ),
  'at': FieldNote(
    'Look for unusual P waves and a gradual onset. Management of the rapid rhythm depends on clinical stability.',
    [
      'If the narrow-complex tachycardia causes instability, use synchronized cardioversion under the local protocol. Confirm synchronization and consider sedation when possible.',
      'In a stable patient, follow the appropriate regular narrow-complex tachycardia pathway. Adenosine may reveal P waves without terminating the atrial tachycardia.',
      'Obtain a 12-lead ECG and look for digoxin toxicity, chronic obstructive pulmonary disease, electrolyte disturbances and ischemia.',
      'The treating clinician decides on rate control and further treatment.',
    ],
    [
      'Adenosine can slow ventricular conduction while the atrial rhythm continues.',
      'Atrial tachycardia with block in a patient taking digoxin suggests reviewing possible toxicity.',
    ],
    shock: 'cardio',
  ),
  'af': FieldNote(
    'Assess whether the rhythm is causing instability. Synchronized cardioversion is used when it is.',
    [
      'Assess consciousness, blood pressure, chest pain and signs of heart failure, including dyspnea, crackles and edema.',
      'For instability caused by the rhythm, use synchronized cardioversion. Confirm markers on the R waves and consider sedation when feasible. Consult the current local energy protocol.',
      'Recheck the rhythm and verify that synchronization is still enabled after each shock.',
      'In a stable patient, monitor, obtain intravenous access and get a 12-lead ECG if available. Discuss rate control with the treating clinician.',
      'Establish when the irregular rhythm began. Duration and anticoagulation affect cardioversion decisions.',
      'Check for signs of stroke such as facial droop, arm weakness or speech changes.',
    ],
    [
      'Avoid urgent cardioversion of a stable patient without assessing the clinical context.',
      'Monitor the electrical rate and the palpable pulse separately. The wrist pulse can be slower.',
    ],
    shock: 'cardio',
  ),
  'flutter': FieldNote(
    'A very regular narrow tachycardia around 150 bpm can be atrial flutter with 2:1 conduction.',
    [
      'Assess whether the rhythm is causing instability.',
      'If unstable because of the rhythm, use synchronized cardioversion under the local protocol. Confirm synchronization and consider sedation when possible.',
      'For a stable patient, discuss rate control and anticoagulation with the treating clinician.',
      'Look for sawtooth waves in leads II, III and aVF.',
    ],
    [
      'Adenosine may briefly reveal the flutter waves without terminating the rhythm.',
      'Do not delay treatment of instability while trying vagal maneuvers or adenosine.',
    ],
    shock: 'cardio',
  ),
  'svt': FieldNote(
    'In a stable regular narrow-complex tachycardia, follow the vagal maneuver and adenosine pathway. Instability caused by the rhythm calls for synchronized cardioversion.',
    [
      'Assess whether the tachycardia is causing instability.',
      'In a stable adult, a modified Valsalva maneuver uses 15 seconds of strain before laying the patient back and raising the legs.',
      'If appropriate and unsuccessful, follow the protocol for a rapid intravenous dose of adenosine 6 mg with a flush. A subsequent dose can be 12 mg.',
      'Use appropriate monitoring and a large proximal vein according to local protocol.',
      'If instability is caused by the rhythm, use synchronized cardioversion. Confirm synchronization, consider sedation when feasible and consult the current energy protocol.',
    ],
    [
      'A wide-complex tachycardia needs its own assessment pathway.',
      'Do not delay synchronized cardioversion for adenosine when the patient is unstable because of the tachycardia.',
    ],
    shock: 'cardio',
  ),
  'junctional': FieldNote(
    'For a slow narrow-complex junctional rhythm, start with symptoms and perfusion.',
    [
      'Monitor if the patient has no symptoms and perfusion is adequate.',
      'Consider digoxin toxicity, myocardial infarction, beta blockers, calcium channel blockers and hypoxia.',
      'Follow the bradycardia pathway when appropriate. It includes atropine and preparedness for pacing when indicated.',
      'Ask about medicines.',
    ],
    [
      'An escape rhythm may be maintaining perfusion. Avoid suppressing it without assessing why it appeared.',
    ],
  ),
  'pjc': FieldNote(
    'An isolated early junctional beat often needs no treatment. Review symptoms and triggers.',
    [
      'Ask when symptoms occur.',
      'Consider medication effects including digoxin, caffeine use, ischemia and electrolytes.',
      'Monitor the pattern if the premature beats are frequent.',
    ],
    [
      'Examine the early complex and P-wave morphology before deciding its origin.',
    ],
  ),
  'accJunc': FieldNote(
    'Assess the cause of the faster junctional rhythm, including possible digoxin effects or inferior ischemia.',
    [
      'Ask about symptoms and medicines, particularly digoxin.',
      'Consider inferior myocardial infarction, myocarditis, recent cardiac surgery and electrolyte abnormalities.',
      'Monitor if the patient is asymptomatic and stable.',
      'If the rate exceeds 100 bpm and the patient becomes unstable, reassess and involve the treating team.',
    ],
    ['Avoid suppressing the rhythm without assessing its cause.'],
  ),
  'pvc': FieldNote(
    'Note whether the early ventricular beats are isolated, repeated or associated with symptoms.',
    [
      'Check chest pain and the context of possible myocardial infarction, electrolyte problems or medication effects.',
      'Three or more consecutive rapid ventricular beats are assessed using the ventricular tachycardia lesson.',
      'In suspected acute myocardial infarction, frequent or multifocal early ventricular beats or one falling on the preceding T wave warrant vigilance and readiness for deterioration.',
      'Monitor, establish access if indicated and follow the local protocol. Medication decisions belong to the treating clinician.',
    ],
    [
      'Avoid suppressing incidental isolated ventricular beats with antiarrhythmics.',
      'Check the width and timing of the early complex.',
    ],
  ),
  'bigeminy': FieldNote(
    'The palpated pulse can be slower than the electrical rate.',
    [
      'Count the peripheral pulse and compare it with the monitor.',
      'Consider digoxin toxicity, low potassium, low magnesium, ischemia and caffeine.',
      'Report symptoms and repeated runs of early ventricular beats to the treating team.',
      'Keep monitoring and equipment available when the clinical situation warrants it.',
    ],
    [
      'A pulse deficit from premature beats can look like bradycardia. Compare the two rates before assigning a cause.',
    ],
  ),
  'trigeminy': FieldNote(
    'Every third beat is premature. Some early beats may not generate a peripheral pulse.',
    [
      'Count the palpable pulse and compare it with the displayed rate.',
      'Consider medication effects, electrolyte disturbances and ischemia.',
      'Report symptoms and monitor if the clinical context warrants it.',
    ],
    [
      'A peripheral pulse deficit does not necessarily mean the electrical rhythm is slow.',
    ],
  ),
  'nsvt': FieldNote(
    'Document when the short run starts and ends. Assess symptoms and look for causes.',
    [
      'Assess symptoms and vital signs.',
      'A brief self-terminating run in a stable patient warrants monitoring, with equipment available if needed.',
      'Consider ischemia, myocardial infarction, potassium or magnesium abnormalities, medicines and heart failure.',
      'A run that persists for 30 seconds or causes instability needs the sustained ventricular tachycardia pathway.',
    ],
    [
      'A brief run that has stopped in a stable patient with a pulse does not itself require a shock.',
    ],
  ),
  'idio': FieldNote(
    'Check whether there is a pulse before choosing between the cardiac arrest and bradycardia pathways.',
    [
      'Assess pulse and responsiveness.',
      'In the absence of a pulse, follow the non-shockable cardiac arrest pathway, including cardiopulmonary resuscitation, epinephrine and a search for reversible causes.',
      'If a pulse is present but perfusion is poor, follow the bradycardia pathway and prepare for transcutaneous pacing if indicated.',
      'Consider severe ischemia, high potassium, medicine toxicity and the period after cardiac arrest.',
    ],
    [
      'Avoid suppressing a ventricular escape rhythm with an antiarrhythmic without appropriate clinical assessment.',
    ],
  ),
  'aivr': FieldNote(
    'Accelerated idioventricular rhythm after reperfusion is often transient when the patient is stable.',
    [
      'Check the pulse, symptoms and vital signs.',
      'Review recent reperfusion after myocardial infarction, whether by thrombolysis or percutaneous coronary intervention.',
      'Monitor without suppressing the rhythm if the patient is stable and asymptomatic.',
      'Reassess and consult the treating team if perfusion worsens.',
      'If the rhythm changes into ventricular tachycardia, use its pathway.',
    ],
    [
      'Do not give a shock for this stable reperfusion pattern simply because the complexes are wide.',
    ],
  ),
  'vt': FieldNote(
    'Check the pulse first. Use the cardiac arrest pathway in pulseless ventricular tachycardia. With an unstable monomorphic rhythm and a pulse, prepare for synchronized cardioversion.',
    [
      'Assess pulse and responsiveness promptly. Distinguish absent pulse, unstable tachycardia with a pulse and stable tachycardia with a pulse.',
      'Pulseless ventricular tachycardia is a shockable cardiac arrest rhythm. Start cardiopulmonary resuscitation, deliver an unsynchronized shock and resume compressions for 2 minutes.',
      'If unstable monomorphic ventricular tachycardia has a pulse, confirm synchronization with the R wave and follow the current device energy protocol. Consider sedation when feasible.',
      'Sustained polymorphic ventricular tachycardia requires an unsynchronized shock because synchronization is unreliable.',
      'In stable wide-complex tachycardia, monitor, obtain intravenous access and a 12-lead ECG when possible, and seek expert help.',
      'Treat an undifferentiated regular wide-complex tachycardia as possible ventricular tachycardia until assessed.',
    ],
    [
      'Use the appropriate wide-complex pathway.',
      'Do not wait for synchronization in pulseless ventricular tachycardia.',
      'Check that synchronization is still enabled before a further synchronized shock.',
    ],
    shock: 'both',
  ),
  'polyVT': FieldNote(
    'The QT interval is not prolonged in this example. When the rhythm persists, give an immediate unsynchronized shock.',
    [
      'Check for a pulse.',
      'Start cardiopulmonary resuscitation if there is no pulse. Sustained polymorphic ventricular tachycardia needs an unsynchronized shock whether a pulse is present or absent.',
      'After the episode ends, monitor, obtain intravenous access and a 12-lead ECG when available, and seek urgent cardiology assessment.',
      'Evaluate for acute ischemia or myocardial infarction.',
      'If episodes recur with a prolonged QT interval, review the Torsades de Pointes pathway.',
    ],
    [
      'Do not delay defibrillation for medication in a pulseless patient.',
      'Magnesium is not routinely used for a normal-QT polymorphic rhythm.',
    ],
    shock: 'poly',
  ),
  'torsades': FieldNote(
    'Give an immediate unsynchronized shock for a sustained episode. Consider magnesium for recurrent episodes associated with a prolonged QT interval.',
    [
      'Check for a pulse.',
      'Start cardiopulmonary resuscitation if pulseless. Treat sustained polymorphic ventricular tachycardia with an unsynchronized shock even if a pulse is present.',
      'If the episode ends on its own and the patient is stable, assess the QT interval and recurrent episodes. The example uses 1–2 g of intravenous magnesium sulfate under the relevant protocol.',
      'Review QT-prolonging medicines and assess potassium and magnesium.',
      'Specialist-directed pacing or isoproterenol may be considered for selected recurrent episodes.',
    ],
    [
      'Avoid giving a QT-prolonging antiarrhythmic for Torsades de Pointes without expert direction.',
      'Do not delay the shock while waiting for synchronization in an ongoing episode.',
    ],
    shock: 'poly',
  ),
  'vf': FieldNote(
    'Defibrillate as soon as the device is ready. Resume cardiopulmonary resuscitation immediately for 2 minutes after the shock.',
    [
      'Assess responsiveness, breathing and pulse promptly. The pulse check takes no longer than 10 seconds.',
      'Start cardiopulmonary resuscitation and apply the defibrillator pads. Ventricular fibrillation and pulseless ventricular tachycardia are shockable.',
      'Verify that synchronization is off. Continue compressions while preparing the defibrillator as appropriate.',
      'Clear contact with the patient and follow device and oxygen safety procedures. Use manufacturer-directed biphasic energy, commonly 120–200 J in this example.',
      'Resume compressions immediately after the shock for 2 minutes, then reassess rhythm.',
      'Follow the cardiac arrest protocol for intravenous or intraosseous access. Give epinephrine 1 mg, then every 3–5 minutes, starting after the 2nd shock under AHA or after the 3rd shock under ERC. If the shockable rhythm persists after the 3rd shock, give amiodarone 300 mg or lidocaine; a further 150 mg of amiodarone may follow after the 5th shock.',
    ],
    [
      'Minimize interruptions to compressions.',
      'Defibrillation is unsynchronized.',
      'If a flat trace is uncertain, check the connection, lead and gain without interrupting necessary resuscitation.',
    ],
    shock: 'defib',
  ),
  'asystole': FieldNote(
    'Verify the flat trace and follow the non-shockable cardiac arrest pathway.',
    [
      'Check the leads, electrodes, gain and cable. Verify in another lead when available.',
      'Use high-quality compressions at 100–120 per minute and 5–6 cm depth in adults. Minimize interruptions.',
      'Give intravenous or intraosseous epinephrine 1 mg as soon as indicated, repeating every 3–5 minutes under the protocol.',
      'Assess and treat possible reversible causes.',
      'Check the rhythm every 2 minutes and switch pathways if there is ventricular fibrillation or pulseless ventricular tachycardia.',
    ],
    [
      'Asystole is non-shockable.',
      'Check the patient and connections before interpreting a flat trace.',
    ],
    shock: 'none',
  ),
  'pea': FieldNote(
    'The monitor shows electrical activity, but there is no pulse. Use the non-shockable cardiac arrest pathway and look for the cause.',
    [
      'Take no longer than 10 seconds to check the pulse.',
      'Start cardiopulmonary resuscitation and give epinephrine as soon as indicated.',
      'Consider hypovolemia, hypoxia, acidosis, potassium abnormalities, hypothermia, tension pneumothorax, tamponade, toxins and thrombosis.',
      'Address reversible causes using the local protocol. Assess ventilation and oxygenation, volume loss and tension pneumothorax.',
      'Reassess the rhythm every 2 minutes.',
    ],
    [
      'An organized monitor rhythm may coexist with absent circulation.',
      'Pulseless electrical activity is non-shockable.',
    ],
    shock: 'none',
  ),
  'agonal': FieldNote(
    'When the patient is pulseless, follow the non-shockable cardiac arrest pathway.',
    [
      'Start cardiopulmonary resuscitation immediately if there is no pulse.',
      'The agonal pattern itself is non-shockable.',
      'Give epinephrine 1 mg as soon as indicated, repeating every 3–5 minutes under the protocol.',
      'Assess ventilation, oxygenation and reversible causes.',
    ],
    [
      'Confirm the clinical setting before interpreting slow wide complexes.',
      'Agonal gasps are not normal breathing.',
    ],
    shock: 'none',
  ),
  'av1': FieldNote(
    'First-degree block is often asymptomatic. Review the history and medications.',
    [
      'Ask about symptoms and medicines such as beta blockers, digoxin and calcium channel blockers.',
      'Monitor a new finding or one associated with myocardial infarction because conduction can worsen.',
      'A stable, asymptomatic patient usually needs no immediate treatment for the interval alone.',
    ],
    ['The prolonged PR interval alone does not indicate atropine or pacing.'],
  ),
  'mobitz1': FieldNote(
    'Check symptoms and assess the cause. Stable, asymptomatic episodes can often be monitored.',
    [
      'Assess signs of ischemia and symptoms related to bradycardia.',
      'Monitor if stable and asymptomatic.',
      'If bradycardia causes symptoms or instability, use the bradycardia pathway and prepare to pace if indicated.',
      'Consider inferior myocardial infarction, beta blockers and high vagal tone.',
    ],
    [
      'Check for PR lengthening before the dropped complex. Compare it with the constant intervals typical of Mobitz II.',
    ],
  ),
  'mobitz2': FieldNote(
    'This block can progress. Prepare for pacing and avoid relying on atropine alone.',
    [
      'Monitor, establish access as indicated and prepare pacing pads.',
      'If unstable, follow the bradycardia pathway and prepare for transcutaneous pacing. Atropine may be ineffective.',
      'If pacing is needed, assess analgesia and sedation. Verify electrical capture and a corresponding pulse or other sign of perfusion.',
      'Arrange urgent evaluation. Permanent pacing may be needed after reversible causes are assessed.',
    ],
    [
      'Do not rely on atropine alone.',
      'Have the pads and pacing equipment ready.',
    ],
  ),
  'av2to1': FieldNote(
    'QRS width can suggest where the block lies. Symptoms and perfusion guide the next step.',
    [
      'Assess symptoms, consciousness and vital signs.',
      'A narrow QRS can point toward the atrioventricular node. Monitor the patient in context.',
      'A wide QRS raises concern for a block below the node. Prepare to pace and obtain expert help.',
      'If unstable, follow the bradycardia pathway and prepare for transcutaneous pacing.',
      'Continue monitoring because conduction can worsen.',
    ],
    [
      'Avoid relying on atropine alone for a symptomatic patient with a wide-complex block.',
    ],
  ),
  'av3': FieldNote(
    'Complete block with instability requires prompt consideration of transcutaneous pacing.',
    [
      'Apply pads, monitor and establish intravenous access as indicated. Give oxygen when appropriate.',
      'Prepare for transcutaneous pacing if unstable. Consider analgesia and sedation when feasible.',
      'Verify a QRS after the pacing spike and confirm a pulse or other evidence of mechanical capture.',
      'Atropine may help some narrow escape rhythms but can be ineffective when the escape complexes are wide.',
      'The treating team may consider a dopamine or epinephrine infusion under the protocol.',
    ],
    [
      'Do not delay pacing while waiting for a response to atropine in an unstable patient.',
      'A QRS after the spike alone does not prove mechanical capture.',
    ],
  ),
  'paced': FieldNote(
    'Look for the expected response after a pacing spike. In ventricular pacing, check for a QRS and for signs of mechanical capture.',
    [
      'Ask about the device and check the patient’s device information.',
      'Look for an appropriate complex after the pacing spike.',
      'Unexpected slow rates, absent expected spikes or missing complexes require device assessment.',
      'If unstable, follow the bradycardia pathway, prepare to pace and arrange device evaluation.',
      'During defibrillation, place the pads away from the device generator. The lesson reference gives a distance of at least 8 cm.',
    ],
    [
      'Avoid placing the defibrillation pad directly over the device.',
      'Verify the pulse rather than diagnosing from the pacing spikes alone.',
    ],
  ),
};

const englishTraps = <String, String>{
  'nsr':
      'Compare with sinus bradycardia and sinus tachycardia. The familiar P-wave pattern remains, while the rate distinguishes the examples.',
  'sinBrady':
      'An upright P wave before every QRS supports sinus bradycardia. Junctional rhythm can have absent or inverted P waves.',
  'sinTachy':
      'A gradual speed-up and sinus P waves support sinus tachycardia. An abrupt regular tachycardia suggests a different mechanism.',
  'sinArr':
      'Look for P waves and changes linked to breathing. Atrial fibrillation lacks discrete P waves and has irregularly irregular intervals.',
  'sinPause':
      'Compare the pause with the usual P-P interval. A pause that is an exact multiple suggests sinoatrial exit block.',
  'pac':
      'An early P wave supports an atrial beat. Check the QRS shape and width because an early atrial beat may conduct aberrantly.',
  'wap':
      'At least three P-wave shapes occur in both examples. A rate below 100 bpm supports wandering atrial pacemaker.',
  'mat':
      'Look for at least three distinct P-wave shapes. Discrete P waves are absent in atrial fibrillation.',
  'at':
      'Unusual P waves and gradual acceleration can suggest atrial tachycardia. Compare the onset and atrial activity.',
  'af':
      'Look for irregularly irregular R-R intervals and no distinct P waves. Flutter waves repeat, while multifocal atrial tachycardia has distinct P waves in multiple shapes.',
  'flutter':
      'At 2:1 conduction the ventricular rate can sit near 150 bpm. Look for repeated sawtooth activity between complexes.',
  'svt':
      'Compare the onset, regularity and QRS width. A regular wide-complex tachycardia calls for separate assessment.',
  'junctional':
      'P waves may be absent, inverted, hidden or follow the QRS. Sinus bradycardia keeps a sinus P before each complex.',
  'pjc':
      'The P wave can be absent, inverted or appear after an early junctional complex. Compare it with an early atrial P wave.',
  'accJunc':
      'A rate around 60–100 bpm can look normal. Inspect the P waves to distinguish it from sinus rhythm.',
  'pvc':
      'A premature ventricular beat is usually wide and abnormal in shape, with no preceding sinus P wave.',
  'bigeminy':
      'A premature ventricular beat may not generate a palpable pulse. Compare the monitor rate with the peripheral pulse.',
  'trigeminy':
      'Count the pattern. Every third beat is premature in trigeminy, compared with every second beat in bigeminy.',
  'nsvt':
      'Watch the beginning and end. A non-sustained run ends on its own in less than 30 seconds.',
  'idio':
      'Look for a slow wide rhythm without linked P waves. In complete block, P waves can march independently from the escape rhythm.',
  'aivr':
      'Compare the rate with ventricular tachycardia. Accelerated idioventricular rhythm usually stays around 40–100 bpm.',
  'vt':
      'Regular wide complexes of the same shape suggest a monomorphic rhythm. In Torsades de Pointes, the amplitude and direction change.',
  'polyVT':
      'Check the baseline QT interval. Torsades de Pointes occurs with a prolonged QT interval and can show a twisting pattern.',
  'torsades':
      'The complexes appear to rotate around the baseline. Assess the QT interval before or after the run.',
  'vf':
      'Fine ventricular fibrillation can resemble asystole, while coarse activity can resemble polymorphic tachycardia. Look for the absence of recognizable complexes.',
  'asystole':
      'Check the cable, electrode connection and gain. Verify the flat line in another lead when possible.',
  'pea':
      'A familiar or organized ECG pattern does not prove a pulse. Assess circulation directly.',
  'agonal':
      'The complexes are broad, distorted and increasingly sparse. Check the context and pulse.',
  'av1':
      'Every P wave conducts, but the PR remains longer than 0.20 s on each beat.',
  'mobitz1':
      'PR intervals progressively lengthen in Wenckebach. In Mobitz II they stay constant before the dropped beat.',
  'mobitz2':
      'Compare the conducted beats. A complex drops without progressive PR lengthening.',
  'av2to1':
      'A slow, regular ventricular rate can look sinus. Look for a second P wave between the complexes.',
  'av3':
      'The atria and ventricles march independently. Look for a changing relationship between P waves and QRS complexes.',
  'paced':
      'Search for a pacing spike before the corresponding activation. An early ventricular beat can also appear wide.',
};

const englishVariants = <String, List<RhythmVariant>>{
  'sinPause': [
    RhythmVariant(
      'Sinus beats resume',
      'A normal sinus beat with a P wave follows the pause.',
    ),
    RhythmVariant(
      'Escape beat in the pause',
      'A junctional escape beat without a preceding P wave interrupts the pause. Sinus beats resume afterwards.',
    ),
  ],
  'af': [
    RhythmVariant(
      'Moderate ventricular response',
      'Irregularly irregular, with a rate around 60–100 bpm.',
    ),
    RhythmVariant(
      'Rapid ventricular response',
      'The rate exceeds 140 bpm. Compare individual R-R intervals to see the irregularity.',
    ),
    RhythmVariant(
      'Slow ventricular response',
      'The rate is below 60 bpm. Consider medication effects or conduction disease.',
    ),
  ],
  'flutter': [
    RhythmVariant(
      '4:1 conduction',
      'One QRS for every four flutter waves. The ventricular rate is regular at around 75 bpm.',
    ),
    RhythmVariant(
      '2:1 conduction',
      'One QRS for every two flutter waves. The ventricular rate is regular at around 150 bpm.',
    ),
    RhythmVariant(
      'Variable conduction',
      'Conduction changes among 2:1, 3:1 and 4:1. The R-R intervals change while the flutter waves keep their spacing.',
    ),
  ],
  'junctional': [
    RhythmVariant(
      'P wave after the QRS',
      'An inverted retrograde P wave follows the QRS.',
    ),
    RhythmVariant(
      'P wave before the QRS',
      'An inverted P wave precedes the QRS with a PR interval shorter than 0.12 s.',
    ),
    RhythmVariant('Hidden P wave', 'The P wave is buried in the QRS complex.'),
  ],
  'pjc': [
    RhythmVariant(
      'P wave after the early QRS',
      'An inverted P wave follows the early junctional complex.',
    ),
    RhythmVariant(
      'P wave before the early QRS',
      'An inverted P wave precedes the early complex, with a very short PR interval.',
    ),
    RhythmVariant(
      'P wave hidden in the early QRS',
      'The P wave falls within the early complex.',
    ),
  ],
  'accJunc': [
    RhythmVariant(
      'Inverted P wave before the QRS',
      'An inverted P wave immediately precedes the QRS, with a short PR interval.',
    ),
    RhythmVariant(
      'Hidden atrial activity',
      'The P wave is hidden within the QRS.',
    ),
    RhythmVariant(
      'Junctional tachycardia',
      'The rate exceeds 100 bpm in this variant, at around 115 bpm, while the rhythm stays regular and narrow.',
    ),
  ],
  'pvc': [
    RhythmVariant(
      'Unifocal premature ventricular contractions',
      'The early wide complexes look alike.',
    ),
    RhythmVariant(
      'Multifocal premature ventricular contractions',
      'Different shapes suggest different ventricular origins. Consider the clinical context.',
    ),
    RhythmVariant(
      'R-on-T pattern',
      'The early complex falls on the preceding T wave and may trigger a more serious ventricular rhythm.',
    ),
  ],
  'nsvt': [
    RhythmVariant(
      'Six-beat run',
      'Three sinus beats are followed by an early six-beat ventricular run.',
    ),
    RhythmVariant(
      'Couplet and triplet',
      'Two consecutive ventricular premature beats make a couplet. Three make a triplet.',
    ),
    RhythmVariant(
      'Longer run',
      'The run lasts ten beats. Measure the total duration and watch for termination.',
    ),
  ],
  'vt': [
    RhythmVariant(
      'Sine-wave appearance',
      'At around 170 bpm, the complexes can blend into a rounded pattern.',
    ),
    RhythmVariant(
      'Distinct wide complexes',
      'At around 150 bpm, the wide complexes can be picked out one by one.',
    ),
    RhythmVariant(
      'Very rapid ventricular tachycardia',
      'Around 220 bpm, with the peaks close together.',
    ),
  ],
  'torsades': [
    RhythmVariant(
      'Classic spindle pattern',
      'The amplitude rises and falls as the polarity changes around the baseline.',
    ),
    RhythmVariant(
      'Short self-terminating episode',
      'A premature ventricular beat on the preceding T wave triggers a short episode before sinus rhythm returns.',
    ),
    RhythmVariant(
      'Slower, longer spindles',
      'The degree of bunching and change in amplitude varies between examples.',
    ),
  ],
  'vf': [
    RhythmVariant(
      'Medium-amplitude ventricular fibrillation',
      'Uneven chaotic peaks without recognizable complexes.',
    ),
    RhythmVariant(
      'Coarse ventricular fibrillation',
      'The waves in this example have large amplitudes.',
    ),
    RhythmVariant(
      'Fine ventricular fibrillation',
      'The waves are small enough to resemble a flat trace. Check cable, leads and gain.',
    ),
  ],
  'pea': [
    RhythmVariant(
      'Narrow-complex pulseless electrical activity',
      'The complexes are narrow and organized. No pulse can be felt.',
    ),
    RhythmVariant(
      'Slow wide-complex pulseless electrical activity',
      'The complexes are wide and slow. Assess the context and reversible causes.',
    ),
  ],
  'av2to1': [
    RhythmVariant(
      'Narrow-complex 2:1 block',
      'A narrow complex can suggest block at the atrioventricular node.',
    ),
    RhythmVariant(
      'Wide-complex 2:1 block',
      'A wide complex raises concern for block below the node.',
    ),
  ],
  'av3': [
    RhythmVariant(
      'Wide escape complexes',
      'Ventricular escape at around 20–40 bpm, with wide complexes.',
    ),
    RhythmVariant(
      'Narrow escape complexes',
      'Junctional escape at around 40–60 bpm, with narrow complexes.',
    ),
  ],
  'paced': [
    RhythmVariant('Ventricular pacing', 'A spike precedes a wide QRS complex.'),
    RhythmVariant(
      'Atrial pacing',
      'A spike precedes a P wave that is followed by a narrow complex.',
    ),
    RhythmVariant(
      'Dual-chamber pacing',
      'One spike precedes the P wave and a second spike precedes the wide QRS.',
    ),
  ],
};
