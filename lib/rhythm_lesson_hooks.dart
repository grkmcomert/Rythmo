import 'l10n.dart';
import 'lesson_translations.dart';

/// Opening prompts point to a finding already explained in the lesson.
String rhythmLessonHook(String id) => switch (id) {
  'sinPause' => t(
    'Düzenli sinüs atımları arasında bir duraklama var. Hangi aralıkta P dalgası ve QRS kompleksi görülmüyor?',
    'The beats march along, then the line goes quiet for a while. Can you find the gap?',
  ),
  'wap' => t(
    'Üç atımı yan yana düşün. P dalgalarının şekli aynı mı?',
    'Picture three beats side by side. Are their P waves the same shape?',
  ),
  'at' => t(
    'Ritim hızlanıyor. Bir P dalgasını bulup şeklini incele.',
    'The strip speeds up. Find a P wave and look at its shape.',
  ),
  'pjc' => t(
    'Bir atım beklediğinden erken geliyor. Hemen önünde P dalgası görüyor musun?',
    'A beat comes earlier than expected. Can you see a P wave just before it?',
  ),
  'accJunc' => t(
    'Bu ritmin hızını kavşak kaçış ritminin tipik hızıyla karşılaştır.',
    'Imagine you have spotted a junctional rhythm. Does its rate fit the usual escape rate?',
  ),
  'trigeminy' => t(
    'Her erken atımdan önce kaç normal atım görüyorsun? Birkaç kez say.',
    'How many normal beats come before each early beat? Count a few times.',
  ),
  'nsvt' => t(
    'Hızlı atımlar bir grup oluşturuyor. Şeritte başladıkları ve bittikleri yeri ara.',
    'A group of fast beats appears. Look for where it begins and ends.',
  ),
  'aivr' => t(
    'Önce QRS genişliğini değerlendir. Ardından ritmin hızını hesapla.',
    'Pick out a wide complex, then check the rate. Use those two clues together.',
  ),
  'polyVT' => t(
    'Art arda gelen iki QRS kompleksini karşılaştır. Ana sapmaları aynı yönde mi?',
    'Choose two complexes on this fast strip. Do they point in the same direction?',
  ),
  'agonal' => t(
    'Şeritteki seyrek kompleksleri bul. Hastanın nabzı hakkında neyi ayrıca bilmen gerekir?',
    'Find the sparse complexes. What do you still need to know about the patient’s pulse?',
  ),
  'av2to1' => t(
    'Ardından QRS gelen bir P dalgası bul. Bir sonraki P dalgasını da QRS izliyor mu?',
    'Find a conducted P wave, then follow the next P wave.',
  ),
  'nsr' => t(
    'Bir atımı baştan sona izle. Sivri QRS’den önce küçük P dalgasını bul.',
    'Follow one beat from start to finish. Find the small P wave before the sharp QRS.',
  ),
  'sinBrady' => t(
    'Ardışık iki R dalgasını bul. İki tepe arasında kaç büyük kare var?',
    'Choose two beats spaced far apart. Where would you start measuring?',
  ),
  'sinTachy' => t(
    'Atımlar birbirine yakın. Hızın yanında P dalgalarının yerini de kontrol et.',
    'The beats are close together. Check where the P waves sit as well as how fast the beats come.',
  ),
  'sinArr' => t(
    'Bir kısa aralıkla bir uzun aralık bul. Aralıkların nasıl değiştiğini izle.',
    'Find a short gap and a long gap. Watch how those intervals change.',
  ),
  'pac' => t(
    'Erken gelen atımdan hemen önceki dalgayı, komşu atımlardakiyle karşılaştır.',
    'Compare the wave just before the early beat with the waves before nearby beats.',
  ),
  'mat' => t(
    'Hız ve düzensizlik ilk bakışta dikkat çekiyor. P dalgaları sana ne söylüyor?',
    'The fast, uneven spacing catches your eye. What do the P waves tell you?',
  ),
  'af' => t(
    'Ardışık üç R-R aralığını karşılaştır. Aynı örüntüyü yakalayabiliyor musun?',
    'Compare three consecutive R-R intervals. Can you find a repeating pattern?',
  ),
  'flutter' => t(
    'İki QRS arasındaki taban çizgisini incele. Tekrarlayan küçük dalgaları ara.',
    'Look closely between two complexes. Search for small, repeating waves.',
  ),
  'svt' => t(
    'Düzenli ve hızlı atımlar görüyorsun. QRS genişliğine ve P dalgasına bak.',
    'You see fast, evenly spaced beats. Check the QRS width and look for a P wave.',
  ),
  'junctional' => t(
    'Dar bir QRS bul. P dalgası önünde mi, arkasında mı, yoksa görünmüyor mu?',
    'Find a narrow QRS. Is a P wave before it, after it or out of sight?',
  ),
  'pvc' => t(
    'Beklenenden erken gelen kompleksi bul ve genişliğini komşusuyla kıyasla.',
    'Find the complex that comes early and compare its width with its neighbour.',
  ),
  'bigeminy' => t(
    'Her normal atımdan sonra gelen kompleksi izle. Bu düzen kaç atımda bir tekrarlanıyor?',
    'Watch what follows each normal beat. How many beats does the pattern take to repeat?',
  ),
  'idio' => t(
    'Atımlar arasındaki uzun boşluğu bul. Sonra tek bir kompleksin genişliğine bak.',
    'Find the long gap between beats. Then check the width of a single complex.',
  ),
  'vt' => t(
    'Hızlı atımların genişliğini ve birbirine benzerliğini ayrı ayrı kontrol et.',
    'Check the width of the fast beats, then compare their shapes.',
  ),
  'torsades' => t(
    'Komplekslerin büyüyüp küçüldüğü yeri bul. Şerit boyunca yönlerini izle.',
    'Find where the complexes grow and shrink. Follow their direction along the strip.',
  ),
  'vf' => t(
    'Çizgi hareketli. Tekrarlayan düzenli bir QRS seçebiliyor musun?',
    'The line is moving. Can you pick out a regular, recurring QRS complex?',
  ),
  'asystole' => t(
    'Şeritte düzenli kompleks bulmak zor. Saha bölümünde bu görüntüyü nasıl doğruladığını göreceksin.',
    'Regular complexes are hard to find. The field section covers how to verify this pattern.',
  ),
  'pea' => t(
    'Monitörde düzenli elektriksel aktivite var. Bir sonraki ipucunu hastada ara.',
    'The monitor shows organised electrical activity. Look to the patient for the next clue.',
  ),
  'av1' => t(
    'Bir P’nin başlangıcını ve QRS’nin başlangıcını bul. Aralarındaki mesafeyi incele.',
    'Find the start of a P wave and the start of its QRS. Look at the distance between them.',
  ),
  'mobitz1' => t(
    'Ardışık PR aralıklarını karşılaştır. Süreleri aynı mı?',
    'Compare consecutive PR intervals. Are they all the same length?',
  ),
  'mobitz2' => t(
    'QRS’si olmayan bir P dalgası bul. Öncesindeki PR aralıklarını karşılaştır.',
    'Find a P wave without a QRS. Compare the PR intervals before it.',
  ),
  'av3' => t(
    'P dalgalarının ve QRS’lerin sırasını ayrı ayrı takip et. Birbirlerine uyuyorlar mı?',
    'Track the P waves and the complexes separately. Do they line up with each other?',
  ),
  'paced' => t(
    'Bir atımın hemen öncesine yakından bak. İnce, dik bir işaret görüyor musun?',
    'Look just before a beat. Can you see a thin, vertical mark?',
  ),
  _ => t(
    'Şeride bak ve ilk fark ettiğin bulguyu belirle.',
    'Study the strip and pick out the first finding you notice.',
  ),
};


