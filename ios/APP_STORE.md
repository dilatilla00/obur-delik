# Recipe Hole: App Store'a çıkış rehberi

App Store Connect'te uygulama kaydı açıldı (paket kimliği `com.dilatilla.recipehole`, SKU `recipehole`). Derlemeyi Claude yükler; aşağıdakileri sen doldurursun.

## Reklam kimlikleri (hazır)

| | Kimlik |
|---|---|
| AdMob uygulama | `ca-app-pub-5651968244627563~3267196002` (Info.plist) |
| Ödüllü (+20 saniye) | `ca-app-pub-5651968244627563/9066317590` |
| Geçiş (bölüm sonu) | `ca-app-pub-5651968244627563/1183958145` |

Gerçek reklam birimleri yalnızca `MAGAZA` bayrağıyla derlenen App Store sürümünde kullanılır. Telefona test için kurulan sürümler Google test reklamı gösterir; kendi reklamına tıklama riskin olmaz.

App Store derlemesi:
```
xcodebuild -project OburDelik.xcodeproj -scheme OburDelik -configuration Release \
  -destination 'generic/platform=iOS' -archivePath build/RecipeHole.xcarchive \
  SWIFT_ACTIVE_COMPILATION_CONDITIONS=MAGAZA -allowProvisioningUpdates archive
```

## 1. App Information (Uygulama Bilgileri)

| Alan | Değer |
|---|---|
| Subtitle (TR) | `Yut, büyü, süreyi yen!` |
| Category | Games → Puzzle (ikincil: Games → Casual) |
| Content Rights | Üçüncü taraf içerik: **Evet** — 3D modeller açık lisanslı (CC0 / CC-BY), oyunda "3D modelleri yapanlar" listesinde |
| Age Rating | Aşağıdaki 5. bölüm |

## 2. Pricing and Availability

- Fiyat: **Ücretsiz**
- Ülkeler: Hepsi, ama **Çin anakarasını çıkar**. Çin için ek güvenlik ve yapay zekâ içerik beyanı isteniyor; uyarı kutuları da bu yüzden çıkıyor.

## 3. Sürüm sayfası (1.0) — Türkçe

**Tanıtım metni** (170)
> Aç gözlü bir delik ol! Kahvaltı sofrasından lunaparka, 16 dünyada istenen eşyaları yut, büyü ve süre bitmeden bölümü tamamla.

**Açıklama**
> Recipe Hole'da her şeyi yutan küçük bir deliksin. Parmağını sürükle, istenen eşyaların altına git ve onları yut. Ne kadar çok yutarsan o kadar büyürsün; büyüdükçe daha büyük şeyleri de yutabilirsin.
>
> 16 DÜNYA, 190'DAN FAZLA BÖLÜM
> Kahvaltı, Manav, Lokanta, Tatlıcı, Bahçe, Deniz, Oyuncak, Spor, Piknik, Buz Pisti, Gece Pazarı, Lunapark ve daha fazlası. Her dünyanın kendi eşyaları ve kendi sürprizleri var.
>
> SÜREYİ YEN
> Her bölümün bir hedefi ve bir süresi var. Acı biberlere dikkat et, altın yumurtayı kaçırma, rakip deliklerden hızlı ol.
>
> TARİF MODU
> Malzemeleri sırayla yut, tarifi tamamla.
>
> GÜÇLENDİRMELER
> Mıknatıs, Büyüt, Dondur ve Süre +10 ile zor bölümleri geç.
>
> KOLEKSİYON, KARAKTERLER VE GÜNLÜK GÖREVLER
> Yuttuğun her yeni eşya koleksiyonuna eklenir. Deliğine yeni karakterler seç, her gün yeni görevleri tamamla, günün bölümünü oyna.
>
> İnternetsiz oynanır. Hesap gerekmez.

**Anahtar kelimeler** (100)
> delik,yut,büyü,bulmaca,hole,yemek,tarif,eşya,toplama,zaman,rahatlatıcı,çevrimdışı,3d,io,kahvaltı

| Alan | Değer |
|---|---|
| Destek URL'si | https://dilatilla00.github.io/recipe-hole/destek.html |
| Pazarlama URL'si | **https://dilatilla00.github.io** (AdMob app-ads.txt'yi bu alan adında arar) |
| Gizlilik politikası URL'si | https://dilatilla00.github.io/recipe-hole/gizlilik.html |
| Telif hakkı | 2026 Atilla Dil |

**Ekran görüntüleri:** `ios/store/screenshots-6.9/` (1320×2868). "iPhone 6.9" Display" bölümüne yükle; Apple diğer boyutları kendisi türetir.

## 4. App Privacy (Uygulama Gizliliği)

**Get Started → Evet, veri topluyoruz.** Oyun kendisi veri toplamaz, ama Google AdMob toplar. Google'ın önerdiği beyan:

| Veri türü | Kullanım amacı | Kimliğe bağlı mı | İzleme için mi |
|---|---|---|---|
| Konum → Yaklaşık konum (Coarse Location) | Üçüncü taraf reklam, Analiz | Hayır | Evet |
| Tanımlayıcılar → Cihaz kimliği (Device ID) | Üçüncü taraf reklam, Analiz | Hayır | Evet |
| Kullanım verisi → Ürün etkileşimi (Product Interaction) | Üçüncü taraf reklam, Analiz | Hayır | Evet |
| Kullanım verisi → Reklam verileri (Advertising Data) | Üçüncü taraf reklam, Analiz | Hayır | Evet |
| Teşhis → Çökme, Performans, Diğer teşhis verileri | Analiz | Hayır | Hayır |

