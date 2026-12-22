import 'dart:convert';

import 'package:http/http.dart' as http;

String _text(Map<String, dynamic> j, String key) {
  final value = j[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Eksik/geçersiz alan: $key');
  }
  return value;
}

int _integer(Map<String, dynamic> j, String key) {
  final value = j[key];
  if (value is! int) throw FormatException('Geçersiz sayı: $key');
  return value;
}

Uri tffSourceUri(String value) {
  final uri = Uri.parse(value);
  final host = uri.host.toLowerCase();
  if (uri.scheme != 'https' ||
      (host != 'tff.org' && !host.endsWith('.tff.org')) ||
      uri.userInfo.isNotEmpty ||
      (uri.hasPort && uri.port != 443)) {
    throw const FormatException('Geçersiz TFF bağlantısı');
  }
  return uri;
}

DateTime _date(String value) {
  if (!RegExp(r'(Z|[+-]\d{2}:\d{2})$').hasMatch(value)) {
    throw const FormatException('Tarih saat dilimi içermeli');
  }
  return DateTime.parse(value).toUtc();
}

class SuperLigStanding {
  SuperLigStanding.fromJson(Map<String, dynamic> j)
    : position = _integer(j, 'position'),
      team = _text(j, 'team'),
      played = _integer(j, 'played'),
      won = _integer(j, 'won'),
      drawn = _integer(j, 'drawn'),
      lost = _integer(j, 'lost'),
      goalsFor = _integer(j, 'goalsFor'),
      goalsAgainst = _integer(j, 'goalsAgainst'),
      goalDifference = _integer(j, 'goalDifference'),
      points = _integer(j, 'points');
  final String team;
  final int position,
      played,
      won,
      drawn,
      lost,
      goalsFor,
      goalsAgainst,
      goalDifference,
      points;
}

class SuperLigMatch {
  SuperLigMatch.fromJson(Map<String, dynamic> j)
    : id = _text(j, 'id'),
      homeTeam = _text(j, 'homeTeam'),
      awayTeam = _text(j, 'awayTeam'),
      date = j['date'] == null ? null : _date(j['date'] as String),
      homeScore = j['homeScore'] as int?,
      awayScore = j['awayScore'] as int?,
      status = _text(j, 'status'),
      sourceUrl = tffSourceUri(_text(j, 'sourceUrl')) {
    if (!const [
      'scoreAvailable',
      'scheduled',
      'timeUnknown',
    ].contains(status)) {
      throw const FormatException('Geçersiz maç durumu');
    }
    if (status == 'scoreAvailable' &&
        (homeScore == null || awayScore == null)) {
      throw const FormatException('Skor eksik');
    }
    if (status == 'scheduled' && date == null) {
      throw const FormatException('Maç tarihi eksik');
    }
  }
  final String id, homeTeam, awayTeam, status;
  final DateTime? date;
  final int? homeScore, awayScore;
  final Uri sourceUrl;
}

class SuperLigSnapshot {
  SuperLigSnapshot.fromJson(Map<String, dynamic> j)
    : sourceName = _text(j, 'sourceName'),
      sourceUrl = tffSourceUri(_text(j, 'sourceUrl')),
      season = _text(j, 'season'),
      roundLabel = _text(j, 'roundLabel'),
      fetchedAt = _date(_text(j, 'fetchedAt')),
      stale = j['stale'] as bool,
      standings = List.unmodifiable(
        (j['standings'] as List).map(
          (e) => SuperLigStanding.fromJson(e as Map<String, dynamic>),
        ),
      ),
      matches = List.unmodifiable(
        (j['matches'] as List).map(
          (e) => SuperLigMatch.fromJson(e as Map<String, dynamic>),
        ),
      );
  final String sourceName, season, roundLabel;
  final Uri sourceUrl;
  final DateTime fetchedAt;
  final bool stale;
  final List<SuperLigStanding> standings;
  final List<SuperLigMatch> matches;
  int? get currentWeek {
    final match = RegExp(r'^\s*(\d{1,2})\s*\.?\s*[Hh]afta\s*$')
        .firstMatch(roundLabel);
    final week = int.tryParse(match?.group(1) ?? '');
    return week != null && week >= 1 && week <= 60 ? week : null;
  }
}

class SuperLigApi {
  SuperLigApi({
    http.Client? client,
    this.baseUrl = '',
    DateTime Function()? now,
  }) : client = client ?? http.Client(),
       now = now ?? DateTime.now;
  final DateTime Function() now;
  final http.Client client;
  final String baseUrl;
  final Map<int?, Future<SuperLigSnapshot>> _snapshots = {};
  final Set<int?> _loading = {};
  final Map<int?, DateTime> _loadedAt = {};
  Future<SuperLigSnapshot> fetch({int? week, bool force = false}) {
    if (week != null && (week < 1 || week > 60)) {
      return Future.error(ArgumentError.value(week, 'week', '1–60 olmalı'));
    }
    // Even manual refresh joins an existing request, avoiding duplicate races.
    final existing = _snapshots[week];
    final loaded = _loadedAt[week];
    final age = loaded == null ? null : now().difference(loaded);
    final fresh =
        age != null && !age.isNegative && age < const Duration(minutes: 5);
    if (existing != null && (_loading.contains(week) || (!force && fresh))) {
      return existing;
    }
    _loading.add(week);
    final request = _load(week);
    _snapshots[week] = request;
    request.then(
      (_) {
        _loading.remove(week);
        _loadedAt[week] = now();
      },
      onError: (Object e, StackTrace s) {
        _loading.remove(week);
        if (identical(_snapshots[week], request)) {
          _snapshots.remove(week);
          _loadedAt.remove(week);
        }
      },
    );
    return request;
  }

  Future<SuperLigSnapshot> _load(int? week) async {
    final uri = Uri.parse(
      '${baseUrl.replaceFirst(RegExp(r'/+$'), '')}/api/sports/super-lig',
    ).replace(queryParameters: week == null ? null : {'week': '$week'});
    final response = await client.get(uri).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw StateError('HTTP ${response.statusCode}');
    }
    try {
      return SuperLigSnapshot.fromJson(
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
      );
    } catch (_) {
      throw const FormatException('Süper Lig verisi geçersiz');
    }
  }
}
