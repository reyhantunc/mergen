import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mergen_frontend/sports/super_lig.dart';
import 'package:mergen_frontend/sports/super_lig_api.dart';

import 'super_lig_api_test.dart' show sample, response;

Widget host(Widget child, {bool narrow = false}) => MaterialApp(
  theme: ThemeData.dark(),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: TextScaler.linear(narrow ? 1.4 : 1)),
    child: child!,
  ),
  routes: {'/super-lig': (_) => const Scaffold(body: Text('Lig sayfası'))},
  home: Scaffold(body: child),
);
void main() {
  testWidgets('full page shows every team and changes the requested week', (
    t,
  ) async {
    final weeks = <String?>[];
    final api = SuperLigApi(
      client: MockClient((r) async {
        final week = r.url.queryParameters['week'];
        weeks.add(week);
        final value = sample();
        if (week != null) value['roundLabel'] = '$week. Hafta';
        return response(value);
      }),
    );
    await t.pumpWidget(MaterialApp(home: SuperLigPage(api: api)));
    await t.pumpAndSettle();
    expect(find.byType(DataTable), findsOneWidget);
    expect(t.getSize(find.byType(DataTable)).height, lessThan(800));
    expect(find.text('Uzun Sponsorlu Türkçe Takım 8'), findsOneWidget);
    await t.ensureVisible(find.text('Sonraki hafta'));
    await t.tap(find.text('Sonraki hafta'));
    await t.pumpAndSettle();
    expect(weeks, [null, '10']);
    expect(find.text('10. Hafta maçları'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
  testWidgets('full page supports 320px and enlarged text without overflow', (
    t,
  ) async {
    t.view.physicalSize = const Size(320, 700);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      MaterialApp(
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(1.4)),
          child: child!,
        ),
        home: SuperLigPage(
          api: SuperLigApi(
            client: MockClient((_) async => response(sample(stale: true))),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byType(DataTable), findsOneWidget);
    await t.ensureVisible(find.text('Saat bekleniyor'));
    expect(t.takeException(), isNull);
  });
  testWidgets(
    'full page reports source failure and retries without demo data',
    (t) async {
      var calls = 0;
      final api = SuperLigApi(
        client: MockClient(
          (_) async => ++calls == 1
              ? http.Response('unavailable', 503)
              : response(sample()),
        ),
      );
      await t.pumpWidget(MaterialApp(home: SuperLigPage(api: api)));
      await t.pumpAndSettle();
      expect(find.text('Süper Lig verileri alınamadı.'), findsOneWidget);
      await t.tap(find.text('Tekrar dene'));
      await t.pumpAndSettle();
      expect(find.byType(DataTable), findsOneWidget);
    },
  );
  testWidgets(
    'corner loads, preserves first five, shows total and opens page',
    (t) async {
      final gate = Completer<http.Response>();
      final api = SuperLigApi(client: MockClient((_) => gate.future));
      await t.pumpWidget(
        host(SingleChildScrollView(child: SuperLigCorner(api: api))),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      gate.complete(response(sample(stale: true)));
      await t.pumpAndSettle();
      expect(find.text('Uzun Sponsorlu Türkçe Takım 5'), findsOneWidget);
      expect(find.text('Uzun Sponsorlu Türkçe Takım 6'), findsNothing);
      expect(find.text('İlk 5 / 8 takım'), findsOneWidget);
      expect(
        find.text('Önbellek • güncelliğini yitirmiş olabilir'),
        findsOneWidget,
      );
      expect(find.textContaining('28.10.2026 15:00'), findsOneWidget);
      expect(find.text('Tarih/saat açıklanmadı'), findsOneWidget);
      expect(find.text('– : –'), findsNWidgets(2));
      await t.ensureVisible(find.text('Tüm puan durumu ve maçlar'));
      await t.tap(find.text('Tüm puan durumu ve maçlar'));
      await t.pumpAndSettle();
      expect(find.text('Lig sayfası'), findsOneWidget);
    },
  );
}
