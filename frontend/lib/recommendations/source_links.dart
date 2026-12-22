import 'catalog.dart';

/// Exact immutable catalogue URLs only: URI normalization never grants trust.
Uri? safeRecommendationSource(String raw) {
  if (![
    ...seriesRecommendations,
    ...bookRecommendations,
    ...filmRecommendations,
  ].any((entry) => entry.sourceUrl == raw)) {
    return null;
  }
  final uri = Uri.tryParse(raw);
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.userInfo.isNotEmpty ||
      uri.hasPort ||
      uri.hasQuery ||
      uri.hasFragment) {
    return null;
  }
  return uri;
}
