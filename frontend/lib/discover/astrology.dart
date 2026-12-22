import 'dart:async';

import '../theme/app_theme.dart';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'astrology_content.dart';
import 'astrology_sky.dart';
import 'artwork.dart';
import '../corners/reading_rails.dart';
import '../history/ataturk.dart';
import 'sign_profile.dart';

const _signs = [
  'Koç',
  'Boğa',
  'İkizler',
  'Yengeç',
  'Aslan',
  'Başak',
  'Terazi',
  'Akrep',
  'Yay',
  'Oğlak',
  'Kova',
  'Balık',
];
const _voices = [
  'Koç için bu küçük hikâyenin sözcüğü cesaret: boş bir sayfaya ilk çizgiyi koymak da bir başlangıç.',
  'Boğa için bu küçük hikâyenin sözcüğü doku: sıradan bir nesnenin ayrıntıları yeni bir bakışa dönüşebilir.',
  'İkizler için bu küçük hikâyenin sözcüğü merak: iki farklı fikrin yan yana durması hoş bir oyun.',
  'Yengeç için bu küçük hikâyenin sözcüğü hatıra: tanıdık bir melodinin çağrıştırdığı sahneyi hayal et.',
  'Aslan için bu küçük hikâyenin sözcüğü ifade: gösterişli olmak zorunda olmayan bir yaratıcılık molası.',
  'Başak için bu küçük hikâyenin sözcüğü ayrıntı: küçücük bir desen bile kendi başına bir dünya.',
  'Terazi için bu küçük hikâyenin sözcüğü uyum: birbirine benzemeyen iki renk aynı resimde buluşabilir.',
  'Akrep için bu küçük hikâyenin sözcüğü keşif: bir öykünün görünmeyen devamını zihninde kur.',
  'Yay için bu küçük hikâyenin sözcüğü ufuk: hiç gitmediğin bir kentin sokaklarını kâğıt üzerinde tasarla.',
  'Oğlak için bu küçük hikâyenin sözcüğü adım: küçük bir yaratıcı denemeye koca bir plan gerekmez.',
  'Kova için bu küçük hikâyenin sözcüğü farklılık: bildik bir nesneye bambaşka bir isim yakıştır.',
  'Balık için bu küçük hikâyenin sözcüğü düş: bir bulutun şeklinden minicik bir masal doğabilir.',
];

const _themes = [
  'Bugünün kurmaca teması: yavaş bakış. Her şeyi hemen adlandırmadan, bir ayrıntının yanında biraz oyalanan bir sahne düşün.',
  'Bugünün kurmaca teması: küçük keşif. Bildik bir yolun kenarında fark edilmemiş bir renk arayan bir karakter hayal et.',
  'Bugünün kurmaca teması: boş sayfa. Sonucu önemsenmeyen bir denemenin hafifliğini anlatan bir hikâyeye yer aç.',
  'Bugünün kurmaca teması: ritim. Hızlanmak yerine kendi temposunu bulan bir çizginin kâğıtta dolaştığını düşün.',
  'Bugünün kurmaca teması: oyun. Kuralları yalnızca gülümsemek için konmuş, kazananı olmayan bir oyun tasarla.',
  'Bugünün kurmaca teması: sadeleşmek. Kalabalık bir resimde tek bir nesneye odaklanan hayali bir kamera düşün.',
  'Bugünün kurmaca teması: renk değiştirmek. Aynı manzarayı başka bir paletle çizen bir ressamın yerinde ol.',
];

class AstrologyPage extends StatefulWidget {
  const AstrologyPage({super.key, this.now, this.clock});

  /// Sabit bir an verilirse cihaz saatinden bağımsız çalışır.
  final DateTime? now;

  /// Test seam for a running clock; [now] always takes precedence.
  final DateTime Function()? clock;
  @override
  State<AstrologyPage> createState() => _AstrologyPageState();
}

const _symbols = ['♈', '♉', '♊', '♋', '♌', '♍', '♎', '♏', '♐', '♑', '♒', '♓'];
const _suggestions = [
  'İstersen bir kâğıda üç rastgele çizgi çiz; onları hayali bir adaya dönüştür.',
  'İstersen etrafında aynı renkte üç nesne bul ve onlara bir sergi adı koy.',
  'İstersen bildiğin bir şarkı için yepyeni, komik bir başlık düşün.',
  'İstersen bir fincanın bakış açısından iki cümlelik bir öykü yaz.',
  'İstersen bir fotoğrafındaki küçük ayrıntıyı hayali bir kartpostala dönüştür.',
];

