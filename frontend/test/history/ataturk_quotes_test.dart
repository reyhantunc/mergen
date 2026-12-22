import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/history/ataturk_quotes.dart';

void main() {
  test(
    'selection uses the Turkey calendar day rather than UTC or local zone',
    () {
      final before = DateTime.parse('2026-12-03T20:59:59.999Z');
      final after = DateTime.parse('2026-12-03T21:00:00Z');
      expect(
        ataturkQuoteFor(before),
        same(ataturkQuoteFor(DateTime.parse('2026-12-03T00:00:00+03:00'))),
      );
      expect(ataturkQuoteFor(after), isNot(same(ataturkQuoteFor(before))));
      expect(
        ataturkQuoteFor(after),
        same(ataturkQuoteFor(DateTime.parse('2026-12-04T00:00:00+03:00'))),
      );
      expect(ataturkQuoteFor(after.toLocal()), same(ataturkQuoteFor(after)));
    },
  );

  test('selection handles leap days, year rollover, and pre-epoch dates', () {
    for (final date in [
      DateTime.utc(1969, 12, 30),
      DateTime.utc(1900),
      DateTime.utc(2024, 2, 28),
      DateTime.utc(2026, 12, 31),
    ]) {
      final days = DateTime.utc(
        date.year,
        date.month,
        date.day,
      ).difference(DateTime.utc(1970)).inDays;
      expect(
        ataturkQuoteFor(date),
        same(ataturkQuotes[((days % 15) + 15) % 15]),
      );
      expect(
        ataturkQuoteFor(date.add(const Duration(days: 1))),
        isNot(same(ataturkQuoteFor(date))),
      );
      expect(
        ataturkQuoteFor(date.add(const Duration(days: 15))),
        same(ataturkQuoteFor(date)),
      );
    }
  });

  test(
    'curated short quotations have unique text and official source metadata',
    () {
      expect(ataturkQuotes, hasLength(15));
      expect(ataturkQuotes.map((q) => q.quote).toSet(), hasLength(15));
      for (final q in ataturkQuotes) {
        expect(q.quote.trim(), isNotEmpty);
        expect(q.quote.split(' ').length, lessThanOrEqualTo(25));
        expect(q.sourceTitle, startsWith('Atatürk Araştırma Merkezi'));
        expect(Uri.parse(q.sourceUrl).scheme, 'https');
        expect(Uri.parse(q.sourceUrl).host, 'atam.gov.tr');
        expect(q.context.trim(), isNotEmpty);
      }
      expect(
        ataturkQuotes.first.quote,
        'Türkiye Cumhuriyeti’nin temeli kültürdür.',
      );
    },
  );
}
