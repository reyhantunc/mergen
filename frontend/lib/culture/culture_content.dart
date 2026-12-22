/// Source-verified short literary excerpts and concise editorial paraphrases.
/// Retrieval evidence: verification/culture-20261208/sources.json.
class CultureSource {
  const CultureSource(this.title, this.url, this.locator);
  final String title;
  final String url;
  final String locator;
}

class CultureQuote {
  const CultureQuote(
    this.id,
    this.author,
    this.quote,
    this.context,
    this.source,
  );
  final String id;
  final String author;
  final String quote;
  final String context;
  final CultureSource source;
}

class CultureMyth {
  const CultureMyth(
    this.id,
    this.name,
    this.tradition,
    this.summary,
    this.caveat,
    this.source,
  );
  final String id;
  final String name;
  final String tradition;
  final String summary;
  final String caveat;
  final CultureSource source;
}

const _ogm = 'https://ogmmateryal.eba.gov.tr/panel/upload/etkilesimli/kitap';
const cultureQuotes = <CultureQuote>[
  CultureQuote(
    'namik-kemal',
    'Namık Kemal',
    'Usanmaz kendini insan bilenler halka hizmetden',
    'Hürriyet Kasîdesi’nden bir dize. Kaynağın tarihî yazımı korunmuştur.',
    CultureSource(
      'MEB OGM · Türk Dili ve Edebiyatı 11',
      '$_ogm/turkdiliveedebiyati/11/unite3/files/basic-html/page2.html',
      '3. ünite · s. 70 · Hürriyet Kasîdesi',
    ),
  ),
  CultureQuote(
    'ziya-pasa',
    'Ziya Paşa',
    'Her merhemi her yâreye merhem mi sanırsın',
    'Terkib-i Bend’den bir dize; her çare her yaraya uymaz. Tarihî yazım korunmuştur.',
    CultureSource(
      'MEB OGM · 11. sınıf beceri etkinlikleri',
      '$_ogm/beceri_temelli/11/turkdiliveedebiyati/files/basic-html/page141.html',
      's. 139 · Terkib-i Bend',
    ),
  ),
  CultureQuote(
    'mehmet-emin-yurdakul',
    'Mehmet Emin Yurdakul',
    'Ben en hakîr bir insanı kardeş sayan bir rûhum;',
    'Bırak Beni Haykırayım’dan bir dize; insan kardeşliği üzerine edebî bir alıntı.',
    CultureSource(
      'MEB OGM · 11. sınıf beceri etkinlikleri',
      '$_ogm/beceri_temelli/11/turkdiliveedebiyati/files/basic-html/page183.html',
      's. 181 · Bırak Beni Haykırayım',
    ),
  ),
  CultureQuote(
    'omer-seyfettin',
    'Ömer Seyfettin',
    'Biz teslim olanın canına kıymayız.',
    'Kütük hikâyesinde Arslan Bey’in sözü. Yazarın kişisel beyanı değil, kurmaca kişinin konuşmasıdır.',
    CultureSource(
      'MEB OGM · 10. sınıf beceri etkinlikleri',
      '$_ogm/beceri_temelli/10/turkdiliveedebiyati/files/basic-html/page113.html',
      's. 111 · Kütük · Arslan Bey’in konuşması',
    ),
  ),
  CultureQuote(
    'ahmet-hasim',
    'Ahmet Haşim',
    'Ağır ağır çıkacaksın bu merdivenlerden',
    'Merdiven şiirinin açılış dizesi; Piyâle’den edebî bir alıntı.',
    CultureSource(
      'MEB OGM · Türk Dili ve Edebiyatı 11',
      '$_ogm/turkdiliveedebiyati/11/unite3/files/basic-html/page15.html',
      '3. ünite · s. 83 · Merdiven',
    ),
  ),
  CultureQuote(
    'ziya-gokalp',
    'Ziya Gökalp',
    'Güzel dil Türkçe bize,\nBaşka dil gece bize.',
    'MEB çalışma defterinde Ziya Gökalp imzasıyla verilen iki dize.',
    CultureSource(
      'MEB OGM · Türk Dili ve Edebiyatı 11 çalışma defteri',
      '$_ogm/calisma_defteri/f2/11/edebiyat/files/basic-html/page6.html',
      's. 6 · Eşleştirme · 4. metin',
    ),
  ),
  CultureQuote(
    'mehmet-akif-ersoy',
    'Mehmet Âkif Ersoy',
    'Ben ezelden beridir hür yaşadım, hür yaşarım.',
    'İstiklâl Marşı’nın üçüncü kıtasından bir dize. MEB nüshasındaki yazım korunmuştur.',
    CultureSource(
      'MEB · İstiklâl Marşı metni',
      'https://ilkadim.meb.gov.tr/meb_iys_dosyalar/2020_04/22150021_istiklalmarsi_metin.pdf',
      'Tek sayfalık PDF · 3. kıta',
    ),
  ),
];

