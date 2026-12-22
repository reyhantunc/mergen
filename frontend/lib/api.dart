import 'dart:convert';

import 'package:http/http.dart' as http;

class NewsCategory {
  const NewsCategory(this.slug, this.name);
  final String slug;
  final String name;
}

class Article {
  Article.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      title = json['title'] as String,
      summary = json['summary'] as String,
      url = Uri.parse(json['url'] as String),
      sourceName = json['sourceName'] as String,
      categorySlug = json['categorySlug'] as String,
      categoryName = json['categoryName'] as String,
      publishedAt = DateTime.parse(json['publishedAt'] as String),
      ingestedAt = DateTime.parse(json['ingestedAt'] as String),
      cveId = json['cveId'] as String?,
      imageUrl = _sourceImageUrl(json['imageUrl']),
      originalLanguage =
          json['originalLanguage'] as String? ??
          (const {
                'CISA KEV',
                'GitHub Security Advisories',
              }.contains(json['sourceName'])
              ? 'en'
              : 'tr'),
      translationStatus =
          (json['translation'] as Map<String, dynamic>?)?['status']
              as String? ??
          'unavailable',
      translatedTitle =
          (json['translation'] as Map<String, dynamic>?)?['title'] as String?,
      translatedSummary =
          (json['translation'] as Map<String, dynamic>?)?['summary'] as String?;
  final String originalLanguage, translationStatus;
  final String? translatedTitle, translatedSummary;
  bool get isEnglish => originalLanguage == 'en';
  bool get translationReady =>
      translationStatus == 'ready' &&
      (translatedTitle?.trim().isNotEmpty ?? false);
  final String id, title, summary, sourceName, categorySlug, categoryName;
  final Uri url;
  final DateTime publishedAt, ingestedAt;
  final String? cveId;
  final String? imageUrl;

  static String? _sourceImageUrl(Object? value) {
    if (value is! String ||
        value.isEmpty ||
        RegExp(r'[\s\\\x00-\x1f\x7f]').hasMatch(value)) {
      return null;
    }
    final uri = Uri.tryParse(value);
    const hosts = {
      'trthaberstatic.cdn.wp.trt.com.tr',
      'images.ntv.com.tr',
      'im.haberturk.com',
      'cdn.webrazzi.com',
    };
    if (uri == null ||
        uri.scheme != 'https' ||
        !uri.hasAuthority ||
        !hosts.contains(uri.host) ||
        uri.userInfo.isNotEmpty ||
        RegExp(r'^https://[^/?#]*[:@]', caseSensitive: false).hasMatch(value) ||
        uri.hasPort ||
        uri.hasFragment ||
        uri.path.length <= 1) {
      return null;
    }
    // Preserve the publisher URL exactly; never substitute category imagery.
    return value;
  }
}

class ArticlePage {
  ArticlePage.fromJson(Map<String, dynamic> json)
    : items = (json['items'] as List)
          .map((item) => Article.fromJson(item as Map<String, dynamic>))
          .toList(),
      total = json['total'] as int,
      page = json['page'] as int,
      pageSize = json['pageSize'] as int;
  final List<Article> items;
  final int total, page, pageSize;
}

class NewsApi {
  NewsApi({
    http.Client? client,
    this.baseUrl = const String.fromEnvironment('API_BASE_URL'),
  }) : client = client ?? http.Client();
  final String baseUrl;
  final http.Client client;
  Future<ArticlePage> articles({
    int page = 1,
    int pageSize = 20,
    String? category,
    String q = '',
  }) async {
    final uri =
        Uri.parse(
          '${baseUrl.replaceFirst(RegExp(r'/+$'), '')}/api/articles',
        ).replace(
          queryParameters: {
            'page': '$page',
            'pageSize': '$pageSize',
            if (category != null && category.isNotEmpty) 'category': category,
            if (q.trim().isNotEmpty) 'q': q.trim(),
          },
        );
    final response = await client.get(uri).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw StateError('HTTP ${response.statusCode}');
    }
    return ArticlePage.fromJson(
      jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
    );
  }

  Future<Article?> article(String id) async {
    if (!RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    ).hasMatch(id)) {
      throw ArgumentError.value(id, 'id', 'Geçersiz haber kimliği');
    }
    final uri = Uri.parse(
      '${baseUrl.replaceFirst(RegExp(r'/+$'), '')}/api/articles/${Uri.encodeComponent(id)}',
    );
    final response = await client.get(uri).timeout(const Duration(seconds: 20));
    if (response.statusCode == 404) return null;
    if (response.statusCode != 200) {
      throw StateError('HTTP ${response.statusCode}');
    }
    final result = Article.fromJson(
      jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
    );
    if (result.id != id) throw StateError('Haber kimliği eşleşmiyor.');
    return result;
  }

  Future<List<NewsCategory>> categories() async {
    final response = await client
        .get(
          Uri.parse(
            '${baseUrl.replaceFirst(RegExp(r'/+$'), '')}/api/categories',
          ),
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw StateError('HTTP ${response.statusCode}');
    }
    return (jsonDecode(utf8.decode(response.bodyBytes)) as List)
        .map(
          (item) =>
              NewsCategory(item['slug'] as String, item['name'] as String),
        )
        .toList();
  }
}
