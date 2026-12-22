import '../theme/app_theme.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'ataturk_quotes.dart';

const _chronology =
    'https://ata.msb.gov.tr/Sayfa/SayfaGoster/ataturk-kronolojisi';
const _biography = 'https://www.ktb.gov.tr/EN-103908/biography-of-ataturk.html';
const _portraitSource =
    'https://commons.wikimedia.org/wiki/File:Portrait_photograph_of_Mustafa_Kemal_in_military_uniform_1930.jpg';
const _credit = 'SKS News, yaklaşık 1930 · Wikimedia Commons · Public domain';
const _milestones = [
  (
    date: '1881',
    title: 'Selanik’te başlayan yaşam',
    text: 'Mustafa Kemal, Selanik’te doğdu. Annesi Zübeyde Hanım, babası Ali Rıza Efendi’dir.',
  ),
  (
    date: '19 Mayıs 1919',
    title: 'Samsun’a çıkış',
    text: 'Mustafa Kemal Paşa’nın Samsun’a gelişi, Millî Mücadele’nin önemli dönüm noktalarındandır.',
  ),
  (
    date: '23 Nisan 1920',
    title: 'Türkiye Büyük Millet Meclisi',
    text: 'Türkiye Büyük Millet Meclisi Ankara’da açıldı. Mustafa Kemal ertesi gün Meclis başkanlığına seçildi.',
  ),
  (
    date: '29 Ekim 1923',
    title: 'Cumhuriyet’in ilanı',
    text: 'Cumhuriyet ilan edildi; Mustafa Kemal, Türkiye Cumhuriyeti’nin ilk cumhurbaşkanı seçildi.',
  ),
  (
    date: '3 Mart 1924',
    title: 'Öğretimin birliği',
    text: 'Tevhid-i Tedrisat Kanunu kabul edilerek eğitimde birlik yönünde önemli bir adım atıldı.',
  ),
  (
    date: '1 Kasım 1928',
    title: 'Yeni Türk harfleri',
    text: 'Yeni Türk harflerinin kabul ve uygulanmasına ilişkin kanun kabul edildi.',
  ),
  (
    date: '5 Aralık 1934',
    title: 'Kadınların siyasal hakları',
    text: 'Kadınlara milletvekili seçme ve seçilme hakkı tanıyan anayasa değişikliği kabul edildi.',
  ),
  (
    date: '10 Kasım 1938',
    title: 'Dolmabahçe’de veda',
    text: 'Mustafa Kemal Atatürk, İstanbul Dolmabahçe Sarayı’nda saat 09.05’te hayatını kaybetti.',
  ),
];

/// Only HTTPS sources used by this feature; reject browser-normalized tricks.
bool isAllowedAtaturkSource(String url) {
  if (url.trim() != url || RegExp(r'[\x00-\x20\\]').hasMatch(url)) return false;
  final uri = Uri.tryParse(url);
  return uri != null &&
      uri.scheme == 'https' &&
      uri.userInfo.isEmpty &&
      uri.port == 443 &&
      const {
        'ata.msb.gov.tr',
        'atam.gov.tr',
        'www.ktb.gov.tr',
        'commons.wikimedia.org',
      }.contains(uri.host);
}

Future<void> _open(BuildContext context, String url) async {
  try {
    if (isAllowedAtaturkSource(url) &&
        await launchUrl(Uri.parse(url), webOnlyWindowName: '_blank')) {
      return;
    }
  } catch (_) {
    /* Show feedback if the source cannot be opened. */
  }
  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Kaynak bağlantısı açılamadı.')));
  }
}

Widget _portrait({required double height}) => ClipRRect(
  borderRadius: BorderRadius.circular(12),
  child: Image.asset(
    'assets/illustrations/ataturk.jpg',
    height: height,
    width: double.infinity,
    fit: BoxFit.cover,
    alignment: Alignment.topCenter,
    semanticLabel: 'Mustafa Kemal Atatürk’ün askerî üniformalı arşiv portresi',
    errorBuilder: (_, error, stack) => SizedBox(
      height: height,
      child: Center(child: Text('Arşiv fotoğrafı yüklenemedi.')),
    ),
  ),
);

class _DailyQuote extends StatefulWidget {
  const _DailyQuote({this.clock, this.compact = false});
  final DateTime Function()? clock;
  final bool compact;

  @override
  State<_DailyQuote> createState() => _DailyQuoteState();
}

