/// Short excerpts, preserving the wording of the official ATAM transcription.
/// Full verification and bibliographical references: ATATURK_QUOTES_SOURCES.md.
class AtaturkQuote {
  const AtaturkQuote({
    required this.quote,
    required this.sourceUrl,
    required this.sourceTitle,
    required this.context,
  });
  final String quote;
  final String sourceUrl;
  final String sourceTitle;
  final String context;
}

/// Calendar-day rotation in Turkey (fixed UTC+03), independent of device zone.
/// Build a midnight UTC value from Turkey's civil date, so pre-epoch division
/// cannot truncate a partial negative day toward zero.
AtaturkQuote ataturkQuoteFor(DateTime instant) {
  final turkey = instant.toUtc().add(const Duration(hours: 3));
  final day = DateTime.utc(
    turkey.year,
    turkey.month,
    turkey.day,
  ).difference(DateTime.utc(1970)).inDays;
  final index =
      ((day % ataturkQuotes.length) + ataturkQuotes.length) %
      ataturkQuotes.length;
  return ataturkQuotes[index];
}

const _culture = 'https://atam.gov.tr/kultur-ve-bilim/';
const _education = 'https://atam.gov.tr/milli-egitim/';
const _arts = 'https://atam.gov.tr/guzel-sanatlar/';
const _language = 'https://atam.gov.tr/harf-ve-dil-devrimi/';

const ataturkQuotes = <AtaturkQuote>[
  AtaturkQuote(
    quote: 'Türkiye Cumhuriyeti’nin temeli kültürdür.',
    sourceUrl: _culture,
    sourceTitle: 'Atatürk Araştırma Merkezi · Kültür ve Bilim',
    context:
        '1936 · Kültürün tanımı · Afetinan, Atatürk Hakkında H.B., s. 261-262',
  ),
  AtaturkQuote(
    quote: 'En önemli ve verimli görevlerimiz, eğitim ve öğretim işleridir.',
    sourceUrl: _education,
    sourceTitle: 'Atatürk Araştırma Merkezi · Millî Eğitim',
    context: '1922 · Eğitim ve öğretimin önemi · Atatürk’ün MA.D., s. 10',
  ),
  AtaturkQuote(
    quote: 'Sanat, güzelliğin ifadesidir.',
    sourceUrl: _arts,
    sourceTitle: 'Atatürk Araştırma Merkezi · Güzel Sanatlar',
    context: 'Güzel sanatların tanımı · Ahmet Cevat Emre, Muhit Mec., Sene: 1, No: 2, 1928, s. 84 (yayın künyesi)',
  ),
  AtaturkQuote(
    quote: 'Bizim uyumlu, zengin dilimiz yeni Türk harfleriyle kendini gösterecektir.',
    sourceUrl: _language,
    sourceTitle: 'Atatürk Araştırma Merkezi · Harf ve Dil Devrimi',
    context: '1928 · Yeni Türk harfleri · Atatürk’ün MA.D., s. 26',
  ),
  AtaturkQuote(
    quote: 'Kitap yazma ve çeviri işleri, millî egemenliğin dayanağı ve millî kültürün en önemli yayılma araçlarıdır.',
    sourceUrl: _culture,
    sourceTitle: 'Atatürk Araştırma Merkezi · Kültür ve Bilim',
    context: '1923 · Millî kültürü yükseltmek · Atatürk’ün S.D.I, s. 289',
  ),
  AtaturkQuote(
    quote: 'Memlekette eğitim ve öğretim ışığının yayılmasına ve en derin köşelere kadar işlemesine özellikle gözlerimizi çeviriyoruz.',
    sourceUrl: _education,
    sourceTitle: 'Atatürk Araştırma Merkezi · Millî Eğitim',
    context: '1924 · Eğitim ve öğretimin önemi · Atatürk’ün S.D.I, s. 316',
  ),
  AtaturkQuote(
    quote: 'Fikirler ve devrimler, sanatla yayılır.',
    sourceUrl: _arts,
    sourceTitle: 'Atatürk Araştırma Merkezi · Güzel Sanatlar',
    context: 'Güzel sanatların önemi · Atatürk’ten B.H., s. 84 · Kaynakta sözün yılı belirtilmiyor.',
  ),
  AtaturkQuote(
    quote: 'Kazandıklarımızla avunmayı ve özellikle gururlanmayı asla düşünmemeliyiz.',
    sourceUrl: _language,
    sourceTitle: 'Atatürk Araştırma Merkezi · Harf ve Dil Devrimi',
    context: '1928 · Yeni Türk harfleri · Yeni Türk Yazısı ile İlk Kıraat, 1928, s. 7',
  ),
  AtaturkQuote(
    quote: 'Millî kültürümüzü, çağdaş uygarlık düzeyinin üstüne çıkaracağız.',
    sourceUrl: _culture,
    sourceTitle: 'Atatürk Araştırma Merkezi · Kültür ve Bilim',
    context: '1933 · Millî kültürü yükseltmek · Atatürk’ün S.D.II, s. 272',
  ),
  AtaturkQuote(
    quote: 'Milletimizin siyasal, toplumsal hayatında, milletimizin fikrî eğitiminde rehberimiz bilim ve teknik olacaktır.',
    sourceUrl: _education,
    sourceTitle: 'Atatürk Araştırma Merkezi · Millî Eğitim',
    context: '1922 · Okulun anlamı, önemi ve görevi · Atatürk’ün S.D.II, s. 43',
  ),
  AtaturkQuote(
    quote: 'Sanatçı el öpmez; sanatçının eli öpülür!',
    sourceUrl: _arts,
    sourceTitle: 'Atatürk Araştırma Merkezi · Güzel Sanatlar',
    context: '1930 · Elini öpmek isteyen tiyatro sanatçılarına · Vasfı Rıza Zobu, O Günden Bu Güne, s. 323',
  ),
  AtaturkQuote(
    quote: 'Millî duygu ile dil arasındaki bağ çok kuvvetlidir.',
    sourceUrl: _language,
    sourceTitle: 'Atatürk Araştırma Merkezi · Harf ve Dil Devrimi',
    context: '1930 · Millî duygu ve dil · Sadrı Maksudi Arsal, Türk Dili İçin',
  ),
  AtaturkQuote(
    quote: 'Fikirler zor ve şiddetle, top ve tüfekle asla öldürülemez!',
    sourceUrl: _culture,
    sourceTitle: 'Atatürk Araştırma Merkezi · Kültür ve Bilim',
    context: '1922 · Fikrin gücü · Atatürk’ün R.Y.G.S., s. 135-136',
  ),
  AtaturkQuote(
    quote: 'Milletleri kurtaranlar yalnız ve ancak öğretmenlerdir.',
    sourceUrl: _education,
    sourceTitle: 'Atatürk Araştırma Merkezi · Millî Eğitim',
    context: '1925 · İzmir’de öğretmenlere konuşması · M.E.İ.S.D.I, s. 25',
  ),
  AtaturkQuote(
    quote: 'En büyük gerçekler ve ilerlemeler, fikirlerin serbest ortaya konması ve karşılıklı tartışılması ile meydana çıkar ve yükselir.',
    sourceUrl: _culture,
    sourceTitle: 'Atatürk Araştırma Merkezi · Kültür ve Bilim',
    context: '1930 · Fikrin gücü · Afetinan, M.B. ve M.K. Atatürk’ün El Yazıları, s. 473',
  ),
];
