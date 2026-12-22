import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

String _fold(String value) =>
    value.trim().replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase();

List<String> _options(List<String> values, int maximum) {
  final clean = values.map((value) => value.trim()).toList();
  if (clean.length < 2 ||
      clean.length > maximum ||
      clean.any((v) => v.isEmpty)) {
    throw ArgumentError('2–$maximum dolu seçenek girin.');
  }
  if (clean.map(_fold).toSet().length != clean.length) {
    throw ArgumentError('Seçenekler birbirinden farklı olmalı.');
  }
  return clean;
}

class ChanceTools {
  ChanceTools({Random? random}) : _random = random ?? Random();
  final Random _random;
  String pick(List<String> options) {
    final clean = _options(options, 10);
    return clean[_random.nextInt(clean.length)];
  }

  String toss() => _random.nextBool() ? 'Yazı' : 'Tura';
}

class ScoreResult {
  ScoreResult(List<double> totals, List<String> leaders)
    : totals = List.unmodifiable(totals),
      leaders = List.unmodifiable(leaders);
  final List<double> totals;
  final List<String> leaders;
}

ScoreResult scoreAlternatives(
  List<String> alternatives,
  List<List<num>> scores,
) {
  final names = _options(alternatives, 4);
  if (scores.length != names.length ||
      scores.any(
        (row) =>
            row.length != 3 ||
            row.any((score) => !score.isFinite || score < 0 || score > 10),
      )) {
    throw ArgumentError('Her ölçüt için 0–10 arasında bir puan girin.');
  }
  final totals = scores
      .map((row) => row.fold<double>(0, (sum, score) => sum + score))
      .toList();
  final highest = totals.reduce(max);
  return ScoreResult(totals, [
    for (var i = 0; i < names.length; i++)
      if ((totals[i] - highest).abs() < 0.000000001) names[i],
  ]);
}

class DecisionTools extends StatefulWidget {
  const DecisionTools({super.key, this.random});
  final Random? random;
  @override
  State<DecisionTools> createState() => _DecisionToolsState();
}

class _DecisionToolsState extends State<DecisionTools> {
  late final ChanceTools _chance = ChanceTools(random: widget.random);
  final _optionsInput = TextEditingController();
  final _names = List.generate(4, (_) => TextEditingController());
  final _criteria = List.generate(
    3,
    (i) => TextEditingController(text: 'Ölçüt ${i + 1}'),
  );
  final _scores = List.generate(
    4,
    (_) => List.generate(3, (_) => TextEditingController()),
  );
  int _mode = 0;
  int _count = 2;
  int _heads = 0;
  int _tails = 0;
  String? _pick;
  String? _coin;
  String? _error;
  ScoreResult? _result;
  void _invalidate() => setState(() {
    _result = null;
    _error = null;
  });
  void _choose() {
    setState(() {
      _error = null;
      _pick = null;
      try {
        _pick = _chance.pick(_optionsInput.text.split('\n'));
      } on ArgumentError catch (error) {
        _error = error.message.toString();
      }
    });
  }

  void _calculate() {
    setState(() {
      _result = null;
      _error = null;
      try {
        final criteria = _criteria.map((c) => c.text.trim()).toList();
        if (criteria.any((v) => v.isEmpty) ||
            criteria.map(_fold).toSet().length != 3) {
          throw ArgumentError('Üç farklı, dolu ölçüt adı girin.');
        }
        _result = scoreAlternatives(
          _names.take(_count).map((c) => c.text).toList(),
          _scores
              .take(_count)
              .map(
                (row) => row
                    .map(
                      (c) =>
                          double.tryParse(c.text.trim().replaceAll(',', '.')) ??
                          double.nan,
                    )
                    .toList(),
              )
              .toList(),
        );
      } on ArgumentError catch (error) {
        _error = error.message.toString();
      }
    });
  }

