import 'quiz_models.dart';
import 'quiz_expansion.dart';
export 'quiz_models.dart';

final quizContents = <QuizContent>[
  ...originalQuizContents,
  for (final quiz in additionalQuizCatalog) quiz.content,
];

const originalQuizContents = [
  QuizContent(
    [
      QuizQuestion(
        'Masanda on dakikalık bir mola bileti belirdi. Nereye açılıyor?',
        [
          'Bir fincanın yanındaki sessiz pencereye',
          'Hiç yürümediğim renkli bir sokağa',
          'Arkadaşların toplandığı küçük masaya',
          'Kâğıt ve boyalarla dolu bir köşeye',
        ],
      ),
      QuizQuestion('Molanın hayali fon sesi hangisi?', [
        'Yaprakların hafif hışırtısı',
        'Uzaklardan gelen bir tren düdüğü',
        'Masadaki tatlı sohbet',
        'Bir kalemin kâğıttaki ritmi',
      ]),
      QuizQuestion('Cebinden minik bir sürpriz çıktı. Hangisi olsun?', [
        'Güzel bir manzaraya açılan kart',
        'Gizemli bir keşif haritası',
        'İki kişilik kurabiye paketi',
        'Katlanınca kuşa dönüşen bir kâğıt',
      ]),
      QuizQuestion('Bir mola dükkânın olsa tabelasında ne yazardı?', [
        'Acele Burada Bekler',
        'Bir Sonraki Köşe',
        'Muhabbet Durağı',
        'Fikir Atölyesi',
      ]),
      QuizQuestion('Yağmur başlayınca hayali planın nasıl değişir?', [
        'Cam kenarından damlaları izlerim',
        'Şemsiyeyle yeni bir yol denerim',
        'Birini sıcak içeceğe çağırırım',
        'Damlalara çizgi film karakterleri çizerim',
      ]),
      QuizQuestion('Moladan yanında hangi küçük hatıra kalsın?', [
        'Bir yaprağın ayraç olduğu kitap',
        'Yeni keşfedilmiş bir adres',
        'Birlikte gülünmüş bir cümle',
        'Tamamlanmamış, eğlenceli bir eskiz',
      ]),
    ],
    [
      QuizResult(
        'Pencere kenarı gezgini',
        'Bu hayali molada küçük ayrıntılara yer açtın. Fincanın, penceren ve acele etmeyen bir hikâyen var; manzaranın başrolü sensin.',
      ),
      QuizResult(
        'Köşe başı kâşifi',
        'Senin mola senaryon bir sonraki sokağı merak ediyor. Minik bir sapak bile bu hikâyede yepyeni bir maceraya dönüşebilir.',
      ),
      QuizResult(
        'Muhabbet kıvılcımı',
        'Bu molanın en güzel dekoru paylaşılan bir masa. Bir kurabiye, iki fincan ve uzayıp giden bir sohbet hayal ettin.',
      ),
      QuizResult(
        'Cep atölyesi ustası',
        'Hayali molana boş bir kâğıt yetiyor. Bir çizgi, bir fikir, küçük bir deneme: kendi mini dünyanı kurdun.',
      ),
    ],
  ),
  QuizContent(
    [
      QuizQuestion('Hayali cumartesinin ilk durağı neresi?', [
        'Göl kenarında sakin bir iskele',
        'Patikaların buluştuğu bir tepe',
        'Uzun kahvaltılı bir arkadaş evi',
        'Seramiklerle dolu bir atölye',
      ]),
      QuizQuestion('Hafta sonu çantana fazladan ne atarsın?', [
        'Yumuşacık bir piknik örtüsü',
        'Üzerine not alınmış bir harita',
        'Paylaşmak için ev yapımı atıştırmalık',
        'Fotoğraf ve çizim defteri',
      ]),
      QuizQuestion('Rotanda boş bir öğleden sonra var. Ne eklersin?', [
        'Ağaç gölgesinde kitap saati',
        'Adını ilk kez duyduğum bir köy',
        'Herkesin bir oyun getirdiği buluşma',
        'Kendi kartpostalımı yaptığım bir masa',
      ]),
      QuizQuestion('Hayali konaklama yerinin sürprizi ne?', [
        'Yıldız izlemelik bir balkon',
        'Gizli bir yürüyüş kapısı',
        'Ortak sofralı bir avlu',
        'Kullanıma açık bir müzik odası',
      ]),
      QuizQuestion('Pazar için tek bir etkinlik bileti kaldı. Hangisi?', [
        'Botanik bahçesinde yavaş bir tur',
        'Farklı duraklı bir kent keşfi',
        'Açık havada takım oyunu',
        'Renklerle deneme atölyesi',
      ]),
      QuizQuestion('Dönüşte hayali kartpostalına ne çizersin?', [
        'Ufukta tek bir yelken',
        'Kesişen yollar ve küçük oklar',
        'Yan yana duran rengârenk sandalyeler',
        'Henüz adı konmamış bir şekil',
      ]),
    ],
    [
      QuizResult(
        'Yavaş rota tasarımcısı',
        'Hayali takviminde boşluklara da yer var. Bir gölge, bir kitap ve uzun bir ufuk; hafta sonun kendi temposunda akıyor.',
      ),
      QuizResult(
        'Yeni durak avcısı',
        'Bu hayali kaçamağın pusulası merak. Haritanın kenarına bir durak daha çizmek için her zaman küçük bir alan bıraktın.',
      ),
      QuizResult(
        'Birlikte güzel planlayıcısı',
        'Hafta sonu senaryonun en renkli kısmı yanındaki insanlar. Ortak sofralar ve oyunlarla paylaşılan bir hatıra kurdun.',
      ),
      QuizResult(
        'Hatıra üreticisi',
        'Bu hafta sonunda sadece gezmedin; hayalindeki dünyaya kendi izini ekledin. Eve götüreceğin en güzel şey kendi yaptığın bir parça.',
      ),
    ],
  ),
  QuizContent(
    [
      QuizQuestion(
        'Ekibiniz hayali bir uçan kütüphane kuruyor. İlk katkın ne?',
        [
          'Kitapların yerini gösteren anlaşılır bir plan',
          'Bulutlar arasında beklenmedik bir rota',
          'Herkesin fikrini söyleyebileceği bir masa',
          'İlk rafın küçük bir maketi',
        ],
      ),
      QuizQuestion('Projenin adı henüz yok. Sen ne getirirsin?', [
        'İsim seçmek için kısa bir ölçüt listesi',
        'Daha önce duyulmamış on tuhaf isim',
        'Birlikte oylayacağımız bir pano',
        'İsimlerin nasıl göründüğünü gösteren örnekler',
      ]),
      QuizQuestion('Kütüphaneye sürpriz bir misafir geldi. Ne yaparsın?', [
        'Ona kolay bir başlangıç rehberi veririm',
        'En ilginç bölümü keşfe çıkarırım',
        'Ekiple tanıştırıp bir sandalye açarım',
        'Birlikte küçük bir kitap ayracı yaparım',
      ]),
      QuizQuestion('Hayali ekip çantasında hangi araç senin?', [
        'Renk kodlu yol haritası',
        'Fikirleri yakalayan hayali anten',
        'Sözü herkese taşıyan konuşma taşı',
        'Denemeye hazır küçük alet kutusu',
      ]),
      QuizQuestion('Bir raf buluta takıldı. Hikâyede rolün ne?', [
        'Çözümü küçük adımlara ayırmak',
        'Rafı bambaşka bir yönden düşünmek',
        'Birlikte hareket etmek için işaret vermek',
        'Yeni bağlantıyı küçük ölçekte denemek',
      ]),
      QuizQuestion('Açılış gününün hangi ayrıntısını sen eklersin?', [
        'Kimseyi kaybetmeyen yön tabelaları',
        'Sürpriz bir gizli oda',
        'Her misafire yer açan karşılama halkası',
        'Çalışan ilk uçan kitap standı',
      ]),
    ],
    [
      QuizResult(
        'Yol açan haritacı',
        'Bu kurgu ekipte karmaşaya anlaşılır yollar çizdin. Küçük adımlarla büyük hayalin kapısını görünür kılan rol senin oldu.',
      ),
      QuizResult(
        'Olasılık kâşifi',
        'Uçan kütüphanenin beklenmedik kapılarını sen araladın. Bu hikâyede “başka nasıl olabilir?” sorusu yepyeni odalar açıyor.',
      ),
      QuizResult(
        'Bağ kuran kaptan',
        'Bu hayali ekipte masaya bir sandalye daha ekledin. Her sesin hikâyeye katıldığı, birlikte ilerleyen bir macera seçtin.',
      ),
      QuizResult(
        'Deneme ustası',
        'Bu kurgu macerada fikirleri elle tutulur küçük örneklere dönüştürdün. İlk maket kusursuz olmak zorunda değil; hikâyeyi başlatması yeter.',
      ),
    ],
  ),
  QuizContent(
    [
      QuizQuestion('Hayali kafenin kapısını açınca ilk ne görünsün?', [
        'Kitaplarla çevrili bir pencere sediri',
        'Dünyanın farklı limanlarını gösteren bir tezgâh',
        'Etrafına herkesin oturabildiği uzun bir masa',
        'Duvarına çizim yapılabilen renkli bir köşe',
      ]),
      QuizQuestion('Menüne hangi imza içeceği eklersin?', [
        'Tarçın kokulu, yavaş yudumlanan bir fincan',
        'Her hafta başka bir hayali adadan gelen tarif',
        'Ortaya gelen büyük bir meyve demliği',
        'Üzerine yenilebilir desen çizilen köpüklü içecek',
      ]),
      QuizQuestion('Kafedeki boş duvarı nasıl doldurursun?', [
        'Küçük okuma lambaları ve kitap raflarıyla',
        'Ziyaretçilerin işaret koyduğu bir keşif haritasıyla',
        'Mahallenin fotoğraflarından oluşan bir panoyla',
        'Her gün değişen bir ortak resimle',
      ]),
      QuizQuestion(
        'Cumartesi için küçük bir etkinlik hazırlıyorsun. Ne olsun?',
        [
          'Herkesin kendi kitabına daldığı okuma saati',
          'Uydurma şehirlerden kartpostal anlatıları',
          'Komşuların getirdiği masa oyunları',
          'Kurabiye süsleme ve desen denemeleri',
        ],
      ),
      QuizQuestion('Hayali kafenin maskotu hangisi?', [
        'Rafın üzerinde uyuyan örgü bir kedi',
        'Sırtında minik çanta taşıyan bir serçe',
        'El ele tutuşan iki fincan çizimi',
        'Her hafta başka renge boyanan bir ejderha',
      ]),
      QuizQuestion('Bir misafir kafenden hangi hatırayla ayrılsın?', [
        'İçinde güzel bir cümle olan kitap ayracı',
        'Bir sonraki hayali durağın damgalı kartı',
        'Birlikte oynanan oyunun komik notu',
        'Kendi tasarladığı fincan altlığı',
      ]),
    ],
    [
      QuizResult(
        'Kitap arası köşe',
        'Kafen bir kitabın arasına saklanmış küçük bir sokak gibi. Okuma lambaları yanıyor, fincanlar bekliyor; burada hikâyelerin son sayfasına yetişme telaşı yok.',
      ),
      QuizResult(
        'Gezgin fincan tezgâhı',
        'Senin hayali kafende her fincan başka bir yere açılıyor. Menü küçük bir atlas, tezgâh ise yolculuğun başlangıç noktası; sıradaki durağın adını birlikte uydurabiliriz.',
      ),
      QuizResult(
        'Mahalle masası',
        'Bu kafenin en özel malzemesi yan yana gelmek. Bir sandalye daha çekiliyor, oyun kutusu açılıyor; hayalindeki mekânın tarifine herkes küçük bir şey katıyor.',
      ),
      QuizResult(
        'Renkli tarif laboratuvarı',
        'Kafenin menüsünde denemeye açık bir sayfa var. Köpükte desenler, duvarda çizgiler, masada el yapımı hatıralar: burada tarifin son dokunuşunu misafir tamamlıyor.',
      ),
    ],
  ),
  QuizContent(
    [
      QuizQuestion('Yeni bir piksel evrenine girdin. İlk evin nerede?', [
        'Parlayan mantarların arasındaki küçük bahçede',
        'Yörüngede gezen bir gözlem gemisinde',
        'Gezginlerin uğradığı ortak bir handa',
        'Parçaları yer değiştirebilen bir kulede',
      ]),
      QuizQuestion('Avatarının çantasında hangi hayali eşya var?', [
        'Tek dokunuşla filizlenen ışık tohumu',
        'Henüz çizilmemiş yolları gösteren pusula',
        'Uzak arkadaşlara ses taşıyan kristal',
        'İstediğim şekle giren yapı küpü',
      ]),
      QuizQuestion('Oyunun ilk görevi ne olsun?', [
        'Terk edilmiş bir bahçeye yeni renkler eklemek',
        'Haritada görünmeyen bir adanın izini sürmek',
        'Dağılmış bir loncayı ortak sofrada buluşturmak',
        'Bir geçidin ilk çalışan modelini kurmak',
      ]),
      QuizQuestion('Yanında bir yardımcı karakter belirdi. Kim olsun?', [
        'Tohum taşıyan küçük bir kaplumbağa',
        'Uzak yıldızları tanıyan mekanik bir kuş',
        'Her dilde selam veren minik bir bulut',
        'Parçaları birleştiren neşeli bir robot',
      ]),
      QuizQuestion('Dünyanın merkezine bir iz bırakacaksın. Hangisini?', [
        'Geceleri parlayan bir koruluk',
        'Gizli rotaların buluştuğu bir işaret',
        'Oyuncuların mesaj bıraktığı bir meydan',
        'Herkesin değiştirebildiği bir oyun parkı',
      ]),
      QuizQuestion('Avatarının macera defterinde son sayfaya ne çizilsin?', [
        'Büyümüş ağaçların altındaki küçük ev',
        'Henüz ulaşılmamış bir takımyıldız',
        'Yol boyunca tanışılmış renkli karakterler',
        'Yeni dünyanın ilk taslak çizimi',
      ]),
    ],
    [
      QuizResult(
        'Piksel bahçıvanı',
        'Avatarın bu kurgu evrende küçük şeylere büyüyecek yer açtı. Bir ışık tohumu, bir mantar yolu ve parlayan ağaçlar: maceranın haritası zamanla yeşeriyor.',
      ),
      QuizResult(
        'Yıldız rotacısı',
        'Bu dijital hikâyede rotan haritanın boş kenarına uzanıyor. Geminin penceresinde yeni bir yıldız var; keşfin ödülü sayı değil, daha önce görmediğin bir manzara.',
      ),
      QuizResult(
        'Lonca elçisi',
        'Avatarının macerasında en güçlü eşya ortak bir buluşma noktası oldu. Bu kurgu dünyada kristaller mesaj taşıyor, yabancılar yol arkadaşına dönüşüyor.',
      ),
      QuizResult(
        'Dünya kurucusu',
        'Bu piksel evrenine yalnızca giriş yapmadın, birkaç parçasını da sen tasarladın. Küplerin yerini değiştirip yeni geçitler kurduğun, taslağı hiç bitmeyen bir macera seçtin.',
      ),
    ],
  ),
  QuizContent(
    [
      QuizQuestion('Hayali festivalin kapısındasın. İlk durağın hangisi?', [
        'Ağaçların altındaki küçük akustik sahne',
        'Adını bilmediğim grubun çadırı',
        'Arkadaşlarla kararlaştırdığımız buluşma bayrağı',
        'Kendi aksesuarımı yapacağım renkli stant',
      ]),
      QuizQuestion('Festival çantana hangi ayrıntıyı eklersin?', [
        'Üzerine oturacağım desenli bir örtü',
        'Sahne saatlerini işaretlediğim katlanır harita',
        'Paylaşılacak atıştırmalıklar ve oyun kartları',
        'Işığı yansıtan el yapımı bir rozet',
      ]),
      QuizQuestion('Programda beklenmedik boşluk var. Ne yaparsın?', [
        'Çimende oturup uzaktan gelen müziği dinlerim',
        'Uzak köşedeki yeni sahneyi ararım',
        'Buluşan gruba küçük bir oyun öneririm',
        'Bir kumaş parçasını festival bayrağına çeviririm',
      ]),
      QuizQuestion('Hayali festival bilekliğinin deseni ne olsun?', [
        'Yapraklar arasında küçük notalar',
        'Birbirine bağlanan renkli rotalar',
        'Yan yana gülümseyen minik yüzler',
        'Her baktığımda başka görünen geometrik şekiller',
      ]),
      QuizQuestion('Gün batımı konserini nereden izlersin?', [
        'Sesi duyan, ufku gören çayırdan',
        'İki farklı sahneyi keşfedeceğim bir noktadan',
        'Herkesin rahatça buluşabileceği işaretin yanından',
        'Işıklarla desenlerin kesiştiği renkli köşeden',
      ]),
      QuizQuestion('Eve dönerken hangi hayali hatırayı saklarsın?', [
        'Güneş ve melodileri çizdiğim küçük kart',
        'İlk kez dinlediğim grupların listesi',
        'Arkadaşların tek cümle yazdığı ortak bilet',
        'Gün boyunca şekil değiştiren kendi aksesuarım',
      ]),
    ],
    [
      QuizResult(
        'Akustik çayır konuğu',
        'Senin festival senaryonda çimenler de programın bir parçası. Ufukta gün batımı, yakında küçük bir sahne var; güzel bir melodinin yanında durmak sana bu hikâyede yetiyor.',
      ),
      QuizResult(
        'Sahne rotası gezgini',
        'Hayali festival haritan renkli oklarla doldu. Bildiğin nakaratın yanına hiç duymadığın bir ritim ekledin; günün hatırası keşiflerle uzayan bir çalma listesi oldu.',
      ),
      QuizResult(
        'Buluşma noktası yıldızı',
        'Bu festival hikâyesinin sabit noktası birlikte gülmek. Bayrağın altında bir araya gelen ekip, paylaşılan atıştırmalıklar ve ortak bir bilet senin gününün afişini oluşturuyor.',
      ),
      QuizResult(
        'Işıklı kostüm tasarımcısı',
        'Festival senaryona kendi rengini giydirdin. Bir rozet, bir bayrak ve ışıkta değişen desenlerle hazır bir görünüm seçmek yerine günün hatırasını kendin tasarladın.',
      ),
    ],
  ),
];
