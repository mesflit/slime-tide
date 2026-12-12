# Slime Tide

Godot 4.4.1 ile project.godot dosyasını açıp F5'e basın. Android'de parmağınızı, bilgisayarda sol fare tuşuyla imleci yana sürükleyin veya yön tuşlarını kullanın. Kapıdan geçtiğiniz anda slime'ın merkezi hangi taraftaysa o işlem uygulanır. Tam ortada sağ kapı seçilir.

20 birimle başlayın. Bölme aşağı yuvarlanır. Sıfıra düşerseniz bölüm biter. Kabın hedefini tutturduğunuzda en az 25 altın kazanırsınız. Bölüm, altın ve görünümler cihazdaki user://tide.cfg dosyasında tutulur.

Bölümler numaradan üretilir. Her işlem monoton olduğundan her sırada en yüksek sonucu tutmak, ulaşılabilecek en yüksek son miktarı verir. Hedef bunun %67'sinden başlayıp %98'ine kadar yükselir. Kapı sayısı 5'ten 14'e, hız 5,8'den 10,8'e kadar çıkar. Sabit bir son bölüm yoktur. Rastgele sayı dizisi 2.147.483.646 tohumdan sonra tekrar eder.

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
