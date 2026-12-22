import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mergen_frontend/api.dart';
import 'package:mergen_frontend/main.dart';
import 'package:mergen_frontend/discover/quizzes.dart';
import 'package:mergen_frontend/discover/quiz_catalog.dart';
import 'package:mergen_frontend/discover/astrology.dart';

NewsApi fakeNews() => NewsApi(
  client: MockClient(
    (r) async => http.Response.bytes(
      utf8.encode(
        r.url.path.endsWith('categories')
            ? '[]'
            : '{"items":[],"total":0,"page":1,"pageSize":20}',
      ),
      200,
    ),
  ),
);

void main() {
  for (final destination in [
    ('/testler', QuizzesPage),
    ('/astroloji', AstrologyPage),
  ]) {
    testWidgets(
      'homepage opens the real ${destination.$1} page and returns to news',
      (tester) async {
        await tester.pumpWidget(
          MergenApp(initialMixed: false, api: fakeNews()),
        );
        await tester.pumpAndSettle();
        final link = find.byKey(ValueKey('discovery-${destination.$1}'));
        await tester.ensureVisible(link);
        await tester.tap(link);
        await tester.pumpAndSettle();
        expect(find.byType(destination.$2), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text('Haber akışı'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'desktop quiz gallery shows more than one illustrated quiz per row',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const MaterialApp(home: QuizzesPage()));
      await tester.pumpAndSettle();
      expect(find.byType(Card), findsNWidgets(quizCatalog.length));
      final first = tester.getTopLeft(find.byType(Card).at(0));
      final second = tester.getTopLeft(find.byType(Card).at(1));
      expect(second.dy, closeTo(first.dy, 1));
      expect(second.dx, greaterThan(first.dx));
      expect(tester.takeException(), isNull);
    },
  );
}
