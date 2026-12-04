# Rythmo yeniden çalışma raporu

## A · Başlangıç ve ölçüm

`main@9db8518` temel alındı. Önceki turdaki iki derleme hatası, ders karşılaştırması bağlantısı, kısa kaynak etiketleri ve eski Atlas testi düzeltildi. Atlas testi dört sekmenin içeriğini ve taşma olmadığını denetliyor. Ders testinin tam ritim adları ve şok rehberi kontrolleri geçiyor. [İlk onarım](https://github.com/grkmcomert/Rythmo/commit/ecb553f)

| Doğrulama | Başlangıç | A onarımı sonrası |
| --- | --- | --- |
| Flutter paketleri | Başarılı | Başarılı |
| Flutter analizi | 2 hata, 4 uyarı, 32 bilgi | 0 hata, 0 uyarı, 32 bilgi |
| Flutter testleri | 35 geçen sonuç, 4 başarısız olay | 68 test geçti |
| Geçici dil kataloğu | — | 960 anahtar, 16 dilin her birinde 41 eksik |

Flutter 3.50.1 varsayılan analizinde kullanım ömrü bilgileri görünür. `flutter analyze --no-fatal-infos` hata ve uyarıları ayrı değerlendirir. Kısaltmaların ve çeviri bulgularının dil bazındaki sayıları `REWORK_INVENTORY.md` içinde. Ekran tasarımının denetim ölçütleri `DESIGN_PRINCIPLES.md` içinde.

## Klinik inceleme gerekenler

- Polimorfik ventriküler taşikardi ve Torsades de Pointes saha rehberindeki değişiklikleri klinik editör, özellikle devam eden atak ile kendiliğinden biten atak ayrımı ve Türkçe vaka seçenekleri için doğrulamalı. Başlangıç onarımı mevcut doz ve enerji değerlerine dokunmadı. [AHA 2025 yetişkin ileri yaşam desteği, bölüm 16](https://cpr.heart.org/en/resuscitation-science/cpr-and-ecc-guidelines/adult-advanced-life-support)
- Türkçe derin içerik, önceki saha notları ve şok enerjisi satırlarının kaynaklarla kapsamlı karşılaştırması son klinik inceleme listesinde açık.

## Anadil incelemesi gerekenler

Türkçe ve İngilizce kaynak metinleri ile `ar`, `de`, `es`, `fr`, `hi`, `id`, `it`, `ja`, `ko`, `nl`, `pl`, `pt-BR`, `ru`, `sv`, `zh-Hans` ve `zh-Hant` canlı çevirilerinin yeni kapsamını bağımsız anadil okuyucuları henüz incelemedi.
