import 'dart:math';

class SimonState {
  final Random random;
  final List<int> sequence = [];
  bool showing = false, started = false, won = false, lost = false;
  int position = 0;
  SimonState({Random? random}) : random = random ?? Random();
  void start() {
    if (started) return;
    started = true;
    _extend();
  }

  void _extend() {
    sequence.add(random.nextInt(4));
    position = 0;
    showing = true;
  }

  void finishShowing() {
    showing = false;
  }

  bool press(int value) {
    if (!started || showing || won || lost || value < 0 || value > 3) {
      return false;
    }
    if (sequence[position] != value) {
      lost = true;
      return true;
    }
    position++;
    if (position == sequence.length) {
      if (sequence.length == 8) {
        won = true;
      } else {
        _extend();
      }
    }
    return true;
  }

  void reset() {
    sequence.clear();
    showing = false;
    started = false;
    won = false;
    lost = false;
    position = 0;
  }
}

class NumberState {
  final Random random;
  late int answer;
  final Set<int> guesses = {};
  String message = '';
  NumberState({Random? random, int? answer}) : random = random ?? Random() {
    this.answer = answer ?? this.random.nextInt(100) + 1;
  }
  int get attempts => guesses.length;
  bool get won => guesses.contains(answer);
  bool get lost => attempts >= 7 && !won;
  bool guess(String text) {
    if (won || lost) return false;
    final n = int.tryParse(text.trim());
    if (n == null || n < 1 || n > 100) {
      message = '1–100 arasında bir tam sayı yaz.';
      return false;
    }
    if (!guesses.add(n)) {
      message = 'Bu sayıyı zaten denedin.';
      return false;
    }
    message = n == answer
        ? 'Buldun!'
        : n < answer
        ? 'Daha büyük'
        : 'Daha küçük';
    return true;
  }

  void reset() {
    answer = random.nextInt(100) + 1;
    guesses.clear();
    message = '';
  }
}

class HangmanState {
  static const alphabet = 'ABCÇDEFGĞHIİJKLMNOÖPRSŞTUÜVYZ';
  final Random random;
  final List<String> words;
  late String word;
  final Set<String> guessed = {};
  HangmanState({
    Random? random,
    this.words = const [
      'YAĞMUR',
      'ÇİÇEK',
      'ORMAN',
      'GÖKYÜZÜ',
      'KÖPRÜ',
      'DENİZ',
      'BULUT',
      'IRMAK',
      'YILDIZ',
      'TOPRAK',
    ],
  }) : random = random ?? Random() {
    reset();
  }
  static String upper(String text) =>
      text.trim().replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();
  int get errors => guessed.where((l) => !word.contains(l)).length;
  bool get won => word.split('').every(guessed.contains);
  bool get lost => errors >= 6;
  String get masked =>
      word.split('').map((l) => guessed.contains(l) ? l : '_').join(' ');
  bool guess(String text) {
    final l = upper(text);
    if (won ||
        lost ||
        l.length != 1 ||
        !alphabet.contains(l) ||
        guessed.contains(l)) {
      return false;
    }
    guessed.add(l);
    return true;
  }

  void reset() {
    word = words[random.nextInt(words.length)];
    guessed.clear();
  }
}

class MinesState {
  final Random random;
  final Set<int> mines = {}, opened = {}, flags = {};
  bool lost = false;
  MinesState({Random? random}) : random = random ?? Random();
  bool get won => opened.length == 21 && !lost;
  Iterable<int> neighbors(int i) sync* {
    for (var n = 0; n < 25; n++) {
      if (n != i &&
          (n ~/ 5 - i ~/ 5).abs() <= 1 &&
          (n % 5 - i % 5).abs() <= 1) {
        yield n;
      }
    }
  }

  int near(int i) => neighbors(i).where(mines.contains).length;
  void flag(int i) {
    if (i < 0 || i >= 25 || lost || won || opened.contains(i)) return;
    if (!flags.remove(i)) flags.add(i);
  }

  bool reveal(int i) {
    if (i < 0 ||
        i >= 25 ||
        lost ||
        won ||
        opened.contains(i) ||
        flags.contains(i)) {
      return false;
    }
    if (mines.isEmpty) {
      final choices = [
        for (var n = 0; n < 25; n++)
          if (n != i) n,
      ]..shuffle(random);
      mines.addAll(choices.take(4));
    }
    if (mines.contains(i)) {
      lost = true;
      return true;
    }
    final pending = [i];
    while (pending.isNotEmpty) {
      final n = pending.removeLast();
      if (flags.contains(n) || mines.contains(n) || !opened.add(n)) continue;
      if (near(n) == 0) {
        pending.addAll(neighbors(n).where((v) => !opened.contains(v)));
      }
    }
    return true;
  }

  void reset() {
    mines.clear();
    opened.clear();
    flags.clear();
    lost = false;
  }
}

class SlideState {
  final Random random;
  late List<int> tiles;
  int moves = 0;
  SlideState({Random? random, List<int>? initial})
    : random = random ?? Random() {
    if (initial != null) {
      tiles = List.of(initial);
    } else {
      reset();
    }
  }
  bool get won =>
      List.generate(16, (i) => tiles[i] == (i + 1) % 16).every((v) => v);
  List<int> get adjacent {
    final z = tiles.indexOf(0);
    return [
      for (var i = 0; i < 16; i++)
        if ((i ~/ 4 - z ~/ 4).abs() + (i % 4 - z % 4).abs() == 1) i,
    ];
  }

