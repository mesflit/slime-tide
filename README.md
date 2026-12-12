# Slime Tide

Godot 4.4.1 ile project.godot dosyasını açıp F5'e basın. Android'de parmağınızı, bilgisayarda sol fare tuşuyla imleci yana sürükleyin veya yön tuşlarını kullanın. Kapıdan geçtiğiniz anda slime'ın merkezi hangi taraftaysa o işlem uygulanır. Tam ortada sağ kapı seçilir.

20 birimle başlayın. Bölme aşağı yuvarlanır. Sıfıra düşerseniz bölüm biter. Kabın hedefini tutturduğunuzda en az 25 altın kazanırsınız. Bölüm, altın ve görünümler cihazdaki user://tide.cfg dosyasında tutulur.

Bölümler numaradan üretilir. Her işlem monoton olduğundan her sırada en yüksek sonucu tutmak, ulaşılabilecek en yüksek son miktarı verir. Hedef bunun %67'sinden başlayıp %98'ine kadar yükselir. Kapı sayısı 22'den 42'ye, hız 5,8'den 10,8'e kadar çıkar. Sabit bir son bölüm yoktur. Rastgele sayı dizisi 2.147.483.646 tohumdan sonra tekrar eder.

## Android

GitHub Actions her gönderimde önce 10.000 bölüm ve sahne açılışını kontrol eder. Başarılı çalışmanın Artifacts alanında SlimeTide-Android bulunur. Bu test APK'sıdır. Google Play dağıtımı için kalıcı yayın anahtarıyla imzalanmış AAB gerekir.

Yerel test için Godot 4.4.1 ile aşağıdaki komutları çalıştırın.

```sh
godot --headless --import
godot --headless --script res://test.gd
godot --headless --quit-after 10
```

## 0.2.0

Sarı halkadan geçince 2 birim slime kazanırsınız. Üst üste topladığınız halkalar bölüm sonundaki altın ödülünü artırır. Dikenler mevcut miktarın %18'ini yukarı yuvarlayarak düşürür. Orta çizgi dikenlerden korunmak için güvenlidir. Kabı taşırmak 30 altına kadar ek ödül verir. Her üç bölümde renk paleti değişir. Ana menüde ses düğmesi bulunur.

Simülasyon testini kayıt dosyanızdan ayrı çalıştırın.

```sh
SLIME_TEST=1 XDG_DATA_HOME="$(mktemp -d)" timeout 45 godot --headless --script res://play_test.gd
```

## 0.3.0

Kapılar arasında 13,5 birim vardır. İlk bölüm 22 kapılıdır. Her bölümde bir kapı eklenir ve 21. bölümden itibaren 42 kapı bulunur. Bonus almadan yapılan simülasyonlarda tam bir koşu yaklaşık 42–57 saniye sürer.

Atölyede oyun içi altın harcayarak yeni bir görünüm üretirsiniz. Her satırda 100 eş olasılıklı sonuç, aşağıdaki yüzdelere göre sınıflara ayrılır.

| Altın | Sade | Nadir | Destansı | Efsanevi | Kozmik |
|---:|---:|---:|---:|---:|---:|
| 50 | 65 | 25 | 8 | 2 | 0 |
| 150 | 0 | 60 | 28 | 10 | 2 |
| 400 | 0 | 0 | 57 | 33 | 10 |
| 1000 | 0 | 0 | 0 | 60 | 40 |

Renkler, desen ve akış hızı her üretimde yeniden hesaplanır. Sade görünümde renk geçişi, Nadir sınıfta hareket, Destansı sınıfta parlama, Efsanevi sınıfta yıldızlar ve Kozmik sınıfta dönen gökkuşağı efekti eklenir. Görünümler kapı matematiğini değiştirmez. Klasik görünümler ve üretilenler koleksiyondan yeniden seçilebilir.

## 0.4.0 • Gelgit

Üç sarı damla toplayınca ekrandaki Gelgit düğmesine dokunun veya boşluk tuşuna basın. Bir sonraki üç damla sırasında engellere doğru sürün. Her kırılan engel 8 altın ve mevcut miktarın %5'i kadar (en az 3 birim) slime verir. Kapılardaki işlemler devam eder. Kazandığınız bölümlerde toplam 10 engel kırınca altın taç otomatik takılır.

Dikenler %18, alçak pres %26, dönen silindir %14, girdap %10 kaybettirir. Pres kalktığında altından geçebilirsiniz. Silindir yana iter, girdap yavaşlatır. Çarpışmayı slime'ın başı belirler. Ekranın dışına uzayan kuyruk engellere takılmaz.

## 0.5.0 · Global Android test

Ana menünün sağ üstünden dil seçilir. Cihaz dili ilk açılışta kullanılır. Desteklenmeyen diller İngilizceye döner. locale_data.gd 40 yerel ayar içerir. Görünüm serileri özel adlarını korur.

GitHub Actions içinde **Android global** iş akışı Godot 4.6.1, Java 17 ve API 36 kullanır. Varsayılan derlemede Google test kimlikleri kullanılır. TestOnly.aab yayın için uygun değildir. Eski **Android APK** iş akışı reklamsızdır.

Bir bölümü kazanınca hazır reklam varsa oyuncu ödülü ikiye katlamayı seçebilir. Ödül yalnızca reklamın kazanım bildirimi gelince verilir. Google UMP izin durumunu denetler. Gerekli bölgelerde menüdeki gizlilik düğmesi tercihleri açar. Gerçek cihazda reklamı tamamlama, erken kapatma, bağlantı kesilmesi, UMP ve sağdan sola yazı yönünü sınayın.

### Yayın öncesi

1. Play Console ve AdMob hesaplarında paket adını com.mesflit.slimetide olarak kullanın. Hedef yaş grubunu ve ülke kapsamını belirleyin. Çocuklara yönelik veya karma kitle için reklam akışını uyarlamadan canlıya geçmeyin.
2. Google AdMob gizlilik mesajlarını yapılandırın. Erişilebilir gizlilik politikası yayımlayın ve oyun içinden bağlantı verin. Veri güvenliği, reklam, içerik derecelendirmesi ve mağaza görsellerini tamamlayın.
3. GitHub Actions Variables alanına ADMOB_APP_ID ve ADMOB_UNIT_ID girin. Secrets alanına güvenli şekilde yedeklenmiş yükleme anahtarının base64 içeriğini UPLOAD_KEY_B64, takma adını UPLOAD_ALIAS ve parolasını UPLOAD_PASSWORD olarak ekleyin. Anahtar ile dosyanın parolası aynı olmalıdır. Anahtarı depoya eklemeyin.
4. Android global iş akışını live seçili olarak elle çalıştırın. İmzalı SlimeTide.aab dosyasını Play Console dahili test kanalında doğrulayın. Sonraki sürümlerde version/code değerini artırın. Bu iş akışı otomatik yayın yapmaz.
