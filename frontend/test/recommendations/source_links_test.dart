import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/recommendations/catalog.dart';
import 'package:mergen_frontend/recommendations/source_links.dart';

void main() {
  test('only exact verified primary-source URLs may be opened', () {
    for (final entry in [
      ...seriesRecommendations,
      ...bookRecommendations,
      ...filmRecommendations,
    ]) {
      expect(
        safeRecommendationSource(entry.sourceUrl)?.toString(),
        entry.sourceUrl,
      );
    }
    for (final raw in [
      'javascript:alert(1)',
      'data:text/html,bad',
      '/diziler',
      'http://www.apple.com/tv-pr/originals/silo/',
      'https://www.apple.com.evil.test/tv-pr/originals/silo/',
      'https://www.apple.com@evil.test/tv-pr/originals/silo/',
      'https://@www.apple.com/tv-pr/originals/silo/',
      'https://www.apple.com:443/tv-pr/originals/silo/',
      'https://www.apple.com/tv-pr/originals/silo/#bad',
      'https://www.apple.com/tv-pr/originals/silo/?next=https://evil.test',
      ' https://www.apple.com/tv-pr/originals/silo/',
      'https://www.gutenberg.org/ebooks/999999999',
      'https://127.0.0.1',
      'https://localhost',
    ]) {
      expect(safeRecommendationSource(raw), isNull, reason: raw);
    }
  });
}
