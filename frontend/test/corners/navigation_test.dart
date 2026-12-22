import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mergen_frontend/api.dart';
import 'package:mergen_frontend/main.dart';
import 'package:mergen_frontend/history/ataturk.dart';
import 'package:mergen_frontend/sports/super_lig.dart';

import '../sports/super_lig_api_test.dart' show sample, response;

NewsApi news() => NewsApi(
  client: MockClient((r) async {
    if (r.url.path.contains('/sports/')) return response(sample());
    return http.Response.bytes(
      utf8.encode(
        r.url.path.endsWith('/categories')
            ? '[]'
            : '{"items":[],"total":0,"page":1,"pageSize":20}',
      ),
      200,
    );
  }),
);
void main() {
  testWidgets(
    'desktop exposes separate sports and Atatürk pages from the homepage',
    (t) async {
      t.view.physicalSize = const Size(1440, 1000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(MergenApp(initialMixed: false, api: news()));
      await t.pumpAndSettle();
      expect(find.byType(SuperLigCorner), findsOneWidget);
      expect(find.byType(AtaturkCorner), findsOneWidget);
      await t.ensureVisible(find.text('Tüm puan durumu ve maçlar'));
      await t.tap(find.text('Tüm puan durumu ve maçlar'));
      await t.pumpAndSettle();
      expect(find.byType(SuperLigPage), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('Yaşamına göz at'));
      await t.tap(find.text('Yaşamına göz at'));
      await t.pumpAndSettle();
      expect(find.byType(AtaturkPage), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      expect(find.text('Haber akışı'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
  testWidgets('narrow homepage corners expand without hiding the news', (
    t,
  ) async {
    t.view.physicalSize = const Size(320, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(MergenApp(initialMixed: false, api: news()));
    await t.pumpAndSettle();
    expect(find.text('Sayfa köşeleri'), findsOneWidget);
    await t.tap(find.text('Sayfa köşeleri'));
    await t.pumpAndSettle();
    expect(find.byType(AtaturkCorner), findsOneWidget);
    expect(find.byType(SuperLigCorner), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
