import 'quiz_models.dart';

/// Original fictional scenarios, stored and played entirely on this device.
const additionalQuizCatalog = <QuizDefinition>[
  QuizDefinition(
    "gece-treni",
    "Gece treninin vagonu",
    "Rayların üstünde dört farklı yolculuk hikâyesi.",
    "weekend",
    QuizContent(
      [
        QuizQuestion(
          "Gece ekspresinde boş bir kompartıman açılıyor. İçinde ne var?",
          [
            "Cam tavandan görünen yıldızlar",
            "Duvar boyunca eski tren biletleri",
            "Keman kutusu ve nota sehpası",
            "Katlanır masa üzerinde şehir maketi",
          ],
        ),
        QuizQuestion(
          "Tren uzun bir tünelde yavaşlıyor. Pencerede ne belirsin?",
          [
            "Tavandaki yıldızların yansıması",
            "Yüz yıl önceki istasyon tabelası",
            "Rayların ritmine uyan ışıklar",
            "Henüz yapılmamış bir köprünün çizimi",
          ],
        ),
        QuizQuestion(
          "Kondüktör bir duraklık sürpriz mola veriyor. Nereye inersin?",
          [
            "Işıksız bir gökyüzü terasına",
            "Terk edilmiş bilet gişesinin sergisine",
            "İstasyondaki küçük gece konserine",
            "Yeni tasarlanmış kıvrımlı perona",
          ],
        ),
        QuizQuestion("Varışta vagonuna hangi adı koyarsın?", [
          "Samanyolu Penceresi",
          "Biletlerin Hafızası",
          "Ray Üstü Ezgi",
          "Yarın İstasyonu",
        ]),
      ],
      [
        QuizResult(
          "Yıldız tavanlı yataklı vagon",
          "Senaryonda tren bir gözlemevine dönüştü. Perdeler açılınca şehir ışıkları geride kalıyor; yolun manzarası bu kez gökyüzünde akıyor.",
        ),
        QuizResult(
          "Bilet müzesi kompartımanı",
          "Bu yolculukta her damganın ardında bir öykü var. Eski gişeler ve unutulmuş durak adları, vagonunu rayların küçük arşivine çevirdi.",
        ),
        QuizResult(
          "Gezici konser vagonu",
          "Rayların tıkırtısına bir keman katıldı. Seçimlerin, varış saatinden çok yol boyunca duyulan melodilerle hatırlanacak bir gece kurdu.",
        ),
        QuizResult(
          "Gelecek peronu atölyesi",
          "Vagonun penceresi henüz kurulmamış istasyonlara bakıyor. Maketler ve köprü eskizleriyle yolculuğun kendisi bir tasarım masasına dönüştü.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "ada-postasi",
    "Issız adanın posta günü",
    "Şişelere değil hayali ada postanesine mektup bırak.",
    "weekend",
    QuizContent(
      [
        QuizQuestion(
          "Adanın postanesine ilk paket geliyor. İçinden ne çıksın?",
          [
            "Kıyı kuşlarının resimli defteri",
            "Deniz fenerinin eski anahtarı",
            "Uzaktan gönderilmiş baharat kutusu",
            "Rüzgârla dönen tahta oyuncak",
          ],
        ),
        QuizQuestion("Posta dağıtım yoluna bir durak ekleyeceksin. Hangisi?", [
          "Kumda yuvaların çevresindeki seyir yolu",
          "Kayalığın üstündeki fener odası",
          "Limanın ortak yemek ocağı",
          "Teknelerin onarıldığı küçük hangar",
        ]),
        QuizQuestion("Pulu tasarlaman isteniyor. Ortasında ne olsun?", [
          "Dalgaya dalan bir sumru",
          "Işığı denize uzanan kule",
          "Açılmış bir sefer tası",
          "Pervanesi dönen yelkenli maket",
        ]),
        QuizQuestion("Son mektubun alıcısına hangi haberi verirsin?", [
          "Göçmen kuşlar koya döndü",
          "Fenerin ışığı yeniden yandı",
          "Ada sofrasında yeni bir tarif var",
          "Rüzgâr oyuncağı sonunda uçtu",
        ]),
      ],
      [
        QuizResult(
          "Kuş koyunun mektupçusu",
          "Hayali adanın haberlerini kanat izlerinden topladın. Posta çantanda kuş çizimleri var; rota, kıyının küçük ziyaretçilerine alan bırakıyor.",
        ),
        QuizResult(
          "Fener nöbetinin habercisi",
          "Bu ada hikâyesinde eski anahtar doğru kapıyı açtı. Mektupların denize uzanan ışığın çevresinde, limanı birbirine bağlayan bir öykü kuruyor.",
        ),
        QuizResult(
          "Liman sofrasının postacısı",
          "Paketlerinin kokusu limana senden önce ulaşıyor. Baharatlar, tarifler ve sefer tasları adanın haberlerini ortak sofraya taşıyor.",
        ),
        QuizResult(
          "Rüzgâr hangarının kuryesi",
          "Adanın posta gününde parçalar yeni oyuncaklara dönüştü. Çantandan çıkan pervane ve tahta kanatlar, kıyıya hareketli bir sergi getirdi.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "corba-kazani",
    "Masal çorbanın tarifi",
    "Gerçek yemek tavsiyesi değil, hayali bir mutfak oyunu.",
    "quizzes",
    QuizContent(
      [
        QuizQuestion("Masal mutfağındaki kazan hangi renkte kaynasın?", [
          "Köz biberin sıcak kırmızısı",
          "Bezelyenin parlak yeşili",
          "Mantarın toprak kahvesi",
          "Balkabağının altın sarısı",
        ]),
        QuizQuestion("Çorbanın yanında hangi hayali ekmek sunulsun?", [
          "Üzerine güneş çizilmiş çıtır dilim",
          "Ot desenli küçük örgü ekmek",
          "Ağaç halkası biçimli somun",
          "Hilal şeklinde yumuşak çörek",
        ]),
        QuizQuestion("Kazan kapağı açılınca hangi sahne görünsün?", [
          "Közleri parlayan açık hava ocağı",
          "Çiy taneli bir bostan",
          "Yağmur sonrası orman patikası",
          "Fenerlerle aydınlanan hasat avlusu",
        ]),
        QuizQuestion("Tarif defterinde çorbanın yanına ne çizersin?", [
          "Alevden bir yelken",
          "Filizlenen bir kaşık",
          "Mantar şapkalı bir kulübe",
          "Kabak biçimli bir fayton",
        ]),
      ],
      [
        QuizResult(
          "Köz güneşi kazanı",
          "Masal çorban açık hava ocağının etrafında şekillendi. Kırmızı yelkenler ve çıtır ekmeklerle sıcak renkli, tamamen hayali bir sofra kurdun.",
        ),
        QuizResult(
          "Bostan sabahı kâsesi",
          "Bu tarifin sayfasında otlar ve filizler dolaşıyor. Hayali kazanını bir bostanın ortasına yerleştirdin; her kaşık resimli bir bahçe sahnesi.",
        ),
        QuizResult(
          "Yağmur ormanı kepçesi",
          "Çorba hikâyenin yolu mantar kulübelerine çıkıyor. Toprak tonları ve ağaç halkalarıyla masal mutfağına ormanın dekorunu taşıdın.",
        ),
        QuizResult(
          "Hasat feneri çorbası",
          "Balkabağından bir fayton avluya yanaştı. Seçimlerin sarı fenerlerle çevrili bir hasat masalı kurdu; bu kâsenin malzemesi hayal gücü.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "dondurma-atlasi",
    "Dondurma gezegenin",
    "Bir tatlı dükkânı değil, yenilebilir bir uzay dekoru tasarla.",
    "quizzes",
    QuizContent(
      [
        QuizQuestion("Dondurma gezegeninin yüzeyi nasıl görünsün?", [
          "Limonlu buz tepeleri",
          "Kakaolu kanyonlar",
          "Çilekli bulut ovaları",
          "Fıstıklı yeşil kraterler",
        ]),
        QuizQuestion("Keşif aracın hangi tatlı ayrıntıyla ilerlesin?", [
          "Şeffaf buz kızakları",
          "Bisküvi paletleri",
          "Pamuk şeker balonu",
          "Külah biçimli tekerlekler",
        ]),
        QuizQuestion("Gezegenin halkasını hangi malzemeden hayal edersin?", [
          "Narenciye dilimi ışıkları",
          "İnce çikolata şeritleri",
          "Pembe meyve buharları",
          "Kavrulmuş tane uyduları",
        ]),
        QuizQuestion("Hayali uzay menüsüne bir isim yaz. Hangisi?", [
          "Kutup Limonu",
          "Kakao Yarığı",
          "Çilek Bulutsusu",
          "Yeşil Yörünge",
        ]),
      ],
      [
        QuizResult(
          "Limon kutbunun kartografı",
          "Tatlı uzayının haritasında buz sırtları parlıyor. Kızakların ve narenciye ışıklarının çevrelediği ferah renkli bir kurgu gezegen çizdin.",
        ),
        QuizResult(
          "Kakao kanyonunun gezgini",
          "Bisküvi paletlerin koyu renkli vadilerden geçiyor. Bu hayali dondurma dünyası, çikolata halkalarıyla çevrili büyük bir kanyon maketi oldu.",
        ),
        QuizResult(
          "Çilek bulutunun pilotu",
          "Balonun pembe ovaların üzerinde süzülüyor. Tatlı gezegenini sert kayalar yerine meyve buharları ve pamuk gibi bulutlarla kurguladın.",
        ),
        QuizResult(
          "Fıstık kraterinin kâşifi",
          "Yeşil yüzeyde külah tekerleklerinin izleri var. Tane uyduların çevresinde döndüğü bu küçük dünya, hayali uzay pastanesinin yeni vitrini.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "kayip-tablo",
    "Kayıp tablonun odası",
    "Bir müze gizeminde hangi izi takip edeceksin?",
    "siber-guvenlik",
    QuizContent(
      [
        QuizQuestion("Tablonun yerinde kalan çerçevede ne fark edersin?", [
          "Boyanın altında silik tarih",
          "Köşeye sıkışmış nakliye etiketi",
          "Vernikte saklı minik bir yansıma",
          "Çerçevenin arkasında nota dizisi",
        ]),
        QuizQuestion("Müze görevlisi dört odayı açıyor. Hangisine girersin?", [
          "Restorasyon arşivine",
          "Eserlerin paketlendiği depoya",
          "Işık deneylerinin yapıldığı salona",
          "Eski konser kayıtlarının odasına",
        ]),
        QuizQuestion("Bulduğun zarfı açınca ne çıkmasını istersin?", [
          "Üst üste çizilmiş iki eskiz",
          "Birbirini tutmayan teslim fişleri",
          "Tabloyu başka açıdan gösteren fotoğraf",
          "Resim renkleriyle eşleşen bir beste",
        ]),
        QuizQuestion("Kurgu gizemin son sahnesi nerede geçsin?", [
          "Boyanın altındaki ilk resmin önünde",
          "Yanlış etiketlenmiş sandığın yanında",
          "Aynalı sergi koridorunda",
          "Tablonun sergilendiği konser sahnesinde",
        ]),
      ],
      [
        QuizResult(
          "Alt katman iz sürücüsü",
          "Bu müze hikâyesinde cevap yüzeyin altında saklıydı. Eskizler ve silik tarihler, kayıp tablonun önceki hâline açılan bir kapı kurdu.",
        ),
        QuizResult(
          "Sandık rotası çözücüsü",
          "Etiketler seni müzenin görünmeyen yollarına götürdü. Kurgu çözümün bir suç ithamı değil; yer değiştiren sandıkların eğlenceli karışıklığı.",
        ),
        QuizResult(
          "Yansıma odasının konuğu",
          "Tablonun öyküsünü tek bir bakışla kapatmadın. Aynalar ve fotoğraf açılarıyla gizemi ışığın değiştirdiği küçük bir sahneye dönüştürdün.",
        ),
        QuizResult(
          "Renklerin bestecisi",
          "Bu kayıp eserin izi bir melodiye bağlandı. Notayla renk yan yana gelince müze gizemin, son perdesi konser olan resimli bir öykü oldu.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "mini-sinema",
    "Bir dakikalık filmin",
    "Kısa bir sahneden kendi mini sinemanı çıkar.",
    "magazin",
    QuizContent(
      [
        QuizQuestion("Bir dakikalık filmin ilk karesi hangisi?", [
          "Boş durakta unutulmuş kırmızı şemsiye",
          "Aynı kapıdan üç kez çıkan kurye",
          "Penceredeki bitkinin hızla uzayan gölgesi",
          "İki balkondan karşılıklı sallanan mendil",
        ]),
        QuizQuestion("Kamerayı nasıl hareket ettirirsin?", [
          "Şemsiyeye doğru yavaşça yaklaşırım",
          "Kuryeyi sabit açıdan tekrar izlerim",
          "Gölgenin peşinden zeminde kayarım",
          "İki balkonu tek geniş kareye alırım",
        ]),
        QuizQuestion("Filmin ortasında hangi küçük olay olsun?", [
          "Şemsiye rüzgârla kendi kendine açılır",
          "Kurye her çıkışta farklı şapka takar",
          "Gölge tavana bir orman çizer",
          "Bir mendil kâğıt uçağa dönüşür",
        ]),
        QuizQuestion("Son karede ne kalsın?", [
          "Islak asfaltta kırmızı bir yansıma",
          "Kapıda üst üste duran üç şapka",
          "Odanın duvarında yaprak şekilleri",
          "Balkonlar arasında uçan bir not",
        ]),
      ],
      [
        QuizResult(
          "Kırmızı şemsiye kısa filmi",
          "Mini sineman bir nesnenin sessiz yolculuğunu izliyor. Yavaş kamera ve yağmur yansımalarıyla bir dakikaya küçük bir görsel öykü sığdırdın.",
        ),
        QuizResult(
          "Üç şapkalı kurye komedisi",
          "Kapı her açıldığında sahnenin kuralı biraz değişti. Tekrarlanan kadrajın içindeki farklı şapkalar, filminin komik ritmini kurdu.",
        ),
        QuizResult(
          "Gölge ormanı animasyonu",
          "Duvarlar bu filmde boş kalmadı. Bir saksının gölgesinden büyüyen orman, odanı bir dakikalığına el yapımı bir animasyon dünyasına çevirdi.",
        ),
        QuizResult(
          "Balkon mektubu sahnesi",
          "Kameran iki ayrı pencereyi aynı hikâyede buluşturdu. Mendiller ve kâğıt uçaklarla diyalogsuz ama mesajı olan küçük bir film kurdun.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "ses-avcisi",
    "Şehrin ses albümü",
    "Gündelik seslerden hayali bir parça düzenle.",
    "magazin",
    QuizContent(
      [
        QuizQuestion("Ses kaydı oyununun ilk örneği hangisi?", [
          "Yağmurun tenteye vuruşu",
          "Vapurun uzun düdüğü",
          "Pazar yerindeki çağrılar",
          "Bisiklet zincirinin dönüşü",
        ]),
        QuizQuestion("Parçanın ritmini hangi sesle kurarsın?", [
          "Aralıklı su damlaları",
          "İskeleye vuran dalgalar",
          "Tezgâhta yan yana konan kasalar",
          "Pedal çevrildikçe gelen tıkırtı",
        ]),
        QuizQuestion("Albümün ortasına hangi duraklamayı koyarsın?", [
          "Yağmur dinince kalan tek damla",
          "Vapur uzaklaşınca açılan sessizlik",
          "Pazar toplanınca boşalan sokak",
          "Bisiklet yavaşlayınca duran tekerlek",
        ]),
        QuizQuestion("Kapağa hangi ayrıntıyı çizersin?", [
          "Bir tentenin mavi kıvrımı",
          "İskeleden ayrılan beyaz çizgi",
          "Üst üste renkli kasa dikdörtgenleri",
          "Daire içinde birbirine bağlı dişliler",
        ]),
      ],
      [
        QuizResult(
          "Tente altı yağmur kaydı",
          "Şehir albümünün ölçüsünü damlalar belirledi. Küçük vuruşlarla başlayıp son bir damlayla biten, hayali bir yağmur parçası düzenledin.",
        ),
        QuizResult(
          "İskele yankısı plağı",
          "Uzun bir düdük dalga ritmine karışıyor. Albümün bir kıyıdan uzaklaşan vapurun bıraktığı boşluğu da müziğin parçası olarak kullanıyor.",
        ),
        QuizResult(
          "Pazar korosu kaseti",
          "Kasalar ve çağrılar aynı sokak parçasında buluştu. Senin hayali kaydın, pazarın kurulmasından toplanmasına kadar değişen bir ses sahnesi.",
        ),
        QuizResult(
          "Pedal döngüsü single'ı",
          "Zincirin tıkırtısı bu parçanın metronomu oldu. Dönüşler hızlanıp yavaşlarken şehir albümün mekanik bir ses oyuncağına dönüştü.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "karton-sehir",
    "Karton şehrin meydanı",
    "Bir kutu kartondan nasıl bir şehir yükselir?",
    "gundem",
    QuizContent(
      [
        QuizQuestion("İlk karton parçayı hangi yapıya katlarsın?", [
          "Kemerli bir köprü",
          "İç avlulu bir ev",
          "Basamaklı bir açık hava sahnesi",
          "Döner çatılı bir gözlem kulesi",
        ]),
        QuizQuestion("Meydandaki boş alanı neyle bağlarsın?", [
          "Mavi kâğıt kanallarla",
          "İnce geçitli avlularla",
          "Yarım daire oturma sıralarıyla",
          "Yüksekten geçen yürüyüş şeritleriyle",
        ]),
        QuizQuestion("Şehrin gece aydınlatması nasıl görünsün?", [
          "Köprü altından yansıyan noktalar",
          "Ev pencerelerinde sıcak kareler",
          "Sahne zemininde renkli halkalar",
          "Kule tepesinden dönen bir ışık",
        ]),
        QuizQuestion("Maketin kenarına hangi ayrıntıyı eklersin?", [
          "Minik bir karton kayık",
          "Avluda ipte asılı çamaşırlar",
          "Sahneye çıkan küçük bir merdiven",
          "Kuleyi gösteren kesit çizimi",
        ]),
      ],
      [
        QuizResult(
          "Kanallar maketinin mimarı",
          "Karton şehrinde yollar suyun kıyısını izliyor. Kemerler ve küçük kayıklarla meydanı, köprülerin birbirine bağladığı bir maket sahnesi yaptın.",
        ),
        QuizResult(
          "Avlu mahallesinin kurucusu",
          "Kutunun içinden birbirine bakan evler çıktı. Dar geçitler ve pencerelerdeki sıcak kareler, maketini gündelik ayrıntılarla yaşayan bir mahalleye çevirdi.",
        ),
        QuizResult(
          "Meydan sahnesinin tasarımcısı",
          "Şehrin merkezine bir gösteri alanı yerleştirdin. Basamaklar ve renkli halkalarla karton meydanın, henüz başlamamış bir oyunun dekoru oldu.",
        ),
        QuizResult(
          "Gözetleme kulesi çizeri",
          "Bu makette bakış yukarıya uzanıyor. Yürüyüş şeritleri ve dönen çatıyla şehrini farklı katlardan izlenebilen bir karton düzenek olarak kurdun.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "orman-sahnesi",
    "Ormanın kukla oyunu",
    "Yaprakların arasında oynanacak bir masal kur.",
    "weekend",
    QuizContent(
      [
        QuizQuestion("Orman kukla oyununun başrolü kim olsun?", [
          "Kabuğunda posta taşıyan salyangoz",
          "Şapkasını kaybetmiş bir mantar",
          "Geceleri ışık toplayan ateşböceği",
          "Şarkısını arayan tahta kuş",
        ]),
        QuizQuestion("Perde hangi hareketle açılsın?", [
          "Yavaşça açılan bir yaprakla",
          "Yerden çıkan küçük bir şapkayla",
          "Karanlıkta beliren ışık noktalarıyla",
          "İplerle dönen ince bir dalla",
        ]),
        QuizQuestion("Kuklanın yolunu hangi engel değiştirsin?", [
          "Üzerinde köprü olmayan bir su birikintisi",
          "Birbirine benzeyen on mantar evi",
          "Ay ışığını örten kalın bir bulut",
          "Rüzgârda dağılan nota yaprakları",
        ]),
        QuizQuestion("Son sahnede seyirci ne görsün?", [
          "Mektubun yaprak salıyla ulaşmasını",
          "Şapkanın çiçek saksısı olmasını",
          "Işıkların buluta şekil vermesini",
          "Kuşun yeni bir melodi bulmasını",
        ]),
      ],
      [
        QuizResult(
          "Yaprak postası kuklacısı",
          "Orman oyunun küçük bir teslimat macerası oldu. Yavaş hareket eden salyangozun yaprak salı, son sahnede mektubu karşı kıyıya ulaştırıyor.",
        ),
        QuizResult(
          "Şapkalı mantar sahnesi",
          "Kaybolan şapka oyunun sonunda yeni bir işe kavuştu. Benzer evlerin arasındaki arayış, mantar köyüne çiçekli bir sürpriz ekledi.",
        ),
        QuizResult(
          "Işık toplayıcısının perdesi",
          "Kukla sahnen karanlıkla birlikte görünür oluyor. Ateşböceklerinin noktaları, bulutu engel olmaktan çıkarıp ışıklı bir dekorun parçası yaptı.",
        ),
        QuizResult(
          "Tahta kuşun ezgisi",
          "Bu oyunun ipleri dallar kadar notaları da taşıyor. Rüzgârda dağılan şarkının yerine yeni bir melodi gelince ormanın perdesi müzikle kapanıyor.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "yildiz-limani",
    "Uzay limanının görevi",
    "Gerçek uzay bilgisi sınavı değil, kurgu görev seçimi.",
    "astrology",
    QuizContent(
      [
        QuizQuestion(
          "Uzay limanına vardığında hangi görev masasını seçersin?",
          [
            "Yörünge trafiği çizelgesi",
            "Uzak gemilerden gelen mesajlar",
            "Seradaki yabancı bitki çizimleri",
            "Eski roket parçalarının tezgâhı",
          ],
        ),
        QuizQuestion("Limanın kaybolan bir bölümü geri geldi. İçinde ne var?", [
          "Birbirini kesen uçuş rotaları",
          "Yarım kalmış bir selamlama kaydı",
          "Işıkla renk değiştiren tohumlar",
          "Henüz monte edilmemiş motor halkası",
        ]),
        QuizQuestion("Kurgusal vardiyanda hangi aracı kullanırsın?", [
          "Rotaları gösteren saydam küre",
          "Sesleri simgelere çeviren ekran",
          "Kökleri gösteren cam saksı",
          "Parçaları havada tutan manyetik tabla",
        ]),
        QuizQuestion("Görev bittiğinde limana ne bırakmış olursun?", [
          "Çakışmadan dönen gemi halkası",
          "Anlamı tamamlanmış bir hoş geldin mesajı",
          "Pencerede filizlenen ışık bahçesi",
          "Yeniden dönen küçük servis aracı",
        ]),
      ],
      [
        QuizResult(
          "Yörünge iskelesi planlayıcısı",
          "Kurgu limanında gemilerin yollarını bir resim gibi düzenledin. Saydam küredeki çizgiler, kalabalık uzay sahnesine görünür bir ritim verdi.",
        ),
        QuizResult(
          "Yıldızlararası karşılama sesi",
          "Bu görevde mesafeyi mesajlarla kısalttın. Yarım kalan selamlama kaydı tamamlanınca limanın en uzak kapısında bile bir karşılama duyuluyor.",
        ),
        QuizResult(
          "Kozmik sera konuğu",
          "Uzay maceran motor odasında değil cam saksıların yanında geçti. Işıkla değişen filizler, metal limanın ortasına hayali bir bahçe ekledi.",
        ),
        QuizResult(
          "Roket hurdası ustası",
          "Tezgâhtaki eski halkalar yeniden dönmeye başladı. Kurgu görevinde bir parçayı atmak yerine başka parçayla buluşturup küçük bir servis aracı kurdun.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "ejderha-terzisi",
    "Ejderhanın terzisi",
    "Kanatlı bir müşteriye masal kostümü hazırla.",
    "magazin",
    QuizContent(
      [
        QuizQuestion("Ejderha kostümü için hangi kumaşı açarsın?", [
          "Üzerinde harita çizili keten",
          "Sedef gibi parlayan tül",
          "Kalın cepli kadife",
          "Yamaları farklı desenli keçe",
        ]),
        QuizQuestion("Kanatlara hangi ayrıntıyı eklersin?", [
          "Uçuş rotasını gösteren şerit",
          "Güneşte renklenen ince saçak",
          "Kitap taşımak için iki cep",
          "Düğmelerle bağlanan küçük bayraklar",
        ]),
        QuizQuestion("Prova sırasında ejderha nereye gitsin?", [
          "Dağlar arasındaki hava yoluna",
          "Gölün aynalı yüzeyine",
          "Kulenin ödünç kitap gününe",
          "Köyün kostüm geçidine",
        ]),
        QuizQuestion("Terzi etiketinde hangi işaret olsun?", [
          "İğneyle çizilmiş pusula",
          "Bir damla içinde gökkuşağı",
          "Kanat açmış bir kitap",
          "Dört farklı renkli düğme",
        ]),
      ],
      [
        QuizResult(
          "Atlas pelerinli ejderha",
          "Terzi masanda kumaş bir haritaya dönüştü. Rotası kanadına işlenen ejderha, masalın dağ geçitlerine kendi peleriniyle havalanıyor.",
        ),
        QuizResult(
          "Sedef kanatlı göl konuğu",
          "Kostümün hareket ettikçe renk değiştiriyor. Gölün yansımasıyla tamamlanan tül ve saçaklar, ejderhayı ışıklı bir masal dekoruna kattı.",
        ),
        QuizResult(
          "Cepli kütüphane ejderhası",
          "Bu ejderhanın hazinesi ceplerindeki kitaplar oldu. Kalın kadife kanatlarıyla kuleye yanaşıyor ve ödünç kitap gününün en büyük çantasını taşıyor.",
        ),
        QuizResult(
          "Yama bayramı ejderhası",
          "Birbirine benzemeyen parçaları aynı kostümde buluşturdun. Düğmeler ve bayraklarla ejderhan köy geçidinin hareketli, el yapımı pankartı oldu.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "saatci-dukkani",
    "Tuhaf saatçinin vitrini",
    "Zamanı ölçmek yerine zamanla bir öykü oyna.",
    "teknoloji",
    QuizContent(
      [
        QuizQuestion("Saatçinin vitrini hangi göstergeyle çalışsın?", [
          "Açılıp kapanan çiçek yaprakları",
          "Dönen minik şehir evleri",
          "Biriken renkli kum taneleri",
          "İlerleyen mekanik hayvanlar",
        ]),
        QuizQuestion("Saat tam öğlen olduğunda ne yapsın?", [
          "Bir tomurcuk kâğıttan çiçek açsın",
          "Evlerin pencereleri aynı anda açılsın",
          "Kumlar kısa süreli desen kursun",
          "Tahta tilki köprüyü geçsin",
        ]),
        QuizQuestion("Kurgu saatin sesi hangisi?", [
          "Yaprak gibi hışırdayan ince kâğıt",
          "Minik bir pencere zilinin tınısı",
          "Camda yuvarlanan tanelerin sesi",
          "Dişlilerle gelen küçük adımlar",
        ]),
        QuizQuestion("Vitrini gece kapatırken ne görünür kalsın?", [
          "Kapanmış çiçeğin konturu",
          "Tek penceresi yanan küçük ev",
          "Alt haznede oluşan renkli tepe",
          "Köprünün ortasında duran tilki",
        ]),
      ],
      [
        QuizResult(
          "Çiçek kadranı saatçisi",
          "Vitrininde akreple yelkovan yerine yapraklar hareket ediyor. Açılıp kapanan kâğıt çiçek, zamanın geçtiğini küçük bir sahne değişimiyle anlatıyor.",
        ),
        QuizResult(
          "Pencere şehri kurucusu",
          "Saatinin her turunda başka bir pencere açılıyor. Mekanik şehir, gece son bir evin ışığıyla kapanan minyatür bir mahalle öyküsüne dönüştü.",
        ),
        QuizResult(
          "Renkli kum düzenleyicisi",
          "Bu vitrinde dakikalar çizgi değil desen bırakıyor. Camın içindeki renkli taneler birikerek saatin altında her seferinde değişen bir tepe kuruyor.",
        ),
        QuizResult(
          "Tahta tilki mekanizması",
          "Dişli çarkların hareketi bir hayvanın yolculuğuna dönüştü. Köprüyü adım adım geçen tilki, hayali saatinin hem göstergesi hem kahramanı.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "korsan-haritasi",
    "Korsansız hazine haritan",
    "Sandıkta altın yok; adanın sürprizini sen seç.",
    "weekend",
    QuizContent(
      [
        QuizQuestion("Hazine haritasının ilk işareti ne olsun?", [
          "Kayalara kazınmış dalga çizgisi",
          "Üç palmiye arasında bir gölge",
          "Kumun altında renkli bir taş",
          "Eski iskelede asılı bir çan",
        ]),
        QuizQuestion("İşaret seni hangi geçide yöneltsin?", [
          "Gelgitte görünen taş basamaklara",
          "Yapraklarla örtülü bir tünele",
          "Kristal yansımalı bir mağaraya",
          "İplerle kurulu sallanan bir köprüye",
        ]),
        QuizQuestion("Sandığın kilidi nasıl açılsın?", [
          "Dört dalga resmini sıraya koyunca",
          "Yaprak gölgelerini eşleştirince",
          "Taşları renk çemberine dizince",
          "Çanların ezgisini tamamlayınca",
        ]),
        QuizQuestion("Sandıktan ne çıkması hoşuna gider?", [
          "Kıyının değişen çizimlerini içeren atlas",
          "Adaya ait masalların yazılı olduğu defter",
          "Güneşte desen çıkaran cam mozaik",
          "Kurulunca çalan küçük bir müzik kutusu",
        ]),
      ],
      [
        QuizResult(
          "Gelgit atlasının bulucusu",
          "Hazine yolun su çekildikçe görünür oldu. Sandıktan çıkan atlas, adanın tek bir sabit resim değil değişen kıyılardan oluştuğunu anlatıyor.",
        ),
        QuizResult(
          "Palmiye masallarının okuyucusu",
          "Gölgeleri takip ederek bir hikâye sandığına ulaştın. Bu kurgu hazinede sikke yerine adanın ağaçlar arasında saklanan masalları var.",
        ),
        QuizResult(
          "Mağara mozaiğinin konuğu",
          "Renkli taşların izi seni ışıkla tamamlanan bir hazineye götürdü. Cam parçaları güneşte birleşince haritanın son sayfası bir desen oldu.",
        ),
        QuizResult(
          "İskele ezgisinin kaptanı",
          "Çanlar sandığın anahtarı, müzik kutusu ödülü oldu. Maceran, sallanan köprüden geçen adımlarla başlayıp iskelede duyulan bir melodiyle bitiyor.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "masa-oyunu",
    "Kutudan çıkan masa oyunu",
    "Kuralı ve masası tamamen hayali bir oyun tasarla.",
    "games",
    QuizContent(
      [
        QuizQuestion("Yeni oyunun tahtası hangi biçimde olsun?", [
          "Birbirine eklenen altıgen adalar",
          "İç içe geçen kare odalar",
          "Merkeze doğru ilerleyen spiral",
          "Sırası değişen hikâye kartları",
        ]),
        QuizQuestion("Oyuncu sırası gelince ne yapsın?", [
          "Yeni bir ada karosu yerleştirsin",
          "Bir odanın kapısını döndürsün",
          "Spiralde iki taşı yer değiştirsin",
          "Önceki cümleyi başka şekilde tamamlasın",
        ]),
        QuizQuestion("Kutudaki sürpriz parça hangisi?", [
          "Üzerinde köprü bulunan şeffaf karo",
          "İki tarafa da açılan minik kapı",
          "Yalnızca geriye yürüyen piyon",
          "Boş bırakılmış çizilebilir bir kart",
        ]),
        QuizQuestion("Oyunun bitişi nasıl görünsün?", [
          "Bütün adaların tek haritada birleşmesi",
          "Girişten çıkışa kesintisiz yol açılması",
          "Taşların merkezde bir desen oluşturması",
          "Masadaki kartların ortak öyküye dönüşmesi",
        ]),
      ],
      [
        QuizResult(
          "Altıgen ada kutusu",
          "Tasarladığın oyunda tahta her tur yeniden kuruluyor. Köprü karolarıyla birleşen adalar, yarış çizgisinden çok birlikte büyüyen bir harita oluşturuyor.",
        ),
        QuizResult(
          "Döner kapı labirenti",
          "Kutu açılınca odaların yönü oyunun parçası oldu. Bir kapıyı çevirmek bütün yolu değiştirebiliyor; finalde ortaya tek bir geçilebilir yapı çıkıyor.",
        ),
        QuizResult(
          "Spiral taş bulmacası",
          "Taşların hareketi merkeze doğru bir desen örüyor. Geriye yürüyen piyonla birlikte bu hayali kutu, yön değiştirmeye dayalı küçük bir masa bulmacası.",
        ),
        QuizResult(
          "Bitmeyen öykü destesi",
          "Senin oyununda bitiş çizgisi yerine son cümle var. Çizilebilir kartlar ve farklı tamamlamalarla her masa aynı kutudan başka bir öykü çıkarıyor.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "bahce-gecesi",
    "Gece bahçesinin ışıkları",
    "Karanlıkta değişen hayali bir açık hava dekoru.",
    "weekend",
    QuizContent(
      [
        QuizQuestion("Bahçenin girişine hangi ışığı yerleştirirsin?", [
          "Yol boyunca alçak fenerler",
          "Dallardan sarkan cam damlalar",
          "Gölette yüzen küçük ışık adaları",
          "Duvara vuran yaprak gölgeleri",
        ]),
        QuizQuestion("Gece ilerledikçe hangi ayrıntı değişsin?", [
          "Fenerlerin arası yeni bir yol açsın",
          "Camların içinden renkler süzülsün",
          "Işık adaları yavaşça birleşsin",
          "Gölgeler tek bir ağaca dönüşsün",
        ]),
        QuizQuestion("Ziyaretçi bahçede neyi takip etsin?", [
          "Taşların üstündeki ince çizgiyi",
          "Dallarda sallanan renk lekelerini",
          "Su yüzeyindeki parıltılı halkaları",
          "Duvardaki büyüyen silueti",
        ]),
        QuizQuestion("Sabah olduğunda dekorundan ne kalsın?", [
          "Kıvrılarak uzayan çakıl patika",
          "Dalda birbirine değen boş camlar",
          "Gölet kenarında dizilmiş küçük kaplar",
          "Duvarın önündeki kesilmiş kâğıt yapraklar",
        ]),
      ],
      [
        QuizResult(
          "Fener patikasının çizeri",
          "Gece bahçende ışık önce bir yol tarif ediyor. Alçak fenerler sönünce de kıvrılan taş patika, gecenin yürüyüşünü sabaha taşıyor.",
        ),
        QuizResult(
          "Cam damla bahçesi",
          "Dalların arasına renkli bir tavan kurdun. Camların hareketiyle değişen ışık, bahçeyi her rüzgârda başka görünen küçük bir açık hava vitrini yaptı.",
        ),
        QuizResult(
          "Yüzen ışık havuzu",
          "Dekorunun merkezi suyun üstünde hareket ediyor. Birleşip ayrılan ışık adalarıyla gece bahçesi, kıyıdan izlenen yavaş bir koreografiye dönüştü.",
        ),
        QuizResult(
          "Yaprak gölgesi tiyatrosu",
          "Işığı göstermek yerine gölgeyi sahneye aldın. Kesilmiş yapraklardan büyüyen ağaç, boş duvarı geceliğine bir bahçe perdesine çevirdi.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "kitap-kapagi",
    "Yazılmamış kitabın kapağı",
    "Kapağı hazırla, içindeki öyküyü hayal et.",
    "quizzes",
    QuizContent(
      [
        QuizQuestion("Henüz yazılmayan kitabının kapağında ne görünsün?", [
          "Ortası boş bir pencere",
          "Harfin içine gizlenmiş merdiven",
          "Üst üste binmiş dört portre",
          "Kenardan taşan çizilmiş bir orman",
        ]),
        QuizQuestion("Kitap adı hangi biçimde yazılsın?", [
          "Küçük ve geniş aralıklı harflerle",
          "Yukarı doğru uzanan basamaklarla",
          "Her harfi başka renkte olarak",
          "Dalların arasına kıvrılarak",
        ]),
        QuizQuestion("Arka kapakta hangi ipucu bulunsun?", [
          "Tek bir açık soru",
          "Yarısı silinmiş oda numarası",
          "Dört kişinin aynı güne dair cümlesi",
          "Yaprakların arasından görünen bir anahtar",
        ]),
        QuizQuestion("Kitabın ayraç sürprizi hangisi?", [
          "Pencereye takılan şeffaf bir parça",
          "Katlanınca merdiven olan şerit",
          "Dört farklı yüzü olan döner kart",
          "Küçük bir ormana açılan kesik kâğıt",
        ]),
      ],
      [
        QuizResult(
          "Boş pencere baskısı",
          "Kapağın okura bütün sahneyi anlatmıyor. Açık soru ve şeffaf ayraçla yazılmamış kitabına, içini okurun hayalinin dolduracağı bir pencere bıraktın.",
        ),
        QuizResult(
          "Harf merdiveni edisyonu",
          "Yazı bu kapakta başlık olmaktan çıkıp yapıya dönüştü. Basamaklar ve silinmiş oda numarası, kitabın daha açılmadan başlayan küçük labirenti.",
        ),
        QuizResult(
          "Dört sesli kapak",
          "Aynı günün dört farklı anlatımını kapağa taşıdın. Portreler ve döner ayraç, yazılmamış kitabının tek kahramanlı olmayacağını düşündürüyor.",
        ),
        QuizResult(
          "Taşan orman cildi",
          "Kapak çizgin sayfanın kenarında durmuyor. Dalların arasındaki anahtarla birlikte kitabın, kâğıt ormanın içine açılan hayali bir geçit oldu.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "robot-komsu",
    "Yeni komşun küçük robot",
    "Bir robotla günlük hayat komedisi yaz.",
    "teknoloji",
    QuizContent(
      [
        QuizQuestion("Yeni taşınan robot kapıya hangi hediyeyle gelsin?", [
          "Vida boyunda saksılar",
          "Kendi çizdiği apartman krokisi",
          "Yanlış sıralanmış ninni notaları",
          "Eşleştiremediği rengârenk çoraplar",
        ]),
        QuizQuestion("Robot ilk gün hangi şeyi fazla ciddiye alsın?", [
          "Her filize ayrı isim koymayı",
          "Asansörün tüm duraklarına selam vermeyi",
          "Su ısıtıcısının sesini notaya çevirmeyi",
          "Çamaşır ipinde bir renk dizisi kurmayı",
        ]),
        QuizQuestion("Bir yanlış anlamayı nasıl komik sahneye çevirirsin?", [
          "Robot çiçeklere doğum günü düzenler",
          "Apartman krokisine kedinin rotası eklenir",
          "Kapı zili bir koroya dönüşür",
          "Çoraplar balkon bayrakları olur",
        ]),
        QuizQuestion("Bölümün sonunda robotun ekranında ne yazsın?", [
          "Bugün bir yaprak büyüdü",
          "Yeni bir kat keşfedildi",
          "Apartman şarkısı kaydedildi",
          "Tek çoraplar için yeni görev bulundu",
        ]),
      ],
      [
        QuizResult(
          "Saksı seven robot komedisi",
          "Yeni komşunun gündemi küçük filizler oldu. Vida boyu saksılardan yaprak doğum günlerine uzanan bölüm, apartmana hayali bir bahçe getirdi.",
        ),
        QuizResult(
          "Kat haritacısı robot",
          "Robotun krokisi çizgilerin arasına komşuları da ekledi. Asansör selamları ve kedinin rotasıyla apartman, bu komedinin keşfedilecek dünyası oldu.",
        ),
        QuizResult(
          "Kapı zili orkestrası",
          "Gündelik sesler robotun elinde notalara dönüştü. Yanlış ninniyle başlayan bölüm, apartmanın kendi zil korosunu bulduğu bir ses komedisiyle bitti.",
        ),
        QuizResult(
          "Tek çorap departmanı",
          "Eşleşmeyen çorapları sorun değil sahne malzemesi yaptın. Balkon bayraklarıyla küçük robot, kayıp eşlerin yerine yeni görevler bulan bir kurgu komşu oldu.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "tiyatro-perdesi",
    "Perde arkasındaki seçimin",
    "Bir tiyatro akşamının dekorunu sen belirle.",
    "magazin",
    QuizContent(
      [
        QuizQuestion("Boş sahneye tek büyük nesne koyabilirsin. Hangisi?", [
          "Dev bir bavul",
          "Dönen bir ayna",
          "Katlanır bir merdiven",
          "İçinden ışık sızan bir sandık",
        ]),
        QuizQuestion("Oyuncu nesneyle ilk ne yapsın?", [
          "Bavuldan evin odalarını çıkarsın",
          "Aynada olmayan biriyle konuşsun",
          "Merdiveni yatay bir köprüye çevirsin",
          "Sandığın ışığını avucunda taşımaya çalışsın",
        ]),
        QuizQuestion("Sahne geçişini hangi hareket anlatsın?", [
          "Bavul etiketlerinin değiştirilmesi",
          "Aynanın diğer yüzüne dönmesi",
          "Basamakların tek tek kapanması",
          "Sandığın kapağından yıldızlar çıkması",
        ]),
        QuizQuestion("Selamda dekor nasıl görünsün?", [
          "Bavula geri sığmış küçük bir ev",
          "Seyirciyi yansıtan açık ayna",
          "Yere serilmiş bir ahşap yol",
          "Tavanda asılı bir ışık kümesi",
        ]),
      ],
      [
        QuizResult(
          "Bavul evinin dekorcusu",
          "Bu oyunda ev bir yere bağlı değil. Odalar bavuldan çıkıp yeniden içine girerken sahnen, taşınabilen hatıraların küçük tiyatrosuna dönüştü.",
        ),
        QuizResult(
          "Çift yüzlü ayna sahnesi",
          "Aynayı yalnızca görüntü için kullanmadın. Öteki yüzüne dönen dekor, oyunun sonunda seyirciyi de hayali konuşmanın bir parçası yaptı.",
        ),
        QuizResult(
          "Merdiven köprü oyunu",
          "Basamakların yönü değişince sahnenin yolu değişti. Yukarı çıkması beklenen merdiveni yatay açarak oyuna yeni bir geçiş dili verdin.",
        ),
        QuizResult(
          "Işık sandığı perdesi",
          "Sandığın içinden çıkan ışık sahnenin sınırını aştı. Avuçta tutulamayan parıltılar finalde tavana yükselip kurgu oyunun yıldız dekorunu oluşturdu.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "piknik-bavulu",
    "Minyatür piknik bavulu",
    "Bir oyuncak dünyanın açık hava sofrası.",
    "weekend",
    QuizContent(
      [
        QuizQuestion("Minyatür pikniği hangi yüzeye kurarsın?", [
          "Bir ağacın kesit halkasına",
          "Mavi bezden yapılmış dere kenarına",
          "Oyuncak trenin istasyon bankına",
          "Bir çatı maketinin terasına",
        ]),
        QuizQuestion("Bavulun içindeki ilk eşya hangisi?", [
          "Meşe palamudu kâseler",
          "Düğmeden yapılmış küçük tabaklar",
          "Bilet biçiminde katlanan peçeteler",
          "Kibrit kutusu boyunda fenerler",
        ]),
        QuizQuestion("Pikniğin sürpriz konuğu kim olsun?", [
          "Sırtında yaprak taşıyan böcek kuklası",
          "Kâğıttan katlanmış bir balık",
          "Kurmalı teneke tren görevlisi",
          "İpe tutunmuş tahta akrobat",
        ]),
        QuizQuestion("Toplanırken geride hangi iz kalsın?", [
          "Ağaç halkasında yuvarlak kâse izi",
          "Bezin üstünde dalga kıvrımı",
          "Bankın altında unutulmuş oyuncak bilet",
          "Teras korkuluğunda minik bir bayrak",
        ]),
      ],
      [
        QuizResult(
          "Palamut sofrası bavulu",
          "Oyuncak pikniğin ağaç halkalarının çevresinde kuruldu. Yapraklı böcek kuklasına açılan yerle bavulun, avuç içine sığan bir orman sofrası oldu.",
        ),
        QuizResult(
          "Mavi bez kıyısı",
          "Dereyi gerçek suyla değil kumaş kıvrımıyla çizdin. Düğme tabaklar ve kâğıt balık, minyatür pikniğini elde kurulmuş bir kıyı dekoruna taşıdı.",
        ),
        QuizResult(
          "İstasyon bankı molası",
          "Bu oyuncak sofra bir trenin kalkışını bekliyor. Bilet peçetelerle birlikte piknik bavulun, küçük yolcuların bir duraklık buluşma noktasına dönüştü.",
        ),
        QuizResult(
          "Çatı fenerleri pikniği",
          "Masayı maketin en üstüne kurdun. Küçük fenerler ve ipteki akrobatla bavulundan çıkan piknik, çatılar arasında geçen minyatür bir gece oldu.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "harita-disi",
    "Haritada olmayan şehir",
    "Yeni bir kentin kurallarını hayal et.",
    "gundem",
    QuizContent(
      [
        QuizQuestion("Haritada olmayan şehrin en tuhaf kuralı ne olsun?", [
          "Sokak adları her yağmurda değişir",
          "Binalar öğlen birbirine yer açar",
          "Meydan saatleri geriye hikâye anlatır",
          "Otobüsler yolcuların çizdiği durakta durur",
        ]),
        QuizQuestion("Şehre girene hangi rehberi verirsin?", [
          "Suda beliren mürekkepli sokak kartı",
          "Katlanınca genişleyen bina planı",
          "Eski günlere açılan küçük saat",
          "Boş durak kutuları olan çizim defteri",
        ]),
        QuizQuestion("Kentte ilk hangi yeri görmek istersin?", [
          "Yağmurla isimlenen taş sokağı",
          "Hareketli evlerin açtığı gizli avluyu",
          "Dünün öğleden sonrasını anlatan meydanı",
          "Bir yolcunun çizdiği yeni durağı",
        ]),
        QuizQuestion("Hayali kentten ayrılırken ne alırsın?", [
          "Kuruyunca yazısı silinen tabela",
          "İki farklı konumu gösteren ev maketi",
          "İçinde tek an saklayan saat resmi",
          "Ortak çizilmiş bir otobüs haritası",
        ]),
      ],
      [
        QuizResult(
          "Yağmur isimli sokaklar",
          "Kurguladığın şehirde adresler bile hava durumuyla oynuyor. Suda beliren kartlar, kenti sabit bir liste yerine her yağmurda yeniden okunan bir öykü yaptı.",
        ),
        QuizResult(
          "Yer açan evler kenti",
          "Bu kentin binaları boşluğu da tasarlıyor. Hareket eden evlerin açtığı avlularla, şehir maketin katı duvarlardan çok değişen geçitlerden oluştu.",
        ),
        QuizResult(
          "Dünü anlatan meydan",
          "Saatler bu şehirde yalnızca zamanı göstermiyor, sahne açıyor. Meydanın geriye doğru anlattığı anılar, kurgusal kentinin ortak masalına dönüştü.",
        ),
        QuizResult(
          "Çizilebilir duraklar şehri",
          "Otobüsün rotasına yolcular da kalem uzatıyor. Boş kutularla başlayan rehber, bu hayali şehrin birlikte çizilen ulaşım öyküsü oldu.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "renk-posteri",
    "Bir serginin renk afişi",
    "Dört görsel dil arasında kendi afişini seç.",
    "magazin",
    QuizContent(
      [
        QuizQuestion("Hayali serginin afişini hangi zeminle açarsın?", [
          "Geniş boşluklu krem kâğıt",
          "Keskin kırmızı bir dikdörtgen",
          "Üst üste saydam mavi katmanlar",
          "Elle boyanmış sarı fırça izleri",
        ]),
        QuizQuestion("Başlığın çevresine ne yerleştirirsin?", [
          "Tek bir ince çember",
          "Kalın ve eğik siyah çizgiler",
          "Birbirinin içinden görünen şekiller",
          "Kesilip yapıştırılmış harf parçaları",
        ]),
        QuizQuestion("Serginin tarihini nasıl vurgularsın?", [
          "Alt köşede küçük düzenli bir satırla",
          "Afişin yarısını kaplayan rakamlarla",
          "Katmanların içinden beliren bir bantla",
          "El yazılı etiket biçiminde",
        ]),
        QuizQuestion("Afiş sokakta asılınca neyle hatırlansın?", [
          "Uzaktan da hissedilen boşluğuyla",
          "Yön gösteren büyük geometrisiyle",
          "Yaklaştıkça değişen saydamlığıyla",
          "Kâğıdın üstündeki el izleriyle",
        ]),
      ],
      [
        QuizResult(
          "İnce çember afişi",
          "Serginin davetini az öğeyle kurdun. Küçük tarih satırı ve geniş kâğıt boşluğu, afişinin etrafındaki kalabalıkla görsel bir karşıtlık oluşturuyor.",
        ),
        QuizResult(
          "Kırmızı yön afişi",
          "Başlık ve rakamlar aynı büyük hareketin parçası oldu. Keskin geometriyle hayali serginin duyurusunu uzaktan fark edilen bir yön işaretine çevirdin.",
        ),
        QuizResult(
          "Saydam katman posteri",
          "Bu afiş tek bakışta bütün yüzlerini göstermiyor. Üst üste renkli biçimler, ziyaretçi yaklaştıkça yeni kesişimler bulan bir sergi daveti kuruyor.",
        ),
        QuizResult(
          "Fırça izli kolaj",
          "Duyurunun üzerinde yapım süreci de görünüyor. Kesilmiş harfler ve el yazısı, hayali serginin afişini çoğaltılmış olsa da el yapımı hissettiren bir kolaja dönüştürdü.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "retro-oyun",
    "Kayıp atari kartuşu",
    "Oynamadığın bir retro oyunun ilk bölümünü kur.",
    "games",
    QuizContent(
      [
        QuizQuestion("Bulduğun kartuşun açılış ekranı hangisi?", [
          "Tavandan sarkan ters bir şehir",
          "Renk değiştiren karo fabrikası",
          "Notaların yüzdüğü su altı tüneli",
          "Gece açılan bir oyuncak tamircisi",
        ]),
        QuizQuestion("İlk bölümde oyuncu hangi hareketi öğrensin?", [
          "Yerçekimini iki yüzey arasında çevirmeyi",
          "Aynı renkteki karoları döndürmeyi",
          "Kabarcıklara basarak ritim tutmayı",
          "Kırık oyuncak parçalarını takas etmeyi",
        ]),
        QuizQuestion("Bölümün ortasındaki sürpriz kural ne olsun?", [
          "Tavanla zemin aynı kapıda buluşur",
          "Renkler ışık sönünce yer değiştirir",
          "Sessiz kalınca gizli geçit belirir",
          "Onarılan oyuncaklar yolu değiştirebilir",
        ]),
        QuizQuestion("Bölüm sonu ödülü hangisi?", [
          "İki yönden okunan şehir haritası",
          "Yeni bir desen kalıbı",
          "Bir sonraki tünelin melodisi",
          "Kendi yürüyen bir oyuncak anahtar",
        ]),
      ],
      [
        QuizResult(
          "Ters şehir platformu",
          "Kartuşun yön değiştiren bir sokak oyunu açtı. Tavanla zeminin buluştuğu kapılar, bölümünü yukarı ve aşağısı yeniden öğrenilen bir piksel sahnesi yaptı.",
        ),
        QuizResult(
          "Karo fabrikası bulmacası",
          "Retro bölümünün dili renk ve dönüş oldu. Işıkla değişen karolar arasında bulunan desen kalıbı, sıradaki fabrikanın yeni oyun kuralını taşıyor.",
        ),
        QuizResult(
          "Kabarcık ritmi macerası",
          "Bu kartuşta ilerlemek bazen sesi, bazen sessizliği dinlemek demek. Su altı tüneli, notalarla açılıp duraklamalarla gizli yol gösteren bir bölüm oldu.",
        ),
        QuizResult(
          "Gece oyuncak tamirhanesi",
          "Kırık parçalar oyunun engeli değil malzemesi. Takas ettikçe hareketlenen oyuncaklar, bu kurgu kartuşunda hem yardımcı hem değişen bölüm dekoru.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "bulut-muzesi",
    "Bulut müzesindeki eser",
    "Gökyüzü biçimlerinden hayali bir sergi çıkar.",
    "astrology",
    QuizContent(
      [
        QuizQuestion("Bulut müzesinin ilk salonunda hangi biçim olsun?", [
          "Ufka uzanan uzun bir balina",
          "İçinden güneş geçen bir halka",
          "Üst üste dizilmiş pamuk kuleler",
          "İnce şeritlerden oluşan bir yelken",
        ]),
        QuizQuestion("Eserin altındaki etikette ne yazsın?", [
          "Yavaş Geçen Dev",
          "Işığa Açılan Boşluk",
          "Dağılmadan Önce Şehir",
          "Rüzgârın Çizgisi",
        ]),
        QuizQuestion("Ziyaretçiler eseri nasıl izlesin?", [
          "Yerdeki geniş bir minderden",
          "Ortası delik bir gözlem çerçevesinden",
          "Farklı yükseklikte üç platformdan",
          "Dönen küçük bir dürbün maketinden",
        ]),
        QuizQuestion("Bulut dağıldığında sergide ne kalsın?", [
          "Balina biçimli bir gölge çizimi",
          "Halkanın ortasından geçen ışık fotoğrafı",
          "Kulelerin zamanla değiştiği üç eskiz",
          "Yelkenin yönünü gösteren ince şerit",
        ]),
      ],
      [
        QuizResult(
          "Ufuk balinası salonu",
          "Hayali müzene büyük ama yavaş geçen bir konuk aldın. Yere yakın bakışla izlenen balina bulutu, ardında yalnızca çizilmiş bir gölge bırakıyor.",
        ),
        QuizResult(
          "Işık halkası galerisi",
          "Bu eserin merkezi bulutun kendisi değil içindeki boşluk oldu. Çerçeveden geçen güneş, müzene ışığın tamamladığı geçici bir halka ekledi.",
        ),
        QuizResult(
          "Pamuk kuleler arşivi",
          "Bulut şehir değiştikçe yeni bir eskiz gerekiyor. Üç farklı bakış yüksekliğiyle müzene, tek biçim yerine dönüşümü gösteren bir kurgu eser kurdun.",
        ),
        QuizResult(
          "Rüzgâr yelkeni sergisi",
          "İnce bulut şeritleri gökyüzünde yön çiziyor. Dönen bakış noktası ve geride kalan şeritle salonun, rüzgârı görünür kılan hayali bir sergiye dönüştü.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "pasta-mimari",
    "Hayali pastanın mimarisi",
    "Bir kutlama için yenilebilir bir bina hayal et.",
    "quizzes",
    QuizContent(
      [
        QuizQuestion("Pastanın ana yapısı neye benzesin?", [
          "Köprüyle bağlanan iki küçük kule",
          "İç avlulu yuvarlak bir yapı",
          "Katları dönen ince bir gökdelen",
          "Üstü kubbeli küçük bir tiyatro",
        ]),
        QuizQuestion("Süslemede hangi ayrıntıyı kullanırsın?", [
          "Korkuluk biçimli ince şeker çubukları",
          "Avluyu dolduran meyve ağaçları",
          "Her katta başka yöne bakan bisküviler",
          "Perdeyi andıran katlı krema",
        ]),
        QuizQuestion("Pasta masaya geldiğinde ilk ne açılsın?", [
          "İki kule arasındaki küçük köprü",
          "Avluyu saklayan çikolata kapak",
          "Dönebilen en üst süs katı",
          "Tiyatronun minik yenilebilir perdesi",
        ]),
        QuizQuestion("Kutlamanın fotoğrafında hangi açı öne çıksın?", [
          "Köprünün altından iki kule",
          "Tepeden görünen renkli avlu",
          "Yandan izlenen kat silueti",
          "Açık sahnenin tam karşısı",
        ]),
      ],
      [
        QuizResult(
          "Şeker köprü pastası",
          "Hayali kutlamanın ortasında iki kuleyi birleştirdin. İnce korkuluklar ve açılan köprüyle pastan, servis masasına kurulmuş küçük bir mimari sahne oldu.",
        ),
        QuizResult(
          "Meyve avlusu yapısı",
          "Pastanın sürprizi dış cephesinde değil içindeki bahçede. Çikolata kapak açılınca görünen avlu, kutlamana tepeden bakılacak renkli bir merkez ekledi.",
        ),
        QuizResult(
          "Döner katlı tatlı kule",
          "Katların yönünü aynı tutmadın. Bisküvi çıkıntılar ve hareketli üst süsle bu hayali pasta, silueti çevresinde dolaştıkça değişen bir makete dönüştü.",
        ),
        QuizResult(
          "Kremalı tiyatro kubbesi",
          "Kutlamanın pastasına bir sahne yerleştirdin. Katlı krema perdesi açılınca görünen küçük oyun alanı, tatlını hayali gösterinin son dekoru yaptı.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "fotograf-kadraj",
    "Tek karenin hikâyesi",
    "Aynı sokaktan dört farklı görsel öykü seç.",
    "gundem",
    QuizContent(
      [
        QuizQuestion("Hayali sokakta tek kare çekebileceksin. Neye bakarsın?", [
          "Kaldırımda birbirine yaklaşan iki gölge",
          "Islak duvardaki ters tabela yansıması",
          "Kapı önünde onarılan eski sandalye",
          "Pencere aralığından sokağa bakan bir kedi",
        ]),
        QuizQuestion("Kadrajın dışında ne bırakmayı seçersin?", [
          "Gölgeleri oluşturan kişileri",
          "Yansımanın gerçek tabelasını",
          "Sandalyenin sahibinin yüzünü",
          "Pencerenin bulunduğu binanın tamamını",
        ]),
        QuizQuestion("Fotoğrafın içinde hangi renk küçük bir vurgu olsun?", [
          "Köşedeki kırmızı ayakkabı bağı",
          "Suda parçalanan mavi bir harf",
          "Sandalyeye sürülen sarı boya",
          "Kedinin yanında duran yeşil saksı",
        ]),
        QuizQuestion("Kareye hangi adı koyarsın?", [
          "Karşılaşmadan Bir An Önce",
          "Sokağın Ters Yazısı",
          "Yeni Bir Oturma Yeri",
          "Pencerenin Nöbetçisi",
        ]),
      ],
      [
        QuizResult(
          "Kaldırım gölgeleri karesi",
          "Fotoğraf öykünde kişiler kadrajın dışında kaldı. Birbirine yaklaşan gölgeler ve küçük kırmızı ayrıntı, buluşmanın kendisi yerine öncesini anlatıyor.",
        ),
        QuizResult(
          "Ters tabela yansıması",
          "Sokağı doğrudan değil sudan okudun. Parçalanan mavi harflerle bu hayali kare, tanıdık bir tabelayı başka bir yüzeyde yeniden kuruyor.",
        ),
        QuizResult(
          "Sarı sandalye belgesi",
          "Kadrajını büyük bir olay yerine küçük bir onarıma ayırdın. Boya sürülen sandalye, sokakta sürdürülen gündelik bir işin sessiz öyküsü oldu.",
        ),
        QuizResult(
          "Yeşil saksılı pencere",
          "Pencerenin yalnızca bir parçasını göstererek sokağa başka bir bakış açtın. Kedinin yanında kalan saksı, bu kurgu karenin küçük renkli odağı.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "labirent-bahcesi",
    "Labirentin orta bahçesi",
    "Yolların sonunda ne bulacağını sen tasarla.",
    "weekend",
    QuizContent(
      [
        QuizQuestion("Hayali labirentin duvarları neden oluşsun?", [
          "Omuz hizasında kokulu çalılar",
          "Üzerine çizim yapılabilen tahta panolar",
          "Yarı saydam renkli perdeler",
          "Farklı boyda çınlayan metal borular",
        ]),
        QuizQuestion("Yol ayrımlarında hangi ipucu bulunsun?", [
          "Yere düşmüş yaprak desenleri",
          "Önceki ziyaretçinin çizdiği küçük oklar",
          "Birbirine karışan iki renk ışık",
          "Bir sonraki köşeden duyulan kısa nota",
        ]),
        QuizQuestion("Bir çıkmaz sokağı neyle ödüllendirirsin?", [
          "Minik bir gölge bankıyla",
          "Yeni çizime ayrılmış boş bir panoyla",
          "Güneşte değişen renk lekesiyle",
          "Dokunulunca çalan küçük bir boruyla",
        ]),
        QuizQuestion("Merkeze varınca hangi alan açılsın?", [
          "Tek ağacın çevresinde yuvarlak oturma yeri",
          "Herkesin iz bıraktığı ortak bir duvar",
          "Üst üste ışıkların düştüğü açık bir zemin",
          "Rüzgârın çaldığı küçük ses avlusu",
        ]),
      ],
      [
        QuizResult(
          "Yaprak izli merkez",
          "Labirentin yol kadar duraklardan da oluşuyor. Çalıların arasındaki banklarla ilerleyen rota, merkezde tek bir ağacın çevresinde sakin bir sahneye açıldı.",
        ),
        QuizResult(
          "Çizilebilir geçitler",
          "Bu labirentten geçenler yön kadar çizgi de bırakıyor. Boş panolarla büyüyen rota, merkezde karşılaşılan ortak bir resme dönüşüyor.",
        ),
        QuizResult(
          "Renk perdesi labirenti",
          "Duvarlarını katı değil ışık geçirir yaptın. Kesişen renkler ve güneş lekeleri, labirentinin merkezini gün boyunca değişen bir görsel sahneye çevirdi.",
        ),
        QuizResult(
          "Rüzgâr boruları avlusu",
          "Yolunu seslerin yönüne göre kurdun. Çıkmazlarda bile duyulacak bir nota var; merkez ise rüzgârın kendi küçük konserini verdiği hayali bir avlu.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "koku-dukkani",
    "Hayali kokular dükkânı",
    "Koku şişelerine manzara koyan kurgu bir dükkân.",
    "quizzes",
    QuizContent(
      [
        QuizQuestion("Boş şişe hangi sahneyi saklasın?", [
          "Yağmurdan sonra taş sokak",
          "Yeni açılmış eski kitap sandığı",
          "Güneşte kuruyan portakal kabukları",
          "Deniz kıyısındaki ahşap kayıkhane",
        ]),
        QuizQuestion("Şişenin kapağı nasıl görünsün?", [
          "Yassı gri bir çakıl biçiminde",
          "Pirinç bir kitap tokası gibi",
          "Turuncu kıvrımlı bir halka olarak",
          "Üstüne dalga kazınmış ahşapla",
        ]),
        QuizQuestion("Rafa hangi hayali isim kartını koyarsın?", [
          "İlk Damladan Sonra",
          "Sandığın İkinci Sayfası",
          "Öğlenin Turuncu Kıvrımı",
          "Kıyıda Kalan Tahta",
        ]),
        QuizQuestion("Müşteri şişeyi açınca hangi görüntü belirsin?", [
          "Taşlarda çoğalan küçük halkalar",
          "Kendiliğinden açılan bir harita",
          "Pencereden giren altın renkli ışık",
          "Halata bağlı salınan tekne",
        ]),
      ],
      [
        QuizResult(
          "Yağmur taşı şişesi",
          "Hayali dükkânında bir sokak manzarasını camın içine aldın. Çakıl kapak açılınca beliren halkalar, kokudan çok yağmur sonrası bir görüntü anlatıyor.",
        ),
        QuizResult(
          "Kitap sandığı esansı",
          "Bu kurgu şişe bir arşivin kapağını açıyor. Pirinç toka ve hareketlenen haritayla rafına, okunmamış bir yolculuğun küçük sahnesini koydun.",
        ),
        QuizResult(
          "Portakal ışığı kavanozu",
          "Şişenin etiketinde bile güneşli bir kıvrım var. Kabuklar ve pencere ışığı, hayali dükkânına öğle saatinin renkli bir manzarasını taşıdı.",
        ),
        QuizResult(
          "Kayıkhane hatırası",
          "Rafındaki şişenin içinde ahşap bir kıyı öyküsü var. Kapaktaki dalgalarla salınan tekne, dükkânını bir anlığına küçük bir iskeleye dönüştürüyor.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "gizli-kapi",
    "Dört anahtarlı apartman",
    "Gerçek güvenlik oyunu değil, kurgu kapılar macerası.",
    "siber-guvenlik",
    QuizContent(
      [
        QuizQuestion("Apartmanın en üst katında hangi kapıyı çalarsın?", [
          "Minik sahne maskesi olanı",
          "Kolunda kuru çiçek asılı olanı",
          "Altından yıldız ışığı sızanı",
          "Posta yuvasından çizim taşanı",
        ]),
        QuizQuestion("Kapıdan gelen ilk ses hangisi olsun?", [
          "Prova yapan anlatıcının fısıltısı",
          "Kurutulmuş yaprakların hışırtısı",
          "Yavaş dönen gözlem kubbesi",
          "Kâğıt kesen makasın ritmi",
        ]),
        QuizQuestion("İçeride kullanılmayan eşya nasıl yeni görev bulsun?", [
          "Dolaptan kukla sahnesi yapılsın",
          "Çekmeceler bitki arşivi olsun",
          "Şemsiye takımyıldız perdesi olsun",
          "Kutular hareketli resim düzeneği olsun",
        ]),
        QuizQuestion("Kapının arkasındaki odaya ne ad verirsin?", [
          "Dolap Tiyatrosu",
          "Yaprak Çekmecesi",
          "Şemsiye Gözlemevi",
          "Kutuların Sineması",
        ]),
      ],
      [
        QuizResult(
          "Dolap tiyatrosu anahtarı",
          "Apartmanın gizli odasında askıların arasından bir perde çıktı. Maske işaretini izleyen hikâyen, kullanılmayan dolabı küçük bir kukla sahnesine çevirdi.",
        ),
        QuizResult(
          "Yaprak çekmecesi odası",
          "Kapındaki kuru çiçek içerideki arşivin ilk ipucuydu. Çekmecelere yayılan yapraklarla hayali apartmanın üst katına bir botanik öyküsü ekledin.",
        ),
        QuizResult(
          "Şemsiye gözlemevi kapısı",
          "Bu odada eski şemsiye yağmuru değil yıldız desenlerini tutuyor. Sızan ışığı izleyerek apartmanın tavanına kurulu küçük bir kurgu gözlemevi buldun.",
        ),
        QuizResult(
          "Kutuların sineması geçidi",
          "Posta yuvasından taşan çizimler harekete kavuştu. Boş kutular ve kesilmiş kâğıtlarla gizli odan, el çevrilerek oynatılan bir resim sineması oldu.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "deniz-feneri",
    "Fenerin bir gecelik mesajı",
    "Bir kıyı masalına ışıkla cümle yaz.",
    "weekend",
    QuizContent(
      [
        QuizQuestion(
          "Fenerin ışığı bir gece resim çizebiliyor. İlk şeklin ne olsun?",
          [
            "Kıyıya kıvrılan uzun bir ok",
            "Denizin üstünde açılan çiçek",
            "Ufukta yavaş dönen çember",
            "Kumlara düşen küçük ev",
          ],
        ),
        QuizQuestion("Bu resim hangi kurgu konuğa seslensin?", [
          "Yolunu arayan kâğıt gemiye",
          "Uyuyan dev deniz kaplumbağasına",
          "Ayın çevresinde dönen bulutlara",
          "Kıyıdan ayrılmış minik yengece",
        ]),
        QuizQuestion("Işık sönünce mesaj nasıl sürsün?", [
          "Sahildeki taşlar oku tamamlasın",
          "Dalgalardaki köpük çiçeği çizsin",
          "Yıldızların arası çemberi kapatsın",
          "Kumda ayak izleri eve ulaşsın",
        ]),
        QuizQuestion("Sabah fener defterine ne çizersin?", [
          "Kıyıya yanaşmış kâğıt gemi",
          "Kumsalda açılmış köpük çiçeği",
          "Ay çevresinde dağılmış ince halka",
          "Ev deseninin altında yengeç izleri",
        ]),
      ],
      [
        QuizResult(
          "Kâğıt geminin ışık rotası",
          "Fener öykünde ışık bir yön cümlesi oldu. Taşlarla devam eden ok, kâğıt gemiyi hayali gecenin sonunda kıyıya yanaştırdı.",
        ),
        QuizResult(
          "Köpük çiçeği gecesi",
          "Denizle fener aynı resmi sırayla çizdi. Kaplumbağaya seslenen çiçek, ışık sönünce bile dalgaların köpüğünde devam eden bir kıyı masalına dönüştü.",
        ),
        QuizResult(
          "Ay çemberi nöbeti",
          "Mesajını kıyıyla sınırlamadın, ufka taşıdın. Bulutların çevresinde dönen çember, yıldızlarla tamamlanıp fenerin defterine tek gecelik bir gökyüzü resmi bıraktı.",
        ),
        QuizResult(
          "Yengecin dönüş işareti",
          "Kuma çizilen ev küçük bir konuğa adres oldu. Ayak izleriyle tamamlanan mesaj, hayali fener geceni minik bir eve dönüş öyküsü olarak bitirdi.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "muzik-kutusu",
    "Kurmalı müzik kutunun içi",
    "Bir melodiyi küçük bir hareket sahnesiyle eşleştir.",
    "magazin",
    QuizContent(
      [
        QuizQuestion("Müzik kutusu açılınca hangi figür dönsün?", [
          "Şemsiye taşıyan ince dansçı",
          "İki tekerlekli küçük bisikletli",
          "Elinde ay tutan uyurgezer",
          "Kâğıt tekneleri yöneten kaptan",
        ]),
        QuizQuestion("Melodinin hareketi neye benzesin?", [
          "Üç adım ilerleyip bir kez dönmeye",
          "Yokuşta yavaşlayıp hızlanmaya",
          "Uzun notada havada asılı kalmaya",
          "Dalga gibi yükselip alçalmaya",
        ]),
        QuizQuestion("Kutunun aynasında hangi dekor görünsün?", [
          "Nokta nokta yağmur çizgileri",
          "Kıvrılan oyuncak sokak",
          "Kadife bir gece perdesi",
          "Mavi şeritlerden liman",
        ]),
        QuizQuestion("Son notada figür nerede dursun?", [
          "Şemsiyeyi kapatıp ışık halkasında",
          "Bisikletini küçük duvara dayarken",
          "Ayı gökyüzünde yerine bırakırken",
          "Son tekneyi kıyıya yanaştırırken",
        ]),
      ],
      [
        QuizResult(
          "Şemsiye valsi kutusu",
          "Kurmalı sahnende hareket üç küçük adımla başlıyor. Yağmur aynasının önünde dönen dansçı, son notada şemsiyesini kapatıp oyunu tamamlıyor.",
        ),
        QuizResult(
          "Yokuş melodisi bisikleti",
          "Müziğinin hızı oyuncak sokağın eğimine uyuyor. Küçük bisikletlinin iniş çıkışıyla kutun, bir yolculuğu ritimle anlatan mekanik bir sahne oldu.",
        ),
        QuizResult(
          "Ay taşıyan gece kutusu",
          "Uzun notanın içinde figürün kısa süreliğine havada kalıyor. Ayı yerine bırakan uyurgezerle müzik kutuna kadife perdeli bir gece masalı kurdun.",
        ),
        QuizResult(
          "Kâğıt filo melodisi",
          "Mavi şeritler müziğin ritminde dalgalanıyor. Kaptanın son tekneyi yanaştırmasıyla biten bu kurmalı sahne, melodiyi küçük bir liman hareketine çevirdi.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "spor-masali",
    "Mahallenin uydurma sporu",
    "Gerçek spor bilgisi değil, yeni kurallar oyunu.",
    "spor",
    QuizContent(
      [
        QuizQuestion("Mahallece uydurduğun oyunun ana malzemesi hangisi?", [
          "Yerde çizili renkli halkalar",
          "Hafif kumaş bir top",
          "Dizilebilen köpük bloklar",
          "Birlikte tutulan uzun kurdele",
        ]),
        QuizQuestion("Oyunda bir tur nasıl başlasın?", [
          "Halkaların sırası alkışla söylensin",
          "Top farklı yükseklikten sektirilsin",
          "Bir blok yeni noktaya taşınsın",
          "Kurdeleyle büyük dalga yapılsın",
        ]),
        QuizQuestion("Eğlenceli ek kural hangisi olsun?", [
          "Her renk yeni hareket getirsin",
          "Top düşmeden bir isim uydurulsun",
          "Devrilen blok parkura katılsın",
          "Dalga bir uçtan ötekine taşınsın",
        ]),
        QuizQuestion("Tur sonunda neye bakalım?", [
          "Tamamlanan renkli rotaya",
          "En komik top adına",
          "Ortaya çıkan dengesiz yapıya",
          "Kurdelenin çizdiği ortak şekle",
        ]),
      ],
      [
        QuizResult(
          "Renk halkaları parkuru",
          "Mahallenin hayali sporunu bir rota oyunu olarak kurdun. Her rengin getirdiği yeni hareketle turun hatırası skor değil tamamlanan renkli çizgi oldu.",
        ),
        QuizResult(
          "İsimli top şenliği",
          "Hafif topun her inişinde yeni bir sözcük uçuşuyor. Uydurulan isimlerle oyunun, top hareketi kadar kelime sürprizlerinden de beslenen bir mahalle şenliğine dönüştü.",
        ),
        QuizResult(
          "Köpük kule sahası",
          "Bu oyunda devrilmek bile yeni bir parkur parçası yaratıyor. Taşınan bloklar, turun sonunda herkesin katkısıyla değişen komik bir yapı oluşturdu.",
        ),
        QuizResult(
          "Kurdele dalgası takımı",
          "Uzun kurdele oyunun ortak çizim aracı oldu. Uçtan uca taşınan hareketlerle sahanda, tek kişinin değil bütün grubun ürettiği büyük bir şekil belirdi.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "animasyon-studyosu",
    "Çekmece animasyon stüdyosu",
    "Masa üstü eşyalarından kısa hareketli öykü.",
    "teknoloji",
    QuizContent(
      [
        QuizQuestion("İlk stop motion kahramanın hangi eşya olsun?", [
          "Yerinde durmayan ataş",
          "Kabuğunu değiştiren silgi",
          "Renklerini uyandıran kalem kutusu",
          "Birbirine yetişmeye çalışan iki düğme",
        ]),
        QuizQuestion("Kahraman hangi sorunla karşılaşsın?", [
          "Atlanacak kâğıt yarık",
          "Boyu küçülen çizim evi",
          "Açılmayan beyaz sabah sayfası",
          "Aralarına giren uzun fermuar",
        ]),
        QuizQuestion("Hareketi hangi görsel şakayla çözersin?", [
          "Ataş kendini köprü gibi açar",
          "Silgi evin kapısını genişletir",
          "Kalemler sırayla güneşi boyar",
          "Düğmeler fermuarı tren yolu yapar",
        ]),
        QuizQuestion("Son karede hangi nesne kalsın?", [
          "Üstünden geçilmiş ataş köprüsü",
          "Silgi kırıntıları olan büyük kapı",
          "Güneşin altında uyuyan kalemler",
          "Rayın ucunda yan yana düğmeler",
        ]),
      ],
      [
        QuizResult(
          "Ataş köprüsü animasyonu",
          "Masaüstü kahramanın kendi biçimini değiştirerek yol açtı. Kâğıt yarığın üstünde kalan ataş, kısa filminin hem oyuncusu hem son dekoru oldu.",
        ),
        QuizResult(
          "Silgi evinin yeni kapısı",
          "Bu animasyonda eksilen parça bir boşluk açıyor. Silgi kırıntılarının yanındaki büyük kapı, kahramanın küçük bir çizim evine sığma öyküsünü tamamladı.",
        ),
        QuizResult(
          "Kalemlerin sabah vardiyası",
          "Beyaz sayfa kalemlerin sırayla hareketiyle güne kavuştu. Son karede uyuyan renkler, masaüstü stüdyona bir sabah hazırlığı komedisi kurdu.",
        ),
        QuizResult(
          "Düğmelerin fermuar treni",
          "Araya giren engeli bir ray olarak yeniden kurguladın. İki düğmenin yolculuğu, çekmecenin malzemelerini küçük bir tren animasyonunda buluşturdu.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "masal-gazetesi",
    "Masal kasabasının gazetesi",
    "Gerçek haber değil, açıkça kurgu bir gazete tasarla.",
    "quizzes",
    QuizContent(
      [
        QuizQuestion("Masal kasabası gazetenin kurgu manşeti hangisi?", [
          "Köprü Kendi Gölgesini Geçti",
          "Ekmekler Şarkı Söylemeye Başladı",
          "Parktaki Banklar Yer Değiştirdi",
          "Kütüphane Bir Kitabın İçine Taşındı",
        ]),
        QuizQuestion("Manşetin yanındaki çizimde ne görünsün?", [
          "Gölgesine selam veren taş kemer",
          "Nota biçiminde yükselen hamurlar",
          "Yeni komşusuyla konuşan bank",
          "Sayfa kenarında açılmış minik kapı",
        ]),
        QuizQuestion("Ek sayfa hangi kurgu rehber olsun?", [
          "Gölgeyle yürüyüş rotası",
          "Nakaratlı ekmek tarif defteri",
          "Bankların yeni adres krokisi",
          "Kitap içindeki odaların planı",
        ]),
        QuizQuestion("Son sayfaya hangi ilanı koyarsın?", [
          "Köprüye Gölge Arkadaşı Aranıyor",
          "Fırın Korosuna Susamlı Sesler Bekleniyor",
          "Kaybolan Park Manzarası Bulunmuştur",
          "Ödünç Kitapla Oda Anahtarı Verilir",
        ]),
      ],
      [
        QuizResult(
          "Gölge köprüsü baskısı",
          "Masal gazeten taş kemerin beklenmedik yürüyüşünü anlatıyor. Gölge rotası ve arkadaş ilanıyla kasabanın bu sayısı, köprünün kurgu macerasına ayrıldı.",
        ),
        QuizResult(
          "Şarkılı fırın nüshası",
          "Bu gazetenin sayfalarından hayali bir nakarat yükseliyor. Hamur notaları ve susamlı ses ilanı, kasabanın fırınını masal korosuna dönüştürdü.",
        ),
        QuizResult(
          "Gezgin banklar sayısı",
          "Park mobilyaları bu masalda gece gezmesine çıkmış. Yeni adres krokisiyle okurlar, sabah aynı bankı başka bir manzarada bulacakları kurgu bir sayı okuyor.",
        ),
        QuizResult(
          "Kitap içi kütüphane eki",
          "Gazetenin en küçük kapısı sayfanın kenarında açılıyor. Oda planları ve ödünç anahtarla kütüphaneyi, okunmakla kalmayıp gezilen bir masala taşıdın.",
        ),
      ],
    ),
  ),
  QuizDefinition(
    "vitrin-tasarimi",
    "Gece yarısı oyuncak vitrini",
    "Dükkân kapandıktan sonra canlanan bir vitrin.",
    "games",
    QuizContent(
      [
        QuizQuestion("Oyuncak vitrininin ortasında hangi düzenek olsun?", [
          "Çevrilen bir atlıkarınca",
          "Masanın çevresini dolanan tren",
          "İç içe açılan dört kutu",
          "Yukarı aşağı giden küçük asansör",
        ]),
        QuizQuestion("Dükkân kapanınca hangi oyuncak ilk hareket etsin?", [
          "Atından inen tahta süvari",
          "Biletini arayan teneke yolcu",
          "Kutudan çıkan katlanmış ejderha",
          "Üst kata çıkan bez ayı",
        ]),
        QuizQuestion("Oyuncaklar vitrine hangi yeni yolu kursun?", [
          "Dönen zeminden uzanan rampa",
          "Pencereden geçen ray köprüsü",
          "Kutular arasında renkli tünel",
          "Rafları bağlayan durak dizisi",
        ]),
        QuizQuestion("Sabah vitrine bakan çocuk ne fark etsin?", [
          "Süvarinin atın yanında oturduğunu",
          "Trenin başka durakta beklediğini",
          "Kutuların uzun oyuncağa dönüştüğünü",
          "Ayının üst raftan el salladığını",
        ]),
      ],
      [
        QuizResult(
          "Atlıkarınca dışı macera",
          "Vitrindeki süvari dönüp durmakla yetinmedi. Kurulan rampayla atının yanına inen oyuncak, hayali gecenin sonunda kendi küçük molasını verdi.",
        ),
        QuizResult(
          "Teneke trenin yeni durağı",
          "Raylar vitrinin çizilmiş sınırını yeniden dolaştı. Biletini arayan yolcunun öyküsü, sabah treni başka bir istasyonda bulanlara bırakılmış bir sürpriz oldu.",
        ),
        QuizResult(
          "Kutular arası ejderha",
          "Birbiri içine saklanan kutular bu gece bir tünele dönüştü. Katlanmış ejderhanın açtığı yolla vitrinin, parçaları birleşen uzun bir oyuncak sahnesi oldu.",
        ),
        QuizResult(
          "Bez ayının üst katı",
          "Asansöre yeni duraklar ekleyerek rafları birbirine bağladın. En üstte el sallayan ayı, vitrin gecesinin küçük ama görünür son karesini oluşturdu.",
        ),
      ],
    ),
  ),
];
