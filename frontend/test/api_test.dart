import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mergen_frontend/api.dart';

// Explicitly fictional fixtures; never shipped as application news.
final fictionalArticle = <String, dynamic>{
  'id': '00000000-0000-4000-8000-000000000001',
  'title': 'Kurgusal test haberi',
  'summary': 'Yalnızca test için kurgusal özet.',
  'url': 'https://example.com/fictional',
  'sourceName': 'Kurgusal Kaynak',
  'categorySlug': 'siber-guvenlik',
  'categoryName': 'Siber Güvenlik',
  'publishedAt': '2026-10-23T09:00:00Z',
  'ingestedAt': '2026-10-23T09:01:00Z',
  'cveId': 'CVE-2026-0001',
};
String pageBody({int page = 1, int total = 1, bool empty = false}) =>
    jsonEncode({
      'items': empty ? [] : [fictionalArticle],
      'total': total,
      'page': page,
      'pageSize': 20,
    });

void main() {
  test(
    'article retrieval rejects malformed IDs without a network request',
    () async {
      var calls = 0;
      final dynamic api = NewsApi(
        client: MockClient((r) async {
          calls++;
          return http.Response('', 404);
        }),
      );
      for (final id in [
        '',
        ' ../id',
        'not-a-guid',
        '${fictionalArticle['id']} ',
        'a/b',
      ]) {
        await expectLater(api.article(id), throwsArgumentError);
      }
      expect(calls, 0);
    },
  );
  test(
    'single article GET preserves ID, origin, and metadata; 404 is absent',
    () async {
      final id = fictionalArticle['id'] as String;
      var status = 200;
      final dynamic api = NewsApi(
        baseUrl: 'https://example.com/',
        client: MockClient((r) async {
          expect(r.method, 'GET');
          expect(r.url.toString(), 'https://example.com/api/articles/$id');
          return http.Response.bytes(
            utf8.encode(jsonEncode(fictionalArticle)),
            status,
          );
        }),
      );
      expect((await api.article(id)).summary, fictionalArticle['summary']);
      status = 404;
      expect(await api.article(id), isNull);
      status = 503;
      await expectLater(api.article(id), throwsStateError);
    },
  );
  test(
    'single article rejects mismatched response IDs and malformed payloads',
    () async {
      final id = fictionalArticle['id'] as String;
      var body = jsonEncode({
        ...fictionalArticle,
        'id': '00000000-0000-4000-8000-000000000002',
      });
      final api = NewsApi(
        client: MockClient(
          (r) async => http.Response.bytes(utf8.encode(body), 200),
        ),
      );
      await expectLater(api.article(id), throwsStateError);
      body = 'not json';
      await expectLater(api.article(id), throwsFormatException);
    },
  );
  test(
    'source image URL is nullable, allowlisted and never rewrites source links',
    () {
      for (final host in [
        'trthaberstatic.cdn.wp.trt.com.tr',
        'images.ntv.com.tr',
        'im.haberturk.com',
        'cdn.webrazzi.com',
      ]) {
        final url = 'https://$host/news/photo.jpg?size=800';
        final dynamic article = Article.fromJson({
          ...fictionalArticle,
          'imageUrl': url,
        });
        expect(article.imageUrl, url);
        expect(article.url.toString(), fictionalArticle['url']);
      }
      for (final value in [
        null,
        '',
        42,
        {},
        'http://images.ntv.com.tr/a.jpg',
        'https://images.ntv.com.tr.evil.test/a.jpg',
        'https://user@images.ntv.com.tr/a.jpg',
        'https://@images.ntv.com.tr/a.jpg',
        'https://images.ntv.com.tr\\@evil.test/a.jpg',
        'https://images.ntv.com.tr./a.jpg',
        'https://images.ntv.com.tr:443/a.jpg',
        'https://127.0.0.1/a.jpg',
        'https://localhost/a.jpg',
        'data:image/png;base64,abc',
        '//images.ntv.com.tr/a.jpg',
        'https://images.ntv.com.tr:444/a.jpg',
        'https://images.ntv.com.tr/a.jpg#fragment',
        ' https://images.ntv.com.tr/a.jpg',
        'https://images.ntv.com.tr/a b.jpg',
        'https://images.ntv.com.tr/',
      ]) {
        final dynamic article = Article.fromJson({
          ...fictionalArticle,
          'imageUrl': value,
        });
        expect(article.imageUrl, isNull, reason: '$value');
      }
      final dynamic oldArticle = Article.fromJson(fictionalArticle);
      expect(oldArticle.imageUrl, isNull);
    },
  );
  test('rejects unsuccessful article and category HTTP responses', () async {
    final api = NewsApi(
      client: MockClient(
        (request) async => http.Response(
          request.url.path.endsWith('categories')
              ? '[]'
              : pageBody(empty: true),
          503,
        ),
      ),
    );
    await expectLater(api.categories(), throwsA(isA<StateError>()));
    await expectLater(api.articles(), throwsA(isA<StateError>()));
  });
  test('parses a null CVE without inventing a vulnerability identifier', () {
    expect(
      Article.fromJson({...fictionalArticle, 'cveId': null}).cveId,
      isNull,
    );
  });
  test('supports configured API origin and omits blank filters', () async {
    final requests = <Uri>[];
    final api = NewsApi(
      baseUrl: 'https://example.com/',
      client: MockClient((request) async {
        requests.add(request.url);
        return http.Response(
          request.url.path.endsWith('categories')
              ? '[]'
              : pageBody(empty: true),
          200,
        );
      }),
    );
    expect(await api.categories(), isEmpty);
    final page = await api.articles(q: '   ');
    expect(page.items, isEmpty);
    expect(requests.first.toString(), 'https://example.com/api/categories');
    expect(
      requests.last.toString(),
      'https://example.com/api/articles?page=1&pageSize=20',
    );
  });
  test(
    'encodes filters and parses paged article contract including nullable CVE',
    () async {
      final dynamic api = NewsApi(
        client: MockClient((request) async {
          expect(request.url.path, '/api/articles');
          expect(request.url.queryParameters, {
            'page': '2',
            'pageSize': '20',
            'category': 'siber-guvenlik',
            'q': 'güvenlik & ağ',
          });
          return http.Response.bytes(
            utf8.encode(pageBody(page: 2, total: 25)),
            200,
          );
        }),
      );
      final result = await api.articles(
        page: 2,
        category: 'siber-guvenlik',
        q: 'güvenlik & ağ',
      );
      expect(result.total, 25);
      expect(result.page, 2);
      expect(result.pageSize, 20);
      final article = result.items.single;
      expect(article.id, fictionalArticle['id']);
      expect(article.title, fictionalArticle['title']);
      expect(article.summary, fictionalArticle['summary']);
      expect(article.url.toString(), fictionalArticle['url']);
      expect(article.sourceName, fictionalArticle['sourceName']);
      expect(article.categorySlug, 'siber-guvenlik');
      expect(article.categoryName, 'Siber Güvenlik');
      expect(article.publishedAt.isUtc, true);
      expect(article.ingestedAt.minute, 1);
      expect(article.cveId, 'CVE-2026-0001');
    },
  );
  test('loads category contract from same-origin endpoint', () async {
    final api = NewsApi(
      client: MockClient((request) async {
        expect(request.url.toString(), '/api/categories');
        return http.Response(
          '[{"slug":"gundem","name":"Gündem"}]',
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );
    final categories = await api.categories();
    expect(categories.single.slug, 'gundem');
    expect(categories.single.name, 'Gündem');
  });
}
