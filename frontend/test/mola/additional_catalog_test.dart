import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mergen_frontend/api.dart';
import 'package:mergen_frontend/mola/catalog.dart';
import 'package:mergen_frontend/mola/hub.dart';
import 'package:mergen_frontend/mola/additional_games.dart';

void main() {
  test(
    'catalog preserves six IDs then appends exactly eight unique real games',
    () {
      final api = NewsApi();
      addTearDown(api.client.close);
      final entries = molaCatalog(api);
      expect(entries.length, 14);
      expect(entries.take(6).map((e) => e.id), [
        'manset',
        'kelime',
        'kod-kilidi',
        'refleks',
        'hafiza',
        'karar',
      ]);
      expect(entries.skip(6).map((e) => e.id), [
        'xox',
        'sos',
        '2048',
        'onbes-tas',
        'mayin-tarlasi',
        'adam-asmaca',
        'sayi-tahmini',
        'sira-hafizasi',
      ]);
      expect(entries.map((e) => e.id).toSet().length, 14);
      expect(entries.skip(6).map((e) => e.description).toSet().length, 8);
    },
  );
  testWidgets('all eight catalog routes open, play, restart and go back', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final api = NewsApi();
    addTearDown(api.client.close);
    final entries = molaCatalog(api);
    expect(entries.length, 14);
    await t.pumpWidget(MaterialApp(home: MolaHub(entries: entries)));
    await t.pumpAndSettle();
    for (final entry in entries.skip(6)) {
      final card = find.ancestor(
        of: find.text(entry.title),
        matching: find.byType(Card),
      );
      final play = find.descendant(
        of: card,
        matching: find.widgetWithText(FilledButton, 'Oyna'),
      );
      await t.ensureVisible(play);
      await t.pumpAndSettle();
      await t.tap(play);
      await t.pumpAndSettle();
      final game = t.widget<AdditionalGame>(find.byType(AdditionalGame));
      Finder control;
      switch (game.kind) {
        case AdditionalGameKind.xox:
        case AdditionalGameKind.sos:
        case AdditionalGameKind.mines:
          control = find.byKey(const ValueKey('cell-0'));
        case AdditionalGameKind.tiles:
          control = find.byKey(const ValueKey('move-down'));
        case AdditionalGameKind.slide:
          control = find
              .byWidgetPredicate(
                (w) =>
                    w is OutlinedButton &&
                    w.key.toString().contains('cell-') &&
                    w.onPressed != null,
              )
              .first;
        case AdditionalGameKind.hangman:
          control = find.byKey(const ValueKey('key-A'));
        case AdditionalGameKind.number:
          await t.enterText(find.byType(TextField), '40');
          control = find.byKey(const ValueKey('guess'));
        case AdditionalGameKind.simon:
          control = find.byKey(const ValueKey('start-sequence'));
      }
      await t.ensureVisible(control);
      await t.pumpAndSettle();
      await t.tap(control);
      await t.pump();
      final restart = find.byKey(const ValueKey('restart'));
      await t.ensureVisible(restart);
      await t.pumpAndSettle();
      await t.tap(restart);
      await t.pump();
      expect(t.takeException(), isNull);
      await t.pageBack();
      await t.pumpAndSettle();
      expect(find.byType(MolaHub), findsOneWidget);
    }
    final hide = find.byKey(const ValueKey('hide-xox'));
    await t.ensureVisible(hide);
    await t.pumpAndSettle();
    await t.tap(hide);
    await t.pumpAndSettle();
    expect(find.text('XOX'), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('mergen.mola.hidden.v1'), contains('xox'));
  });
}