const _umaySource = CultureSource(
  'N. Okutan Davletov; T. B. Davletov · bilig',
  'https://bilig.yesevi.edu.tr/yonetim/icerik/makaleler/7537-published.pdf',
  '2025 · sayı 113 · s. 79, 81–83 · Umay Beg',
);
const _creationSource = CultureSource(
  'Ercüment Yıldırım · bilig',
  'https://bilig.yesevi.edu.tr/yonetim/icerik/makaleler/1809-published.pdf',
  '2017 · sayı 81 · s. 58–59 · Verbitskiy derlemesi',
);
const _erlikSource = CultureSource(
  'İbrahim Dilek · Altay Türk Kayçılık Geleneği',
  'https://dergipark.org.tr/tr/download/article-file/136260',
  's. 328–331 · Düalist Tanrı Motifi (Ülgen Erlik)',
);
const _tepegozSource = CultureSource(
  'Ece Yurtseven · Littera Turca',
  'https://dergipark.org.tr/tr/download/article-file/4604926',
  '2025 · 11(3) · s. 511–514 · Basat ve Tepegöz',
);
const _dumrulSource = CultureSource(
  'Nesrin Feyzioğlu · Dede Korkut hikâyeleri incelemesi',
  'https://dergipark.org.tr/tr/download/article-file/31897',
  's. 52–54 · II. Deli Dumrul Hikâyesi',
);

const cultureMyths = <CultureMyth>[
  CultureMyth(
    'umay',
    'Umay',
    'Eski Türk yazıtları; Sibirya Türk inançları',
    'Runik yazıtlarda anılan Umay, araştırmada doğum, çocukların korunması ve yaşam veren kut ile ilişkilendirilir. Hakas geleneklerinde çocuk ruhuyla bağı da ele alınır.',
    'Altın Köl I’deki “Umay Beg” okuması tartışmalıdır; dönem ve topluluklara göre yorumlar değişir.',
    _umaySource,
  ),
  CultureMyth(
    'ulgen',
    'Ülgen',
    'Altay Türklerinin yaratılış anlatıları',
    'İbrahim Dilek’in aktardığı Altay anlatılarında Ülgen göksel ve iyilikle ilişkili bir figürdür. Dünya ve insanın yaratılışı, Erlik’le karşıtlıkları üzerinden de anlatılır.',
    'Bu rol belirli Altay anlatılarına aittir; bütün Türk topluluklarının ortak ve değişmez tanrı tanımı değildir.',
    _erlikSource,
  ),
  CultureMyth(
    'erlik',
    'Erlik',
    'Altay Türk destanları; yer altı yolculukları',
    'İncelenen Altay destanlarında Erlik karanlık yer altı dünyasında bulunur. Tutsak yakınlarını kurtarmaya giden kahramanlar onunla mücadele eder; bazı anlatılarda onu yener ama öldürmez.',
    'Bu, tarihsel bir hükümdarın yaşamı değil, belirli destanların mitolojik tasviridir.',
    _erlikSource,
  ),
  CultureMyth(
    'ak-ana',
    'Ak Ana',
    'Altay yaratılış anlatısı; Verbitskiy derlemesi',
    'Ak Ene adıyla da anılan Ak Ana, aktarılan yaratılış öyküsünde sudan belirir. Ülgen’e yaratma konusunda yol gösterdikten sonra yeniden suya çekilir.',
    'On dokuzuncu yüzyılda derlenen bir anlatının figürüdür; tüm Türk inançlarına genellenemez.',
    _creationSource,
  ),
  CultureMyth(
    'tepegoz',
    'Tepegöz',
    'Oğuz / Dede Korkut anlatı geleneği',
    'Basat’ın Tepegöz’ü Öldürdüğü Boy’da Oğuzları tehdit eden tek gözlü devdir. Anlatı onu peri ile çobanın çocuğu olarak tanıtır; karşısına Basat çıkar.',
    'Destansı bir varlıktır. Başka geleneklerdeki benzer devlerle karşılaştırılması onları özdeş kılmaz.',
    _tepegozSource,
  ),
  CultureMyth(
    'basat',
    'Basat',
    'Oğuz / Dede Korkut anlatı geleneği',
    'Aruz’un kaybolan ve aslanlarca büyütülen oğludur. İnsan topluluğuna dönünce Dede Korkut ona ad verir. Tepegöz karşısındaki mücadelesinde gücün yanında zekâ da kullanır.',
    'Olağanüstü özellikler taşıyan anlatı kahramanıdır; belgelenmiş bir tarih kişisi olarak sunulmaz.',
    _tepegozSource,
  ),
  CultureMyth(
    'deli-dumrul',
    'Deli Dumrul',
    'Oğuz / Dede Korkut; Duha Kocaoğlu boyu',
    'Kuru çay üzerine kurduğu köprü ve Azrail’e meydan okumasıyla tanınır. Nesrin Feyzioğlu hikâyeyi fanilik, bağışlanma ve teslimiyet simgeleri üzerinden yorumlar.',
    'İslamî unsurlar da taşıyan bu edebî anlatı, bütün Türk inançlarının tek ve değişmez temsili değildir.',
    _dumrulSource,
  ),
];
