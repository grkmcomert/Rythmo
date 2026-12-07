import 'l10n.dart';

/// Opening prompts point to a finding already explained in the lesson.
String rhythmLessonHook(String id) => switch (id) {
  'sinPause' => t(
    'Atımlar düzenli gidiyor. Sonra çizgi bir süre sessiz kalıyor. Boşluğu bulabilir misin?',
    'The beats march along, then the line goes quiet for a while. Can you find the gap?',
  ),
  'wap' => t(
    'Üç atımı yan yana düşün. P dalgalarının şekli aynı mı?',
    'Picture three beats side by side. Are their P waves the same shape?',
  ),
  'at' => t(
    'Şerit hızlanıyor. Bir P dalgasını bulup şeklini incele.',
    'The strip speeds up. Find a P wave and look at its shape.',
  ),
  'pjc' => t(
    'Bir atım beklediğinden erken geliyor. Hemen önünde P dalgası görüyor musun?',
    'A beat comes earlier than expected. Can you see a P wave just before it?',
  ),
  'accJunc' => t(
    'Bir nodal ritim gördüğünü düşün. Hızı, bildiğin kaçış hızına uyuyor mu?',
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
    'Bir geniş kompleksi işaretle, sonra hızına bak. Bu iki ipucunu birlikte kullan.',
    'Pick out a wide complex, then check the rate. Use those two clues together.',
  ),
  'polyVT' => t(
    'Bu hızlı şeritte iki QRS seç. İkisi aynı yöne mi bakıyor?',
    'Choose two complexes on this fast strip. Do they point in the same direction?',
  ),
  'agonal' => t(
    'Şeritteki seyrek kompleksleri bul. Hastanın nabzı hakkında neyi ayrıca bilmen gerekir?',
    'Find the sparse complexes. What do you still need to know about the patient’s pulse?',
  ),
  'av2to1' => t(
    'İletilen bir P dalgası bul, sonra bir sonraki P dalgasını izle.',
    'Find a conducted P wave, then follow the next P wave.',
  ),
  'nsr' => t(
    'Bir atımı baştan sona izle. Sivri QRS’den önce küçük P dalgasını bul.',
    'Follow one beat from start to finish. Find the small P wave before the sharp QRS.',
  ),
  'sinBrady' => t(
    'Aralarında bol boşluk olan iki atım seç. Aralıkları ölçmeye nereden başlarsın?',
    'Choose two beats spaced far apart. Where would you start measuring?',
  ),
  'sinTachy' => t(
    'Atımlar birbirine yakın. Hızın yanında P dalgalarının yerini de kontrol et.',
    'The beats are close together. Check where the P waves sit as well as how fast the beats come.',
  ),
  'sinArr' => t(
    'Kısa bir aralıkla uzun bir aralık bul. Aralıkların nasıl değiştiğini izle.',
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
    'İki kompleks arasındaki çizgiye yaklaş. Tekrarlayan küçük dalgaları ara.',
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
    'Her normal atımdan sonra gelen kompleksi izle. Örüntü kaç atımda bir dönüyor?',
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
    'Şeritte düzenli bir kompleks bulmak zor. Bu görüntüyü nasıl doğrulayacağını saha bölümünde göreceksin.',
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
    'Ardışık PR aralıklarını karşılaştır. Her birinin boyu aynı mı?',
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
