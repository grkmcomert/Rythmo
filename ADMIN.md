# Rhythmo yönetim rehberi (Firebase konsolu)

Her kullanıcıyı Firebase konsolundan görebilir ve elle düzenleyebilirsin. İki koleksiyon var:

| Koleksiyon | Kim yazar | Ne işe yarar |
|---|---|---|
| `players/{uid}` | Uygulama + sen | Kullanıcının tam özeti. Aşağıdaki alanları **doğrudan burada değiştirebilirsin**; uygulama bir sonraki eşitlemede değişikliği cihaza uygular ve artık üzerine yazmaz. |
| `grants/{uid}` | Sen (konsol) | Pro, kalpler, gizleme ve tek seferlik düzenlemeler. Uygulama bu belgeyi yazamaz, sadece okur. |
| `users/{uid}` | Uygulama + sen | Tüm zamanlar sıralaması. Burada `name` ya da `xp` değiştirirsen o da cihaza uygulanır. |

Uygulama bu belgeleri açılışta, öne gelince, ders/sınav bitince ve sıralama açılınca eşitler. Kullanıcı çevrimdışıysa değişiklik internete bağlandığı ilk anda uygulanır.

## En kolay yol: `players/{uid}` belgesini doğrudan düzenle

Uygulama `players` belgesine en son ne yazdığını cihazda saklar. Bir sonraki eşitlemede (açılış, öne gelme, ders bitişi) sunucudaki değer bundan farklıysa onu senin değiştirdiğini anlar: değeri cihaza uygular, sonra belgeyi yeniden yazar. Böylece kullanıcı uygulamayı açıp kapatınca senin yazdığın değer kaybolmaz.

Değiştirebileceğin alanlar: `name`, `xp`, `weekXp`, `todayXp`, `streak`, `bestStreak`, `league`, `freezes`, `goldHearts`, `blitzBest`, `bestCombo`, `lessons` (`dersId:yıldız` listesi), `pro` (true/false), `lessonHearts`, `unlimitedHearts`, `boardHidden`.

- `pro: true` konsoldan Pro verir; `false` konsol ve PIN Pro'sunu kapatır (mağaza aboneliği etkilenmez).
- `grants/{uid}` belgesinde aynı ayar **yazılıysa** (örneğin `pro`), her eşitlemede `grants` kazanır.
- Kullanıcının o güne kadar hiç başarılı eşitlemesi olmadıysa (uygulamanın bu sürümüyle ilk açılış), ilk eşitleme yalnızca yazar; düzenlemeyi ondan sonra yap.

## Kullanıcıyı bulmak

1. Firestore > `players` koleksiyonu > Filtre: `name == Ahmet`.
2. Belgenin kimliği (ID) kullanıcının `uid`'sidir.
3. Kullanıcı kendi kimliğini Profil > en alttaki **Destek kimliği** satırına dokunarak kopyalayıp sana gönderebilir.

`players` belgesinde: ad, XP, seviye, haftalık/günlük XP, seri, en iyi seri, lig, seri koruma, altın kalp, 60 sn rekoru, en uzun kombo, açılan sandık, bitirilen dersler (`dersId:yıldız`), ritim bazında doğru/yanlış, Pro durumu ve kaynağı (mağaza / grant / PIN), ders kalbi, dil, platform, hatırlatma, protokol, son görülme ve uygulanan son düzenleme numarası (`adminRevApplied`).

## Kalıcı ayarlar (`grants/{uid}`)

Belge yoksa oluştur (Belge kimliği = uid). Bu alanlar her eşitlemede okunur. Yalnızca belgede **yazılı olan** alanlar uygulanır; daha önce yazdığın bir alanı silersen varsayılana döner, `false` yaparsan kapanır.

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

Cihaz `rev` değerini son uyguladığından büyük görünce `set`'i **bir kez** uygular. `rev`'i artırmayı unutsan da `set`'in içeriğini değiştirdiğinde yeni içerik bir kez uygulanır. Aynı içerik tekrar uygulanmaz. Uygulandığını `players/{uid}.adminRevApplied` ile görürsün.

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
