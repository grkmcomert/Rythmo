import 'l10n.dart';
import 'rhythm_deep_en.dart';

RhythmDeep? rhythmDeepFor(String id) {
  if (Lang.i.code == 'tr') return kDeep[id];
  final deep = englishDeep[id];
  if (deep == null || Lang.i.code == 'en') return deep;
  return RhythmDeep(
    how: deep.how.map(tx).toList(),
    remember: tx(deep.remember),
    causes: deep.causes.map(tx).toList(),
    causesTitle: tx(deep.causesTitle),
    patient: deep.patient.map(tx).toList(),
  );
}

/// Ritim derslerinin derinleştirilmiş öğretim içeriği.
///
/// Her ritim için üç ek bilgi: nasıl oluşur (mekanizma), neden görülür (nedenler) ve hastada ne görülür
/// (klinik anlam). Ders akışında [rhythmTeachGroups] bu içeriği ek sayfalar olarak gösterir.
/// Bilgiler [kRhythmSources] içindeki kılavuzlarla uyumludur; değiştirirken kılavuza bak.
class RhythmDeep {
  const RhythmDeep({
    required this.how,
    required this.remember,
    required this.causes,
    required this.patient,
    this.causesTitle = 'Neden olur?',
  });

  /// "Nasıl oluşur?" sayfası: 2-3 kısa madde.
  final List<String> how;

  /// Sayfanın başında vurgulanan tek cümlelik akılda tutma ipucu.
  final String remember;

  /// "Neden olur?" sayfası maddeleri.
  final List<String> causes;
  final String causesTitle;

  /// "Hastada ne görürsün?" sayfası maddeleri.
  final List<String> patient;
}

