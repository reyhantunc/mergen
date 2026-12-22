import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/discover/astrology.dart';
import 'package:mergen_frontend/history/ataturk.dart';
import 'package:mergen_frontend/mola/core_games.dart';
import 'package:mergen_frontend/theme/app_theme.dart';

void main() {
  testWidgets('reflex idle targets use accessible theme-aware foreground', (
    t,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        theme: mergenTheme(Brightness.light),
        home: const Scaffold(body: ReflexGame()),
      ),
    );
    await t.pumpAndSettle();
    for (final button in t.widgetList<FilledButton>(
      find.byType(FilledButton),
    )) {
      final foreground = button.style?.foregroundColor?.resolve({});
      if (foreground != null) {
        expect(foreground.computeLuminance(), lessThan(.3));
      }
    }
    await t.pumpWidget(const SizedBox());
  });
  testWidgets('astrology honors light host brightness', (t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: mergenTheme(Brightness.light),
        home: const AstrologyPage(),
      ),
    );
    await t.pumpAndSettle();
    expect(
      Theme.of(t.element(find.byType(Scaffold))).brightness,
      Brightness.light,
    );
  });
  testWidgets('history metadata uses dark readable text on light host', (
    t,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        theme: mergenTheme(Brightness.light),
        home: const AtaturkPage(),
      ),
    );
    await t.pumpAndSettle();
    for (final text in t.widgetList<Text>(find.byType(Text))) {
      if (text.style?.color case final color?) {
        expect(color.computeLuminance(), lessThan(.3), reason: text.data);
      }
    }
    await t.pumpWidget(const SizedBox());
  });
}
