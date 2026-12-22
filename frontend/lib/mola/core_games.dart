import '../theme/app_theme.dart';

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

String turkishUpper(String value) =>
    value.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();
const turkishAlphabet = 'ABCÇDEFGĞHIİJKLMNOÖPRSŞTUÜVYZ';

enum LetterMark { absent, present, exact }

List<LetterMark> markWord(String answer, String guess) {
  final marks = List.filled(5, LetterMark.absent);
  final counts = <String, int>{};
  for (var i = 0; i < 5; i++) {
    if (answer[i] == guess[i]) {
      marks[i] = LetterMark.exact;
    } else {
      counts[answer[i]] = (counts[answer[i]] ?? 0) + 1;
    }
  }
  for (var i = 0; i < 5; i++) {
    if (marks[i] != LetterMark.exact && (counts[guess[i]] ?? 0) > 0) {
      marks[i] = LetterMark.present;
      counts[guess[i]] = counts[guess[i]]! - 1;
    }
  }
  return marks;
}

// Hand-curated common Turkish words; no online dictionary or generated fixtures.
const wordPool = <String>[
  'KALEM',
  'KİTAP',
  'DENİZ',
  'GÜNEŞ',
  'BULUT',
  'ORMAN',
  'ÇİÇEK',
  'BAHAR',
  'SABAH',
  'AKŞAM',
  'KAPAK',
  'TABAK',
  'KABAK',
  'ÇANAK',
  'DOLAP',
  'DUVAR',
  'KİLİT',
  'SALON',
  'SEPET',
  'YATAK',
  'YORUM',
  'HABER',
  'RADYO',
  'EKRAN',
  'RESİM',
  'MÜZİK',
  'ŞARKI',
  'KÖPRÜ',
  'SOKAK',
  'ŞEHİR',
  'KÖPEK',
  'KİRAZ',
  'ARMUT',
  'KAVUN',
  'LİMON',
  'CEVİZ',
  'BALIK',
  'ŞEKER',
  'PİLAV',
  'ÇORBA',
  'HAMUR',
  'BİBER',
  'SOĞAN',
  'ÇATAL',
  'BIÇAK',
  'SABUN',
  'HAVLU',
  'KUMRU',
];
int turkeyDay(DateTime instant) =>
    (instant.toUtc().millisecondsSinceEpoch +
        const Duration(hours: 3).inMilliseconds) ~/
    Duration.millisecondsPerDay;
String dailyWord(DateTime instant) =>
    wordPool[turkeyDay(instant) % wordPool.length];

class WordRound {
  WordRound(this.answer);
  final String answer;
  final List<String> guesses = [];
  final List<List<LetterMark>> feedback = [];
  bool get won => guesses.isNotEmpty && guesses.last == answer;
  bool get over => won || guesses.length >= 6;
  String? submit(String value) {
    if (over) return 'Tur bitti. Yeniden başlayın.';
    final guess = turkishUpper(value.trim());
    if (guess.length != 5 || !guess.split('').every(turkishAlphabet.contains)) {
      return 'Tam 5 Türkçe harf girin.';
    }
    guesses.add(guess);
    feedback.add(markWord(answer, guess));
    return null;
  }
}

class _GamePanel extends StatelessWidget {
  const _GamePanel({
    required this.title,
    required this.instructions,
    required this.children,
  });
  final String title;
  final String instructions;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(instructions),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    ),
  );
}

class WordGame extends StatefulWidget {
  const WordGame({super.key, this.answer, this.now, this.seed});
  final String? answer;
  final DateTime? now;
  final int? seed;
  @override
  State<WordGame> createState() => _WordGameState();
}

