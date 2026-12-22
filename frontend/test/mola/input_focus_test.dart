import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/mola/core_games.dart';

void main() {
  for (final game
      in <({String name, Widget widget, String input, String guess})>[
        (
          name: 'word',
          widget: const WordGame(answer: 'KİTAP'),
          input: 'word-input',
          guess: 'KALEM',
        ),
        (
          name: 'code',
          widget: const CodeLockGame(code: '0123'),
          input: 'code-input',
          guess: '4567',
        ),
      ]) {
    testWidgets(
      '${game.name} accepts typing immediately without clicking its input',
      (tester) async {
        await tester.pumpWidget(MaterialApp(home: Scaffold(body: game.widget)));
        await tester.pumpAndSettle();
        final editor = tester.widget<EditableText>(
          find.descendant(
            of: find.byKey(ValueKey(game.input)),
            matching: find.byType(EditableText),
          ),
        );
        expect(editor.focusNode.hasFocus, isTrue);
        tester.testTextInput.enterText(game.guess);
        await tester.pump();
        expect(editor.controller.text, game.guess);
      },
    );

    testWidgets(
      '${game.name} focuses the input again when a finished round is restarted',
      (tester) async {
        await tester.pumpWidget(MaterialApp(home: Scaffold(body: game.widget)));
        await tester.pumpAndSettle();
        final input = find.byKey(ValueKey(game.input));
        tester.testTextInput.enterText(game.name == 'word' ? 'KİTAP' : '0123');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        expect(tester.widget<TextField>(input).enabled, isFalse);
        final restart = find.text(
          game.name == 'word' ? 'Yeniden başla' : 'Yeni kilit',
        );
        await tester.ensureVisible(restart);
        await tester.tap(restart);
        await tester.pumpAndSettle();
        final editor = tester.widget<EditableText>(
          find.descendant(of: input, matching: find.byType(EditableText)),
        );
        expect(editor.focusNode.hasFocus, isTrue);
        tester.testTextInput.enterText(game.guess);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        expect(find.text('Deneme: 1 / 6'), findsOneWidget);
      },
    );

    testWidgets(
      '${game.name} leaves other routes and text fields alone and disposes cleanly',
      (tester) async {
        final navigator = GlobalKey<NavigatorState>();
        await tester.pumpWidget(
          MaterialApp(
            navigatorKey: navigator,
            home: Scaffold(body: game.widget),
          ),
        );
        await tester.pumpAndSettle();
        final gameEditor = tester.widget<EditableText>(
          find.byType(EditableText),
        );
        navigator.currentState!.push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(
              body: TextField(autofocus: true, key: ValueKey('other-input')),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final otherEditor = tester.widget<EditableText>(
          find.descendant(
            of: find.byKey(const ValueKey('other-input')),
            matching: find.byType(EditableText),
          ),
        );
        expect(otherEditor.focusNode.hasFocus, isTrue);
        tester.testTextInput.enterText('Başka alan');
        await tester.pumpAndSettle();
        expect(otherEditor.controller.text, 'Başka alan');
        expect(gameEditor.controller.text, isEmpty);
        navigator.currentState!.pop();
        await tester.pumpAndSettle();
        expect(gameEditor.focusNode.hasFocus, isTrue);
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    for (final submitWithEnter in [true, false]) {
      testWidgets(
        '${game.name} keeps typing focus after ${submitWithEnter ? 'Enter' : 'the submit button'}, including invalid guesses',
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(home: Scaffold(body: game.widget)),
          );
          await tester.pumpAndSettle();
          final editor = tester.widget<EditableText>(
            find.descendant(
              of: find.byKey(ValueKey(game.input)),
              matching: find.byType(EditableText),
            ),
          );
          tester.testTextInput.enterText(game.guess);
          if (submitWithEnter) {
            await tester.testTextInput.receiveAction(TextInputAction.done);
          } else {
            final button = find.text(
              game.name == 'word' ? 'Tahmin et' : 'Kodu dene',
            );
            await tester.ensureVisible(button);
            await tester.tap(button);
          }
          await tester.pumpAndSettle();
          expect(find.text('Deneme: 1 / 6'), findsOneWidget);
          expect(editor.focusNode.hasFocus, isTrue);
          tester.testTextInput.enterText(game.guess);
          await tester.testTextInput.receiveAction(TextInputAction.done);
          await tester.pumpAndSettle();
          expect(find.text('Deneme: 2 / 6'), findsOneWidget);
          expect(editor.focusNode.hasFocus, isTrue);
          tester.testTextInput.enterText('X');
          await tester.testTextInput.receiveAction(TextInputAction.done);
          await tester.pumpAndSettle();
          expect(find.text('Deneme: 2 / 6'), findsOneWidget);
          expect(editor.focusNode.hasFocus, isTrue);
          expect(editor.controller.text, 'X');
        },
      );
    }
  }

  testWidgets(
    'word on-screen letters and delete return typing focus with the caret at the end',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: WordGame(answer: 'KİTAP')),
        ),
      );
      await tester.pumpAndSettle();
      final editor = tester.widget<EditableText>(find.byType(EditableText));
      // Clicking an auxiliary control may first move focus away from the editor.
      editor.focusNode.unfocus();
      await tester.pumpAndSettle();
      final key = find.byKey(const ValueKey('word-key-İ'));
      await tester.ensureVisible(key);
      await tester.tap(key);
      await tester.pumpAndSettle();
      expect(editor.focusNode.hasFocus, isTrue);
      expect(editor.controller.text, 'İ');
      expect(editor.controller.selection.baseOffset, 1);
      tester.testTextInput.enterText('İN');
      await tester.pump();
      editor.focusNode.unfocus();
      await tester.pumpAndSettle();
      final erase = find.text('Sil');
      await tester.ensureVisible(erase);
      await tester.tap(erase);
      await tester.pumpAndSettle();
      expect(editor.focusNode.hasFocus, isTrue);
      expect(editor.controller.text, 'İ');
      expect(editor.controller.selection.baseOffset, 1);
    },
    variant: TargetPlatformVariant({
      TargetPlatform.linux,
      TargetPlatform.windows,
      TargetPlatform.macOS,
    }),
  );
}
