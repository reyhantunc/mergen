# Mergen — Flutter Web

Masaüstü öncelikli Türkçe haber ve keşif arayüzü. Ana kurulum yönergeleri depo kökündeki `README.md` içindedir.

## Yerel başlangıç

Depo kökünden `./run.sh` çalıştırın. Betik Flutter derlemesini ve aynı-origin API/Nginx kurulumunu hazırlar. Flutter komutu PATH üzerinde değilse `FLUTTER_BIN` değişkeni kullanılabilir.

Doğrulamada kullanılan SDK: Flutter 3.47.7 stable, Dart 3.13.5. SDK gereksinimi `pubspec.yaml` içindedir.

## Arayüz geliştirme

Aşağıdaki komutları bu `frontend` klasöründen çalıştırın:

```sh
flutter pub get
flutter analyze
flutter test --concurrency=1
flutter build web --release --no-web-resources-cdn
```

Dağıtılacak dizin `build/web` klasörüdür. `assets` ve `canvaskit` dahil tüm içeriği sunun. Normal derlemede API aynı origin üzerinden çağrılır; depo kökündeki Compose/Nginx kurulumu bunu sağlar. Salt statik dosya sunmak haber API'sini oluşturmaz.

Farklı bir API origin'i için `--dart-define=API_BASE_URL=https://api.example.com` kullanılabilir; backend üzerinde ilgili origin için CORS yapılandırılması ayrıca gerekir. Depodaki yerel başlangıç bunun yerine aynı-origin proxy kullanır.

## İçerik ve tercihler

Açık/koyu tema, klasik/karma ana sayfa ve oyun görünürlük tercihleri tarayıcıda ayrı anahtarlarla saklanır. Haber API'si erişilemezken uydurma haber veya çevrimdışı haber arşivi gösterilmez. Testlerdeki kurgusal veriler yalnızca test amaçlıdır.

Fotoğraf künyeleri `assets/illustrations/photo-credits.json`, font lisansı `assets/fonts/LICENSE-DejaVu.txt` içindedir. Haber görselleri haberin kendi kaynak bağlantısından gelir; yerel keşif görselleri olay fotoğrafı olarak sunulmaz.

Kaynak kanıtı gerektiren kültür testleri `test/fixtures/culture` altındaki kısa alıntı/kanıt kayıtlarını kullanır. Özel kurulum logları, haber ekran görüntüleri ve tam araştırma metinleri bu depoya dahil edilmez.
