import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/discover/artwork.dart';

void main() {
  test('every news category maps to its own local editorial photograph', () {
    for (final category in [
      'gundem',
      'spor',
      'magazin',
      'teknoloji',
      'saglik',
      'yazilim',
      'siber-guvenlik',
    ]) {
      expect(
        artworkForCategory(category),
        'assets/illustrations/$category-photo.jpg',
      );
    }
    expect(
      artworkForCategory('unknown'),
      'assets/illustrations/gundem-photo.jpg',
    );
  });

  test(
    'all photographic cover assets are bundled and readable without a network',
    () async {
      for (final name in [
        'gundem',
        'spor',
        'magazin',
        'teknoloji',
        'saglik',
        'yazilim',
        'siber-guvenlik',
        'games',
        'quizzes',
        'astrology',
        'weekend',
        'team',
      ]) {
        final bytes = await rootBundle.load(
          'assets/illustrations/$name-photo.jpg',
        );
        expect(bytes.lengthInBytes, greaterThan(1000));
        expect(bytes.buffer.asUint8List(bytes.offsetInBytes, 3), [
          255,
          216,
          255,
        ]);
      }
    },
  );

  testWidgets(
    'news photograph is clearly labeled as representative, not an event photo',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: CategoryArtwork(
                slug: 'teknoloji',
                categoryName: 'Teknoloji',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Temsili fotoğraf'), findsOneWidget);
        expect(
          find.bySemanticsLabel('Teknoloji kategorisi için temsili fotoğraf'),
          findsOneWidget,
        );
        expect(find.byType(Image), findsOneWidget);
        expect(tester.takeException(), isNull);
      } finally {
        semantics.dispose();
      }
    },
  );
}
