import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mergen_frontend/api.dart';
import 'package:mergen_frontend/main.dart';
import 'package:mergen_frontend/recommendations/recommendations.dart';

import 'article_translation_test.dart' show english;

NewsApi api() => NewsApi(
  client: MockClient(
    (r) async => http.Response.bytes(
      utf8.encode(
        r.url.path.endsWith('categories')
            ? '[]'
            : jsonEncode({'items': [], 'total': 0, 'page': 1, 'pageSize': 20}),
      ),
      200,
    ),
  ),
);
void main() {
  for (final entry in [
    ('/diziler', SeriesPage),
    ('/filmler', FilmsPage),
    ('/kitaplar', BooksPage),
  ]) {
    testWidgets('registered direct route ${entry.$1} opens real catalogue', (
      t,
    ) async {
      await t.pumpWidget(
        MergenApp.legacyMixedHome(api: api(), initialRoute: entry.$1),
      );
      await t.pumpAndSettle();
      expect(find.byType(entry.$2), findsOneWidget);
      expect(t.takeException(), isNull);
    });
    for (final mixed in [true, false]) {
      testWidgets('home mixed=$mixed opens real ${entry.$1} and returns', (
        t,
      ) async {
        t.view.physicalSize = const Size(1440, 1200);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        await t.pumpWidget(
          MergenApp.legacyMixedHome(api: api(), initialMixed: mixed),
        );
        await t.pumpAndSettle();
        final link = find.byKey(ValueKey('recommendation-${entry.$1}'));
        await t.ensureVisible(link);
        await t.tap(link);
        await t.pumpAndSettle();
        expect(find.byType(entry.$2), findsOneWidget);
        Navigator.of(t.element(find.byType(entry.$2))).pop();
        await t.pumpAndSettle();
        expect(find.byType(entry.$2), findsNothing);
        expect(t.takeException(), isNull);
      });
    }
  }
  testWidgets('mixed home English headlines retain Turkish and original', (
    t,
  ) async {
    final a = english();
    final client = MockClient(
      (r) async => http.Response.bytes(
        utf8.encode(
          r.url.path.endsWith('categories')
              ? '[]'
              : jsonEncode({
                  'items': [a],
                  'total': 1,
                  'page': 1,
                  'pageSize': 3,
                }),
        ),
        200,
      ),
    );
    await t.pumpWidget(MergenApp.legacyMixedHome(api: NewsApi(client: client)));
    await t.pumpAndSettle();
    expect(
      find.text((a['translation'] as Map)['title'] as String),
      findsOneWidget,
    );
    expect(find.text(a['title'] as String), findsOneWidget);
    expect(t.takeException(), isNull);
  });
  testWidgets(
    'classic article card includes both real languages and opens detail',
    (t) async {
      final a = Article.fromJson(english());
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: ArticleCard(article: a)),
          ),
          onGenerateRoute: (s) => MaterialPageRoute<void>(
            builder: (_) => Scaffold(body: Text('detail ${s.name}')),
          ),
        ),
      );
      expect(find.text(a.translatedTitle!), findsOneWidget);
      expect(find.text(a.title), findsOneWidget);
      expect(find.text(a.translatedSummary!), findsOneWidget);
      expect(find.text(a.summary), findsOneWidget);
      await t.tap(find.text(a.translatedTitle!));
      await t.pumpAndSettle();
      expect(find.text('detail /haber/${a.id}'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
}
