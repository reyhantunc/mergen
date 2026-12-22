# Günün Atatürk Sözü — kaynak ve doğrulama kaydı

Doğrulama: **3 Aralık 2026**. Derlemede **15 farklı kısa alıntı** bulunur.

## Yöntem ve sınırlar

- Dört resmî Atatürk Araştırma Merkezi sayfası gerçek tarayıcıyla açılarak sayfa gövdesi okundu. Doğrudan HTTP isteği 403 döndüğü için arama özeti değil, canlı tarayıcının görünen metni kullanıldı.
- Aşağıdaki 15 alıntının her biri, ilgili sayfanın gövde metninde yalnızca beyaz alanlar birleştirilerek birebir programatik olarak doğrulandı. Metinler yerel `ataturk_quotes.dart` listesindeki sıradadır; çalışma zamanında uzak hizmet, ücretli API veya uydurma yedek söz yoktur.
- ATAM'ın yayımladığı Türkçe aktarım esas alınmıştır; tarihî özgün imlanın aynısı olduğu iddia edilmez. Kısa alıntılar daha uzun paragraflardan tam cümlelerdir; paragrafın tamamı kopyalanmaz. Her alıntının konu başlığı, sayfada verilen yılı (varsa) ve yayın künyesi birlikte saklanır.
- Sayfalardaki **27 Haziran 2023**, sayfanın yayın tarihidir; sözlerin söylendiği tarih olarak kullanılmaz.[1][2][3]
- “Sanat, güzelliğin ifadesidir.” için 1928 yalnızca kaynak derginin yayın yılıdır. “Fikirler ve devrimler, sanatla yayılır.” için sözün yılı sayfada belirtilmediğinden yıl üretilmemiştir.[3]
- Kaynakçada görünen kısaltmalar ATAM'dan korunmuştur; tam kitap adları veya kesin konuşma günleri tahmin edilmemiştir. Anı aktarımı niteliğindeki kaynaklar, orijinal konuşma tutanağı gibi sunulmaz.

## Günlük seçim ve arayüz

Türkiye'nin sabit UTC+03 takvim tarihi esas alınır. Bu tarihin 1970-01-01'e göre tam gün farkı, negatif tarihlerde de güvenli modül ile 15'lik listeye eşlenir. Günler ardışık alıntıları seçer, liste 15 günde bir döner; bu “ayın günü” veya rastgele seçim değildir. Saat testlerde enjekte edilir. Açık köşe ve sayfa dakikada bir güncellenir; arka plandan dönüldüğünde hemen yeniden kontrol edilir. Zamanlayıcı ve yaşam döngüsü gözlemcisi dispose sırasında temizlenir. Tam sayfada bağlam/künye görünür; köşede daha kısa görünüm ile tam alıntı ve tıklanabilir kaynak korunur. Her iki yüzeyde aynı gün aynı söz seçilir.

Kaynak düğmeleri yalnızca kullanılan HTTPS alan adlarına izin verir: `atam.gov.tr`, mevcut kronoloji için `ata.msb.gov.tr`, biyografi için `www.ktb.gov.tr`, fotoğraf künyesi için `commons.wikimedia.org`. Kullanıcı bilgisi, standart dışı port, kontrol karakterleri, ters eğik çizgi, aldatıcı alt alan adları ve güvenli olmayan şemalar reddedilir. Mevcut arşiv portresi ve sekiz dönüm noktalı resmî tarihçe korunmuştur.

## Doğrulanan kısa alıntılar

1. **“Türkiye Cumhuriyeti’nin temeli kültürdür.”**[1]
   - Bağlam/künye: 1936 · Kültürün tanımı · Afetinan, Atatürk Hakkında H.B., s. 261-262.
2. **“En önemli ve verimli görevlerimiz, eğitim ve öğretim işleridir.”**[2]
   - Bağlam/künye: 1922 · Eğitim ve öğretimin önemi · Atatürk’ün MA.D., s. 10.
