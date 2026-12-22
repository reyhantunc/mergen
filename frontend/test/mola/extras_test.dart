import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/mola/extras.dart';

void main() {
  testWidgets('standalone decision page scrolls without an external wrapper', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: DecisionTools())),
    );
    await tester.tap(find.text('Puanlayarak Karşılaştır'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Toplamları göster'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Toplamları göster'));
    await tester.pumpAndSettle();
    expect(find.text('2–4 dolu seçenek girin.'), findsOneWidget);
  });
  testWidgets('standalone memory page scrolls in a short viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: MemoryGame())),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byKey(const ValueKey('memory-card-15')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('memory-card-15')));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
  testWidgets('memory cards remain accessible at 320px', (tester) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: MemoryGame())),
      ),
    );
    expect(
      tester.getSemantics(find.byKey(const ValueKey('memory-card-0'))),
      matchesSemantics(
        label: 'Kart 1: kapalı',
        isButton: true,
        hasTapAction: true,
        hasFocusAction: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
      ),
    );
    semantics.dispose();
    expect(tester.takeException(), isNull);
  });
  testWidgets('decision tools validate and operate all modes at 320px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: DecisionTools())),
      ),
    );
    Future<void> press(String text) async {
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(text));
      await tester.pumpAndSettle();
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    await press('Seç');
    expect(find.text('2–10 dolu seçenek girin.'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('pick-options')),
      ' Elma \nArmut',
    );
    await press('Seç');
    expect(find.byKey(const ValueKey('pick-result')), findsOneWidget);
    await press('Yeniden seç');
    await press('Yazı / Tura');
    await press('At');
    expect(find.text('Toplam atış: 1'), findsOneWidget);
    await press('Sayaçları temizle');
    expect(find.text('Toplam atış: 0'), findsOneWidget);
    await press('Puanlayarak Karşılaştır');
    await tester.enterText(find.byKey(const ValueKey('alternative-0')), 'A');
    await tester.enterText(find.byKey(const ValueKey('alternative-1')), 'B');
    for (var i = 0; i < 2; i++) {
      for (var j = 0; j < 3; j++) {
        await tester.ensureVisible(find.byKey(ValueKey('score-$i-$j')));
        await tester.enterText(find.byKey(ValueKey('score-$i-$j')), '5');
      }
    }
    await press('Toplamları göster');
    expect(find.text('Eşitlik: A, B'), findsOneWidget);
    expect(find.text('A: 15 puan'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('score-0-0')));
    await tester.enterText(find.byKey(const ValueKey('score-0-0')), '-1');
    await tester.pump();
    expect(find.text('Eşitlik: A, B'), findsNothing);
    await press('Toplamları göster');
    expect(
      find.text('Her ölçüt için 0–10 arasında bir puan girin.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets('memory plays to win, restarts and cancels pending timers', (
    tester,
  ) async {
    final model = MemoryBoard(random: Random(21));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: MemoryGame(random: Random(21))),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('memory-card-0')));
    await tester.tap(find.byKey(const ValueKey('memory-card-0')));
    expect(find.text('Hamle: 0'), findsOneWidget);
    final mismatch = model.cards.indexWhere((v) => v != model.cards[0]);
    await tester.tap(find.byKey(ValueKey('memory-card-$mismatch')));
    await tester.pump();
    expect(find.text('Hamle: 1'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    for (var symbol = 0; symbol < 8; symbol++) {
      for (final i in [
        model.cards.indexOf(symbol),
        model.cards.lastIndexOf(symbol),
      ]) {
        await tester.tap(find.byKey(ValueKey('memory-card-$i')));
        await tester.pump();
      }
    }
    expect(find.text('Tebrikler! Tüm çiftleri buldunuz.'), findsOneWidget);
    await tester.tap(find.text('Yeni oyun'));
    await tester.pump();
    expect(find.text('Hamle: 0'), findsOneWidget);
    // Every pair cannot share a symbol: reveal until one mismatch exists.
    for (var i = 0; i < 16; i++) {
      await tester.tap(find.byKey(ValueKey('memory-card-$i')));
      await tester.pump();
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  });
  test('scoring validates bounds and reports every tied alternative', () {
    final tied = scoreAlternatives(
      [' A ', 'B'],
      [
        [2, 3, 4],
        [4, 3, 2],
      ],
    );
    expect(tied.totals, [9, 9]);
    expect(tied.leaders, ['A', 'B']);
    expect(
      scoreAlternatives(
        ['A', 'B'],
        [
          [10, 10, 10],
          [0, 0, 0],
        ],
      ).leaders,
      ['A'],
    );
    for (final scores in <List<List<double>>>[
      [
        [-1, 0, 0],
        [0, 0, 0],
      ],
      [
        [11, 0, 0],
        [0, 0, 0],
      ],
      [
        [double.nan, 0, 0],
        [0, 0, 0],
      ],
      [
        [double.infinity, 0, 0],
        [0, 0, 0],
      ],
      [
        [1],
        [0, 0, 0],
      ],
      [
        [0, 0, 0],
      ],
    ]) {
      expect(() => scoreAlternatives(['A', 'B'], scores), throwsArgumentError);
    }
    expect(
      () => scoreAlternatives(
        ['A', 'A'],
        [
          [0, 0, 0],
          [0, 0, 0],
        ],
      ),
      throwsArgumentError,
    );
    expect(
      () => scoreAlternatives(
        ['A'],
        [
          [0, 0, 0],
        ],
      ),
      throwsArgumentError,
    );
    expect(
      () => scoreAlternatives([
        'A',
        'B',
        'C',
        'D',
        'E',
      ], List.generate(5, (_) => [0, 0, 0])),
      throwsArgumentError,
    );
  });
  test(
    'picker trims, rejects invalid options and returns submitted values',
    () {
      final picker = ChanceTools(random: Random(5));
      for (final values in <List<String>>[
        [],
        ['tek'],
        ['a', ' '],
        ['A', ' a '],
        List.generate(11, (i) => '$i'),
      ]) {
        expect(() => picker.pick(values), throwsArgumentError);
      }
      final results = {
        for (var i = 0; i < 200; i++) picker.pick([' Elma ', 'Armut', 'Muz']),
      };
      expect(results, {'Elma', 'Armut', 'Muz'});
      final coin = {for (var i = 0; i < 100; i++) picker.toss()};
      expect(coin, {'Yazı', 'Tura'});
    },
  );
  test('memory has eight pairs and exact reveal/match/move rules', () {
    final game = MemoryBoard(random: Random(42));
    expect(game.cards.length, 16);
    for (var symbol = 0; symbol < 8; symbol++) {
      expect(game.cards.where((value) => value == symbol).length, 2);
    }
    final first = game.cards.indexOf(0);
    final pair = game.cards.lastIndexOf(0);
    expect(game.reveal(first), isTrue);
    expect(game.reveal(first), isFalse);
    expect(game.moves, 0);
    expect(game.reveal(pair), isTrue);
    expect(game.moves, 1);
    expect(game.matched, {first, pair});
    expect(game.reveal(first), isFalse);
    final a = game.cards.indexOf(1);
    final b = game.cards.indexOf(2);
    game.reveal(a);
    game.reveal(b);
    expect(game.moves, 2);
    expect(game.pendingMismatch, isTrue);
    expect(game.reveal(game.cards.indexOf(3)), isFalse);
    game.hideMismatch();
    expect(game.faceUp, isEmpty);
    for (var symbol = 1; symbol < 8; symbol++) {
      game.reveal(game.cards.indexOf(symbol));
      game.reveal(game.cards.lastIndexOf(symbol));
    }
    expect(game.won, isTrue);
    expect(game.moves, 9);
    final previous = List<int>.of(game.cards);
    game.restart();
    expect(game.moves, 0);
    expect(game.faceUp, isEmpty);
    expect(game.matched, isEmpty);
    expect(game.cards, isNot(previous));
  });
}
