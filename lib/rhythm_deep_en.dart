import 'rhythm_deep.dart';

const englishDeep = <String, RhythmDeep>{
  'nsr': RhythmDeep(
    how: [
      'The sinus node fires at regular intervals. The impulse crosses the atria, pauses at the atrioventricular node, then travels through the bundle of His and Purkinje fibers.',
      'On the strip, a P wave is followed by a narrow QRS complex and then a T wave.',
    ],
    remember:
        'Each P wave is followed by a QRS complex, and each QRS complex has a preceding P wave.',
    causesTitle: 'When do you see it?',
    causes: [
      'It is the usual resting rhythm in a healthy heart.',
      'Age, sleep, activity and autonomic tone affect the rate.',
    ],
    patient: [
      'The rhythm often causes no symptoms.',
      'Organized electrical activity does not establish that there is a pulse. Assess the patient.',
      'If the patient is unwell, assess for causes beyond the rhythm, including breathing, bleeding or blood glucose.',
    ],
  ),
  'sinBrady': RhythmDeep(
    how: [
      'The sinus node fires below 60 bpm. Each impulse still follows the usual conduction pathway.',
      'The P waves and narrow complexes remain, but the beats are farther apart.',
    ],
    remember: 'Slow and regular, with a P wave before each narrow QRS complex.',
    causesTitle: 'Why does it happen?',
    causes: [
      'Sleep and athletic training can increase vagal tone.',
      'Review medicines that slow the heart rate.',
      'Consider other contributors when the clinical context suggests them.',
    ],
    patient: [
      'Many patients have no symptoms.',
      'Dizziness, syncope or signs of poor perfusion make the clinical context more urgent.',
    ],
  ),
  'sinTachy': RhythmDeep(
    how: [
      'The sinus node fires above its usual resting rate, and impulses take the normal pathway.',
      'The beats move closer together without losing their usual P-wave and QRS relationship.',
    ],
    remember:
        'Sinus tachycardia can be a response to a trigger. Look for the reason the rate increased.',
    causesTitle: 'Why does it happen?',
    causes: [
      'Exercise, pain or anxiety can raise the rate.',
      'Fever, hypovolemia and reduced oxygenation may contribute.',
      'Medicines or stimulants and other medical conditions can also raise the rate.',
    ],
    patient: [
      'The patient may notice a fast pulse or palpitations.',
      'Look for findings that point to the underlying cause.',
    ],
  ),
  'sinArr': RhythmDeep(
    how: [
      'The sinus node fires a little sooner during inspiration and later during expiration.',
      'Each beat still starts in the sinus node, so P-wave shapes stay the same.',
    ],
    remember:
        'The spacing follows breathing, while the P waves keep their usual shape.',
    causesTitle: 'Why does it happen?',
    causes: [
      'Autonomic tone changes with breathing.',
      'It is commonly seen in younger people and can be a normal pattern.',
    ],
    patient: [
      'Patients usually have no symptoms from this pattern.',
      'Compare the timing of the interval changes with respiration.',
    ],
  ),
  'sinPause': RhythmDeep(
    how: [
      'The sinus node briefly stops generating impulses.',
      'There is no P wave or QRS complex in the gap unless a lower pacemaker produces an escape beat.',
      'Compare the gap with the usual P-P interval. An exact multiple suggests a different mechanism.',
    ],
    remember:
        'During the pause, both the P wave and the QRS complex disappear unless an escape beat intervenes.',
    causesTitle: 'Why does it happen?',
    causes: [
      'A slow or impaired sinus node can stop firing briefly.',
      'Review medicines and possible reversible contributors.',
      'Vagal tone and clinical context can help explain some pauses.',
    ],
    patient: [
      'Short pauses may go unnoticed.',
      'Dizziness or fainting can coincide with a longer pause.',
      'Link symptoms and clinical signs to the time shown on the recording.',
    ],
  ),
  'pac': RhythmDeep(
    how: [
      'A site in the atrium fires before the next sinus impulse is due.',
      'The early P wave looks different. The ventricles often receive the impulse through the normal pathway.',
    ],
    remember:
        'An early P wave has a different shape, while the following QRS is usually narrow.',
    causesTitle: 'Why does it happen?',
    causes: [
      'Occasional early beats can occur in healthy people.',
      'Consider stimulants, sleep loss and other contributors if episodes are frequent.',
    ],
    patient: [
      'The patient may describe a skipped or extra beat.',
      'Occasional isolated beats may cause no symptoms.',
    ],
  ),
  'wap': RhythmDeep(
    how: [
      'The site that starts each impulse shifts within the atria.',
      'The P-wave shape and PR interval change as the route to the ventricles changes.',
    ],
    remember: 'Look for at least three P-wave shapes at a rate below 100 bpm.',
    causesTitle: 'Why does it happen?',
    causes: [
      'It can appear with changes in autonomic tone.',
      'Consider lung disease, oxygenation and medicines when relevant.',
    ],
    patient: [
      'Many patients have no symptoms from the rhythm.',
      'Any breathing problems or other symptoms need their own assessment.',
    ],
  ),
  'mat': RhythmDeep(
    how: [
      'Several atrial sites fire at different times.',
      'This produces varying P-wave shapes, uneven R-R intervals and a rate above 100 bpm.',
    ],
    remember:
        'The rate is above 100 bpm, the rhythm is irregular and there are at least three P-wave shapes.',
    causesTitle: 'Why does it happen?',
    causes: [
      'It commonly accompanies lung disease or hypoxia.',
      'Medicines and electrolyte disturbances can contribute.',
    ],
    patient: [
      'The patient may be short of breath because of the underlying condition.',
      'Assess oxygenation, breathing and perfusion alongside the ECG.',
    ],
  ),
  'at': RhythmDeep(
    how: [
      'A single atrial site outside the sinus node fires rapidly and repeatedly.',
      'The P waves have a different shape. Some episodes accelerate over the first few beats.',
    ],
    remember:
        'A regular fast rhythm with unusually shaped P waves suggests an atrial source outside the sinus node.',
    causesTitle: 'Why does it happen?',
    causes: [
      'Possible contributors include Digoxin, electrolyte disorders and lung disease.',
      'It can also occur in patients with heart disease.',
    ],
    patient: [
      'The patient may notice palpitations, weakness or dizziness.',
      'Assess symptoms, blood pressure and perfusion.',
    ],
  ),
  'af': RhythmDeep(
    how: [
      'Chaotic atrial activity replaces coordinated atrial contraction.',
      'Impulses reach the ventricles at variable intervals, so the R-R intervals have no repeating pattern.',
    ],
    remember:
        'The R-R intervals are irregularly irregular, and there are no distinct P waves.',
    causesTitle: 'Why does it happen?',
    causes: [
      'Age and structural heart disease can increase the likelihood.',
      'Look for clinical contributors such as thyroid disease, infection, alcohol or electrolyte disorders.',
    ],
    patient: [
      'Possible symptoms include palpitations, fatigue and shortness of breath.',
      'The peripheral pulse can be slower than the ventricular rate displayed on the monitor.',
    ],
  ),
  'flutter': RhythmDeep(
    how: [
      'A re-entry circuit repeatedly activates the atria.',
      'Some impulses reach the ventricles. In 2:1 conduction, one of two atrial waves may be hidden in the QRS.',
    ],
    remember:
        'Look for a sawtooth baseline when the ventricular rate sits close to 150 bpm.',
    causesTitle: 'Why does it happen?',
    causes: [
      'Atrial scarring and structural heart disease can support a re-entry circuit.',
      'Clinical contributors may overlap with those of atrial fibrillation.',
    ],
    patient: [
      'Palpitations or breathlessness can occur.',
      'Assess whether the rapid ventricular rate is affecting perfusion.',
    ],
  ),
  'svt': RhythmDeep(
    how: [
      'Many regular episodes start when an impulse enters a re-entry circuit above the ventricles.',
      'The ventricles activate rapidly. P waves may be hidden in or just after the QRS complexes.',
    ],
    remember:
        'The classic example starts and stops suddenly, with fast, regular, narrow complexes.',
    causesTitle: 'Why does it happen?',
    causes: [
      'An extra beat can initiate re-entry.',
      'Episodes can occur without an obvious trigger.',
    ],
    patient: [
      'Palpitations often begin suddenly.',
      'Look for dizziness, chest discomfort or signs of reduced perfusion.',
    ],
  ),
  'junctional': RhythmDeep(
    how: [
      'The atrioventricular junction can act as a backup pacemaker.',
      'The ventricles use their usual conduction pathway. A retrograde P wave may appear before or after the QRS.',
    ],
    remember:
        'A narrow QRS at around 40–60 bpm with absent or inverted P waves points toward the junction.',
    causesTitle: 'Why does it happen?',
    causes: [
      'The sinus node may slow down or fail to pace the heart.',
      'Review medication effects, ischemia and other reversible contributors.',
    ],
    patient: [
      'Some patients tolerate the rate without symptoms.',
      'Check for dizziness, weakness or evidence of reduced perfusion.',
    ],
  ),
  'pjc': RhythmDeep(
    how: [
      'An impulse near the atrioventricular junction comes before the next expected beat.',
      'The impulse can travel backward to the atria, changing where the P wave appears.',
    ],
    remember:
        'The beat comes early and stays narrow. Its P wave can be absent or inverted.',
    causesTitle: 'Why does it happen?',
    causes: [
      'An isolated beat can occur without clear disease.',
      'If repeated, consider medication effects, ischemia or electrolyte disturbances.',
    ],
    patient: [
      'The patient may describe an extra beat or brief palpitation.',
      'Ask about timing, triggers and associated symptoms.',
    ],
  ),
  'accJunc': RhythmDeep(
    how: [
      'The atrioventricular junction fires faster than the sinus node and takes over.',
      'Normal ventricular conduction produces narrow complexes, while P waves may be inverted or hidden.',
    ],
    remember: 'It looks junctional, even though the rate is around 60–100 bpm.',
    causesTitle: 'Why does it happen?',
    causes: [
      'Possible contributors include Digoxin toxicity and inferior myocardial infarction.',
      'It may occur after cardiac surgery or with myocarditis.',
    ],
    patient: [
      'The patient may have no symptoms from the rhythm itself.',
      'Assess symptoms and look for clues to the underlying cause.',
    ],
  ),
  'pvc': RhythmDeep(
    how: [
      'A ventricular site fires before the next expected beat.',
      'The impulse spreads through ventricular muscle and produces a wide QRS. A pause often follows.',
    ],
    remember:
        'An early wide complex has no preceding sinus P wave and may be followed by a pause.',
    causesTitle: 'Why does it happen?',
    causes: [
      'Occasional premature beats can occur in otherwise healthy people.',
      'Consider ischemia, medication effects and electrolytes if clinically indicated.',
    ],
    patient: [
      'Some patients feel a thump or a skipped beat.',
      'An early beat does not always create a palpable pulse.',
    ],
  ),
  'bigeminy': RhythmDeep(
    how: [
      'A ventricular premature beat follows every normal beat.',
      'The two-beat pattern repeats, usually with a narrow beat followed by a wide one.',
    ],
    remember: 'One normal beat, one early wide beat, then the pattern repeats.',
    causesTitle: 'Why does it happen?',
    causes: [
      'The causes overlap with those of other premature ventricular beats.',
      'Look at medication history, electrolytes and evidence of ischemia when relevant.',
    ],
    patient: [
      'The person may report palpitations or a slow-feeling pulse.',
      'Compare the rate on the monitor with the palpable pulse.',
    ],
  ),
  'trigeminy': RhythmDeep(
    how: [
      'An early ventricular beat follows every two normal beats.',
      'The three-beat pattern repeats, with two narrow complexes followed by a wide one.',
    ],
    remember:
        'Two normal beats and one early wide beat make a repeating group of three.',
    causesTitle: 'Why does it happen?',
    causes: [
      'The causes overlap with ventricular bigeminy and other premature ventricular beats.',
      'Context includes ischemia, medication effects and electrolyte abnormalities.',
    ],
    patient: [
      'The patient may feel a recurring irregularity.',
      'Not every early beat generates a palpable pulse.',
    ],
  ),
  'nsvt': RhythmDeep(
    how: [
      'A ventricular site produces at least three rapid, consecutive beats.',
      'The run ends on its own in under 30 seconds and the underlying rhythm returns.',
    ],
    remember:
        'At least three wide ventricular beats in a run that ends spontaneously in under 30 seconds.',
    causesTitle: 'Why does it happen?',
    causes: [
      'Ischemia and structural heart disease can contribute.',
      'Review electrolytes and medicines that can affect the rhythm.',
    ],
    patient: [
      'A short run may cause no symptoms, or the patient may notice palpitations or lightheadedness.',
      'Record when the run started and ended and how the patient felt.',
    ],
  ),
  'idio': RhythmDeep(
    how: [
      'A ventricular escape pacemaker fires when a higher pacemaker fails or the impulse does not conduct.',
      'The beats are slow. Because ventricular activation spreads outside the usual pathway, the QRS is wide.',
    ],
    remember:
        'Look for wide complexes at around 20–40 bpm without related P waves.',
    causesTitle: 'Why does it happen?',
    causes: [
      'A higher pacemaker may fail or conduction may be blocked.',
      'Possible contexts include ischemia or severe conduction disease.',
    ],
    patient: [
      'A very slow rhythm can cause symptoms of reduced perfusion.',
      'Check whether there is a pulse. An electrical rhythm alone does not prove circulation.',
    ],
  ),
  'aivr': RhythmDeep(
    how: [
      'A ventricular site takes over when it fires faster than the underlying pacemaker.',
      'The wide ventricular complexes resemble a ventricular escape rhythm, but the rate is faster.',
    ],
    remember:
        'The complexes are wide, and the rate is around 100 bpm or below in the lesson example.',
    causesTitle: 'Why does it happen?',
    causes: [
      'It can occur after reperfusion, including after reopening a coronary artery.',
      'It can also occur in other clinical contexts, including medication effects.',
    ],
    patient: [
      'The rhythm can be brief and well tolerated.',
      'Assess symptoms and perfusion and consider the surrounding clinical events.',
    ],
  ),
  'vt': RhythmDeep(
    how: [
      'Ventricular impulses fire rapidly outside the normal conduction pathway.',
      'If the activation pattern stays the same, consecutive wide complexes look similar.',
    ],
    remember:
        'Consider ventricular tachycardia when a fast, regular rhythm has wide QRS complexes.',
    causesTitle: 'Why does it happen?',
    causes: [
      'Myocardial scar and ischemia can provide a setting for ventricular tachycardia.',
      'Structural heart disease, electrolyte disturbances and medicines can also contribute.',
    ],
    patient: [
      'Palpitations, dizziness and reduced perfusion can occur.',
      'Check for a pulse and assess clinical stability.',
    ],
  ),
  'polyVT': RhythmDeep(
    how: [
      'The direction of ventricular activation changes from beat to beat.',
      'This produces rapidly changing QRS shapes. Check the baseline QT interval when assessing the cause.',
    ],
    remember:
        'A rapid rhythm with wide complexes that change shape from beat to beat suggests polymorphic ventricular tachycardia.',
    causesTitle: 'Why does it happen?',
    causes: [
      'Acute ischemia is an important cause when the baseline QT interval is not prolonged.',
      'When the QT interval is prolonged, consider Torsades de Pointes.',
    ],
    patient: [
      'The patient may have circulatory compromise or a cardiac arrest.',
      'Document whether the episode persisted or terminated, since this changes the next assessment.',
    ],
  ),
  'torsades': RhythmDeep(
    how: [
      'A prolonged QT interval can make ventricular activation unstable.',
      'The wide complexes increase and decrease in amplitude and appear to rotate around the baseline.',
    ],
    remember:
        'A twisting pattern together with a prolonged QT interval points toward Torsades de Pointes.',
    causesTitle: 'Why does it happen?',
    causes: [
      'Inherited or acquired QT prolongation can contribute.',
      'Look for QT-prolonging medicines and electrolyte abnormalities.',
    ],
    patient: [
      'A short episode can end spontaneously and cause dizziness or fainting.',
      'A persistent episode can cause hemodynamic collapse or progress to ventricular fibrillation.',
    ],
  ),
  'vf': RhythmDeep(
    how: [
      'The ventricles activate in a disorganized way.',
      'There are no coordinated ventricular contractions or identifiable repeating QRS complexes.',
    ],
    remember:
        'A chaotic trace without organized complexes, together with absent pulse, indicates a shockable cardiac arrest rhythm.',
    causesTitle: 'Why does it happen?',
    causes: [
      'Acute myocardial ischemia and other serious cardiac disorders can lead to ventricular fibrillation.',
      'Consider reversible contributors in the cardiac arrest context.',
    ],
    patient: [
      'The patient is unresponsive and has no pulse.',
      'Coarse or fine activity can appear on the screen. Involve the cardiac arrest team promptly.',
    ],
  ),
  'asystole': RhythmDeep(
    how: [
      'There is no detectable organized ventricular electrical activity.',
      'Check the leads and equipment before treating a flat trace as genuine asystole.',
    ],
    remember:
        'Verify the flat trace and assess the patient. Asystole is a non-shockable cardiac arrest rhythm.',
    causesTitle: 'Why does it happen?',
    causes: [
      'Asystole can occur late in cardiac arrest.',
      'Investigate reversible causes while following the cardiac arrest pathway.',
    ],
    patient: [
      'The patient has no pulse.',
      'Assess breathing and do not mistake agonal gasps for normal breathing.',
    ],
  ),
  'pea': RhythmDeep(
    how: [
      'The monitor detects electrical activity, but the heart does not produce a palpable pulse.',
      'Different ECG patterns can accompany this condition. The patient assessment provides the crucial distinction.',
    ],
    remember:
        'There is electrical activity but no pulse. Assess the patient as well as the monitor.',
    causesTitle: 'Why does it happen?',
    causes: [
      'Potential causes include hypovolemia, hypoxia and other reversible conditions.',
      'Use the reversible-cause checklist in the cardiac arrest pathway.',
    ],
    patient: [
      'The patient is unresponsive and pulseless.',
      'A familiar rhythm on the screen is not proof of effective circulation.',
    ],
  ),
  'agonal': RhythmDeep(
    how: [
      'Occasional ventricular activity remains as the cardiac arrest develops.',
      'The wide, distorted complexes become increasingly sparse.',
    ],
    remember:
        'Slow, irregular, wide complexes can still appear in a pulseless patient.',
    causesTitle: 'Why does it happen?',
    causes: [
      'It can appear late in severe circulatory collapse.',
      'Look for reversible causes as part of the cardiac arrest assessment.',
    ],
    patient: [
      'There is no pulse in the lesson example.',
      'Agonal gasps can be present. They are not normal breathing.',
    ],
  ),
  'av1': RhythmDeep(
    how: [
      'All atrial impulses conduct to the ventricles, but conduction is delayed.',
      'The PR interval is the same from beat to beat and longer than 0.20 s.',
    ],
    remember:
        'Every P wave conducts, but its PR interval is longer than five small squares at 25 mm/s.',
    causesTitle: 'Why does it happen?',
    causes: [
      'Medicines that slow conduction can contribute.',
      'It can also occur with high vagal tone or conduction disease.',
    ],
    patient: [
      'The patient often has no related symptoms.',
      'Review the history, symptoms and any contributing medicines.',
    ],
  ),
  'mobitz1': RhythmDeep(
    how: [
      'Conduction becomes a little slower on successive beats.',
      'The PR interval lengthens until one P wave does not conduct. Then the sequence starts again.',
    ],
    remember:
        'PR, longer PR, then a dropped QRS. That is the Wenckebach pattern.',
    causesTitle: 'Why does it happen?',
    causes: [
      'This pattern often arises at the atrioventricular node.',
      'High vagal tone, medicines and some forms of ischemia may contribute.',
    ],
    patient: [
      'The patient may have no symptoms.',
      'Compare dizziness, syncope or other symptoms with the timing of the block.',
    ],
  ),
  'mobitz2': RhythmDeep(
    how: [
      'The PR interval stays similar on the beats that conduct.',
      'Occasionally an atrial impulse fails to conduct, so a P wave appears without a QRS complex.',
    ],
    remember:
        'A QRS drops suddenly while the conducted PR intervals stay constant.',
    causesTitle: 'Why does it happen?',
    causes: [
      'The block often lies below the atrioventricular node.',
      'Ischemia or conduction system disease can contribute.',
    ],
    patient: [
      'Symptoms can include dizziness or syncope.',
      'A patient with this pattern needs prompt assessment because the block can progress.',
    ],
  ),
  'av2to1': RhythmDeep(
    how: [
      'Every second atrial impulse is blocked before reaching the ventricles.',
      'The atria therefore fire twice for each ventricular beat. The strip does not always locate the block.',
    ],
    remember: 'Two P waves for one QRS. Only half the atrial impulses conduct.',
    causesTitle: 'Why does it happen?',
    causes: [
      'The block can occur at the atrioventricular node or below it.',
      'Medication effects, ischemia or conduction disease may be relevant.',
    ],
    patient: [
      'The ventricular rate can be slow enough to cause symptoms.',
      'Assess blood pressure, perfusion and symptoms alongside the ECG.',
    ],
  ),
  'av3': RhythmDeep(
    how: [
      'No atrial impulse conducts to the ventricles.',
      'A separate escape pacemaker drives the ventricles. The atrial and ventricular rhythms each follow their own timing.',
    ],
    remember:
        'The P waves and QRS complexes march separately, with no consistent relationship.',
    causesTitle: 'Why does it happen?',
    causes: [
      'Ischemia and conduction system disease can cause complete block.',
      'Review medicines and possible reversible contributors.',
    ],
    patient: [
      'The slow ventricular escape can cause dizziness, fainting or poor perfusion.',
      'Assess the patient promptly and report the slow escape rhythm.',
    ],
  ),
  'paced': RhythmDeep(
    how: [
      'A pacing device fires a brief electrical impulse. The spike can be visible on the ECG.',
      'A ventricular pacing spike followed by a QRS complex suggests electrical capture.',
    ],
    remember:
        'Look for a complex after a ventricular pacing spike, then check the clinical response separately.',
    causesTitle: 'Why do you see it?',
    causes: [
      'An implanted or external pacing device is active.',
      'The strip depends on the pacing settings and the chamber being paced.',
    ],
    patient: [
      'Correlate the ECG capture with a palpable pulse and other signs of perfusion.',
      'A pacing spike alone does not establish effective capture.',
    ],
  ),
};
