# Rhythmo yeniden çalışma durumu

Dal `rework/all-languages`. Başlangıç `main@9db8518`. Yönerge: `CODEX_REWORK_PROMPT_AUTONOMOUS.md`.

## Aşamalar

- [x] A · Keşif, önceki tur onarımı ve ölçüm
- [x] B · Tam ritim adları
- [x] C · Türkçe metin
- [ ] D · Ders akışı ve etkileşimler
- [x] E · Arayüz ve erişilebilirlik
- [x] F · Türkçe ve İngilizce kaynak ile 16 çeviri dili
- [ ] G · Son doğrulama ve rapor

## A · Doğrulanan işler

- [x] Önceki tur derlenir, 68 test geçer ve ritim kartı dört sekmede sınanır. Commit `ecb553f`.
- [x] Ekran, veri kaynağı, isim kullanım noktası, başlangıç kısaltmaları ve dil sayıları ölçüldü.
- [x] Kısaltma ve çeviri denetimleri çalıştırıldı. Açık bulgular diğer aşamaların girdisidir.
- [x] Hallmark ilkeleri mobil tasarıma uyarlandı. Kurulum denemesi ve varsayımlar kaydedildi.

## B · Doğrulanan ortak işler

- [x] Tam ad bileşeni Atlas, ders, 60 saniye turu, sonuç ve zayıf noktalar görünümünde kullanılıyor. Dar ekran ve sağdan sola metin sınandı.
- [x] `Rhythm.abbr` kaldırıldı. 34 İngilizce ders başlığı tam ad sözlüğüyle eşleşiyor. Kaynak kodundaki kısaltma sayacı sıfır.
- [x] Kaynak anahtarı değişen 61 metin, var olan 16 dilin çevirisini okumayı sürdürür. Yeni anahtar eklendiğinde ona öncelik verilir.
- [x] Arapça varlıklarda ve yayımlanan çeviri kaynaklarında 79 metnin ritim adları açıldı. Arapça kısaltma sayacı sıfır.
- [x] Almanca varlıklarda ve çeviri kaynaklarında 75 metnin ritim adları açıldı. Almancaya özgü kısaltmalar da denetime eklendi.
- [x] İspanyolca varlıklarda ve çeviri kaynaklarında 88 metin güncellendi. İspanyolcaya özgü kısaltmalar da denetime eklendi.
- [x] Fransızca varlıklarda ve çeviri kaynaklarında 75 metin güncellendi. Fransızcaya özgü kısaltmalar da denetime eklendi.
- [x] İtalyanca varlıklarda ve çeviri kaynaklarında 90 metin güncellendi. İtalyancaya özgü kısaltmalar da denetime eklendi.
- [x] Brezilya Portekizcesi varlıklarında ve çeviri kaynaklarında 80 metin güncellendi. Yerel kısaltmalar da denetime eklendi.
- [x] Japonca varlıklarda ve çeviri kaynaklarında 76 metin güncellendi. Kısaltma denetimi sıfır.
- [x] Korece varlıklarda ve çeviri kaynaklarında 76 metin güncellendi. Kısaltma denetimi sıfır.
- [x] Geleneksel Çince varlıklarda ve çeviri kaynaklarında 76 metin güncellendi. Kısaltma denetimi sıfır.
- [x] Basitleştirilmiş Çince varlıklarda ve çeviri kaynaklarında 83 metin güncellendi. Çince kısa adlar da denetime eklendi.
- [x] Hintçe varlıklarda ve çeviri kaynaklarında 88 metin güncellendi. Kısaltma denetimi sıfır.
- [x] Endonezce varlıklarda ve çeviri kaynaklarında 88 metin güncellendi. Kısaltma denetimi sıfır.
- [x] Hollandaca varlıklarda ve çeviri kaynaklarında 76 metin güncellendi. Kısaltma denetimi sıfır.
- [x] İsveççe varlıklarda ve çeviri kaynaklarında 76 metin güncellendi. Yerel kısaltmalar da denetime eklendi.
- [x] Lehçe varlıklarda ve çeviri kaynaklarında 79 metin güncellendi. Lehçe kısaltma sayacı sıfır.
- [x] Rusça varlıklarda ve çeviri kaynaklarında 92 metin güncellendi. Kiril harfli kısaltmalar da denetime eklendi.
- [x] Üretimdeki 16 dilin ritim kısaltması denetimi sıfır bulgu veriyor.
- [x] Açıklama, Atlas ve alıştırma metinlerinin adları ile ritim bildirimi ortak İngilizce ad sözlüğüne bağlandı. 320 dp ders geri bildirimi test edildi.

## B · Ritimler

