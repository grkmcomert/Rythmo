# Rythmo yeniden çalışma durumu

Dal `rework/all-languages`. Başlangıç `main@9db8518`. Yönerge: `CODEX_REWORK_PROMPT_AUTONOMOUS.md`.

## Aşamalar

- [x] A · Keşif, önceki tur onarımı ve ölçüm
- [x] B · Tam ritim adları
- [ ] C · Türkçe metin
- [ ] D · Ders akışı ve etkileşimler
- [ ] E · Arayüz ve erişilebilirlik
- [ ] F · İngilizce kaynak ve 16 varlık dili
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

- [ ] nsr
- [ ] sinBrady
- [ ] sinTachy
- [ ] sinArr
- [ ] sinPause
- [ ] pac
- [ ] wap
- [ ] mat
- [ ] at
- [ ] af
- [ ] flutter
- [ ] svt
- [ ] junctional
- [ ] pjc
- [ ] accJunc
- [ ] pvc
- [ ] bigeminy
- [ ] trigeminy
- [ ] nsvt
- [ ] idio
- [ ] aivr
- [ ] vt
- [ ] polyVT
- [ ] torsades
- [ ] vf
- [ ] asystole
- [ ] pea
- [ ] agonal
- [ ] av1
- [ ] mobitz1
- [ ] mobitz2
- [ ] av2to1
- [ ] av3
- [ ] paced

## F · Ritimler

- [ ] nsr
- [ ] sinBrady
- [ ] sinTachy
- [ ] sinArr
- [ ] sinPause
- [ ] pac
- [ ] wap
- [ ] mat
- [ ] at
- [ ] af
- [ ] flutter
- [ ] svt
- [ ] junctional
- [ ] pjc
- [ ] accJunc
- [ ] pvc
- [ ] bigeminy
- [ ] trigeminy
- [ ] nsvt
- [ ] idio
- [ ] aivr
- [ ] vt
- [ ] polyVT
- [ ] torsades
- [ ] vf
- [ ] asystole
- [ ] pea
- [ ] agonal
- [ ] av1
- [ ] mobitz1
- [ ] mobitz2
- [ ] av2to1
- [ ] av3
- [ ] paced

## C · Türkçe kaynaklar

- [x] `lib/badges.dart`
- [ ] `lib/config.dart`
- [ ] `lib/course.dart`
- [ ] `lib/game.dart`
- [ ] `lib/lang_picker.dart`
- [ ] `lib/main.dart`
- [ ] `lib/mascot.dart`
- [ ] `lib/names.dart`
- [ ] `lib/reminders.dart`
- [ ] `lib/rhythm_comparison.dart`
- [ ] `lib/rhythm_deep.dart`
- [ ] `lib/rhythms.dart`
- [ ] `lib/screens_atlas.dart`
- [ ] `lib/screens_board.dart`
- [ ] `lib/screens_game.dart`
- [ ] `lib/screens_home.dart`
- [ ] `lib/screens_lesson.dart`
- [ ] `lib/screens_pro.dart`
- [ ] `lib/screens_profile.dart`
- [ ] `lib/sources.dart`
- [ ] `lib/state.dart`
- [ ] `lib/store.dart`
- [ ] `lib/strip.dart`
- [ ] `lib/teach.dart`
- [ ] `lib/theme.dart`
- [ ] `i18n/store/tr.json`
- [ ] `fastlane/metadata/tr`

## D · Öğrenme fikirleri

- [ ] İki şeritte tek fark
- [ ] Görmeden hatırla
- [ ] Beş adımı sırala
- [ ] İlk bakışta işaretle
- [ ] Kareleri karşılaştır
- [ ] Son turda bir kez daha

## E · Ekranlar

- [ ] Ders kapak sayfası
- [ ] Açılış
- [ ] İlk karşılama
- [ ] Alıştırmalar
- [ ] Ders akışı
- [ ] Öğretim sayfası
- [ ] Soru ve cevap seçenekleri
- [ ] Ders geri bildirimi
- [ ] Ders sonucu ve yeni rozetler
- [ ] Ders başarısızlığı
- [ ] Atlas ritim listesi
- [ ] Atlas koleksiyonu
- [ ] Ritim kartı ve dört sekme
- [ ] Ritim detay rotası
- [ ] Ritim tanıtımı
- [ ] Kaynaklar
- [ ] Şerit karşılaştırması
- [ ] Rozetler
- [ ] Zayıf noktalar
- [ ] Profil
- [ ] Dil seçimi
- [ ] Ad seçimi
- [ ] Sıralama
- [ ] Günlük görevler
- [ ] 60 saniye turu
- [ ] Başlangıç bildirimleri ve ödül panelleri
- [ ] Üyelik ekranı

## F · Diller

- [ ] en (kaynak)
- [ ] tr (kaynak)
- [ ] ar
- [ ] de
- [ ] es
- [ ] fr
- [ ] hi
- [ ] id
- [ ] it
- [ ] ja
- [ ] ko
- [ ] nl
- [ ] pl
- [ ] pt-BR
- [ ] ru
- [ ] sv
- [ ] zh-Hans
- [ ] zh-Hant

## G · Doğrulamalar

- [ ] Varsayılan analiz, tüm Flutter testleri ve sıfır bulgulu denetim
- [ ] Çalışan uygulamada ders, final, Atlas, dört sekme, dil ve Pro turu
- [ ] Eski kayıt uyumluluğu
- [ ] Klinik ve anadil inceleme listeleri dahil rapor

## Engeller

- Flutter 3.50.1 varsayılan analizi bilgi düzeyinde kullanım ömrü mesajları veriyor. Uyarı ve hata yok. Son aşamanın sıfır ileti şartı ayrıca açık.
