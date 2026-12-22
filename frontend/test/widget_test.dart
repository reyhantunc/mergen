import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mergen_frontend/api.dart';
import 'package:mergen_frontend/main.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import 'api_test.dart' show fictionalArticle, pageBody;

class RecordingLauncher extends UrlLauncherPlatform {
  @override
  Null get linkDelegate => null;
  String? launched;
  LaunchOptions? options;
  bool succeeds = true;
  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launched = url;
    this.options = options;
    return succeeds;
  }
}

http.Response jsonResponse(String body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(body), status);
const categoriesBody =
    '[{"slug":"gundem","name":"Gündem"},{"slug":"siber-guvenlik","name":"Siber Güvenlik"}]';
Future<void> desktop(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1440, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('uses bundled system font rather than runtime Google Fonts', (
    tester,
  ) async {
    await desktop(tester);
    await tester.pumpWidget(
      MergenApp(
        initialMixed: false,
        api: NewsApi(
          client: MockClient(
            (request) async => jsonResponse(
              request.url.path.endsWith('categories')
                  ? categoriesBody
                  : pageBody(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(NewsHome)))
          .textTheme
          .bodyMedium!
          .fontFamily,
      'MergenSans',
    );
  });
  testWidgets('320px layout uses category bar without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MergenApp(
        initialMixed: false,
        api: NewsApi(
          client: MockClient(
            (request) async => jsonResponse(
              request.url.path.endsWith('categories')
                  ? categoriesBody
                  : pageBody(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ChoiceChip), findsNWidgets(3));
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Gündem'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Gündem'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Gündem'))
          .selected,
      true,
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets('pending request has accessible Turkish loading status', (
    tester,
  ) async {
    await desktop(tester);
    final pending = Completer<http.Response>();
    await tester.pumpWidget(
      MergenApp(
        initialMixed: false,
        api: NewsApi(
          client: MockClient((request) async {
            if (request.url.path.endsWith('categories')) {
              return jsonResponse(categoriesBody);
            }
            return pending.future;
          }),
        ),
      ),
    );
    await tester.pump();
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is CircularProgressIndicator &&
            widget.semanticsLabel == 'Haberler yükleniyor',
      ),
      findsOneWidget,
    );
    expect(find.text('Haberler yükleniyor…'), findsOneWidget);
    pending.complete(jsonResponse(pageBody()));
    await tester.pumpAndSettle();
    expect(find.text('Haberler yükleniyor…'), findsNothing);
  });
  testWidgets(
    'failed or unsafe source URL shows feedback instead of launching',
    (tester) async {
      await desktop(tester);
      final original = UrlLauncherPlatform.instance;
      final launcher = RecordingLauncher()..succeeds = false;
      UrlLauncherPlatform.instance = launcher;
      addTearDown(() => UrlLauncherPlatform.instance = original);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ArticleCard(article: Article.fromJson(fictionalArticle)),
          ),
        ),
      );
      await tester.tap(find.text('Kaynağa git'));
      await tester.pump();
      expect(
        find.text('Kaynak açılamadı. Tarayıcı izinlerinizi kontrol edin.'),
        findsOneWidget,
      );
      launcher.launched = null;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ArticleCard(
              article: Article.fromJson({
                ...fictionalArticle,
                'url': 'javascript:alert(1)',
              }),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Kaynağa git'));
      await tester.pump();
      expect(launcher.launched, isNull);
    },
  );
  testWidgets('source link launches real article URL in a new browser tab', (
    tester,
  ) async {
    await desktop(tester);
    final original = UrlLauncherPlatform.instance;
    final launcher = RecordingLauncher();
    UrlLauncherPlatform.instance = launcher;
    addTearDown(() => UrlLauncherPlatform.instance = original);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ArticleCard(article: Article.fromJson(fictionalArticle)),
        ),
      ),
    );
    await tester.tap(find.text('Kaynağa git'));
    await tester.pumpAndSettle();
    expect(launcher.launched, 'https://example.com/fictional');
    expect(launcher.options!.webOnlyWindowName, '_blank');
  });
  testWidgets(
    'pagination respects server total and resets on category change',
    (tester) async {
      await desktop(tester);
      final requests = <Uri>[];
      await tester.pumpWidget(
        MergenApp(
          initialMixed: false,
          api: NewsApi(
            client: MockClient((request) async {
              if (request.url.path.endsWith('categories')) {
                return jsonResponse(categoriesBody);
              }
              if (request.url.path.contains('/sports/')) {
                return jsonResponse('{}', 503);
              }
              requests.add(request.url);
              return jsonResponse(
                pageBody(
                  page: int.parse(request.url.queryParameters['page']!),
                  total: 21,
                ),
              );
            }),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Sayfa 1 / 2'), findsOneWidget);
      expect(
        tester
            .widget<OutlinedButton>(
              find.widgetWithText(OutlinedButton, 'Önceki'),
            )
            .onPressed,
        isNull,
      );
      await tester.ensureVisible(find.text('Sonraki'));
      await tester.tap(find.text('Sonraki'));
      await tester.pumpAndSettle();
      expect(requests.last.queryParameters['page'], '2');
      expect(find.text('Sayfa 2 / 2'), findsOneWidget);
      expect(
        tester
            .widget<OutlinedButton>(
              find.widgetWithText(OutlinedButton, 'Sonraki'),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(find.text('Gündem'));
      await tester.pumpAndSettle();
      expect(requests.last.queryParameters['page'], '1');
    },
  );
  testWidgets('empty result explains that no matching news exists', (
    tester,
  ) async {
    await desktop(tester);
    await tester.pumpWidget(
      MergenApp(
        initialMixed: false,
        api: NewsApi(
          client: MockClient(
            (request) async => jsonResponse(
              request.url.path.endsWith('categories')
                  ? categoriesBody
                  : pageBody(empty: true, total: 0),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Henüz haber bulunamadı'), findsOneWidget);
    expect(find.text('0 haber'), findsOneWidget);
    expect(find.byType(ArticleCard), findsNothing);
  });
  testWidgets('HTTP failure shows Turkish error and retry recovers', (
    tester,
  ) async {
    await desktop(tester);
    var fail = true;
    await tester.pumpWidget(
      MergenApp(
        initialMixed: false,
        api: NewsApi(
          client: MockClient((request) async {
            if (request.url.path.endsWith('categories')) {
              return jsonResponse(categoriesBody);
            }
            return fail ? jsonResponse('{}', 503) : jsonResponse(pageBody());
          }),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Haberler yüklenemedi'), findsOneWidget);
    expect(find.text('Kurgusal test haberi'), findsNothing);
    fail = false;
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Tekrar dene'));
    await tester.tap(find.widgetWithText(FilledButton, 'Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('Kurgusal test haberi'), findsOneWidget);
    expect(find.text('Haberler yüklenemedi'), findsNothing);
  });
  testWidgets(
    'category selection, submitted search and reload request filtered news',
    (tester) async {
      await desktop(tester);
      final requests = <Uri>[];
      await tester.pumpWidget(
        MergenApp(
          initialMixed: false,
          api: NewsApi(
            client: MockClient((request) async {
              if (request.url.path.endsWith('categories')) {
                return jsonResponse(categoriesBody);
              }
              if (request.url.path.contains('/sports/')) {
                return jsonResponse('{}', 503);
              }
              requests.add(request.url);
              return jsonResponse(pageBody());
            }),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gündem'));
      await tester.pumpAndSettle();
      expect(requests.last.queryParameters['category'], 'gundem');
      await tester.enterText(find.byType(TextField), 'güvenlik & ağ');
      expect(requests.length, 2); // typing alone does not issue requests
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(requests.last.queryParameters['q'], 'güvenlik & ağ');
      expect(requests.last.queryParameters['page'], '1');
      await tester.tap(find.byTooltip('Yenile'));
      await tester.pumpAndSettle();
      expect(requests.length, 4);
      await tester.tap(find.text('Tüm haberler'));
      await tester.pumpAndSettle();
      expect(requests.last.queryParameters.containsKey('category'), false);
    },
  );
  testWidgets('shows Turkish desktop shell and sourced API article', (
    tester,
  ) async {
    await desktop(tester);
    await tester.pumpWidget(
      MergenApp(
        initialMixed: false,
        api: NewsApi(
          client: MockClient(
            (request) async => jsonResponse(
              request.url.path.endsWith('categories')
                  ? categoriesBody
                  : pageBody(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('MERGEN'), findsOneWidget);
    expect(find.text('Haber akışı'), findsOneWidget);
    expect(find.text('Gündem'), findsOneWidget);
    expect(find.text(fictionalArticle['title'] as String), findsOneWidget);
    expect(find.text(fictionalArticle['summary'] as String), findsOneWidget);
    expect(find.text('Kurgusal Kaynak'), findsOneWidget);
    expect(find.text('CVE-2026-0001'), findsOneWidget);
    expect(find.text('Kaynağa git'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
