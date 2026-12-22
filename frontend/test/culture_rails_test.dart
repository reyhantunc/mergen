import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/discover/astrology.dart';

void main() {
  testWidgets('selected sign facts and colors occupy the left rail', (t) async {
    t.view.physicalSize = const Size(1440, 1100);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(MaterialApp(home: AstrologyPage(now: DateTime.utc(2026, 12, 7, 12))));
    await t.pumpAndSettle();
    final profile = find.byKey(const ValueKey('sign-profile'));
    expect(profile, findsOneWidget);
    expect(t.getTopLeft(profile).dx, lessThan(t.getTopLeft(find.byKey(const ValueKey('long-reading'))).dx));
    await t.tap(find.bySemanticsLabel('Balık burcunu seç'));
    await t.pumpAndSettle();
    expect(find.descendant(of: profile, matching: find.textContaining('Ametist')), findsOneWidget);
    expect(find.descendant(of: profile, matching: find.text('Renkler')), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('wide astrology puts Ataturk in the right reading rail', (
    t,
  ) async {
    t.view.physicalSize = const Size(1440, 1100);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      MaterialApp(home: AstrologyPage(now: DateTime.utc(2026, 12, 7, 12))),
    );
    await t.pumpAndSettle();
    expect(find.text('Atatürk Köşesi'), findsOneWidget);
    expect(
      t.getTopLeft(find.text('Atatürk Köşesi')).dx,
      greaterThan(t.getTopLeft(find.byKey(const ValueKey('long-reading'))).dx),
    );
    expect(t.takeException(), isNull);
  });
}
