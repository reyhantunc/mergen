# Mergen — Haber Radarı

C# / ASP.NET Core, Flutter Web ve PostgreSQL ile geliştirilen Türkçe haber ve keşif portalı. Haber başlıklarını ve kaynak açıklamalarını toplar; özgün yayıncı bağlantısını ve tarihini korur. Tam makale arşivi veya yapay haber üretim servisi değildir.

Bu depo yerel geliştirme önizlemesidir. Kaynak kodunun herkese açık paylaşılması, uygulamanın internet üzerinde güvenli üretim yayınına hazır olduğu anlamına gelmez.

## İçerik

- Gündem, spor, magazin, teknoloji, sağlık, yazılım ve siber güvenlik akışları; kategori filtresi, arama ve haber detayları.
- TRT Haber, NTV, Habertürk, Webrazzi, CISA KEV ve GitHub Security Advisories adaptörleri. Kaynak erişimi ve içerik miktarı dış servislerin durumuna bağlıdır.
- Klasik haber ana sayfası, kalıcı açık/koyu tema tercihi. Önceki karma ana sayfa normal uygulamadan kaldırılmıştır; eski tarayıcı tercihi bu görünümü yeniden açmaz.
- TFF kaynaklı Süper Lig köşesi; kaynaklı Atatürk ve günlük kültür içerikleri.
- Yerel oyunlar, karar araçları, 40 eğlencelik test ve astroloji bölümü. Astroloji ve testler bilimsel değerlendirme veya sağlık tavsiyesi değildir.
- Ayrı dizi, film ve kitap öneri sayfaları.

## Hızlı başlangıç

### Gereksinimler

- Linux, macOS veya Windows üzerinde WSL2 ve Bash. Bu betik yerel Windows PowerShell betiği değildir.
- Git, çalışan Docker Engine/Docker Desktop ve Docker Compose v2 veya üzeri (`up --wait` destekli). Docker Desktop kullanıyorsanız WSL entegrasyonunu etkinleştirin.
- Flutter SDK: bu hazırlık Flutter **3.47.7 / Dart 3.13.5** ile doğrulandı. `frontend/pubspec.yaml` Dart `^3.13.5` ister. Flutter komutu PATH üzerinde olmalı; alternatif olarak `FLUTTER_BIN` belirtin.
- OpenSSL komutu (ilk kurulumda yerel veritabanı parolası üretmek için).
- İlk derlemede SDK paketlerini, Docker imajlarını ve haber kaynaklarını indirmek için internet bağlantısı. API derlemesi Docker içinde .NET SDK 10.0.402 kullanır; normal başlangıç için bilgisayarınıza ayrıca .NET kurmanız gerekmez.

```sh
git clone https://github.com/reyhantunc/mergen.git
cd mergen
./run.sh
```

Tarayıcı: **http://127.0.0.1:8080**

Flutter farklı bir konumdaysa:

```sh
FLUTTER_BIN=/path/to/flutter/bin/flutter ./run.sh
```

`run.sh` Flutter arayüzünü derler; PostgreSQL, migration, API ve Nginx servislerini `mergen-local` Compose projesinde başlatır. Boş bir yerel veritabanı oluşturur, migration'ları uygular ve haber toplamayı açar. Gerçek haberler ilk toplama tamamlandığında görünür; ağ/kaynak hatalarında uydurma haber eklenmez.

İlk başlangıçta rastgele parola içeren, yalnızca sahibinin okuyabildiği `.env` oluşturulur. Bu dosyayı paylaşmayın. `.env.example` yalnızca örnektir; canlı ortam parolanızı buraya kopyalamayın.

### Günlük kullanım

```sh
./run.sh status    # Bu yerel projenin servisleri
./run.sh logs      # Logları izle; Ctrl+C ile çık
./run.sh down      # Servisleri kaldır, veritabanı volume'unu koru
./run.sh up        # Yeniden derle ve başlat
```

8080 kullanımda ise `.env` içindeki `MERGEN_PORT` değerini örneğin `8081` yapıp tekrar başlatın. Yeni adres `http://127.0.0.1:8081` olur. Betik mevcut `.env` dosyasını ve parolayı yeniden üretmez. Var olan volume kullanılırken sadece parolayı değiştirmek veritabanı parolasını değiştirmez.

Web portu yalnızca `127.0.0.1` üzerinde açılır. PostgreSQL ve API için host portu yayımlanmaz. Bu kurulum Kubernetes, özel ağ, Tailscale veya geliştiricinin mevcut veritabanını gerektirmez. Betiği normal kullanıcı hesabınızla çalıştırın; Docker'a erişim yetkiniz olmalı.

## CI/CD ve canlı dağıtım

GitHub Actions iş akışları `.github/workflows` altındadır. Main'e push ve PR açılması otomatik testleri başlatır. Başarılı main koşusu commit'e bağlı bir API/web paketi üretir; canlı dağıtım için Actions içindeki **CD - Approve production package** iş akışını `main` üzerinde başlatıp **production** onay adımını reyhantunc hesabıyla ayrıca onaylamak gerekir.