class _WordGameState extends State<WordGame> {
  final _input = TextEditingController();
  final _inputFocus = FocusNode();
  late final Random _random = Random(widget.seed);
  late WordRound _round;
  bool _practice = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _restart();
  }

  void _restart() {
    _round = WordRound(
      widget.answer ??
          (_practice
              ? wordPool[_random.nextInt(wordPool.length)]
              : dailyWord(widget.now ?? DateTime.now())),
    );
    _input.clear();
    _error = null;
    // A finished round disables its field; focus after it is rebuilt as enabled.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && (ModalRoute.of(context)?.isCurrent ?? true)) {
        _inputFocus.requestFocus();
      }
    });
  }

  void _submit() {
    setState(() {
      _error = _round.submit(_input.text);
      if (_error == null) _input.clear();
    });
    if (!_round.over) _inputFocus.requestFocus();
  }

  void _letter(String letter) {
    if (_round.over) return;
    if (_input.text.length < 5) {
      final text = turkishUpper(_input.text) + letter;
      _input.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
    _inputFocus.requestFocus();
  }

  @override
  void dispose() {
    _input.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _GamePanel(
    title: 'Günün Kelimesi',
    instructions:
        '5 harfli kelimeyi 6 denemede bulun. Türkiye saatiyle (UTC+3) her gün aynı kelime. '
        'Sözlük bağlantısı yok; herhangi bir 5 Türkçe harfle tahmin edebilirsiniz.',
    children: [
      Wrap(
        spacing: 8,
        children: [
          ChoiceChip(
            label: const Text('Günlük'),
            selected: !_practice,
            onSelected: (_) => setState(() {
              _practice = false;
              _restart();
            }),
          ),
          ChoiceChip(
            label: const Text('Alıştırma'),
            selected: _practice,
            onSelected: (_) => setState(() {
              _practice = true;
              _restart();
            }),
          ),
        ],
      ),
      Text(
        _practice
            ? 'Alıştırma modu · sınırsız yeni tur'
            : 'Günlük mod · Türkiye UTC+3',
      ),
      const SizedBox(height: 12),
      const Text('✓ Doğru yer  •  ↔ Başka yerde  •  – Kelimede yok'),
      const SizedBox(height: 8),
      for (var row = 0; row < 6; row++)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              for (var col = 0; col < 5; col++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: _letterTile(row, col),
                  ),
                ),
            ],
          ),
        ),
      Text('Deneme: ${_round.guesses.length} / 6'),
      const SizedBox(height: 8),
      TextField(
        controller: _input,
        focusNode: _inputFocus,
        autofocus: true,
        selectAllOnFocus: false,
        enabled: !_round.over,
        key: const ValueKey('word-input'),
        decoration: InputDecoration(
          labelText: '5 Türkçe harf',
          errorText: _error,
          border: const OutlineInputBorder(),
        ),
        textCapitalization: TextCapitalization.characters,
        // Keep the web editing connection open when Enter submits a guess.
        onEditingComplete: _input.clearComposing,
        onSubmitted: (_) => _submit(),
      ),
      const SizedBox(height: 8),
      FilledButton(
        onPressed: _round.over ? null : _submit,
        child: const Text('Tahmin et'),
      ),
      const SizedBox(height: 8),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 4,
        runSpacing: 4,
        children: [
          for (final letter in turkishAlphabet.split(''))
            SizedBox(
              width: 44,
              height: 44,
              child: OutlinedButton(
                key: ValueKey('word-key-$letter'),
                style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: _round.over ? null : () => _letter(letter),
                child: Text(letter),
              ),
            ),
          OutlinedButton(
            onPressed: _round.over
                ? null
                : () {
                    if (_input.text.isNotEmpty) {
                      final text = _input.text.substring(
                        0,
                        _input.text.length - 1,
                      );
                      _input.value = TextEditingValue(
                        text: text,
                        selection: TextSelection.collapsed(offset: text.length),
                      );
                    }
                    _inputFocus.requestFocus();
                  },
            child: const Text('Sil'),
          ),
        ],
      ),
      if (_round.over)
        Semantics(
          liveRegion: true,
          child: Text(
            _round.won
                ? 'Bildiniz! Kelime: ${_round.answer}'
                : 'Tur bitti. Kelime: ${_round.answer}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      TextButton(
        onPressed: () => setState(_restart),
        child: const Text('Yeniden başla'),
      ),
    ],
  );
  Widget _letterTile(int row, int col) {
    final filled = row < _round.guesses.length;
    final mark = filled ? _round.feedback[row][col] : null;
    final letter = filled ? _round.guesses[row][col] : '';
    final symbol = switch (mark) {
      LetterMark.exact => '✓',
      LetterMark.present => '↔',
      LetterMark.absent => '–',
      null => '',
    };
    final label = switch (mark) {
      LetterMark.exact => 'doğru yerde',
      LetterMark.present => 'başka yerde',
      LetterMark.absent => 'kelimede yok',
      null => 'boş',
    };
    final color = switch (mark) {
      LetterMark.exact => const Color(0xFF69E4BB),
      LetterMark.present => const Color(0xFFF1C66A),
      _ => MergenColors.of(context).panel,
    };
    return Semantics(
      label: 'Satır ${row + 1}, sütun ${col + 1}: $letter $label',
      excludeSemantics: true,
      child: Container(
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: MergenColors.of(context).border),
        ),
        child: Text(
          '$letter $symbol',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: mark == LetterMark.exact || mark == LetterMark.present
                ? const Color(0xFF0B1018)
                : MergenColors.of(context).text,
          ),
        ),
      ),
    );
  }
}

