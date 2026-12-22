import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mergen_frontend/api.dart';
import 'package:mergen_frontend/main.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('news homepage opens Mola without disrupting news navigation', (
    tester,
  ) async {
    final api = NewsApi(
      client: MockClient(
        (request) async => http.Response.bytes(
          utf8.encode(
            request.url.path.endsWith('categories')
                ? '[]'
                : '{"items":[],"total":0,"page":1,"pageSize":20}',
          ),
          200,
        ),
      ),
    );
    await tester.pumpWidget(MergenApp(initialMixed: false, api: api));
    await tester.pumpAndSettle();
    expect(find.text('Mergen Mola'), findsOneWidget);
    await tester.tap(find.text('Mergen Mola'));
    await tester.pumpAndSettle();
    expect(find.text('Manşet Yapbozu'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Haber akışı'), findsOneWidget);
  });
}
