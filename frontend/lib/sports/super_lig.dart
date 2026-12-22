import '../theme/app_theme.dart';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'super_lig_api.dart';

const _notice = 'TFF güncellemelerine bağlıdır; anlık skor garantisi yok.';
String _turkishTime(DateTime date) {
  final d = date.toUtc().add(Duration(hours: 3));
  String pad(int n) => n.toString().padLeft(2, '0');
  return '${pad(d.day)}.${pad(d.month)}.${d.year} ${pad(d.hour)}:${pad(d.minute)}';
}

Future<void> _openSource(BuildContext context, Uri uri) async {
  try {
    final safe = tffSourceUri(uri.toString());
    if (await launchUrl(safe, mode: LaunchMode.externalApplication)) return;
  } catch (_) {
    /* Report launch failure, not a silent no-op. */
  }
  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('TFF bağlantısı açılamadı.')));
  }
}

class SuperLigCorner extends StatelessWidget {
  const SuperLigCorner({super.key, required this.api});
  final SuperLigApi api;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: 280),
    child: _LigView(api: api),
  );
}

class _LigView extends StatefulWidget {
  const _LigView({required this.api});
  final SuperLigApi api;
  @override
  State<_LigView> createState() => _LigViewState();
}

class _LigViewState extends State<_LigView> {
  late Future<SuperLigSnapshot> _future;
  @override
  void initState() {
    super.initState();
    _future = widget.api.fetch();
  }

  @override
  void didUpdateWidget(covariant _LigView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.api != widget.api) _future = widget.api.fetch();
  }

  void _reload() => setState(() {
    _future = widget.api.fetch(force: true);
  });
  @override
  Widget build(BuildContext context) => Material(
    color: MergenColors.of(context).panel,
    borderRadius: BorderRadius.circular(16),
    child: Padding(
      padding: EdgeInsets.all(12),
      child: DefaultTextStyle.merge(
        style: TextStyle(
          fontFamily: 'MergenSans',
          color: MergenColors.of(context).text,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Süper Lig',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: MergenColors.of(context).accent,
              ),
            ),
            FutureBuilder<SuperLigSnapshot>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snapshot.hasError || !snapshot.hasData) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Süper Lig verileri alınamadı.'),
                      TextButton(
                        onPressed: _reload,
                        child: Text('Tekrar dene'),
                      ),
                    ],
                  );
                }
                final data = snapshot.requireData;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${data.season} • ${data.roundLabel}'),
                    SizedBox(height: 12),
                    Text(
                      'İlk ${data.standings.length < 5 ? data.standings.length : 5} / ${data.standings.length} takım',
                    ),
                    Row(
                      children: [
                        SizedBox(width: 24, child: Text('#')),
                        Expanded(child: Text('Takım')),
                        SizedBox(width: 28, child: Text('O')),
                        SizedBox(width: 28, child: Text('P')),
                      ],
                    ),
                    if (data.standings.isEmpty)
                      Text('Puan durumu henüz yayımlanmadı.'),
                    for (final row in data.standings.take(5))
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(width: 24, child: Text('${row.position}')),
                            Expanded(child: Text(row.team)),
                            SizedBox(width: 28, child: Text('${row.played}')),
                            SizedBox(
                              width: 28,
                              child: Text(
                                '${row.points}',
                                style: TextStyle(
                                  color: MergenColors.of(context).accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Divider(),
                    Text(
                      '${data.roundLabel} maçları',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    if (data.matches.isEmpty)
                      Text('Bu hafta için maç bulunamadı.'),
                    for (final match in data.matches.take(3))
                      _MatchTile(match: match),
                    if (data.matches.length > 3)
                      Text(
                        'İlk 3 / ${data.matches.length} maç; tümü ayrıntı sayfasında.',
                      ),
                    _Source(data: data),
                    TextButton(onPressed: _reload, child: Text('Yenile')),
                  ],
                );
              },
            ),
            SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.pushNamed(context, '/super-lig'),
              child: Text(
                'Tüm puan durumu ve maçlar',
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class SuperLigPage extends StatefulWidget {
  const SuperLigPage({super.key, required this.api});
  final SuperLigApi api;
  @override
  State<SuperLigPage> createState() => _SuperLigPageState();
}

class _SuperLigPageState extends State<SuperLigPage> {
  int? _week;
  late Future<SuperLigSnapshot> _future;
  @override
  void initState() {
    super.initState();
    _future = widget.api.fetch();
  }

  void _load(int? week, {bool force = false}) => setState(() {
    _week = week;
    _future = widget.api.fetch(week: week, force: force);
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text('Süper Lig'),
      actions: [
        IconButton(
          tooltip: 'Süper Lig verilerini yenile',
          onPressed: () => _load(_week, force: true),
          icon: Icon(Icons.refresh),
        ),
      ],
    ),
    body: SingleChildScrollView(
      padding: EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 1100),
          child: FutureBuilder<SuperLigSnapshot>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return Padding(
                  padding: EdgeInsets.all(48),
                  child: Center(
                    child: CircularProgressIndicator(
                      semanticsLabel: 'Süper Lig verileri yükleniyor',
                    ),
                  ),
                );
              }
              if (snapshot.hasError || !snapshot.hasData) {
                return Column(
                  children: [
                    Text('Süper Lig verileri alınamadı.'),
                    SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => _load(_week, force: true),
                      child: Text('Tekrar dene'),
                    ),
                    TextButton(
                      onPressed: () => _load(null, force: true),
                      child: Text('TFF varsayılan haftasına dön'),
                    ),
                  ],
                );
              }
              final data = snapshot.requireData;
              final week = data.currentWeek;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${data.season} · ${data.roundLabel}',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 12),
                  _Source(data: data),
                  SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: week != null && week > 1
                            ? () => _load(week - 1)
                            : null,
                        child: Text('Önceki hafta'),
                      ),
                      OutlinedButton(
                        onPressed: week != null && week < 60
                            ? () => _load(week + 1)
                            : null,
                        child: Text('Sonraki hafta'),
                      ),
                      TextButton(
                        onPressed: () => _load(null),
                        child: Text('TFF varsayılan haftası'),
                      ),
                    ],
                  ),
                  SizedBox(height: 28),
                  Text(
                    'Puan durumu',
                    style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '${data.standings.length} takım · Sıralama TFF’nin yayımladığı sıradır.',
                  ),
                  SizedBox(height: 12),
                  if (data.standings.isEmpty)
                    Text('Puan durumu henüz yayımlanmadı.')
                  else
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columnSpacing: 18,
                        horizontalMargin: 12,
                        dataRowMinHeight: 56,
                        dataRowMaxHeight:
                            64.0 *
                            (MediaQuery.textScalerOf(context).scale(14) / 14)
                                .clamp(1.0, double.infinity),
                        columns: [
                          for (final title in [
                            '#',
                            'Takım',
                            'O',
                            'G',
                            'B',
                            'M',
                            'A',
                            'Y',
                            'AV',
                            'P',
                          ])
                            DataColumn(label: Text(title)),
                        ],
                        rows: [
                          for (final row in data.standings)
                            DataRow(
                              cells: [
                                DataCell(Text('${row.position}')),
                                DataCell(
                                  SizedBox(width: 220, child: Text(row.team)),
                                ),
                                for (final n in [
                                  row.played,
                                  row.won,
                                  row.drawn,
                                  row.lost,
                                  row.goalsFor,
                                  row.goalsAgainst,
                                  row.goalDifference,
                                  row.points,
                                ])
                                  DataCell(Text('$n')),
                              ],
                            ),
                        ],
                      ),
                    ),
                  SizedBox(height: 8),
                  Text(
                    'O: Oynanan · G: Galibiyet · B: Beraberlik · M: Mağlubiyet · A/Y: Atılan/Yenilen gol · AV: Averaj · P: Puan',
                    style: TextStyle(
                      fontSize: 12,
                      color: MergenColors.of(context).muted,
                    ),
                  ),
                  SizedBox(height: 28),
                  Text(
                    '${data.roundLabel} maçları',
                    style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
                  ),
                  if (data.matches.isEmpty)
                    Text('Bu hafta için maç bulunamadı.'),
                  for (final match in data.matches)
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: _MatchTile(match: match),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}

