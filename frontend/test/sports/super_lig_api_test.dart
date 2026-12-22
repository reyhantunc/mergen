import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mergen_frontend/sports/super_lig_api.dart';

Map<String, dynamic> sample({bool stale = false}) => {
  'sourceName': 'TFF',
  'sourceUrl': 'https://www.tff.org/default.aspx?pageID=198',
  'season': '2026-2027',
  'roundLabel': '9. Hafta',
  'fetchedAt': '2026-10-28T12:00:00Z',
  'stale': stale,
  'standings': List.generate(
    8,
    (i) => {
      'position': i + 1,
      'team': 'Uzun Sponsorlu Türkçe Takım ${i + 1}',
      'played': 8,
      'won': 3,
      'drawn': 2,
      'lost': 3,
      'goalsFor': 10,
      'goalsAgainst': 9,
      'goalDifference': 1,
      'points': 11 - i,
    },
  ),
  'matches': [
    {
      'id': '1',
      'date': '2026-10-28T20:00:00+03:00',
      'homeTeam': 'İstanbul',
      'awayTeam': 'İzmir',
      'homeScore': null,
      'awayScore': null,
      'status': 'scheduled',
      'sourceUrl': 'https://www.tff.org/Default.aspx?pageId=29&macId=1',
    },
    {
      'id': '2',
      'date': null,
      'homeTeam': 'Ankara',
      'awayTeam': 'Bursa',
      'homeScore': null,
      'awayScore': null,
      'status': 'timeUnknown',
      'sourceUrl': 'https://www.tff.org/Default.aspx?pageId=29&macId=2',
    },
    {
      'id': '3',
      'date': '2026-10-27T17:00:00Z',
      'homeTeam': 'Adana',
      'awayTeam': 'Sivas',
      'homeScore': 0,
      'awayScore': 2,
      'status': 'scoreAvailable',
      'sourceUrl': 'https://www.tff.org/Default.aspx?pageId=29&macId=3',
    },
  ],
};
http.Response response(Map<String, dynamic> value) =>
    http.Response.bytes(utf8.encode(jsonEncode(value)), 200);
void main() {
  test('client cache expires so reopening a page does not retain old standings forever', () async {
    var now = DateTime.utc(2026, 10, 28, 12);
    var calls = 0;
    final api = SuperLigApi(
      now: () => now,
      client: MockClient((_) async {
        calls++;
        return response(sample());
      }),
    );
    await api.fetch();
    await api.fetch();
    expect(calls, 1);
    now = now.add(const Duration(minutes: 6));
    await api.fetch();
    expect(calls, 2);
  });
  test(
    'shares requests, refreshes explicitly, validates week and recovers errors',
    () async {
      var calls = 0;
      final gate = Completer<http.Response>();
      final api = SuperLigApi(
        baseUrl: 'https://mergen.test/',
        client: MockClient((r) async {
          calls++;
          if (calls == 1) return gate.future;
          expect(r.url.queryParameters['week'], '10');
          return response(sample());
        }),
      );
      final first = api.fetch();
      final second = api.fetch(force: true);
      await Future<void>.delayed(Duration.zero);
      expect(calls, 1);
      gate.complete(response(sample()));
      expect(identical(await first, await second), isTrue);
      await api.fetch();
      expect(calls, 1);
      await api.fetch(week: 10);
      await api.fetch(week: 10, force: true);
      expect(calls, 3);
      await expectLater(api.fetch(week: 0), throwsArgumentError);
      await expectLater(api.fetch(week: 61), throwsArgumentError);
    },
  );
  test(
    'rejects HTTP errors and malformed JSON without caching failures',
    () async {
      var calls = 0;
      final api = SuperLigApi(
        client: MockClient((_) async {
          calls++;
          if (calls == 1) return http.Response('unavailable', 503);
          if (calls == 2) return http.Response('{oops', 200);
          return response(sample());
        }),
      );
      await expectLater(api.fetch(), throwsStateError);
      await expectLater(api.fetch(), throwsFormatException);
      expect((await api.fetch()).standings.length, 8);
    },
  );
  test(
    'rejects unsafe sources, invalid field types, status and dates',
    () async {
      for (final change in <void Function(Map<String, dynamic>)>[
        (j) => j['sourceUrl'] = 'https://tff.org.evil.test/',
        (j) => j['sourceUrl'] = 'http://www.tff.org/',
        (j) => j['standings'][0]['points'] = '12',
        (j) => j['matches'][0]['status'] = 'live',
        (j) => j['matches'][0]['date'] = '2026-10-28T20:00:00',
        (j) => j['fetchedAt'] = 'not-a-date',
      ]) {
        final j = sample();
        change(j);
        final api = SuperLigApi(client: MockClient((_) async => response(j)));
        await expectLater(api.fetch(), throwsFormatException);
      }
      final j = sample()..['roundLabel'] = 'TFF programı';
      expect(SuperLigSnapshot.fromJson(j).currentWeek, isNull);
    },
  );
  test(
    'decodes UTF8, provider order, null scores and explicit time zone',
    () async {
      final api = SuperLigApi(
        client: MockClient((_) async => response(sample())),
      );
      final data = await api.fetch();
      expect(data.standings.first.team, 'Uzun Sponsorlu Türkçe Takım 1');
      expect(data.matches.first.homeScore, isNull);
      expect(data.matches.last.homeScore, 0);
      expect(data.matches[1].status, 'timeUnknown');
      expect(data.currentWeek, 9);
      expect(data.fetchedAt.isUtc, isTrue);
    },
  );
}
