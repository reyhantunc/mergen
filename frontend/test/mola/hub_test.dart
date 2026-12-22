import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mergen_frontend/mola/hub.dart';
import 'package:mergen_frontend/mola/preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('hide restore and keep choices are explicit and reversible', (
    tester,
  ) async {
    final store = MolaPreferences(await SharedPreferences.getInstance());
    await tester.pumpWidget(
      MaterialApp(
        home: MolaHub(
          preferences: store,
          entries: [
            MolaEntry(
              id: 'test',
              title: 'Deneme oyunu',
              description: 'Test',
              icon: Icons.games,
              builder: (_) => const Text('Test'),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('hide-test')));
    await tester.pumpAndSettle();
    expect(find.text('Deneme oyunu'), findsNothing);
    expect(store.hidden, contains('test'));
    await tester.tap(find.text('Gizlenenleri göster'));
    await tester.pumpAndSettle();
    expect(find.text('Deneme oyunu'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('keep-test')));
    await tester.pumpAndSettle();
    expect(store.hidden, isEmpty);
    expect(store.kept, contains('test'));
  });
  testWidgets('catalog opens a playable game and returns to the hub', (
    tester,
  ) async {
    final store = MolaPreferences(await SharedPreferences.getInstance());
    await tester.pumpWidget(
      MaterialApp(
        home: MolaHub(
          preferences: store,
          entries: [
            MolaEntry(
              id: 'test',
              title: 'Deneme oyunu',
              description: 'Yalnızca test fikstürü',
              icon: Icons.games,
              builder: (_) => const Text('Oyun açıldı'),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Deneme oyunu'), findsOneWidget);
    await tester.tap(find.text('Oyna'));
    await tester.pumpAndSettle();
    expect(find.text('Oyun açıldı'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Mergen Mola'), findsOneWidget);
  });
}