String makeCode(Random random) {
  final digits = '0123456789'.split('')..shuffle(random);
  return digits.take(4).join();
}

class CodeFeedback {
  const CodeFeedback(this.exact, this.misplaced);
  final int exact;
  final int misplaced;
}

class CodeRound {
  CodeRound(this.answer) {
    if (!RegExp(r'^\d{4}$').hasMatch(answer) ||
        answer.split('').toSet().length != 4) {
      throw ArgumentError('Kod 4 farklı rakam içermeli.');
    }
  }
  final String answer;
  final List<String> guesses = [];
  final List<CodeFeedback> feedback = [];
  bool get won => guesses.isNotEmpty && guesses.last == answer;
  bool get over => won || guesses.length >= 6;
  String? submit(String guess) {
    if (over) return 'Tur bitti. Yeni kilit açın.';
    if (!RegExp(r'^\d{4}$').hasMatch(guess) ||
        guess.split('').toSet().length != 4) {
      return '4 farklı rakam girin (0–9).';
    }
    var exact = 0;
    var present = 0;
    for (var i = 0; i < 4; i++) {
      if (guess[i] == answer[i]) exact++;
      if (answer.contains(guess[i])) present++;
    }
    guesses.add(guess);
    feedback.add(CodeFeedback(exact, present - exact));
    return null;
  }
}

class CodeLockGame extends StatefulWidget {
  const CodeLockGame({super.key, this.code, this.seed});
  final String? code;
  final int? seed;
  @override
  State<CodeLockGame> createState() => _CodeLockGameState();
}

class _CodeLockGameState extends State<CodeLockGame> {
  final _input = TextEditingController();
  final _inputFocus = FocusNode();
  late final Random _random = Random(widget.seed);
  late CodeRound _round;
  String? _error;
  @override
  void initState() {
    super.initState();
    _restart();
  }

