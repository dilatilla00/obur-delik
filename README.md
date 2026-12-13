# Recipe Hole

Tarayıcıda oynanan 3D delik oyunu. Deliği sürükle, istenen eşyaları yut, büyü. Her bölüm 1 dakika.

**Oyna:** https://dilatilla00.github.io/recipe-hole/

- 16 dünya, 192 bölüm, ardından sonsuz bölümler ve her gün yeni bir günlük bölüm
- 10 boya kadar büyüyen delik, rakip delikler, güçlendirmeler, hediye kutuları, çılgın mod
- Her biri ayrı güce sahip 12 karakter
- Türkçe ve İngilizce (telefonun diline göre açılır, menüden değiştirilebilir)
- Tarif modu: malzemeleri sırayla yut, 24 tarif
- Telefonda parmakla, bilgisayarda fare ya da ok tuşlarıyla oynanır

## Bilgisayarında çalıştırma

```bash
python3 -m http.server 8000
```

Sonra tarayıcıda http://localhost:8000 adresini aç.

## iPhone uygulaması

`ios/OburDelik.xcodeproj` oyunu internetsiz çalışan bir iPhone uygulamasına sarar. Derlerken bir üst klasördeki oyun dosyaları uygulamanın içine kopyalanır.

1. Projeyi Xcode'da aç.
2. Signing & Capabilities bölümünde kendi geliştirici hesabını (Team) seç; gerekirse paket kimliğini (`com.dilatilla.recipehole`) değiştir.
3. Simülatörde ya da telefonunda çalıştır; App Store için Product > Archive.

Gizlilik politikası: https://dilatilla00.github.io/recipe-hole/gizlilik.html

## Kaynaklar

- [three.js](https://threejs.org) r128 (MIT), `kutuphane/three.min.js`
- Baloo 2 yazı tipi (SIL Open Font License 1.1), `kutuphane/`
- 3D modeller: Objaverse / Sketchfab (CC BY 4.0 ve CC0), Poly Haven ve ambientCG (CC0). CC BY modellerin yapımcıları ve bağlantıları oyunun menüsündeki "3D modelleri yapanlar" ekranında yazıyor. Modeller oyun için sadeleştirildi ve küçültüldü.
