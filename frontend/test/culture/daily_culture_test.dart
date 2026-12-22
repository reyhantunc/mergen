import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/culture/daily_culture.dart';

void main() {
  test('every published source has retrieved evidence; all quote wording is verified', () {
    final manifest = jsonDecode(
      File('test/fixtures/culture/sources.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final sources = (manifest['sources'] as List).cast<Map<String, dynamic>>();
    expect(sources.length, 12);
    expect(sources.map((s) => s['url']).toSet().length, 12);
    for (final quote in cultureQuotes) {
      final source = sources.singleWhere((s) => s['url'] == quote.source.url);
      expect(source['status'], 200);
      expect(source['verifiedQuote'], quote.quote);
      expect((source['responseSha256'] as String).length, 64);
    }
    for (final myth in cultureMyths) {
      final source = sources.singleWhere((s) => s['url'] == myth.source.url);
      expect(source['status'], 200);
      expect(source['evidence'], isNotEmpty);
      expect(
        File('test/fixtures/culture/${source['evidenceFile']}')
            .existsSync(),
        isTrue,
      );
    }
  });
  test('sourced pools have seven distinct authors and seven myth IDs; no placeholders', () {
    expect(cultureQuotes.length, 7);
    expect(cultureQuotes.map((q) => q.author).toSet().length, 7);
    expect(cultureQuotes.map((q) => q.id).toSet().length, 7);
    expect(cultureMyths.length, 7);
    expect(cultureMyths.map((m) => m.id).toSet().length, 7);
    for (final q in cultureQuotes) {
      expect(q.quote.split(RegExp(r'\s+')).length, lessThanOrEqualTo(25));
      expect(q.context, isNotEmpty);
      expect(Uri.parse(q.source.url).scheme, 'https');
      expect(q.source.locator, isNotEmpty);
    }
    for (final m in cultureMyths) {
      expect(m.summary.length, greaterThan(100));
      expect(m.tradition, isNotEmpty);
      expect(m.caveat, isNotEmpty);
      expect(Uri.parse(m.source.url).scheme, 'https');
    }
  });
  test('rotation is continuous across epoch, leap/year boundary; repeats only after seven days', () {
    for (final start in [
      DateTime.utc(1969, 12, 28),
      DateTime.utc(2024, 2, 27),
      DateTime.utc(2026, 12, 29),
    ]) {
      final quotes = <String>{};
      final myths = <String>{};
      for (var n = 0; n < 7; n++) {
        final instant = start.add(Duration(days: n));
        quotes.add(cultureQuoteFor(instant).id);
        myths.add(cultureMythFor(instant).id);
        expect(
          cultureQuoteFor(instant),
          same(cultureQuoteFor(instant.add(const Duration(days: 7)))),
        );
        expect(
          cultureMythFor(instant),
          same(cultureMythFor(instant.add(const Duration(days: 7)))),
        );
      }
      expect(quotes.length, 7);
      expect(myths.length, 7);
    }
  });
  test('Turkey civil day crosses at 21 UTC, including pre-epoch and leap/year boundaries', () {
    expect(turkeyDayNumber(DateTime.utc(1970, 1, 1)), 0);
    expect(turkeyDayNumber(DateTime.utc(1969, 12, 31, 20, 59)), -1);
    expect(turkeyDayNumber(DateTime.utc(1969, 12, 31, 21)), 0);
    for (final midnight in [
      DateTime.utc(2026, 12, 31, 21),
      DateTime.utc(2024, 2, 28, 21),
      DateTime.utc(2024, 2, 29, 21),
    ]) {
      expect(
        turkeyDayNumber(midnight) -
            turkeyDayNumber(midnight.subtract(const Duration(seconds: 1))),
        1,
      );
    }
    expect(
      turkeyDayNumber(DateTime.parse('2026-12-08T00:00:00+03:00')),
      turkeyDayNumber(DateTime.utc(2026, 12, 7, 21)),
    );
  });
}
