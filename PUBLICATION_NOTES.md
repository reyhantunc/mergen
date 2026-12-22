# GitHub paylaşım hazırlığı — 22 Aralık 2026

Bu kopya çalışan yerel kurulumdan ayrıdır. Canlı Kubernetes deployment'ları, PostgreSQL verileri, yedekler, özel sunucu adresleri ve operasyonel kurtarma belgeleri kopyalanmadı. Eski Git geçmişi yoktu; bu kaynak kopyasında geçmişten gelen commit'ler bulunmaz.

## Yerel kurulumda giderilen engeller

- Güncel modeldeki yönetim ve kaynak sağlığı tabloları önceki migration snapshot'ında yoktu. Boş veritabanında `PendingModelChangesWarning` kurulumu durduruyordu. `CompleteAdminAndSourceHealth` migration'ı üretildi; `MigrationModelTests` ile model/snapshot eşliği kontrol edildi. Canlı veritabanına uygulanmadı.
- Testlerin ayrı WebApplicationFactory örnekleri aynı statik yönetici giriş kilidini paylaşıyordu; paralel testler beklenmeyen 429 üretiyordu. Backend test assembly'si seri çalışacak şekilde ayarlandı; üretim giriş davranışı değiştirilmedi.
- Günlük kültür testi özel release klasöründen kanıt okuyordu. Yalnızca kısa alıntı/kanıt dosyaları ve kaynak manifesti `frontend/test/fixtures/culture` altına alındı; test bu taşınabilir konuma yönlendirildi. Loglar ve ekran görüntüleri dahil edilmedi.

## Gerçek çalıştırma sonuçları

- Backend: 82/82 test geçti.
- Başlatıcı: 2/2 test geçti; Bash sözdizimi ve Compose yapılandırması kontrol edildi.
- Flutter analiz: sorun bulunmadı. Release web derlemesi tamamlandı.
- İlk tam Flutter koşusunda eksik kültür kanıt dosyası nedeniyle tek hata görüldü; fixture taşındıktan sonra ilgili 4/4 test geçti. Ardından yapılan ikinci tam Flutter koşusunda 386/386 test geçti (exit code 0).
- Boş, ayrı Compose veritabanında migration tamamlandı; API, PostgreSQL ve web sağlıklı duruma geldi. Dokuz kaynak başarıyla toplandı; canlı HTTP smoke test 371 gerçek haber ile geçti (bu sayı kurulum anına aittir ve sabit fixture değildir).
- Asıl çalışan sitede ayrı smoke test de geçti; deployment veya veritabanı değiştirilmedi.

## Açık kalan deneysel test

`python3 -m unittest discover -s translation -p 'test_*.py'` koşusunda 16 testten 13'ü geçti, 2 model testi atlandı ve `test_sentence_splitting_preserves_multiline_code_verbatim` başarısız oldu. Çeviri kodu bu paylaşım hazırlığında düzeltilmedi ve yerel Compose kurulumunda açık değildir. Bu sonuç gizlenmemiştir; otomatik çeviriyi üretime hazır saymayın.

## Yayın durumu

Depo `reyhantunc/mergen` adıyla herkese açık oluşturuldu. Yayınlanan ilk commit `3ee510ed0de6a0aa602e4490a0e15e7deea1d2fc`; GitHub `main` ref'i yerel commit ile karşılaştırılarak eşleştiği doğrulandı. Son kaynak snapshot'ı Gitleaks taramasından bulgu olmadan geçti; bu, her olası gizli bilgi biçiminin bulunabildiği garantisi değildir.

GitHub'dan kimlik bilgisi gerektirmeden temiz bir kopya indirildi. Bu kopyada `run.sh up` yeni `.env` ve boş, bağımsız veritabanıyla çalıştırıldı: migration exit code 0 ile tamamlandı; PostgreSQL, API ve web sağlıklı duruma geldi. Başlatıcı 2/2 test geçti; HTTP smoke test 371 gerçek haberle geçti. Ardından `run.sh down` çalıştırıldı ve test projesinde çalışan konteyner kalmadığı doğrulandı. Bu doğrulama aynı makinede mevcut Docker/Flutter indirme önbelleklerini kullanmıştır; başka işletim sistemleri test edilmiş sayılmaz.

Kaynak kod için genel açık kaynak lisansı henüz seçilmedi. Üçüncü taraf varlıkların atıf ve lisans kayıtları korunmuştur.