- [x] nsr
- [x] sinBrady
- [x] sinTachy
- [x] sinArr
- [x] sinPause
- [x] pac
- [x] wap
- [x] mat
- [x] at
- [x] af
- [x] flutter
- [x] svt
- [x] junctional
- [x] pjc
- [x] accJunc
- [x] pvc
- [x] bigeminy
- [x] trigeminy
- [x] nsvt
- [x] idio
- [x] aivr
- [x] vt
- [x] polyVT
- [x] torsades
- [x] vf
- [x] asystole
- [x] pea
- [x] agonal
- [x] av1
- [x] mobitz1
- [x] mobitz2
- [x] av2to1
- [x] av3
- [x] paced

## C · Ritimler

- [x] nsr
- [x] sinBrady
- [x] sinTachy
- [x] sinArr
- [x] sinPause
- [x] pac
- [x] wap
- [x] mat
- [x] at
- [x] af
- [x] flutter
- [x] svt
- [x] junctional
- [x] pjc
- [x] accJunc
- [x] pvc
- [x] bigeminy
- [x] trigeminy
- [x] nsvt
- [x] idio
- [x] aivr
- [x] vt
- [x] polyVT
- [x] torsades
- [x] vf
- [x] asystole
- [x] pea
- [x] agonal
- [x] av1
- [x] mobitz1
- [x] mobitz2
- [x] av2to1
- [x] av3
- [x] paced

## D · Ritimler

- [x] nsr
- [x] sinBrady
- [x] sinTachy
- [x] sinArr
- [x] sinPause
- [x] pac
- [x] wap
- [x] mat
- [x] at
- [x] af
- [x] flutter
- [x] svt
- [x] junctional
- [x] pjc
- [x] accJunc
- [x] pvc
- [x] bigeminy
- [x] trigeminy
- [x] nsvt
- [x] idio
- [x] aivr
- [x] vt
- [x] polyVT
- [x] torsades
- [x] vf
- [x] asystole
- [x] pea
- [x] agonal
- [x] av1
- [x] mobitz1
- [x] mobitz2
- [x] av2to1
- [x] av3
- [x] paced

## F · Ritimler

- [x] nsr
- [x] sinBrady
- [x] sinTachy
- [x] sinArr
- [x] sinPause
- [x] pac
- [x] wap
- [x] mat
- [x] at
- [x] af
- [x] flutter
- [x] svt
- [x] junctional
- [x] pjc
- [x] accJunc
- [x] pvc
- [x] bigeminy
- [x] trigeminy
- [x] nsvt
- [x] idio
- [x] aivr
- [x] vt
- [x] polyVT
- [x] torsades
- [x] vf
- [x] asystole
- [x] pea
- [x] agonal
- [x] av1
- [x] mobitz1
- [x] mobitz2
- [x] av2to1
- [x] av3
- [x] paced

## C · Türkçe kaynaklar

- [x] `lib/badges.dart`
- [x] `lib/config.dart`
- [x] `lib/course.dart`
- [x] `lib/game.dart`
- [x] `lib/lang_picker.dart`
- [x] `lib/main.dart`
- [x] `lib/mascot.dart`
- [x] `lib/names.dart`
- [x] `lib/reminders.dart`
- [x] `lib/rhythm_comparison.dart`
- [x] `lib/rhythm_deep.dart`
- [x] `lib/rhythms.dart`
- [x] `lib/screens_atlas.dart`
- [x] `lib/screens_board.dart`
- [x] `lib/screens_game.dart`
- [x] `lib/screens_home.dart`
- [x] `lib/screens_lesson.dart`
- [x] `lib/screens_pro.dart`
- [x] `lib/screens_profile.dart`
- [x] `lib/sources.dart`
- [x] `lib/state.dart`
- [x] `lib/store.dart`
- [x] `lib/strip.dart`
- [x] `lib/teach.dart`
- [x] `lib/theme.dart`
- [x] `i18n/store/tr.json`
- [x] `fastlane/metadata/tr`

## D · Öğrenme fikirleri

- [x] İki şeritte tek fark
- [x] Görmeden hatırla
- [x] Beş adımı sırala
- [x] İlk bakışta işaretle
- [x] Kareleri karşılaştır
- [x] Son turda bir kez daha

- [x] 34 Türkçe ritim ve 3 temel dersin akışı, soru sayısı ve bölüm bütünlüğü sınandı.
- [x] Beş okuma adımı ve saha adımları aynı bölümde sıralı. Her dalga örneğinin açıklaması kendi şeridiyle birlikte. Kaydırırken bölüm başlığı görünür.
- [x] Sinüs Sınavı ve Büyük Final 320 dp, 1,5 yazı ölçeğinde tamamlandı. Yeni sorular üstten açılıyor ve yıldızlar kaydediliyor.
- [ ] Gerçek kullanıcılarla 5–8 dakika hedefi ve uzun bölümlerin elle kısaltılması.

## E · Ekranlar

