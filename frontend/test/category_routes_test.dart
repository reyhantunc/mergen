import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:mergen_frontend/api.dart';
import 'package:mergen_frontend/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_test.dart' show fictionalArticle;
import 'widget_test.dart' show categoriesBody, jsonResponse;
import 'sports/super_lig_api_test.dart' show response, sample;

void main() {
  for (final slug in ['teknoloji', 'siber-guvenlik']) {
    testWidgets('/$slug opens the requested category instead of the portal', (t) async {
      SharedPreferences.setMockInitialValues({'mergen.mixed-home.v1': true});
      final requested = <String?>[];
      final api = NewsApi(client: MockClient((r) async {
        if (r.url.path.endsWith('categories')) return jsonResponse(categoriesBody);
        if (r.url.path.contains('super-lig')) return response(sample());
        final category = r.url.queryParameters['category'];
        requested.add(category);
        return jsonResponse(jsonEncode({
          'items': [{...fictionalArticle, 'id': slug, 'title': 'Kategori testi: $slug', 'categorySlug': slug}],
          'total': 1, 'page': 1, 'pageSize': 20,
        }));
      }));
      await t.pumpWidget(MergenApp(api: api, initialRoute: '/$slug'));
      await t.pumpAndSettle();
      expect(find.byType(NewsHome), findsOneWidget);
      expect(requested, contains(slug));
      expect(find.text('Kategori testi: $slug'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
