# Rhythmo çeviri kontrolü · 22 Kasım 2026

Türkçe ve İngilizce kaynak diller. Kalan 31 dilin her birinde 335 arayüz, 281 ders ve 347 ritim metni var. Bu turda 29.853 metin, 33 hedef mağaza listesi ve mevcut 21 Fastlane yerelleştirmesi kontrol edildi.

| Durum | Diller |
| --- | --- |
| Kalite kontrolü kaydedildi, uygulamada seçilebilir | `ar`, `de`, `es`, `fr`, `id`, `it`, `ja`, `ko`, `nl`, `pl`, `pt-BR`, `ru`, `sv`, `zh-Hans` |
| Kalite kontrolü kaydedildi, tam içerik incelemesi bekliyor | `bn`, `ca`, `cs`, `da`, `el`, `fi`, `he`, `hi`, `hu`, `nb`, `pt-PT`, `ro`, `sk`, `th`, `uk`, `vi`, `zh-Hant` |

`QA_CHECKED` bu turdaki dosya doğrulamasını ve seçili metinlerin karşılaştırmasını kaydeder. `REVIEWED`, uygulama ve mağaza dosyalarının üretiminde kullanılan tam inceleme işaretidir. Üretim dil listesi Türkçe ve İngilizceyle birlikte 16 dil içeriyor.

## Kontrol kapsamı

- Tüm dillerde anahtarlar, eksik satırlar, yer tutucular, çoğul biçimleri, sayılar ve karakter kodlaması tarandı. Tam sayı çoğul kuralları 33 dilde 0–500 aralığında ICU ile karşılaştırıldı.
- Sayı farkları, şok uygulanmayan ritimler, doğru-yanlış soruları, senkronizasyon, nabız ve ritim terminolojisi için seçili çeviriler kaynakla karşılaştırıldı. Bu turda 31 dilin bütün tıbbi satırlarını kapsayan bağımsız bir inceleme kaydı oluşmadı.
- Ad, alt başlık, açıklama, tanıtım metni, sürüm notları, anahtar kelimeler ve görsel başlıklarının uzunlukları kontrol edildi. Anahtar kelimelerde virgül biçimi, tekrarlar ve UTF-8 sınırı da kontrol edildi. [App Store ürün sayfası kuralları](https://developer.apple.com/app-store/product-page/)
- Android, iOS ve uygulamanın dil listeleri karşılaştırıldı. Taslak üretimi geçici bir kopyada iki kez çalıştırıldı ve aynı dil listelerini üretti.
- Atlas ve Pro’da dar satırlar için metin genişliği ölçüldü. Flutter ekran testleri yerel paketler eksik olduğu ve `pub.dev` erişilemediği için çalışmadı.

## Düzeltmeler

- Korece flutter sorusunda yanlış şıkkın hız değeri kaynağa döndürüldü. Çekçede senkronize olmayan şokun anlamını tersine çeviren ifade, İbranicede PR ve QT aralığı terimleri ve Taycada İngilizce kalan ders başlıkları düzeltildi. Rusça ve İtalyancada PEA kısaltmaları tutarlı hale getirildi.
- Atriyal fibrilasyon vakası, monomorfik VT açıklaması ve torsades vakası netleştirildi. Devam eden torsades’te şok ile uzamış QT’ye bağlı tekrarları önlemede magnezyum arasındaki fark bütün dil dosyalarına işlendi. [AHA 2025 yetişkin ileri yaşam desteği kılavuzu](https://cpr.heart.org/en/resuscitation-science/cpr-and-ecc-guidelines/adult-advanced-life-support)
- Atlas etiketleri ve Pro’da uzun çeviriler için satır yerleşimi güncellendi. Mağaza taslakları ve mevcut Fastlane tanıtım metinlerinden ve sürüm notlarından eski 45 dil iddiası çıkarıldı.
- `gu`, `hr`, `ms`, `kn`, `ml`, `mr`, `or`, `pa`, `sl`, `ta`, `te` ve `ur` dilleri kaynak listelerinden ve çalışma dosyalarından kaldırıldı. Bu kodların iOS, Android, uygulama varlıkları veya Fastlane altında yeniden üretilmediği doğrulandı.
