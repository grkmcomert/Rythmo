import 'l10n.dart';
import 'rhythms.dart';

/// Fictional assessment cases for lessons that do not have a management scenario.
/// Options focus on observations already covered in the rhythm's field note.
Scenario? rhythmLessonCase(String id) => switch (id) {
  'nsr' => _case(
    t(
      'Monitörde düzenli sinüs ritmi görülüyor. Kalbin kan pompaladığını doğrulamak için neyi değerlendirirsin?',
      'The monitor shows regular sinus rhythm. What else do you verify when assessing circulation?',
    ),
    t(
      'Hastanın nabzını ve dolaşım bulgularını',
      'The patient’s pulse and clinical condition',
    ),
    t(
      'Monitördeki R-R aralıklarını',
      'Only the rate shown on the monitor',
    ),
    t(
      'Şerit elektriksel aktiviteyi gösterir. Nabzı ve hastanın durumunu ayrıca değerlendir.',
      'The strip shows electrical activity. Assess the pulse and the patient separately.',
    ),
  ),
  'sinTachy' => _case(
    t(
      'Dinlenirken hızı 120/dk olan bir hastanın ateşi düştükçe hızı da 85/dk’ya iniyor. P dalgalarının biçimi aynı. Bu değişimi ne açıklayabilir?',
      'A patient with a fever has sinus tachycardia. What do you prioritise when looking for the cause?',
    ),
    t(
      'Ateşin sinüs düğümünü hızlandırmış olması',
      'Assessing fever and other possible triggers',
    ),
    t(
      'Atımların artık karıncıklardan başlaması',
      'Interpreting the rate in isolation',
    ),
    t(
      'Ateş düştükçe hızın kademeli olarak azalması ve P’lerin aynı kalması, sinüs düğümünün vücudun değişen ihtiyacına yanıt verdiğini düşündürür.',
      'Sinus tachycardia may be a response to an underlying condition. Interpret the rate in context.',
    ),
  ),
  'sinArr' => _case(
    t(
      'R-R aralıkları döngüsel olarak uzayıp kısalıyor. Solunumsal sinüs aritmisini hangi bulgu destekler?',
      'A patient feels well and the beat intervals repeatedly lengthen and shorten. What relationship do you check?',
    ),
    t(
      'R-R aralıklarının nefes alırken kısalması',
      'Whether the intervals vary with breathing',
    ),
    t(
      'R-R aralıklarının solunumdan bağımsız değişmesi',
      'Whether the PR interval lengthens on every beat',
    ),
    t(
      'Solunumla uyumlu değişim, solunumsal sinüs aritmisini destekler.',
      'Variation that follows breathing supports respiratory sinus arrhythmia.',
    ),
  ),
  'pac' => _case(
    t(
      'EKG’de tek tük atriyal erken atımlar var. Olası bir tetikleyiciyi belirlemek için hangi bilgiyi sorarsın?',
      'A patient feels an occasional early beat. Which part of the history helps you look for a trigger?',
    ),
    t(
      'Belirtilerin kafein veya uykusuzlukla ilişkisi',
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
      'Aynı derivasyonda üç farklı P dalgası biçimi görülüyor. Gezici atriyal ritim ile multifokal atriyal taşikardiyi ayırt etmek için hangi ölçüm gerekir?',
      'P-wave shapes vary on a patient’s strip. What do you check to distinguish a wandering atrial pacemaker from multifocal atrial tachycardia?',
    ),
    t('Ventrikül hızı', 'The ventricular rate'),
    t(
      'QRS genliği',
      'The height of a single QRS complex',
    ),
    t(
      'Her iki ritimde de P dalgasının biçimi değişebilir. Hızın 100/dk’nın üzerinde olması multifokal atriyal taşikardiyi destekler.',
      'P-wave shape can vary in both rhythms. Rate helps tell them apart.',
    ),
  ),
  'mat' => _case(
    t(
      'Düzensiz taşikardisi ve nefes darlığı olan hastada hipoksiyi araştırmak için neyi değerlendirirsin?',
      'A patient with an irregular tachycardia is short of breath. What do you assess alongside the monitor finding?',
    ),
    t('Solunumunu ve oksijenlenmesini', 'Breathing and oxygenation'),
    t('EKG’deki PR aralığını', 'Only the rate on the ECG'),
    t(
      'Solunum durumu neden araştırmasına yön verir. Ritmi hastanın bulgularıyla birlikte değerlendir.',
      'Respiratory findings help guide the search for a cause. Interpret the rhythm alongside the patient’s findings.',
    ),
  ),
  'at' => _case(
    t(
      'Düzenli atriyal taşikardinin başladığı anı gösteren EKG kaydı hangi özelliği değerlendirmeye yarar?',
      'A patient with palpitations has regular atrial tachycardia. What might a recording of the onset show?',
    ),
    t(
      'Kalp hızının aniden mi, kademeli mi arttığını',
      'Whether the rate increased abruptly or gradually',
    ),
    t('Kan basıncının ne kadar düştüğünü', 'The patient’s blood pressure'),
    t(
      'Ritmin nasıl başladığı ayırıcı bir ipucudur. Hastanın durumunu ayrıca değerlendir.',
      'The pattern of onset is a useful clue. Assess the patient’s condition separately.',
    ),
  ),
  'flutter' => _case(
    t(
      'Hız 150/dk, ritim düzenli ve QRS dar. Hangi bulgu 2:1 iletimli atriyal flutterı destekler?',
      'A patient has a narrow, regular tachycardia near 150 bpm. What finding would you look for on the strip to assess for atrial flutter?',
    ),
    t(
      'QRS kompleksleri arasında testere dişi biçiminde dalgalar',
      'Repeating atrial waves between QRS complexes',
    ),
    t(
      'Her QRS’den önce tek bir normal sinüs P dalgası',
      'Random variation in R-R intervals',
    ),
    t(
      'İki atriyal dalgadan biri QRS içinde saklanabilir. Hız tek başına tanı koydurmaz.',
      'One of two atrial waves can be hidden in the QRS. Rate alone does not establish the rhythm.',
    ),
  ),
  'junctional' => _case(
    t(
      'Yavaş bir kavşak ritmi görüyorsun. Bu bulgunun hastayı etkileyip etkilemediğini anlamak için neye bakarsın?',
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
      'Kavşak kaynaklı erken atımları olan hastada hangi bilgi doğrudan hasta öyküsünden elde edilir?',
      'A patient with palpitations has occasional premature junctional beats. What would you investigate in the history?',
    ),
    t(
      'Belirtilerin zamanı ve olası tetikleyiciler',
      'When the symptoms occur and possible triggers',
    ),
    t(
      'Erken atımdaki P dalgasının konumu',
      'Whether there is always a normal P wave before the early beat',
    ),
    t(
      'Belirtiler ve tetikleyiciler hastanın öyküsünden öğrenilir. P dalgası ise şeritte değerlendirilir.',
      'The history can reveal symptoms and triggers. Assess the P wave on the strip.',
    ),
  ),
  'accJunc' => _case(
    t(
      'Hızlanmış kavşak ritmi saptanan hastada hangi bilgi olası bir ilaç etkisini düşündürür?',
      'You notice an accelerated junctional rhythm. The team reviews the medication list. Which detail is useful?',
    ),
    t(
      'Hastanın digoksin kullanması',
      'Whether the patient takes digoxin',
    ),
    t('İlaçların aynı saatte alınması', 'The total number of medicines listed'),
    t(
      'İlaç öyküsü altta yatan bir neden için ipucu verebilir. Şerit tek başına bir ilaç etkisini doğrulamaz.',
      'The medication history can point to an underlying cause. The strip alone cannot confirm a drug effect.',
    ),
  ),
  'pvc' => _case(
    t(
      'Göğüs ağrısı olan bir hastada erken ve geniş QRS kompleksleri görülüyor. Hangi bilgi erken atımların dağılımını tanımlar?',
      'A patient with chest pain has early wide complexes. How do you describe their pattern to the team?',
    ),
    t(
      'Erken atımların tek tek mi, art arda mı geldiği',
      'Whether the early complexes occur alone or in runs',
    ),
    t(
      'En geniş QRS kompleksinin süresi',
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
      'Monitördeki değeri ölçülen nabız olarak kaydederim',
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
      'Monitördeki R-R aralıklarını',
      'Only the rate shown on the monitor',
    ),
    t(
      'Erken komplekslerin hepsi elle hissedilen bir nabız oluşturmayabilir.',
      'Not every early complex produces a palpable pulse.',
    ),
  ),
  'nsvt' => _case(
    t(
      'Geniş QRS’li kısa bir taşikardi atağı kendiliğinden sonlandı. Atağın hastayı nasıl etkilediğini aktarmak için hangi bilgiyi verirsin?',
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
      'Monitörde yavaş, geniş QRS’li bir ritim var. Kalp durması ile nabızlı bradikardiyi hangi bulgu ayırt eder?',
      'The monitor shows a slow wide-complex rhythm. Which finding helps determine the next step in the field pathway?',
    ),
    t('Hastada nabız olup olmadığı', 'Whether the patient has a pulse'),
    t(
      'QRS komplekslerinin düzenli olup olmadığı',
      'Only whether the complexes look regular',
    ),
    t(
      'Aynı monitör görünümü hastanın dolaşım durumunu tek başına belirlemez.',
      'The monitor pattern alone does not establish the patient’s circulation status.',
    ),
  ),
  'av1' => _case(
    t(
      'Yakınması olmayan bir hastada PR aralığı uzamış. İlaç öyküsünde özellikle neyi araştırırsın?',
      'A patient reporting no symptoms has a prolonged PR interval. What do you ask about their medication history?',
    ),
    t(
      'İletimi yavaşlatabilecek ilaçları',
      'Medicines that can slow conduction',
    ),
    t(
      'Günde kaç tablet aldığını',
      'Only the daily pill count, without the medicine names',
    ),
    t(
      'AV iletimini yavaşlatan ilaçlar PR aralığını uzatabilir.',
      'The medication history helps put a prolonged PR interval into context.',
    ),
  ),
  'mobitz1' => _case(
    t(
      'PR aralığı giderek uzuyor ve ardından bir P dalgasını QRS izlemiyor. Baş dönmesinin bu olayla ilişkisini nasıl değerlendirirsin?',
      'The PR intervals lengthen progressively and a QRS drops. What helps you connect the rhythm with the symptoms?',
    ),
    t(
      'Baş dönmesinin zamanını EKG kaydıyla karşılaştırırım',
      'Whether symptoms such as dizziness coincide with the event',
    ),
    t(
      'Yalnızca ortalama kalp hızını hesaplarım',
      'Only the average heart rate on the strip',
    ),
    t(
      'Ritmin hastayı etkileyip etkilemediğini anlamak için belirtilerin zamanını şeritle karşılaştır.',
      'Compare the timing of symptoms with the strip to assess whether the rhythm affects the patient.',
    ),
  ),
  'mobitz2' => _case(
    t(
      'Bazı P dalgalarını QRS izlemiyor. Mobitz I ile Mobitz II ayrımında hangi özellik önemlidir?',
      'Some P waves are not followed by a QRS. What detail matters when reporting the conduction pattern to the team?',
    ),
    t(
      'İletilen atımlarda PR aralığının nasıl değiştiği',
      'Whether the PR intervals of conducted beats remain similar',
    ),
    t(
      'İletilmeyen P’den sonra gelen tek bir QRS’nin genişliği',
      'Only where the dropped complex sits on the page',
    ),
    t(
      'Önce iletilmeyen P’yi bul. Öncesindeki PR süreleri giderek uzuyorsa Mobitz I, aynı kalıyorsa Mobitz II akla gelir. Tek bir QRS’nin genişliği bu ayrımı yapmaya yetmez.',
      'The PR intervals of conducted beats help identify the pattern. Report the finding alongside the patient’s condition.',
    ),
  ),
  'paced' => _case(
    t(
      'Pil uyarı çizgisinden sonra bir QRS görülüyor. Mekanik yanıtı nasıl doğrularsın?',
      'A pacing spike is followed by a QRS. What do you check to verify a circulatory response?',
    ),
    t(
      'Nabzı ve dolaşım bulgularını kontrol ederim',
      'A palpable pulse and signs of perfusion',
    ),
    t(
      'Yalnızca pil uyarı çizgilerini sayarım',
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