// İki kaydı karşılaştırırken öğrencinin şeritte görebileceği bir fark sor.
const trComparisonPrompts = {
  'nsr': 'İki ritimde de P’ler birbirine benziyor. Hangi şeritte iki R tepesi arasında yaklaşık dört büyük kare var?',
  'sinBrady': 'İki ritim de yavaş. Hangisinde her QRS’den hemen önce yukarı bakan bir P var?',
  'sinTachy': 'İki şeritte de atımlar sık. Hangisinde her QRS’nin önünde küçük, yukarı bakan bir P seçebiliyorsun?',
  'sinArr': 'İki şeritte de aralıklar değişiyor. Hangisinde R tepeleri yavaş yavaş yaklaşıp uzaklaşıyor ve P’ler aynı kalıyor?',
  'sinPause': 'Bir sonraki atımın geleceği yeri tahmin et. Hangi şeritte o sırada hem P hem de QRS eksik?',
  'pac': 'Erken atımı bul. Hangi şeritte alıştığından farklı bir P’yi dar bir QRS izliyor?',
  'mat': 'İki ritim de düzensiz. Hangisinde farklı şekillerde de olsa P dalgalarını tek tek bulabiliyorsun?',
  'wap': 'Her iki kayıtta da P’lerin şekli değişiyor. Altı saniyede ondan az QRS saydığın şerit hangisi?',
  'at': 'İlk birkaç atıma bak. Hangi şeritte R aralıkları giderek kısalıyor ve QRS’lerin önünde ters P’ler var?',
  'af': 'QRS’lerin arasına bak. Hangisinde küçük dalgalar belli bir sıra izlemiyor ve R aralıkları da düzensiz?',
  'flutter': 'İki QRS’nin arasındaki çizgiyi izle. Hangisinde eşit aralıklarla tekrarlayan küçük dişler görüyorsun?',
  'svt': 'İki hızlı ritmi karşılaştır. Hangisinde QRS’ler düzenli ama hemen önlerinde ayrı bir P seçilmiyor?',
  'junctional': 'Dar QRS’nin iki yanına bak. Hangisinde QRS’nin hemen arkasında aşağı yönlü küçük bir P var?',
  'pjc': 'Yalnızca erken gelen atıma bak. Hangisinde önce dar QRS, hemen ardından ters P geliyor?',
  'accJunc': 'İki kayıtta da uyarı kavşaktan çıkıyor. Hangisinde iki R tepesi arasına beşten az büyük kare sığıyor?',
  'pvc': 'Erken atımı komşularıyla karşılaştır. Hangisinde erken gelen QRS daha geniş ve önünde ona ait bir P yok?',
  'bigeminy': 'İki kayıtta da geniş bir erken atım var. Hangisinde her dar QRS’den sonra bir tane geliyor?',
  'trigeminy': 'İki geniş QRS seç. Hangi şeritte ardışık iki geniş QRS’nin arasına iki dar QRS giriyor?',
  'idio': 'İki kayıt da yavaş. Hangisinde QRS’lerin kendisi de geniş, araları da yaklaşık on büyük kare?',
  'aivr': 'İki şeritte de QRS geniş. Hangisinde R aralıkları yaklaşık dört büyük kare, yani hız 75/dk civarında?',
  'vt': 'Her iki ritim de hızlı. Hangisinde art arda gelen benzer QRS’lerin her biri en az üç küçük kare sürüyor?',
  'nsvt': 'Hızlı ve geniş atımları takip et. Hangi kayıtta dizinin hem başlangıcını hem de dar atımlara dönüşü görebiliyorsun?',
  'torsades': 'Hangi kayıtta geniş komplekslerin boyu sırayla artıp azalıyor ve çizgi kendi etrafında dönüyor gibi görünüyor?',
  'polyVT': 'İki atakta da QRS biçimi değişiyor. Atak öncesi kaydı da hesaba katınca hangisinde uzun QT’ye bağlı bir ritim daha az olası?',
  'vf': 'Hangi şeritte çizgi sürekli hareket ettiği hâlde sayabileceğin ayrı QRS’ler bulamıyorsun?',
  'asystole': 'İki şeritte de QRS seçilmiyor. Hangi kayıtta çizgi neredeyse düz?',
  'pea': 'İki hastanın da monitöründe düzenli QRS’ler var. Nabız bilgisine göre hangisinde nabızsız elektriksel aktivite var?',
  'agonal': 'Her iki şeritte de atımlar seyrek. Hangisinde geniş komplekslerin hem biçimi hem de aralarındaki süre değişiyor?',
  'av1': 'Şeridin başından sonuna kadar her P’yi izle. Hangisinde PR uzun olsa da hiçbir P yanıtsız kalmıyor?',
  'mobitz1': 'QRS’nin eksik olduğu yere gelmeden önceki üç atıma bak. Hangisinde PR giderek uzuyor?',
  'mobitz2': 'QRS gelmeyen P’yi bul. Hangi şeritte bu P’nin öncesindeki ve sonrasındaki iletilen atımlarda PR aynı?',
  'av2to1': 'P dalgalarını sırayla say. Hangi şeritte her iki P’den yalnızca birini QRS izliyor?',
  'av3': 'P’leri ve QRS’leri ayrı ayrı takip et. Hangisinde ikisi de düzenli ama aralarında sabit bir eşleşme yok?',
  'paced': 'İki şeritte de QRS geniş. Hangisinde her QRS’nin hemen önünde ince, dik bir uyarı çizgisi var?',
};

