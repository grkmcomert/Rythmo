# Rhythmo yönetim rehberi (Firebase konsolu)

Her kullanıcıyı Firebase konsolundan görebilir ve elle düzenleyebilirsin. İki koleksiyon var:

| Koleksiyon | Kim yazar | Ne işe yarar |
|---|---|---|
| `players/{uid}` | Uygulama ve yönetici | Adı, ilerlemeyi, dili ve protokolü doğrudan düzenleyebilirsin. Uygulama eşitleme sırasında bu değişiklikleri cihaza kaydeder. |
| `grants/{uid}` | Sen (konsol) | Pro, kalpler, gizleme ve tek seferlik düzenlemeler. Uygulama bu belgeyi yazamaz, sadece okur. |

Uygulama bu belgeleri açılışta, öne gelince, ders/sınav bitince ve sıralama açılınca eşitler. Kullanıcı çevrimdışıysa değişiklik internete bağlandığı ilk anda uygulanır.

## Kullanıcıyı bulmak

1. Firestore > `players` koleksiyonu > Filtre: `name == Ahmet`.
2. Belgenin kimliği (ID) kullanıcının `uid`'sidir.
3. Kullanıcı kendi kimliğini Profil > en alttaki **Destek kimliği** satırına dokunarak kopyalayıp sana gönderebilir.

`players` belgesinde: ad, XP, seviye, haftalık/günlük XP, seri, en iyi seri, lig, seri koruma, altın kalp, 60 sn rekoru, en uzun kombo, açılan sandık, bitirilen dersler (`dersId:yıldız`), ritim bazında doğru/yanlış, Pro durumu ve kaynağı (mağaza / grant / PIN), ders kalbi, dil, platform, hatırlatma, protokol, son görülme ve uygulanan son düzenleme numarası (`adminRevApplied`).

## Oyuncu belgesini düzenlemek

`players/{uid}` belgesinde `name`, `xp`, `weekXp`, `todayXp`, `streak`, `bestStreak`, `league`, `freezes`, `goldHearts`, `blitzBest`, `bestCombo`, `chestsOpened`, `lessons`, `rhythmStats`, `lang` ve `protocol` alanlarını düzenleyebilirsin. Örneğin `xp` değerini 500 yaparsan kullanıcı uygulamayı internet bağlantısıyla yeniden açtığında 500 XP görür. Aynı alan iki tarafta da değiştiyse sunucudaki düzenleme önceliklidir. Diğer alanlardaki yerel ilerleme korunur. Haftalık ve günlük XP kendi döneminde geçerlidir. `protocol` değeri bir bölge kimliğidir (`tr`, `eu`, `jp`, `anz` … tam liste: `lib/protocols.dart`) ya da eski sürümlerden kalan `aha`/`erc`; boş bırakılırsa cihaz ülkesinden tahmin edilir, bulunamazsa uygulama ülkeyi sorar.

Seviye, tamamlanan ders sayısı ve sıralama kayıtları ilerlemeden hesaplanır. Pro, ders kalpleri ve sıralamada gizlenme ayarları için aşağıdaki yönetim belgesini kullan.

## Kalıcı ayarlar (`grants/{uid}`)

Belge yoksa oluştur (Belge kimliği = uid). Bu alanlar her eşitlemede okunur; silersen ya da `false` yaparsan geri alınır.

| Alan | Tür | Etki |
|---|---|---|
| `pro` | boolean | `true`: Pro açık (reklamsız, sınırsız kalp, tüm içerik). |
| `until` | timestamp | İsteğe bağlı. Bu tarihten sonra `pro` kendiliğinden kapanır. |
| `hearts` | number | Derse başlarken kalp sayısı (varsayılan 5). `0` ya da yoksa varsayılan. |
| `unlimitedHearts` | boolean | Pro vermeden sınırsız kalp. |
| `hidden` | boolean | `true`: kullanıcı sıralamadan kaldırılır ve yeni puanı yazılmaz (hileci vb.). |

## Tek seferlik düzenleme (`set` + `rev`)

XP, seri, altın kalp gibi kullanıcının oynadıkça değişen değerleri bir kez ayarlamak için:

1. `grants/{uid}` belgesine `set` adında **map** alanı ekle ve içine değiştirmek istediğin alanları yaz.
2. `rev` adında **number** alanını bir artır (ilk seferde `1`, sonra `2`, `3`...).

Cihaz `rev` değerini son uyguladığından büyük görünce `set`'i **bir kez** uygular. Aynı `rev` tekrar uygulanmaz. Uygulandığını `players/{uid}.adminRevApplied` ile görürsün.

`set` içinde kullanılabilen alanlar (yazmadığın alan değişmez):

| Alan | Tür | Etki |
|---|---|---|
| `xp` | number | Toplam XP |
| `weekXp` | number | Bu haftanın XP'si (lig ve haftalık sıralama) |
| `todayXp` | number | Bugünkü XP (günlük hedef) |
| `streak` | number | Gün serisi (bugün çalışılmış sayılır) |
| `bestStreak` | number | En iyi seri |
| `freezes` | number | Seri koruma sayısı |
| `goldHearts` | number | Altın kalp sayısı |
| `league` | number | 0 Bronz, 1 Gümüş, 2 Altın, 3 Elmas |
| `blitzBest` | number | 60 saniye rekoru |
| `bestCombo` | number | En uzun kombo |
| `name` | string | Kullanıcı adı (en az 2 karakter) |
| `unlockAll` | boolean | Tüm dersleri 3 yıldızla tamamlanmış yapar |
| `completeLessons` | array (string) | Verilen ders kimliklerini 3 yıldızla tamamlar (kimlikler `players.lessons` içinde görünür) |
| `removeLessons` | array (string) | Verilen derslerin tamamlanmasını geri alır |
| `resetProgress` | boolean | Önce tüm ilerlemeyi sıfırlar, sonra diğer alanları uygular |

XP'yi düşürürsen uygulama sıralamadaki eski kaydını silip yenisini yazar (kurallar XP'nin azalmasına izin vermediği için).

### Örnek

```
grants/AbC123xyz...
  pro: true
  until: 31 Aralık 2027 23:59
  hearts: 8
  rev: 2
  set: {
    xp: 1500
    goldHearts: 3
    freezes: 2
    streak: 30
  }
```

## Kurallar

`firestore.rules` dosyasında `players` koleksiyonu tanımlı. Kuralları Firebase'e yayınlamadan `players` yazılamaz (uygulama hatayı sessizce yutar):

```
firebase deploy --only firestore:rules
```

ya da Firebase konsolu > Firestore > Kurallar sekmesine dosyanın içeriğini yapıştırıp **Yayınla**.
