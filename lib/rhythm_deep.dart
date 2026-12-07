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
      'Sinüs düğümü düzenli aralıklarla uyarı üretir ve uyarı normal yoldan iner: atriyumlar, AV düğümü, His demeti, dallar, Purkinje lifleri.',
      'Her basamak zamanında ve sırayla çalıştığı için şerit düzenli ve temizdir: P, ardından dar bir QRS, ardından T.',
    ],
    remember: 'Her P dalgasını bir QRS izler. Her QRS’nin önünde bir P dalgası vardır. Diğer bütün ritimler bunun bozulmuş hâlidir.',
    causesTitle: 'Ne zaman görülür?',
    causes: [
      'Sağlıklı kalpte dinlenirken görülen normal ritimdir.',
      'Hızı yaş, uyku, efor ve sinir sistemi dengesi belirler; bu aralıkta (60-100/dk) kalması normaldir.',
    ],
    patient: [
      'Hasta çoğunlukla belirtisizdir.',
      'Monitörde normal ritim görmek nabız olduğunu garanti etmez: nabzı elinle kontrol et, nabızsız elektriksel aktiviteyi unutma.',
      'Ritim normal olduğu hâlde hasta kötüyse sorun kalbin elektriğinde değil başka yerdedir: solunum, kanama, kan şekeri.',
    ],
  ),
  'sinBrady': RhythmDeep(
    how: [
      'Sinüs düğümü normalden yavaş uyarı üretir (dakikada 60’tan az), ama uyarı yine doğru yoldan iner.',
      'Bu yüzden şerit normal sinüs ritmine benzer: P var, PR normal, QRS dar. Tek fark, atımlar arasındaki mesafenin uzun olmasıdır.',
    ],
    remember: 'Ritim yavaş ama düzenli. P dalgası var, PR normal ve QRS dar. Tek fark hız.',
    causes: [
      'Sporcular ve uyku: vagal tonus yüksektir.',
      'İlaçlar: beta bloker, kalsiyum kanal blokeri, digoksin.',
      'Hipotermi, hipotiroidi, kafa içi basınç artışı.',
      'İnferior miyokart enfarktüsü ve hastalıklı sinüs sendromu.',
    ],
    patient: [
      'Belirti yoksa çoğu zaman tedavi gerekmez.',
      'Belirti varsa: baş dönmesi, halsizlik, bayılma, göğüs ağrısı, nefes darlığı, hipotansiyon.',
      'Asıl soru hızın kendisi değil, hastanın kararlı mı kararsız mı olduğudur.',
    ],
  ),
  'sinTachy': RhythmDeep(
    how: [
      'Sinüs düğümü, vücudun artan ihtiyacına yanıt olarak hızlanır: ağrı, ateş, kanama, korku.',
      'Hız yavaş yavaş artar, neden ortadan kalkınca yine yavaş yavaş düşer. Ani başlayıp ani bitmez.',
    ],
    remember: 'Sinüs taşikardisi bir belirti. Önce hız artışının nedenini ara.',
    causes: [
      'Ateş, ağrı, anksiyete, efor.',
      'Kanama, dehidratasyon, hipovolemi, şok.',
      'Hipoksi, pulmoner emboli, anemi.',
      'Hipertiroidi, kafein, nikotin ve uyarıcı ilaç ya da madde kullanımı.',
    ],
    patient: [
      'Hasta çoğunlukla altta yatan sorunun belirtilerini gösterir: ateş, ağrı, soluk ve soğuk cilt.',
      'Hızlı nabız kanamalı hastada ilk uyarı olabilir: hızı bastırmak şokun belirtisini gizler.',
      'Dinlenen erişkinde hız nadiren 150’yi aşar; aşıyorsa supraventriküler taşikardiyi ya da atriyal flutter’ı düşün.',
    ],
  ),
  'sinArr': RhythmDeep(
    how: [
      'Nefes alınca vagal tonus azalır ve sinüs düğümü hızlanır; nefes verilince vagal tonus artar ve yavaşlar.',
      'Sonuç, nefesle birlikte kısalıp uzayan R-R aralıklarıdır. P dalgaları hep aynı şekildedir.',
    ],
    remember: 'Nefes alırken hız artar, verirken azalır. P dalgalarının şekli değişmez.',
    causes: [
      'Genç ve sağlıklı kişilerde, özellikle çocuklarda sık görülür.',
      'Uykuda ve dinlenirken belirginleşir.',
      'Yaşla ve kalp hastalığıyla birlikte azalır.',
    ],
    patient: [
      'Belirtisizdir, hasta fark etmez.',
      'Hastalık değil, sağlıklı vagal tonusun işaretidir.',
      'Önemli olan atriyal fibrilasyonla karıştırmamaktır: atriyal fibrilasyon sanılırsa gereksiz tedavi başlanabilir.',
    ],
  ),
  'sinPause': RhythmDeep(
    how: [
      'Sinüs düğümü bir süre uyarı üretmez. Bu yüzden şeritte ne P ne QRS olan düz bir boşluk kalır.',
      'Boşluk, normal P-P aralığının tam katı değildir; tam kat olsaydı sinüs bloğu denirdi.',
      'Boşlukta alttaki bir odak (örneğin AV düğümü) devreye girerse P’siz bir kaçış atımı görülür.',
    ],
    remember: 'Şeritteki duraklamada ne P dalgası ne de QRS görünür.',
    causes: [
      'Hastalıklı sinüs sendromu, özellikle yaşlılarda.',
      'Aşırı vagal tonus: uyku, kusma, öksürük, sporcu.',
      'İlaçlar: beta bloker, kalsiyum kanal blokeri, digoksin, amiodaron.',
      'İnferior miyokart enfarktüsü, hipoksi, hiperkalemi.',
    ],
    patient: [
      'Kısa duraklamalar belirtisiz olabilir.',
      'Uzun duraklamada baş dönmesi, göz kararması ve bayılma (senkop) görülür.',
      'Tekrarlayan duraklama ya da belirtiler kalıcı kalp pili değerlendirmesi gerektirebilir.',
    ],
  ),

  // ───────────── ATRİYAL ─────────────
  'pac': RhythmDeep(
    how: [
      'Atriyumda sinüs düğümü dışındaki bir odak, sıradaki atımı beklenenden erken başlatır.',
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
      'Uyarıyı üreten merkez atımdan atıma sinüs düğümü, atriyum ve AV düğümü arasında yer değiştirir.',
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
      'Hız 100’ü aşarsa adı multifokal atriyal taşikardi olur: iki ritmin asıl farkı hızdır.',
      'Ritim için ilaç gerekmez; varsa altta yatan akciğer hastalığı tedavi edilir.',
    ],
  ),
  'mat': RhythmDeep(
    how: [
      'Atriyumdaki en az üç ayrı odak kontrolsüzce uyarı üretir.',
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
      'Atriyumda sinüs düğümü dışındaki tek bir odak hızlı ve düzenli uyarı üretir (150-250/dk).',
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
      'AV düğümü bu uyarıların yalnızca bir kısmını ventriküllere geçirir ve geçiş rastgeledir: R-R aralıkları tamamen düzensizdir.',
    ],
    remember: 'Aralıklar rastgele, P dalgası yok ve taban çizgisi titrek.',
    causes: [
      'İleri yaş, hipertansiyon, kalp yetmezliği, kapak hastalığı (özellikle mitral).',
      'Hipertiroidi, uyku apnesi, obezite, aşırı alkol.',
      'Akut tetikleyiciler: enfeksiyon, sepsis, ameliyat, kalp cerrahisi, elektrolit bozukluğu.',
    ],
    patient: [
      'Çarpıntı, halsizlik, nefes darlığı, baş dönmesi olabilir; bazı hastalarda belirti yoktur.',
      'Atriyum kasılmadığı için kan durgunlaşıp pıhtı oluşturabilir ve inme riski artar: antikoagülasyon kararı önemlidir.',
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
      'Kronik obstrüktif akciğer hastalığı, pulmoner emboli.',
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
      'Devre ani başlar, ani biter. P dalgaları çoğunlukla QRS’nin içine ya da hemen arkasına gömülür, bu yüzden görünmez.',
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
      'Sinüs düğümü susunca ya da çok yavaşlayınca uyarıyı AV düğümü ve çevresi üretmeye başlar. Buna kaçış ritmi denir; hız dakikada 40-60’tır.',
      'Uyarı hem atriyumlara geriye hem ventriküllere ileriye gider. Bu yüzden P dalgası yoktur, ters olur ya da QRS’nin hemen arkasında görünür.',
    ],
    remember: 'Hız 40-60 ve QRS dar. P dalgası yok ya da ters. AV düğümü devrede.',
    causes: [
      'Sinüs düğümü baskılayan ilaçlar: beta bloker, kalsiyum kanal blokeri, digoksin.',
      'İnferior miyokart enfarktüsü, kalp ameliyatı sonrası.',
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
      'Uyarı kavşaktan hem yukarı hem aşağı gittiği için P dalgası ters olur ya da hiç görünmez; QRS’nin içinde ya da hemen arkasında yer alır. QRS dardır.',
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
      'AV düğümü çevresindeki odak kendi doğal hızından (40-60) daha hızlı uyarı üretir: dakikada 60-100.',
      'Sinüs düğümünün hızıyla yarışır ve ritmi ele geçirir. P dalgası yine yok, ters ya da QRS’nin hemen arkasındadır.',
    ],
    remember: 'Nodal ritim görünümü var. Hız normal aralıkta, 60-100/dk.',
    causes: [
      'Digoksin toksisitesi klasik bir nedendir.',
      'İnferior miyokart enfarktüsü, kalp ameliyatı sonrası, miyokardit.',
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
      'Ventriküllerden biri, sinüs düğümünün beklemediği anda erken bir uyarı üretir.',
      'Uyarı normal iletim yolunu kullanmadığı için kas içinde yavaş yayılır: QRS geniş ve bozuk şekillidir, T dalgası ters yöndedir ve önünde P yoktur.',
      'Ardından çoğunlukla bir duraklama gelir: kalp bir sonraki normal atım için dinlenir.',
    ],
    remember: 'QRS erken gelir, geniştir ve şekli farklıdır. Önünde P dalgası yok, ardından duraklama gelir.',
    causes: [
      'Kafein, alkol, nikotin, stres, uykusuzluk.',
      'Elektrolit bozukluğu: hipokalemi, hipomagnezemi.',
      'İskemi, miyokart enfarktüsü, kalp yetmezliği, kardiyomiyopati.',
      'Digoksin ve diğer ilaçlar, hipoksi.',
    ],
    patient: [
      'Çoğu kişide belirtisizdir ya da kalbin atlaması gibi hissedilir.',
      'Yapısal kalp hastalığı olmayan kişide çoğu zaman zararsızdır.',
      'Akut miyokart enfarktüsü ya da kalp hastalığı varken sık, çok odaklı, çift ya da art arda gelen ventriküler erken atımlar ventriküler taşikardi ve fibrilasyon habercisi olabilir: elektrolitlere ve iskemiye bak.',
    ],
  ),
  'bigeminy': RhythmDeep(
    how: [
      'Her normal atımı erken gelen geniş bir atım (ventriküler erken atım) izler: normal, erken, normal, erken.',
      'Erken gelen atımda kalp yeterince dolmaz; bu yüzden elle alınan nabız, monitördeki hızdan düşük çıkabilir.',
    ],
    remember: 'Bir normal atım, bir erken ve geniş atım. Bu ikili sıra tekrarlanır.',
    causes: [
      'Ventriküler erken atım nedenlerinin aynısı: kafein, elektrolit bozukluğu, iskemi.',
      'Digoksin toksisitesi klasik bir nedendir.',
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
      'Her iki normal atımdan sonra erken gelen geniş bir atım (ventriküler erken atım) gelir: normal, normal, erken.',
      'Desen üçlü gruplar hâlinde tekrarlar. Mekanizma bigemini ile aynıdır, yalnızca erken geniş atımlar daha seyrektir.',
    ],
    remember: 'İki normal atımı bir erken, geniş atım izler. Bu üçlü sıra tekrarlanır.',
    causes: [
      'Ventriküler erken atım nedenlerinin aynısı: kafein, elektrolit bozukluğu, iskemi.',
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
    remember: 'Art arda en az üç geniş QRS görürsün. Kısa ventriküler taşikardi salvosu 30 saniyeden kısa sürer.',
    causes: [
      'İskemi, miyokart enfarktüsü, kalp yetmezliği, kardiyomiyopati.',
      'Elektrolit bozukluğu: potasyum, magnezyum.',
      'İlaçlar ve uyarıcı maddeler.',
      'Yapısal olarak normal kalpte de görülebilir.',
    ],
    patient: [
      'Çoğu zaman belirtisizdir ya da kısa süreli çarpıntı ve baş dönmesi yapar.',
      'Kalp hastası olan kişide sürekli ventriküler taşikardiye dönüş riski daha önemlidir.',
      'Belirtili hastada ya da kalp hastalığı varsa izlem, elektrolit düzeltme ve uzman değerlendirmesi gerekir.',
    ],
  ),
  'idio': RhythmDeep(
    how: [
      'Atriyum ve kavşak susunca ventriküller kendi kaçış ritmini üstlenir: dakikada 20-40 atım.',
      'Uyarı normal yoldan inmediği için QRS geniştir. P dalgası yoktur. Bu, kalbin son yedek sistemidir.',
    ],
    remember: 'QRS geniş, P dalgası yok ve hız 20-40. Kalbin son yedek motoru devrede.',
    causes: [
      'Tam AV blok ve ağır bradikardi.',
      'Ağır iskemi, miyokart enfarktüsü, hiperkalemi.',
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
      'Ventriküldeki odak kendi doğal hızından (20-40) daha hızlı uyarı üretir: dakikada 40-100. Ventriküler taşikardiden yavaştır.',
      'Sinüs düğümü bu odaktan daha yavaşsa ritim ventriküle geçer; sinüs düğümü hızlanınca ritmi geri alır. Bu yüzden ritim kendiliğinden başlar ve biter.',
    ],
    remember: 'Ventriküler taşikardiye benzeyen geniş QRS’ler var. Hız 100 civarında ya da daha düşük.',
    causes: [
      'Reperfüzyon: miyokart enfarktüsü sonrası tıkalı damar açıldığında klasik bir işarettir.',
      'Digoksin toksisitesi, kalp hastalığı.',
      'Sağlıklı kişide de görülebilir.',
    ],
    patient: [
      'Çoğu zaman belirtisizdir ve kendini sınırlar.',
      'Ventriküler taşikardiden hızıyla ayrılır: yavaştır ve kısa sürer.',
      'Genelde tedavi gerekmez, nedeni izlenir. Hasta kararsızsa ya da ritim ventriküler taşikardiye dönerse ventriküler taşikardi gibi yönetilir.',
    ],
  ),
  'vt': RhythmDeep(
    how: [
      'Ventriküldeki bir odak ya da kısır döngü (re-entry) çok hızlı ve düzenli uyarı üretir, genellikle dakikada 150-250.',
      'Uyarı kas içinde yavaş yayıldığı için QRS geniştir. Atriyum ritme uymaz; P dalgaları çoğunlukla görünmez, görünürse QRS ile ilişkisizdir.',
    ],
    remember: 'Hızlı ve düzenli bir ritimde geniş QRS görürsen aksi kanıtlanana kadar ventriküler taşikardiyi düşün.',
    causes: [
      'Yaralı (skarlı) kalp kası: eski miyokart enfarktüsü, kardiyomiyopati.',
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
      'Akut iskemi ya da miyokart enfarktüsü (QT genellikle normal).',
      'Kalıtsal kanal hastalıkları, kardiyomiyopati.',
      'QT uzamışsa torsades nedenleri: QT uzatan ilaçlar, potasyum ve magnezyum düşüklüğü.',
    ],
    patient: [
      'Hızla ventriküler fibrilasyona dönebilir.',
      'Nabızsız ya da kararsızsa asenkron şok verilir.',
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
      'Nabızsız ya da kararsızsa asenkron şok.',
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
      'Akut miyokart enfarktüsü ve iskemi (en sık neden).',
      'Kardiyomiyopati, kalp yetmezliği, kalıtsal kanal hastalıkları.',
      'Elektrik çarpması, boğulma, ilaç zehirlenmesi, elektrolit bozukluğu.',
      'Ventriküler taşikardinin ventriküler fibrilasyona dönmesi.',
    ],
    patient: [
      'Hasta bilincini kaybeder, normal nefes almaz (en fazla ağonal soluk alışlar görülür) ve nabız yoktur: kalp durması.',
      'Her dakikalık gecikme yaşama şansını belirgin biçimde düşürür; erken defibrilasyon hayat kurtarır.',
      'Şoklanabilir ritimdir: asenkron şok, hemen ardından 2 dk CPR.',
    ],
  ),
  'asystole': RhythmDeep(
    how: [
      'Kalpte elektriksel aktivite kalmamıştır: kalp ne uyarı üretir ne kasılır.',
      'Şeritte düz ya da hafif dalgalı bir çizgi görülür.',
    ],
    remember: 'Düz çizgiyi önce doğrula. Ardından CPR ve adrenalin.',
    causes: [
      'Uzun süren hipoksi ve iskemi, ağır asidoz.',
      'Hiperkalemi, hipotermi, ağır hipovolemi.',
      'Zehirlenme ve ilaç aşırı dozu.',
      'Ventriküler fibrilasyon ya da nabızsız elektriksel aktivite gibi başka bir kalp durması ritminin sonlanması.',
    ],
    patient: [
      'Hasta bilinçsiz, nefessiz ve nabızsızdır.',
      'Düz çizgiyi görünce önce doğrula: kablolar, derivasyon, kazanç (gain) ve elektrotlar kontrol edilir; ince ventriküler fibrilasyon düz çizgiye benzeyebilir.',
      'Şok verilmez: kaliteli CPR ve adrenalin, nedenleri ara (H’ler ve T’ler).',
    ],
  ),
  'pea': RhythmDeep(
    how: [
      'Monitörde elektriksel olarak düzenli bir ritim vardır ama kalp etkili kasılmaz ya da kan dolaşımını sağlayamaz; nabız yoktur.',
      'Şerit normal görünebilir. Hasta ise kalp durması hâlindedir.',
    ],
    remember: 'Ritim var, nabız yok. Kalp elektrik üretiyor ama kan pompalamıyor.',
    causes: [
      'H’ler: hipovolemi, hipoksi, hidrojen iyonu (asidoz), hipo ya da hiperkalemi, hipotermi.',
      'T’ler: tansiyon pnömotoraks, tamponad, toksinler, tromboz (pulmoner ya da koroner).',
      'Nabızsız elektriksel aktivitede hayat, bu geri döndürülebilir nedenin bulunup tedavi edilmesine bağlıdır.',
    ],
    patient: [
      'Hasta bilinçsiz, nefessiz ve nabızsızdır; monitördeki ritim ise düzenli olabilir.',
      'Bu yüzden her monitör ritmini nabız kontrolüyle birlikte değerlendir.',
      'Şok verilmez: kaliteli CPR ve adrenalin, aynı anda neden aranır.',
    ],
  ),
  'agonal': RhythmDeep(
    how: [
      'Ölmekte olan kalp, çok yavaş, düzensiz, geniş ve şekli bozuk birkaç atım üretir.',
      'Bu atımlar etkili kasılma sağlamaz ve nabız vermez; ardından çoğunlukla asistoli gelir.',
    ],
    remember: 'Yavaş, düzensiz ve geniş atımlar var. Nabız alınamıyor.',
    causes: [
      'Kalp durmasından sonra ilerleyen hipoksi ve asidoz.',
      'Ağır şok, zehirlenme, ağır hiperkalemi.',
      'Başarısız resüsitasyonun sonunda.',
    ],
    patient: [
      'Hasta nabızsız ve bilinçsizdir; ağonal soluk alışlar (iç çekme gibi) eşlik edebilir.',
      'Bu soluk alışlar normal nefes sayılmaz, kalp durmasının işareti olabilir.',
      'Nabızsız elektriksel aktivite gibi yönetilir: şok yok, CPR ve adrenalin, nedenleri ara.',
    ],
  ),

  // ───────────── AV BLOKLAR ─────────────
  'av1': RhythmDeep(
    how: [
      'Uyarı AV düğümünde yavaşlar ama hiçbir atım kaybolmaz: her P’yi bir QRS izler.',
      'PR aralığı 0,20 sn’den uzundur ve her atımda aynıdır.',
    ],
    remember: 'Her P dalgasını bir QRS izler. PR aralığı sabittir ve 5 küçük kareden uzundur.',
    causes: [
      'Yüksek vagal tonus, sporcular.',
      'İlaçlar: beta bloker, kalsiyum kanal blokeri, digoksin, amiodaron.',
      'İnferior miyokart enfarktüsü, miyokardit, Lyme hastalığı, kalp ameliyatı.',
      'Yaşla birlikte iletim sisteminin yıpranması.',
    ],
    patient: [
      'Çoğu zaman belirtisizdir ve zararsızdır.',
      'Tek başına tedavi gerekmez; nedeni (ilaç, iskemi) bul.',
      'Üst düzey bloğa ilerleyebilir: özellikle miyokart enfarktüsü ya da geniş QRS ile birlikteyse yakından izlenir.',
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
      'İnferior miyokart enfarktüsü.',
      'Miyokardit, kalp ameliyatı sonrası.',
    ],
    patient: [
      'Çoğu zaman belirtisizdir. Blok AV düğümü düzeyindedir ve genellikle iyi huyludur.',
      'QRS dardır ve nadiren tam bloğa ilerler.',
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
      'Anterior miyokart enfarktüsü ve iletim sistemi hasarı.',
      'İletim sisteminin yaşa bağlı dejenerasyonu.',
      'Kalp ameliyatı, miyokardit, seyrek olarak ilaç etkisi.',
    ],
    patient: [
      'Her an tam bloğa ve asistoliye ilerleyebilir: tehlikeli bir bloktur.',
      'Belirti varsa ya da hasta kararsızsa transkutan pacing hazırla. Atropin bu düzeyde etkisiz olabilir, bloğu kötüleştirebilir.',
      'Çoğu zaman kalıcı kalp pili gerekir.',
    ],
  ),
  'av2to1': RhythmDeep(
    how: [
      'Her ikinci P iletilir: iki P için bir QRS vardır. İletilen atımlarda PR sabittir.',
      'Art arda iki iletilen atım olmadığı için PR’nin uzayıp uzamadığı görülemez: bloğun Mobitz 1 mi Mobitz 2 mi olduğu şeritten kesin ayırt edilemez.',
    ],
    remember: 'İki P dalgasına bir QRS düşer. P dalgalarının yarısı iletilir.',
    causes: [
      'Mobitz 1 nedenleri: vagal tonus, ilaçlar, inferior miyokart enfarktüsü.',
      'Mobitz 2 nedenleri: anterior miyokart enfarktüsü, iletim sistemi hastalığı.',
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
      'İnferior ya da anterior miyokart enfarktüsü.',
      'İletim sisteminin yaşa bağlı fibrozisi (en sık kronik neden).',
      'İlaç zehirlenmesi: beta bloker, kalsiyum kanal blokeri, digoksin.',
      'Kalp ameliyatı, miyokardit, Lyme hastalığı, doğuştan.',
    ],
    patient: [
      'Kaçış hızı düşük olduğu için hasta çoğunlukla belirtilidir: bayılma, hipotansiyon, nefes darlığı.',
      'Kaçış ritmi geniş ve yavaşsa kararsızlık riski yüksektir.',
      'Belirti varsa transkutan pacing; atropin çoğu zaman etkisizdir.',
      'Kalıcı kalp pili çoğu zaman gerekir.',
    ],
  ),
  'paced': RhythmDeep(
    how: [
      'Kalp pili ventriküle (ya da atriyuma) çok kısa bir elektrik darbesi gönderir. Şeritte bu darbe ince, dik bir çizgi olarak görülür: uyarı çizgisi (spike).',
      'Uyarı çizgisinin ardından gelen QRS çoğu zaman geniştir, çünkü uyarı normal yoldan değil pilin elektrotundan yayılır.',
    ],
    remember: 'Uyarı çizgisinden sonra QRS görünüyorsa yakalama var. QRS görünmüyorsa yakalama yok.',
    causes: [
      'Hastalıklı sinüs sendromu, tam AV blok ve diğer bradikardi nedenleri.',
      'Geçici pacing: akut miyokart enfarktüsü, kalp ameliyatı, ilaç zehirlenmesi.',
      'Kalıcı kalp pili: yavaş nabız ya da iletim bozukluğu.',
    ],
    patient: [
      'Pil düzgün çalışıyorsa her uyarı çizgisini bir QRS izler (yakalama).',
      'Uyarı çizgisi var ama QRS yoksa yakalama kaybı vardır: pilin enerjisi, elektrot ve kablolar kontrol edilmeli; hasta kararsızsa acil müdahale gerekir.',
      'Elektriksel yakalama, mekanik yakalamayı garanti etmez: nabzı elle kontrol et.',
    ],
  ),
};
