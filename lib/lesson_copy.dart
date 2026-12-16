import 'l10n.dart';
import 'lesson_translations.dart';

typedef LessonCopy = ({
  String marrow,
  String predict,
  String pac,
  String pjc,
  String pvc,
});

LessonCopy get lessonCopy => lessonCopies[Lang.i.code] ?? lessonCopies['en']!;

const lessonCopies = <String, LessonCopy>{
  'tr': (
    marrow:
        'Şimdi yolu tersinden hatırla. Akciğerlere giden kan en son hangi odacıktan geçti? Sağ karıncıktan.',
    predict: 'Önce şeride bak. Her adımda ne gördüğünü söyle, sonra açıklamayla karşılaştır.',
    pac: 'Atriyal erken atım (atriyal ekstrasistol)',
    pjc: 'Kavşak kaynaklı erken atım (kavşak ekstrasistolü)',
    pvc: 'Ventriküler erken atım (ventriküler ekstrasistol)',
  ),
  'en': (
    marrow: 'Trace the blood back from the lungs. Which chamber sent it there? The right ventricle.',
    predict: 'Take a look at the strip first. Say what you see, then check each step.',
    pac: 'Atrial premature beat',
    pjc: 'Premature junctional beat',
    pvc: 'Ventricular premature beat',
  ),
  'de': (
    marrow: 'Geh den Weg des Blutes von der Lunge aus zurück. Welche Herzkammer hat es dorthin gepumpt? Die rechte.',
    predict: 'Schau dir erst den Streifen an. Was fällt dir auf? Vergleiche dann Schritt für Schritt.',
    pac: 'Vorhofextrasystole',
    pjc: 'Junktionale Extrasystole',
    pvc: 'Ventrikuläre Extrasystole',
  ),
  'fr': (
    marrow: 'Remonte le trajet du sang depuis les poumons. Quelle cavité l’a envoyé là-bas ? Le ventricule droit.',
    predict: 'Regarde le tracé. Que remarques-tu ? Vérifie ensuite tes observations étape par étape.',
    pac: 'Extrasystole auriculaire',
    pjc: 'Extrasystole jonctionnelle',
    pvc: 'Extrasystole ventriculaire',
  ),
  'es': (
    marrow: 'Si sigues el recorrido de la sangre hacia atrás desde los pulmones, ¿a qué cavidad llegas? Al ventrículo derecho.',
    predict: 'Mira la tira y di qué ves. Luego comprueba cada paso.',
    pac: 'Extrasístole auricular',
    pjc: 'Extrasístole de la unión AV',
    pvc: 'Extrasístole ventricular',
  ),
  'ar': (
    marrow: 'تتبّع مسار الدم بالعكس بدءًا من الرئتين. أي حجرة ضخّت الدم إليهما؟ البطين الأيمن.',
    predict: 'ألقِ نظرة على الشريط. ماذا تلاحظ؟ راجع ملاحظاتك بعد ذلك خطوة بخطوة.',
    pac: 'ضربة أذينية مبكرة',
    pjc: 'ضربة وصلية مبكرة',
    pvc: 'ضربة بطينية مبكرة',
  ),
  'hi': (
    marrow: 'फेफड़ों तक पहुँचे खून का रास्ता उल्टी दिशा में सोचो। दिल के किस हिस्से ने उसे वहाँ भेजा था? दाएँ निलय ने।',
    predict: 'पहले स्ट्रिप देखो। क्या दिख रहा है? अब एक-एक करके अपने जवाब मिलाओ।',
    pac: 'समय से पहले आलिंद की धड़कन',
    pjc: 'समय से पहले जंक्शनल धड़कन',
    pvc: 'समय से पहले निलय की धड़कन',
  ),
  'id': (
    marrow: 'Coba telusuri aliran darah dari paru-paru ke belakang. Ruang jantung mana yang memompa darah ke sana? Ventrikel kanan.',
    predict: 'Lihat dulu rekamannya. Apa yang kamu perhatikan? Sekarang cocokkan satu per satu.',
    pac: 'Denyut atrium prematur',
    pjc: 'Denyut junctional prematur',
    pvc: 'Denyut ventrikel prematur',
  ),
  'it': (
    marrow: 'Ripercorri a ritroso il tragitto del sangue dai polmoni. Quale cavità lo ha spinto fin lì? Il ventricolo destro.',
    predict: 'Guarda il tracciato. Che cosa noti? Poi verifica un passaggio alla volta.',
    pac: 'Extrasistole atriale',
    pjc: 'Extrasistole giunzionale',
    pvc: 'Extrasistole ventricolare',
  ),
  'ja': (
    marrow: '肺に届いた血液の流れを逆にたどってみましょう。どこから送り出されましたか？ 右心室ですね。',
    predict: 'まず波形を見て、気づいたことを言葉にしてみましょう。そのあとで一つずつ確認します。',
    pac: '心房性期外収縮',
    pjc: '房室接合部性期外収縮',
    pvc: '心室性期外収縮',
  ),
  'ko': (
    marrow: '폐에 도착한 혈액의 흐름을 거꾸로 따라가 볼까요? 어디서 혈액을 보냈나요? 바로 우심실이에요.',
    predict: '먼저 심전도를 보고 눈에 띄는 점을 말해 보세요. 그런 다음 하나씩 확인해 봐요.',
    pac: '심방 조기 박동',
    pjc: '방실 접합부 조기 박동',
    pvc: '심실 조기 박동',
  ),
  'nl': (
    marrow: 'Volg de weg van het bloed terug vanaf de longen. Welke kamer pompte het daarheen? De rechterkamer.',
    predict: 'Kijk eerst naar de ritmestrook. Wat valt je op? Loop daarna de stappen langs.',
    pac: 'Atriale extrasystole',
    pjc: 'Junctionele extrasystole',
    pvc: 'Ventriculaire extrasystole',
  ),
  'pl': (
    marrow: 'Prześledź drogę krwi od płuc wstecz. Która komora ją tam wypompowała? Prawa.',
    predict: 'Spójrz na zapis. Co widzisz? Teraz sprawdź swoje obserwacje krok po kroku.',
    pac: 'Przedwczesne pobudzenie przedsionkowe',
    pjc: 'Przedwczesne pobudzenie z łącza AV',
    pvc: 'Przedwczesne pobudzenie komorowe',
  ),
  'pt-BR': (
    marrow: 'Faça o caminho de volta a partir dos pulmões. De onde saiu o sangue que chegou lá? Do ventrículo direito.',
    predict: 'Olhe o traçado. O que chamou sua atenção? Agora confira cada etapa.',
    pac: 'Extrassístole atrial',
    pjc: 'Extrassístole juncional',
    pvc: 'Extrassístole ventricular',
  ),
  'ru': (
    marrow: 'Проследи путь крови от лёгких в обратную сторону. Из какой камеры она туда попала? Из правого желудочка.',
    predict: 'Посмотри на ленту. Что бросается в глаза? Теперь сверь свои наблюдения по шагам.',
    pac: 'Предсердная экстрасистола',
    pjc: 'Экстрасистола из АВ-соединения',
    pvc: 'Желудочковая экстрасистола',
  ),
  'sv': (
    marrow: 'Följ blodets väg bakåt från lungorna. Vilken kammare pumpade dit blodet? Höger kammare.',
    predict: 'Titta först på EKG-remsan. Vad ser du? Gå sedan igenom ett steg i taget.',
    pac: 'Förmaksextraslag',
    pjc: 'Nodalt extraslag',
    pvc: 'Kammarextraslag',
  ),
  'zh-Hans': (
    marrow: '从肺往回想一想，血液是从哪个心腔泵过来的？是右心室。',
    predict: '先看看这段心电图，说说你发现了什么，再逐项核对。',
    pac: '房性早搏',
    pjc: '交界性早搏',
    pvc: '室性早搏',
  ),
  'zh-Hant': (
    marrow: '從肺往回想一想，血液是從哪個心腔打過來的？是右心室。',
    predict: '先看看這段心電圖，說說你注意到什麼，再一項一項核對。',
    pac: '心房早期收縮',
    pjc: '交界性早期收縮',
    pvc: '心室早期收縮',
  ),
  // Draft languages are available only through the locale review entry point.
  'bn': (
    marrow:
        'এবার পথটি উল্টো দিক থেকে মনে করুন। ফুসফুসে যাওয়া রক্ত শেষ কোন প্রকোষ্ঠ পেরিয়ে এসেছে? ডান ভেন্ট্রিকল থেকে।',
    predict: 'আগে স্ট্রিপটি দেখুন। প্রতিটি ধাপে কী দেখছেন তা বলুন, তারপর ব্যাখ্যার সাথে মিলিয়ে নিন।',
    pac: 'অকাল অলিন্দ স্পন্দন',
    pjc: 'অকাল জাংশনাল স্পন্দন',
    pvc: 'অকাল নিলয় স্পন্দন',
  ),
  'ca': (
    marrow:
        'Ara recorda el recorregut a l’inrevés. Per quina cavitat va passar per últim cop la sang que va cap als pulmons? Pel ventricle dret.',
    predict: 'Mira primer la tira. Digues què veus a cada pas i després compara-ho amb l’explicació.',
    pac: 'Extrasístole auricular',
    pjc: 'Extrasístole de la unió AV',
    pvc: 'Extrasístole ventricular',
  ),
  'cs': (
    marrow: 'Teď si tu cestu vybav pozpátku. Kterou dutinou prošla krev směřující do plic naposledy? Pravou komorou.',
    predict: 'Nejdřív se podívej na záznam. V každém kroku si řekni, co vidíš, a pak to porovnej s vysvětlením.',
    pac: 'Síňová extrasystola',
    pjc: 'Junkční extrasystola',
    pvc: 'Komorová extrasystola',
  ),
  'da': (
    marrow:
        'Husk nu vejen baglæns. Hvilket kammer passerede blodet sidst, før det løb til lungerne? Højre hjertekammer.',
    predict: 'Kig først på strimlen. Sig hvad du ser i hvert trin, og sammenlign derefter med forklaringen.',
    pac: 'Atrielt ekstraslag',
    pjc: 'Junktionalt ekstraslag',
    pvc: 'Ventrikulært ekstraslag',
  ),
  'el': (
    marrow:
        'Τώρα θυμήσου τη διαδρομή ανάποδα. Από ποια κοιλότητα πέρασε τελευταία το αίμα που πάει στους πνεύμονες; Από τη δεξιά κοιλία.',
    predict: 'Κοίτα πρώτα την ταινία. Πες τι βλέπεις σε κάθε βήμα και μετά σύγκρινέ το με την εξήγηση.',
    pac: 'Έκτακτη κολπική συστολή',
    pjc: 'Έκτακτη κομβική συστολή',
    pvc: 'Έκτακτη κοιλιακή συστολή',
  ),
  'fi': (
    marrow:
        'Palauta nyt reitti mieleen takaperin. Minkä kammion läpi keuhkoihin menevä veri kulki viimeksi? Oikean kammion.',
    predict: 'Katso ensin nauhaa. Kerro, mitä näet jokaisessa vaiheessa, ja vertaa sitten selitykseen.',
    pac: 'Eteislisälyönti',
    pjc: 'Junktionaalinen lisälyönti',
    pvc: 'Kammiolisälyönti',
  ),
  'he': (
    marrow: 'עכשיו נזכרים במסלול מהסוף להתחלה. מאיזה מדור עבר הדם שמגיע לריאות ממש לפני שיצא אליהן? מהחדר הימני.',
    predict: 'הסתכלו קודם על הרצועה. אמרו בכל שלב מה אתם רואים, ואחר כך השוו עם ההסבר.',
    pac: 'פעימה עלייתית מוקדמת',
    pjc: 'פעימה מוקדמת מצומת AV',
    pvc: 'פעימה חדרית מוקדמת',
  ),
  'hr': (
    marrow:
        'Sada se prisjeti puta unatrag. Kroz koju je šupljinu posljednju prošla krv koja ide u pluća? Kroz desnu klijetku.',
    predict: 'Prvo pogledaj traku. U svakom koraku reci što vidiš, a zatim usporedi s objašnjenjem.',
    pac: 'Atrijska ekstrasistola',
    pjc: 'Junkcijska ekstrasistola',
    pvc: 'Ventrikulska ekstrasistola',
  ),
  'hu': (
    marrow:
        'Most idézd fel visszafelé az útvonalat. Melyik üregből lépett ki utoljára a tüdőbe induló vér? A jobb kamrából.',
    predict: 'Előbb nézd meg a csíkot. Minden lépésnél mondd el, mit látsz, majd hasonlítsd össze a magyarázattal.',
    pac: 'Pitvari extraszisztolé',
    pjc: 'Junkcionális extraszisztolé',
    pvc: 'Kamrai extraszisztolé',
  ),
  'ms': (
    marrow:
        'Sekarang ingat semula laluan itu dari arah terbalik. Darah yang menuju ke paru-paru keluar dari ruang mana yang terakhir? Dari ventrikel kanan.',
    predict: 'Lihat jalur dahulu. Nyatakan apa yang anda lihat pada setiap langkah, kemudian bandingkan dengan penjelasan.',
    pac: 'Denyutan atrium pramatang',
    pjc: 'Denyutan pramatang dari simpang AV',
    pvc: 'Denyutan ventrikel pramatang',
  ),
  'nb': (
    marrow:
        'Prøv nå å huske veien baklengs. Hvilket hjertekammer passerte blodet sist på vei til lungene? Høyre hjertekammer.',
    predict: 'Se på rytmestrimmelen først. Si hva du ser i hvert steg, og sammenlign deretter med forklaringen.',
    pac: 'Atrielt ekstraslag',
    pjc: 'Junksjonalt ekstraslag',
    pvc: 'Ventrikulært ekstraslag',
  ),
  'pt-PT': (
    marrow:
        'Agora recorda o percurso ao contrário. Por que câmara passou por último o sangue que vai para os pulmões? Pelo ventrículo direito.',
    predict: 'Olha primeiro para o traçado. Diz o que vês em cada passo e depois compara com a explicação.',
    pac: 'Extrassístole auricular',
    pjc: 'Extrassístole juncional',
    pvc: 'Extrassístole ventricular',
  ),
  'ro': (
    marrow:
        'Acum amintește-ți traseul invers. Din ce cameră a plecat ultima oară sângele care merge spre plămâni? Din ventriculul drept.',
    predict: 'Privește mai întâi traseul. Spune ce vezi la fiecare pas, apoi compară cu explicația.',
    pac: 'Extrasistolă atrială',
    pjc: 'Extrasistolă joncțională',
    pvc: 'Extrasistolă ventriculară',
  ),
  'sk': (
    marrow: 'Teraz si cestu vybav odzadu. Ktorou dutinou prešla krv smerujúca do pľúc ako poslednou? Pravou komorou.',
    predict: 'Najprv sa pozri na prúžok. V každom kroku povedz, čo vidíš, a potom to porovnaj s vysvetlením.',
    pac: 'Predsieňová extrasystola',
    pjc: 'Junkčná extrasystola',
    pvc: 'Komorová extrasystola',
  ),
  'sl': (
    marrow:
        'Zdaj se spomni poti v obratni smeri. Skozi katero votlino je kri na poti v pljuča šla nazadnje? Skozi desni prekat.',
    predict: 'Najprej poglej trak. Pri vsakem koraku povej, kaj vidiš, nato pa primerjaj z razlago.',
    pac: 'Preddvorna ekstrasistola',
    pjc: 'Junkcijska ekstrasistola',
    pvc: 'Prekatna ekstrasistola',
  ),
  'th': (
    marrow:
        'ทีนี้ลองนึกย้อนเส้นทางกลับดู เลือดที่ไหลไปยังปอดเพิ่งผ่านห้องหัวใจห้องไหนเป็นห้องสุดท้าย? ห้องล่างขวา',
    predict: 'มองที่แถบคลื่นไฟฟ้าหัวใจก่อน บอกให้ได้ว่าเห็นอะไรในแต่ละขั้น แล้วค่อยเปรียบเทียบกับคำอธิบาย',
    pac: 'หัวใจห้องบนเต้นก่อนกำหนด',
    pjc: 'จังหวะเต้นก่อนกำหนดจากรอยต่อเอวี',
    pvc: 'หัวใจห้องล่างเต้นก่อนกำหนด',
  ),
  'uk': (
    marrow:
        'А тепер пригадай шлях у зворотному напрямку. Через яку камеру серця кров пройшла останньою перед тим, як потрапити до легень? Через правий шлуночок.',
    predict: 'Спершу подивися на смужку. Назви на кожному кроці, що ти бачиш, а потім порівняй із поясненням.',
    pac: 'Передсердна екстрасистола',
    pjc: 'Екстрасистола з АВ-з’єднання',
    pvc: 'Шлуночкова екстрасистола',
  ),
  'ur': (
    marrow:
        'اب راستے کو الٹی سمت سے یاد کریں۔ پھیپھڑوں کی طرف جانے والا خون آخری بار کس خانے سے گزرا تھا؟ دائیں وینٹریکل سے۔',
    predict: 'پہلے پٹی پر نظر ڈالیں۔ ہر قدم پر بتائیں کہ آپ کو کیا دکھائی دے رہا ہے، پھر اس کا وضاحت سے موازنہ کریں۔',
    pac: 'اذین کی قبل از وقت دھڑکن',
    pjc: 'اے وی جنکشن کی قبل از وقت دھڑکن',
    pvc: 'بطین کی قبل از وقت دھڑکن',
  ),
  'vi': (
    marrow:
        'Bây giờ hãy nhớ lại đường đi theo chiều ngược lại. Máu lên phổi vừa đi qua buồng tim nào cuối cùng? Tâm thất phải.',
    predict: 'Hãy nhìn dải điện tâm đồ trước. Ở mỗi bước, hãy nói xem bạn thấy gì rồi đối chiếu với phần giải thích.',
    pac: 'Ngoại tâm thu nhĩ',
    pjc: 'Ngoại tâm thu bộ nối',
    pvc: 'Ngoại tâm thu thất',
  ),
};

