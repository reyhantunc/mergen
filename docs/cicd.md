# Mergen CI/CD

## Akış ve güven sınırı

```text
main'e push / main'e pull request
        ↓ GitHub-hosted ubuntu-24.04
backend + launcher/dağıtım testleri + Flutter analyze/test/build
        ↓ yalnızca başarılı main koşusu
commit SHA etiketli API + web imajları, migration SQL ve manifest artifact'i
        ↓ Actions → CD - Approve production package → Run workflow (main)
production ortamında reyhantunc hesabının manuel onayı
        ↓ GitHub-hosted publish işi
mergen-deploy-RUN_ID adlı herkese açık paket release'i
        ↓ mevcut sunucunun beş dakikalık pull denetimi
onay geçmişi + workflow kimliği + main SHA + dosya bütünlüğü kontrolü
        ↓
korumalı veritabanı yedeği → k3s imaj import → API/migrate → web → canlı smoke
```

Canlı sunucuya GitHub Actions runner kurulmaz. PR kodları veya GitHub'dan indirilen shell/Python betikleri burada çalıştırılmaz; agent yalnızca yerel olarak incelenip root sahipliğinde kurulan kodu çalıştırır. GitHub'a kubeconfig, SSH anahtarı, veritabanı parolası veya canlı yedek gönderilmez. Agent, herkese açık GitHub API/release uç noktalarını **GitHub token'ı olmadan** okur. Yeni açık sunucu portu gerekmez.

Bu tasarım mevcut Linux/k3s/amd64 Mergen makinesi içindir. Bilgisayar kapalıysa veya ağ yoksa canlı dağıtım yapılmaz; sonraki denetim beklenir. GitHub API rate limit/ağ hatası veya eksik onay durumunda deployment değiştirilmez.

## Normal kullanım

1. GitHub deposunu ana kaynak kabul edin. Değişiklikleri bir branch üzerinde yapıp PR açın; yalnızca incelenen değişiklikleri main'e alın.
2. Actions içindeki **CI** koşusunun ilgili commit için başarılı olmasını bekleyin. PR koşusu başarılı olsa bile dağıtım için aynı SHA'lı başarılı **main** koşusu gerekir.
3. **CD - Approve production package** iş akışında **Run workflow** seçin; branch olarak `main` kullanın.
4. Seçilen CI koşusunu, değişen kodu ve `migrations.sql` artifact'ini inceleyin. **Review deployments** üzerinden `production` için onay verin veya reddedin.
5. Onaydan sonra paket release'i yayımlanır. Sunucu yaklaşık beş dakika içinde paketi fark eder ve ayrıca doğrular.
6. Gerçek canlı durumu sunucudaki journal ve `state.json` üzerinden kontrol edin; yalnızca GitHub publish işinin yeşil olması canlı rollout kanıtı değildir.

Tek hesaplı kullanım için reyhantunc kendi başlattığı isteği ayrı onay adımında onaylayabilir; iki farklı kişiyle görev ayrılığı olduğu iddia edilmez. `production` yalnızca main branch'ine açıktır; gerekli reviewer reyhantunc'tur ve admin bypass kapalıdır. Repo sahibi güvenlik ayarlarını değiştirebildiğinden GitHub hesap güvenliği ayrıca önemlidir.

`main` onay beklerken ilerlerse eski SHA dağıtılmaz; yeni main CI koşusundan sonra **yeni** CD koşusu başlatın. Önceden onaylanmış CD koşusunun tekrar çalıştırılması kabul edilmez (`run_attempt` 1 olmalı). Başarısız dağıtım otomatik olarak aynı release ile tekrar denenmez; logları inceleyip yeni bir CD isteği açın.

## CI kapsamı

- .NET backend testleri ve PostgreSQL model/migration eşliği.
- Flutter analyze, test ve release web build.
- `scripts/test_*.py` başlatıcı, paketleme ve dağıtım politikası kontrolleri.
- Başarılı main için gerçek Docker API/web imajlarının arşivlenmesi.
- İdempotent migration SQL ve dosya SHA-256 bütünlük manifesti.

İmajlar tam commit SHA'sıyla etiketlenir; `latest` kullanılarak canlı güncellenmez. Docker save çıktısı yalnızca doğrulanan iki imajın manifest/config/layer dosyalarını taşıyan Docker-only arşive dönüştürülür; agent OCI `index.json`/`oci-layout`, legacy `repositories`, yinelenen yollar ve referans dışı dosyaları reddeder. Böylece doğrulanan metadata ile containerd'nin içe aktardığı format farklılaşmaz. PR koşularının yazma yetkisi ve canlı ortam erişimi yoktur. GitHub Actions referansları doğrulanmış tam commit SHA'larına sabitlenmiştir. Dış katkıcı koşuları için repository onayı gerekir.

Deneysel `translation` testindeki mevcut hata bu akışta gizlice düzeltilmiş sayılmaz: ayrı çeviri servisi bu pipeline tarafından build/rollout edilmez. Mevcut Kubernetes çeviri deployment'ı korunur. Bu CI'nin yeşil olması deneysel çeviri testinin geçtiği anlamına gelmez.

## Sunucudaki kontrollü agent

İlk kurulum yalnızca mevcut Mergen sunucusunda, incelenmiş checkout'tan root olarak yapılır:

```sh
bash scripts/install_cd_agent.sh
```

Installer önce mantıksal veritabanı yedeği alıp doğrular; sonra şunları kurar:

