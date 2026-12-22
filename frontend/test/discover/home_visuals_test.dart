import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mergen_frontend/api.dart';
import 'package:mergen_frontend/main.dart';
import 'package:mergen_frontend/discover/artwork.dart';
import 'package:mergen_frontend/discover/discovery_panel.dart';

import '../api_test.dart' show fictionalArticle;

void main() {
  testWidgets(
    'article cards without source images have no generic artwork and preserve metadata',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ArticleCard(article: Article.fromJson(fictionalArticle)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CategoryArtwork), findsNothing);
      expect(find.byType(Image), findsNothing);
      expect(find.text('Temsili fotoğraf'), findsNothing);
      expect(find.text(fictionalArticle['title'] as String), findsOneWidget);
      expect(
        find.text(fictionalArticle['sourceName'] as String),
        findsOneWidget,
      );
      expect(find.text('Kaynağa git'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'homepage keeps all visual entertainment entrances available when news API fails',
    (tester) async {
      await tester.pumpWidget(
        MergenApp(
          initialMixed: false,
          api: NewsApi(
            client: MockClient(
              (_) async => http.Response.bytes(utf8.encode('{}'), 503),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(DiscoveryPanel), findsOneWidget);
      expect(find.text('Mergen Mola'), findsOneWidget);
      expect(find.text('Eğlencelik Testler'), findsOneWidget);
      expect(find.text('Astroloji'), findsOneWidget);
      expect(find.text('Haberler yüklenemedi'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