const Map<String, RhythmDeep> kDeep = {
  // ───────────── SİNÜS ─────────────
  'nsr': RhythmDeep(
    how: [
      'Sinüs düğümünden çıkan uyarı önce kulakçıklara yayılır. Şeritte gördüğün P dalgası bu sırada oluşur.',
      'Uyarı AV düğümünde kısa süre yavaşlar. His demeti ve Purkinje lifleri üzerinden iki karıncığa hızla yayılır. Bu yüzden örnekteki QRS dar.',
    ],
    remember: 'Önce P’leri, sonra QRS’leri say. Bu örnekte sayıları eşit. Her P’den sonra aynı süre geçiyor ve bir QRS geliyor.',
    causesTitle: 'Ne zaman görülür?',
    causes: [
      'Dinlenirken sinüs düğümü çoğu erişkinde dakikada 60–100 kez uyarı çıkarır.',
      'Otururken ve merdiven çıkarken nabzını karşılaştırdığını düşün. Aynı sinüs düğümü vücudun ihtiyacına göre daha sık ya da daha seyrek uyarı gönderebilir.',
    ],
    patient: [
      'Kendini iyi hisseden birinde de göğüs ağrısı olan birinde de aynı sinüs ritmini görebilirsin.',
      'QRS, karıncıkların uyarıldığını gösterir. Kanın yeterince güçlü pompalanıp pompalanmadığını anlamak için nabza ve dolaşım bulgularına bak.',
      'Ritim normal görünse bile hastanın yakınmalarını önemse. Solunum sorunu, kanama veya düşük kan şekeri gibi olasılıkları da değerlendir.',
    ],
  ),
  'sinBrady': RhythmDeep(
    how: [
      'İki atım arasındaki süre neden uzadı? Sinüs düğümü uyarıları daha seyrek gönderiyor. Bir uyarı çıktıktan sonra izlediği yol ise aynı.',
      'Bir atımı tek başına incelersen yavaşlamayı gözden kaçırabilirsin. P, PR ve QRS normal görünüyor. Farkı görmek için bir sonraki R tepesine kadar say.',
    ],
    remember: 'Ritim yavaş ama düzenli. P dalgası var, PR normal ve QRS dar. Tek fark hız.',
    causes: [
      'Vagus siniri sinüs düğümünü yavaşlatabilir. Bu etkiye vagal tonus denir. Uykuda ve düzenli antrenman yapan kişilerde dinlenirken daha belirgin olabilir.',
      'Bazı ilaçlar da hızı düşürebilir. Beta blokerler, verapamil, diltiazem ve digoksin bunlara örnektir.',
      'Vücut sıcaklığı düştüğünde (hipotermi) veya tiroit bezi az çalıştığında (hipotiroidi) kalp yavaşlayabilir. Kafa içi basınç artışı da bir başka nedendir.',
      'Kalbin alt duvarını etkileyen bir kalp krizi veya sinüs düğümünün kendi hastalığı da bu ritme yol açabilir.',
    ],
    patient: [
      'Belirti yoksa çoğu zaman tedavi gerekmez.',
      'Baş dönmesi, halsizlik, bayılma, göğüs ağrısı ya da nefes darlığı var mı? Tansiyonu da kontrol et.',
      'Aynı hız, uyuyan bir sporcuda ve tansiyonu düşmüş, bayılmak üzere olan bir hastada farklı anlam taşır. Belirtiler ritim yavaşladığında mı başladı?',
    ],
  ),
  'sinTachy': RhythmDeep(
    how: [
      'Ateşin yükseldiğinde ya da egzersiz yaptığında vücudun daha fazla oksijene ihtiyaç duyar. Sinüs düğümü daha sık uyarı göndererek kalbi hızlandırabilir.',
      'Merdiven çıktığını düşün. Hızın genellikle adım adım artar, durup dinlenince azalır. Şeritte de R tepeleri önce birbirine yaklaşır, sonra uzaklaşır.',
    ],
    remember: 'Sinüs taşikardisi bir belirti. Önce hız artışının nedenini ara.',
    causes: [
      'Çarpıntı ne zaman başladı? O sırada hastanın ateşi, ağrısı veya yoğun kaygısı var mıydı?',
      'Kanama veya sıvı kaybı dolaşan kan miktarını azaltabilir. Buna hipovolemi denir. Kalp her atımda daha az kan pompaladığında hızlanarak bunu telafi etmeye çalışabilir.',
      'Kansızlıkta, yani anemide, kanın oksijen taşıma kapasitesi azalır. Kalp daha sık atarak dokulara yeterince oksijen ulaştırmaya çalışır.',
      'Tiroit bezinin fazla çalışması, kafein, nikotin ve bazı ilaçlar da kalbi hızlandırabilir.',
    ],
    patient: [
      'Hastanın ateşini ölç. Ağrısı, sıvı kaybı veya kanama olasılığı var mı?',
      'Kanaması olan birinde hızlı nabız, dolaşım bozulmaya başladığında fark ettiğin ilk bulgulardan biri olabilir.',
      'Neden ortadan kalktığında hızı tekrar değerlendir. Örneğin ateş düştükçe atımların seyrekleşmesi iki bulgu arasındaki ilişkiyi destekler.',
    ],
  ),
  'sinArr': RhythmDeep(
    how: [
      'Vagus siniri kalp hızını yavaşlatır. Nefes alırken bu etki azalır, sinüs düğümü daha sık uyarı çıkarır. Nefes verirken etki yeniden artar ve atımlar seyrekleşir.',
      'Sonuç, nefesle birlikte kısalıp uzayan R-R aralıklarıdır. P dalgaları hep aynı şekildedir.',
    ],
    remember: 'Nefes alırken hız artar, verirken azalır. P dalgalarının şekli değişmez.',
    causes: [
      'Genç ve sağlıklı kişilerde, özellikle çocuklarda sık görülür.',
      'Uykuda ve dinlenirken belirginleşir.',
      'Yaşla ve kalp hastalığıyla birlikte azalır.',
    ],
    patient: [
      'Çoğu kişi solunumla değişen kalp hızını fark etmez.',
      'Solunumla uyumlu bu değişim sağlıklı kişilerde de sık görülür.',
      'Önemli olan atriyal fibrilasyonla karıştırmamaktır: atriyal fibrilasyon sanılırsa gereksiz tedavi başlanabilir.',
    ],
  ),
  'sinPause': RhythmDeep(
    how: [
      'Sinüs düğümü bir süre uyarı üretmez. Bu yüzden şeritte ne P ne QRS olan düz bir boşluk kalır.',
      'Ardışık iki P’nin başlangıcı arasına P-P aralığı denir. Boşluk olağan P-P süresinin tam katıysa sinüs düğümünden çıkan uyarının kulakçığa ulaşamamış olabileceğini düşün. Tek bir boşlukla nedeni kesinleştirmek zordur.',
      'Bu sırada başka bir bölge ritmi devralabilir. Örneğin AV kavşağından çıkan bir kaçış atımının önünde P göremeyebilirsin.',
    ],
    remember: 'Şeritteki duraklamada ne P dalgası ne de QRS görünür.',
    causes: [
      'Hastalıklı sinüs sendromu, özellikle yaşlılarda.',
      'Aşırı vagal tonus: uyku, kusma, öksürük, sporcu.',
      'İlaçlar: beta bloker, kalsiyum kanal blokeri, digoksin, amiodaron.',
      'İnferior miyokard infarktüsü, hipoksi, hiperkalemi.',
    ],
    patient: [
      'Kısa duraklamalar belirtisiz olabilir.',
      'Uzun duraklamada baş dönmesi, göz kararması ve bayılma (senkop) görülür.',
      'Tekrarlayan duraklama ya da belirtiler kalıcı pacemaker değerlendirmesi gerektirebilir.',
    ],
  ),

  // ───────────── ATRİYAL ─────────────
  'pac': RhythmDeep(
    how: [
      'Uyarının başladığı yere odak diyoruz. Sinüs düğümünden önce davranan bu odak kulakçığın başka bir yerinde.',
      'Bu P dalgası sinüs düğümününkinden farklı bir yoldan yayıldığı için şekli farklı görünür. QRS çoğunlukla normal yoldan indiği için dardır.',
    ],
    remember: 'P dalgası erken gelir ve şekli farklıdır. QRS genellikle dardır.',
    causes: [
      'Kafein, alkol, nikotin, stres, uykusuzluk.',
      'Elektrolit bozukluğu, hipoksi, ateş.',
      'Kalp yetmezliği, atriyal genişleme, kronik obstrüktif akciğer hastalığı.',
      'Sağlıklı kişide de rastlanır.',
    ],
    patient: [
      'Çoğu zaman belirtisizdir; hasta çarpıntı ya da kalbinin bir atım atladığını söyleyebilir.',
      'Tek başına tehlikesizdir. Sık ve art arda gelirse atriyal fibrilasyon ya da supraventriküler taşikardi habercisi olabilir.',
      'Tetikleyicileri sorgula: kafein, uykusuzluk, ilaçlar.',
    ],
  ),
  'wap': RhythmDeep(
    how: [
      'Uyarıyı bazen sinüs düğümü, bazen de kulakçıktaki başka bir odak başlatır. Aynı derivasyonda P dalgalarının yönü ve yüksekliği bu yüzden değişebilir.',
      'Her odağın P dalgası farklı şekildedir ve PR aralığı buna göre hafifçe oynar. Hız normaldir, 100’ün altındadır.',
    ],
    remember: 'Gezici atriyal pacemaker ritminde P dalgası en az üç farklı şekilde görünür. Hız 100’ün altındadır.',
    causes: [
      'Yüksek vagal tonus: sporcular, uyku.',
      'Kronik obstrüktif akciğer hastalığı ve diğer akciğer hastalıkları.',
      'Sağlıklı genç kişilerde de görülebilir.',
    ],
    patient: [
      'Genellikle belirtisizdir ve zararsızdır.',
      'Nefes darlığını ve eşlik eden diğer belirtileri ayrıca değerlendir.',
      'Ritim için ilaç gerekmez; varsa altta yatan akciğer hastalığı tedavi edilir.',
    ],
  ),
  'mat': RhythmDeep(
    how: [
      'Kulakçıkta uyarının çıktığı yer sık sık değişir. Uyarı her seferinde farklı bir yönde yayıldığı için P dalgalarının biçimleri de değişir.',
      'Bu yüzden P dalgaları birbirinden farklıdır, PR ve R-R aralıkları düzensizdir ve hız 100’ü aşar.',
    ],
    remember: 'Hız 100’ün üstünde ve ritim düzensiz. P dalgası en az üç farklı şekilde görünür.',
    causes: [
      'Ağır akciğer hastalığı: kronik obstrüktif akciğer hastalığı, pnömoni, pulmoner hipertansiyon.',
      'Hipoksi, hiperkapni, teofilin toksisitesi.',
      'Hipokalemi, hipomagnezemi, sepsis.',
    ],
    patient: [
      'Altta yatan ciddi bir hastalık vardır; hasta çoğu zaman nefes darlığı çeker ve genellikle zaten hastanededir.',
      'Atriyal fibrilasyonla karışır: farklı şekilli P dalgalarını görmek ikisini ayırır.',
      'Tedavi nedene yöneliktir: solunum durumunu ve elektrolit eksiklerini düzeltmek.',
    ],
  ),
  'at': RhythmDeep(
    how: [
      'Sinüs düğümü dışındaki tek bir kulakçık odağı hızla art arda uyarı çıkarır. Bu örnekte uyarılar giderek sıklaşıyor.',
      'P dalgası sinüsünkinden farklı görünür (ters ya da sivri). Hız çok yüksekse P, T dalgasının içine gömülebilir.',
    ],
    remember: 'Ritim hızlı ve düzenli. P dalgasının farklı şekli sinüs düğümü dışındaki tek odağı düşündürür.',
    causes: [
      'Digoksin toksisitesi, özellikle AV bloklu atriyal taşikardi.',
      'Yapısal kalp hastalığı, kalp ameliyatı sonrası, kronik obstrüktif akciğer hastalığı.',
      'Elektrolit bozukluğu, uyarıcı maddeler, alkol.',
      'Bazı kişilerde belirgin bir neden yoktur.',
    ],
    patient: [
      'Çarpıntı, baş dönmesi, nefes darlığı görülür; hasta kararsızlaşabilir.',
      'Supraventriküler taşikardiyle benzerdir. Adenozin bazı odaklı atriyal taşikardileri keser; kesmese bile AV bloğunu artırıp altta yatan atriyal ritmi ortaya çıkarabilir.',
      'Digoksin kullanan hastada AV bloklu atriyal taşikardi görürsen toksisiteyi düşün.',
    ],
  ),
  'af': RhythmDeep(
    how: [
      'Atriyumlarda çok sayıda küçük uyarı dalgası aynı anda dolaşır: atriyum düzenli kasılamaz, titrer. Bu yüzden P dalgası yoktur.',
      'AV düğümü bu uyarıların yalnızca bir kısmını ventriküllere geçirir ve geçiş rastgeledir: R-R aralıkları belirli bir örüntü olmadan değişir.',
    ],
    remember: 'Aralıklar rastgele, P dalgası yok ve taban çizgisi titrek.',
    causes: [
      'İleri yaş, hipertansiyon, kalp yetmezliği, kapak hastalığı (özellikle mitral).',
      'Hipertiroidi, uyku apnesi, obezite, aşırı alkol.',
      'Akut tetikleyiciler: enfeksiyon, sepsis, ameliyat, kalp cerrahisi, elektrolit bozukluğu.',
    ],
    patient: [
      'Çarpıntı, halsizlik, nefes darlığı, baş dönmesi olabilir; bazı hastalarda belirti yoktur.',
      'Elle saydığın nabız, monitörde gördüğün ventrikül hızından daha düşük olabilir.',
      'Kararsız hastada kardiyoversiyon beklemez. Kararlı hastada pıhtı riski nedeniyle önce antikoagülasyon ve zamanlama değerlendirilir.',
    ],
  ),
  'flutter': RhythmDeep(
    how: [
      'Atriyumda büyük bir devre dakikada yaklaşık 300 kez döner. Her tur bir flutter dalgası çizer: testere dişi görünümü.',
      'AV düğümü bu uyarıların her ikisinden, üçünden ya da dördünden yalnızca birini geçirir. Bu yüzden ventrikül hızı genelde 75-150/dk civarındadır.',
    ],
    remember: 'Testere dişi görünümü ve yaklaşık 150’de sabit bir hız görürsen atriyal flutterı düşün.',
    causes: [
      'Yapısal kalp hastalığı, kalp yetmezliği, kapak hastalığı.',
      'kronik obstrüktif akciğer hastalığı, pulmoner emboli.',
      'Hipertiroidi, kalp ameliyatı sonrası.',
      'Atriyal fibrilasyonla birlikte ya da dönüşümlü olarak görülebilir.',
    ],
    patient: [
      'Hız sabit olarak yaklaşık 150’deyse (2:1 iletim) sinüs taşikardisi ya da supraventriküler taşikardi sanılabilir: testere dişini ara.',
      'Atriyal fibrilasyon gibi pıhtı ve inme riski taşır; antikoagülasyon kararı benzer şekilde verilir.',
      'Kararsızsa senkronize kardiyoversiyon; flutter çoğu zaman düşük enerjiyle döner.',
    ],
  ),

  // ───────────── NODAL ─────────────
  'svt': RhythmDeep(
    how: [
      'AV düğümünün içinde ya da çevresinde dönen bir devre (re-entry) kalbi çok hızlı ve çok düzenli sürer.',
      'Devre ani başlar, ani biter. P dalgaları çoğunlukla QRS’in içine ya da hemen arkasına gömülür, bu yüzden görünmez.',
    ],
    remember: 'Ani başlar ve ani biter. Ritim hızlı ve düzenli. QRS dar, P dalgası görünmüyor.',
    causes: [
      'Çoğu kişide AV düğümü içinde ikili yol ya da ek bir yol vardır; genç ve sağlıklı kişide de görülür.',
      'Tetikleyiciler: kafein, alkol, stres, efor, bazı ilaçlar.',
      'WPW gibi ek yol sendromları.',
    ],
    patient: [
      'Ani başlayan çarpıntı, baş dönmesi, göğüs sıkışması, nefes darlığı.',
      'Kararlı hastada ilk adım vagal manevradır; modifiye Valsalva standart Valsalva’dan belirgin biçimde daha etkilidir (REVERT çalışması). Yetmezse adenozin.',
      'Kararsız hastada senkronize kardiyoversiyon.',
    ],
  ),
  'junctional': RhythmDeep(
    how: [
      'Sinüs düğümünden zamanında uyarı gelmezse AV kavşağı kendi uyarısını çıkarabilir. Beklenen atımdan sonra geldiği için buna kaçış atımı denir. Erken atım ise beklediğin zamandan önce gelir.',
      'Uyarı hem atriyumlara geriye hem ventriküllere ileriye gider. Bu yüzden P dalgası yoktur, ters olur ya da QRS’in hemen arkasında görünür.',
    ],
    remember: 'Hız 40-60 ve QRS dar. P dalgası yok ya da ters. AV düğümü devrede.',
    causes: [
      'Beta blokerler, bazı kalsiyum kanal blokerleri ve digoksin sinüs düğümünü yavaşlatabilir.',
      'İnferior miyokard infarktüsü, kalp ameliyatı sonrası.',
      'Yüksek vagal tonus, hastalıklı sinüs sendromu.',
    ],
    patient: [
      'Hız yavaş olduğu ve atriyumun kasılma katkısı kaybolduğu için kalp debisi düşebilir: baş dönmesi, hipotansiyon.',
      'Belirtisizse nedeni bul ve izle.',
      'Belirtili ya da kararsızsa bradikardi yaklaşımı: atropin, pacing hazırlığı.',
    ],
  ),
  'pjc': RhythmDeep(
    how: [
      'AV kavşağında doğan tek bir atım, beklenenden erken gelir.',
      'Uyarı kavşaktan hem yukarı hem aşağı gittiği için P dalgası ters olur ya da hiç görünmez; QRS’in içinde ya da hemen arkasında yer alır. QRS dardır.',
    ],
    remember: 'Erken gelen atımın QRS’si dar. P dalgası yok ya da ters.',
    causes: [
      'Kafein, nikotin, stres.',
      'Digoksin toksisitesi ve diğer ilaçlar.',
      'Kalp hastalığı, elektrolit bozukluğu.',
      'Sağlıklı kişide de olabilir.',
    ],
    patient: [
      'Genellikle belirtisizdir; hasta atlama hissi tarif edebilir.',
      'Tek başına zararsızdır. Sık ya da art arda olursa yanında başka bir ritim bozukluğu aranır.',
      'Digoksin kullanan hastada sık görülürse toksisiteyi düşün.',
    ],
  ),
  'accJunc': RhythmDeep(
    how: [
      'AV kavşağında uyarıların arası kısalır. Olağan kaçış hızının üzerine çıkarak dakikada 60–100 atıma ulaşır.',
      'Sinüs düğümünün hızıyla yarışır ve ritmi ele geçirir. P dalgası yine yok, ters ya da QRS’in hemen arkasındadır.',
    ],
    remember: 'Kavşak ritmi görünümü var. Hız normal aralıkta, 60-100/dk.',
    causes: [
      'Digoksin toksisitesi klasik bir nedendir.',
      'İnferior miyokard infarktüsü, kalp ameliyatı sonrası, miyokardit.',
      'Hipokalemi, katekolamin etkisi, kronik obstrüktif akciğer hastalığı.',
    ],
    patient: [
      'Hız normal aralıkta olduğu için çoğunlukla belirtisizdir.',
      'Asıl önemi nedenidir: digoksin kullanan hastada toksisite işareti olabilir.',
      'Neden düzelince geçer; ritim için ayrı bir tedavi çoğu zaman gerekmez.',
    ],
  ),

  // ───────────── VENTRİKÜLER ─────────────
  'pvc': RhythmDeep(
    how: [
      'Sıradaki sinüs atımından önce karıncıktaki bir odak uyarı çıkarır.',
      'Uyarı ventrikül kasında yavaş yayıldığı için QRS genişler. Genellikle öncesinde ilişkili bir P dalgası görülmez ve T dalgası QRS’nin ana yönüne terstir.',
      'Ardından çoğunlukla bir duraklama gelir: kalp bir sonraki normal atım için dinlenir.',
    ],
    remember: 'QRS erken gelir, geniştir ve şekli farklıdır. Önünde P dalgası yok, ardından duraklama gelir.',
    causes: [
      'Kafein, alkol, nikotin, stres, uykusuzluk.',
      'Elektrolit bozukluğu: hipokalemi, hipomagnezemi.',
      'İskemi, miyokard infarktüsü, kalp yetmezliği, kardiyomiyopati.',
      'Digoksin ve diğer ilaçlar, hipoksi.',
    ],
    patient: [
      'Çoğu kişide belirtisizdir ya da kalbin atlaması gibi hissedilir.',
      'Yapısal kalp hastalığı olmayan kişide çoğu zaman zararsızdır.',
      'Akut infarkt ya da kalp hastalığı varken sık, çok odaklı, çift ya da art arda gelen prematüre ventriküler kontraksiyonlar ventriküler taşikardi ve fibrilasyon habercisi olabilir: elektrolitlere ve iskemiye bak.',
    ],
  ),
  'bigeminy': RhythmDeep(
    how: [
      'Her normal atımı erken gelen geniş bir atım (prematüre ventriküler kontraksiyon) izler: normal, erken, normal, erken.',
      'Erken gelen atımda kalp yeterince dolmaz; bu yüzden elle alınan nabız, monitördeki hızdan düşük çıkabilir.',
    ],
    remember: 'Bir normal atım, bir erken ve geniş atım. Bu ikili sıra tekrarlanır.',
    causes: [
      'Prematüre ventriküler kontraksiyon nedenlerinin aynısı: kafein, elektrolit bozukluğu, iskemi.',
      'İlaç öyküsünü ve elektrolitleri gözden geçir. Gerektiğinde iskemi bulgularını araştır.',
      'Kalp yetmezliği, hipoksi.',
    ],
    patient: [
      'Hasta belirtisiz olabilir ya da nabzının yavaş ve düzensiz olduğunu hissedebilir.',
      'Monitör hızı ile elle sayılan nabız uyuşmazsa nedeni bu olabilir: nabzı mutlaka elle say.',
      'Tedavi nedene yöneliktir: elektrolit, digoksin düzeyi, iskemi.',
    ],
  ),
  'trigeminy': RhythmDeep(
    how: [
      'Her iki normal atımdan sonra erken gelen geniş bir atım (prematüre ventriküler kontraksiyon) gelir: normal, normal, erken.',
      'Desen üçlü gruplar hâlinde tekrarlar. Mekanizma bigemini ile aynıdır, yalnızca erken geniş atımlar daha seyrektir.',
    ],
    remember: 'İki normal atımı bir erken, geniş atım izler. Bu üçlü sıra tekrarlanır.',
    causes: [
      'Prematüre ventriküler kontraksiyon nedenlerinin aynısı: kafein, elektrolit bozukluğu, iskemi.',
      'Digoksin toksisitesi, kalp yetmezliği, hipoksi.',
    ],
    patient: [
      'Çoğu zaman belirtisizdir ya da hafif çarpıntı yapar.',
      'Bigemini gibi, elle sayılan nabız monitör hızından düşük olabilir.',
      'Önemli olan altta yatan nedeni ve hastanın durumunu değerlendirmektir.',
    ],
  ),
  'nsvt': RhythmDeep(
    how: [
      'Ventriküllerde art arda en az üç hızlı atım (üç ya da daha fazla erken geniş atım) bir salvo oluşturur.',
      'Salvo 30 saniyeden kısa sürer ve kendiliğinden biter. Şeritte geniş QRS’li kısa bir hız artışı görülür.',
    ],
    remember: 'Arka arkaya en az üç geniş QRS görürsün. Süreksiz ventriküler taşikardi 30 saniyeden kısa sürer.',
    causes: [
      'İskemi, miyokard infarktüsü, kalp yetmezliği, kardiyomiyopati.',
      'Elektrolit bozukluğu: potasyum, magnezyum.',
      'İlaçlar ve uyarıcı maddeler.',
      'Yapısal olarak normal kalpte de görülebilir.',
    ],
    patient: [
      'Çoğu zaman belirtisizdir ya da kısa süreli çarpıntı ve baş dönmesi yapar.',
      'Atak ne zaman başladı, ne zaman bitti? Hastanın o sırada ne hissettiğini de kaydet.',
      'Belirtili hastada ya da kalp hastalığı varsa izlem, elektrolit düzeltme ve uzman değerlendirmesi gerekir.',
    ],
  ),
  'idio': RhythmDeep(
    how: [
      'Kulakçıklardan veya kavşaktan zamanında uyarı gelmezse karıncıkta bir odak ritmi devralabilir. Hızı çoğunlukla 20–40/dk’dır.',
      'Uyarı iki karıncığa aynı anda ulaşamaz. Bu yüzden QRS genişler. Örnekte QRS’lerin önünde onları başlatan bir P seçilmiyor.',
    ],
    remember: 'QRS geniş, P dalgası yok ve hız 20-40. Uyarıyı karıncıklardaki yavaş bir odak başlatıyor.',
    causes: [
      'Tam AV blok ve ağır bradikardi.',
      'Ağır iskemi, miyokard infarktüsü, hiperkalemi.',
      'İlaç zehirlenmesi: beta bloker, kalsiyum kanal blokeri, digoksin.',
      'Ölmekte olan kalpte, ritim sonlanırken.',
    ],
    patient: [
      'Hasta çoğunlukla kararsızdır: bilinç bulanık, tansiyon düşük, nabız zayıf ya da yok.',
      'Nabızsızsa nabızsız elektriksel aktivite gibi yönetilir: şok yok, CPR ve adrenalin.',
      'Nabız varsa ama hasta kararsızsa bradikardi yaklaşımı: pacing ve nedeni düzeltme.',
    ],
  ),
  'aivr': RhythmDeep(
    how: [
      'Karıncıktaki odağın hızı olağan 20–40/dk aralığının üzerine çıkar. R tepeleri birbirine yaklaşır ama QRS’ler geniş kalır.',
      'Sinüs düğümü bu odaktan daha yavaşsa ritim ventriküle geçer; sinüs düğümü hızlanınca ritmi geri alır. Bu yüzden ritim kendiliğinden başlar ve biter.',
    ],
    remember: 'Ventriküler taşikardiye benzeyen geniş QRS’ler var. Hız 100 civarında ya da daha düşük.',
    causes: [
      'Reperfüzyon: infarkt sonrası tıkalı damar açıldığında klasik bir işarettir.',
      'İlaç etkileri, digoksin toksisitesi veya kalp hastalığı gibi başka nedenlerle de görülebilir.',
      'Sağlıklı kişide de görülebilir.',
    ],
    patient: [
      'Çoğu zaman belirtisizdir ve kendini sınırlar.',
      'Belirtileri ve doku perfüzyonunu değerlendir. Ritmin hangi klinik olaydan sonra ortaya çıktığına bak.',
      'Genelde tedavi gerekmez, nedeni izlenir. Hasta kararsızsa ya da ritim ventriküler taşikardiye dönerse ventriküler taşikardi gibi yönetilir.',
    ],
  ),
  'vt': RhythmDeep(
    how: [
      'Uyarı karıncıktaki bir odaktan hızla tekrarlanabilir ya da aynı yolu dönüp durabilir. Uyarının başladığı yere dönüp yeniden yayılmasına yeniden giriş denir.',
      'Uyarı kas içinde yavaş yayıldığı için QRS geniştir. Atriyum ritme uymaz; P dalgaları çoğunlukla görünmez, görünürse QRS ile ilişkisizdir.',
    ],
    remember: 'Hızlı ve düzenli bir ritimde geniş QRS görürsen aksi kanıtlanana kadar ventriküler taşikardiyi düşün.',
    causes: [
      'Yaralı (skarlı) kalp kası: eski infarkt, kardiyomiyopati.',
      'Akut iskemi, elektrolit bozukluğu (potasyum, magnezyum).',
      'QT uzatan ilaçlar ve diğer ilaçlar.',
      'Kalıtsal kanal hastalıkları; bazen yapısal olarak normal kalpte.',
    ],
    patient: [
      'Nabızsızsa ventriküler fibrilasyon gibi yönetilir: asenkron şok, ardından 2 dk CPR.',
      'Nabızlı ve kararsızsa senkronize kardiyoversiyon.',
      'Nabızlı ve kararlıysa IV yol, 12 derivasyonlu EKG, uzman desteği; ilaç kararı hekime aittir.',
      'Geniş QRS’li hızlı ritimde emin değilsen ventriküler taşikardi kabul et: yanlışlıkla supraventriküler taşikardi sanmak tehlikelidir.',
    ],
  ),
  'polyVT': RhythmDeep(
    how: [
      'Ventrikül hızlı atar ama QRS şekli ve yönü atımdan atıma değişir (polimorfik).',
      'Şekil sürekli değiştiği için cihaz tek bir R dalgasına bağlanamaz: kardiyoversiyon yerine asenkron şok gerekir.',
      'QT normalse iskemi, uzunsa torsades de pointes düşünülür.',
    ],
    remember: 'Ritim hızlı ve QRS’nin şekli her atımda değişiyor. Polimorfik ventriküler taşikardiyi düşün.',
    causes: [
      'Akut iskemi ya da miyokard infarktüsü (QT genellikle normal).',
      'QT aralığı uzamışsa torsades de pointes olasılığını değerlendir.',
      'QT uzamışsa torsades nedenleri: QT uzatan ilaçlar, potasyum ve magnezyum düşüklüğü.',
    ],
    patient: [
      'Hızla ventriküler fibrilasyona dönebilir.',
      'Atağın sürüp sürmediğini kaydet. Sonraki değerlendirmeyi buna göre yap.',
      'QT’yi değerlendir: uzunsa magnezyum gündeme gelir ve QT uzatan ilaç kesilir; normalse iskemi araştırılır.',
    ],
  ),
  'torsades': RhythmDeep(
    how: [
      'Uzamış QT zemininde, ventrikülde QRS’lerin tepeleri büyüyüp küçülerek bir eksen etrafında dönüyormuş gibi görünür.',
      'Genellikle kısa sürer ve kendiliğinden biter, ama sık tekrarlar ve ventriküler fibrilasyona dönebilir.',
    ],
    remember: 'QT uzun ve QRS’ler büyüyüp küçülerek dönüyor. Magnezyumu düşün.',
    causes: [
      'QT uzatan ilaçlar: bazı antiaritmikler, bazı antibiyotikler, antipsikotikler, ondansetron.',
      'Hipokalemi, hipomagnezemi, hipokalsemi.',
      'Bradikardi ve kalıtsal uzun QT sendromu.',
      'Kadın cinsiyet ve yapısal kalp hastalığı riski artırır.',
    ],
    patient: [
      'Çarpıntı, baş dönmesi, bayılma; nabızsız da olabilir.',
      'Atak sürerse dolaşım bozulabilir veya ritim ventriküler fibrilasyona dönüşebilir.',
      'Tedavinin temeli IV magnezyum, potasyum düzeltme ve QT uzatan ilacı kesmektir.',
      'Neden bulunup düzeltilmezse tekrarlar.',
    ],
  ),

  // ───────────── KALP DURMASI ─────────────
  'vf': RhythmDeep(
    how: [
      'Ventriküller düzenli kasılmak yerine titrer: yüzlerce kaotik elektriksel dalga aynı anda dolaşır.',
      'Kalp kan pompalayamaz, nabız ve tansiyon yoktur. Şeritte düzenli QRS yoktur, kaotik bir dalgalanma vardır.',
    ],
    remember: 'Şerit kaotik biçimde titreşiyor ve nabız yok. Şok ve CPR gerekir.',
    causes: [
      'Akut miyokard infarktüsü ve iskemi (en sık neden).',
      'Kardiyomiyopati, kalp yetmezliği, kalıtsal kanal hastalıkları.',
      'Elektrik çarpması, boğulma, ilaç zehirlenmesi, elektrolit bozukluğu.',
      'Ventriküler taşikardinin ventriküler fibrilasyona dönmesi.',
    ],
    patient: [
      'Hasta bilincini kaybeder, normal nefes almaz (en fazla agonal soluk alışlar görülür) ve nabız yoktur: kalp durması.',
      'Her dakikalık gecikme yaşama şansını belirgin biçimde düşürür; erken defibrilasyon hayat kurtarır.',
      'Şoklanabilir ritimdir: asenkron şok, hemen ardından 2 dk CPR.',
    ],
  ),
  'asystole': RhythmDeep(
    how: [
      'Karıncıkların elektriksel olarak uyarıldığını gösteren QRS’leri artık göremezsin. Bazen kulakçıklar kısa süre daha uyarıldığı için tek başına P dalgaları görülebilir.',
      'Düz çizgiyi asistoli olarak yorumlamadan önce elektrotları, kabloları, derivasyonu ve kazancı kontrol et. İnce ventriküler fibrilasyon düz çizgiye benzeyebilir.',
    ],
    remember: 'Nabız yoksa canlandırmayı geciktirme. Ekip CPR’ı sürdürürken bağlantıları ve başka bir derivasyondaki çizgiyi kontrol eder.',
    causes: [
      'Uzun süren hipoksi ve iskemi, ağır asidoz.',
      'Hiperkalemi, hipotermi, ağır hipovolemi.',
      'Zehirlenme ve ilaç aşırı dozu.',
      'Ventriküler fibrilasyon ya da nabızsız elektriksel aktivite gibi başka bir kalp durması ritminin sonlanması.',
    ],
    patient: [
      'Hasta bilinçsiz, nefessiz ve nabızsızdır.',
      'Solunumu değerlendir. Aralıklı, iç çeker gibi agonal solukları normal solunum sanma.',
      'Asistolide şok verilmez. Ekip CPR’ı sürdürür, mümkün olduğunca erken adrenalin verir ve düzeltilebilecek nedenleri araştırır.',
    ],
  ),
  'pea': RhythmDeep(
    how: [
      'Monitörde tek tek QRS’leri seçebilirsin. Ama karıncıklar yeterince güçlü kasılamıyorsa ya da kalbe çok az kan dönüyorsa nabız alamayabilirsin.',
      'Şerit normal görünebilir. Hasta ise kalp durması hâlindedir.',
    ],
    remember: 'Ritim var, nabız yok. Kalp elektrik üretiyor ama kan pompalamıyor.',
    causes: [
      'Ekip düzeltilebilecek nedenleri hatırlamak için H ve T harflerinden yararlanır. Bu harfler nedenlerin İngilizce adlarından gelir.',
      'H grubunda kan hacminin azalması, oksijen eksikliği, kanın fazla asidik hâle gelmesi, potasyumun çok düşmesi veya yükselmesi ve vücut sıcaklığının düşmesi var.',
      'T grubunda basınçlı pnömotoraks ve kalp tamponadı var. İlkinde göğüs boşluğunda biriken hava, ikincisinde kalp zarında biriken sıvı kalbin dolmasını zorlaştırabilir.',
      'Zehirlenmeler, kalbi besleyen bir damarın ya da akciğere kan götüren bir damarın pıhtıyla tıkanması da T grubunda yer alır.',
    ],
    patient: [
      'Hasta bilinçsiz, nefessiz ve nabızsızdır; monitördeki ritim ise düzenli olabilir.',
      'Bu yüzden her monitör ritmini nabız kontrolüyle birlikte değerlendir.',
      'Şok verilmez: kaliteli CPR ve adrenalin, aynı anda neden aranır.',
    ],
  ),
  'agonal': RhythmDeep(
    how: [
      'Karıncıkların elektriksel etkinliği çok azaldığında arada bir geniş, farklı biçimli kompleksler görülebilir.',
      'Bu atımlar etkili kasılma sağlamaz ve nabız vermez; ardından çoğunlukla asistoli gelir.',
    ],
    remember: 'Yavaş, düzensiz ve geniş atımlar var. Nabız alınamıyor.',
    causes: [
      'Kalp durmasından sonra ilerleyen hipoksi ve asidoz.',
      'Ağır şok, zehirlenme, ağır hiperkalemi.',
      'Başarısız resüsitasyonun sonunda.',
    ],
    patient: [
      'Hasta nabızsız ve bilinçsizdir; agonal soluk alışlar (iç çekme gibi) eşlik edebilir.',
      'Bu soluk alışlar normal nefes sayılmaz, kalp durmasının işareti olabilir.',
      'Nabızsız elektriksel aktivite gibi yönetilir: şok yok, CPR ve adrenalin, nedenleri ara.',
    ],
  ),

  // ───────────── AV BLOKLAR ─────────────
  'av1': RhythmDeep(
    how: [
      'Kulakçıkla karıncık arasındaki iletim gecikir. Her P’yi bir QRS izlediği için uyarıların tamamının iletildiğini anlayabilirsin.',
      'PR aralığı 0,20 sn’den uzundur ve her atımda aynıdır.',
    ],
    remember: 'Her P dalgasını bir QRS izler. PR aralığı sabittir ve 5 küçük kareden uzundur.',
    causes: [
      'Yüksek vagal tonus, sporcular.',
      'İlaçlar: beta bloker, kalsiyum kanal blokeri, digoksin, amiodaron.',
      'İnferior miyokard infarktüsü, miyokardit, Lyme hastalığı, kalp ameliyatı.',
      'Yaşla birlikte iletim sisteminin yıpranması.',
    ],
    patient: [
      'Çoğu zaman belirtisizdir ve zararsızdır.',
      'Tek başına tedavi gerekmez; nedeni (ilaç, iskemi) bul.',
      'Üst düzey bloğa ilerleyebilir: özellikle infarkt ya da geniş QRS ile birlikteyse yakından izlenir.',
    ],
  ),
  'mobitz1': RhythmDeep(
    how: [
      'AV düğümü her atımda biraz daha geç iletir: PR her atımda uzar.',
      'Sonunda bir P iletilemez ve QRS düşer. Duraklamadan sonra PR yine kısa başlar, döngü yenilenir.',
    ],
    remember: 'PR uzar, uzar, uzar. Sonra bir QRS düşer. Bu, Wenckebach örüntüsü.',
    causes: [
      'Yüksek vagal tonus, uyku, sporcular.',
      'İlaçlar: beta bloker, kalsiyum kanal blokeri, digoksin.',
      'İnferior miyokard infarktüsü.',
      'Miyokardit, kalp ameliyatı sonrası.',
    ],
    patient: [
      'Çoğu zaman belirtisizdir. Blok AV düğümü düzeyindedir ve genellikle iyi huyludur.',
      'Baş dönmesi, bayılma veya başka bir belirti varsa ne zaman ortaya çıktığını blokla karşılaştır.',
      'Belirtili ya da yavaşsa bradikardi gibi yönetilir; nedeni düzelt.',
    ],
  ),
  'mobitz2': RhythmDeep(
    how: [
      'İletim kusuru AV düğümünün altındadır (His-Purkinje sistemi).',
      'PR aralığı sabittir, ama ansızın bir P iletilmez ve QRS düşer. Öncesinde PR uzaması uyarı vermez.',
    ],
    remember: 'PR aralığı sabit kalır. Bir QRS aniden düşer.',
    causes: [
      'Anterior miyokard infarktüsü ve iletim sistemi hasarı.',
      'İletim sisteminin yaşa bağlı dejenerasyonu.',
      'Kalp ameliyatı, miyokardit, seyrek olarak ilaç etkisi.',
    ],
    patient: [
      'Her an tam bloğa ve asistoliye ilerleyebilir: tehlikeli bir bloktur.',
      'Belirti varsa ya da hasta kararsızsa transkutanöz pacing hazırla. Atropin bu düzeyde etkisiz olabilir, bloğu kötüleştirebilir.',
      'Çoğu zaman kalıcı pacemaker gerekir.',
    ],
  ),
  'av2to1': RhythmDeep(
    how: [
      'Her ikinci P iletilir: iki P için bir QRS vardır. İletilen atımlarda PR sabittir.',
      'Art arda iki iletilen atım olmadığı için PR’nin uzayıp uzamadığı görülemez: bloğun Mobitz 1 mi Mobitz 2 mi olduğu şeritten kesin ayırt edilemez.',
    ],
    remember: 'İki P dalgasına bir QRS düşer. P dalgalarının yarısı iletilir.',
    causes: [
      'Mobitz 1 nedenleri: vagal tonus, ilaçlar, inferior infarkt.',
      'Mobitz 2 nedenleri: anterior infarkt, iletim sistemi hastalığı.',
    ],
    patient: [
      'QRS darsa blok genellikle AV düğümü düzeyindedir. QRS genişse His-Purkinje düzeyi daha olasıdır ve daha tehlikelidir.',
      'Hız yavaşsa belirti oluşur: baş dönmesi, hipotansiyon, bilinç bulanıklığı.',
      'Tür belirsizse ve hasta kararsızsa pacing hazırlığı yap.',
    ],
  ),
  'av3': RhythmDeep(
    how: [
      'Atriyumlarla ventrikül arasındaki iletim tamamen kesilmiştir.',
      'Atriyum kendi hızında çalışır (P’ler), ventrikül kendi kaçış ritmini üretir (QRS’ler). İkisi birbirinden bağımsızdır, PR sabit değildir.',
      'P’ler QRS’lerin arasında rastgele gezinir: buna AV disosiyasyon denir.',
    ],
    remember: 'P dalgaları ve QRS’ler kendi düzeninde ilerler. Birbirleriyle ilişkili değildir.',
    causes: [
      'İnferior ya da anterior miyokard infarktüsü.',
      'İletim sisteminin yaşa bağlı fibrozisi (en sık kronik neden).',
      'İlaç zehirlenmesi: beta bloker, kalsiyum kanal blokeri, digoksin.',
      'Kalp ameliyatı, miyokardit, Lyme hastalığı, doğuştan.',
    ],
    patient: [
      'Kaçış hızı düşük olduğu için hasta çoğunlukla belirtilidir: bayılma, hipotansiyon, nefes darlığı.',
      'Kaçış ritmi geniş ve yavaşsa kararsızlık riski yüksektir.',
      'Belirti varsa transkutanöz pacing; atropin çoğu zaman etkisizdir.',
      'Kalıcı pacemaker çoğu zaman gerekir.',
    ],
  ),
  'paced': RhythmDeep(
    how: [
      'Kalp pili ventriküle (ya da atriyuma) çok kısa bir elektrik darbesi gönderir. Şeritte bu darbe ince, dik bir çizgi olarak görülür: pacing spike.',
      'Spike’ın ardından gelen QRS çoğu zaman geniştir, çünkü uyarı normal yoldan değil pil elektrotundan yayılır.',
    ],
    remember: 'Uyarı çizgisinden sonra QRS görünüyorsa yakalama var. QRS görünmüyorsa yakalama yok.',
    causes: [
      'Hastalıklı sinüs sendromu, tam AV blok ve diğer bradikardi nedenleri.',
      'Geçici pacing: akut infarkt, kalp ameliyatı, ilaç zehirlenmesi.',
      'Kalıcı pacemaker: yavaş nabız ya da iletim bozukluğu.',
    ],
    patient: [
      'Pil çalışıyorsa her spike’ı bir QRS izler (yakalama).',
      'Spike var ama QRS yoksa yakalama kaybı var: pil enerjisi, elektrot ve kabloları kontrol et; hasta kararsızsa acil yaklaşım gerekir.',
      'Elektriksel yakalama, mekanik yakalamayı garanti etmez: nabzı elle kontrol et.',
    ],
  ),
};
