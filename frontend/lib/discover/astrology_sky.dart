import 'astrology_content.dart' show astroDate, turkeyDay;
import 'astrology_sky_data.dart';
export 'astrology_sky_data.dart'
    show
        skyRetrievedUtc,
        skyDocumentationUrl,
        skySupportedFirstYear,
        skySupportedLastYear;

/// Nominal UT/UTC minute from the bundled source, not a new ephemeris calculation.
class SkyEvent {
  SkyEvent(String stamp, this.kind) : instant = DateTime.parse(stamp);
  final DateTime instant;
  final String kind;
  String get phaseName => const {
    'New Moon': 'Yeni ay',
    'First Quarter': 'İlk dördün',
    'Full Moon': 'Dolunay',
    'Last Quarter': 'Son dördün',
  }[kind]!;
  String get seasonName =>
      const {3: 'İlkbahar', 6: 'Yaz', 9: 'Sonbahar', 12: 'Kış'}[instant.month]!;
  String get seasonalEventName => const {
    3: 'İlkbahar ekinoksu',
    6: 'Yaz gündönümü',
    9: 'Sonbahar ekinoksu',
    12: 'Kış gündönümü',
  }[instant.month]!;
}

final _moonEvents = List<SkyEvent>.unmodifiable(
  skyMoonRecords.map((record) => SkyEvent(record.$1, record.$2)),
);
final _seasonEvents = List<SkyEvent>.unmodifiable(
  skySeasonsRecords.map((record) => SkyEvent(record.$1, record.$2)),
);

String skyLocalTime(DateTime instant) {
  final local = instant.toUtc().add(const Duration(hours: 3));
  return '${astroDate(local)} ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
}

class SkySnapshot {
  SkySnapshot._(
    this.instant,
    this.previousPhase,
    this.nextPhase,
    this.nextNewMoon,
    this.nextFullMoon,
    this.seasonStart,
    this.nextSeason,
    this.todayPhases,
  );
  final DateTime instant;
  final SkyEvent previousPhase, nextPhase, nextNewMoon, nextFullMoon;
  final SkyEvent seasonStart, nextSeason;
  final List<SkyEvent> todayPhases;

  /// Complete local years, with neighboring records for brackets at boundaries.
  static SkySnapshot? at(DateTime time) {
    final instant = time.toUtc();
    final day = turkeyDay(instant);
    if (day.year < skySupportedFirstYear || day.year > skySupportedLastYear) {
      return null;
    }
    final previous = _moonEvents.lastWhere((e) => !e.instant.isAfter(instant));
    final next = _moonEvents.firstWhere((e) => e.instant.isAfter(instant));
    SkyEvent upcoming(String kind) => _moonEvents.firstWhere(
      (e) => e.kind == kind && !e.instant.isBefore(instant),
    );
    return SkySnapshot._(
      instant,
      previous,
      next,
      upcoming('New Moon'),
      upcoming('Full Moon'),
      _seasonEvents.lastWhere((e) => !e.instant.isAfter(instant)),
      _seasonEvents.firstWhere((e) => e.instant.isAfter(instant)),
      List.unmodifiable(_moonEvents.where((e) => turkeyDay(e.instant) == day)),
    );
  }

  String get phaseInterval =>
      '${previousPhase.phaseName} → ${nextPhase.phaseName}';
  String get direction =>
      const {'New Moon', 'First Quarter'}.contains(previousPhase.kind)
      ? 'Büyüyen Ay'
      : 'Küçülen Ay';
}
