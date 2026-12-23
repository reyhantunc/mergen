import 'dart:math';
import 'dart:ui' show SemanticsAction;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/mola/additional_games.dart';
import 'package:mergen_frontend/mola/additional_games_logic.dart';

Future<void> mount(
  WidgetTester t,
  AdditionalGameKind kind, {
  Object? model,
  Brightness brightness = Brightness.light,
  double scale = 1,
}) async {
  await t.pumpWidget(
    MaterialApp(
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: brightness,
        ),
      ),
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: Scaffold(
          body: AdditionalGame(kind: kind, initialState: model, seed: 7),
        ),
      ),
    ),
  );
  await t.pump();
}

Future<void> tap(WidgetTester t, String key) async {
  final finder = find.byKey(ValueKey(key));
  await t.ensureVisible(finder);
  await t.pumpAndSettle();
  await t.tap(finder);
  await t.pump();
}

void main() {
  testWidgets('2048 winning move ends round and restart removes win', (
    t,
  ) async {
    final g = TilesState(initial: [1024, 1024, ...List.filled(14, 0)]);
    await mount(t, AdditionalGameKind.tiles, model: g);
    await tap(t, 'move-left');
    expect(find.text('2048! Kazandın.'), findsOneWidget);
    await tap(t, 'restart');
    expect(g.won, isFalse);
  });
  testWidgets('mines opening every safe cell wins through real buttons', (
    t,
  ) async {
    final g = MinesState(random: Random(2));
    await mount(t, AdditionalGameKind.mines, model: g);
    await tap(t, 'cell-12');
    for (var i = 0; i < 25; i++) {
      if (!g.mines.contains(i) && !g.opened.contains(i)) {
        await tap(t, 'cell-$i');
      }
    }
    expect(find.text('Tüm güvenli kareleri buldun!'), findsOneWidget);
    await tap(t, 'restart');
    expect(g.won, isFalse);
  });
  testWidgets(
    'Simon reproduces eight growing sequences to win through buttons',
    (t) async {
      final g = SimonState(random: Random(3));
      await mount(t, AdditionalGameKind.simon, model: g);
      await tap(t, 'start-sequence');
      for (var round = 1; round <= 8; round++) {
        await t.pump(Duration(milliseconds: (round * 2 + 1) * 450));
        expect(g.showing, isFalse);
        for (final n in List.of(g.sequence)) {
          await tap(t, 'pad-$n');
        }
      }
      expect(find.text('8 adımı tamamladın!'), findsOneWidget);
      await tap(t, 'restart');
      expect(g.won, isFalse);
      expect(g.sequence, isEmpty);
    },
  );
  testWidgets(
    'board exposes labeled screen-reader tap action and 44px targets',
    (t) async {
      final handle = t.ensureSemantics();
      try {
        final g = XoxState();
        await mount(t, AdditionalGameKind.xox, model: g);
        final button = find.bySemanticsLabel('Satır 1, sütun 1: boş');
        expect(
          t
              .getSemantics(button)
              .getSemanticsData()
              .hasAction(SemanticsAction.tap),
          isTrue,
        );
        expect(
          t.getSize(find.byKey(const ValueKey('cell-0'))).shortestSide,
          greaterThanOrEqualTo(44),
        );
      } finally {
        handle.dispose();
      }
    },
  );
  for (final kind in [AdditionalGameKind.hangman, AdditionalGameKind.number]) {
    testWidgets(
      '${kind.name} desktop Enter and button restore owned focus and caret',
      (t) async {
        // This seed reproduces the former flaky reset answer (9).
        final number = NumberState(answer: 42, random: Random(64));
        await mount(
          t,
          kind,
          model: kind == AdditionalGameKind.number
              ? number
              : HangmanState(words: ['İ']),
        );
        final field = find.byKey(const ValueKey('guess-input'));
        await t.enterText(field, kind == AdditionalGameKind.number ? '1' : 'a');
        await tap(t, 'guess');
        await t.pump();
        var input = t.widget<TextField>(field);
        expect(input.focusNode!.hasFocus, isTrue);
        expect(input.selectAllOnFocus, isFalse);
        await t.enterText(
          field,
          kind == AdditionalGameKind.number ? '42' : 'i',
        );
        await t.testTextInput.receiveAction(TextInputAction.done);
        await t.pump();
        if (kind == AdditionalGameKind.number) {
          expect(number.won, isTrue);
          expect(t.widget<TextField>(field).enabled, isFalse);
        }
        await tap(t, 'restart');
        await t.pump();
        input = t.widget<TextField>(field);
        expect(input.focusNode!.hasFocus, isTrue);
        expect(input.controller!.selection.isCollapsed, isTrue);
        if (kind == AdditionalGameKind.number) {
          expect(number.answer, 9);
        }
        // Focus is restored only while playing, not after a winning guess.
        await t.enterText(field, kind == AdditionalGameKind.number ? '10' : 'b');
        await t.testTextInput.receiveAction(TextInputAction.done);
        await t.pump();
        if (kind == AdditionalGameKind.number) {
          expect(number.guesses, contains(10));
          expect(number.won, isFalse);
          expect(number.lost, isFalse);
        }
        expect(t.widget<TextField>(field).focusNode!.hasFocus, isTrue);
      },
      variant: TargetPlatformVariant({
        TargetPlatform.linux,
        TargetPlatform.windows,
        TargetPlatform.macOS,
      }),
    );
  }
  testWidgets('XOX real two-player win and restart in bare scaffold', (
    t,
  ) async {
    final g = XoxState();
    await mount(t, AdditionalGameKind.xox, model: g);
    for (final i in [0, 3, 1, 4, 2]) {
      await tap(t, 'cell-$i');
    }
    expect(find.text('X kazandı'), findsOneWidget);
    await tap(t, 'restart');
    expect(g.result, isEmpty);
    expect(g.board.every((v) => v.isEmpty), isTrue);
  });
  testWidgets('SOS plays overlapping scoring lines and resets', (t) async {
    final g = SosState();
    await mount(t, AdditionalGameKind.sos, model: g);
    for (final i in [0, 1, 2, 3, 5, 6, 7, 8]) {
      await tap(t, 'cell-$i');
    }
    await tap(t, 'letter-O');
    await tap(t, 'cell-4');
    expect(g.scores, [4, 0]);
    expect(find.text('1. oyuncu kazandı'), findsOneWidget);
    await tap(t, 'restart');
    expect(g.scores, [0, 0]);
  });
  testWidgets('2048 real move via button and focused keyboard, restart', (
    t,
  ) async {
    final g = TilesState(
      random: Random(2),
      initial: [2, 2, 2, 2, ...List.filled(12, 0)],
    );
    await mount(t, AdditionalGameKind.tiles, model: g);
    await tap(t, 'move-left');
    expect(g.score, 8);
    expect(g.tiles.take(2), [4, 4]);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.pump();
    expect(g.tiles.sublist(12).any((n) => n != 0), isTrue);
    await tap(t, 'restart');
    expect(g.score, 0);
    expect(g.tiles.where((x) => x != 0).length, 2);
  });
  testWidgets('15 puzzle slides to win and restarts', (t) async {
    final g = SlideState(initial: [...List.generate(14, (i) => i + 1), 0, 15]);
    await mount(t, AdditionalGameKind.slide, model: g);
    await tap(t, 'cell-15');
    expect(find.text('Sıraladın!'), findsOneWidget);
    await tap(t, 'restart');
    expect(g.won, isFalse);
    expect(g.moves, 0);
  });
  testWidgets('mines flag mode, first safe reveal, loss, restart', (t) async {
    final g = MinesState(random: Random(5));
    await mount(t, AdditionalGameKind.mines, model: g);
    await tap(t, 'flag-mode');
    await tap(t, 'cell-12');
    expect(g.flags, {12});
    await tap(t, 'cell-12');
    await tap(t, 'flag-mode');
    await tap(t, 'cell-12');
    expect(g.opened.contains(12), isTrue);
    expect(g.lost, isFalse);
    await tap(t, 'cell-${g.mines.first}');
    expect(find.text('Mayına bastın.'), findsOneWidget);
    await tap(t, 'restart');
    expect(g.opened, isEmpty);
    expect(g.mines, isEmpty);
  });
  testWidgets('hangman typed Turkish guesses, end and restart focus', (
    t,
  ) async {
    final g = HangmanState(words: ['ÇIĞ']);
    await mount(t, AdditionalGameKind.hangman, model: g);
    for (final l in ['ç', 'ı', 'ğ']) {
      await t.enterText(find.byKey(const ValueKey('guess-input')), l);
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pump();
    }
    expect(g.won, isTrue);
    expect(find.text('Kelimeyi buldun!'), findsOneWidget);
    await tap(t, 'restart');
    await t.pump();
    final input = t.widget<TextField>(find.byType(TextField));
    expect(input.focusNode!.hasFocus, isTrue);
    await t.enterText(find.byType(TextField), 'a');
    await tap(t, 'guess');
    expect(g.errors, 1);
    expect(input.focusNode!.hasFocus, isTrue);
  });
  testWidgets('number guess button, Enter, win and reset focus', (t) async {
    final g = NumberState(answer: 50);
    await mount(t, AdditionalGameKind.number, model: g);
    await t.enterText(find.byType(TextField), '20');
    await tap(t, 'guess');
    expect(find.textContaining('Daha büyük'), findsWidgets);
    await t.enterText(find.byType(TextField), '50');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pump();
    expect(g.won, isTrue);
    await tap(t, 'restart');
    await t.pump();
    expect(g.attempts, 0);
    expect(
      t.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus,
      isTrue,
    );
  });
  testWidgets(
    'Simon user-started sequence, input, loss, restart cancels timer',
    (t) async {
      final g = SimonState(random: Random(2));
      await mount(t, AdditionalGameKind.simon, model: g);
      await tap(t, 'start-sequence');
      await t.pump(const Duration(seconds: 2));
      expect(g.showing, isFalse);
      await tap(t, 'pad-${g.sequence.first}');
      expect(g.sequence.length, 2);
      await t.pump(const Duration(seconds: 3));
      await tap(t, 'pad-${(g.sequence.first + 1) % 4}');
      expect(g.lost, isTrue);
      await tap(t, 'restart');
      expect(g.started, isFalse);
      await tap(t, 'start-sequence');
      await tap(t, 'restart');
      await t.pump(const Duration(seconds: 8));
      expect(g.started, isFalse);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 8));
      expect(t.takeException(), isNull);
    },
  );
  for (final brightness in Brightness.values) {
    for (final kind in AdditionalGameKind.values) {
      testWidgets(
        '${kind.name} 320px double text ${brightness.name}, playable and restart',
        (t) async {
          t.view.physicalSize = const Size(320, 640);
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.resetPhysicalSize);
          addTearDown(t.view.resetDevicePixelRatio);
          await mount(t, kind, brightness: brightness, scale: 2);
          expect(t.takeException(), isNull);
          switch (kind) {
            case AdditionalGameKind.xox:
            case AdditionalGameKind.sos:
            case AdditionalGameKind.mines:
              await tap(t, 'cell-0');
            case AdditionalGameKind.tiles:
              await tap(t, 'move-down');
            case AdditionalGameKind.slide:
              final movable = find
                  .byWidgetPredicate(
                    (w) =>
                        w is OutlinedButton &&
                        w.key.toString().contains('cell-') &&
                        w.onPressed != null,
                  )
                  .first;
              await t.ensureVisible(movable);
              await t.pumpAndSettle();
              await t.tap(movable);
              await t.pump();
              expect(find.text('Hamle: 1'), findsOneWidget);
            case AdditionalGameKind.hangman:
              await tap(t, 'key-A');
            case AdditionalGameKind.number:
              await t.enterText(find.byType(TextField), '40');
              await tap(t, 'guess');
            case AdditionalGameKind.simon:
              await tap(t, 'start-sequence');
              await t.pump(const Duration(seconds: 2));
              await tap(t, 'pad-0');
          }
          expect(t.takeException(), isNull);
          await tap(t, 'restart');
          expect(t.takeException(), isNull);
          await t.pumpWidget(const SizedBox());
        },
      );
    }
  }
}
