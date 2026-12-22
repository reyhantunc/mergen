import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/discover/discovery_panel.dart';

void main() {
  for (final destination in <String, String>{
    'Mergen Mola': '/mola',
    'Eğlencelik Testler': '/testler',
    'Astroloji': '/astroloji',
  }.entries) {
    testWidgets(
      'visual discovery opens ${destination.value} and returns without losing the hub',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: const Scaffold(
              body: SingleChildScrollView(child: DiscoveryPanel()),
            ),
            routes: {
              destination.value: (_) => Scaffold(
                appBar: AppBar(),
                body: Text('Opened ${destination.value}'),
              ),
            },
          ),
        );
        await tester.pumpAndSettle();
        final link = find.text(destination.key);
        expect(link, findsOneWidget);
        await tester.ensureVisible(link);
        await tester.tap(link);
        await tester.pumpAndSettle();
        expect(find.text('Opened ${destination.value}'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text(destination.key), findsOneWidget);
      },
    );
  }
  testWidgets(
    'all discovery destinations stay on one row beside the desktop corners',
    (tester) async {
      tester.view.physicalSize = const Size(650, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: DiscoveryPanel())),
        ),
      );
      await tester.pumpAndSettle();
      final first = tester.getTopLeft(
        find.byKey(const ValueKey('discovery-/mola')),
      );
      final last = tester.getTopLeft(
        find.byKey(const ValueKey('discovery-/astroloji')),
      );
      expect(last.dy, first.dy);
      expect(last.dx, greaterThan(first.dx));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'discovery includes real local images and remains usable at 320px',
    (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: DiscoveryPanel())),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Image), findsNWidgets(3));
      await tester.ensureVisible(find.text('Astroloji'));
      expect(tester.takeException(), isNull);
    },
  );
}