  void _restart() {
    _round = CodeRound(widget.code ?? makeCode(_random));
    _input.clear();
    _error = null;
    // A finished round disables its field; focus after it is rebuilt as enabled.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && (ModalRoute.of(context)?.isCurrent ?? true)) {
        _inputFocus.requestFocus();
      }
    });
  }

  void _submit() {
    setState(() {
      _error = _round.submit(_input.text);
      if (_error == null) _input.clear();
    });
    if (!_round.over) _inputFocus.requestFocus();
  }

  @override
  void dispose() {
    _input.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _GamePanel(
    title: 'Kod Kilidi',
    instructions:
        '4 farklı rakamdan oluşan gizli kodu 6 denemede bulun. '
        'Kod 0 ile başlayabilir. Doğru yer ve yanlış yerdeki doğru rakam sayıları ipucunuz. '
        'Bu yalnızca bir mantık bulmacası; gerçek sistemlere bağlanmaz.',
    children: [
      Text('Deneme: ${_round.guesses.length} / 6'),
      const SizedBox(height: 12),
      TextField(
        key: const ValueKey('code-input'),
        controller: _input,
        focusNode: _inputFocus,
        autofocus: true,
        selectAllOnFocus: false,
        enabled: !_round.over,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: '4 farklı rakam',
          border: const OutlineInputBorder(),
          errorText: _error,
        ),
        // Keep the web editing connection open when Enter submits a guess.
        onEditingComplete: _input.clearComposing,
        onSubmitted: (_) => _submit(),
      ),
      const SizedBox(height: 8),
      FilledButton(
        onPressed: _round.over ? null : _submit,
        child: const Text('Kodu dene'),
      ),
      const SizedBox(height: 16),
      if (_round.guesses.isEmpty)
        const Text('Henüz deneme yok. Örnek giriş: dört farklı rakam.'),
      for (var i = 0; i < _round.guesses.length; i++)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                Text(
                  '${i + 1}.  ${_round.guesses[i]}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text('✓ ${_round.feedback[i].exact} doğru yer'),
                Text('↔ ${_round.feedback[i].misplaced} başka yer'),
              ],
            ),
          ),
        ),
      if (_round.over)
        Semantics(
          liveRegion: true,
          child: Text(
            _round.won
                ? 'Kilit açıldı! Kod: ${_round.answer}'
                : 'Denemeler bitti. Kod: ${_round.answer}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      TextButton(
        onPressed: () => setState(_restart),
        child: const Text('Yeni kilit'),
      ),
    ],
  );
}

class ReflexRound {
  ReflexRound({int? seed, this.duration = const Duration(seconds: 20)})
    : _random = Random(seed),
      assert(duration > Duration.zero);
  final Random _random;
  final Duration duration;
  Duration elapsed = Duration.zero;
  int score = 0;
  int misses = 0;
  int target = 0;
  bool running = false;
  bool started = false;
  bool finished = false;
  Duration get remaining => duration - elapsed;
  void start() {
    reset();
    started = true;
    running = true;
    target = _random.nextInt(6);
  }

  void hit(int index) {
    if (!running || index < 0 || index > 5) return;
    if (index == target) {
      score++;
      target = (target + 1 + _random.nextInt(5)) % 6;
    } else {
      misses++;
    }
  }

  void advance(Duration delta) {
    if (!running || delta <= Duration.zero) return;
    elapsed += delta;
    if (elapsed >= duration) {
      elapsed = duration;
      running = false;
      finished = true;
    }
  }

  void pause() {
    running = false;
  }

  void resume() {
    if (started && !finished) running = true;
  }

  void stop() {
    if (started) {
      running = false;
      finished = true;
    }
  }

  void reset() {
    elapsed = Duration.zero;
    score = 0;
    misses = 0;
    running = false;
    started = false;
    finished = false;
  }
}

class ReflexGame extends StatefulWidget {
  const ReflexGame({
    super.key,
    this.seed,
    this.duration = const Duration(seconds: 20),
    this.active = true,
  });
  final int? seed;
  final Duration duration;
  final bool active;
  @override
  State<ReflexGame> createState() => _ReflexGameState();
}

