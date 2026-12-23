import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home/mixed_home_test.dart' show news;

void main() {
  for (final light in [false, true]) {
    testWidgets(
      'home restores radar identity in ${light ? 'light' : 'dark'} theme',
      (t) async {
        SharedPreferences.setMockInitialValues({
          'mergen.theme.light.v1': light,
        });
        t.view.physicalSize = const Size(1440, 1100);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        await t.pumpWidget(MergenApp.legacyMixedHome(api: news()));
        await t.pumpAndSettle();
        final brand = find.byKey(const ValueKey('mergen-brand'));
        expect(brand, findsOneWidget);
        expect(
          find.descendant(
            of: brand,
            matching: find.byIcon(Icons.radar_rounded),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(of: brand, matching: find.text('MERGEN')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: brand, matching: find.byType(Image)),
          findsNothing,
        );
        expect(
          t
              .getSize(
                find.descendant(
                  of: brand,
                  matching: find.byIcon(Icons.radar_rounded),
                ),
              )
              .height,
          greaterThanOrEqualTo(34),
        );
        expect(t.takeException(), isNull);
      },
    );
  }

  testWidgets('radar header stays usable at 320px with double text', (t) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(320, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: MergenApp.legacyMixedHome(api: news()),
      ),
    );
    await t.pumpAndSettle();
    final brand = find.byKey(const ValueKey('mergen-brand'));
    expect(
      find.descendant(of: brand, matching: find.byIcon(Icons.radar_rounded)),
      findsOneWidget,
    );
    expect(t.getSize(brand).width, lessThanOrEqualTo(288));
    expect(find.text('Klasik görünüme dön'), findsOneWidget);
    expect(find.text('Açık tema'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
