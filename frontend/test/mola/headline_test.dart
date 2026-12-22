import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/mola/headline_round.dart';

void main() {
  test('hints repair wrong prefixes and handle repeated words', () {
    final round = HeadlineRound('Yeni bir Yeni sürüm', random: Random(3));
    round.pick(1);
    round.hint();
    expect(round.words[round.selected.first], 'Yeni');
    for (var i = 0; i <= round.words.length && !round.solved; i++) {
      round.hint();
    }
    expect(round.check(), isTrue);
    expect(round.hints, greaterThan(0));
    round.clear();
    expect(round.selected, isEmpty);
    round.pick(0);
    round.removeAt(0);
    expect(round.bank, contains(0));
  });
  test('headline can be reconstructed without reusing a token', () {
    final round = HeadlineRound(
      'Yeni yazılım sürümü bugün duyuruldu',
      random: Random(7),
    );
    expect(
      round.bank,
      isNot(orderedEquals(List.generate(round.words.length, (i) => i))),
    );
    for (var i = 0; i < round.words.length; i++) {
      expect(round.pick(i), isTrue);
      expect(round.pick(i), isFalse);
    }
    expect(round.check(), isTrue);
    expect(round.solved, isTrue);
  });
}
