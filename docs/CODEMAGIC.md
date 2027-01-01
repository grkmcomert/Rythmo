# Codemagic: iki mağazaya tek tıkla yükleme (Rhythmo)

Paketler bu bilgisayarda değil Codemagic'te hazırlanır. Kod GitHub `main` dalından alınır.

## Bir kez eklenecekler
Gizli değerler yalnızca Codemagic'e girilir, GitHub'a konmaz.

1. **Settings > Code signing identities > Android keystores**
   - Dosya: `android/app/upload-keystore.jks`
   - Keystore password: `android/key.properties` içindeki `storePassword`
   - Key alias: `upload`
   - Key password: `android/key.properties` içindeki `keyPassword`
   - Reference name: `rhythmo_upload`
2. **Applications > Rythmo > Environment variables** (Secret işaretli, grup `play`)
   - `SUPPLY_JSON_KEY_DATA`: Google hizmet hesabı JSON dosyasının bütün içeriği
   - `REVIEW_CODE`: `inceleme_kodu.json` içindeki kod (tırnaksız)
3. **Play Console > Kullanıcılar ve izinler** > hizmet hesabı > Rhythmo için: uygulamaları test kanallarına yayınlama, mağazadaki varlığı yönetme ve taslak uygulamaları düzenleme izinleri (sonuncusu olmadan yazı ve görseller "caller does not have permission" hatası verir)

`SHOREBIRD_TOKEN` (grup `shorebird`) ve Apple bağlantısı (`gow`) zaten ekli.

## Yükleme
Codemagic > **Rythmo** > **Start new build** > `main` > **Rhythmo - İki mağazaya yükle**.

Sonuç: Android, Google Play dahili testine; iPhone, App Store Connect'e gider. İki platform da Shorebird'de aynı sürüm numarasıyla görünür. İncelemeye **gönderilmez**.
Mağaza görselleri değiştiyse "görselleri de yenile" seçeneğini aç.

## Mağazaya gitmeden güncelleme
Aynı yerde **Rhythmo - Güncelleme gönder** akışını seç. İki platformda Shorebird'deki son sürüme gider. Yalnız Dart kodu, görsel, ses ve JSON değişiklikleri gider; simge, açılış ekranı ve yerel kod yeni mağaza sürümü ister.

Ücretsiz hesapta ayda 250 Mac dakikası vardır.
