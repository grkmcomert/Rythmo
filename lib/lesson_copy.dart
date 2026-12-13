import 'l10n.dart';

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
        'Kalp kanı pompalar. Peki kan hücreleri nerede üretilir? Büyük çoğunluğu kemik iliğinde!',
    predict: 'Önce tahmin et, sonra adımları aç',
    pac: 'Atriyal erken atım (atriyal ekstrasistol)',
    pjc: 'Kavşak kaynaklı erken atım (kavşak ekstrasistolü)',
    pvc: 'Ventriküler erken atım (ventriküler ekstrasistol)',
  ),
  'en': (
    marrow:
        'The heart pumps blood. Where are blood cells made? Most are made in the bone marrow!',
    predict: 'Predict the findings, then reveal each step',
    pac: 'Atrial premature beat',
    pjc: 'Premature junctional beat',
    pvc: 'Ventricular premature beat',
  ),
  'de': (
    marrow:
        'Das Herz pumpt Blut. Wo entstehen die Blutzellen? Die meisten im Knochenmark!',
    predict: 'Erst überlegen, dann Schritt für Schritt aufdecken',
    pac: 'Vorhofextrasystole',
    pjc: 'Junktionale Extrasystole',
    pvc: 'Ventrikuläre Extrasystole',
  ),
  'fr': (
    marrow:
        'Le cœur pompe le sang. Où se forment les cellules sanguines ? Pour la plupart, dans la moelle osseuse !',
    predict: 'Fais une prédiction, puis dévoile chaque étape',
    pac: 'Extrasystole auriculaire',
    pjc: 'Extrasystole jonctionnelle',
    pvc: 'Extrasystole ventriculaire',
  ),
  'es': (
    marrow:
        'El corazón bombea la sangre. ¿Dónde se forman las células sanguíneas? ¡La mayoría en la médula ósea!',
    predict: 'Anticipa los hallazgos y revela cada paso',
    pac: 'Extrasístole auricular',
    pjc: 'Extrasístole de la unión AV',
    pvc: 'Extrasístole ventricular',
  ),
  'ar': (
    marrow:
        'يضخ القلب الدم. فأين تتكوّن خلايا الدم؟ يتكوّن معظمها في نخاع العظم!',
    predict: 'توقّع النتيجة ثم اكشف كل خطوة',
    pac: 'ضربة أذينية مبكرة',
    pjc: 'ضربة وصلية مبكرة',
    pvc: 'ضربة بطينية مبكرة',
  ),
  'hi': (
    marrow:
        'दिल खून पंप करता है। रक्त कोशिकाएँ कहाँ बनती हैं? ज़्यादातर अस्थि मज्जा में!',
    predict: 'पहले अनुमान लगाएँ, फिर हर चरण खोलें',
    pac: 'समय से पहले आलिंद की धड़कन',
    pjc: 'समय से पहले जंक्शनल धड़कन',
    pvc: 'समय से पहले निलय की धड़कन',
  ),
  'id': (
    marrow:
        'Jantung memompa darah. Di mana sel darah dibuat? Sebagian besar di sumsum tulang!',
    predict: 'Tebak dulu, lalu buka setiap langkah',
    pac: 'Denyut atrium prematur',
    pjc: 'Denyut junctional prematur',
    pvc: 'Denyut ventrikel prematur',
  ),
  'it': (
    marrow:
        'Il cuore pompa il sangue. Dove si formano le cellule del sangue? Per lo più nel midollo osseo!',
    predict: 'Prova a prevedere i risultati, poi scopri ogni passaggio',
    pac: 'Extrasistole atriale',
    pjc: 'Extrasistole giunzionale',
    pvc: 'Extrasistole ventricolare',
  ),
  'ja': (
    marrow: '心臓は血液を送り出します。では血球が作られる場所は？ほとんどは骨髄です！',
    predict: 'まず予想してから、各項目を開こう',
    pac: '心房性期外収縮',
    pjc: '房室接合部性期外収縮',
    pvc: '心室性期外収縮',
  ),
  'ko': (
    marrow: '심장은 혈액을 내보내요. 혈구는 어디서 만들어질까요? 대부분 골수에서 만들어져요!',
    predict: '먼저 예상하고 각 단계를 열어 보세요',
    pac: '심방 조기 박동',
    pjc: '방실 접합부 조기 박동',
    pvc: '심실 조기 박동',
  ),
  'nl': (
    marrow:
        'Het hart pompt bloed rond. Waar ontstaan bloedcellen? De meeste in het beenmerg!',
    predict: 'Voorspel de uitkomst en open elke stap',
    pac: 'Atriale extrasystole',
    pjc: 'Junctionele extrasystole',
    pvc: 'Ventriculaire extrasystole',
  ),
  'pl': (
    marrow:
        'Serce pompuje krew. A gdzie powstają krwinki? Większość w szpiku kostnym!',
    predict: 'Najpierw zgadnij, potem odsłoń każdy krok',
    pac: 'Przedwczesne pobudzenie przedsionkowe',
    pjc: 'Przedwczesne pobudzenie z łącza AV',
    pvc: 'Przedwczesne pobudzenie komorowe',
  ),
  'pt-BR': (
    marrow:
        'O coração bombeia o sangue. Onde se formam as células do sangue? A maioria na medula óssea!',
    predict: 'Tente prever os achados e revele cada etapa',
    pac: 'Extrassístole atrial',
    pjc: 'Extrassístole juncional',
    pvc: 'Extrassístole ventricular',
  ),
  'ru': (
    marrow:
        'Сердце перекачивает кровь. А где образуются клетки крови? Большинство из них — в костном мозге!',
    predict: 'Сначала предположи ответ, затем открой каждый шаг',
    pac: 'Предсердная экстрасистола',
    pjc: 'Экстрасистола из АВ-соединения',
    pvc: 'Желудочковая экстрасистола',
  ),
  'sv': (
    marrow:
        'Hjärtat pumpar blod. Var bildas blodkropparna? De flesta i benmärgen!',
    predict: 'Gissa först och visa sedan ett steg i taget',
    pac: 'Förmaksextraslag',
    pjc: 'Nodalt extraslag',
    pvc: 'Kammarextraslag',
  ),
  'zh-Hans': (
    marrow: '心脏负责泵血。血细胞在哪里生成？大部分在骨髓中！',
    predict: '先预测，再逐步揭晓',
    pac: '房性早搏',
    pjc: '交界性早搏',
    pvc: '室性早搏',
  ),
  'zh-Hant': (
    marrow: '心臟負責將血液送出。血球在哪裡生成？大部分在骨髓中！',
    predict: '先預測，再逐步揭曉',
    pac: '心房早期收縮',
    pjc: '交界性早期收縮',
    pvc: '心室早期收縮',
  ),
  // Draft languages are available only through the locale review entry point.
  'bn': (
    marrow:
        'হৃৎপিণ্ড রক্ত পাম্প করে। রক্তকণিকা কোথায় তৈরি হয়? বেশির ভাগই অস্থিমজ্জায়!',
    predict: 'আগে অনুমান করুন, তারপর প্রতিটি ধাপ খুলুন',
    pac: 'অকাল অলিন্দ স্পন্দন',
    pjc: 'অকাল জাংশনাল স্পন্দন',
    pvc: 'অকাল নিলয় স্পন্দন',
  ),
  'ca': (
    marrow:
        'El cor bomba la sang. On es formen les cèl·lules sanguínies? La majoria, a la medul·la òssia!',
    predict: 'Fes una predicció i obre cada pas',
    pac: 'Extrasístole auricular',
    pjc: 'Extrasístole de la unió AV',
    pvc: 'Extrasístole ventricular',
  ),
  'cs': (
    marrow: 'Srdce pumpuje krev. Kde vznikají krvinky? Většina v kostní dřeni!',
    predict: 'Nejdřív zkus nález odhadnout, pak odkryj jednotlivé kroky',
    pac: 'Síňová extrasystola',
    pjc: 'Junkční extrasystola',
    pvc: 'Komorová extrasystola',
  ),
  'da': (
    marrow:
        'Hjertet pumper blod. Hvor dannes blodcellerne? De fleste i knoglemarven!',
    predict: 'Gæt først, og åbn så hvert trin',
    pac: 'Atrielt ekstraslag',
    pjc: 'Junktionalt ekstraslag',
    pvc: 'Ventrikulært ekstraslag',
  ),
  'el': (
    marrow:
        'Η καρδιά αντλεί το αίμα. Πού παράγονται τα κύτταρα του αίματος; Τα περισσότερα στον μυελό των οστών!',
    predict: 'Κάνε μια πρόβλεψη και άνοιξε κάθε βήμα',
    pac: 'Έκτακτη κολπική συστολή',
    pjc: 'Έκτακτη κομβική συστολή',
    pvc: 'Έκτακτη κοιλιακή συστολή',
  ),
  'fi': (
    marrow:
        'Sydän pumppaa verta. Missä verisolut syntyvät? Suurin osa luuytimessä!',
    predict: 'Arvaa ensin ja avaa sitten vaiheet yksitellen',
    pac: 'Eteislisälyönti',
    pjc: 'Junktionaalinen lisälyönti',
    pvc: 'Kammiolisälyönti',
  ),
  'he': (
    marrow: 'הלב מזרים דם. היכן נוצרים תאי הדם? רובם במח העצם!',
    predict: 'נסו לנחש ואז פתחו כל שלב',
    pac: 'פעימה עלייתית מוקדמת',
    pjc: 'פעימה מוקדמת מצומת AV',
    pvc: 'פעימה חדרית מוקדמת',
  ),
  'hr': (
    marrow:
        'Srce pumpa krv. Gdje nastaju krvne stanice? Većina u koštanoj srži!',
    predict: 'Prvo predvidi nalaz pa otvori svaki korak',
    pac: 'Atrijska ekstrasistola',
    pjc: 'Junkcijska ekstrasistola',
    pvc: 'Ventrikulska ekstrasistola',
  ),
  'hu': (
    marrow:
        'A szív pumpálja a vért. Hol képződnek a vérsejtek? Többségük a csontvelőben!',
    predict: 'Először tippelj, majd nyisd meg a lépéseket',
    pac: 'Pitvari extraszisztolé',
    pjc: 'Junkcionális extraszisztolé',
    pvc: 'Kamrai extraszisztolé',
  ),
  'ms': (
    marrow:
        'Jantung mengepam darah. Di manakah sel darah dihasilkan? Kebanyakannya di sumsum tulang!',
    predict: 'Cuba teka dahulu, kemudian buka setiap langkah',
    pac: 'Denyutan atrium pramatang',
    pjc: 'Denyutan pramatang dari simpang AV',
    pvc: 'Denyutan ventrikel pramatang',
  ),
  'nb': (
    marrow:
        'Hjertet pumper blod. Hvor dannes blodcellene? De fleste i beinmargen!',
    predict: 'Gjett først og åpne ett trinn om gangen',
    pac: 'Atrielt ekstraslag',
    pjc: 'Junksjonalt ekstraslag',
    pvc: 'Ventrikulært ekstraslag',
  ),
  'pt-PT': (
    marrow:
        'O coração bombeia o sangue. Onde se formam as células sanguíneas? A maioria na medula óssea!',
    predict: 'Tenta prever os resultados e abre cada passo',
    pac: 'Extrassístole auricular',
    pjc: 'Extrassístole juncional',
    pvc: 'Extrassístole ventricular',
  ),
  'ro': (
    marrow:
        'Inima pompează sânge. Unde se formează celulele sanguine? Majoritatea în măduva osoasă!',
    predict: 'Anticipează rezultatul, apoi deschide fiecare pas',
    pac: 'Extrasistolă atrială',
    pjc: 'Extrasistolă joncțională',
    pvc: 'Extrasistolă ventriculară',
  ),
  'sk': (
    marrow: 'Srdce pumpuje krv. Kde vznikajú krvinky? Väčšina v kostnej dreni!',
    predict: 'Najprv skús odhadnúť nález, potom otvor jednotlivé kroky',
    pac: 'Predsieňová extrasystola',
    pjc: 'Junkčná extrasystola',
    pvc: 'Komorová extrasystola',
  ),
  'sl': (
    marrow:
        'Srce črpa kri. Kje nastajajo krvne celice? Večina v kostnem mozgu!',
    predict: 'Najprej ugibaj, nato odpri vsak korak',
    pac: 'Preddvorna ekstrasistola',
    pjc: 'Junkcijska ekstrasistola',
    pvc: 'Prekatna ekstrasistola',
  ),
  'th': (
    marrow:
        'หัวใจสูบฉีดเลือด แล้วเซลล์เม็ดเลือดสร้างที่ไหน? ส่วนใหญ่สร้างในไขกระดูก!',
    predict: 'ลองทายก่อน แล้วเปิดดูทีละขั้น',
    pac: 'หัวใจห้องบนเต้นก่อนกำหนด',
    pjc: 'จังหวะเต้นก่อนกำหนดจากรอยต่อเอวี',
    pvc: 'หัวใจห้องล่างเต้นก่อนกำหนด',
  ),
  'uk': (
    marrow:
        'Серце перекачує кров. А де утворюються клітини крові? Більшість із них — у кістковому мозку!',
    predict: 'Спершу спробуй передбачити результат, потім відкрий кожен крок',
    pac: 'Передсердна екстрасистола',
    pjc: 'Екстрасистола з АВ-з’єднання',
    pvc: 'Шлуночкова екстрасистола',
  ),
  'ur': (
    marrow:
        'دل خون پمپ کرتا ہے۔ خون کے خلیے کہاں بنتے ہیں؟ زیادہ تر ہڈیوں کے گودے میں!',
    predict: 'پہلے اندازہ لگائیں، پھر ہر مرحلہ کھولیں',
    pac: 'اذین کی قبل از وقت دھڑکن',
    pjc: 'اے وی جنکشن کی قبل از وقت دھڑکن',
    pvc: 'بطین کی قبل از وقت دھڑکن',
  ),
  'vi': (
    marrow:
        'Tim bơm máu. Các tế bào máu được tạo ra ở đâu? Phần lớn ở tủy xương!',
    predict: 'Hãy dự đoán rồi mở từng bước',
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