- [x] Ders kapak sayfası
- [x] Açılış
- [x] İlk karşılama
- [x] Alıştırmalar
- [x] Ders akışı
- [x] Öğretim sayfası
- [x] Soru ve cevap seçenekleri
- [x] Ders geri bildirimi
- [x] Ders sonucu ve yeni rozetler
- [x] Ders başarısızlığı
- [x] Atlas ritim listesi
- [x] Atlas koleksiyonu
- [x] Ritim kartı ve dört sekme
- [x] Ritim detay rotası
- [x] Ritim tanıtımı
- [x] Kaynaklar
- [x] Şerit karşılaştırması
- [x] Rozetler
- [x] Zayıf noktalar
- [x] Profil
- [x] Dil seçimi
- [x] Ad seçimi
- [x] Sıralama
- [x] Günlük görevler
- [x] 60 saniye turu
- [x] Başlangıç bildirimleri ve ödül panelleri
- [x] Üyelik ekranı

## F · Diller

- [x] 11 ek ritim için İngilizce ölçüt, tarif, ipuçları ve doğru/yanlış içeriği. 5 eski vaka İngilizceye alındı.
- [x] 34 ritmin İngilizce mekanizma, neden, hasta bulgusu ve hatırlama notları.
- [x] Temel derslerdeki 5 ek öğretim sayfasının İngilizce metni.
- [x] 34 saha notu ve karıştırma uyarısı, 15 şekil varyantı grubu ve 5 şok rehberi İngilizce kaynakta.
- [x] İngilizce ders yolunda, sınav üreticisinde ve Atlas'ta 34 ritim açıldı. Ders görünürlüğü seçili dilin ritim verisine bağlı.
- [x] 1.936 anahtarlık yeni katalogda 16 çeviri dili tamamlandı.

- [x] en (kaynak)
- [x] tr (kaynak)
- [x] ar · 1.936 anahtar, 30 geri çeviri örneği ve sağdan sola altı ekran boyutu/yazı ölçeği kontrolü.
- [x] de · 1.936 anahtar, 30 geri çeviri örneği ve altı ekran boyutu/yazı ölçeği kontrolü.
- [x] es · 1.936 anahtar, 30 geri çeviri örneği ve altı ekran boyutu/yazı ölçeği kontrolü.
- [x] fr · 1.936 anahtar, 30 geri çeviri örneği ve altı ekran boyutu/yazı ölçeği kontrolü.
- [x] hi · 1.936 anahtar, 30 geri çeviri örneği ve altı ekran boyutu/yazı ölçeği kontrolü.
- [x] id · 1.936 anahtar, 30 geri çeviri örneği ve altı ekran boyutu/yazı ölçeği kontrolü.
- [x] it · 1.936 anahtar, 30 geri çeviri örneği ve altı ekran boyutu/yazı ölçeği kontrolü.
- [x] ja · 1.936 anahtar, 30 geri çeviri örneği ve altı ekran boyutu/yazı ölçeği kontrolü.
- [x] ko · 1.936 anahtar, 30 geri çeviri örneği ve altı ekran boyutu/yazı ölçeği kontrolü.
- [x] nl · 1.936 anahtar, 30 geri çeviri örneği ve altı ekran boyutu/yazı ölçeği kontrolü.
- [x] pl · 1.936 anahtar, 30 geri çeviri örneği ve altı ekran boyutu/yazı ölçeği kontrolü.
- [x] pt-BR · 1.936 anahtar, 30 geri çeviri örneği ve altı ekran boyutu/yazı ölçeği kontrolü.
- [x] ru · 1.936 anahtar, 30 geri çeviri örneği ve altı ekran boyutu/yazı ölçeği kontrolü.
- [x] sv · 1.936 anahtar, 30 geri çeviri örneği ve altı ekran boyutu/yazı ölçeği kontrolü.
- [x] zh-Hans · 1.936 anahtar, 30 geri çeviri örneği ve altı ekran boyutu/yazı ölçeği kontrolü.
- [x] zh-Hant · 1.936 anahtar, 30 geri çeviri örneği ve altı ekran boyutu/yazı ölçeği kontrolü.

## G · Doğrulamalar

- [x] 314 Flutter testi geçti. Katalog yenilemesi aynı 1.936 anahtarı üretti. 16 çeviri dilinin tüm sayaçları sıfır.
- [x] 18 dil, 320/360/430 dp ve 1,0/1,5 yazı ölçeklerinde taşma denetimini geçti.
- [x] Web turu · İlk karşılama, temel ders ve ritim dersi, Sinüs Sınavı, Büyük Final, dört Atlas sekmesi, dil değişimi ve ücretsiz hesapta Pro teklifinin açılması.
- [ ] Varsayılan Flutter analizinde sıfır ileti.
- [x] Eski kayıt uyumluluğu · 18 dilde ücretsiz ve Pro kayıtlar, eski Atlas rozeti, yeni ritimlerin sınavlara katılma koşulu.
- [x] Klinik ve anadil inceleme listeleri dahil rapor

## Engeller

- Flutter 3.50.1 varsayılan analizi 38 kullanım ömrü bildirimi veriyor. 37 bildirim Material ve yerelleştirme geçişiyle, biri reklam SDK’sının mevcut API çağrısıyla ilgili. Uyarı ve hata yok. Sıfır ileti hedefi açık.
