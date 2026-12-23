import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mergen_frontend/api.dart';
import 'package:mergen_frontend/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/discover/recommendation_links.dart';
import 'package:mergen_frontend/theme/app_theme.dart';

void main() {
  for (final mixed in [true, false]) {
    testWidgets('real home exposes separate series and books sections mixed=$mixed', (tester) async {
      final api = NewsApi(client: MockClient((request) async => http.Response.bytes(utf8.encode(request.url.path.endsWith('categories') ? '[]' : '{"items":[],"total":0,"page":1,"pageSize":20}'), 200)));
      await tester.pumpWidget(MergenApp.legacyMixedHome(api: api, initialMixed: mixed));
      await tester.pumpAndSettle();
      expect(find.byType(RecommendationLinks), findsOneWidget);
      expect(find.byKey(const ValueKey('recommendation-/diziler')), findsOneWidget);
      expect(find.byKey(const ValueKey('recommendation-/kitaplar')), findsOneWidget);
      expect(find.byKey(const ValueKey('recommendation-/filmler')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  for (final brightness in Brightness.values) {
    testWidgets('recommendation destinations remain separate and reachable $brightness', (tester) async {
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(MaterialApp(
        theme: mergenTheme(brightness),
        home: const Scaffold(body: SingleChildScrollView(child: RecommendationLinks())),
        routes: {
          '/diziler': (_) => const Scaffold(body: Text('Dizi sayfası açıldı')),
          '/filmler': (_) => const Scaffold(body: Text('Film sayfası açıldı')),
          '/kitaplar': (_) => const Scaffold(body: Text('Kitap sayfası açıldı')),
        },
      ));
      await tester.pumpAndSettle();
      for (final item in [('diziler', 'Dizi sayfası açıldı'), ('filmler', 'Film sayfası açıldı'), ('kitaplar', 'Kitap sayfası açıldı')]) {
        final link = find.byKey(ValueKey('recommendation-/${item.$1}'));
        await tester.ensureVisible(link);
        await tester.tap(link);
        await tester.pumpAndSettle();
        expect(find.text(item.$2), findsOneWidget);
        Navigator.of(tester.element(find.text(item.$2))).pop();
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
    });
  }
}