3. **“Sanat, güzelliğin ifadesidir.”**[3]
   - Bağlam/künye: Güzel sanatların tanımı · Ahmet Cevat Emre, Muhit Mec., Sene: 1, No: 2, 1928, s. 84 (yayın künyesi).
4. **“Bizim uyumlu, zengin dilimiz yeni Türk harfleriyle kendini gösterecektir.”**[4]
   - Bağlam/künye: 1928 · Yeni Türk harfleri · Atatürk’ün MA.D., s. 26.
5. **“Kitap yazma ve çeviri işleri, millî egemenliğin dayanağı ve millî kültürün en önemli yayılma araçlarıdır.”**[1]
   - Bağlam/künye: 1923 · Millî kültürü yükseltmek · Atatürk’ün S.D.I, s. 289.
6. **“Memlekette eğitim ve öğretim ışığının yayılmasına ve en derin köşelere kadar işlemesine özellikle gözlerimizi çeviriyoruz.”**[2]
   - Bağlam/künye: 1924 · Eğitim ve öğretimin önemi · Atatürk’ün S.D.I, s. 316.
7. **“Fikirler ve devrimler, sanatla yayılır.”**[3]
   - Bağlam/künye: Güzel sanatların önemi · Atatürk’ten B.H., s. 84 · Kaynakta sözün yılı belirtilmiyor..
8. **“Kazandıklarımızla avunmayı ve özellikle gururlanmayı asla düşünmemeliyiz.”**[4]
   - Bağlam/künye: 1928 · Yeni Türk harfleri · Yeni Türk Yazısı ile İlk Kıraat, 1928, s. 7.
9. **“Millî kültürümüzü, çağdaş uygarlık düzeyinin üstüne çıkaracağız.”**[1]
   - Bağlam/künye: 1933 · Millî kültürü yükseltmek · Atatürk’ün S.D.II, s. 272.
10. **“Milletimizin siyasal, toplumsal hayatında, milletimizin fikrî eğitiminde rehberimiz bilim ve teknik olacaktır.”**[2]
   - Bağlam/künye: 1922 · Okulun anlamı, önemi ve görevi · Atatürk’ün S.D.II, s. 43.
11. **“Sanatçı el öpmez; sanatçının eli öpülür!”**[3]
   - Bağlam/künye: 1930 · Elini öpmek isteyen tiyatro sanatçılarına · Vasfı Rıza Zobu, O Günden Bu Güne, s. 323.
12. **“Millî duygu ile dil arasındaki bağ çok kuvvetlidir.”**[4]
   - Bağlam/künye: 1930 · Millî duygu ve dil · Sadrı Maksudi Arsal, Türk Dili İçin.
13. **“Fikirler zor ve şiddetle, top ve tüfekle asla öldürülemez!”**[1]
   - Bağlam/künye: 1922 · Fikrin gücü · Atatürk’ün R.Y.G.S., s. 135-136.
14. **“Milletleri kurtaranlar yalnız ve ancak öğretmenlerdir.”**[2]
   - Bağlam/künye: 1925 · İzmir’de öğretmenlere konuşması · M.E.İ.S.D.I, s. 25.
15. **“En büyük gerçekler ve ilerlemeler, fikirlerin serbest ortaya konması ve karşılıklı tartışılması ile meydana çıkar ve yükselir.”**[1]
   - Bağlam/künye: 1930 · Fikrin gücü · Afetinan, M.B. ve M.K. Atatürk’ün El Yazıları, s. 473.

## Sources

[1] https://atam.gov.tr/kultur-ve-bilim — Atatürk Araştırma Merkezi · Kültür ve Bilim
[2] https://atam.gov.tr/milli-egitim — Atatürk Araştırma Merkezi · Millî Eğitim
[3] https://atam.gov.tr/guzel-sanatlar — Atatürk Araştırma Merkezi · Güzel Sanatlar
[4] https://atam.gov.tr/harf-ve-dil-devrimi — Atatürk Araştırma Merkezi · Harf ve Dil Devrimi