import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/api.dart';
import 'package:mergen_frontend/article_detail.dart';
import 'package:mergen_frontend/article_translation.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import 'article_translation_test.dart' show english;
import 'widget_test.dart' show RecordingLauncher, desktop;

const disclosure =
    'İsteğe bağlı dış hizmet: Google Translate yeni sekmede açılır. '
    'Yalnızca tıkladığınızda görünen özgün başlık ve kısa kaynak açıklaması '
    'Google’a gönderilir; Mergen içinde çeviri sağlamaz.';

class ThrowingLauncher extends RecordingLauncher {
  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    throw StateError('browser denied launch');
  }
}

void main() {
  late RecordingLauncher launcher;
  setUp(() {
    launcher = RecordingLauncher();
    final previous = UrlLauncherPlatform.instance;
    UrlLauncherPlatform.instance = launcher;
    addTearDown(() => UrlLauncherPlatform.instance = previous);
  });

  testWidgets('thrown launch failure is caught without losing the original', (
    t,
  ) async {
    UrlLauncherPlatform.instance = ThrowingLauncher();
    await t.pumpWidget(
      MaterialApp(
        home: ArticleDetailPage(
          article: Article.fromJson(english(status: 'unavailable')),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Google Translate ile aç'));
    await t.tap(find.text('Google Translate ile aç'));
    await t.pumpAndSettle();
    expect(
      find.text(
        'Google Translate açılamadı. Tarayıcı izinlerinizi kontrol edin.',
      ),
      findsOneWidget,
    );
    expect(find.text('English source summary.'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  for (final status in ['pending', 'error', 'failed', 'unavailable']) {
    testWidgets('$status keeps fallback optional at narrow double text', (
      t,
    ) async {
      t.view.physicalSize = const Size(320, 900);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: ArticleDetailPage(
            article: Article.fromJson(english(status: status)),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Google Translate ile aç'), findsOneWidget);
      expect(find.text(disclosure), findsOneWidget);
      expect(find.text('English source summary.'), findsOneWidget);
      expect(launcher.launched, isNull);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets(
    'ready translation and non-English articles do not offer fallback',
    (t) async {
      for (final json in [
        english(),
        {...english(status: 'pending'), 'originalLanguage': 'tr'},
      ]) {
        await t.pumpWidget(
          MaterialApp(home: ArticleDetailPage(article: Article.fromJson(json))),
        );
        await t.pumpAndSettle();
        expect(find.text('Google Translate ile aç'), findsNothing);
        expect(launcher.launched, isNull);
      }
    },
  );

  testWidgets('compact preview has no external fallback control', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ArticleBilingualPreview(
            article: Article.fromJson(english(status: 'pending')),
            showSummary: true,
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Google Translate ile aç'), findsNothing);
    expect(launcher.launched, isNull);
  });

  testWidgets(
    'absent summary sends only the original title, never placeholder or URL',
    (t) async {
      final json = english(status: 'pending')
        ..['summary'] = ''
        ..['url'] = 'javascript:alert(1)';
      await t.pumpWidget(
        MaterialApp(home: ArticleDetailPage(article: Article.fromJson(json))),
      );
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('Google Translate ile aç'));
      await t.tap(find.text('Google Translate ile aç'));
      await t.pumpAndSettle();
      final uri = Uri.parse(launcher.launched!);
      expect(uri.scheme, 'https');
      expect(uri.host, 'translate.google.com');
      expect(uri.queryParameters['text'], json['title']);
      expect(launcher.launched, isNot(contains('javascript')));
      expect(
        find.text('Kaynak bu haber için kısa açıklama paylaşmamış.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('blocked external translation launch reports failure', (t) async {
    launcher.succeeds = false;
    await t.pumpWidget(
      MaterialApp(
        home: ArticleDetailPage(
          article: Article.fromJson(english(status: 'error')),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Google Translate ile aç'));
    await t.tap(find.text('Google Translate ile aç'));
    await t.pumpAndSettle();
    expect(
      find.text(
        'Google Translate açılamadı. Tarayıcı izinlerinizi kontrol edin.',
      ),
      findsOneWidget,
    );
    expect(find.text('English source summary.'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'pending translation offers explicit external text-only fallback',
    (t) async {
      await desktop(t);
      final json = english(status: 'pending')
        ..['title'] = 'Windows 11 & C++ / CVE-2026-12345? #özgün'
        ..['summary'] =
            'Public source: 100% + "short" & <summary>\nİkinci satır.';
      final article = Article.fromJson(json);
      await t.pumpWidget(
        MaterialApp(home: ArticleDetailPage(article: article)),
      );
      await t.pumpAndSettle();
      expect(find.text('Google Translate ile aç'), findsOneWidget);
      expect(find.text(disclosure), findsOneWidget);
      expect(launcher.launched, isNull);
      expect(find.text(article.title), findsOneWidget);
      expect(find.text(article.summary), findsOneWidget);
      expect(
        find.text(
          'Türkçe çeviri hazırlanıyor. Özgün metin yanında okunabilir.',
        ),
        findsOneWidget,
      );
      final fallback = find.text('Google Translate ile aç');
      expect(
        t.getTopLeft(fallback).dx,
        lessThan(t.getTopLeft(find.text(article.title)).dx),
      );
      await t.ensureVisible(fallback);
      await t.tap(fallback);
      await t.pumpAndSettle();
      final uri = Uri.parse(launcher.launched!);
      expect(uri.scheme, 'https');
      expect(uri.host, 'translate.google.com');
      expect(uri.path, '/');
      expect(uri.userInfo, isEmpty);
      expect(uri.fragment, isEmpty);
      expect(uri.queryParameters, {
        'sl': 'en',
        'tl': 'tr',
        'op': 'translate',
        'text': '${article.title}\n\n${article.summary}',
      });
      expect(launcher.options!.webOnlyWindowName, '_blank');
      expect(launcher.options!.mode, PreferredLaunchMode.externalApplication);
      expect(find.text(article.title), findsOneWidget);
      expect(find.text(article.summary), findsOneWidget);
      await t.ensureVisible(find.text('Kaynağa git'));
      await t.tap(find.text('Kaynağa git'));
      await t.pumpAndSettle();
      expect(launcher.launched, json['url']);
      expect(find.text('Haber özeti'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
}