// Seed 2 ile üretilen altı saniyelik ders kesitleri.
const trSixSecondQrs = {
  'af': 9, 'sinArr': 7, 'wap': 7, 'sinPause': 5, 'mat': 12,
  'pac': 8, 'pjc': 7, 'pvc': 7, 'bigeminy': 9, 'trigeminy': 7,
};

// Ölçümler 2 numaralı örneğe ait. İkinci bir kesitte sayım değişebilir.
List<String> trStripSteps(String id) {
  final count = trSixSecondQrs[id];
  return [
    if (count != null)
      lessonText('Altı saniyede {0} QRS var. Bir dakikaya böyle on kesit sığar. Ortalama hız yaklaşık {0} × 10 = {1} atım/dk.', [count, count * 10])
    else switch (id) {
      'nsr' || 'aivr' => lessonText('Bir R tepesinden sonrakine dört büyük kare say. 300 ÷ 4 = 75 atım/dk.'),
      'sinBrady' => lessonText('İki tepe arasında yedi büyük kare var. 300 ÷ 7 yaklaşık 43 eder. Bu hız 60/dk’nın altında.'),
      'sinTachy' => lessonText('İki R arasına üç büyük kare bile sığmıyor. Üç kare olsaydı hız 100/dk olurdu. Burada yaklaşık 130/dk.'),
      'at' => lessonText('İlk iki R arasında üç büyük kareden az yer var. Hız başta bile 100/dk’nın üzerinde. Sonraki aralıklar daha da kısa.'),
      'flutter' => lessonText('Küçük dişleri sayarsan kulakçık hızını bulursun. Karıncık hızı için iki R arasındaki dört büyük kareyi kullan. 300 ÷ 4 = 75 atım/dk.'),
      'junctional' => lessonText('İki R tepesi arasında altı buçuk büyük kare var. 300 ÷ 6,5 yaklaşık 46 eder. Hız 60/dk’nın altında.'),
      'accJunc' => lessonText('R aralığı dört büyük kareden biraz kısa. Hız da 75/dk’nın biraz üzerinde, yaklaşık 79/dk.'),
      'idio' => lessonText('Ardışık iki geniş kompleksin tepeleri arasında yaklaşık on büyük kare var. 300 ÷ 10 = 30 atım/dk.'),
      'nsvt' => lessonText('Sadece hızlı bölüme bak. Geniş atımların arasına iki büyük kare bile sığmıyor. Bu bölümde hız 150/dk’nın üzerinde.'),
      'vf' || 'asystole' => lessonText('Sayabileceğin ayrı QRS’ler yok. Bu yüzden karıncık hızını hesaplayamazsın.'),
      'pea' => lessonText('İki R arası beş büyük kareden biraz uzun. Elektriksel hız 60/dk’nın hemen altında. Hastadan nabız alınamıyor.'),
      'agonal' => lessonText('Sekiz saniyede üç kompleks var. Saniyede bir atım olsaydı sekiz tane görürdün. Hız 60/dk’nın çok altında.'),
      'av1' || 'paced' => lessonText('Ardışık QRS’lerin arası dört büyük kareden biraz fazla. Hız 75/dk’nın biraz altında, yaklaşık 70/dk.'),
      'av2to1' => lessonText('İki P arasında yaklaşık üç buçuk, iki QRS arasında yedi büyük kare var. Karıncık hızı kulakçık hızının yarısı.'),
      'av3' => lessonText('Aynı sürede QRS’den daha çok P görüyorsun. Kulakçıklar karıncıklardan daha hızlı uyarılıyor.'),
      'mobitz1' || 'mobitz2' => lessonText('P’leri ve QRS’leri ayrı say. Bazı P’leri QRS izlemediği için karıncık hızı kulakçık hızından düşük.'),
      'svt' || 'vt' || 'polyVT' || 'torsades' => lessonText('Art arda birkaç atıma bak. Aralara üç büyük kareden az sığıyor. Kesin bir sayı vermeden de hızın 100/dk’yı aştığını söyleyebilirsin.'),
      _ => throw ArgumentError.value(id),
    },
    switch (id) {
      'sinArr' => lessonText('R aralıkları birkaç atım boyunca uzayıp kısalıyor. Kısa ve uzun aralıklar arasında yumuşak bir geçiş var.'),
      'sinPause' => lessonText('İlk dört QRS düzenli geliyor. Beşinciyi beklediğin yerde uzun bir boşluk var. Şeridin tamamını izleyince bu farkı görüyorsun.'),
      'pac' || 'pjc' => lessonText('İlk iki R arasındaki mesafeyi ölç. İkinci R’den başlayarak aynı mesafe kadar ilerle. Üçüncü R beklediğin noktadan önce geliyor.'),
      'wap' => lessonText('İlk iki R arasındaki mesafeyi şeridin ortasındaki aralıklarla karşılaştır. Fark küçük ama aralıklar eşit değil.'),
      'mat' || 'af' => lessonText('Kısa bir R aralığından sonra hep uzun bir aralık mı geliyor? Hayır. Aralıklar değişiyor ve belirli bir sıra tekrarlanmıyor.'),
      'at' => lessonText('İlk R aralığıyla sonuncuyu karşılaştır. Aralıklar giderek kısalıyor, sonra birbirine yaklaşıyor.'),
      'flutter' => lessonText('Bu kayıtta her dört kulakçık uyarısından biri iletiliyor. Oran sabit kaldığı için QRS’ler düzenli geliyor.'),
      'pvc' => lessonText('İlk üç atımın arası eşit. Dördüncüsü erken geliyor, ardından daha uzun bir boşluk var.'),
      'bigeminy' => lessonText('Kısa aralık, uzun aralık, yine kısa aralık… Aralıklar eşit olmasa da aynı ikili tekrarlanıyor.'),
      'trigeminy' => lessonText('Dar atımdan diğer dar atıma geç. Sonra erken gelen geniş atımı ve onu izleyen uzun aralığı bul. Bu sıra tekrarlanıyor.'),
      'nsvt' => lessonText('Şeridin ortasında aralıklar birden kısalıyor. Hızlı dizi bitince yeniden açılıyor. Tek başına dizinin içine bakarsan bu değişimi kaçırırsın.'),
      'polyVT' => lessonText('Bir kompleksin tepesinden diğerine bak. Hem aralıklar hem de komplekslerin yönü değişiyor.'),
      'torsades' => lessonText('Dalgaların çizgiden ne kadar uzaklaştığına, yani genliğine bak. Genlik önce artıyor, sonra azalıyor. Bu döngü tekrarlanıyor.'),
      'vf' => lessonText('Çıkıntıların boyu ve aralarındaki süre sürekli değişiyor. İki R tepesi seçemediğin için R aralığı da ölçemezsin.'),
      'asystole' => lessonText('Çizgi neredeyse düz. Küçük oynamalar tek tek atım sayılmaz. Ölçülebilecek bir R aralığı yok.'),
      'agonal' => lessonText('Üç geniş kompleksin biçimi birbirinden farklı. Aralarındaki uzun boşluklar da eşit değil.'),
      'mobitz1' || 'mobitz2' => lessonText('P’ler düzenli geliyor. QRS’leri izlediğinde ise gruplar arasında uzun bir boşluk görüyorsun.'),
      'av3' => lessonText('Yalnız P’lere bakınca düzenli bir sıra, yalnız QRS’lere bakınca daha yavaş ikinci bir düzen görüyorsun.'),
      _ => lessonText('İlk iki QRS arasındaki mesafeyi sonraki çiftlerle karşılaştır. Aralıklar yaklaşık eşit, ritim düzenli.'),
    },
    switch (id) {
      'mat' || 'wap' => lessonText('Aynı kayıtta yukarı bakan, basık ve ters P’leri ara. En az üç farklı biçim görmen, uyarının farklı yerlerden çıktığını düşündürür.'),
      'pac' => lessonText('Üçüncü QRS’nin hemen soluna bak. İlk iki P yukarı bakarken bu P ters ve beklediğinden erken geliyor.'),
      'at' || 'accJunc' => lessonText('QRS’nin hemen önündeki küçük çukur ters bir P. Sonraki atımlarda da aynı yerde ve aynı yönde.'),
      'junctional' || 'pjc' => lessonText('Dar QRS’nin hemen sağına bak. Aşağı yönlü küçük P, o atımda kulakçıkların karıncıklardan sonra uyarıldığını gösteriyor.'),
      'flutter' => lessonText('QRS’ler arasında düzenli küçük dişler var. Bunlar flutter dalgaları. Tek tek P dalgaları seçilmiyor.'),
      'af' => lessonText('QRS’lerin solunda aynı biçimde tekrarlayan bir P bulamıyorsun. Taban çizgisindeki küçük titreşimleri P diye sayma.'),
      'svt' => lessonText('QRS’nin hemen önünde ayrı bir P seçilmiyor. Kulakçıklar ve karıncıklar birbirine çok yakın zamanlarda uyarıldığında P gizlenebilir.'),
      'pvc' || 'bigeminy' || 'trigeminy' => lessonText('Dar QRS’nin önünde küçük bir P var. Erken gelen geniş QRS’nin önünde ona ait bir P seçilmiyor.'),
      'nsvt' => lessonText('İlk üç dar atımın önünde P var. Hızlı, geniş atımların önünde ise ayrı bir P seçemiyorsun.'),
      'paced' => lessonText('Geniş QRS’nin önündeki ince, dik çizgi pilin uyarısı. Bu örnekte ayrı bir P seçilmiyor.'),
      'av3' => lessonText('P’ler bazen QRS’nin önüne, bazen arkasına denk geliyor. İki sıra birbirinden bağımsız ilerliyor.'),
      'mobitz1' || 'mobitz2' || 'av2to1' => lessonText('Uzun aralıkta da P var. Kulakçık uyarılmış ama o P’yi bir QRS izlememiş. Uyarıların yalnızca bir kısmı karıncıklara geçiyor.'),
      'nsr' || 'sinBrady' || 'sinTachy' || 'sinArr' || 'sinPause' || 'av1' || 'pea' =>
        lessonText('Her QRS’nin solunda yukarı yönlü küçük bir P var. Birkaç atımı karşılaştırdığında P’lerin birbirine benzediğini görebilirsin.'),
      _ => lessonText('Bu kayıtta ayırt edebildiğin ayrı bir P dalgası yok. Buradan kulakçıkların hiç uyarılmadığı sonucunu çıkaramazsın.'),
    },
    switch (id) {
      'av1' => lessonText('P’nin başından QRS’nin başına kadar beşten fazla küçük kare sayıyorsun. PR her atımda 0,20 saniyeden uzun.'),
      'mobitz1' => lessonText('İlk üç P’nin her birinden sonraki QRS’ye kadar say. PR giderek uzuyor. Dördüncü P’yi QRS izlemiyor. Sonraki PR yeniden kısa.'),
      'mobitz2' => lessonText('QRS gelmeyen P’nin öncesine ve sonrasına bak. İletilen atımlarda PR aynı. Arada giderek uzayan bir süre yok.'),
      'av2to1' => lessonText('QRS gelen atımlarda PR aynı. Ancak yan yana iki P birden iletilmediği için başka bir iletim oranında PR’nin nasıl değişeceğini bilemezsin.'),
      'av3' => lessonText('P ile en yakın QRS arasındaki mesafe değişiyor. Aralarında sabit bir iletim ilişkisi yok, bu yüzden tek bir PR değeri veremezsin.'),
      'mat' || 'wap' => lessonText('Her P’nin başından kendi QRS’sinin başına kadar ölç. P’lerin şekliyle birlikte PR süresi de değişiyor.'),
      'accJunc' => lessonText('Ters P’nin başından QRS’nin başına üç küçük kare bile sığmıyor. PR 0,12 saniyeden kısa.'),
      'junctional' || 'pjc' => lessonText('Ters P bu atımda QRS’den sonra geliyor. P’den geriye doğru ölçtüğün süre PR aralığı olmaz.'),
      'nsr' => lessonText('P’nin başından QRS’nin başına yaklaşık dört küçük kare var. 4 × 0,04 = 0,16 saniye. PR normal aralıkta.'),
      'sinBrady' || 'sinTachy' || 'sinArr' || 'sinPause' || 'pac' || 'at' || 'pea' =>
        lessonText('Benzer P’leri seç. Her birinin başlangıcından onu izleyen QRS’nin başına kadar geçen süre yaklaşık aynı.'),
      'vf' || 'asystole' => lessonText('PR’yi ölçmek için hem P’nin hem de ona bağlı QRS’nin başlangıcını bulman gerekir. Burada ikisi de seçilmiyor.'),
      _ => lessonText('Bu atımlarda QRS’den önce ona ait bir P seçemiyorsun. Başlangıç noktan olmadığı için PR’yi ölçemezsin.'),
    },
    switch (id) {
      'asystole' || 'vf' => lessonText('Başını ve sonunu ayırt edebildiğin bir QRS yok. Bu yüzden dar ya da geniş diye sınıflandıramazsın.'),
      'pvc' || 'bigeminy' || 'trigeminy' => lessonText('Erken atımı yanındaki dar atımla karşılaştır. Erken gelen QRS yatayda en az üç küçük kare kaplıyor. Bu yüzden geniş.'),
      'nsvt' => lessonText('Hızlı dizideki QRS’ler geniş. Dizi öncesindeki dar QRS’lerle yan yana bakınca farkı görebilirsin.'),
      'pea' => lessonText('Bu örnekte QRS dar. Nabızsız elektriksel aktivitede geniş QRS de görebilirsin. Genişlikten nabız olup olmadığını anlayamazsın.'),
      'idio' || 'aivr' || 'vt' || 'polyVT' || 'torsades' || 'agonal' || 'av3' || 'paced' =>
        lessonText('Bu örnekte QRS’ler geniş. Genişlik için tek bir kompleksin yatayda kapladığı yere bak. Eşik üç küçük kare, yani 0,12 saniye.'),
      _ => lessonText('QRS’nin ilk sapmasından sonuna kadar üç küçük kareden az yer var. Süresi 0,12 saniyenin altında, yani dar.'),
    },
  ];
}

