# Rhythmo için mobil tasarım ilkeleri

İlkeler Hallmark 2.0.0'ın Floor ve ekran inceleme kurallarından Flutter'a uyarlanmıştır. Uygulamanın mevcut paleti, Pulsi, kalın yuvarlatılmış düğmeleri ve ana gezinmesi tasarımın temelidir.

- Metin ve zemin en az 4,5:1 kontrast sağlar. Odak göstergesi anında görünür ve çevresiyle en az 3:1 kontrasta sahiptir. Tıklanabilir öğe en az 48 × 48 dp yer kaplar.
- 320, 360 ve 430 dp genişlikte 1,0 ve 1,5 metin ölçeğini, uzun çevirileri ve Arapça sağdan sola yerleşimini sınayarak tamamla. Uzun ritim adı satıra sığana kadar sarılır. Şeridin zaman ekseni dil yönünden bağımsız olarak soldan sağa okunur.
- Renkleri `theme.dart` üzerinden kullan. Bir ekranda en fazla iki vurgu rengi ve bir ana eylem bulunur. EKG şeridi tanıda gerekli olduğunda ekranın en belirgin öğesidir.
- Metin ve ikonlarla durum bildir, yalnız renk kullanma. Etkileşimlere erişilebilir ad ver. Dekoratif parçaları ekran okuyucu akışından çıkar. Öğrenme için gerekli şerit bilgisine uygun bir semantik karşılık sağla.
- Kısa geçişleri 150–250 ms aralığında tut. İşletim sisteminin hareketi azaltma ayarını uygula. Hareketli şerit otomatik oynuyorsa durdurulabilsin, bilgi dururken de okunabilsin.
- Aynı bilginin başlık, dekoratif etiket ve alt yazı olarak yinelendiği yerleri sadeleştir. Açıklamayı tek başlık altında sun. İç içe kartları, süs amaçlı üst başlıkları, geniş harf aralıklı büyük harf etiketlerini ve ilgisiz renk vurgularını kaldır.
- Geri bildirim gerçekten gerçekleşen olayı anlatır. Verilmeyen puan, tamamlanmayan eylem, hekim onayı veya eğitsel etki iddiası gösterilmez. Sağlık içeriği uygulamanın kaynaklarıyla doğrulanır.
- Ekran incelemesinde küçük ve büyük metin görünümünü, klavye odağını, boş ve kilitli durumları ve birincil eylemin konumunu kontrol et. Önce ve sonra bulgularını `REWORK_REPORT.md` dosyasına işle.
