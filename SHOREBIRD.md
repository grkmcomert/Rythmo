# Shorebird ile güncelleme

`GUNCELLEME_GONDER.bat` dosyasına çift tıklayın. GitHub'daki `main` dalının son kaydı kullanılır. Bilgisayardaki değişiklikler GitHub'a gönderilmez.

- **Android** için bilgisayarda geçici bir Git çalışma dizini açılır. İmza dosyaları ve inceleme kodu yerel kalır. İşlem bitince geçici dizin kaldırılır.
- **iPhone** için GitHub Actions'ta [Shorebird iOS](https://github.com/grkmcomert/Rythmo/actions/workflows/shorebird-ios.yml) başlar. Kuyruğa alınan işin sonucunu bu sayfadan izleyin. Kendi Mac'iniz gerekmez.
- Her platformda Shorebird'ün en son güncellenen etkin sürümü seçilir. Yama doğrudan `stable` kanalına gider. Hedef bulunmayan platform atlanır. Mağazalara yükleme yapılmaz.
- Sadece hedefleri görmek için PowerShell'de `powershell -NoProfile -ExecutionPolicy Bypass -File .\tool\shorebird_patch.ps1 -Check` çalıştırın.

Git, GitHub CLI ve Shorebird CLI oturumları açık olmalı. GitHub Actions'ta SHOREBIRD_TOKEN ve mevcut Apple imzalama anahtarları gerekir. Codemagic'teki iOS mağaza derlemesi için SHOREBIRD_TOKEN, shorebird grubunda saklanır.

İlk kurulumda her platform için bir kez Shorebird ile mağaza sürümü oluşturup dağıtın. Android'de imzalı sürüm için `android/key.properties`, `android/app/upload-keystore.jks` ve `inceleme_kodu.json` hazırken `shorebird release android --dart-define-from-file=inceleme_kodu.json` kullanın. Windows'ta yol Türkçe karakter içeriyorsa kısa bir klasör bağlantısından çalıştırın. iOS için Codemagic'in App Store yükleme akışını kullanın.

Flutter görselleri, sesler ve JSON dosyaları yamaya otomatik eklenir. Uygulama simgesi, açılış ekranı ve yerel kod değişiklikleri yeni mağaza sürümü gerektirir. Shorebird'deki en son sürüm mağazadaki sürümden farklı olabilir.

## Kullanıcı ne görür
- **Android:** açılışta güncelleme ekranı, kalan MB, bitince kendiliğinden yeniden başlar (`lib/app_update.dart`, `lib/screens_update.dart`).
- **iPhone:** arkada sessizce iner, sonraki açılışta gelir. Apple uygulamanın kendini kapatmasını istemez.
- İnternet yoksa ya da indirme takılırsa uygulama normal açılır.


Android'de yerel mağaza derlemesi için `tool/shorebird_android.ps1 release` kullanılabilir. 1.1.1+10 eski iOS sürümüdür. 3.4.2'nin yerel kod değişiklikleri için önce yeni mağaza sürümü çıkarın.