// İlk şeridi birlikte oku, ardından aynı bulguyu başka bir örnekte yorumla.
const trWorkedAnswers = {
  'sinBrady': 'Aralık yedi büyük kareden altıya inince hız artar. 300 ÷ 6 = 50 atım/dk. Hâlâ 60’ın altındasın.',
  'mat': 'Altı saniyede 12 QRS varsa bir dakikada yaklaşık 12 × 10 = 120 QRS beklersin. Bu hız 100/dk’nın üzerinde.',
  'flutter': 'İki kulakçık uyarısına bir karıncık yanıtı düşüyor. 300 ÷ 2 = 150 atım/dk. Dört uyarıda bir yanıt olsaydı hız 75/dk olurdu.',
  'bigeminy': 'Erken atımlar 2, 4, 6 ve 8. sırada. Sekiz atımı ikişerli gruplarsan dört çift elde edersin. Her çiftte bir erken atım var.',
  'trigeminy': 'Her üçlüde yalnızca son atım erken geliyor. 3, 6 ve 9. atımları saydığında üç erken atım bulursun.',
  'aivr': 'Önce 300 ÷ 10 = 30, sonra 300 ÷ 4 = 75 atım/dk. QRS’nin genişliği aynı kalsa da iki atım arasındaki süre kısaldı.',
  'av1': 'Altı küçük kare 6 × 0,04 = 0,24 saniye eder. Bu süre 0,20 saniyeyi aşıyor. Her P’yi bir QRS izlediğine göre uyarılar gecikerek de olsa iletiliyor.',
  'av2to1': 'Her iki P’ye bir QRS düşüyor. Bir dakikada 90 P saydıysan 90 ÷ 2 = 45 QRS beklersin.',
  'paced': 'Her pil uyarısından sonra bir QRS var. Üç uyarının üçüne de karıncıklar elektriksel yanıt vermiş.',
};

