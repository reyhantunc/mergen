import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mergen_frontend/api.dart';
import 'package:mergen_frontend/article_detail.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import 'article_translation_test.dart' show english;
import 'widget_test.dart' show RecordingLauncher, desktop;

void main() {
  late RecordingLauncher launcher;
  setUp(() {
    launcher = RecordingLauncher();
    final previous = UrlLauncherPlatform.instance;
    UrlLauncherPlatform.instance = launcher;
    addTearDown(() => UrlLauncherPlatform.instance = previous);
  });

  for (final status in ['pending', 'error', 'failed', 'unavailable']) {
    testWidgets('$status stays inside Mergen without a translation redirect', (
      t,
    ) async {
      await desktop(t);
      await t.pumpWidget(
        MaterialApp(
          home: ArticleDetailPage(
            article: Article.fromJson(english(status: status)),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Google Translate ile aç'), findsNothing);
      expect(find.textContaining('yeni sekmede açılır'), findsNothing);
      expect(find.text('English source summary.'), findsOneWidget);
      expect(find.text('Türkçe kaynak özeti.'), findsNothing);
      expect(find.text('Türkçe · Otomatik çeviri'), findsOneWidget);
      expect(launcher.launched, isNull);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets(
    'completed API translation appears beside original without leaving the article',
    (t) async {
      await desktop(t);
      final pending = Article.fromJson(english(status: 'pending'));
      final requests = <Uri>[];
      final client = MockClient((request) async {
        requests.add(request.url);
        return http.Response(
          jsonEncode(english()),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });
      addTearDown(client.close);
      await t.pumpWidget(
        MaterialApp(
          home: ArticleDetailLoader(
            api: NewsApi(client: client),
            id: pending.id,
            initialArticle: pending,
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(requests, isEmpty);
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();
      expect(requests.single.path, '/api/articles/${pending.id}');
      expect(find.text('Türkçe kaynak özeti.'), findsOneWidget);
      expect(find.text('English source summary.'), findsOneWidget);
      expect(
        t.getTopLeft(find.text('Türkçe kaynak özeti.')).dx,
        lessThan(t.getTopLeft(find.text('English source summary.')).dx),
      );
      expect(find.text('Haber özeti'), findsOneWidget);
      expect(find.text('Google Translate ile aç'), findsNothing);
      expect(launcher.launched, isNull);
      await t.pump(const Duration(minutes: 2));
      expect(requests, hasLength(1));
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'only the explicit original-source button still opens the source',
    (t) async {
      final original = Article.fromJson(english());
      await t.pumpWidget(
        MaterialApp(home: ArticleDetailPage(article: original)),
      );
      await t.pumpAndSettle();
      expect(launcher.launched, isNull);
      await t.ensureVisible(find.text('Kaynağa git'));
      await t.tap(find.text('Kaynağa git'));
      await t.pumpAndSettle();
      expect(launcher.launched, original.url.toString());
      expect(find.text('Türkçe kaynak özeti.'), findsOneWidget);
    },
  );
}
