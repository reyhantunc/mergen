import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mergen_frontend/api.dart';
import 'package:mergen_frontend/mola/headline_game.dart';

void main() {
  testWidgets('optional timed headline round expires and disposes its timer', (
    tester,
  ) async {
    final api = NewsApi(
      client: MockClient(
        (request) async => http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'items': [
                {
                  'id': '22222222-2222-2222-2222-222222222222',
                  'title': 'Yeni yazılım sürümü bugün duyuruldu',
                  'summary': 'Test',
                  'url': 'https://example.com/test',
                  'sourceName': 'Test',
                  'categorySlug': 'teknoloji',
                  'categoryName': 'Teknoloji',
                  'publishedAt': '2026-10-28T12:00:00Z',
                  'ingestedAt': '2026-10-28T12:00:00Z',
                  'cveId': null,
                },
              ],
              'total': 1,
              'page': 1,
              'pageSize': 100,
            }),
          ),
          200,
        ),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HeadlineGame(
            api: api,
            roundDuration: const Duration(seconds: 1),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('headline-timed')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(
      find.text('Süre doldu. Yeni bir tur başlatabilirsin.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
  testWidgets('headline game uses real API contract and can be solved', (
    tester,
  ) async {
    const title = 'Yeni yazılım sürümü bugün duyuruldu';
    final api = NewsApi(
      client: MockClient((request) async {
        expect(request.url.queryParameters['category'], 'teknoloji');
        return http.Response(
          jsonEncode({
            'items': [
              {
                'id': '11111111-1111-1111-1111-111111111111',
                'title': title,
                'summary': 'Test fikstürü',
                'url': 'https://example.com/test',
                'sourceName': 'Test Yayını',
                'categorySlug': 'teknoloji',
                'categoryName': 'Teknoloji',
                'publishedAt': '2026-10-28T12:00:00Z',
                'ingestedAt': '2026-10-28T12:00:00Z',
                'cveId': null,
              },
            ],
            'total': 1,
            'page': 1,
            'pageSize': 100,
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );
    final contract = await api.articles(category: 'teknoloji', pageSize: 100);
    expect(contract.items.single.sourceName, 'Test Yayını');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: HeadlineGame(api: api)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Kaynak: Test Yayını'), findsOneWidget);
    final words = title.split(' ');
    for (var i = 0; i < words.length; i++) {
      await tester.tap(find.byKey(ValueKey('headline-bank-$i')));
      await tester.pump();
    }
    await tester.tap(find.text('Kontrol et'));
    await tester.pumpAndSettle();
    expect(find.text('Manşet tamamlandı!'), findsOneWidget);
    expect(find.text(title), findsOneWidget);
    expect(find.text('Haberi oku'), findsOneWidget);
  });
}