class _AstrologyPageState extends State<AstrologyPage>
    with WidgetsBindingObserver {
  int _selected = 0;
  ReadingPeriod _period = ReadingPeriod.daily;
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _configureClock();
  }

  void _configureClock() {
    _clockTimer?.cancel();
    _clockTimer = widget.now == null
        ? Timer.periodic(const Duration(minutes: 1), (_) => _refresh())
        : null;
  }

  void _refresh() {
    if (mounted && widget.now == null) setState(() {});
  }

  @override
  void didUpdateWidget(covariant AstrologyPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.now != widget.now) _configureClock();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final instant = widget.now ?? (widget.clock ?? DateTime.now)();
    // Cihazın yerel saat diliminden bağımsız Türkiye takvim günü.
    final day = instant.toUtc().add(Duration(hours: 3));
    final dayIndex = DateTime.utc(
      day.year,
      day.month,
      day.day,
    ).difference(DateTime.utc(1970)).inDays;
    final date =
        '${day.day.toString().padLeft(2, '0')}.${day.month.toString().padLeft(2, '0')}.${day.year}';
    final titleStyle = TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w700,
      color: MergenColors.of(context).text,
    );
    return Scaffold(
      appBar: AppBar(
        backgroundColor: MergenColors.of(context).ink,
        foregroundColor: MergenColors.of(context).text,
        title: Text('Astroloji'),
      ),
      body: SafeArea(
        child: LayoutBuilder(builder: (context, bounds) {
          final wide = ReadingRails.hasLeading(bounds.maxWidth, MediaQuery.textScalerOf(context).scale(1));
          final profile = SignProfile(
            key: const ValueKey('sign-profile'),
            index: _selected,
            sourceLink: _AstroSourceLink(label: 'Sınıflama kaynağı: Astrodienst', url: 'https://www.astro.com/info/in_signs_e.htm'),
          );
          return ReadingRails(
          leading: wide ? profile : null,
          trailing: AtaturkCorner(clock: () => instant),
          main: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: LinearGradient(
                    colors: [
                      MergenColors.of(context).toolbar,
                      MergenColors.of(context).toolbar,
                      MergenColors.of(context).panel,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(color: MergenColors.of(context).border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LocalPhoto(
                      key: ValueKey('sky-decoration'),
                      slug: 'astrology',
                      height: 156,
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(24, 8, 24, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'MERGEN • GÜNLÜK HAYAL MOLASI',
                            style: TextStyle(
                              color: MergenColors.of(context).accent,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5,
                            ),
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Gökyüzünden ilham,\nhayal gücünden bir mola.',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                            ),
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Burcunu seç; kısa hikâyenin yanında günlük, haftalık ve aylık uzun yorumları keşfet. Küçük yaratıcılık molası da yerinde.',
                            style: TextStyle(
                              color: MergenColors.of(context).muted,
                              height: 1.6,
                            ),
                          ),
                          SizedBox(height: 16),
                          Text(
                            '$date • Türkiye (UTC+3)',
                            style: TextStyle(
                              color: MergenColors.of(context).accent,
                              fontSize: 12,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Fotoğraf dekoratiftir; bugünün gökyüzü haritası değildir.',
                            style: TextStyle(
                              color: MergenColors.of(context).muted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),
              _InfoPanel(
                child: Text(
                  'Yalnızca eğlence amaçlıdır. Bilimsel bir öngörü değildir.',
                  style: TextStyle(
                    color: MergenColors.of(context).accent,
                    height: 1.6,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(height: 28),
              Text('Burcunu seç', style: titleStyle),
              SizedBox(height: 8),
              Text(
                'Doğum bilgisi istemiyoruz. Seçimin bu sayfada kalır.',
                style: TextStyle(
                  color: MergenColors.of(context).muted,
                  height: 1.6,
                ),
              ),
              SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 720
                      ? 6
                      : constraints.maxWidth >= 460
                      ? 4
                      : 2;
                  final width =
                      (constraints.maxWidth - (columns - 1) * 10) / columns;
                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (var i = 0; i < _signs.length; i++)
                        SizedBox(
                          width: width,
                          child: Semantics(
                            label: '${_signs[i]} burcunu seç',
                            onTap: () => setState(() => _selected = i),
                            button: true,
                            selected: _selected == i,
                            excludeSemantics: true,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                minimumSize: Size(44, 84),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 12,
                                ),
                                foregroundColor: _selected == i
                                    ? MergenColors.of(context).accent
                                    : MergenColors.of(context).text,
                                backgroundColor: _selected == i
                                    ? MergenColors.of(context).toolbar
                                    : MergenColors.of(context).panel,
                                side: BorderSide(
                                  color: _selected == i
                                      ? MergenColors.of(context).accent
                                      : MergenColors.of(context).border,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              onPressed: () => setState(() => _selected = i),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _symbols[i],
                                    style: TextStyle(fontSize: 26),
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    _signs[i],
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              SizedBox(height: 28),
              _InfoPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'BUGÜNÜN KISA HİKÂYESİ',
                      style: TextStyle(
                        color: MergenColors.of(context).accent,
                        fontSize: 11,
                        letterSpacing: 1.5,
                      ),
                    ),
                    SizedBox(height: 12),
                    Semantics(
                      header: true,
                      liveRegion: true,
                      child: Text(
                        '${_signs[_selected]} • günlük mola',
                        style: titleStyle,
                      ),
                    ),
                    SizedBox(height: 20),
                    Text(
                      '${_voices[_selected]}\n\n${_themes[(dayIndex + _selected) % _themes.length]}',
                      key: ValueKey('daily-comment'),
                      style: TextStyle(fontSize: 16, height: 1.8),
                    ),
                    SizedBox(height: 24),
                    Text(
                      'Küçük bir deneme',
                      style: TextStyle(
                        color: MergenColors.of(context).accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      _suggestions[(dayIndex + _selected) %
                          _suggestions.length],
                      key: ValueKey('daily-suggestion'),
                      style: TextStyle(
                        color: MergenColors.of(context).muted,
                        height: 1.7,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24),
              _InfoPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_signs[_selected]} • uzun yorum',
                      style: titleStyle,
                    ),
                    SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final period in ReadingPeriod.values)
                          ChoiceChip(
                            label: Text(
                              const [
                                'Günlük',
                                'Haftalık',
                                'Aylık',
                              ][period.index],
                            ),
                            selected: _period == period,
                            onSelected: (_) => setState(() => _period = period),
                          ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Text(
                      '${EditorialPeriod(instant, _period).label} • Türkiye (UTC+3)',
                      key: ValueKey('reading-period'),
                      style: TextStyle(
                        color: MergenColors.of(context).accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      periodEditorial(_selected, instant, _period),
                      key: ValueKey('long-reading'),
                      style: TextStyle(fontSize: 16, height: 1.8),
                    ),
                    SizedBox(height: 20),

                  ],
                ),
              ),
              SizedBox(height: 16),
              if (!wide) ...[profile, SizedBox(height: 16)],
              _SkyCalendar(instant: instant, titleStyle: titleStyle),
              SizedBox(height: 16),
              _InfoPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bu metin nasıl seçiliyor?',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Özgün, önceden yazılmış metinler: her burcun günlük, haftalık ve aylık ayrı ana yazısı vardır. Son düşünme paragrafı Türkiye takvim dönemi ve burca göre iki seçenek arasında döner; metinler tekrar eder. Hafta pazartesi başlar. Canlı astrolog hizmeti değildir. Yorumlar için astronomik hesaplama yapılmaz; ayrı kaynaklı takvim yorumlardan bağımsızdır. Geleceği veya kişiliğini ölçmez.',
                      style: TextStyle(
                        color: MergenColors.of(context).muted,
                        height: 1.7,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Reklam yok • Üyelik yok • Takvim çevrimdışı paketlidir',
                      style: TextStyle(
                        color: MergenColors.of(context).accent,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
        }),
      ),
    );
  }
}

class _SkyCalendar extends StatelessWidget {
  const _SkyCalendar({required this.instant, required this.titleStyle});
  final DateTime instant;
  final TextStyle titleStyle;
  @override
  Widget build(BuildContext context) {
    final sky = SkySnapshot.at(instant);
    final muted = TextStyle(color: MergenColors.of(context).muted, height: 1.7);
    return _InfoPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Gökyüzü takvimi', style: titleStyle),
          SizedBox(height: 8),
          Text(
            'Astronomi • Türkiye / Kuzey Yarımküre',
            style: TextStyle(
              color: MergenColors.of(context).accent,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 12),
          if (sky == null)
            Text(
              'Bu tarih için doğrulanmış takvim verisi yok. Desteklenen Türkiye takvim yılları: 2026–2028.',
              key: ValueKey('sky-unavailable'),
              style: muted,
            )
          else ...[
            Text(
              '${sky.phaseInterval} • ${sky.direction}',
              key: ValueKey('moon-interval'),
              style: TextStyle(fontWeight: FontWeight.w700, height: 1.7),
            ),
            SizedBox(height: 8),
            Text(
              'Son ana evre: ${sky.previousPhase.phaseName} • ${skyLocalTime(sky.previousPhase.instant)}\nSonraki ana evre: ${sky.nextPhase.phaseName} • ${skyLocalTime(sky.nextPhase.instant)}',
              style: muted,
            ),
            for (final event in sky.todayPhases) ...[
              SizedBox(height: 8),
              Text(
                'Bugün ${event.phaseName.toLowerCase()}: ${skyLocalTime(event.instant)} (Türkiye)',
                style: TextStyle(
                  color: MergenColors.of(context).accent,
                  fontWeight: FontWeight.w700,
                  height: 1.7,
                ),
              ),
            ],
            SizedBox(height: 12),
            Text(
              'Sıradaki yeni ay: ${skyLocalTime(sky.nextNewMoon.instant)}\nSıradaki dolunay: ${skyLocalTime(sky.nextFullMoon.instant)}',
              style: TextStyle(height: 1.7),
            ),
            SizedBox(height: 16),
            Text(
              'Astronomik mevsim: ${sky.seasonStart.seasonName}',
              key: ValueKey('astronomical-season'),
              style: TextStyle(fontWeight: FontWeight.w700, height: 1.7),
            ),
            SizedBox(height: 8),
            Text(
              'Başlangıç: ${sky.seasonStart.seasonalEventName} • ${skyLocalTime(sky.seasonStart.instant)}\nSıradaki: ${sky.nextSeason.seasonalEventName} • ${skyLocalTime(sky.nextSeason.instant)}',
              style: muted,
            ),
          ],
          SizedBox(height: 16),
          Text(
            'Saatler Türkiye UTC+3. Ay evreleri arasındaki gerçek olay aralığı gösterilir; aydınlanma yüzdesi, ara evre geçiş saati veya kişisel etki hesaplanmaz. Mevsim ekinoks/gündönümü anında değişir; 1 Aralık otomatik olarak kış sayılmaz.',
            style: muted,
          ),
          SizedBox(height: 12),
          Text(
            'Kaynak: US Naval Observatory (USNO), API 4.0.1. Paket kapsamı 2026–2028; sınırlar için 2025 ve 2029 kayıtları da saklanır. Alınma: ${skyLocalTime(DateTime.parse(skyRetrievedUtc))} Türkiye ($skyRetrievedUtc UTC). Canlı ölçüm veya anlık servis değildir.',
            key: ValueKey('sky-provenance'),
            style: muted,
          ),
          SizedBox(height: 8),
          Text(
            'Kaynak zaman temeli: Ay için Evrensel Zaman (UT), mevsimler için UTC (tz=0, dst=false). Dakika çözünürlüğünde yerel gösterim; saniye altı UT–UTC dönüşümü yapılmaz.',
            style: muted,
          ),
          _AstroSourceLink(
            label: 'USNO kaynak ve yöntem',
            url: skyDocumentationUrl,
          ),
          _AstroSourceLink(
            label:
                'USNO Ay evreleri • ${turkeyDay(instant).year.clamp(2026, 2028)}',
            url:
                'https://aa.usno.navy.mil/api/moon/phases/year?year=${turkeyDay(instant).year.clamp(2026, 2028)}',
          ),
          _AstroSourceLink(
            label:
                'USNO mevsimler • ${turkeyDay(instant).year.clamp(2026, 2028)}',
            url:
                'https://aa.usno.navy.mil/api/seasons?year=${turkeyDay(instant).year.clamp(2026, 2028)}&tz=0&dst=false',
          ),
        ],
      ),
    );
  }
}

class _AstroSourceLink extends StatelessWidget {
  const _AstroSourceLink({required this.label, required this.url});
  final String label, url;
  @override
  Widget build(BuildContext context) => TextButton(
    style: TextButton.styleFrom(
      minimumSize: Size(44, 48),
      padding: EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      alignment: Alignment.centerLeft,
    ),
    onPressed: () async {
      var opened = false;
      try {
        opened = await launchUrl(Uri.parse(url), webOnlyWindowName: '_blank');
      } catch (_) {
        opened = false;
      }
      if (!opened && context.mounted) {
        showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Kaynak bağlantısı'),
            content: SelectableText(url),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Kapat'),
              ),
            ],
          ),
        );
      }
    },
    child: Text('$label ↗', softWrap: true),
  );
}

class _InfoPanel extends StatelessWidget {
  const _InfoPanel({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: MergenColors.of(context).panel,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: MergenColors.of(context).border),
    ),
    child: child,
  );
}
