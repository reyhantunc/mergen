import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/mola/core_games.dart';

void main() {
  testWidgets(
    'word rejects invalid input, preserves Turkish I and reveals six-attempt loss',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: WordGame(answer: 'KİTAP')),
        ),
      );
      final input = find.byKey(const ValueKey('word-input'));
      await tester.enterText(input, 'abc12');
      await tester.ensureVisible(find.text('Tahmin et'));
      await tester.tap(find.text('Tahmin et'));
      await tester.pump();
      expect(find.text('Tam 5 Türkçe harf girin.'), findsOneWidget);
      expect(find.text('Deneme: 0 / 6'), findsOneWidget);
      await tester.enterText(input, '');
      for (final letter in ['I', 'İ']) {
        await tester.ensureVisible(find.byKey(ValueKey('word-key-$letter')));
        await tester.tap(find.byKey(ValueKey('word-key-$letter')));
        await tester.pump();
      }
      expect(tester.widget<TextField>(input).controller!.text, 'Iİ');
      await tester.ensureVisible(find.text('Sil'));
      await tester.tap(find.text('Sil'));
      await tester.pump();
      expect(tester.widget<TextField>(input).controller!.text, 'I');
      for (var i = 0; i < 6; i++) {
        await tester.ensureVisible(input);
        await tester.enterText(input, 'KALEM');
        await tester.ensureVisible(find.text('Tahmin et'));
        await tester.tap(find.text('Tahmin et'));
        await tester.pump();
      }
      expect(find.text('Tur bitti. Kelime: KİTAP'), findsOneWidget);
      expect(tester.widget<TextField>(input).enabled, isFalse);
      await tester.ensureVisible(find.text('Yeniden başla'));
      await tester.tap(find.text('Yeniden başla'));
      await tester.pump();
      expect(find.text('Deneme: 0 / 6'), findsOneWidget);
    },
  );
  testWidgets(
    'code renders exact feedback and loss then starts a clean round',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: CodeLockGame(code: '0123')),
        ),
      );
      final input = find.byKey(const ValueKey('code-input'));
      await tester.enterText(input, '0214');
      await tester.tap(find.text('Kodu dene'));
      await tester.pump();
      expect(find.text('✓ 1 doğru yer'), findsOneWidget);
      expect(find.text('↔ 2 başka yer'), findsOneWidget);
      for (var i = 0; i < 5; i++) {
        await tester.enterText(input, '4567');
        await tester.tap(find.text('Kodu dene'));
        await tester.pump();
      }
      expect(find.text('Denemeler bitti. Kod: 0123'), findsOneWidget);
      expect(tester.widget<TextField>(input).enabled, isFalse);
      await tester.ensureVisible(find.text('Yeni kilit'));
      await tester.tap(find.text('Yeni kilit'));
      await tester.pump();
      expect(find.text('Deneme: 0 / 6'), findsOneWidget);
      expect(find.text('✓ 1 doğru yer'), findsNothing);
    },
  );
  test(
    'duplicate letters cannot reuse an exact or already consumed letter',
    () {
      expect(markWord('KABAK', 'AKKAA'), [
        LetterMark.present,
        LetterMark.present,
        LetterMark.present,
        LetterMark.exact,
        LetterMark.absent,
      ]);
      final round = WordRound('KİTAP');
      for (final invalid in [
        'ABCD',
        'ABCDEF',
        'ABCDE!',
        'A B C',
        'QWXYZ',
        '12345',
      ]) {
        expect(round.submit(invalid), isNotNull);
      }
      expect(round.guesses, isEmpty);
    },
  );
  testWidgets(
    'reflex pauses while ticker inactive, host inactive, backgrounded or route covered',
    (tester) async {
      Widget host({bool ticker = true, bool active = true}) => MaterialApp(
        home: Scaffold(
          body: TickerMode(
            enabled: ticker,
            child: ReflexGame(active: active, seed: 1),
          ),
        ),
      );
      await tester.pumpWidget(host());
      await tester.tap(find.text('Başlat'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Geçen: 0.5 sn · Kalan: 19.5 sn'), findsOneWidget);
      await tester.pumpWidget(host(ticker: false));
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('Geçen: 0.5 sn · Kalan: 19.5 sn'), findsOneWidget);
      expect(find.text('Devam et'), findsOneWidget);
      await tester.pumpWidget(host());
      await tester.tap(find.text('Devam et'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Geçen: 1.0 sn · Kalan: 19.0 sn'), findsOneWidget);
      await tester.pumpWidget(host(active: false));
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('Geçen: 1.0 sn · Kalan: 19.0 sn'), findsOneWidget);
      await tester.pumpWidget(host());
      await tester.tap(find.text('Devam et'));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('Geçen: 1.0 sn · Kalan: 19.0 sn'), findsOneWidget);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.tap(find.text('Devam et'));
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('Başka sayfa')),
        ),
      );
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 3));
      navigator.pop();
      await tester.pumpAndSettle();
      expect(find.text('Geçen: 1.0 sn · Kalan: 19.0 sn'), findsOneWidget);
      expect(find.text('Devam et'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
    },
  );
  test(
    'reflex round explicit start, deterministic scoring, pause and timed end',
    () {
      final round = ReflexRound(seed: 11, duration: const Duration(seconds: 2));
      expect(round.running, isFalse);
      round.hit(round.target);
      expect(round.score, 0);
      round.start();
      final first = round.target;
      round.hit(first);
      expect(round.score, 1);
      expect(round.target, isNot(first));
      round.hit((round.target + 1) % 6);
      expect(round.misses, 1);
      round.advance(const Duration(milliseconds: 500));
      round.pause();
      round.advance(const Duration(seconds: 10));
      expect(round.elapsed, const Duration(milliseconds: 500));
      round.resume();
      round.advance(const Duration(seconds: 2));
      expect(round.finished, isTrue);
      expect(round.running, isFalse);
      expect(round.elapsed, const Duration(seconds: 2));
      round.reset();
      expect(round.started, isFalse);
      expect(round.score, 0);
    },
  );
  testWidgets('reflex target, keyboard, timer, stop, reset and disposal', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ReflexGame(seed: 11, duration: Duration(seconds: 2)),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Geçen: 0.0 sn · Kalan: 2.0 sn'), findsOneWidget);
    await tester.tap(find.text('Başlat'));
    await tester.pump();
    final target = tester.widget<Icon>(find.byIcon(Icons.star));
    expect(target.icon, Icons.star);
    final targetButton = find.ancestor(
      of: find.byIcon(Icons.star),
      matching: find.byType(FilledButton),
    );
    final key =
        tester.widget<FilledButton>(targetButton).key! as ValueKey<String>;
    final index = int.parse(key.value.split('-').last);
    await tester.sendKeyEvent(
      LogicalKeyboardKey(int.parse('31', radix: 16) + index),
    );
    await tester.pump();
    expect(find.text('Puan: 1 · Hata: 0'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.textContaining('Süre doldu!'), findsOneWidget);
    await tester.tap(find.text('Sıfırla'));
    await tester.pump();
    await tester.tap(find.text('Başlat'));
    await tester.pump();
    await tester.tap(find.text('Durdur'));
    await tester.pump();
    expect(find.textContaining('Tur durduruldu.'), findsOneWidget);
    await tester.tap(find.text('Sıfırla'));
    await tester.pump();
    await tester.tap(find.text('Başlat'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    expect(tester.takeException(), isNull);
  });
  test('code digits and exact/misplaced feedback, six tries, leading zero', () {
    final game = CodeRound('0123');
    expect(game.submit('0012'), isNotNull);
    expect(game.submit('abcd'), isNotNull);
    expect(game.submit('123'), isNotNull);
    expect(game.guesses, isEmpty);
    expect(game.submit('0214'), isNull);
    expect(game.feedback.single.exact, 1);
    expect(game.feedback.single.misplaced, 2);
    expect(game.submit('3210'), isNull);
    expect(game.feedback.last.exact, 0);
    expect(game.feedback.last.misplaced, 4);
    expect(game.submit('0123'), isNull);
    expect(game.won, isTrue);
    expect(game.submit('4567'), isNotNull);
    final lost = CodeRound('0123');
    for (var i = 0; i < 6; i++) {
      lost.submit('4567');
    }
    expect(lost.over, isTrue);
    expect(lost.won, isFalse);
    expect(makeCode(Random(7)).split('').toSet().length, 4);
  });
  testWidgets('code puzzle input, win and reset at 320px', (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: CodeLockGame(code: '0123')),
      ),
    );
    await tester.enterText(find.byKey(const ValueKey('code-input')), '0012');
    await tester.tap(find.text('Kodu dene'));
    await tester.pump();
    expect(find.textContaining('farklı rakam'), findsWidgets);
    await tester.enterText(find.byKey(const ValueKey('code-input')), '0123');
    await tester.tap(find.text('Kodu dene'));
    await tester.pump();
    expect(find.textContaining('Kilit açıldı!'), findsOneWidget);
    await tester.ensureVisible(find.text('Yeni kilit'));
    await tester.tap(find.text('Yeni kilit'));
    await tester.pump();
    expect(find.text('Deneme: 0 / 6'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'word keyboard distinguishes I/İ; win, practice, restart and 320px layout',
    (tester) async {
      tester.view.physicalSize = const Size(320, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: WordGame(answer: 'İNCİR')),
        ),
      );
      for (final letter in ['İ', 'N', 'C', 'İ', 'R']) {
        await tester.ensureVisible(find.byKey(ValueKey('word-key-$letter')));
        await tester.tap(find.byKey(ValueKey('word-key-$letter')));
        await tester.pump();
      }
      expect(find.text('İNCİR'), findsOneWidget);
      await tester.ensureVisible(find.text('Tahmin et'));
      await tester.tap(find.text('Tahmin et'));
      await tester.pump();
      expect(find.textContaining('Bildiniz!'), findsOneWidget);
      await tester.ensureVisible(find.text('Yeniden başla'));
      await tester.tap(find.text('Yeniden başla'));
      await tester.pump();
      expect(find.text('Deneme: 0 / 6'), findsOneWidget);
      await tester.ensureVisible(find.text('Alıştırma'));
      await tester.tap(find.text('Alıştırma'));
      await tester.pump();
      expect(find.textContaining('Alıştırma modu'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  test('daily uses Turkey midnight, curated pool and six-attempt loss', () {
    expect(
      dailyWord(DateTime.utc(2026, 10, 28, 20, 59)),
      dailyWord(DateTime.utc(2026, 10, 28, 0)),
    );
    expect(
      turkeyDay(DateTime.utc(2026, 10, 28, 21)),
      turkeyDay(DateTime.utc(2026, 10, 28, 20, 59)) + 1,
    );
    expect(wordPool.length, greaterThan(30));
    expect(wordPool.toSet().length, wordPool.length);
    for (final word in wordPool) {
      expect(word.length, 5);
      expect(word.split('').every(turkishAlphabet.contains), isTrue);
    }
    final game = WordRound('KİTAP');
    for (var i = 0; i < 6; i++) {
      game.submit('KALEM');
    }
    expect(game.over, isTrue);
    expect(game.won, isFalse);
  });
  test('Turkish word normalization, validation and duplicate consumption', () {
    expect(turkishUpper('ışık'), 'IŞIK');
    expect(turkishUpper('iklim'), 'İKLİM');
    final game = WordRound('KİTAP');
    expect(game.submit('12345'), isNotNull);
    expect(game.submit('kısa'), isNotNull);
    expect(game.guesses, isEmpty);
    expect(game.submit('takip'), isNull);
    expect(game.feedback.single, [
      LetterMark.present,
      LetterMark.present,
      LetterMark.present,
      LetterMark.present,
      LetterMark.exact,
    ]);
    expect(markWord('KABAK', 'AAAAA'), [
      LetterMark.absent,
      LetterMark.exact,
      LetterMark.absent,
      LetterMark.exact,
      LetterMark.absent,
    ]);
    expect(game.submit('kitap'), isNull);
    expect(game.won, isTrue);
    expect(game.submit('KİTAP'), isNotNull);
  });
}
