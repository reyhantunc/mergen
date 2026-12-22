import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/discover/astrology_content.dart';
import 'package:mergen_frontend/discover/astrology_sky.dart';
import 'package:mergen_frontend/discover/astrology_sky_data.dart';

int words(String text) => text.trim().split(RegExp(r'\s+')).length;

void main() {
  test('12 burcun her dönem için ayrı, yeterli uzunlukta özgün ana yazısı var', () {
    expect(signEditorials.length, 12);
    expect(weeklyEditorials.length, 12);
    expect(monthlyEditorials.length, 12);
    final inventory = <String, List<int>>{};
    for (final period in ReadingPeriod.values) {
      final allTexts = <String>{};
      final counts = <int>[];
      final minimum = const [120, 150, 180][period.index];
      for (var sign = 0; sign < 12; sign++) {
        for (var rotation = 0; rotation < 2; rotation++) {
          final instant = switch (period) {
            ReadingPeriod.daily => DateTime.utc(2026, 12, 7 + rotation),
            ReadingPeriod.weekly => DateTime.utc(2026, 12, 7 + rotation * 7),
            ReadingPeriod.monthly => DateTime.utc(2026, 12 + rotation),
          };
          final text = periodEditorial(sign, instant, period);
          final count = words(text);
          expect(
            count,
            greaterThanOrEqualTo(minimum),
            reason: '${signEditorials[sign].name} $period',
          );
          counts.add(count);
          var normalized = text;
          for (final profile in signEditorials) {
            normalized = normalized.replaceAll(profile.name, 'BURÇ');
          }
          allTexts.add(normalized);
          expect(text, isNot(contains('kesinlikle olacak')));
          expect(text, isNot(contains('gezegenler nedeniyle')));
        }
      }
      expect(
        allTexts.length,
        24,
        reason: '$period: only sign names must not be swapped',
      );
      inventory[period.name] = counts;
    }
    // Printed only by real test execution; copied to the implementation report.
    // ignore: avoid_print
    print('Editorial words (24 variants each): $inventory');
    expect(signEditorials.map((s) => s.stone).toSet().length, 12);
    expect(signEditorials.map((s) => s.element), [
      'Ateş',
      'Toprak',
      'Hava',
      'Su',
      'Ateş',
      'Toprak',
      'Hava',
      'Su',
      'Ateş',
      'Toprak',
      'Hava',
      'Su',
    ]);
    expect(signEditorials.map((s) => s.modality), [
      'Öncü',
      'Sabit',
      'Değişken',
      'Öncü',
      'Sabit',
      'Değişken',
      'Öncü',
      'Sabit',
      'Değişken',
      'Öncü',
      'Sabit',
      'Değişken',
    ]);
  });

  test(
    'Türkiye günlük sınırı UTC 21:00; hafta pazartesi; yıl ve artık ay doğru',
    () {
      final before = DateTime.utc(2026, 12, 6, 20, 59, 59);
      final after = DateTime.utc(2026, 12, 6, 21);
      expect(astroDate(turkeyDay(before)), '06.12.2026');
      expect(astroDate(turkeyDay(after)), '07.12.2026');
      expect(
        EditorialPeriod(before, ReadingPeriod.weekly).label,
        '30.11.2026 – 06.12.2026',
      );
      expect(
        EditorialPeriod(after, ReadingPeriod.weekly).label,
        '07.12.2026 – 13.12.2026',
      );
      final rollover = DateTime.utc(2026, 12, 31, 21);
      expect(
        EditorialPeriod(rollover, ReadingPeriod.weekly).label,
        '28.12.2026 – 03.01.2027',
      );
      expect(
        EditorialPeriod(rollover, ReadingPeriod.monthly).label,
        '01.01.2027 – 31.01.2027',
      );
      expect(
        EditorialPeriod(DateTime.utc(2028, 2, 12), ReadingPeriod.monthly).label,
        '01.02.2028 – 29.02.2028',
      );
      expect(
        EditorialPeriod(DateTime.utc(2027, 2, 12), ReadingPeriod.monthly).label,
        '01.02.2027 – 28.02.2027',
      );
      for (final period in ReadingPeriod.values) {
        final a = periodEditorial(4, DateTime.utc(2026, 12, 7, 1), period);
        final b = periodEditorial(
          4,
          DateTime.parse('2026-12-07T23:59:59+03:00'),
          period,
        );
        expect(a, b);
      }
    },
  );

  test('Üretilmiş bütün olaylar diskteki gerçek USNO ham yanıtlarıyla aynıdır', () {
    final moon = <(String, String)>[];
    final seasons = <(String, String)>[];
    for (var year = 2025; year <= 2029; year++) {
      for (final kind in ['moon', 'seasons']) {
        final raw = jsonDecode(
          File('tool/astro_sources/$kind-$year.json').readAsStringSync(),
        ) as Map<String, dynamic>;
        expect(raw['apiversion'], '4.0.1');
        final data = raw[kind == 'moon' ? 'phasedata' : 'data'] as List;
        if (kind == 'moon') {
          expect(data.length, raw['numphases']);
        } else {
          expect(raw['tz'], 0);
          expect(raw['dst'], false);
        }
        for (final dynamic e in data) {
          final label = e[kind == 'moon' ? 'phase' : 'phenom'] as String;
          if (kind == 'seasons' && !{'Equinox', 'Solstice'}.contains(label)) {
            continue;
          }
          final stamp =
              '${e['year']}-${e['month'].toString().padLeft(2, '0')}-${e['day'].toString().padLeft(2, '0')}T${e['time']}:00Z';
          (kind == 'moon' ? moon : seasons).add((stamp, label));
        }
      }
    }
    expect(skyMoonRecords, moon);
    expect(skySeasonsRecords, seasons);
    expect(moon.length, 247);
    expect(seasons.length, 20);
    expect(DateTime.tryParse(skyRetrievedUtc), isNotNull);
    expect(skyDocumentationUrl, 'https://aa.usno.navy.mil/data/api');
  });

  test(
    '7 Aralık 2026 aralığı ve yaklaşan yeni ay/dolunay kaynak zamanları',
    () {
      final sky = SkySnapshot.at(DateTime.utc(2026, 12, 7, 12))!;
      expect(sky.phaseInterval, 'Son dördün → Yeni ay');
      expect(sky.direction, 'Küçülen Ay');
      expect(skyLocalTime(sky.previousPhase.instant), '01.12.2026 09:08');
      expect(skyLocalTime(sky.nextNewMoon.instant), '09.12.2026 03:52');
      expect(skyLocalTime(sky.nextFullMoon.instant), '24.12.2026 04:28');
      expect(sky.todayPhases, isEmpty);
      expect(sky.seasonStart.seasonName, 'Sonbahar');
      expect(skyLocalTime(sky.nextSeason.instant), '21.12.2026 23:50');
    },
  );

  test('Ana Ay evresi tam olay anında değişir; yüzde/ara evre üretilmez', () {
    final event = DateTime.utc(2026, 12, 9, 0, 52);
    expect(
      SkySnapshot.at(event.subtract(const Duration(seconds: 1)))!.phaseInterval,
      'Son dördün → Yeni ay',
    );
    expect(SkySnapshot.at(event)!.phaseInterval, 'Yeni ay → İlk dördün');
    expect(SkySnapshot.at(event)!.direction, 'Büyüyen Ay');
    final full = DateTime.utc(2026, 12, 24, 1, 28);
    expect(
      SkySnapshot.at(full.subtract(const Duration(seconds: 1)))!.phaseInterval,
      'İlk dördün → Dolunay',
    );
    expect(SkySnapshot.at(full)!.phaseInterval, 'Dolunay → Son dördün');
    expect(SkySnapshot.at(full)!.direction, 'Küçülen Ay');
  });

  test('Dolunay gün etiketi UT gününde değil Türkiye olay gününde', () {
    final beforeMidnight = SkySnapshot.at(
      DateTime.utc(2026, 2, 1, 20, 59, 59),
    )!;
    final sameLocalDay = SkySnapshot.at(DateTime.utc(2026, 2, 1, 21))!;
    final nextDay = SkySnapshot.at(DateTime.utc(2026, 2, 2, 21))!;
    expect(
      beforeMidnight.todayPhases.where((e) => e.kind == 'Full Moon'),
      isEmpty,
    );
    final full = sameLocalDay.todayPhases.single;
    expect(full.kind, 'Full Moon');
    expect(skyLocalTime(full.instant), '02.02.2026 01:09');
    expect(nextDay.todayPhases.where((e) => e.kind == 'Full Moon'), isEmpty);
  });

  test('Mevsimler gerçek ekinoks/gündönümü anında değişir', () {
    final transitions = [
      (DateTime.utc(2026, 3, 20, 14, 46), 'Kış', 'İlkbahar'),
      (DateTime.utc(2026, 6, 21, 8, 24), 'İlkbahar', 'Yaz'),
      (DateTime.utc(2026, 9, 23, 0, 5), 'Yaz', 'Sonbahar'),
      (DateTime.utc(2026, 12, 21, 20, 50), 'Sonbahar', 'Kış'),
    ];
    for (final t in transitions) {
      expect(
        SkySnapshot.at(t.$1.subtract(const Duration(seconds: 1)))!
            .seasonStart
            .seasonName,
        t.$2,
      );
      expect(SkySnapshot.at(t.$1)!.seasonStart.seasonName, t.$3);
    }
    expect(
      SkySnapshot.at(DateTime.utc(2026, 12, 1))!.seasonStart.seasonName,
      'Sonbahar',
    );
  });

  test(
    'Destek tam Türkiye 2026–2028 yılları; komşular yıl sınırını tamamlar',
    () {
      expect(SkySnapshot.at(DateTime.utc(2025, 12, 31, 20, 59, 59)), isNull);
      final start = SkySnapshot.at(DateTime.utc(2025, 12, 31, 21))!;
      expect(start.previousPhase.instant.year, 2025);
      expect(start.nextPhase.instant.year, 2026);
      expect(start.seasonStart.instant.year, 2025);
      final end = SkySnapshot.at(DateTime.utc(2028, 12, 31, 20, 59, 59))!;
      expect(end.nextNewMoon.instant.year, 2029);
      expect(end.nextFullMoon.instant.year, 2029);
      expect(end.nextSeason.instant.year, 2029);
      expect(SkySnapshot.at(DateTime.utc(2028, 12, 31, 21)), isNull);
      expect(SkySnapshot.at(DateTime.utc(2040)), isNull);
      for (var year = 2026; year <= 2028; year++) {
        for (var month = 1; month <= 12; month++) {
          final sky = SkySnapshot.at(DateTime.utc(year, month, 15))!;
          expect(sky.previousPhase.instant.isAfter(sky.instant), false);
          expect(sky.nextPhase.instant.isAfter(sky.instant), true);
          expect(sky.nextNewMoon.instant.isBefore(sky.instant), false);
          expect(sky.nextFullMoon.instant.isBefore(sky.instant), false);
        }
      }
    },
  );
}