class _Source extends StatelessWidget {
  const _Source({required this.data});
  final SuperLigSnapshot data;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (data.stale)
        Text(
          'Önbellek • güncelliğini yitirmiş olabilir',
          style: TextStyle(color: MergenColors.of(context).warning),
        ),
      Text('Son başarılı güncelleme: ${_turkishTime(data.fetchedAt)} (TSİ)'),
      TextButton(
        onPressed: () => _openSource(context, data.sourceUrl),
        child: Text('Kaynak: ${data.sourceName}'),
      ),
      Text(
        _notice,
        style: TextStyle(fontSize: 12, color: MergenColors.of(context).muted),
      ),
    ],
  );
}

class _MatchTile extends StatelessWidget {
  const _MatchTile({required this.match});
  final SuperLigMatch match;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          match.date == null
              ? 'Tarih/saat açıklanmadı'
              : '${_turkishTime(match.date!)} (TSİ)',
          style: TextStyle(fontSize: 12, color: MergenColors.of(context).muted),
        ),
        Text('${match.homeTeam} — ${match.awayTeam}'),
        Text(
          '${match.homeScore ?? '–'} : ${match.awayScore ?? '–'}',
          style: TextStyle(
            color: MergenColors.of(context).accent,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(switch (match.status) {
          'scoreAvailable' => 'Skor mevcut',
          'scheduled' => 'Planlandı',
          _ => 'Saat bekleniyor',
        }, style: TextStyle(fontSize: 12)),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => _openSource(context, match.sourceUrl),
            child: Text('TFF maç detayı'),
          ),
        ),
      ],
    ),
  );
}
