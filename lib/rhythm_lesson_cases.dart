import 'l10n.dart';
import 'rhythms.dart';

/// Fictional assessment cases for lessons that do not have a management scenario.
/// Options focus on observations already covered in the rhythm's field note.
Scenario? rhythmLessonCase(String id) => switch (id) {
  'nsr' => _case(
    t(
      'Monitörde düzenli sinüs ritmi var. Dolaşımı değerlendirirken hangi bilgiyi ayrıca doğrularsın?',
      'The monitor shows regular sinus rhythm. What else do you verify when assessing circulation?',
    ),
    t(
      'Hastanın nabzını ve klinik durumunu',
      'The patient’s pulse and clinical condition',
    ),
    t(
      'Yalnızca monitörün gösterdiği hızı',
      'Only the rate shown on the monitor',
    ),
    t(
      'Şerit elektriksel aktiviteyi gösterir. Nabzı ve hastanın durumunu ayrıca değerlendir.',
      'The strip shows electrical activity. Assess the pulse and the patient separately.',
    ),
  ),
  'sinTachy' => _case(
    t(
      'Ateşi olan bir hastada sinüs taşikardisi görüyorsun. Hızın nedenini araştırırken neye öncelik verirsin?',
      'A patient with a fever has sinus tachycardia. What do you prioritise when looking for the cause?',
    ),
    t(
      'Ateşi ve diğer olası tetikleyicileri değerlendirmeye',
      'Assessing fever and other possible triggers',
    ),
    t(
      'Hız sayısını klinik durumdan ayrı yorumlamaya',
      'Interpreting the rate in isolation',
    ),
    t(
      'Sinüs taşikardisi altta yatan bir duruma yanıt olabilir. Hızı hastayla birlikte yorumla.',
      'Sinus tachycardia may be a response to an underlying condition. Interpret the rate in context.',
    ),
  ),
  'sinArr' => _case(
    t(
      'Kendini iyi hisseden bir hastada atım aralıkları düzenli biçimde uzayıp kısalıyor. Hangi ilişkiye bakarsın?',
      'A patient feels well and the beat intervals repeatedly lengthen and shorten. What relationship do you check?',
    ),
    t(
      'Aralıkların solunumla birlikte değişip değişmediğine',
      'Whether the intervals vary with breathing',
    ),
    t(
      'Her atımda PR aralığının uzayıp uzamadığına',
      'Whether the PR interval lengthens on every beat',
    ),
    t(
      'Solunumla uyumlu değişim, solunumsal sinüs aritmisini destekler.',
      'Variation that follows breathing supports respiratory sinus arrhythmia.',
    ),
  ),
  'pac' => _case(
    t(
      'Hasta arada tek bir erken atım hissediyor. Öyküde hangi bilgi tetikleyiciyi araştırmana yardım eder?',
      'A patient feels an occasional early beat. Which part of the history helps you look for a trigger?',
    ),
    t(
      'Yakınmaların kafein ya da uykusuzlukla ilişkisi',
      'Whether symptoms follow caffeine or lack of sleep',
    ),
    t(
      'Önceki kayıtta ölçülen tek bir kalp hızı',
      'A single heart rate from a previous ECG',
    ),
    t(
      'Belirtilerin ne zaman olduğunu ve olası tetikleyicileri sor. Tek bir erken atım nedenini göstermez.',
      'Ask about timing and possible triggers. One early beat cannot tell you the cause.',
    ),
  ),
  'wap' => _case(
    t(
      'Hastanın şeridinde P dalgasının şekli değişiyor. Gezici atriyal pacemaker ile multifokal atriyal taşikardiyi ayırmak için neyi kontrol edersin?',
      'P-wave shapes vary on a patient’s strip. What do you check to distinguish a wandering atrial pacemaker from multifocal atrial tachycardia?',
    ),
    t('Ventrikül hızını', 'The ventricular rate'),
    t(
      'Bir defa ölçülen QRS yüksekliğini',
      'The height of a single QRS complex',
    ),
    t(
      'P dalgasının şekli iki ritimde de değişebilir. Ayırt etmek için hıza bakman gerekir.',
      'P-wave shape can vary in both rhythms. Rate helps tell them apart.',
    ),
  ),
  'mat' => _case(
    t(
      'Düzensiz taşikardisi olan hasta nefes darlığı yaşıyor. Monitör bulgusunun yanında neyi değerlendirirsin?',
      'A patient with an irregular tachycardia is short of breath. What do you assess alongside the monitor finding?',
    ),
    t('Solunumunu ve oksijenlenmesini', 'Breathing and oxygenation'),
    t('Yalnızca EKG’deki hız değerini', 'Only the rate on the ECG'),
    t(
      'Solunum durumu neden araştırmasına yön verir. Ritmi hastanın bulgularıyla birlikte değerlendir.',
      'Respiratory findings help guide the search for a cause. Interpret the rhythm alongside the patient’s findings.',
    ),
  ),
  'at' => _case(
    t(
      'Çarpıntısı olan bir hastada düzenli atriyal taşikardi izliyorsun. Başlangıcı yakalayan kayıt neyi gösterebilir?',
      'A patient with palpitations has regular atrial tachycardia. What might a recording of the onset show?',
    ),
    t(
      'Ritmin birden mi yoksa giderek mi hızlandığını',
      'Whether the rate increased abruptly or gradually',
    ),
    t('Hastanın kan basıncı değerini', 'The patient’s blood pressure'),
    t(
      'Ritmin nasıl başladığı ayırıcı bir ipucudur. Hastanın durumunu ayrıca değerlendir.',
      'The pattern of onset is a useful clue. Assess the patient’s condition separately.',
    ),
  ),
  'flutter' => _case(
    t(
      'Hastada hızı 150/dk civarında, dar ve düzenli bir taşikardi görüyorsun. Atriyal flutter açısından şeritte neyi ararsın?',
      'A patient has a narrow, regular tachycardia near 150 bpm. What finding would you look for on the strip to assess for atrial flutter?',
    ),
    t(
      'QRS kompleksleri arasında tekrarlayan atriyal dalgaları',
      'Repeating atrial waves between QRS complexes',
    ),
    t(
      'R-R aralıklarında rastgele değişim olmasını',
      'Random variation in R-R intervals',
    ),
    t(
      'İki atriyal dalgadan biri QRS içinde saklanabilir. Hız tek başına tanı koydurmaz.',
      'One of two atrial waves can be hidden in the QRS. Rate alone does not establish the rhythm.',
    ),
  ),
  'junctional' => _case(
    t(
      'Yavaş bir nodal ritim görüyorsun. Bu ritmin hastayı etkileyip etkilemediğini anlamak için neye bakarsın?',
      'You see a slow junctional rhythm. What helps you assess whether it is affecting the patient?',
    ),
    t('Belirtilere ve dolaşım bulgularına', 'Symptoms and signs of perfusion'),
    t(
      'Yalnızca QRS kompleksinin yüksekliğine',
      'Only the height of the QRS complex',
    ),
    t(
      'Yavaş ritmi değerlendirirken hastanın belirtileri ve dolaşım bulguları önemlidir.',
      'Symptoms and perfusion matter when assessing a slow rhythm.',
    ),
  ),
  'pjc' => _case(
    t(
      'Çarpıntısı olan bir hastada ara sıra nodal erken atımlar görüyorsun. Öyküde neyi araştırırsın?',
      'A patient with palpitations has occasional premature junctional beats. What would you investigate in the history?',
    ),
    t(
      'Belirtilerin zamanını ve olası tetikleyicileri',
      'When the symptoms occur and possible triggers',
    ),
    t(
      'Erken atımdan önce daima normal bir P olup olmadığını',
      'Whether there is always a normal P wave before the early beat',
    ),
    t(
      'Belirtiler ve tetikleyiciler hastanın öyküsünden öğrenilir. P dalgası ise şeritte değerlendirilir.',
      'The history can reveal symptoms and triggers. Assess the P wave on the strip.',
    ),
  ),
  'accJunc' => _case(
    t(
      'Hızlanmış bir nodal ritim fark ettin. Ekip ilaç listesini inceliyor. Hangi bilgi öyküyü aydınlatır?',
      'You notice an accelerated junctional rhythm. The team reviews the medication list. Which detail is useful?',
    ),
    t(
      'Hastanın digoksin kullanıp kullanmadığı',
      'Whether the patient takes digoxin',
    ),
    t('Listedeki toplam ilaç sayısı', 'The total number of medicines listed'),
    t(
      'İlaç öyküsü altta yatan bir neden için ipucu verebilir. Şerit tek başına bir ilaç etkisini doğrulamaz.',
      'The medication history can point to an underlying cause. The strip alone cannot confirm a drug effect.',
    ),
  ),
  'pvc' => _case(
    t(
      'Göğüs ağrısı olan bir hastada erken geniş kompleksler görüyorsun. Atımların örüntüsünü ekibe nasıl tarif edersin?',
      'A patient with chest pain has early wide complexes. How do you describe their pattern to the team?',
    ),
    t(
      'Erken komplekslerin tek tek mi yoksa peş peşe mi geldiği',
      'Whether the early complexes occur alone or in runs',
    ),
    t(
      'Yalnızca en geniş kompleksin süresini söyleyerek',
      'By reporting only the width of the widest complex',
    ),
    t(
      'Komplekslerin sıklığını ve örüntüsünü hastanın belirtileriyle birlikte aktar.',
      'Report the frequency and pattern of the complexes alongside the patient’s symptoms.',
    ),
  ),
  'bigeminy' => _case(
    t(
      'Şeritte her normal atımı erken geniş bir kompleks izliyor. Monitör hızı ile bilekten saydığın nabız farklı. Ne yaparsın?',
      'Each normal beat is followed by an early wide complex. The monitor rate and wrist pulse differ. What do you do?',
    ),
    t(
      'Nabzı ve monitör hızını karşılaştırıp her ikisini kaydederim',
      'Compare and document both the pulse and monitor rates',
    ),
    t(
      'Monitör hızını damar nabzı olarak kaydederim',
      'Record the monitor rate as the peripheral pulse',
    ),
    t(
      'Bazı erken atımlar elle hissedilmeyebilir. Elektriksel hız ile hissedilen nabzı ayrı değerlendir.',
      'Some early beats may not produce a palpable pulse. Assess the electrical rate and the palpable pulse separately.',
    ),
  ),
  'trigeminy' => _case(
    t(
      'Her üçüncü kompleks erken ve geniş. Cihaz bir hız gösteriyor ama hastanın nabzı daha yavaş hissediliyor. Hangisini kaydedersin?',
      'Every third complex is early and wide. The pulse feels slower than the displayed rate. What do you record?',
    ),
    t(
      'EKG hızını ve elle ölçtüğüm nabzı ayrı ayrı',
      'The ECG rate and palpated pulse separately',
    ),
    t(
      'Yalnızca monitörün gösterdiği hızı',
      'Only the rate shown on the monitor',
    ),
    t(
      'Erken komplekslerin hepsi elle hissedilen bir nabız oluşturmayabilir.',
      'Not every early complex produces a palpable pulse.',
    ),
  ),
  'nsvt' => _case(
    t(
      'Şeritte kısa bir hızlı, geniş kompleks dizisi başladı ve kendiliğinden bitti. Ekibe hangi bilgiyi verirsin?',
      'A short run of fast, wide complexes appeared and stopped on its own. What do you tell the team?',
    ),
    t(
      'Atağın süresini ve o sırada hastanın belirtilerini',
      'The run’s duration and any symptoms during it',
    ),
    t(
      'Yalnızca atak bittikten sonraki kalp hızını',
      'Only the heart rate after the run ended',
    ),
    t(
      'Başlangıcı, bitişi ve hastanın o sıradaki durumunu kaydet. Atak bittikten sonraki hız bu bilgiyi vermez.',
      'Record the start, end and the patient’s condition at the time. The rate after the run cannot tell you those details.',
    ),
  ),
  'idio' => _case(
    t(
      'Monitörde yavaş, geniş kompleksli bir ritim görüyorsun. Saha akışındaki sonraki adımı belirlemek için hangi bulgu gerekir?',
      'The monitor shows a slow wide-complex rhythm. Which finding helps determine the next step in the field pathway?',
    ),
    t('Hastada nabız olup olmadığı', 'Whether the patient has a pulse'),
    t(
      'Yalnızca komplekslerin düzenli görünmesi',
      'Only whether the complexes look regular',
    ),
    t(
      'Aynı monitör görünümü hastanın dolaşım durumunu tek başına belirlemez.',
      'The monitor pattern alone does not establish the patient’s circulation status.',
    ),
  ),
  'av1' => _case(
    t(
      'Hiçbir yakınması olmayan bir hastada PR aralığı uzamış. İlaç öyküsünde neyi sorarsın?',
      'A patient reporting no symptoms has a prolonged PR interval. What do you ask about their medication history?',
    ),
    t(
      'İletimi yavaşlatabilecek ilaçları',
      'Medicines that can slow conduction',
    ),
    t(
      'İlaç adları yerine yalnızca günlük tablet sayısını',
      'Only the daily pill count, without the medicine names',
    ),
    t(
      'İlaç öyküsü, uzamış PR aralığını hastanın bağlamında yorumlamaya yardım eder.',
      'The medication history helps put a prolonged PR interval into context.',
    ),
  ),
  'mobitz1' => _case(
    t(
      'Şeritte PR aralığı kademeli uzuyor ve bir QRS düşüyor. Hangi bilgi, ritim ile belirtiler arasındaki bağı anlamana yardım eder?',
      'The PR intervals lengthen progressively and a QRS drops. What helps you connect the rhythm with the symptoms?',
    ),
    t(
      'Baş dönmesi gibi belirtilerin olayla aynı zamanda olup olmadığını',
      'Whether symptoms such as dizziness coincide with the event',
    ),
    t(
      'Yalnızca şeridin ortalama kalp hızını',
      'Only the average heart rate on the strip',
    ),
    t(
      'Ritmin hastayı etkileyip etkilemediğini anlamak için belirtilerin zamanını şeritle karşılaştır.',
      'Compare the timing of symptoms with the strip to assess whether the rhythm affects the patient.',
    ),
  ),
  'mobitz2' => _case(
    t(
      'Şeritte bazı P dalgalarını QRS izlemiyor. İletim bozukluğunu ekibe aktarırken hangi ayrıntı önemlidir?',
      'Some P waves are not followed by a QRS. What detail matters when reporting the conduction pattern to the team?',
    ),
    t(
      'İletilen atımlardaki PR aralıklarının benzer kalıp kalmadığı',
      'Whether the PR intervals of conducted beats remain similar',
    ),
    t(
      'Sadece düşen kompleksin şerit üzerindeki yeri',
      'Only where the dropped complex sits on the page',
    ),
    t(
      'İletilen atımların PR aralıkları örüntüyü tanımaya yardım eder. Bulguyu hastanın durumuyla birlikte aktar.',
      'The PR intervals of conducted beats help identify the pattern. Report the finding alongside the patient’s condition.',
    ),
  ),
  'paced' => _case(
    t(
      'Kalp pili işaretini bir QRS izliyor. Dolaşım yanıtını doğrulamak için neye bakarsın?',
      'A pacing spike is followed by a QRS. What do you check to verify a circulatory response?',
    ),
    t(
      'Hissedilen nabza ve dolaşım bulgularına',
      'A palpable pulse and signs of perfusion',
    ),
    t(
      'Yalnızca kalp pili işaretinin görünmesine',
      'Only whether a pacing spike is visible',
    ),
    t(
      'Şeritteki elektriksel yanıtı klinik dolaşım bulgularıyla karşılaştır.',
      'Correlate the electrical response on the strip with clinical signs of perfusion.',
    ),
  ),
  _ => null,
};

Scenario _case(
  String prompt,
  String right,
  String alternative,
  String explanation,
) => Scenario(prompt, [right, alternative], explanation);
