# Açık kararlar ve varsayımlar

| Konu | Karar | Gerekçe |
| --- | --- | --- |
| Yönergenin adı | Depo kökündeki `CODEX_REWORK_PROMPT_AUTONOMOUS.md` ana kaynak, `REWORK_PROGRESS.md` devam kaydıdır. | Kullanıcı GitHub'da zaten bulunan dosyayı adıyla seçti. Birbirinden kopabilecek iki bağımsız yönerge kopyasına gerek yok. |
| Hallmark | `npx skills add nutlope/hallmark -g --agent codex` bir kez denendi. Bu masaüstü çalıştırıcısında `npx` bulunamadı. Yerel Hallmark 2.0.0 zaten kurulu, Floor ve Gate kuralları Flutter'a uyarlandı. | Yönerge bir deneme istiyor ve çalışmayı kurulum sonucuna bağlamıyor. |
| Flutter analiz bilgileri | Flutter 3.50.1 ile `--no-fatal-infos` yalnızca bilgi düzeyindeki deprecation mesajlarını görünür bırakır. Uyarı ve hatalar çalışmayı durdurur. | Bilgilerin çoğu Flutter'ın Material taşıma önerisinden geliyor. Reklam davranışını ve ana menüyü değiştirmeden bu taşıma ayrı değerlendirilir. Varsayılan analiz de başlangıçta ölçüldü. |
| Flutter kilit dosyası | Bu SDK'nın `pub get` sırasında yaptığı dolaylı çözümleme değişiklikleri bu dala alınmadı. | Flutter sürüm aralığını, dağıtım düzenini veya uygulamanın paket sürümlerini değiştirme talebi yok. |
| Çeviri kapsamı | İlk hedef `assets/i18n` altındaki 16 dil ve iki kaynak dil. `i18n/work` altındaki 15 ek dil taslak niteliğinde. | İstekte yayınlanan dil dosyaları sayılıyor. `REVIEWED` kuralı ve mevcut dil seçim listesi geçerli. |
| Çeviri anahtarları | Kaynağın geçici kataloğu ölçülebilir. Yayınlanan katalog ve tüketici dosyaları birlikte ve kaynak metin sabitlenince güncellenir. | İngilizce değiştikçe anahtar değişiyor. Yarım katalog yayını mevcut dillerin denetimini bozuyor. |
| Türkçe derslerin Pro davranışı | Mevcut Pro ve ücretsiz ders eşitliği testi korunuyor. Atlas'ın ayrı Pro kilidi ve ünite kapıları yerinde kalıyor. | Yönerge bir yandan saha içeriğini Pro olarak tarif ediyor, diğer yandan çalışan erişim kurallarını korumayı istiyor. Ders kazanımlarını daraltan yeni bir ürün kuralı eklenmedi. |
| Bazı ritim başlıkları iki dilde aynı | İngilizce arayüz tek satırlı. Diğer dillerde yerel ad İngilizceyle birebir aynıysa aynı adı iki kez okumak yerine tek kez gösterilir. | Mevcut `bilingualName` davranışı ve testler bu durum için tekrarın önüne geçiyor. |
