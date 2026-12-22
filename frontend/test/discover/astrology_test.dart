import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/discover/astrology.dart';
import 'package:mergen_frontend/theme/app_theme.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class AstrologySourceLauncher extends UrlLauncherPlatform {
  @override
  Null get linkDelegate => null;
  bool succeeds = false;
  String? launched;
  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launched = url;
    return succeeds;
  }
}

const signs = [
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

const originalVoices = [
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
const originalThemes = [
  'Bugünün kurmaca teması: yavaş bakış. Her şeyi hemen adlandırmadan, bir ayrıntının yanında biraz oyalanan bir sahne düşün.',
  'Bugünün kurmaca teması: küçük keşif. Bildik bir yolun kenarında fark edilmemiş bir renk arayan bir karakter hayal et.',
  'Bugünün kurmaca teması: boş sayfa. Sonucu önemsenmeyen bir denemenin hafifliğini anlatan bir hikâyeye yer aç.',
  'Bugünün kurmaca teması: ritim. Hızlanmak yerine kendi temposunu bulan bir çizginin kâğıtta dolaştığını düşün.',
  'Bugünün kurmaca teması: oyun. Kuralları yalnızca gülümsemek için konmuş, kazananı olmayan bir oyun tasarla.',
  'Bugünün kurmaca teması: sadeleşmek. Kalabalık bir resimde tek bir nesneye odaklanan hayali bir kamera düşün.',
  'Bugünün kurmaca teması: renk değiştirmek. Aynı manzarayı başka bir paletle çizen bir ressamın yerinde ol.',
];
const originalSuggestions = [
  'İstersen bir kâğıda üç rastgele çizgi çiz; onları hayali bir adaya dönüştür.',
  'İstersen etrafında aynı renkte üç nesne bul ve onlara bir sergi adı koy.',
  'İstersen bildiğin bir şarkı için yepyeni, komik bir başlık düşün.',
  'İstersen bir fincanın bakış açısından iki cümlelik bir öykü yaz.',
  'İstersen bir fotoğrafındaki küçük ayrıntıyı hayali bir kartpostala dönüştür.',
];

String reading(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const ValueKey('daily-comment'))).data!;

void main() {
  testWidgets('Bölüm başlıkları sıra numarası olmadan gösterilir', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: AstrologyPage(now: DateTime.utc(2026, 12, 8))),
    );
    expect(find.text('Burcunu seç'), findsOneWidget);
    expect(find.text('BUGÜNÜN KISA HİKÂYESİ'), findsOneWidget);
    expect(find.text('Koç • uzun yorum'), findsOneWidget);
    expect(find.text('Gökyüzü takvimi'), findsOneWidget);
    expect(find.byWidgetPredicate((widget) => widget is Text &&
        RegExp(r'^0[1-4] / ').hasMatch(widget.data ?? '')), findsNothing);
  });
  for (final brightness in Brightness.values) {
    for (final width in [320.0, 1280.0]) {
      testWidgets(
        '${brightness.name} ${width.toInt()}px 2x: 12 burç × 3 dönem taşmadan seçilebilir',
        (tester) async {
          tester.view.physicalSize = Size(width, 800);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          await tester.pumpWidget(
            MaterialApp(
              theme: mergenTheme(brightness),
              home: MediaQuery(
                data: MediaQueryData(
                  size: Size(width, 800),
                  textScaler: const TextScaler.linear(2),
                ),
                child: AstrologyPage(now: DateTime.utc(2026, 12, 7)),
              ),
            ),
          );
          expect(find.byKey(const ValueKey('sky-decoration')), findsOneWidget);
          for (final sign in signs) {
            final button = find.widgetWithText(OutlinedButton, sign);
            await tester.ensureVisible(button);
            await tester.tap(button);
            await tester.pump();
            expect(find.text('$sign • günlük mola'), findsOneWidget);
            final short = reading(tester);
            for (final period in ['Günlük', 'Haftalık', 'Aylık']) {
              final chip = find.widgetWithText(ChoiceChip, period);
              await tester.ensureVisible(chip);
              await tester.tap(chip);
              await tester.pump();
              expect(tester.widget<ChoiceChip>(chip).selected, true);
              expect(
                find.byKey(const ValueKey('long-reading')),
                findsOneWidget,
              );
              expect(reading(tester), short);
              expect(tester.takeException(), isNull, reason: '$sign / $period');
            }
          }
          final source = find.widgetWithText(
            TextButton,
            'USNO kaynak ve yöntem ↗',
          );
          await tester.ensureVisible(source);
          expect(source.hitTestable(), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
  testWidgets(
    'Desteklenmeyen tarihte takvim tahmin edilmez, yorumlar kullanılabilir',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: AstrologyPage(now: DateTime.utc(2030))),
      );
      expect(find.byKey(const ValueKey('sky-unavailable')), findsOneWidget);
      expect(find.byKey(const ValueKey('moon-interval')), findsNothing);
      expect(find.byKey(const ValueKey('long-reading')), findsOneWidget);
    },
  );
  testWidgets('Aylık dönem açık sayfada Türkiye yeni yılında güncellenir', (
    tester,
  ) async {
    var clock = DateTime.utc(2026, 12, 31, 20, 59, 59);
    await tester.pumpWidget(
      MaterialApp(home: AstrologyPage(clock: () => clock)),
    );
    final chip = find.widgetWithText(ChoiceChip, 'Aylık');
    await tester.ensureVisible(chip);
    await tester.tap(chip);
    await tester.pump();
    expect(
      find.text('01.12.2026 – 31.12.2026 • Türkiye (UTC+3)'),
      findsOneWidget,
    );
    clock = DateTime.utc(2026, 12, 31, 21);
    await tester.pump(const Duration(minutes: 1));
    expect(
      find.text('01.01.2027 – 31.01.2027 • Türkiye (UTC+3)'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('Kaynak açılamazsa görünür ve kopyalanabilir bağlantı sunulur', (
    tester,
  ) async {
    final launcher = AstrologySourceLauncher();
    final previous = UrlLauncherPlatform.instance;
    UrlLauncherPlatform.instance = launcher;
    addTearDown(() => UrlLauncherPlatform.instance = previous);
    await tester.pumpWidget(
      MaterialApp(home: AstrologyPage(now: DateTime.utc(2026, 12, 7))),
    );
    final source = find.widgetWithText(TextButton, 'USNO kaynak ve yöntem ↗');
    await tester.ensureVisible(source);
    await tester.tap(source);
    await tester.pumpAndSettle();
    expect(launcher.launched, 'https://aa.usno.navy.mil/data/api');
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(
      find.widgetWithText(SelectableText, 'https://aa.usno.navy.mil/data/api'),
      findsOneWidget,
    );
    await tester.tap(find.text('Kapat'));
    await tester.pumpAndSettle();
  });
  testWidgets('Açık sayfa dakika kontrolünde Türkiye günü ve haftayı yeniler', (
    tester,
  ) async {
    var clock = DateTime.utc(2026, 12, 6, 20, 59, 59);
    await tester.pumpWidget(
      MaterialApp(home: AstrologyPage(clock: () => clock)),
    );
    final shortBefore = reading(tester);
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Haftalık'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Haftalık'));
    await tester.pump();
    expect(
      find.text('30.11.2026 – 06.12.2026 • Türkiye (UTC+3)'),
      findsOneWidget,
    );
    clock = DateTime.utc(2026, 12, 6, 21);
    await tester.pump(const Duration(minutes: 1));
    expect(
      find.text('07.12.2026 – 13.12.2026 • Türkiye (UTC+3)'),
      findsOneWidget,
    );
    expect(reading(tester), isNot(shortBefore));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(minutes: 2));
    expect(tester.takeException(), isNull);
  });
  testWidgets('Resume olay anındaki Ay aralığını yeniler; sabit now değişmez', (
    tester,
  ) async {
    var clock = DateTime.utc(2026, 12, 9, 0, 51);
    await tester.pumpWidget(
      MaterialApp(home: AstrologyPage(clock: () => clock)),
    );
    expect(find.textContaining('Son dördün → Yeni ay'), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    clock = DateTime.utc(2026, 12, 9, 0, 52);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.textContaining('Yeni ay → İlk dördün'), findsOneWidget);
    await tester.pumpWidget(
      MaterialApp(
        home: AstrologyPage(
          now: DateTime.utc(2026, 12, 7),
          clock: () => throw StateError('fixed now must win'),
        ),
      ),
    );
    await tester.pump(const Duration(minutes: 2));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.textContaining('Son dördün → Yeni ay'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets(
    'Gökyüzü takvimi yorumdan ayrı kaynaklı gerçek aralığı gösterir',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: AstrologyPage(now: DateTime.utc(2026, 12, 7, 12))),
      );
      expect(find.text('Gökyüzü takvimi'), findsOneWidget);
      expect(find.textContaining('Son dördün → Yeni ay'), findsOneWidget);
      expect(find.textContaining('Küçülen Ay'), findsOneWidget);
      expect(find.textContaining('Sonbahar'), findsWidgets);
      expect(find.textContaining('21.12.2026 23:50'), findsWidgets);
      expect(find.textContaining('USNO'), findsWidgets);
      expect(find.textContaining('2026–2028'), findsWidgets);
      expect(find.textContaining('Bugün dolunay'), findsNothing);
    },
  );
  testWidgets('Haftalık ve aylık kapsam Türkiye sınırlarıyla değişir', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: AstrologyPage(now: DateTime.utc(2026, 12, 31, 21))),
    );
    final daily = tester
        .widget<Text>(find.byKey(const ValueKey('long-reading')))
        .data;
    final weekly = find.widgetWithText(ChoiceChip, 'Haftalık');
    expect(weekly, findsOneWidget);
    await tester.ensureVisible(weekly);
    await tester.tap(weekly);
    await tester.pump();
    expect(
      find.text('28.12.2026 – 03.01.2027 • Türkiye (UTC+3)'),
      findsOneWidget,
    );
    final weekText = tester
        .widget<Text>(find.byKey(const ValueKey('long-reading')))
        .data!;
    expect(weekText, isNot(daily));
    expect(weekText.split(RegExp(r'\s+')).length, greaterThanOrEqualTo(150));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Aylık'));
    await tester.pump();
    expect(
      find.text('01.01.2027 – 31.01.2027 • Türkiye (UTC+3)'),
      findsOneWidget,
    );
    final monthText = tester
        .widget<Text>(find.byKey(const ValueKey('long-reading')))
        .data!;
    expect(monthText, isNot(weekText));
    expect(monthText.split(RegExp(r'\s+')).length, greaterThanOrEqualTo(180));
  });
  testWidgets('Seçilen burç için kısa metne ek uzun günlük yorum var', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: AstrologyPage(now: DateTime.utc(2026, 12, 7))),
    );
    expect(find.byKey(const ValueKey('daily-comment')), findsOneWidget);
    final long = find.byKey(const ValueKey('long-reading'));
    expect(long, findsOneWidget);
    expect(
      tester.widget<Text>(long).data!.split(RegExp(r'\s+')).length,
      greaterThanOrEqualTo(120),
    );
    expect(find.textContaining('sembolik'), findsWidgets);
  });
  testWidgets(
    'Ekran okuyucu burç seçimini etkinleştirir ve seçili durumunu alır',
    (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(const MaterialApp(home: AstrologyPage()));
        await tester.ensureVisible(find.widgetWithText(OutlinedButton, 'Boğa'));
        final node = tester.getSemantics(
          find.bySemanticsLabel('Boğa burcunu seç'),
        );
        expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
        tester.binding.renderViews.single.owner!.semanticsOwner!.performAction(
          node.id,
          SemanticsAction.tap,
        );
        await tester.pump();
        expect(find.text('Boğa • günlük mola'), findsOneWidget);
        expect(
          tester
              .getSemantics(find.bySemanticsLabel('Boğa burcunu seç'))
              .getSemanticsData()
              .flagsCollection
              .isSelected,
          Tristate.isTrue,
        );
      } finally {
        handle.dispose();
      }
    },
  );
  testWidgets(
    '320px sayfa kayar; açıklama, öneri, dekor ve 44px seçimler görünür',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.4)),
            child: AstrologyPage(now: DateTime.utc(2026, 10, 28)),
          ),
        ),
      );
      expect(
        find.text('Yalnızca eğlence amaçlıdır. Bilimsel bir öngörü değildir.'),
        findsOneWidget,
      );
      expect(find.textContaining('Özgün, önceden yazılmış'), findsOneWidget);
      expect(
        find.textContaining('astronomik hesaplama yapılmaz'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('sky-decoration')), findsOneWidget);
      for (final sign in signs) {
        final button = find.widgetWithText(OutlinedButton, sign);
        await tester.ensureVisible(button);
        expect(tester.getSize(button).height, greaterThanOrEqualTo(44));
      }
      await tester.tap(find.widgetWithText(OutlinedButton, 'Balık'));
      await tester.pump();
      expect(find.bySemanticsLabel('Balık burcunu seç'), findsOneWidget);
      final suggestion = find.byKey(const ValueKey('daily-suggestion'));
      await tester.ensureVisible(suggestion);
      expect(suggestion.hitTestable(), findsOneWidget);
      expect(find.text('Balık • günlük mola'), findsOneWidget);
      expect(tester.takeException(), isNull);
      semantics.dispose();
    },
  );
  testWidgets(
    'Günlük metin aynı gün ve burç için sabit; Türkiye gece yarısında yenilenir',
    (tester) async {
      Future<String> sample(DateTime instant) async {
        await tester.pumpWidget(MaterialApp(home: AstrologyPage(now: instant)));
        return reading(tester);
      }

      final before = await sample(DateTime.utc(2026, 10, 28, 20, 59, 59));
      expect(await sample(DateTime.utc(2026, 10, 28, 0)), before);
      expect(await sample(DateTime.utc(2026, 10, 28, 21)), isNot(before));
      expect(
        await sample(DateTime.parse('2026-10-29T00:00:00+03:00')),
        await sample(DateTime.utc(2026, 10, 28, 21)),
      );
      final combinations = <String>{};
      for (var day = 0; day < 7; day++) {
        await sample(DateTime.utc(2026, 10, 28 + day, 12));
        for (final sign in signs) {
          await tester.ensureVisible(find.widgetWithText(OutlinedButton, sign));
          await tester.tap(find.widgetWithText(OutlinedButton, sign));
          await tester.pump();
          combinations.add(reading(tester));
          final index = signs.indexOf(sign);
          final dayIndex = DateTime.utc(
            2026,
            10,
            28 + day,
          ).difference(DateTime.utc(1970)).inDays;
          expect(
            reading(tester),
            '${originalVoices[index]}\n\n${originalThemes[(dayIndex + index) % originalThemes.length]}',
          );
          expect(
            tester
                .widget<Text>(find.byKey(const ValueKey('daily-suggestion')))
                .data,
            originalSuggestions[(dayIndex + index) %
                originalSuggestions.length],
          );
        }
      }
      expect(combinations.length, 84);
    },
  );
  testWidgets('Burç seçimi günlük metni değiştirir ve okurken korunur', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AstrologyPage()));
    final first = reading(tester);
    await tester.ensureVisible(find.widgetWithText(OutlinedButton, 'Boğa'));
    await tester.tap(find.widgetWithText(OutlinedButton, 'Boğa'));
    await tester.pump();
    expect(reading(tester), isNot(first));
    expect(find.text('Boğa • günlük mola'), findsOneWidget);
    await tester.pump();
    expect(find.text('Boğa • günlük mola'), findsOneWidget);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Koç'));
    await tester.pump();
    expect(reading(tester), first);
  });
  testWidgets('12 Türkçe burç erişilebilir seçim düğmesi olarak sunulur', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AstrologyPage()));
    for (final sign in signs) {
      expect(find.widgetWithText(OutlinedButton, sign), findsOneWidget);
    }
    expect(find.byType(Scaffold), findsOneWidget);
  });
}