  @override
  void dispose() {
    _optionsInput.dispose();
    for (final controller in [
      ..._names,
      ..._criteria,
      ..._scores.expand((row) => row),
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Widget _input(
    TextEditingController controller,
    String label,
    String key, {
    bool numeric = false,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: TextField(
      key: ValueKey(key),
      controller: controller,
      keyboardType: numeric
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      maxLength: numeric ? 12 : 80,
      decoration: InputDecoration(
        labelText: label,
        counterText: '',
        border: const OutlineInputBorder(),
      ),
      onChanged: (_) => _invalidate(),
    ),
  );
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Karar Araçları',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const Text(
                'Veriler yalnızca bu sayfanın belleğinde kalır; sunucuya gönderilmez. Sayfadan ayrılınca silinir.',
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (var i = 0; i < 3; i++)
                    ChoiceChip(
                      label: Text(
                        [
                          'Rastgele Seç',
                          'Yazı / Tura',
                          'Puanlayarak Karşılaştır',
                        ][i],
                      ),
                      selected: _mode == i,
                      onSelected: (_) => setState(() {
                        _mode = i;
                        _error = null;
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (_mode == 0) ...[
                const Text(
                  'Şansa dayalıdır; her seçeneğin olasılığı eşittir. Tavsiye değildir.',
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const ValueKey('pick-options'),
                  controller: _optionsInput,
                  minLines: 3,
                  maxLines: 10,
                  maxLength: 1000,
                  decoration: const InputDecoration(
                    labelText: 'Seçenekler (2–10)',
                    helperText: 'Her satıra farklı bir seçenek yazın.',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {
                    _pick = null;
                    _error = null;
                  }),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _choose,
                  child: Text(_pick == null ? 'Seç' : 'Yeniden seç'),
                ),
                if (_pick != null)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      'Seçilen: $_pick',
                      key: const ValueKey('pick-result'),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
              ],
              if (_mode == 1) ...[
                const Text(
                  'Şansa dayalıdır; yazı ve tura eşit olasılıklıdır. Tavsiye değildir.',
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  icon: const Icon(Icons.toll),
                  label: const Text('At'),
                  onPressed: () => setState(() {
                    _coin = _chance.toss();
                    if (_coin == 'Yazı') {
                      _heads++;
                    } else {
                      _tails++;
                    }
                  }),
                ),
                if (_coin != null)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      'Sonuç: $_coin',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                Text('Toplam atış: ${_heads + _tails}'),
                Text('Yazı: $_heads • Tura: $_tails'),
                TextButton(
                  onPressed: () => setState(() {
                    _heads = 0;
                    _tails = 0;
                    _coin = null;
                  }),
                  child: const Text('Sayaçları temizle'),
                ),
              ],
              if (_mode == 2) ...[
                const Text(
                  'Kendi tercihlerinize göre karşılaştırın; nesnel tavsiye değildir. Her ölçüte 0–10 puan verin; yüksek puan daha iyi demektir. Üç ölçüt eşit ağırlıktadır.',
                ),
                for (var j = 0; j < 3; j++)
                  _input(_criteria[j], 'Ölçüt ${j + 1} adı', 'criterion-$j'),
                for (var i = 0; i < _count; i++)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          _input(
                            _names[i],
                            'Alternatif ${i + 1}',
                            'alternative-$i',
                          ),
                          for (var j = 0; j < 3; j++)
                            _input(
                              _scores[i][j],
                              '${_criteria[j].text} (0–10)',
                              'score-$i-$j',
                              numeric: true,
                            ),
                        ],
                      ),
                    ),
                  ),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed: _count < 4
                          ? () => setState(() {
                              _count++;
                              _result = null;
                              _error = null;
                            })
                          : null,
                      icon: const Icon(Icons.add),
                      label: const Text('Alternatif ekle'),
                    ),
                    TextButton.icon(
                      onPressed: _count > 2
                          ? () => setState(() {
                              _count--;
                              _result = null;
                              _error = null;
                            })
                          : null,
                      icon: const Icon(Icons.remove),
                      label: const Text('Son alternatifi kaldır'),
                    ),
                  ],
                ),
                FilledButton(
                  onPressed: _calculate,
                  child: const Text('Toplamları göster'),
                ),
                if (_result != null)
                  Semantics(
                    liveRegion: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < _count; i++)
                          Text(
                            '${_names[i].text.trim()}: ${_result!.totals[i].toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '')} puan',
                          ),
                        Text(
                          '${_result!.leaders.length > 1 ? 'Eşitlik' : 'Tercih puanı en yüksek'}: ${_result!.leaders.join(', ')}',
                        ),
                      ],
                    ),
                  ),
              ],
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class MemoryGame extends StatefulWidget {
  const MemoryGame({super.key, this.random});
  final Random? random;
  @override
  State<MemoryGame> createState() => _MemoryGameState();
}

