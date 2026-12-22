import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:mergen_frontend/discover/discovery_panel.dart';
import 'package:mergen_frontend/discover/astrology.dart';
import 'package:mergen_frontend/discover/quizzes.dart';
import 'package:mergen_frontend/discover/artwork.dart';

void main() {
  testWidgets(
    'all discovery and entertainment covers are credited local photos',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final page in <Widget>[
        const Scaffold(body: DiscoveryPanel()),
        const QuizzesPage(),
        AstrologyPage(now: DateTime.utc(2026, 12, 3)),
      ]) {
        await tester.pumpWidget(MaterialApp(home: page));
        await tester.pumpAndSettle();
        // The astrology footer also contains the separately credited Atatürk
        // archive portrait. Audit only the discovery/entertainment covers here.
        final images = tester
            .widgetList<Image>(
              find.descendant(
                of: find.byType(LocalPhoto),
                matching: find.byType(Image),
              ),
            )
            .toList();
        expect(images, isNotEmpty);
        for (final image in images) {
          final provider = image.image is ResizeImage
              ? (image.image as ResizeImage).imageProvider
              : image.image;
          expect((provider as AssetImage).assetName, endsWith('-photo.jpg'));
        }
        expect(
          find.byTooltip('Fotoğraf kaynak ve lisans bilgisi'),
          findsNWidgets(images.length),
        );
        expect(tester.takeException(), isNull);
      }
    },
  );
  test(
    'every photo has bundled JPEG bytes and complete license metadata',
    () async {
      expect(photoCredits, hasLength(12));
      for (final entry in photoCredits.entries) {
        final bytes = await rootBundle.load(
          'assets/illustrations/${entry.key}-photo.jpg',
        );
        expect(bytes.buffer.asUint8List(bytes.offsetInBytes, 3), [
          255,
          216,
          255,
        ]);
        expect(bytes.lengthInBytes, inInclusiveRange(1000, 400000));
        expect(entry.value.author, isNotEmpty);
        expect(entry.value.title, isNotEmpty);
        expect(entry.value.license, startsWith('CC'));
        expect(
          entry.value.source,
          startsWith('https://commons.wikimedia.org/wiki/File:'),
        );
        expect(entry.value.licenseUrl, contains('creativecommons.org'));
      }
    },
  );
  testWidgets(
    'representative photo has accessible author, source and license',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CategoryArtwork(slug: 'spor', categoryName: 'Spor'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Temsili fotoğraf'), findsOneWidget);
      await tester.tap(find.byTooltip('Fotoğraf kaynak ve lisans bilgisi'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Peter Glaser'), findsOneWidget);
      expect(find.textContaining('CC0'), findsOneWidget);
      expect(find.textContaining('commons.wikimedia.org'), findsOneWidget);
      expect(find.textContaining('haberdeki olayı göstermez'), findsOneWidget);
    },
  );
  test('category covers use local JPEG photographs with a safe fallback', () {
    for (final slug in [
      'gundem',
      'spor',
      'magazin',
      'teknoloji',
      'saglik',
      'yazilim',
      'siber-guvenlik',
    ]) {
      expect(artworkForCategory(slug), 'assets/illustrations/$slug-photo.jpg');
    }
    expect(artworkForCategory('unknown'), artworkForCategory('gundem'));
  });
}
