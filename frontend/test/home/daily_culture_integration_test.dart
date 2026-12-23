import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/main.dart';
import 'package:mergen_frontend/history/ataturk.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'mixed_home_test.dart' show news;

void main() {
  for (final mixed in [true, false]) {
    for (final light in [true, false]) {
      testWidgets(
        'both daily culture sections are present in ${mixed ? 'mixed' : 'classic'} ${light ? 'light' : 'dark'} home',
        (t) async {
          SharedPreferences.setMockInitialValues({
            'mergen.theme.light.v1': light,
          });
          t.view.physicalSize = const Size(1440, 1100);
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.resetPhysicalSize);
          addTearDown(t.view.resetDevicePixelRatio);
          await t.pumpWidget(
            MergenApp.legacyMixedHome(api: news(), initialMixed: mixed),
          );
          await t.pumpAndSettle();
          expect(find.text('Türk Büyüklerinden Günün Sözü'), findsOneWidget);
          expect(find.text('Günün Türk Mitolojik Karakteri'), findsOneWidget);
          expect(find.byType(AtaturkCorner), findsOneWidget);
          expect(t.takeException(), isNull);
        },
      );
    }
  }
}