  bool slide(int i) {
    if (won || !adjacent.contains(i)) return false;
    final z = tiles.indexOf(0);
    tiles[z] = tiles[i];
    tiles[i] = 0;
    moves++;
    return true;
  }

  void reset() {
    tiles = List.generate(16, (i) => (i + 1) % 16);
    var previous = -1;
    for (var n = 0; n < 120; n++) {
      final options = adjacent.where((i) => i != previous).toList();
      final z = tiles.indexOf(0), i = options[random.nextInt(options.length)];
      tiles[z] = tiles[i];
      tiles[i] = 0;
      previous = z;
    }
    if (won) {
      final z = tiles.indexOf(0), i = adjacent.first;
      tiles[z] = tiles[i];
      tiles[i] = 0;
    }
    moves = 0;
  }
}

class TilesState {
  final Random random;
  late List<int> tiles;
  int score = 0;
  TilesState({Random? random, List<int>? initial})
    : random = random ?? Random() {
    if (initial != null) {
      tiles = List.of(initial);
    } else {
      reset();
    }
  }
  bool get won => tiles.any((n) => n >= 2048);
  bool get lost {
    if (tiles.contains(0)) return false;
    for (var i = 0; i < 16; i++) {
      if (i % 4 < 3 && tiles[i] == tiles[i + 1]) return false;
      if (i < 12 && tiles[i] == tiles[i + 4]) return false;
    }
    return true;
  }

  void _spawn() {
    final empty = [
      for (var i = 0; i < 16; i++)
        if (tiles[i] == 0) i,
    ];
    if (empty.isNotEmpty) {
      tiles[empty[random.nextInt(empty.length)]] = random.nextInt(10) == 0
          ? 4
          : 2;
    }
  }

  bool move(String direction) {
    if (won || lost || !['left', 'right', 'up', 'down'].contains(direction)) {
      return false;
    }
    final before = List.of(tiles);
    for (var line = 0; line < 4; line++) {
      final indices = [
        for (var j = 0; j < 4; j++)
          switch (direction) {
            'left' => line * 4 + j,
            'right' => line * 4 + 3 - j,
            'up' => j * 4 + line,
            _ => (3 - j) * 4 + line,
          },
      ];
      final values = indices.map((i) => tiles[i]).where((n) => n != 0).toList();
      final merged = <int>[];
      for (var j = 0; j < values.length; j++) {
        if (j + 1 < values.length && values[j] == values[j + 1]) {
          merged.add(values[j] * 2);
          score += values[j] * 2;
          j++;
        } else {
          merged.add(values[j]);
        }
      }
      for (var j = 0; j < 4; j++) {
        tiles[indices[j]] = j < merged.length ? merged[j] : 0;
      }
    }
    if (List.generate(16, (i) => tiles[i] == before[i]).every((v) => v)) {
      return false;
    }
    _spawn();
    return true;
  }

  void reset() {
    tiles = List.filled(16, 0);
    score = 0;
    _spawn();
    _spawn();
  }
}

class SosState {
  List<String> board = List.filled(9, '');
  List<int> scores = [0, 0];
  int player = 0;
  String result = '';
  bool play(int i, String letter) {
    if (i < 0 ||
        i >= 9 ||
        result.isNotEmpty ||
        board[i].isNotEmpty ||
        !['S', 'O'].contains(letter)) {
      return false;
    }
    board[i] = letter;
    var points = 0;
    for (final line in const [
      [0, 1, 2],
      [3, 4, 5],
      [6, 7, 8],
      [0, 3, 6],
      [1, 4, 7],
      [2, 5, 8],
      [0, 4, 8],
      [2, 4, 6],
    ]) {
      if (line.contains(i) && line.map((j) => board[j]).join() == 'SOS') {
        points++;
      }
    }
    scores[player] += points;
    if (board.every((v) => v.isNotEmpty)) {
      result = scores[0] == scores[1]
          ? 'Berabere'
          : '${scores[0] > scores[1] ? 1 : 2}. oyuncu kazandı';
    } else if (points == 0) {
      player = 1 - player;
    }
    return true;
  }

  void reset() {
    board = List.filled(9, '');
    scores = [0, 0];
    player = 0;
    result = '';
  }
}

class XoxState {
  List<String> board = List.filled(9, '');
  String player = 'X';
  String result = '';
  bool play(int i) {
    if (i < 0 || i >= 9 || result.isNotEmpty || board[i].isNotEmpty) {
      return false;
    }
    board[i] = player;
    for (final line in const [
      [0, 1, 2],
      [3, 4, 5],
      [6, 7, 8],
      [0, 3, 6],
      [1, 4, 7],
      [2, 5, 8],
      [0, 4, 8],
      [2, 4, 6],
    ]) {
      if (line.every((j) => board[j] == player)) result = '$player kazandı';
    }
    if (result.isEmpty && board.every((v) => v.isNotEmpty)) result = 'Berabere';
    if (result.isEmpty) player = player == 'X' ? 'O' : 'X';
    return true;
  }

  void reset() {
    board = List.filled(9, '');
    player = 'X';
    result = '';
  }
}