String? prematureBeatAlias(String? id) => switch (id) {
  'pac' => lessonCopy.pac,
  'pjc' => lessonCopy.pjc,
  'pvc' => lessonCopy.pvc,
  _ => null,
};

// Keep common clinical names separate from the canonical quiz answers.
String? rhythmAlias(String? id) {
  if (id == 'av3') return _completeBlock[Lang.i.code];
  if (Lang.i.code == 'tr') {
    if (id == 'junctional') return 'Kavşak kaçış ritmi';
    if (id == 'idio') return 'Ventriküler kaçış ritmi';
  }
  return prematureBeatAlias(id);
}

// Skip languages where the full local equivalent already appears in the title.
const _completeBlock = {
  'tr': 'Tam kalp bloğu',
  'en': 'Complete heart block',
  'ar': 'إحصار القلب الكامل',
  'bn': 'কমপ্লিট হার্ট ব্লক',
  'ca': 'Bloqueig AV complet',
  'cs': 'Úplná AV blokáda',
  'da': 'Komplet AV-blok',
  'de': 'Kompletter AV-Block',
  'el': 'Πλήρης κολποκοιλιακός αποκλεισμός',
  'es': 'Bloqueo AV completo',
  'fi': 'Täydellinen AV-katkos',
  'fr': 'BAV complet',
  'he': 'חסם לב מלא',
  'hi': 'कम्प्लीट हार्ट ब्लॉक',
  'hr': 'Potpuni AV blok',
  'hu': 'Teljes AV-blokk',
  'id': 'Blok AV total',
  'it': 'BAV completo',
  'ms': 'Blok jantung lengkap',
  'nb': 'Komplett AV-blokk',
  'nl': 'Totaal AV-blok',
  'pl': 'Całkowity blok AV',
  'pt-BR': 'Bloqueio AV total',
  'pt-PT': 'Bloqueio AV completo',
  'ro': 'Bloc AV complet',
  'ru': 'Полная АВ-блокада',
  'sk': 'Úplná AV blokáda',
  'sl': 'Popolni AV-blok',
  'sv': 'Totalt AV-block',
  'th': 'ภาวะหัวใจบล็อกสมบูรณ์',
  'uk': 'Повна АВ-блокада',
  'ur': 'مکمل ہارٹ بلاک',
  'vi': 'Blốc nhĩ thất hoàn toàn',
};

String episodeQt(String id) =>
    lessonText(id == 'torsades' ? 'Atak öncesi QT uzun' : 'Atak öncesi QT normal');