- `/usr/local/lib/mergen-cd/`: root sahipliğinde `cd_agent.py`, `cd_policy.py`, `smoke_test.py`.
- `/etc/systemd/system/mergen-cd.service` ve `mergen-cd.timer`.
- `/var/lib/mergen-cd/`: yalnızca root tarafından erişilen state, paketler ve yedekler.

Agent root yerel yönetim yetkisiyle mevcut k3s kubeconfig'ini kullanır; GitHub Actions'a bu yetki verilmez. Sabit `mergen` namespace'indeki yalnızca `mergen-api` ve `mergen-web` deployment imajları (API migration init container'ı dahil) güncellenir. PostgreSQL/PVC, çeviri, Gitea ve izleme deployment'larına değişiklik uygulanmaz. Mevcut env/Secret referansları, AppArmor ve resource ayarları korunur.

Agent kurulu Python kodunu GitHub'daki yeni sürümünden kendiliğinden güncellemez. Dağıtım politikasını değiştirmek ayrıca yerel root incelemesi ve açık güncelleme gerektirir. Installer var olan service dosyasını sessizce üzerine yazmaz.

### Denetleme ve durdurma

```sh
systemctl status mergen-cd.timer
journalctl -u mergen-cd.service -n 80 --no-pager
sudo python3 /usr/local/lib/mergen-cd/cd_agent.py --check
sudo systemctl start mergen-cd.service
sudo systemctl disable --now mergen-cd.timer
```

Oneshot service çalışmasını bitirdiğinde `inactive (dead)` görünmesi normaldir; son `Result=success` ve timer'ın `active (waiting)` olması kontrol edilir. Agent yalnızca onaylı yeni release varsa deployment yapar. `--check` onay metadatasını doğrular; imajları indirmez veya canlıyı güncellemez.

`/var/lib/mergen-cd/state.json` gerçek dağıtım sonucunu, commit'i ve yedek yolunu tutar. `status=deployed` başarılı canlı smoke ve imaj readback'inden sonra yazılır. `applying` durumunda takılırsa veya `failed` ise otomatik başarı varsaymayın; log ve canlı imajları inceleyin. GitHub'daki publish environment durumu yalnızca onaylı paketin sunucuya teslim için yayımlandığını anlatır.

Yedek ve paketler otomatik olarak silinmez. Disk kullanımını izleyin; eski kayıtları geri dönüş ihtiyacına göre yalnızca yerel yönetici temizlemelidir. Yedekler canlı veriler içerebilir ve depoya konmamalıdır. Her denetim GitHub'a yeni bir yazma isteği göndermez.

## Migration ve geri dönüş

Agent indirme/bütünlük kontrollerinden sonra, deployment güncellemesinden önce PostgreSQL `pg_dump -Fc` yedeği ve deployment/patch snapshot'ı alır; arşivi `pg_restore --list` ve SQL üretimiyle doğrular. Kurulum öncesi yedeğin ayrıca geçici veritabanına restore testi yapılmıştır; bunu tüm gelecek yedekler için otomatik restore testi diye yorumlamayın.

Paketleme ve agent, SQL'de `DROP`, `TRUNCATE`, `DELETE FROM` veya `ALTER COLUMN` gibi yıkıcı işlemler görürse durur. Bu muhafazakâr kontrol her veritabanı değişikliğinin semantik olarak güvenli olduğunu veya SQL dosyasının imajdaki migration koduyla aynı işlemleri yaptığını kanıtlamaz: gerçekte migration'ı yeni API imajının init container'ı çalıştırır. Onay sırasında hem migration SQL'i hem de ilgili uygulama/migration kodu ve geriye uyumluluk incelenmelidir. Yıkıcı veya geriye uyumsuz değişiklikler ayrı bakım/restore planı gerektirir.

Rollout/sağlık kontrolü başarısız olursa agent önceki API/init ve web imajlarını geri yüklemeyi ve canlı smoke kontrolünü tekrar denemeyi dener. Veritabanı **otomatik olarak eski yedeğe döndürülmez**: additive migration'lar korunur, veri kaybı oluşturabilecek kör restore yapılmaz. Rollback de başarısızsa açık hata ve operatör müdahalesi gerekir.

İncelenmiş bir backup klasöründeki önceki image patch'leri gerekirse yerel yönetici tarafından uygulanabilir:

```sh
# BACKUP değerini state.json/logdaki doğru korumalı klasöre ayarlayın.
jq '."mergen-api".rollback' "$BACKUP/patches.json" | kubectl -n mergen patch deployment mergen-api --type=strategic --patch-file=/dev/stdin
jq '."mergen-web".rollback' "$BACKUP/patches.json" | kubectl -n mergen patch deployment mergen-web --type=strategic --patch-file=/dev/stdin
kubectl -n mergen rollout status deployment/mergen-api --timeout=240s
kubectl -n mergen rollout status deployment/mergen-web --timeout=240s
python3 scripts/smoke_test.py http://127.0.0.1:30880
```

Bunlar genel kullanıcı için rastgele çalıştırılacak sıfırlama komutları değildir. Canlı DB restore işlemi ayrıca planlanmalıdır.

## Kaynak referansları

- GitHub deployment environment/reviewer kuralları: https://docs.github.com/en/actions/reference/workflows-and-actions/deployments-and-environments
- GitHub workflow review history API: https://docs.github.com/en/rest/actions/workflow-runs#get-the-review-history-for-a-workflow-run
- Herkese açık depolarda self-hosted runner riskleri: https://docs.github.com/en/actions/reference/security/secure-use
