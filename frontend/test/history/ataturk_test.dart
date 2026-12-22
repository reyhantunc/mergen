import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/history/ataturk.dart';

void main() {
  testWidgets(
    'homepage history corner shows its real portrait and daily quote within 600px',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 280,
              // Daily content must not make this size regression date-dependent.
              child: AtaturkCorner(clock: () => DateTime.utc(2026, 12, 3, 12)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Image), findsOneWidget);
      expect(find.text('Günün Atatürk Sözü'), findsOneWidget);
      expect(tester.getSize(find.byType(AtaturkCorner)).height, lessThan(600));
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'biography exposes eight sourced milestones and archival photo attribution',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AtaturkPage()));
      await tester.pumpAndSettle();
      for (final date in [
        '1881',
        '19 Mayıs 1919',
        '23 Nisan 1920',
        '29 Ekim 1923',
        '3 Mart 1924',
        '1 Kasım 1928',
        '5 Aralık 1934',
        '10 Kasım 1938',
      ]) {
        expect(find.text(date), findsOneWidget);
      }
      expect(find.textContaining('SKS News'), findsWidgets);
      expect(find.textContaining('Public domain'), findsWidgets);
      expect(find.byType(Image), findsOneWidget);
      expect(find.text('MSB kronolojisi'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('history page remains scrollable at 320px and enlarged text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(1.4)),
          child: child!,
        ),
        home: const AtaturkPage(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('10 Kasım 1938'));
    expect(find.text('10 Kasım 1938').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Atatürk corner opens its separate named page', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: const Scaffold(
          body: SizedBox(width: 280, child: AtaturkCorner()),
        ),
        routes: {'/ataturk': (_) => const AtaturkPage()},
      ),
    );
    expect(find.text('Atatürk Köşesi'), findsOneWidget);
    await tester.ensureVisible(find.text('Yaşamına göz at'));
    await tester.tap(find.text('Yaşamına göz at'));
    await tester.pumpAndSettle();
    expect(find.byType(AtaturkPage), findsOneWidget);
    expect(find.text('Kısa yaşam öyküsü'), findsOneWidget);
  });
}
