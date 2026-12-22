import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/recommendations/catalog.dart';

void main() {
  test(
    'two distinct curated catalogues contain at least 18 complete entries',
    () {
      for (final entries in [seriesRecommendations, bookRecommendations]) {
        expect(entries.length, greaterThanOrEqualTo(18));
        expect(entries.map((e) => e.id).toSet().length, entries.length);
        expect(entries.map((e) => e.title).toSet().length, entries.length);
        for (final entry in entries) {
          expect(entry.title, isNotEmpty);
          expect(entry.originalTitle, isNotEmpty);
          expect(entry.genres, isNotEmpty);
          expect(entry.recommendation.length, greaterThan(65));
          expect(entry.themes, isNotEmpty);
          expect(entry.consideration, isNotEmpty);
          expect(entry.sourceName, isNotEmpty);
          expect(entry.sourceUrl, startsWith('https://'));
        }
      }
      expect(bookRecommendations.every((e) => e.author.isNotEmpty), isTrue);
    },
  );
  test('films are a separate complete catalogue, not renamed series', () {
    expect(filmRecommendations.length, greaterThanOrEqualTo(18));
    expect(
      filmRecommendations.map((e) => e.id).toSet().length,
      filmRecommendations.length,
    );
    expect(
      filmRecommendations
          .map((e) => e.id)
          .toSet()
          .intersection(seriesRecommendations.map((e) => e.id).toSet()),
      isEmpty,
    );
    for (final e in filmRecommendations) {
      expect(e.recommendation.length, greaterThan(65));
      expect(e.themes, isNotEmpty);
      expect(e.consideration, isNotEmpty);
      expect(e.sourceUrl, startsWith('https://'));
    }
    expect(
      filterRecommendations(filmRecommendations, genre: 'Aksiyon').length,
      greaterThanOrEqualTo(2),
    );
    expect(
      filterRecommendations(filmRecommendations, genre: 'Bilim Kurgu').length,
      greaterThanOrEqualTo(2),
    );
  });

  test(
    'search combines genre and Turkish-insensitive title author theme matches',
    () {
      expect(
        filterRecommendations(
          seriesRecommendations,
          genre: 'Bilim Kurgu',
          query: 'ofis',
        ).single.id,
        'severance',
      );
      expect(
        filterRecommendations(
          seriesRecommendations,
          genre: 'Aksiyon',
          query: 'Severance',
        ),
        isEmpty,
      );
      expect(
        filterRecommendations(bookRecommendations, query: 'DOSTOYEVSKİ').length,
        2,
      );
      expect(
        filterRecommendations(
          bookRecommendations,
          query: '  DONUSUM  ',
        ).single.id,
        'donusum',
      );
      expect(
        filterRecommendations(
          bookRecommendations,
          query: 'The Time Machine',
        ).single.id,
        'zaman-makinesi',
      );
      expect(
        filterRecommendations(bookRecommendations, query: 'not-a-real-book'),
        isEmpty,
      );
      expect(
        filterRecommendations(bookRecommendations).length,
        bookRecommendations.length,
      );
      for (final entries in [seriesRecommendations, bookRecommendations]) {
        for (final genre in recommendationGenres(entries)) {
          final expected = entries
              .where((e) => e.genres.contains(genre))
              .map((e) => e.id)
              .toSet();
          expect(expected.length, greaterThanOrEqualTo(2));
          expect(
            filterRecommendations(
              entries,
              genre: genre,
            ).map((e) => e.id).toSet(),
            expected,
          );
        }
      }
    },
  );
}
