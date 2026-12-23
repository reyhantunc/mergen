import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/home/home_shell.dart';
import 'package:mergen_frontend/home/mixed_home.dart';
import 'package:mergen_frontend/main.dart';
import 'package:mergen_frontend/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'mixed_home_test.dart' show news;

void main() {
  testWidgets('production root ignores saved mixed preference', (t) async {
    SharedPreferences.setMockInitialValues({homePreferenceKey: true});
    await t.pumpWidget(MergenApp(api: news()));
    await t.pumpAndSettle();
    expect(find.byType(NewsHome), findsOneWidget);
    expect(find.byType(MixedHome), findsNothing);
    expect(find.textContaining('Klasik haber görünümü'), findsNothing);
    expect(find.text('Yeni ana sayfayı dene'), findsNothing);
    expect(find.text('Klasik görünüme dön'), findsNothing);
    expect(t.takeException(), isNull);
  });
  for (final route in ['/', '/klasik', '/haberler']) {
    for (final savedMixed in [true, false]) {
      testWidgets('$route stays classic with saved mixed=$savedMixed', (
        t,
      ) async {
        SharedPreferences.setMockInitialValues({
          homePreferenceKey: savedMixed,
          themePreferenceKey: true,
          'mola.keep': 'untouched',
          'mergen.corners.v1': 'untouched',
        });
        await t.pumpWidget(MergenApp(api: news(), initialRoute: route));
        await t.pumpAndSettle();
        expect(find.byType(NewsHome), findsOneWidget);
        expect(find.byType(MixedHome), findsNothing);
        expect(find.text('Yeni ana sayfayı dene'), findsNothing);
        expect(find.text('Klasik görünüme dön'), findsNothing);
        expect(find.byIcon(Icons.radar_rounded), findsWidgets);
        expect(
          Theme.of(t.element(find.byType(NewsHome))).brightness,
          Brightness.light,
        );
        await t.tap(find.text('Koyu tema'));
        await t.pumpAndSettle();
        expect(
          Theme.of(t.element(find.byType(NewsHome))).brightness,
          Brightness.dark,
        );
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool(themePreferenceKey), false);
        expect(prefs.getBool(homePreferenceKey), savedMixed);
        expect(prefs.getString('mola.keep'), 'untouched');
        expect(prefs.getString('mergen.corners.v1'), 'untouched');
        Navigator.of(t.element(find.byType(NewsHome))).pushNamed('/diziler');
        await t.pumpAndSettle();
        expect(
          Theme.of(t.element(find.byType(Scaffold).last)).brightness,
          Brightness.dark,
        );
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(MergenApp(api: news()));
        await t.pumpAndSettle();
        expect(find.byType(NewsHome), findsOneWidget);
        expect(find.text('Açık tema'), findsOneWidget);
        expect(prefs.getBool(homePreferenceKey), savedMixed);
        expect(t.takeException(), isNull);
      });
    }
  }
}