Mevcut sunucu onaylı paketi dışarıdan bağlantı açmadan çeker; canlı yedeği alır, imajları günceller ve sağlık kontrolü yapar. GitHub'da paket yayımlama işinin yeşil olması tek başına canlı rollout başarısı değildir. Gerçek durum sunucunun agent state/journal kayıtlarındadır. Ayrıntılar, kurulum ve geri dönüş adımları: `docs/cicd.md`.

Bu repository geliştirme için ana kaynak olarak kullanılmalıdır; eski özel çalışma klasörüyle otomatik dosya senkronizasyonu yapılmaz. Canlı PostgreSQL verileri, Secret'lar ve yedekler GitHub'a yüklenmez.

## Testler

Backend testleri için `global.json` ile uyumlu .NET 10 SDK; Python testleri için Python 3 gerekir.

```sh
dotnet test backend/Mergen.Tests/Mergen.Tests.csproj
python3 scripts/test_run.py
cd frontend
flutter analyze
flutter test --concurrency=1
cd ..
python3 scripts/smoke_test.py http://127.0.0.1:8080
```

Smoke test gerçek haber içeren veritabanı bekler; ilk toplama tamamlanmadan veya tüm haber kaynakları erişilemezken başarısız olabilir. Test komutlarındaki örnek veri canlı haber olarak yayımlanmaz.

## Mimari ve dizinler

```text
RSS / Atom / güvenlik JSON kaynakları
              ↓
     ASP.NET Core toplayıcı → PostgreSQL
              ↓
       Aynı-origin okuma API'si
              ↓
          Nginx → Flutter Web
```

- `backend/Mergen.Api`: API, toplayıcı, kaynak adaptörleri, EF Core migration'ları ve hazırlık aşamasındaki yönetim altyapısı.
- `backend/Mergen.Tests`: backend testleri.
- `frontend/lib`: Flutter arayüzü ve yerel içerik/oyunlar.
- `frontend/test`: widget/birim testleri ve kısa kaynak kanıtı fixture'ları.
- `frontend/tool`: içerik ve astronomi verisi hazırlama araçları.
- `translation`: deneysel yerel çeviri servisi, model indirme aracı ve testleri.
- `deploy`: yerel Nginx yapılandırması ve web Dockerfile'ı.
- `compose.yaml`, `run.sh`: bağımsız yerel çalıştırma.

### Temel uç noktalar

- `GET /health`: API canlılığı.
- `GET /ready`: veritabanı bağlantısı.
- `GET /api/categories`
- `GET /api/articles?page=1&pageSize=20&category=gundem&q=arama`
- `GET /api/articles/{id}`
- `GET /api/sports/super-lig`

## Bilinen sınırlar

- Yerel Compose kurulumunda çeviri servisi varsayılan olarak **kapalıdır**. İngilizce özgün içerik okunabilir; Türkçe çeviri mevcutmuş gibi gösterilmez. `translation` deneysel kodu kaynak incelemesi için dahil edilmiştir, hazır ürün garantisi verilmez. Kuyruk, okuyucu önceliği ve kod bloğu koruma testleri CI'da çalışır; model gerektiren iki test model yoksa atlanır. Model dosyaları bu depoda dağıtılmaz ve `run.sh` tarafından indirilmez. Normal API/web dağıtım paketi ayrı çeviri servisi imajını güncellemez.
- Yönetim altyapısı kaynakta bulunur; bu başlangıç betiği yönetici hesabı/parolası oluşturmaz. Tamamlanmış yönetim arayüzü veya internetten erişilebilir güvenli yönetim kurulumu olduğu iddia edilmez.
- Alan adı, HTTPS, kamuya açık sunucu sertleştirmesi, yedekleme/geri yükleme ve izleme bu yerel başlangıç betiğinin kapsamı değildir.
- Haber görselleri varsa haberin kendi kaynak bağlantısından yüklenir; kaynak kullanım koşulları ayrıca değerlendirilmelidir. Kaynaklara erişim, yeniden yayın için sınırsız izin anlamına gelmez.
- Astronomi verileri paketlenmiş 2026–2028 aralığı içindir; destek dışı tarihlerde veri yok durumu gösterilir. Günlük kültür havuzları sonludur ve tekrar eder.
- Flutter Web için SEO sınırlamaları vardır.

## Güvenlik ve haklar

Gerçek `.env`, veritabanı yedeği, yönetici oturumu, kubeconfig veya kişisel kurulum dosyalarını commit etmeyin. Hassas bulguları genel issue içine parolalarla birlikte koymayın.

Kaynak kod için henüz genel bir açık kaynak lisansı seçilmemiştir; deponun görünürlüğü bir MIT/Apache lisansı verildiği anlamına gelmez. Üçüncü taraf varlıklar kendi lisanslarını korur. Fotoğraf kaynakları ve lisansları `PHOTO_CREDITS.md` ile `frontend/assets/illustrations/photo-credits.json` içinde; font lisansı `frontend/assets/fonts/LICENSE-DejaVu.txt` içindedir. Marka varlıkları, kaynak alıntıları ve dış yayıncı içerikleri için topluca hak devri iddia edilmez.

Hazırlık doğrulamaları ve yerel kurulum düzeltmeleri: `PUBLICATION_NOTES.md`.
