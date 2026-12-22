import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/discover/quiz_data.dart';
import 'package:mergen_frontend/discover/quiz_catalog.dart';
import 'package:mergen_frontend/discover/artwork.dart';
import 'package:mergen_frontend/discover/quizzes.dart';

Future<void> tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.tap(f);
  await t.pumpAndSettle();
}

double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return ((x > y ? x : y) + .05) / ((x > y ? y : x) + .05);
}

void main() {
  test('public catalog IDs, metadata, licensed covers and content align', () {
    expect(quizCatalog, hasLength(40));
    expect(quizCatalog.map((q) => q.id).toSet(), hasLength(40));
    expect(quizCatalog.map((q) => q.title).toSet(), hasLength(40));
    for (var i = 0; i < quizCatalog.length; i++) {
      final quiz = quizCatalog[i];
      expect(RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$').hasMatch(quiz.id), isTrue);
      expect(quiz.summary.length, greaterThan(25));
      expect(photoCredits.containsKey(quiz.cover), isTrue);
      expect(identical(quiz.content, quizContents[i]), isTrue);
      expect(quiz.content.questions, hasLength(i < 6 ? 6 : 4));
    }
    expect(quizSearchKey('İSTASYON IŞIK'), 'istasyon ışık');
  });

  testWidgets(
    'four-question result editor preserves answers and replaces scores',
    (t) async {
      await t.pumpWidget(const MaterialApp(home: QuizzesPage()));
      await tap(t, find.byKey(const ValueKey('start-6')));
      for (final answer in [2, 1, 2, 1]) {
        await tap(t, find.byKey(ValueKey('answer-$answer')));
        await tap(t, find.byKey(const ValueKey('next')));
      }
      final content = quizContents[6];
      expect(find.text(content.results[1].title), findsOneWidget);
      expect(
        find.textContaining('${content.results[1].title}: 2 puan'),
        findsOneWidget,
      );
      await tap(t, find.text('Yanıtları düzenle'));
      expect(find.text('Soru 4 / 4'), findsOneWidget);
      expect(find.textContaining('B · Biletlerin Hafızası ✓'), findsOneWidget);
      await tap(t, find.text('Önceki soru'));
      expect(
        find.textContaining('C · İstasyondaki küçük gece konserine ✓'),
        findsOneWidget,
      );
      await tap(t, find.byKey(const ValueKey('next')));
      await tap(t, find.byKey(const ValueKey('answer-2')));
      await tap(t, find.byKey(const ValueKey('next')));
      expect(find.text(content.results[2].title), findsOneWidget);
      expect(
        find.textContaining('${content.results[2].title}: 3 puan'),
        findsOneWidget,
      );
      expect(
        find.textContaining('${content.results[1].title}: 1 puan'),
        findsOneWidget,
      );
      await tap(t, find.text('Testlere dön'));
      await tap(t, find.byKey(const ValueKey('start-7')));
      expect(find.text('Soru 1 / 4'), findsOneWidget);
      expect(
        t.widget<FilledButton>(find.byKey(const ValueKey('next'))).onPressed,
        isNull,
      );
      await t.tap(find.byType(BackButton));
      await t.pumpAndSettle();
      expect(find.text('40 test gösteriliyor'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
  testWidgets('search filters forty quizzes and reports the actual count', (
    t,
  ) async {
    await t.pumpWidget(const MaterialApp(home: QuizzesPage()));
    expect(find.text('40 test gösteriliyor'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'gece treni');
    await t.pumpAndSettle();
    expect(find.text('1 test gösteriliyor'), findsOneWidget);
    expect(find.byKey(const ValueKey('start-6')), findsOneWidget);
    expect(find.byKey(const ValueKey('start-0')), findsNothing);
    await t.enterText(find.byType(TextField), 'eşleşmeyenbirifade');
    await t.pumpAndSettle();
    expect(find.text('0 test gösteriliyor'), findsOneWidget);
    expect(find.text('Aramana uygun test yok.'), findsOneWidget);
    await tap(t, find.byTooltip('Aramayı temizle'));
    expect(find.text('40 test gösteriliyor'), findsOneWidget);
  });

  for (var quiz = 0; quiz < 40; quiz++) {
    testWidgets(
      'quiz $quiz completes actual questions and restarts at 320px 2x',
      (t) async {
        t.view.physicalSize = const Size(320, 568);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        await t.pumpWidget(
          MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(2)),
              child: child!,
            ),
            home: const QuizzesPage(),
          ),
        );
        await tap(t, find.byKey(ValueKey('start-$quiz')));
        final content = quizContents[quiz];
        for (var q = 0; q < content.questions.length; q++) {
          expect(
            find.text('Soru ${q + 1} / ${content.questions.length}'),
            findsOneWidget,
          );
          expect(
            find.textContaining('Yalnızca eğlence amaçlıdır'),
            findsOneWidget,
          );
          expect(
            t
                .widget<FilledButton>(find.byKey(const ValueKey('next')))
                .onPressed,
            isNull,
          );
          await tap(t, find.byKey(const ValueKey('answer-2')));
          await tap(t, find.byKey(const ValueKey('next')));
          expect(t.takeException(), isNull);
        }
        expect(find.text(content.results[2].title), findsOneWidget);
        expect(
          find.textContaining(
            '${content.results[2].title}: ${content.questions.length} puan',
          ),
          findsOneWidget,
        );
        expect(
          find.textContaining(
            'Eşitlikte aşağıdaki listede önce gelen kategori seçilir.',
          ),
          findsOneWidget,
        );
        await tap(t, find.text('Yeniden başla'));
        expect(
          find.text('Soru 1 / ${content.questions.length}'),
          findsOneWidget,
        );
        expect(
          t.widget<FilledButton>(find.byKey(const ValueKey('next'))).onPressed,
          isNull,
        );
        await tap(t, find.text('Testlere dön'));
        expect(find.text('40 test gösteriliyor'), findsOneWidget);
        expect(t.takeException(), isNull);
      },
    );
  }

  for (final brightness in Brightness.values) {
    testWidgets(
      '$brightness uses semantic theme colors on questions and results',
      (t) async {
        final theme = ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.teal,
            brightness: brightness,
          ),
        );
        final semantics = t.ensureSemantics();
        await t.pumpWidget(
          MaterialApp(theme: theme, home: const QuizzesPage()),
        );
        expect(
          t.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
          theme.scaffoldBackgroundColor,
        );
        await tap(t, find.byKey(const ValueKey('start-6')));
        final prompt = find.text(quizContents[6].questions[0].prompt);
        expect(
          t.widget<Text>(prompt).style!.color,
          theme.colorScheme.onSurface,
        );
        final button = t.widget<OutlinedButton>(
          find.byKey(const ValueKey('answer-0')),
        );
        expect(
          button.style!.foregroundColor!.resolve({}),
          theme.colorScheme.onSurface,
        );
        expect(
          contrast(theme.colorScheme.onSurface, theme.colorScheme.surface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(
            theme.colorScheme.onSurfaceVariant,
            theme.scaffoldBackgroundColor,
          ),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(theme.colorScheme.primary, theme.scaffoldBackgroundColor),
          greaterThanOrEqualTo(4.5),
        );
        await tap(t, find.byKey(const ValueKey('answer-0')));
        final selected = t
            .widget<OutlinedButton>(find.byKey(const ValueKey('answer-0')))
            .style!;
        expect(
          contrast(
            selected.foregroundColor!.resolve({})!,
            selected.backgroundColor!.resolve({})!,
          ),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          t
              .getSemantics(find.byKey(const ValueKey('answer-0')))
              .getSemanticsData()
              .flagsCollection.isSelected,
          Tristate.isTrue,
        );
        for (var q = 0; q < 4; q++) {
          if (q > 0) await tap(t, find.byKey(const ValueKey('answer-0')));
          await tap(t, find.byKey(const ValueKey('next')));
        }
        final description = t.widget<Text>(
          find.text(quizContents[6].results[0].description),
        );
        expect(description.style!.color, theme.colorScheme.onSurface);
        expect(t.takeException(), isNull);
        semantics.dispose();
      },
    );
  }
}