class _ReflexGameState extends State<ReflexGame> with WidgetsBindingObserver {
  late final ReflexRound _round = ReflexRound(
    seed: widget.seed,
    duration: widget.duration,
  );
  final _focus = FocusNode(debugLabel: 'Refleks tuşları');
  Timer? _timer;
  String _message = 'Hazır olduğunuzda başlatın.';
  bool _tickerEnabled = true;
  bool _routeCurrent = true;
  bool _foreground = true;
  bool get _eligible =>
      widget.active && _tickerEnabled && _routeCurrent && _foreground;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _foreground = lifecycle == null || lifecycle == AppLifecycleState.resumed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tickerEnabled = TickerMode.valuesOf(context).enabled;
    _routeCurrent = ModalRoute.isCurrentOf(context) ?? true;
    if (!_eligible) _pause();
  }

  @override
  void didUpdateWidget(covariant ReflexGame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_eligible) _pause();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    setState(() {
      _foreground = state == AppLifecycleState.resumed;
      if (!_eligible) _pause();
    });
  }

  void _pause() {
    _timer?.cancel();
    if (_round.running) {
      _round.pause();
      _message = 'Tur duraklatıldı. Hazır olduğunuzda devam edin.';
    }
  }

  void _resume() {
    if (!_eligible) return;
    setState(() {
      _round.resume();
      _message = 'Yıldızı bulun!';
    });
    _clock();
    _focus.requestFocus();
  }

  void _clock() {
    _timer?.cancel();
    var lastTick = 0;
    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (!_eligible || ModalRoute.of(context)?.isCurrent == false) {
        setState(_pause);
        return;
      }
      setState(() {
        _round.advance(Duration(milliseconds: 100 * (timer.tick - lastTick)));
        lastTick = timer.tick;
        if (_round.finished) {
          timer.cancel();
          _message = 'Süre doldu! Son puan: ${_round.score}.';
        }
      });
    });
  }

  void _start() {
    if (!_eligible) return;
    setState(() {
      _round.start();
      _message = 'Yıldızı bulun!';
    });
    _clock();
    _focus.requestFocus();
  }

  void _hit(int index) {
    if (!_round.running || !_eligible) return;
    final correct = index == _round.target;
    setState(() {
      _round.hit(index);
      _message = correct
          ? 'Doğru! Yeni yıldızı bulun.'
          : 'Bu bir dikkat dağıtıcı. Yıldızı seçin.';
    });
    _focus.requestFocus();
  }

  void _stop() {
    _timer?.cancel();
    setState(() {
      _round.stop();
      _message = 'Tur durduruldu. Son puan: ${_round.score}.';
    });
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _round.reset();
      _message = 'Hazır olduğunuzda başlatın.';
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => KeyboardListener(
    focusNode: _focus,
    onKeyEvent: (event) {
      if (event is! KeyDownEvent) return;
      final number = int.tryParse(event.logicalKey.keyLabel);
      if (number != null && number >= 1 && number <= 6) _hit(number - 1);
    },
    child: _GamePanel(
      title: 'Refleks Rotası',
      instructions:
          '${_round.duration.inSeconds} saniyede olabildiğince çok yıldız ★ seçin. '
          'Daire ve kareler dikkat dağıtıcıdır. Doğru seçim +1 puan; yanlış seçim hata sayılır. '
          'Fare, dokunma veya 1–6 tuşlarını kullanın. Ses ve yanıp sönme yok.',
      children: [
        Text(
          'Puan: ${_round.score} · Hata: ${_round.misses}',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Text(
          'Geçen: ${(_round.elapsed.inMilliseconds / 1000).toStringAsFixed(1)} sn · '
          'Kalan: ${(_round.remaining.inMilliseconds / 1000).toStringAsFixed(1)} sn',
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (!_round.started || _round.finished)
              FilledButton(
                onPressed: _eligible ? _start : null,
                child: const Text('Başlat'),
              ),
            if (_round.started && !_round.finished && !_round.running)
              FilledButton(
                onPressed: _eligible ? _resume : null,
                child: const Text('Devam et'),
              ),
            if (_round.started && !_round.finished)
              OutlinedButton(onPressed: _stop, child: const Text('Durdur')),
            OutlinedButton(onPressed: _reset, child: const Text('Sıfırla')),
          ],
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = (constraints.maxWidth - 16) / 3;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < 6; i++)
                  SizedBox(
                    width: width,
                    height: 90,
                    child: Semantics(
                      label: i == _round.target
                          ? 'Hedef yıldız, tuş ${i + 1}'
                          : 'Dikkat dağıtıcı, tuş ${i + 1}',
                      child: FilledButton(
                        key: ValueKey('reflex-cell-$i'),
                        style: FilledButton.styleFrom(
                          padding: EdgeInsets.zero,
                          backgroundColor: MergenColors.of(context).panel,
                          foregroundColor: MergenColors.of(context).accent,
                        ),
                        onPressed: _round.running ? () => _hit(i) : null,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              i == _round.target
                                  ? Icons.star
                                  : (i.isEven ? Icons.circle : Icons.square),
                              size: 28,
                            ),
                            Text('${i + 1}'),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        Semantics(liveRegion: true, child: Text(_message)),
      ],
    ),
  );
}
