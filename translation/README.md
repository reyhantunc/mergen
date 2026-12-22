# Deneysel yerel çeviri

Bu klasör paylaşım kopyasında varsayılan olarak çalıştırılmaz. `../README.md` ve `../PUBLICATION_NOTES.md` bilinen test sorununu açıklar. Başarılı model kalitesi veya üretim hazırlığı iddia edilmez.

## Model kaynağı ve atıf

- Model sağlayıcısı / depo: QuickMT, `quickmt/quickmt-en-tr`.
- Sabit revision: `32ae64a2a1373c6057dac8d641cba8e10d0549c6`.
- Kaynak model kartı: https://huggingface.co/quickmt/quickmt-en-tr/blob/32ae64a2a1373c6057dac8d641cba8e10d0549c6/README.md
- İndirme aracı modelin lisansını CC BY 4.0 olarak kaydeder. Asıl model kartını, lisans bilgisini, katkı sahiplerini ve varsa ek kullanım notlarını modelle birlikte koruyun; modelin lisansı proje kodunun lisansı olarak uygulanmaz.
- `download_model.py` model kartını ve ağırlıkları sabit revision'dan indirir ve dosya SHA-256 değerlerini kontrol eder. Bu depoda model ağırlıkları veya özel çeviri veritabanı bulunmaz.

## İsteğe bağlı model imajı oluşturma

Bu adımlar başlangıç betiğine dahil değildir; indirme boyutu ve yerel kaynak tüketimi ayrıca değerlendirilmelidir. Depo kökünden örnek:

```sh
python3 translation/download_model.py /path/to/local-model
# İndirilen README.md model dizininde kalmalıdır.
docker build --build-context model=/path/to/local-model \
  -f translation/Dockerfile -t mergen-local-translation:experimental .
```

Dockerfile, dışarıdan `model` adlı BuildKit build context'i bekler. Bu nedenle ek context vermeden tek başına `docker build -f translation/Dockerfile .` komutu bir model imajı hazırlamaz. Model içeren imajları yayımlamadan önce model kartındaki koşulları ve atıfları ayrıca kontrol edin.

Servisi API'ye bağlamak, çeviri cache volume'u hazırlamak ve kalite testlerini tamamlamak bu yerel yayın paketinin kapsamı değildir. Varsayılan Compose, `Translation__BaseUrl` değerini boş bırakır.