class _MemoryGameState extends State<MemoryGame> {
  late final MemoryBoard _game = MemoryBoard(random: widget.random);
  Timer? _timer;
  static const _icons = [
    Icons.star,
    Icons.favorite,
    Icons.bolt,
    Icons.park,
    Icons.pets,
    Icons.wb_sunny,
    Icons.music_note,
    Icons.anchor,
  ];
  static const _names = [
    'Yıldız',
    'Kalp',
    'Şimşek',
    'Ağaç',
    'Pati',
    'Güneş',
    'Nota',
    'Çapa',
  ];
  void _reveal(int index) {
    if (!_game.reveal(index)) return;
    setState(() {});
    if (_game.pendingMismatch) {
      _timer = Timer(const Duration(milliseconds: 850), () {
        if (mounted) setState(_game.hideMismatch);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Hafıza Oyunu',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const Text('İki kart açın, aynı sembolleri eşleştirin.'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 16,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Text('Hamle: ${_game.moves}'),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      _timer?.cancel();
                      setState(_game.restart);
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Yeni oyun'),
                  ),
                ],
              ),
              if (_game.won)
                Semantics(
                  liveRegion: true,
                  child: const Text('Tebrikler! Tüm çiftleri buldunuz.'),
                ),
              const SizedBox(height: 8),
              GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: List.generate(16, (index) {
                  final matched = _game.matched.contains(index);
                  final visible = matched || _game.faceUp.contains(index);
                  final symbol = _game.cards[index];
                  return OutlinedButton(
                    key: ValueKey('memory-card-$index'),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: visible
                          ? Theme.of(context).colorScheme.primaryContainer
                          : null,
                    ),
                    onPressed: matched || _game.pendingMismatch
                        ? null
                        : () => _reveal(index),
                    child: Icon(
                      visible ? _icons[symbol] : Icons.question_mark,
                      semanticLabel:
                          'Kart ${index + 1}: ${visible ? _names[symbol] : 'kapalı'}${matched ? ', eşleşti' : ''}',
                      color: visible
                          ? Theme.of(context).colorScheme.onPrimaryContainer
                          : null,
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Pure state machine; the widget owns the mismatch timer.
class MemoryBoard {
  MemoryBoard({Random? random}) : _random = random ?? Random() {
    restart();
  }
  final Random _random;
  List<int> _cards = [];
  final Set<int> _matched = {};
  final List<int> _faceUp = [];
  int moves = 0;
  List<int> get cards => List.unmodifiable(_cards);
  Set<int> get matched => Set.unmodifiable(_matched);
  List<int> get faceUp => List.unmodifiable(_faceUp);
  bool get pendingMismatch => _faceUp.length == 2;
  bool get won => _matched.length == 16;
  bool reveal(int index) {
    if (index < 0 ||
        index >= 16 ||
        pendingMismatch ||
        _matched.contains(index) ||
        _faceUp.contains(index)) {
      return false;
    }
    _faceUp.add(index);
    if (_faceUp.length == 2) {
      moves++;
      if (_cards[_faceUp[0]] == _cards[_faceUp[1]]) {
        _matched.addAll(_faceUp);
        _faceUp.clear();
      }
    }
    return true;
  }

  void hideMismatch() {
    _faceUp.clear();
  }

  void restart() {
    _cards = [for (var i = 0; i < 16; i++) i ~/ 2]..shuffle(_random);
    _matched.clear();
    _faceUp.clear();
    moves = 0;
  }
}
