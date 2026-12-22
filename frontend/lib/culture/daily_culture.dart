import 'culture_content.dart';
export 'culture_content.dart';

CultureQuote cultureQuoteFor(DateTime instant) =>
    cultureQuotes[turkeyDayNumber(instant) % cultureQuotes.length];
CultureMyth cultureMythFor(DateTime instant) =>
    cultureMyths[turkeyDayNumber(instant) % cultureMyths.length];

/// Fixed UTC+03 calendar shared by both culture sections. Civil midnight avoids
/// truncating a negative fractional epoch day toward zero.
int turkeyDayNumber(DateTime instant) {
  final date = instant.toUtc().add(const Duration(hours: 3));
  return DateTime.utc(
    date.year,
    date.month,
    date.day,
  ).difference(DateTime.utc(1970)).inDays;
}
