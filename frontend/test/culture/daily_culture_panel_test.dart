import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';
import 'package:mergen_frontend/culture/daily_culture.dart';
import 'package:mergen_frontend/culture/daily_culture_panel.dart';

class CultureLauncher extends UrlLauncherPlatform {
  @override
  Null get linkDelegate => null;
  String? opened;
  bool success = true;
  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    opened = url;
    return success;
  }
}

Widget app(
  Widget panel, {
  Brightness brightness = Brightness.light,
  double scale = 1,
}) => MaterialApp(
  theme: ThemeData(brightness: brightness),
  home: MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(scale)),
    child: Scaffold(body: SingleChildScrollView(child: panel)),
  ),
);

void main() {
  testWidgets(
    'both real daily sections render with exact visible source URLs',
    (tester) async {
      final now = DateTime.utc(2026, 12, 8);
      await tester.pumpWidget(app(DailyCulturePanel(clock: () => now)));
      expect(find.text('Türk Büyüklerinden Günün Sözü'), findsOneWidget);
      expect(find.text('Günün Türk Mitolojik Karakteri'), findsOneWidget);
      expect(find.text(cultureQuoteFor(now).author), findsOneWidget);
      expect(find.text('“${cultureQuoteFor(now).quote}”'), findsOneWidget);
      expect(find.text(cultureMythFor(now).name), findsOneWidget);
      expect(find.text(cultureQuoteFor(now).source.url), findsOneWidget);
      expect(find.text(cultureMythFor(now).source.url), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'both sources launch original exact URLs and failed launch is visible',
    (tester) async {
      final launcher = CultureLauncher();
      final previous = UrlLauncherPlatform.instance;
      UrlLauncherPlatform.instance = launcher;
      addTearDown(() => UrlLauncherPlatform.instance = previous);
      final now = DateTime.utc(2026, 12, 8);
      await tester.pumpWidget(app(DailyCulturePanel(clock: () => now)));
      for (final url in [
        cultureQuoteFor(now).source.url,
        cultureMythFor(now).source.url,
      ]) {
        final link = find.text(url);
        await tester.ensureVisible(link);
        await tester.tap(link);
        await tester.pump();
        expect(launcher.opened, url);
      }
      launcher.success = false;
      await tester.tap(find.text(cultureMythFor(now).source.url));
      await tester.pump();
      expect(
        find.text('Kaynak açılamadı. Bağlantıyı yeniden deneyin.'),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'open panel changes at Turkey midnight without waiting a minute',
    (tester) async {
      var now = DateTime.utc(2026, 12, 8, 20, 59, 59);
      await tester.pumpWidget(app(DailyCulturePanel(clock: () => now)));
      final old = cultureQuoteFor(now);
      now = now.add(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(cultureQuoteFor(now).author), findsOneWidget);
      expect(find.text(old.author), findsNothing);
      expect(find.text(cultureMythFor(now).name), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(days: 2));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('resume refreshes immediately after suspended multi-day tab', (
    tester,
  ) async {
    var now = DateTime.utc(2026, 12, 8);
    await tester.pumpWidget(app(DailyCulturePanel(clock: () => now)));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    now = now.add(const Duration(days: 3));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.text(cultureQuoteFor(now).author), findsOneWidget);
    expect(find.text(cultureMythFor(now).name), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('changing injected clock refreshes an existing keyed panel', (
    tester,
  ) async {
    final before = DateTime.utc(2026, 12, 8);
    final after = before.add(const Duration(days: 1));
    await tester.pumpWidget(
      app(DailyCulturePanel(key: const ValueKey('panel'), clock: () => before)),
    );
    await tester.pumpWidget(
      app(DailyCulturePanel(key: const ValueKey('panel'), clock: () => after)),
    );
    expect(find.text(cultureQuoteFor(after).author), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  for (final brightness in Brightness.values) {
    for (final width in [280.0, 390.0, 1100.0]) {
      testWidgets(
        '$brightness $width px 2x text: all seven days no overflow or truncation',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(width, 1000);
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          for (var day = 1; day <= 7; day++) {
            final now = DateTime.utc(2026, 12, day);
            await tester.pumpWidget(
              app(
                DailyCulturePanel(key: ValueKey(day), clock: () => now),
                brightness: brightness,
                scale: 2,
              ),
            );
            expect(tester.takeException(), isNull, reason: 'day $day');
            expect(find.text(cultureQuoteFor(now).author), findsOneWidget);
            expect(find.text(cultureMythFor(now).caveat), findsOneWidget);
            for (final text in tester.widgetList<Text>(find.byType(Text))) {
              expect(text.maxLines, isNull);
              expect(text.overflow, isNot(TextOverflow.ellipsis));
            }
          }
          await tester.pumpWidget(const SizedBox());
        },
      );
    }
  }
}
