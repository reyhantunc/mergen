import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mergen_frontend/home/home_shell.dart';
import 'package:mergen_frontend/home/mixed_home.dart';
import 'package:mergen_frontend/history/ataturk.dart';
import 'package:mergen_frontend/mola/core_games.dart';
import 'package:mergen_frontend/discover/artwork.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:mergen_frontend/api.dart';
import 'package:mergen_frontend/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api_test.dart' show pageBody, fictionalArticle;

import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../widget_test.dart'
    show jsonResponse, categoriesBody, RecordingLauncher;
import '../sports/super_lig_api_test.dart' show sample, response;

NewsApi news() => NewsApi(
  client: MockClient((r) async {
    if (r.url.path.endsWith('categories')) return jsonResponse(categoriesBody);
    if (r.url.path.contains('super-lig')) return response(sample());
    return jsonResponse(pageBody());
  }),
);
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('default home orders four content panels left to right', (
    t,
  ) async {
    t.view.physicalSize = const Size(1440, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(MergenApp.legacyMixedHome(api: news()));
    await t.pumpAndSettle();
    final labels = ['Haber', 'Spor', 'Oyun', 'Test'];
    final top = ['Süper Lig', 'Oyun', 'Atatürk'];
    final topRects = top
        .map((s) => t.getRect(find.byKey(ValueKey('top-$s'))))
        .toList();
    for (var i = 1; i < topRects.length; i++) {
      expect(topRects[i].left, greaterThan(topRects[i - 1].left));
      expect(topRects[i].top, topRects.first.top);
      expect(topRects[i].height, topRects.first.height);
    }
    final rects = labels
        .map((s) => t.getRect(find.byKey(ValueKey('panel-$s'))))
        .toList();
    expect(rects.first.top, greaterThan(topRects.first.bottom));
    for (final rect in rects) {
      expect(rect.height, rects.first.height);
      expect(rect.bottom, rects.first.bottom);
    }
    final points = labels
        .map(
          (s) => t.getTopLeft(
            find.descendant(
              of: find.byKey(ValueKey('panel-$s')),
              matching: find.text(s),
            ),
          ),
        )
        .toList();
    for (var i = 1; i < points.length; i++) {
      expect(points[i].dx, greaterThan(points[i - 1].dx));
      expect(points[i].dy, points[0].dy);
    }
    expect(find.text('Klasik görünüme dön'), findsOneWidget);
    for (final label in labels) {
      expect(
        t
            .widget<Text>(
              find.descendant(
                of: find.byKey(ValueKey('panel-$label')),
                matching: find.text(label),
              ),
            )
            .style!
            .fontSize,
        18,
      );
    }
    expect(find.byType(AtaturkCorner), findsOneWidget);
    for (final pair in [('Oyun', 'games'), ('Test', 'quizzes')]) {
      final photo = find.descendant(
        of: find.byKey(ValueKey('panel-${pair.$1}')),
        matching: find.byType(LocalPhoto),
      );
      expect(photo, findsOneWidget);
      expect(t.widget<LocalPhoto>(photo).slug, pair.$2);
      expect(t.widget<LocalPhoto>(photo).height, 80);
    }
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('panel-Haber')),
        matching: find.byType(LocalPhoto),
      ),
      findsNothing,
    );
    expect(t.takeException(), isNull);
  });
  testWidgets(
    'compact news caps at three without summary or generic fallback',
    (t) async {
      final api = NewsApi(
        client: MockClient((r) async {
          if (r.url.path.contains('super-lig')) {
            return response(sample(stale: true));
          }
          return jsonResponse(
            jsonEncode({
              'items': [
                for (var i = 0; i < 5; i++)
                  {
                    ...fictionalArticle,
                    'id': 'item-$i',
                    'title': 'Test başlık $i',
                    'summary': 'UZUN ÖZET GÖSTERİLMEZ',
                    'imageUrl': i == 0
                        ? 'https://images.ntv.com.tr/exact-item.jpg'
                        : null,
                  },
              ],
              'total': 5,
              'page': 1,
              'pageSize': 3,
            }),
          );
        }),
      );
      await t.pumpWidget(MergenApp.legacyMixedHome(api: api));
      await t.pumpAndSettle();
      for (var i = 0; i < 3; i++) {
        expect(find.text('Test başlık $i'), findsOneWidget);
        expect(t.widget<Text>(find.text('Test başlık $i')).maxLines, 3);
      }
      expect(find.text('Test başlık 3'), findsNothing);
      expect(find.text('UZUN ÖZET GÖSTERİLMEZ'), findsNothing);
      final images = t
          .widgetList<Image>(
            find.descendant(
              of: find.byType(MixedHome),
              matching: find.byType(Image),
            ),
          )
          .where((i) => i.image is NetworkImage)
          .toList();
      expect(images.length, 1);
      expect(
        (images.single.image as NetworkImage).url,
        'https://images.ntv.com.tr/exact-item.jpg',
      );
      expect(find.textContaining('Kurgusal Kaynak ·'), findsNWidgets(3));
      final framed = images.single.frameBuilder!(
        t.element(find.byType(MixedHome)),
        const SizedBox(),
        0,
        true,
      ) as Padding;
      final thumbnail = framed.child! as SizedBox;
      expect(thumbnail.width, 58);
      expect(thumbnail.height, 46);
      final failed = images.single.errorBuilder!(
        t.element(find.byType(MixedHome)),
        StateError('image failed'),
        StackTrace.current,
      );
      expect(failed, isA<SizedBox>());
      expect((failed as SizedBox).height, 0);
      expect(find.text('Önbellek · Güncel olmayabilir'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
  testWidgets(
    'toggle persists only namespaced home preference and survives reload',
    (t) async {
      SharedPreferences.setMockInitialValues({'mola.keep': 'untouched'});
      await t.pumpWidget(MergenApp.legacyMixedHome(api: news()));
      await t.pumpAndSettle();
      await t.tap(find.text('Klasik görünüme dön'));
      await t.pumpAndSettle();
      expect(find.byType(NewsHome), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(homePreferenceKey), false);
      expect(prefs.getString('mola.keep'), 'untouched');
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(MergenApp.legacyMixedHome(api: news()));
      await t.pumpAndSettle();
      expect(find.byType(NewsHome), findsOneWidget);
      await t.tap(find.text('Yeni ana sayfayı dene'));
      await t.pumpAndSettle();
      expect(find.byType(MixedHome), findsOneWidget);
      expect(prefs.getBool(homePreferenceKey), true);
    },
  );
  testWidgets('unavailable browser storage retains working session toggles', (
    t,
  ) async {
    await t.pumpWidget(
      MergenApp.legacyMixedHome(
        api: news(),
        loadHomePreferences: () async => throw StateError('denied'),
      ),
    );
    await t.pumpAndSettle();
    expect(find.textContaining('yalnızca bu oturumda'), findsOneWidget);
    await t.tap(find.text('Klasik görünüme dön'));
    await t.pumpAndSettle();
    expect(find.byType(NewsHome), findsOneWidget);
    await t.tap(find.text('Yeni ana sayfayı dene'));
    await t.pumpAndSettle();
    expect(find.byType(MixedHome), findsOneWidget);
    expect(t.takeException(), isNull);
  });
  for (final route in ['/klasik', '/haberler']) {
    testWidgets('$route always opens classic and offers return to mixed', (
      t,
    ) async {
      SharedPreferences.setMockInitialValues({homePreferenceKey: true});
      await t.pumpWidget(
        MergenApp.legacyMixedHome(api: news(), initialRoute: route),
      );
      await t.pumpAndSettle();
      expect(find.byType(NewsHome), findsOneWidget);
      expect(find.byType(MixedHome), findsNothing);
      await t.tap(find.text('Yeni ana sayfayı dene'));
      await t.pumpAndSettle();
      expect(find.byType(MixedHome), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
  for (final section in [
    ('Haber', NewsHome),
    ('Spor', null),
    ('Oyun', null),
    ('Test', null),
  ]) {
    testWidgets('${section.$1} panel navigates and back returns to mixed', (
      t,
    ) async {
      t.view.physicalSize = const Size(1440, 1000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(MergenApp.legacyMixedHome(api: news()));
      await t.pumpAndSettle();
      final heading = find.descendant(
        of: find.byKey(ValueKey('panel-${section.$1}')),
        matching: find.text(section.$1),
      );
      await t.ensureVisible(heading);
      await t.tap(heading);
      await t.pumpAndSettle();
      final context = t.element(find.byType(Scaffold).last);
      expect(ModalRoute.of(context)!.settings.name, switch (section.$1) {
        'Haber' => '/haberler',
        'Spor' => '/spor-haberleri',
        'Oyun' => '/mola',
        _ => '/testler',
      });
      Navigator.of(context).pop();
      await t.pumpAndSettle();
      expect(find.byType(MixedHome), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
  testWidgets('catalog game launches its real playable builder', (t) async {
    await t.pumpWidget(MergenApp.legacyMixedHome(api: news()));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Günün Kelimesi').first);
    await t.tap(find.text('Günün Kelimesi').first);
    await t.pumpAndSettle();
    expect(find.byType(WordGame), findsOneWidget);
    Navigator.of(t.element(find.byType(WordGame))).pop();
    await t.pumpAndSettle();
    expect(find.byType(MixedHome), findsOneWidget);
  });
  testWidgets('320px with double text has no overflow throughout page', (
    t,
  ) async {
    t.view.physicalSize = const Size(320, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: MergenApp.legacyMixedHome(api: news()),
      ),
    );
    await t.pumpAndSettle();
    expect(
      MediaQuery.textScalerOf(t.element(find.byType(MixedHome))).scale(1),
      2,
    );
    for (final label in ['Haber', 'Spor', 'Oyun', 'Test', 'Yaşamına göz at']) {
      await t.ensureVisible(find.text(label).first);
      await t.pump();
      expect(t.takeException(), isNull);
    }
  });
  testWidgets(
    'loading error empty and retry remain independent per live panel',
    (t) async {
      final pending = Completer<http.Response>();
      var calls = 0;
      final api = NewsApi(
        client: MockClient((r) async {
          if (r.url.path.contains('super-lig')) {
            return http.Response('failed', 503);
          }
          if (r.url.queryParameters['category'] == 'spor') {
            return jsonResponse(pageBody(empty: true));
          }
          if (++calls == 1) return pending.future;
          if (calls == 2) return jsonResponse(pageBody(empty: true));
          return jsonResponse(pageBody());
        }),
      );
      await t.pumpWidget(MergenApp.legacyMixedHome(api: api));
      await t.pump();
      expect(find.text('Haberler yükleniyor…'), findsOneWidget);
      pending.complete(http.Response('failed', 503));
      await t.pumpAndSettle();
      expect(find.text('Haber kaynağına ulaşılamadı.'), findsOneWidget);
      expect(find.textContaining('TFF verisine'), findsOneWidget);
      final retry = find.descendant(
        of: find.byKey(const ValueKey('panel-Haber')),
        matching: find.text('Yeniden dene'),
      );
      await t.ensureVisible(retry);
      await t.tap(retry);
      await t.pumpAndSettle();
      expect(find.text('Henüz haber yok.'), findsOneWidget);
      await t.ensureVisible(retry);
      await t.tap(retry);
      await t.pumpAndSettle();
      expect(find.text('Kurgusal test haberi'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
  testWidgets('late preference load cannot override user selection', (t) async {
    final pending = Completer<SharedPreferences>();
    await t.pumpWidget(
      MergenApp.legacyMixedHome(
        api: news(),
        loadHomePreferences: () => pending.future,
      ),
    );
    await t.pump();
    await t.tap(find.text('Klasik görünüme dön'));
    await t.pump();
    pending.complete(await SharedPreferences.getInstance());
    await t.pumpAndSettle();
    expect(find.byType(NewsHome), findsOneWidget);
  });
  testWidgets('unsafe compact source URLs are rejected with feedback', (
    t,
  ) async {
    final launcher = RecordingLauncher();
    final previous = UrlLauncherPlatform.instance;
    UrlLauncherPlatform.instance = launcher;
    addTearDown(() => UrlLauncherPlatform.instance = previous);
    final api = NewsApi(
      client: MockClient((r) async {
        if (r.url.path.contains('super-lig')) return response(sample());
        return jsonResponse(
          jsonEncode({
            'items': [
              {...fictionalArticle, 'url': 'javascript:alert(1)'},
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
    await t.ensureVisible(find.text('Kurgusal test haberi'));
    await t.tap(find.text('Kurgusal test haberi'));
    await t.pumpAndSettle();
    expect(launcher.launched, isNull);
    expect(find.text('Haber özeti'), findsOneWidget);
    await t.ensureVisible(find.text('Kaynağa git'));
    await t.tap(find.text('Kaynağa git'));
    await t.pumpAndSettle();
    expect(launcher.launched, isNull);
    expect(
      find.text('Kaynak açılamadı. Tarayıcı izinlerinizi kontrol edin.'),
      findsOneWidget,
    );
  });
  testWidgets(
    'lower panels and CTAs stay aligned through async loading and error',
    (t) async {
      t.view.physicalSize = const Size(1440, 1200);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final pendingNews = Completer<http.Response>();
      final pendingSports = Completer<http.Response>();
      final api = NewsApi(
        client: MockClient((r) async {
          if (r.url.path.contains('super-lig')) return pendingSports.future;
          return pendingNews.future;
        }),
      );
      await t.pumpWidget(MergenApp.legacyMixedHome(api: api));
      await t.pump();
      void aligned() {
        final rects = ['Haber', 'Spor', 'Oyun', 'Test']
            .map((label) => t.getRect(find.byKey(ValueKey('panel-$label'))))
            .toList();
        final buttons = ['Haber', 'Spor', 'Oyun', 'Test']
            .map((label) => t.getRect(find.byKey(ValueKey('panel-cta-$label'))))
            .toList();
        for (final rect in rects) {
          expect(rect.height, closeTo(rects.first.height, .01));
          expect(rect.bottom, closeTo(rects.first.bottom, .01));
        }
        for (final button in buttons) {
          expect(button.bottom, closeTo(buttons.first.bottom, .01));
        }
        expect(t.takeException(), isNull);
      }

      aligned();
      pendingNews.complete(jsonResponse(pageBody()));
      pendingSports.complete(http.Response('unavailable', 503));
      await t.pumpAndSettle();
      aligned();
      expect(find.text('Kurgusal test haberi'), findsOneWidget);
      expect(
        t.widget<Text>(find.text('Kurgusal test haberi')).style!.fontSize,
        12,
      );
    },
  );

  testWidgets('lower game shortcut opens a different playable game', (t) async {
    await t.pumpWidget(MergenApp.legacyMixedHome(api: news()));
    await t.pumpAndSettle();
    final game = find.descendant(
      of: find.byKey(const ValueKey('panel-Oyun')),
      matching: find.text('Kod Kilidi'),
    );
    await t.ensureVisible(game);
    await t.tap(game);
    await t.pumpAndSettle();
    expect(find.byType(CodeLockGame), findsOneWidget);
  });

  testWidgets('featured game is not repeated in the lower game catalogue', (
    t,
  ) async {
    await t.pumpWidget(MergenApp.legacyMixedHome(api: news()));
    await t.pumpAndSettle();
    final top = find.byKey(const ValueKey('top-Oyun'));
    final lower = find.byKey(const ValueKey('panel-Oyun'));
    expect(
      find.descendant(of: top, matching: find.text('Günün Kelimesi')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: top, matching: find.text('Kod Kilidi')),
      findsNothing,
    );
    expect(
      find.descendant(of: lower, matching: find.text('Günün Kelimesi')),
      findsNothing,
    );
    for (final title in ['Kod Kilidi', 'Refleks Rotası', 'Hafıza Eşleştirme']) {
      expect(
        find.descendant(of: lower, matching: find.text(title)),
        findsOneWidget,
      );
    }
    expect(
      find.descendant(of: top, matching: find.byType(LocalPhoto)),
      findsNothing,
    );
    expect(
      find.descendant(of: lower, matching: find.byType(LocalPhoto)),
      findsOneWidget,
    );
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'lower sports shows sports news instead of repeating the league table',
    (t) async {
      final categories = <String?>[];
      final api = NewsApi(
        client: MockClient((request) async {
          if (request.url.path.contains('super-lig')) return response(sample());
          if (request.url.path.endsWith('categories')) {
            return jsonResponse(categoriesBody);
          }
          final category = request.url.queryParameters['category'];
          categories.add(category);
          final isSport = category == 'spor';
          return jsonResponse(
            jsonEncode({
              'items': [
                {
                  ...fictionalArticle,
                  'id': isSport ? 'sports-story' : 'general-story',
                  'title': isSport
                      ? 'Spor haberinden farklı başlık'
                      : 'Gündemden farklı başlık',
                  'categorySlug': isSport ? 'spor' : 'gundem',
                  'url': isSport
                      ? 'https://example.com/sports-story'
                      : 'https://example.com/general-story',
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
      final top = find.byKey(const ValueKey('top-Süper Lig'));
      final lower = find.byKey(const ValueKey('panel-Spor'));
      expect(
        find.descendant(
          of: lower,
          matching: find.text('Spor haberinden farklı başlık'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: lower,
          matching: find.textContaining('Güncelleme:'),
        ),
        findsNothing,
      );
      expect(
        find.descendant(of: top, matching: find.textContaining('Güncelleme:')),
        findsOneWidget,
      );
      expect(find.text('Gündemden farklı başlık'), findsOneWidget);
      expect(categories, containsAll(['gundem', 'spor']));
      final allSports = find.text('Tüm spor haberleri');
      await t.ensureVisible(allSports);
      await t.tap(allSports);
      await t.pumpAndSettle();
      expect(find.byType(NewsHome), findsOneWidget);
      expect(categories.last, 'spor');
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('initial classic override is available for fallback', (t) async {
    await t.pumpWidget(
      MergenApp.legacyMixedHome(api: news(), initialMixed: false),
    );
    await t.pumpAndSettle();
    expect(find.byType(NewsHome), findsOneWidget);
  });
}
