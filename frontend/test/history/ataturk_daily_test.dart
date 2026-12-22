import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/history/ataturk.dart';
import 'package:mergen_frontend/history/ataturk_quotes.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class QuoteLauncher extends UrlLauncherPlatform {
  @override
  Null get linkDelegate => null;
  String? launched;
  bool succeeds = true;
  bool throws = false;
  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launched = url;
    if (throws) throw Exception('unavailable');
    return succeeds;
  }
}

void main() {
  testWidgets(
    'failed source launches show feedback without replacing the verified quote',
    (tester) async {
      final previous = UrlLauncherPlatform.instance;
      final launcher = QuoteLauncher();
      UrlLauncherPlatform.instance = launcher;
      addTearDown(() => UrlLauncherPlatform.instance = previous);
      final now = DateTime.utc(2026, 12, 3);
      for (final throws in [false, true]) {
        launcher.succeeds = false;
        launcher.throws = throws;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: AtaturkCorner(clock: () => now)),
          ),
        );
        final q = ataturkQuoteFor(now);
        final source = find.widgetWithText(
          TextButton,
          'Kaynak: ${q.sourceTitle}',
        );
        await tester.ensureVisible(source);
        await tester.tap(source);
        await tester.pumpAndSettle();
        expect(find.text('Kaynak bağlantısı açılamadı.'), findsOneWidget);
        expect(find.text('“${q.quote}”'), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    },
  );

  testWidgets(
    'all daily quotes remain readable on a 320px full page at double text size',
    (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (var day = 0; day < ataturkQuotes.length; day++) {
        final now = DateTime.utc(2026, 12, 3 + day);
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(2)),
              child: child!,
            ),
            home: AtaturkPage(key: ValueKey(day), clock: () => now),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        final source = find.widgetWithText(
          TextButton,
          'Kaynak: ${ataturkQuoteFor(now).sourceTitle}',
        );
        await tester.ensureVisible(source);
        expect(source.hitTestable(), findsOneWidget);
        expect(find.text(ataturkQuoteFor(now).context), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    },
  );
  testWidgets(
    'returning to an open tab refreshes a quotation after suspended timers',
    (tester) async {
      var now = DateTime.utc(2026, 12, 3, 20, 59, 30);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AtaturkCorner(clock: () => now)),
        ),
      );
      final before = ataturkQuoteFor(now);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      now = now.add(const Duration(minutes: 1));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(find.text('“${ataturkQuoteFor(now).quote}”'), findsOneWidget);
      expect(find.text('“${before.quote}”'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
  testWidgets(
    'all daily quotes fit a narrow corner with large text without clipping',
    (tester) async {
      tester.view.physicalSize = const Size(280, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (var day = 0; day < ataturkQuotes.length; day++) {
        final now = DateTime.utc(2026, 12, 3 + day);
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(2)),
              child: child!,
            ),
            home: Scaffold(
              body: AtaturkCorner(key: ValueKey(day), clock: () => now),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        final source = find.widgetWithText(
          TextButton,
          'Kaynak: ${ataturkQuoteFor(now).sourceTitle}',
        );
        await tester.ensureVisible(source);
        expect(source.hitTestable(), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    },
  );
  testWidgets(
    'both open surfaces change after Turkey midnight and dispose their timer',
    (tester) async {
      var now = DateTime.utc(2026, 12, 3, 20, 59, 30);
      for (final fullPage in [false, true]) {
        now = DateTime.utc(2026, 12, 3, 20, 59, 30);
        final before = ataturkQuoteFor(now);
        final surface = fullPage
            ? AtaturkPage(clock: () => now)
            : AtaturkCorner(clock: () => now);
        await tester.pumpWidget(
          MaterialApp(
            home: fullPage
                ? surface
                : Scaffold(body: SingleChildScrollView(child: surface)),
          ),
        );
        expect(find.text('“${before.quote}”'), findsOneWidget);
        now = now.add(const Duration(minutes: 1));
        await tester.pump(const Duration(minutes: 1));
        expect(find.text('“${ataturkQuoteFor(now).quote}”'), findsOneWidget);
        expect(find.text('“${before.quote}”'), findsNothing);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(minutes: 2));
        expect(tester.takeException(), isNull);
      }
    },
  );
  testWidgets('each quotation citation opens its actual official source', (
    tester,
  ) async {
    final previous = UrlLauncherPlatform.instance;
    final launcher = QuoteLauncher();
    UrlLauncherPlatform.instance = launcher;
    addTearDown(() => UrlLauncherPlatform.instance = previous);
    final now = DateTime.utc(2026, 12, 3);
    for (final surface in [
      AtaturkCorner(clock: () => now),
      AtaturkPage(clock: () => now),
    ]) {
      launcher.launched = null;
      await tester.pumpWidget(
        MaterialApp(
          home: surface is AtaturkPage
              ? surface
              : Scaffold(body: SingleChildScrollView(child: surface)),
        ),
      );
      final q = ataturkQuoteFor(now);
      final source = find.widgetWithText(
        TextButton,
        'Kaynak: ${q.sourceTitle}',
      );
      await tester.ensureVisible(source);
      await tester.tap(source);
      await tester.pumpAndSettle();
      expect(launcher.launched, q.sourceUrl);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
  testWidgets(
    'corner and full page show the same sourced quote from the injected clock',
    (tester) async {
      final now = DateTime.utc(2026, 12, 3, 20, 59);
      final q = ataturkQuoteFor(now);
      for (final surface in [
        AtaturkCorner(clock: () => now),
        AtaturkPage(clock: () => now),
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            home: surface is AtaturkPage
                ? surface
                : Scaffold(body: SingleChildScrollView(child: surface)),
          ),
        );
        expect(find.text('“${q.quote}”'), findsOneWidget);
        expect(
          find.text(q.context),
          surface is AtaturkPage ? findsOneWidget : findsNothing,
        );
        expect(
          find.widgetWithText(TextButton, 'Kaynak: ${q.sourceTitle}'),
          findsOneWidget,
        );
        await tester.pumpWidget(const SizedBox.shrink());
      }
    },
  );
  testWidgets('both Atatürk surfaces expose a daily quotation heading', (
    tester,
  ) async {
    for (final surface in [const AtaturkCorner(), const AtaturkPage()]) {
      await tester.pumpWidget(
        MaterialApp(
          home: surface is AtaturkPage
              ? surface
              : Scaffold(body: SingleChildScrollView(child: surface)),
        ),
      );
      expect(find.text('Günün Atatürk Sözü'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
}
