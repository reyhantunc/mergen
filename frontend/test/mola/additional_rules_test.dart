import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/mola/additional_games_logic.dart';

void main() {
  test('SOS scoring retains turn without recounting an old line', () {
    final g = SosState();
    g.play(0, 'S');
    g.play(1, 'O');
    g.play(2, 'S');
    expect(g.scores, [1, 0]);
    expect(g.player, 0);
    g.play(3, 'S');
    expect(g.scores, [1, 0]);
    expect(g.player, 1);
    expect(g.play(4, 'X'), isFalse);
    expect(g.player, 1);
  });
  test('2048 all four directions orient merges correctly', () {
    for (final direction in ['left', 'right', 'up', 'down']) {
      final data = List.filled(16, 0);
      if (direction == 'left' || direction == 'right') {
        data[4] = 2;
        data[5] = 2;
      } else {
        data[1] = 2;
        data[5] = 2;
      }
      final g = TilesState(random: Random(1), initial: data);
      g.move(direction);
      final index = {'left': 4, 'right': 7, 'up': 1, 'down': 13}[direction]!;
      expect(g.tiles[index], 4);
      expect(g.score, 4);
    }
  });
  test('mines zero area flood opens safe neighbors', () {
    final g = MinesState(random: Random(4));
    g.reveal(0);
    final zero = List.generate(
      25,
      (i) => i,
    ).firstWhere((i) => !g.mines.contains(i) && g.near(i) == 0);
    g.reveal(zero);
    expect(g.opened.containsAll(g.neighbors(zero)), isTrue);
  });
  test(
    'Simon blocks input while showing, grows sequence, wins, loses, resets',
    () {
      final g = SimonState(random: Random(2));
      expect(g.press(0), isFalse);
      g.start();
      expect(g.sequence.length, 1);
      expect(g.press(g.sequence.first), isFalse);
      for (var round = 1; round <= 8; round++) {
        expect(g.sequence.length, round);
        g.finishShowing();
        for (final n in List.of(g.sequence)) {
          expect(g.press(n), isTrue);
        }
      }
      expect(g.won, isTrue);
      expect(g.press(0), isFalse);
      g.reset();
      expect(g.sequence, isEmpty);
      expect(g.started, isFalse);
      g.start();
      g.finishShowing();
      g.press((g.sequence.first + 1) % 4);
      expect(g.lost, isTrue);
    },
  );
  test('number guess bounds, higher/lower, repeated and invalid guesses, win/loss/reset', () {
    final g = NumberState(random: Random(1), answer: 50);
    expect(g.guess('abc'), isFalse);
    expect(g.guess('101'), isFalse);
    expect(g.attempts, 0);
    g.guess('20');
    expect(g.message, 'Daha büyük');
    expect(g.guess('20'), isFalse);
    g.guess('75');
    expect(g.message, 'Daha küçük');
    g.guess('50');
    expect(g.won, isTrue);
    expect(g.attempts, 3);
    expect(g.guess('49'), isFalse);
    g.reset();
    expect(g.attempts, 0);
    expect(g.answer, inInclusiveRange(1, 100));
    final lost = NumberState(answer: 100);
    for (var i = 1; i <= 7; i++) {
      lost.guess('$i');
    }
    expect(lost.lost, isTrue);
  });
  test('hangman complete pool is playable using its Turkish alphabet', () {
    for (final word in HangmanState().words) {
      expect(
        word.split('').every(HangmanState.alphabet.contains),
        isTrue,
        reason: word,
      );
    }
  });
  test('hangman Turkish dotted/dotless letters, repeats, validation, win/loss/reset', () {
    final g = HangmanState(words: ['ÇIĞ'], random: Random(1));
    expect(g.guess('ç'), isTrue);
    expect(g.guess('ı'), isTrue);
    expect(g.guess('ı'), isFalse);
    expect(g.errors, 0);
    expect(g.guess('ab'), isFalse);
    expect(g.guess('1'), isFalse);
    g.guess('ğ');
    expect(g.won, isTrue);
    expect(g.masked, 'Ç I Ğ');
    expect(g.guess('A'), isFalse);
    g.reset();
    expect(g.guessed, isEmpty);
    expect(g.errors, 0);
    for (final l in ['A', 'B', 'D', 'E', 'F', 'G']) {
      g.guess(l);
    }
    expect(g.lost, isTrue);
    final dotted = HangmanState(words: ['İ']);
    dotted.guess('i');
    expect(dotted.won, isTrue);
  });
  test(
    'mines first click safe, flags protect, numbers, flood, loss, win, reset',
    () {
      for (var seed = 0; seed < 25; seed++) {
        final g = MinesState(random: Random(seed));
        g.flag(12);
        expect(g.reveal(12), isFalse);
        g.flag(12);
        expect(g.reveal(12), isTrue);
        expect(g.mines.contains(12), isFalse);
        expect(g.mines.length, 4);
        for (var i = 0; i < 25; i++) {
          expect(g.near(i), g.neighbors(i).where(g.mines.contains).length);
        }
        for (var i = 0; i < 25; i++) {
          if (!g.mines.contains(i)) g.reveal(i);
        }
        expect(g.won, isTrue);
        expect(g.reveal(g.mines.first), isFalse);
        g.reset();
        expect(g.opened, isEmpty);
        expect(g.flags, isEmpty);
        expect(g.mines, isEmpty);
        g.reveal(0);
        if (!g.won) {
          g.reveal(g.mines.first);
          expect(g.lost, isTrue);
        }
      }
    },
  );
  test('15 puzzle only slides adjacent tiles, wins and resets solvably', () {
    final g = SlideState(
      random: Random(3),
      initial: [...List.generate(14, (i) => i + 1), 0, 15],
    );
    expect(g.slide(0), isFalse);
    expect(g.slide(15), isTrue);
    expect(g.won, isTrue);
    expect(g.moves, 1);
    g.reset();
    expect(g.moves, 0);
    expect(g.won, isFalse);
    for (var seed = 0; seed < 30; seed++) {
      final p = SlideState(random: Random(seed));
      expect(p.tiles.toSet().length, 16);
      var inversions = 0;
      for (var i = 0; i < 16; i++) {
        for (var j = i + 1; j < 16; j++) {
          if (p.tiles[i] != 0 && p.tiles[j] != 0 && p.tiles[i] > p.tiles[j]) {
            inversions++;
          }
        }
      }
      expect((inversions + 4 - p.tiles.indexOf(0) ~/ 4).isOdd, isTrue);
    }
  });
  test(
    '2048 merges once per move, scores, rejects no-op, wins, loses, resets',
    () {
      final g = TilesState(
        random: Random(2),
        initial: [2, 2, 2, 2, ...List.filled(12, 0)],
      );
      expect(g.move('left'), isTrue);
      expect(g.tiles.take(2), [4, 4]);
      expect(g.score, 8);
      expect(g.tiles.where((x) => x != 0).length, 3);
      final win = TilesState(initial: [1024, 1024, ...List.filled(14, 0)]);
      win.move('left');
      expect(win.won, isTrue);
      final lost = TilesState(
        initial: [2, 4, 2, 4, 4, 2, 4, 2, 2, 4, 2, 4, 4, 2, 4, 2],
      );
      expect(lost.lost, isTrue);
      expect(lost.move('left'), isFalse);
      final idle = TilesState(initial: [2, ...List.filled(15, 0)]);
      expect(idle.move('left'), isFalse);
      expect(idle.tiles.where((x) => x != 0).length, 1);
      g.reset();
      expect(g.score, 0);
      expect(g.tiles.where((x) => x != 0).length, 2);
    },
  );
  test(
    'SOS counts four overlapping lines once, keeps scoring turn, resets',
    () {
      final g = SosState();
      for (final i in [0, 1, 2, 3, 5, 6, 7, 8]) {
        expect(g.play(i, 'S'), isTrue);
      }
      expect(g.play(4, 'O'), isTrue);
      expect(g.scores, [4, 0]);
      expect(g.player, 0);
      expect(g.result, '1. oyuncu kazandı');
      expect(g.play(4, 'O'), isFalse);
      g.reset();
      expect(g.scores, [0, 0]);
      expect(g.board.every((x) => x.isEmpty), isTrue);
      for (var i = 0; i < 9; i++) {
        g.play(i, 'S');
      }
      expect(g.result, 'Berabere');
    },
  );
  test('XOX wins, blocks occupied squares, draws and resets', () {
    final g = XoxState();
    expect(g.play(0), isTrue);
    expect(g.play(0), isFalse);
    for (final i in [3, 1, 4, 2]) {
      g.play(i);
    }
    expect(g.result, 'X kazandı');
    expect(g.play(8), isFalse);
    g.reset();
    expect(g.board.where((x) => x.isNotEmpty), isEmpty);
    for (final i in [0, 1, 2, 4, 3, 5, 7, 6, 8]) {
      g.play(i);
    }
    expect(g.result, 'Berabere');
  });
}