class _DailyQuoteState extends State<_DailyQuote> with WidgetsBindingObserver {
  late AtaturkQuote _quote;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _quote = ataturkQuoteFor((widget.clock ?? DateTime.now)());
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(Duration(minutes: 1), (_) => _refresh());
  }

  void _refresh() {
    final next = ataturkQuoteFor((widget.clock ?? DateTime.now)());
    if (next != _quote) setState(() => _quote = next);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  @override
  void dispose() {
    _timer.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quote = _quote;
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Color(0x0FD2B783),
        border: Border(
          left: BorderSide(color: MergenColors.of(context).gold, width: 3),
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Günün Atatürk Sözü',
            style: TextStyle(
              color: MergenColors.of(context).gold,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 10),
          Text(
            '“${quote.quote}”',
            style: TextStyle(
              fontSize: 17,
              height: 1.6,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (!widget.compact) ...[
            SizedBox(height: 8),
            Text(
              'Mustafa Kemal Atatürk',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 6),
            Text(quote.context, style: TextStyle(fontSize: 11, height: 1.5)),
          ],
          TextButton(
            onPressed: () => _open(context, quote.sourceUrl),
            style: TextButton.styleFrom(
              alignment: Alignment.centerLeft,
              padding: EdgeInsets.symmetric(vertical: 10),
            ),
            child: Text(
              'Kaynak: ${quote.sourceTitle}',
              style: TextStyle(fontSize: 12, height: 1.4),
            ),
          ),
          if (!widget.compact)
            Text(
              'Resmî kaynak metninden kısa alıntı · Türkiye saatiyle her gün yenilenir.',
              style: TextStyle(
                fontSize: 10,
                height: 1.5,
                color: MergenColors.of(context).muted,
              ),
            ),
        ],
      ),
    );
  }
}

class AtaturkCorner extends StatelessWidget {
  const AtaturkCorner({super.key, this.clock});
  final DateTime Function()? clock;
  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: EdgeInsets.all(14),
      child: SingleChildScrollView(
        key: PageStorageKey('ataturk-corner-scroll'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 86, child: _portrait(height: 116)),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Atatürk Köşesi',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '1881 — 1938',
                        style: TextStyle(color: MergenColors.of(context).gold),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Yaşamı ve kaynaklı bir tarihçe.',
                        style: TextStyle(fontSize: 12, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Text(
              _credit,
              style: TextStyle(
                fontSize: 9,
                color: MergenColors.of(context).muted,
              ),
            ),
            SizedBox(height: 8),
            _DailyQuote(clock: clock, compact: true),
            OutlinedButton(
              onPressed: () => Navigator.pushNamed(context, '/ataturk'),
              child: Text('Yaşamına göz at'),
            ),
          ],
        ),
      ),
    ),
  );
}

class AtaturkPage extends StatelessWidget {
  const AtaturkPage({super.key, this.clock});
  final DateTime Function()? clock;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Atatürk Köşesi')),
    body: SingleChildScrollView(
      padding: EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Mustafa Kemal Atatürk',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 8),
              Text(
                '1881 — 1938 · Türkiye Cumhuriyeti’nin kurucusu ve ilk cumhurbaşkanı',
                style: TextStyle(
                  color: MergenColors.of(context).gold,
                  height: 1.6,
                ),
              ),
              SizedBox(height: 24),
              _DailyQuote(clock: clock),
              SizedBox(height: 24),
              LayoutBuilder(
                builder: (context, bounds) {
                  final bio = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kısa yaşam öyküsü',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Selanik’te doğan Mustafa Kemal, askerî öğreniminin ardından çeşitli cephelerde görev yaptı. Millî Mücadele’ye önderlik etti; Cumhuriyet’in ilanıyla ilk cumhurbaşkanı seçildi. Bu köşe, yaşamındaki bazı dönüm noktalarını resmî kaynaklara dayanarak bir araya getirir.',
                        style: TextStyle(height: 1.8, fontSize: 16),
                      ),
                      TextButton(
                        onPressed: () => _open(context, _biography),
                        child: Text('Kültür ve Turizm Bakanlığı biyografisi'),
                      ),
                    ],
                  );
                  if (bounds.maxWidth >= 700) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: bio),
                        SizedBox(width: 28),
                        SizedBox(width: 260, child: _portrait(height: 340)),
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _portrait(height: 340),
                      SizedBox(height: 20),
                      bio,
                    ],
                  );
                },
              ),
              SizedBox(height: 14),
              Text(
                _credit,
                style: TextStyle(
                  fontSize: 12,
                  color: MergenColors.of(context).muted,
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => _open(context, _portraitSource),
                  child: Text('Fotoğrafın kaynağı ve kullanım bilgisi'),
                ),
              ),
              SizedBox(height: 28),
              Text(
                'Yaşamından dönüm noktaları',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 12),
              for (final item in _milestones)
                Card(
                  margin: EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          item.date,
                          style: TextStyle(
                            color: MergenColors.of(context).gold,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          item.title,
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(item.text, style: TextStyle(height: 1.7)),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton(
                            onPressed: () => _open(context, _chronology),
                            child: Text('MSB kronolojisi'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              SizedBox(height: 12),
              Text(
                'Metinler kaynakların kısa özetleridir. Doğrulanmamış sözler veya temsili tarihî fotoğraflar kullanılmaz.',
                style: TextStyle(
                  color: MergenColors.of(context).muted,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
