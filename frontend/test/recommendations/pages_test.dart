import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/theme/app_theme.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';
import 'package:mergen_frontend/recommendations/recommendations.dart';

class _RecordingLauncher extends UrlLauncherPlatform {
  @override
  Null get linkDelegate => null;
  String? url;
  LaunchOptions? options;
  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    this.url = url;
    this.options = options;
    return true;
  }
}

Widget host(
  Widget page, {
  Brightness brightness = Brightness.light,
  double scale = 1,
}) => MaterialApp(
  theme: mergenTheme(brightness),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: child!,
  ),
  home: page,
);
Widget pageFor(
  RecommendationKind kind, {
  RecommendationSourceLauncher? launcher,
}) => switch (kind) {
  RecommendationKind.series => SeriesPage(sourceLauncher: launcher),
  RecommendationKind.films => FilmsPage(sourceLauncher: launcher),
  RecommendationKind.books => BooksPage(sourceLauncher: launcher),
};

void main() {
  testWidgets(
    'production source action requests an external new tab with the verified URL',
    (tester) async {
      final previous = UrlLauncherPlatform.instance;
      final launcher = _RecordingLauncher();
      UrlLauncherPlatform.instance = launcher;
      addTearDown(() => UrlLauncherPlatform.instance = previous);
      await tester.pumpWidget(host(const FilmsPage()));
      await tester.ensureVisible(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'Finch');
      await tester.pumpAndSettle();
      final source = find.byKey(const ValueKey('source-finch'));
      await tester.ensureVisible(source);
      await tester.tap(source);
      await tester.pumpAndSettle();
      expect(launcher.url, 'https://www.apple.com/tv-pr/originals/finch/');
      expect(launcher.options!.webOnlyWindowName, '_blank');
      expect(launcher.options!.mode, PreferredLaunchMode.externalApplication);
    },
  );
  for (final kind in RecommendationKind.values) {
    testWidgets(
      '${kind.name}: every entry expands and opens its exact verified source',
      (tester) async {
        final opened = <Uri>[];
        await tester.pumpWidget(
          host(
            pageFor(
              kind,
              launcher: (uri) async {
                opened.add(uri);
                return true;
              },
            ),
          ),
        );
        for (final entry in kind.entries) {
          await tester.ensureVisible(find.byType(TextField));
          await tester.enterText(find.byType(TextField), entry.title);
          await tester.pumpAndSettle();
          expect(find.byKey(ValueKey('entry-${entry.id}')), findsOneWidget);
          final details = find.byKey(ValueKey('details-${entry.id}'));
          await tester.ensureVisible(details);
          await tester.tap(details);
          await tester.pumpAndSettle();
          expect(find.text(entry.consideration), findsOneWidget);
          final source = find.byKey(ValueKey('source-${entry.id}'));
          await tester.ensureVisible(source);
          await tester.tap(source);
          await tester.pumpAndSettle();
          expect(opened.last.toString(), entry.sourceUrl);
          expect(tester.takeException(), isNull);
        }
        expect(opened.length, kind.entries.length);
      },
    );

    testWidgets(
      '${kind.name}: each visible genre filter returns exactly its overlapping entries',
      (tester) async {
        await tester.pumpWidget(host(pageFor(kind)));
        for (final genre in recommendationGenres(kind.entries)) {
          final chip = find.byKey(ValueKey('genre-$genre'));
          await tester.ensureVisible(chip);
          await tester.tap(chip);
          await tester.pumpAndSettle();
          final expected = kind.entries
              .where((e) => e.genres.contains(genre))
              .toList();
          expect(
            find.text('${expected.length} / ${kind.entries.length} öneri'),
            findsOneWidget,
          );
          for (final entry in kind.entries) {
            expect(
              find.byKey(ValueKey('entry-${entry.id}')),
              expected.contains(entry) ? findsOneWidget : findsNothing,
            );
          }
          expect(tester.takeException(), isNull);
        }
        final all = find.byKey(const ValueKey('genre-all'));
        await tester.ensureVisible(all);
        await tester.tap(all);
        await tester.pumpAndSettle();
        expect(
          find.text('${kind.entries.length} / ${kind.entries.length} öneri'),
          findsOneWidget,
        );
      },
    );

    for (final brightness in Brightness.values) {
      for (final narrow in [false, true]) {
        testWidgets(
          '${kind.name}: ${brightness.name} ${narrow ? '320px 2x' : '1200px'} layout and labelled controls',
          (tester) async {
            tester.view.physicalSize = Size(narrow ? 320 : 1200, 900);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);
            final semantics = tester.ensureSemantics();
            await tester.pumpWidget(
              host(
                pageFor(kind),
                brightness: brightness,
                scale: narrow ? 2 : 1,
              ),
            );
            await tester.pumpAndSettle();
            expect(find.text(kind.title), findsOneWidget);
            expect(find.byTooltip('Ana sayfa'), findsOneWidget);
            final chip = find.byKey(const ValueKey('genre-Bilim Kurgu'));
            await tester.ensureVisible(chip);
            await tester.tap(chip);
            await tester.pumpAndSettle();
            await tester.ensureVisible(find.byType(TextField));
            await tester.enterText(
              find.byType(TextField),
              kind == RecommendationKind.books
                  ? 'Zaman Makinesi'
                  : kind == RecommendationKind.series
                  ? 'Severance'
                  : 'Finch',
            );
            await tester.pumpAndSettle();
            final first = filterRecommendations(
              kind.entries,
              genre: 'Bilim Kurgu',
              query: kind == RecommendationKind.books
                  ? 'Zaman Makinesi'
                  : kind == RecommendationKind.series
                  ? 'Severance'
                  : 'Finch',
            ).single;
            final details = find.byKey(ValueKey('details-${first.id}'));
            await tester.ensureVisible(details);
            await tester.tap(details);
            await tester.pumpAndSettle();
            await tester.ensureVisible(
              find.byKey(ValueKey('source-${first.id}')),
            );
            await tester.pumpAndSettle();
            expect(find.text(first.consideration), findsOneWidget);
            expect(tester.takeException(), isNull);
            expect(tester, meetsGuideline(labeledTapTargetGuideline));
            semantics.dispose();
          },
        );
      }
    }
  }

  testWidgets(
    'empty results reset both search and genre; search clear retains genre',
    (tester) async {
      await tester.pumpWidget(host(const BooksPage()));
      final chip = find.byKey(const ValueKey('genre-Bilim Kurgu'));
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'nothing-matches-xxx');
      await tester.pumpAndSettle();
      expect(find.text('0 / 20 öneri'), findsOneWidget);
      await tester.ensureVisible(find.byTooltip('Aramayı temizle'));
      await tester.tap(find.byTooltip('Aramayı temizle'));
      await tester.pumpAndSettle();
      expect(find.text('3 / 20 öneri'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'nothing-matches-xxx');
      await tester.pumpAndSettle();
      final reset = find.text('Tüm önerileri göster');
      await tester.ensureVisible(reset);
      await tester.tap(reset);
      await tester.pumpAndSettle();
      expect(find.text('20 / 20 öneri'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
    },
  );

  for (final throws in [false, true]) {
    testWidgets(
      'source failure ${throws ? 'exception' : 'false'} shows recoverable feedback',
      (tester) async {
        await tester.pumpWidget(
          host(
            SeriesPage(
              sourceLauncher: (_) async {
                if (throws) {
                  throw StateError('unavailable');
                }
                return false;
              },
            ),
          ),
        );
        await tester.ensureVisible(find.byType(TextField));
        await tester.enterText(find.byType(TextField), 'Severance');
        await tester.pumpAndSettle();
        final source = find.byKey(const ValueKey('source-severance'));
        await tester.ensureVisible(source);
        await tester.tap(source);
        await tester.pumpAndSettle();
        expect(
          find.text('Kaynak açılamadı. Lütfen daha sonra yeniden deneyin.'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('separate film and book links navigate; home remains reachable', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: mergenTheme(Brightness.dark),
        home: const Scaffold(body: Text('Portal')),
        routes: {
          '/diziler': (_) => const SeriesPage(),
          '/filmler': (_) => const FilmsPage(),
          '/kitaplar': (_) => const BooksPage(),
        },
        initialRoute: '/diziler',
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Film Önerileri'));
    await tester.pumpAndSettle();
    expect(find.text('18 / 18 öneri'), findsOneWidget);
    await tester.tap(find.text('Kitap Köşesi'));
    await tester.pumpAndSettle();
    expect(find.text('20 / 20 öneri'), findsOneWidget);
    await tester.tap(find.byTooltip('Ana sayfa'));
    await tester.pumpAndSettle();
    expect(find.text('Portal'), findsOneWidget);
  });

  testWidgets(
    'series page renders genre areas, filters, search and expanded notes',
    (tester) async {
      await tester.pumpWidget(host(const SeriesPage()));
      expect(find.text('Dizi Önerileri'), findsOneWidget);
      expect(find.text('20 / 20 öneri'), findsOneWidget);
      expect(find.text('Türlere göz at'), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const ValueKey('genre-Bilim Kurgu')),
      );
      await tester.tap(find.byKey(const ValueKey('genre-Bilim Kurgu')));
      await tester.pumpAndSettle();
      expect(find.text('5 / 20 öneri'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Severance');
      await tester.pumpAndSettle();
      expect(find.text('1 / 20 öneri'), findsOneWidget);
      expect(find.byKey(const ValueKey('entry-severance')), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const ValueKey('details-severance')),
      );
      await tester.tap(find.byKey(const ValueKey('details-severance')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Psikolojik gerilim'), findsOneWidget);
    },
  );
}
