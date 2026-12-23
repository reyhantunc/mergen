import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:mergen_frontend/article_detail.dart';
import 'package:mergen_frontend/article_image.dart';
import 'package:mergen_frontend/theme/app_theme.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';
import 'package:mergen_frontend/api.dart';
import 'package:mergen_frontend/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_test.dart' show fictionalArticle, pageBody;
import 'widget_test.dart'
    show jsonResponse, categoriesBody, desktop, RecordingLauncher;
import 'sports/super_lig_api_test.dart' show sample, response;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  for (final category in ['gundem', 'spor']) {
    testWidgets('mixed $category headline opens internal summary', (t) async {
      await desktop(t);
      final api = NewsApi(
        client: MockClient((r) async {
          if (r.url.path.contains('super-lig')) return response(sample());
          final slug = r.url.queryParameters['category'] ?? 'gundem';
          return jsonResponse(
            jsonEncode({
              'items': [
                {
                  ...fictionalArticle,
                  'categorySlug': slug,
                  'title': 'Başlık $slug',
                },
              ],
              'total': 1,
              'page': 1,
              'pageSize': 3,
            }),
          );
        }),
      );
      await t.pumpWidget(MergenApp.legacyMixedHome(api: api));
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('Başlık $category'));
      await t.tap(find.text('Başlık $category'));
      await t.pumpAndSettle();
      expect(find.text('Haber özeti'), findsOneWidget);
      expect(find.text('Başlık $category'), findsOneWidget);
      await t.tap(find.byTooltip('Geri'));
      await t.pumpAndSettle();
      expect(find.text('Klasik görünüme dön'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
  testWidgets(
    'cached pending headline refreshes translation on the real route',
    (t) async {
      await desktop(t);
      final pendingArticle = {
        ...fictionalArticle,
        'originalLanguage': 'en',
        'translation': {'status': 'pending'},
      };
      var detailCalls = 0;
      final api = NewsApi(
        client: MockClient((r) async {
          if (r.url.path.endsWith('/${fictionalArticle['id']}')) {
            detailCalls++;
            return jsonResponse(
              jsonEncode({
                ...pendingArticle,
                'translation': {
                  'status': 'ready',
                  'title': 'Çevrilmiş başlık',
                  'summary': 'Çevrilmiş özet',
                },
              }),
            );
          }
          if (r.url.path.endsWith('categories')) {
            return jsonResponse(categoriesBody);
          }
          if (r.url.path.contains('super-lig')) return response(sample());
          return jsonResponse(
            jsonEncode({
              'items': [pendingArticle],
              'total': 1,
              'page': 1,
              'pageSize': 20,
            }),
          );
        }),
      );
      await t.pumpWidget(MergenApp(api: api));
      await t.pumpAndSettle();
      await t.ensureVisible(find.text(fictionalArticle['title'] as String));
      await t.tap(find.text(fictionalArticle['title'] as String));
      await t.pumpAndSettle();
      expect(find.text(fictionalArticle['summary'] as String), findsOneWidget);
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();
      expect(find.text('Çevrilmiş başlık'), findsOneWidget);
      expect(find.text(fictionalArticle['title'] as String), findsOneWidget);
      expect(detailCalls, 1);
      await t.pump(const Duration(minutes: 2));
      expect(detailCalls, 1);
    },
  );

  testWidgets(
    'pending refresh missing response preserves readable cached original',
    (t) async {
      final article = Article.fromJson({
        ...fictionalArticle,
        'originalLanguage': 'en',
        'translation': {'status': 'pending'},
      });
      var calls = 0;
      final api = NewsApi(
        client: MockClient((r) async {
          calls++;
          return jsonResponse('', 404);
        }),
      );
      await t.pumpWidget(
        MaterialApp(
          home: ArticleDetailLoader(
            api: api,
            id: article.id,
            initialArticle: article,
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();
      expect(find.text(article.title), findsOneWidget);
      expect(find.text(article.summary), findsOneWidget);
      expect(find.text('Kaynağa git'), findsOneWidget);
      await t.pump(const Duration(minutes: 2));
      expect(calls, 1);
      await t.pumpWidget(const SizedBox());
    },
  );

  testWidgets('pending detail stops after twelve automatic refreshes', (
    t,
  ) async {
    final pending = {
      ...fictionalArticle,
      'originalLanguage': 'en',
      'translation': {'status': 'pending'},
    };
    final article = Article.fromJson(pending);
    var calls = 0;
    final api = NewsApi(
      client: MockClient((r) async {
        calls++;
        return jsonResponse(jsonEncode(pending));
      }),
    );
    await t.pumpWidget(
      MaterialApp(
        home: ArticleDetailLoader(
          api: api,
          id: article.id,
          initialArticle: article,
        ),
      ),
    );
    await t.pumpAndSettle();
    for (var i = 0; i < 15; i++) {
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();
    }
    expect(calls, 12);
    expect(find.text(article.title), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('deep pending route refreshes after its initial load', (t) async {
    final id = fictionalArticle['id'] as String;
    var calls = 0;
    final api = NewsApi(
      client: MockClient((r) async {
        if (r.url.path.endsWith('/$id')) {
          calls++;
          return jsonResponse(
            jsonEncode({
              ...fictionalArticle,
              'originalLanguage': 'en',
              'translation': calls == 1
                  ? {'status': 'pending'}
                  : {'status': 'ready', 'title': 'Yeni çeviri'},
            }),
          );
        }
        if (r.url.path.contains('super-lig')) return response(sample());
        return jsonResponse(pageBody());
      }),
    );
    await t.pumpWidget(MergenApp(api: api, initialRoute: '/haber/$id'));
    await t.pumpAndSettle();
    expect(calls, 1);
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
    expect(find.text('Yeni çeviri'), findsOneWidget);
    expect(calls, 2);
  });

  testWidgets(
    'pending refreshes do not overlap and dispose ignores in-flight completion',
    (t) async {
      final article = Article.fromJson({
        ...fictionalArticle,
        'originalLanguage': 'en',
        'translation': {'status': 'pending'},
      });
      final pending = Completer<http.Response>();
      var calls = 0;
      final api = NewsApi(
        client: MockClient((r) async {
          calls++;
          return pending.future;
        }),
      );
      await t.pumpWidget(
        MaterialApp(
          home: ArticleDetailLoader(
            api: api,
            id: article.id,
            initialArticle: article,
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.pump(const Duration(seconds: 5));
      await t.pump(const Duration(seconds: 10));
      expect(calls, 1);
      expect(find.text(article.summary), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      pending.complete(
        jsonResponse(
          jsonEncode({
            ...fictionalArticle,
            'originalLanguage': 'en',
            'translation': {'status': 'pending'},
          }),
        ),
      );
      await t.pump();
      await t.pump(const Duration(minutes: 2));
      expect(calls, 1);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('dispose cancels a scheduled pending refresh', (t) async {
    final article = Article.fromJson({
      ...fictionalArticle,
      'originalLanguage': 'en',
      'translation': {'status': 'pending'},
    });
    var calls = 0;
    final api = NewsApi(
      client: MockClient((r) async {
        calls++;
        return jsonResponse('', 503);
      }),
    );
    await t.pumpWidget(
      MaterialApp(
        home: ArticleDetailLoader(
          api: api,
          id: article.id,
          initialArticle: article,
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 2));
    expect(calls, 0);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'failed pending refresh keeps the original without further requests',
    (t) async {
      final article = Article.fromJson({
        ...fictionalArticle,
        'originalLanguage': 'en',
        'translation': {'status': 'pending'},
      });
      var calls = 0;
      final api = NewsApi(
        client: MockClient((r) async {
          calls++;
          return jsonResponse('', 503);
        }),
      );
      await t.pumpWidget(
        MaterialApp(
          home: ArticleDetailLoader(
            api: api,
            id: article.id,
            initialArticle: article,
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();
      expect(find.text(article.title), findsOneWidget);
      expect(find.text(article.summary), findsOneWidget);
      expect(find.text('Kaynağa git'), findsOneWidget);
      await t.pump(const Duration(minutes: 2));
      expect(calls, 1);
      expect(t.takeException(), isNull);
    },
  );

  for (final status in ['ready', 'failed', 'unavailable']) {
    testWidgets('detail does not poll terminal translation status $status', (
      t,
    ) async {
      final article = Article.fromJson({
        ...fictionalArticle,
        'originalLanguage': 'en',
        'translation': {'status': status},
      });
      var calls = 0;
      final api = NewsApi(
        client: MockClient((r) async {
          calls++;
          return jsonResponse('', 503);
        }),
      );
      await t.pumpWidget(
        MaterialApp(
          home: ArticleDetailLoader(
            api: api,
            id: article.id,
            initialArticle: article,
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.pump(const Duration(minutes: 2));
      expect(calls, 0);
    });
  }

  testWidgets('deep article route fetches exact ID and renders metadata', (
    t,
  ) async {
    final id = fictionalArticle['id'] as String;
    final gets = <String>[];
    final api = NewsApi(
      client: MockClient((r) async {
        if (r.url.path == '/api/articles/$id') {
          expect(r.method, 'GET');
          gets.add(r.url.path);
          return jsonResponse(jsonEncode(fictionalArticle));
        }
        if (r.url.path.endsWith('categories')) {
          return jsonResponse(categoriesBody);
        }
        if (r.url.path.contains('super-lig')) return response(sample());
        return jsonResponse(pageBody());
      }),
    );
    await t.pumpWidget(MergenApp(api: api, initialRoute: '/haber/$id'));
    await t.pumpAndSettle();
    expect(find.text('Haber özeti'), findsOneWidget);
    expect(find.text(fictionalArticle['title'] as String), findsOneWidget);
    expect(find.text('Kurgusal Kaynak'), findsOneWidget);
    expect(
      find.text('Siber Güvenlik · 23.10.2026 • 12:00 TSİ'),
      findsOneWidget,
    );
    expect(gets, ['/api/articles/$id']);
    expect(t.takeException(), isNull);
  });
  testWidgets(
    'deep loading failure retry missing and empty summary are honest',
    (t) async {
      final pending = Completer<http.Response>();
      var calls = 0;
      final id = fictionalArticle['id'] as String;
      final api = NewsApi(
        client: MockClient((r) async {
          if (r.url.path == '/api/articles/$id') {
            calls++;
            if (calls == 1) return pending.future;
            if (calls == 2) return jsonResponse('', 404);
            return jsonResponse(
              jsonEncode({...fictionalArticle, 'summary': '  '}),
            );
          }
          if (r.url.path.contains('super-lig')) return response(sample());
          return jsonResponse(pageBody());
        }),
      );
      await t.pumpWidget(MergenApp(api: api, initialRoute: '/haber/$id'));
      await t.pump();
      expect(find.text('Haber yükleniyor…'), findsOneWidget);
      pending.complete(jsonResponse('', 503));
      await t.pumpAndSettle();
      expect(find.text('Haber yüklenemedi.'), findsOneWidget);
      await t.tap(find.text('Tekrar dene'));
      await t.pumpAndSettle();
      expect(find.text('Haber bulunamadı.'), findsOneWidget);
      await t.tap(find.text('Tekrar dene'));
      await t.pumpAndSettle();
      expect(
        find.text('Kaynak bu haber için kısa açıklama paylaşmamış.'),
        findsOneWidget,
      );
      expect(find.text('Kaynağa git'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
  for (final light in [false, true]) {
    testWidgets('detail inherits theme light=$light at 320px double text', (
      t,
    ) async {
      SharedPreferences.setMockInitialValues({
        themePreferenceKey: light,
        'mola.keep': 'unchanged',
      });
      t.view.physicalSize = const Size(320, 800);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final id = fictionalArticle['id'] as String;
      final api = NewsApi(
        client: MockClient((r) async {
          if (r.url.path == '/api/articles/$id') {
            return jsonResponse(jsonEncode(fictionalArticle));
          }
          if (r.url.path.contains('super-lig')) return response(sample());
          return jsonResponse(pageBody());
        }),
      );
      await t.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: MergenApp(api: api, initialRoute: '/haber/$id'),
        ),
      );
      await t.pumpAndSettle();
      final context = t.element(find.byType(ArticleDetailPage));
      expect(
        Theme.of(context).brightness,
        light ? Brightness.light : Brightness.dark,
      );
      expect(MediaQuery.textScalerOf(context).scale(1), 2);
      await t.ensureVisible(find.text('Kaynağa git'));
      expect(t.takeException(), isNull);
      expect(
        (await SharedPreferences.getInstance()).getString('mola.keep'),
        'unchanged',
      );
    });
  }
  testWidgets(
    'detail uses only validated article image and preserves stored summary',
    (t) async {
      final article = Article.fromJson({
        ...fictionalArticle,
        'imageUrl': 'https://images.ntv.com.tr/exact-article.jpg',
      });
      await t.pumpWidget(
        MaterialApp(home: ArticleDetailPage(article: article)),
      );
      expect(
        t.widget<ArticleImage>(find.byType(ArticleImage)).article,
        same(article),
      );
      expect(find.text(article.summary), findsOneWidget);
      expect(find.text('CVE-2026-0001'), findsOneWidget);
      await t.pumpWidget(
        MaterialApp(
          home: ArticleDetailPage(
            article: Article.fromJson({
              ...fictionalArticle,
              'imageUrl': 'https://evil.test/fallback.jpg',
            }),
          ),
        ),
      );
      expect(find.byType(ArticleImage), findsNothing);
      expect(t.takeException(), isNull);
    },
  );
  for (final url in [
    'javascript:alert(1)',
    'data:text/html,test',
    '//example.com/a',
    'https://user:secret@example.com/a',
    'https://example.com/fictional',
  ]) {
    testWidgets('detail source control checks $url independently', (t) async {
      final launcher = RecordingLauncher();
      final previous = UrlLauncherPlatform.instance;
      UrlLauncherPlatform.instance = launcher;
      addTearDown(() => UrlLauncherPlatform.instance = previous);
      await t.pumpWidget(
        MaterialApp(
          home: ArticleDetailPage(
            article: Article.fromJson({...fictionalArticle, 'url': url}),
          ),
        ),
      );
      await t.ensureVisible(find.text('Kaynağa git'));
      await t.tap(find.text('Kaynağa git'));
      await t.pumpAndSettle();
      if (url == fictionalArticle['url']) {
        expect(launcher.launched, url);
        expect(launcher.options!.webOnlyWindowName, '_blank');
      } else {
        expect(launcher.launched, isNull);
        expect(
          find.text('Kaynak açılamadı. Tarayıcı izinlerinizi kontrol edin.'),
          findsOneWidget,
        );
      }
      expect(find.text('Haber özeti'), findsOneWidget);
    });
  }
  testWidgets(
    'category card body opens detail and separate source button stays external',
    (t) async {
      await desktop(t);
      final launcher = RecordingLauncher();
      final previous = UrlLauncherPlatform.instance;
      UrlLauncherPlatform.instance = launcher;
      addTearDown(() => UrlLauncherPlatform.instance = previous);
      final categories = <String?>[];
      final api = NewsApi(
        client: MockClient((r) async {
          if (r.url.path.endsWith('categories')) {
            return jsonResponse(categoriesBody);
          }
          if (r.url.path.contains('super-lig')) return response(sample());
          categories.add(r.url.queryParameters['category']);
          return jsonResponse(pageBody());
        }),
      );
      await t.pumpWidget(MergenApp(api: api, initialRoute: '/siber-guvenlik'));
      await t.pumpAndSettle();
      expect(categories.last, 'siber-guvenlik');
      await t.ensureVisible(find.text('Kaynağa git'));
      await t.tap(find.text('Kaynağa git'));
      await t.pumpAndSettle();
      expect(launcher.launched, fictionalArticle['url']);
      expect(find.byType(ArticleDetailPage), findsNothing);
      await t.ensureVisible(find.text(fictionalArticle['summary'] as String));
      await t.tap(find.text(fictionalArticle['summary'] as String));
      await t.pumpAndSettle();
      expect(find.byType(ArticleDetailPage), findsOneWidget);
      await t.tap(find.byTooltip('Geri'));
      await t.pumpAndSettle();
      expect(
        ModalRoute.of(t.element(find.byType(NewsHome)))!.settings.name,
        '/siber-guvenlik',
      );
      // Flutter keeps the classic root beneath the direct category route.
      // Returning from detail must not fetch either feed again.
      expect(categories, [null, 'siber-guvenlik']);
    },
  );
  testWidgets(
    'direct route reload fetches article again without cached arguments',
    (t) async {
      var calls = 0;
      final id = fictionalArticle['id'] as String;
      final api = NewsApi(
        client: MockClient((r) async {
          if (r.url.path == '/api/articles/$id') {
            calls++;
            return jsonResponse(
              jsonEncode({
                ...fictionalArticle,
                'summary': 'Kaynak açıklaması $calls',
              }),
            );
          }
          if (r.url.path.contains('super-lig')) return response(sample());
          return jsonResponse(pageBody());
        }),
      );
      await t.pumpWidget(MergenApp(api: api, initialRoute: '/haber/$id'));
      await t.pumpAndSettle();
      expect(find.text('Kaynak açıklaması 1'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(MergenApp(api: api, initialRoute: '/haber/$id'));
      await t.pumpAndSettle();
      expect(find.text('Kaynak açıklaması 2'), findsOneWidget);
      expect(calls, 2);
    },
  );
  testWidgets(
    'classic headline opens cached Mergen summary and back preserves feed',
    (t) async {
      await desktop(t);
      final requests = <String>[];
      final api = NewsApi(
        client: MockClient((r) async {
          requests.add(r.url.path);
          if (r.url.path.endsWith('categories')) {
            return jsonResponse(categoriesBody);
          }
          if (r.url.path.contains('super-lig')) return response(sample());
          return jsonResponse(pageBody());
        }),
      );
      await t.pumpWidget(MergenApp(api: api));
      await t.pumpAndSettle();
      await t.ensureVisible(find.text(fictionalArticle['title'] as String));
      await t.tap(find.text(fictionalArticle['title'] as String));
      await t.pumpAndSettle();
      expect(find.text('Haber özeti'), findsOneWidget);
      expect(find.text(fictionalArticle['summary'] as String), findsOneWidget);
      expect(
        ModalRoute.of(t.element(find.text('Haber özeti')))!.settings.name,
        '/haber/${fictionalArticle['id']}',
      );
      expect(
        requests.where((p) => p.endsWith('/${fictionalArticle['id']}')),
        isEmpty,
      );
      await t.tap(find.byTooltip('Geri'));
      await t.pumpAndSettle();
      expect(find.byType(NewsHome), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
}