## 5. Yaş derecelendirmesi

- Reklam içeriyor mu (In-App Advertising): **Evet**
- Şiddet, korku, kumar, cinsellik, uyuşturucu, küfür: **Hiçbiri**
- Kullanıcı içeriği, sohbet, konum paylaşımı, web erişimi: **Hayır**
- Satın alma: **Hayır**

Sonuç büyük ihtimalle **4+** olur.

## 6. App Review Information (İnceleme notu)

İletişim bilgilerini doldur, oturum açma gerekmediği için "Sign-in required" kutusunu boş bırak. Not:
> Tek oyunculu, çevrimdışı çalışan bir oyundur; hesap gerekmez. Süre bitince oyuncu isterse ödüllü reklam izleyip 20 saniye ek süre alır. Bazı bölümlerin sonunda kapatılabilir geçiş reklamı gösterilir (en fazla iki bölümde bir, en az 2 dakika arayla). İzleme izni (ATT) ilk açılışta sorulur.

## 7. İngilizce (English U.S.) — isteğe bağlı ama önerilir

Sağ üstteki dil menüsünden **English (U.S.)** ekle.

**Subtitle:** `Swallow, grow, beat the clock`

**Promotional text:**
> Be a hungry hole! From the breakfast table to the funfair, swallow what's asked across 16 worlds, grow bigger and finish before time runs out.

**Description:**
> In Recipe Hole you are a little hole that swallows everything. Drag your finger, slide under the items you need and swallow them. The more you swallow, the bigger you get — and the bigger you get, the bigger things you can swallow.
>
> 16 WORLDS, 190+ LEVELS
> Breakfast, Greengrocer, Diner, Sweet Shop, Garden, Seaside, Toys, Sports, Picnic, Ice Rink, Night Market, Funfair and more. Every world has its own items and surprises.
>
> BEAT THE CLOCK
> Every level has a goal and a timer. Watch out for hot peppers, grab the golden egg and be faster than rival holes.
>
> RECIPE MODE
> Swallow the ingredients in order and complete the recipe.
>
> BOOSTERS
> Magnet, Grow, Freeze and Time +10 help you through the hard levels.
>
> COLLECTION, CHARACTERS AND DAILY MISSIONS
> Every new item you swallow joins your collection. Pick new characters for your hole, complete daily missions and play the level of the day.
>
> Plays offline. No account needed.

**Keywords:** `hole,swallow,grow,puzzle,food,recipe,collect,timer,relaxing,offline,3d,io,eat,casual,arcade`

**Support URL:** `https://dilatilla00.github.io/recipe-hole/destek.html#en`

**Ekran görüntüleri:** `ios/store/screenshots-en-6.9/`

## 8. Yayından sonra

1. AdMob → Uygulamalar → Recipe Hole → **Uygulama ayarları → Uygulama mağazası ayrıntıları → Ekle**: App Store'da Recipe Hole'u ara ve bağla. AdMob incelemesi (genelde 1–2 gün) bundan sonra başlar; o zamana kadar reklam az gelir.
2. AdMob'da **app-ads.txt** durumunun "Doğrulandı" olduğunu kontrol et (https://dilatilla00.github.io/app-ads.txt zaten yayında).

## Yeni sürüm

1. Oyunda değişikliği yap.
2. `MARKETING_VERSION` (örn. 1.1) ve `CURRENT_PROJECT_VERSION`'ı (derleme numarası) artır.
3. Yukarıdaki arşiv komutuyla derle ve yükle.

## 1.1 — What's New (Yenilikler)

**Türkçe**
```
• Her dünya artık kendi temasında: Manav'da meyveler, Tatlıcı'da pastalar, Oyuncakçı'da arabalar ve ördekler…
• Yeni titreşim efektleri: yuttuğun her şeyi hisset! (Mola menüsünden kapatılabilir.)
• Canların dolunca ve günün bölümü hazır olunca bildirim al.
• Bölüm süreleri yeniden dengelendi.
• Küçük hata düzeltmeleri.
```

**English**
```
• Every world now has its own theme: fruit at the grocer, cakes at the sweet shop, cars and ducks at the toy shop…
• New haptics: feel everything you swallow! (Can be turned off in the pause menu.)
• Get a notification when your lives are full and when the daily level is ready.
• Level timers have been rebalanced.
• Minor bug fixes.
```

Ekran görüntüleri: `store/screenshots-6.9/{tr,en}` (6.9" Display) ve `store/screenshots-6.3/{tr,en}` (6.3" Display), dosya adlarındaki sırayla.

## 1.2 — What's New (Yenilikler)

**Türkçe**
```
• Bütün bölümlerde 30 saniye daha fazla süre!
• Dünyalar artık tamamen temalı: Deniz'de kabuklar ve deniz yıldızları, Oyuncakçı'da arabalar ve ördekler… Alakasız eşya yok.
• Küçük iyileştirmeler.
```

**English**
```
• 30 more seconds on every level!
• Worlds are now fully themed: shells and starfish at the seaside, cars and ducks at the toy shop… no more out-of-place items.
• Minor improvements.
```