const trRhythmExamples = {
  'nsr': (
    reading: 'İki R tepesi arasında yaklaşık dört büyük kare var. 300 ÷ 4 = 75. Böylece hızı buldun. Peki atımı hangi merkez başlattı? Her QRS’nin solunda aynı biçimde, yukarı bakan bir P görmen sinüs düğümünü işaret ediyor.',
    prompt: 'Hız 75/dk. Uyarının sinüs düğümünden geldiğini hangi bulgu destekler?',
    right: 'Her QRS’den önce aynı biçimde, dik bir P görülmesi',
    wrong: 'R tepeleri arasında dört büyük kare olması',
  ),
  'sinBrady': (
    reading: 'R tepeleri arasında yaklaşık yedi büyük kare sayabilirsin. 300 ÷ 7 yaklaşık 43 eder. Aralık kısaldıkça aynı süreye daha fazla atım sığar. Her QRS’nin önünde aynı P var. Sinüs düğümü hâlâ ritmi yönetiyor, yalnızca daha seyrek uyarı çıkarıyor.',
    prompt: 'Kâğıt hızı 25 mm/sn. R tepelerinin arası yedi büyük kareden altıya inerse hız nasıl değişir?',
    right: 'Artar ama 60/dk’nın altında kalır',
    wrong: 'Azalır ve 40/dk’nın altına iner',
  ),
  'sinTachy': (
    reading: 'R tepelerinin arası üç büyük kareden kısa. Demek ki hız 100/dk’nın üzerinde. İki tepe arasına dikkatle bak. Önceki T’ye yaklaşsa da her QRS’nin önünde küçük bir P seçiliyor.',
    prompt: 'Hız arttığında P dalgasını görmek neden zorlaşabilir?',
    right: 'P, önceki atımın T dalgasına yaklaşır',
    wrong: 'Hız 100/dk’yı geçince sinüs düğümü uyarı üretmeyi bırakır',
  ),
  'sinArr': (
    reading: 'Şeridin ortasına doğru R tepeleri birbirine yaklaşıyor, sonra yeniden uzaklaşıyor. Her QRS’nin önündeki küçük P ise aynı kalıyor. Atımları aynı merkez başlatıyor ama iki uyarı arasında geçen süre değişiyor.',
    prompt: 'R aralıkları değişirken P dalgalarının birbirine benzemesi neyi düşündürür?',
    right: 'Uyarıların aynı merkezden çıktığını',
    wrong: 'Her atımda başka bir merkezin devreye girdiğini',
  ),
  'sinPause': (
    reading: 'Boşluğun iki yanındaki atımlara bak. Normalde bir P, ardından bir QRS beklerdin. Boşlukta ikisi de yok. P zamanında gelip QRS gelmeseydi uyarının iletimini sorgulardık.',
    prompt: 'Duraklama sırasında zamanında gelen bir P görseydin hangi olasılığı araştırırdın?',
    right: 'Uyarının karıncıklara iletilememesini',
    wrong: 'Sinüs düğümünün o anda hiç uyarı çıkarmamasını',
  ),
  'pac': (
    reading: 'Önce düzenli atımları izle. Sıradaki atımı beklerken farklı biçimde küçük bir P araya giriyor. Ardından dar bir QRS geliyor. İlk değişiklik P’de olduğuna göre erken uyarı kulakçıktan gelmiş olabilir.',
    prompt: 'Erken atımın kulakçıktan başladığını en iyi hangi ipucu gösterir?',
    right: 'Beklenenden erken gelen, farklı biçimli P',
    wrong: 'Erken atımdan sonraki bekleme süresi',
  ),
  'wap': (
    reading: 'Aynı şeritte P dalgalarını yan yana karşılaştır. En az üç ayrı şekil var. Uyarının çıktığı yer değiştikçe yönü de değişiyor. Burada ortalama hız 100/dk’nın altında.',
    prompt: 'Aynı kayıtta üç farklı P biçimi gördün. Benzer bir hızlı ritimden ayırmak için neye bakarsın?',
    right: 'Ortalama kalp hızına',
    wrong: 'En yüksek R dalgasının boyuna',
  ),
  'mat': (
    reading: 'R aralıkları değişiyor. Her QRS’nin hemen soluna bak. P’lerin bazıları yukarı, bazıları aşağı yönlü. Yukarı bakanların da boyları farklı. Hızı hesaplarken tek bir aralığa güvenme. Örneğin altı saniyede 13 QRS sayarsan yaklaşık 130/dk bulursun.',
    prompt: 'Altı saniyede 12 QRS ve üç farklı P biçimi var. Hız açısından ne söyleyebilirsin?',
    right: 'Yaklaşık 120/dk, taşikardi aralığında',
    wrong: 'Yaklaşık 72/dk, normal aralıkta',
  ),
  'at': (
    reading: 'İlk atımlarda R tepeleri birbirine yaklaşıyor, sonra araları eşitleniyor. QRS’lerin önündeki ters P’ler birbirine benziyor. Bu, sinüs düğümü dışında tek bir odağın hızlandığını düşündürüyor.',
    prompt: 'Hızlanma boyunca ters P’ler hep aynı biçimde. Bu bulgu hangi açıklamayı destekler?',
    right: 'Aynı odağın art arda uyarı çıkarmasını',
    wrong: 'Uyarının birçok odak arasında sürekli yer değiştirmesini',
  ),
  'af': (
    reading: 'İlk iki R arasındaki boşluğu bir sonrakiyle karşılaştır. Aralıklar değişiyor, belli bir sıra da tekrarlanmıyor. Her QRS’nin önünde benzer bir P aradığında bulamıyorsun. Ortalama hız için altı saniyelik bir kesitteki QRS’leri sayıp 10 ile çarp.',
    prompt: 'Birbirini izleyen iki R aralığından çok farklı hızlar buldun. Ortalamayı nasıl tahmin edersin?',
    right: 'Altı saniyedeki QRS sayısını 10 ile çarparım',
    wrong: 'Yalnızca en kısa R aralığını kullanırım',
  ),
  'flutter': (
    reading: 'İki QRS arasındaki küçük dişleri izle. Kulakçıklar çok hızlı uyarılıyor ama her uyarı karıncıklara geçmiyor. Kulakçık hızını iletim oranına göre böl. Dakikada 300 uyarının dördünden biri geçerse 300 ÷ 4 = 75 QRS sayarsın.',
    prompt: 'Kulakçık hızı 300/dk iken her iki uyarıdan biri iletilirse ventrikül hızı kaç olur?',
    right: '150/dk',
    wrong: '75/dk',
  ),
  'svt': (
    reading: 'Dar QRS’ler çok sık ve düzenli geliyor. Her birinin hemen önünde ayrı bir P aradığında seçemiyorsun. Kulakçıklar ve karıncıklar birbirine çok yakın zamanlarda uyarılırsa P, QRS’nin içinde kalabilir.',
    prompt: 'Bu hızlı ritimde P’yi seçememen ne anlama gelebilir?',
    right: 'P dalgası QRS ile üst üste gelmiş olabilir',
    wrong: 'Kulakçıkların hiç uyarılmadığı kesindir',
  ),
  'junctional': (
    reading: 'Önce dar QRS’yi bul, sonra hemen sağına bak. Küçük ters dalga P. Uyarı kavşaktan yukarı, kulakçıklara doğru ilerlediğinde P ters görünebilir. Burada karıncıklar önce uyarılmış.',
    prompt: 'Ters P, QRS’nin hemen ardından geliyor. Bu atımda önce hangi odacıklar uyarılmış?',
    right: 'Karıncıklar',
    wrong: 'Kulakçıklar',
  ),
  'pjc': (
    reading: 'Erken gelen dar QRS’yi komşularıyla karşılaştır. Diğerlerinin önünde P varken bu atımın hemen arkasında ters bir P var. Bu sıra, erken uyarının kavşaktan çıktığını düşündürüyor.',
    prompt: 'Erken atımı diğerlerinden ayıran sıra hangisi?',
    right: 'Önce dar QRS, hemen ardından ters P',
    wrong: 'Önce olağan P, uzun bir beklemeden sonra QRS',
  ),
  'accJunc': (
    reading: 'Hız yaklaşık 79/dk. İlk bakışta normal gelebilir. Oysa dar QRS’nin hemen önünde ters bir P var ve PR kısa. Uyarı kavşaktan çıkıyor, olağan kavşak hızından daha sık geliyor.',
    prompt: 'Hız 79/dk iken neden hemen normal sinüs ritmi diyemeyiz?',
    right: 'P’nin yönü ve QRS’ye yakınlığı farklı',
    wrong: '79/dk erişkinde taşikardi sınırını aşar',
  ),
  'pvc': (
    reading: 'Önce beklenenden erken gelen atımı bul. QRS komşularından geniş ve önünde ona ait bir P yok. Uyarı karıncık kasında başlayınca iki karıncığa yayılması daha uzun sürüyor.',
    prompt: 'Bu erken atımın QRS’si neden komşularından daha geniş olabilir?',
    right: 'Uyarının karıncık kasına yayılması daha uzun sürer',
    wrong: 'Kulakçıkların uyarılması daha uzun sürer',
  ),
  'bigeminy': (
    reading: 'Önce dar QRS’yi, ardından erken gelen geniş QRS’yi bul. Aynı ikili tekrarlanıyor. İlk altı atımda 2, 4 ve 6. sıradakiler erken. Yani atımların yarısı.',
    prompt: 'Bir normal atımı bir erken atım izliyor. Bu sıra sekiz atım sürerse kaç erken atım sayarsın?',
    right: '4',
    wrong: '2',
  ),
  'trigeminy': (
    reading: 'İki dar QRS’yi bir erken ve geniş QRS izliyor. Sonra aynı üçlü yeniden başlıyor. Toplam atım sayısını üçe böl. Altı atımda iki erken atım var, üçüncü ve altıncı.',
    prompt: 'Her iki normal atımdan sonra bir erken atım geliyor. Bu sıra dokuz atım sürerse kaç erken atım görürsün?',
    right: '3',
    wrong: '6',
  ),
  'nsvt': (
    reading: 'Dar atımların arasında hızla art arda gelen geniş QRS’leri bul. Üç dar atımdan sonra altı geniş atım sayabilirsin. Sonra dar atımlar geri dönüyor. Hızlı dizi 30 saniye dolmadan kendiliğinden bitmiş.',
    prompt: 'Hızlı ve geniş atımlar kaydın sonuna kadar sürüyor. Süreksiz diyebilmek için hangi bilgi eksik?',
    right: 'Atağın 30 saniyeden önce kendiliğinden bitip bitmediği',
    wrong: 'İlk geniş QRS’nin kaç milimetre yüksek olduğu',
  ),
  'idio': (
    reading: 'Geniş QRS’lerin arası yaklaşık on büyük kare. 300 ÷ 10 = 30. Uyarılar çok seyrek ve önlerinde ilişkili P seçilmiyor. Karıncıklardaki yavaş bir odak ritmi devralmış.',
    prompt: 'R aralığı on büyük kareyken geniş QRS’lere rağmen neden taşikardi demiyoruz?',
    right: 'Hız yaklaşık 30/dk',
    wrong: 'QRS geniş olduğunda hız ölçülemez',
  ),
  'aivr': (
    reading: 'QRS’ler geniş ama aralarında yaklaşık dört büyük kare var. 300 ÷ 4 = 75. Bu hız yavaş bir ventriküler kaçış ritminden yüksek. Genişliği ve hızı ayrı ayrı değerlendirmek bu yüzden önemli.',
    prompt: 'Kâğıt hızı 25 mm/sn. Geniş QRS’lerin arası on büyük kareden dört büyük kareye inerse hız nasıl değişir?',
    right: '30/dk’dan 75/dk’ya çıkar',
    wrong: '75/dk’dan 30/dk’ya iner',
  ),
  'vt': (
    reading: 'Geniş QRS’ler tek tek araya girmiyor, hızlı bir dizi oluşturuyor. Birini seçip yanındakilerle karşılaştır. Ana yönleri ve biçimleri birbirine benziyor. Tek biçimli anlamına gelen monomorfik sözü buradan geliyor.',
    prompt: 'Bu taşikardiye monomorfik dememizin nedeni ne?',
    right: 'QRS’lerin biçimlerinin birbirine benzemesi',
    wrong: 'QRS’ler arasındaki sürenin kısa olması',
  ),
  'polyVT': (
    reading: 'Bir QRS’nin yönünü ve boyunu yanındakiyle karşılaştır. Biçim sürekli değişiyor. Buna polimorfik diyoruz. Torsades de bu grupta yer alır. Ayrım için ataktan önceki kayıtta kalp hızına göre düzeltilmiş QT süresine (QTc) bakılır.',
    prompt: 'Elinde yalnızca atağın ortası var. Torsades ayrımı için hangi kaydı istersin?',
    right: 'Atak öncesinde QT’nin ölçülebildiği şeridi',
    wrong: 'Atağın en hızlı iki atımını',
  ),
  'torsades': (
    reading: 'Geniş komplekslerin boyu artıp azalıyor, yönleri değişiyor. Bu görünüm tek başına yetmez. Ataktan önceki kayıtta QRS’nin başından T’nin sonuna kadar geçen süre QT aralığıdır. Bu süreyi kalp hızına göre düzelttiğinde QTc’yi bulursun. QTc’nin uzun olması torsades olasılığını güçlendirir.',
    prompt: 'Bu görünümün torsades olduğunu hangi ek bulgu destekler?',
    right: 'Atak öncesinde QTc’nin uzun olması',
    wrong: 'Atak sırasında P’nin seçilememesi',
  ),
  'vf': (
    reading: 'Çizgi sürekli hareket ediyor. Bir QRS seçip sonrakini bulmayı dene. Tek tek ayırt edilebilen kompleksler yok. Her çıkıntıyı R sayarsan gerçekte ölçemediğin bir hız bulursun.',
    prompt: 'Bu kayıtta 300 kuralını uygulamanı ne engelliyor?',
    right: 'Başlangıç ve bitiş olarak alabileceğim iki R tepesi yok',
    wrong: 'Çıkıntıların hepsi aynı yükseklikte',
  ),
  'asystole': (
    reading: 'Çizgi neredeyse düz. Önce gerçekten sinyal alınıp alınmadığını düşün. Yerinden çıkan bir elektrot da böyle bir görüntü verebilir. Bu yüzden bağlantılar ve başka bir derivasyondaki kayıt önemlidir.',
    prompt: 'Tek kanalda düz çizgi gördün. İkinci bir derivasyona neden bakarsın?',
    right: 'Görüntünün kayıt sorunundan kaynaklanıp kaynaklanmadığını anlamak için',
    wrong: 'PR aralığını daha hassas ölçmek için',
  ),
  'pea': (
    reading: 'Bu şeritte düzenli QRS’ler sayabiliyorsun. Peki her QRS’de kanın ileri pompalanıp pompalanmadığını görebiliyor musun? Bunun için hastanın nabzını bilmen gerekiyor. QRS dar da geniş de olabilir.',
    prompt: 'Aynı organize ritmi iki hastada gördün. Nabızsız elektriksel aktiviteyi ayırt ettiren bilgi hangisi?',
    right: 'Hastada nabız alınıp alınmadığı',
    wrong: 'QRS’nin kaç küçük kare sürdüğü',
  ),
  'agonal': (
    reading: 'Sekiz saniyelik şeritte yalnızca üç geniş kompleks seçiliyor. İlkini ikincisiyle karşılaştır. Yükseklikleri ve biçimleri farklı. Bu kadar az atım varken tek bir aralık tüm kaydı temsil etmeyebilir.',
    prompt: 'Bir arkadaşın ilk iki atım arasındaki süreden tüm şeridin hızını hesapladı. Bu tahmine neden temkinli yaklaşırsın?',
    right: 'Kayıtta çok az atım var. Tek aralık tüm kaydı temsil etmeyebilir.',
    wrong: 'Geniş QRS’li bir ritimde atım saymak mümkün değildir.',
  ),
  'av1': (
    reading: 'P’nin başından QRS’nin başına kadar say. Beş küçük kareyi geçiyorsun. Süreyi bulmak için kare sayısını 0,04 saniyeyle çarp. Sonraki atımda da aynı gecikme var. Yine de her P’yi bir QRS izliyor. İletim yavaşlamış ama hiçbir uyarı kaybolmamış.',
    prompt: 'Her P iletiliyor ve PR altı küçük kare. 25 mm/sn hızda nasıl yorumlarsın?',
    right: '0,24 saniye, iletim gecikmiş',
    wrong: '0,12 saniye, iletim süresi normal',
  ),
  'mobitz1': (
    reading: 'QRS gelmeyen P’yi bul ve birkaç atım geriye dön. P ile QRS arasındaki süre giderek uzuyor. İletilmeyen P’den sonra PR yeniden kısalıyor. Döngüyü görmek için tek atım yetmez.',
    prompt: 'PR sırasıyla 0,16, 0,20 ve 0,24 saniye. Bir P iletilmedikten sonra aynı döngü başlarsa ne beklersin?',
    right: 'PR’nin yeniden kısalmasını',
    wrong: 'PR’nin aynı şekilde uzamaya devam etmesini',
  ),
  'mobitz2': (
    reading: 'Bir P’nin ardından QRS gelmiyor. Hemen öncesindeki iletilen atımları karşılaştır. PR süreleri aynı. Uyarının iletilmeyeceğini haber veren bir uzama yok.',
    prompt: 'İletilmeyen P’den önce hangi bulgu Mobitz II’yi destekler?',
    right: 'Art arda iletilen atımlarda PR’nin aynı kalması',
    wrong: 'PR’nin her atımda biraz daha uzaması',
  ),
  'av2to1': (
    reading: 'P’leri ve QRS’leri ayrı say. İki P’ye bir QRS düşüyor. Örneğin dakikada 100 P varsa 50 QRS beklersin. Art arda iki iletilmiş atım olmadığı için PR’nin giderek uzayıp uzamadığını göremiyorsun.',
    prompt: 'Her iki P’den biri iletiliyor. Dakikada 90 P varsa kaç QRS beklersin?',
    right: '45',
    wrong: '90',
  ),
  'av3': (
    reading: 'P’leri tek başına izle, sonra yalnızca QRS’leri izle. İkisi de kendi içinde düzenli. Ama bir P bazen QRS’ye yaklaşıyor, bazen uzaklaşıyor. Yan yana gelmeleri birinin diğerini başlattığını göstermiyor.',
    prompt: 'Bir P tesadüfen QRS’nin hemen önüne denk geldi. İletim var demeden önce neye bakarsın?',
    right: 'Sonraki atımlarda da aynı ilişkinin sürüp sürmediğine',
    wrong: 'Yalnızca o QRS’nin yüksekliğine',
  ),
  'paced': (
    reading: 'Geniş QRS’nin hemen solundaki ince, dik çizgiyi bul. Bu çizgi pilin verdiği uyarı. Ardından QRS gelmesi karıncığın elektriksel yanıt verdiğini gösteriyor. İkisini ayrı atımlar olarak sayma.',
    prompt: 'Üç pil uyarısının her birini bir QRS izliyor. Kaç ventrikül yanıtı sayarsın?',
    right: '3',
    wrong: '6',
  ),
};
