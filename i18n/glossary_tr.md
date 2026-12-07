# Rhythmo Türkçe yazım ve terim sözlüğü

## Yazım ve hitap

- Kâğıt, kâğıdı, kâğıda. Öğrenene doğrudan ve kısa cümlelerle seslen. [TDK düzeltme işareti kuralı](https://tdk.gov.tr/icerik/yazim-kurallari/duzeltme-isareti/)
- Ritim, ritmi, ritmin. Genel adları cümlenin ortasında küçük harfle yaz. Ekran başlığında ve seçeneklerde okunur bir başlık biçimi kullan. Ritim adının ekini kesme işaretiyle ayırma. [TDK Yazım Kılavuzu](https://yazim.tdk.gov.tr/content)
- Birkaç, herhangi bir, art arda, yan yana, hâlâ. Kullanıcıya yönelik metinde gereksiz büyük harf ve uzun birleşik cümle kullanımını azalt. Uygulamanın eylem düğmelerindeki mevcut düzeni koru.
- Türkçe ondalık ayırıcı virgül. Süreyi, ölçü birimini ve eşik işaretini kaynakla aynı tut. `0,12 sn`, `1 mg`, `200 J`. Kapalı aralıkları okunaklı yaz. Yazım düzeltmesi amacıyla doz, süre, enerji, doğru seçenek veya ölçüt değişmez.

## Ek kuralları

- Kısaltmanın ekini harflerin Türkçe okunuşuna göre getir: QRS’nin, QRS’si, QRS’yi, QRS’ye, QRS’den; R’den, R’ye; P’nin, T’nin.
- Artı işaretini cümle içinde bağlaç gibi kullanma: “CPR ve adrenalin”.

## Uygulamada kullanılan karşılıklar

| Kavram | Kullanım |
| --- | --- |
| Elektrokardiyogram | EKG |
| Rhythm strip | Ritim şeridi |
| ECG paper | EKG kâğıdı |
| Rate and regularity | Hız ve düzen |
| P wave, PR interval, QRS complex | P dalgası, PR aralığı, QRS kompleksi |
| Small square, large square | Küçük kare, büyük kare |
| Sinoatrial node | Sinüs düğümü |
| Atrioventricular node | AV düğümü |
| Escape rhythm | Kaçış ritmi |
| Premature atrial / ventricular / junctional contraction | Atriyal / ventriküler / nodal erken atım |
| Junctional rhythm, accelerated junctional rhythm | Nodal (kavşak) ritim, hızlanmış nodal ritim |
| Idioventricular rhythm, accelerated | İdiyoventriküler ritim, hızlanmış idiyoventriküler ritim |
| Wandering atrial pacemaker | Gezici atriyal pacemaker |
| Irregularly irregular | Tamamen düzensiz |
| Pacing spike | Uyarı çizgisi (spike) |
| Couplet, triplet | Çift (couplet), üçlü (triplet) |
| Myocardial infarction | Miyokart enfarktüsü |
| Fires (a node or focus) | Uyarı üretir |
| Cardiac arrest | Kalp durması |
| Pulseless | Nabızsız |
| Tachycardia and bradycardia | Taşikardi ve bradikardi |
| Pulseless electrical activity | Nabızsız elektriksel aktivite |
| Defibrillation | Defibrilasyon veya asenkron şok |
| Synchronized cardioversion | Senkronize kardiyoversiyon |
| Pacing and pacemaker | Kalp uyarımı ve kalp pili. Ritim adındaki yerleşik Pacemaker Ritmi karşılığı korunur. |
| Review | Tekrar |
| Quiz | Sınav veya soru turu |
| Streak and combo | Seri ve kombo |
| Reward, chest and badge | Ödül, sandık ve rozet |

## Metin örnekleri

| Kaçınılacak ifade | Tercih |
| --- | --- |
| Hastada bradikardi mevcuttur. | Nabız yavaş. |
| Doğru cevap seçilmiştir. | Doğru bildin! |
| İlgili ritim şeridi üzerinde inceleme yapınız. | Ritim şeridini incele. |
| Ventriküler fibrilasyon’a dönebilir. | Ventriküler fibrilasyona dönebilir. |
| Nabızsız elektriksel aktivite’yi tanı. | Nabızsız elektriksel aktiviteyi tanı. |

Özel ritim adlarını `rhythms.dart` ve `kEnglishNames` üzerinden eşleştir. Dil düzenlemesinden klinik anlam çıkarımı yapma. Dayanağı belirsiz klinik cümleleri `REWORK_REPORT.md` inceleme listesine ekle.
