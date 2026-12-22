import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/discover/quizzes.dart';
import 'package:mergen_frontend/discover/quiz_data.dart';

Future<void> tapVisible(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  test('at least forty distinct scenarios have complete original content', () {
    expect(quizContents.length, greaterThanOrEqualTo(40));
    final prompts = <String>{};
    final titles = <String>{};
    final descriptions = <String>{};
    for (final content in quizContents) {
      expect(content.questions.length, greaterThanOrEqualTo(4));
      expect(content.results, hasLength(4));
      for (final question in content.questions) {
        expect(question.options, hasLength(4));
        expect(question.options.toSet(), hasLength(4));
        expect(prompts.add(question.prompt), isTrue);
      }
      for (final result in content.results) {
        expect(titles.add(result.title), isTrue);
        expect(descriptions.add(result.description), isTrue);
        expect(result.description.length, greaterThan(70));
      }
    }
  });
  testWidgets('catalog retains the six original six-question quizzes', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: QuizzesPage()));
    expect(find.text('6 soru · Başla'), findsNWidgets(6));
    await tapVisible(tester, find.byKey(const ValueKey('start-5')));
    expect(find.text('Festivaldeki stilin'), findsOneWidget);
  });
  testWidgets('catalog start actions have distinct accessible quiz names', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    // Dispose before Flutter's end-of-test semantics verification.
    await tester.pumpWidget(const MaterialApp(home: QuizzesPage()));
    for (var quiz = 0; quiz < 6; quiz++) {
      await tester.ensureVisible(find.byKey(ValueKey('start-$quiz')));
      await tester.pumpAndSettle();
      const names = [
        'Mola karakterin',
        'Hayali hafta sonun',
        'Bir ekipteki süper gücün',
        'Hayali kafe köşen',
        'Dijital dünyadaki avatarın',
        'Festivaldeki stilin',
      ];
      expect(
        find.bySemanticsLabel('${names[quiz]}: 6 soruluk testi başlat'),
        findsOneWidget,
      );
    }
    semantics.dispose();
  });
  const resultTitles = [
    [
      'Pencere kenarı gezgini',
      'Köşe başı kâşifi',
      'Muhabbet kıvılcımı',
      'Cep atölyesi ustası',
    ],
    [
      'Yavaş rota tasarımcısı',
      'Yeni durak avcısı',
      'Birlikte güzel planlayıcısı',
      'Hatıra üreticisi',
    ],
    [
      'Yol açan haritacı',
      'Olasılık kâşifi',
      'Bağ kuran kaptan',
      'Deneme ustası',
    ],
    [
      'Kitap arası köşe',
      'Gezgin fincan tezgâhı',
      'Mahalle masası',
      'Renkli tarif laboratuvarı',
    ],
    ['Piksel bahçıvanı', 'Yıldız rotacısı', 'Lonca elçisi', 'Dünya kurucusu'],
    [
      'Akustik çayır konuğu',
      'Sahne rotası gezgini',
      'Buluşma noktası yıldızı',
      'Işıklı kostüm tasarımcısı',
    ],
  ];
  for (var quiz = 0; quiz < 6; quiz++) {
    for (var category = 0; category < 4; category++) {
      testWidgets(
        'quiz $quiz category $category has its own deterministic result',
        (tester) async {
          await tester.pumpWidget(const MaterialApp(home: QuizzesPage()));
          await tapVisible(tester, find.byKey(ValueKey('start-$quiz')));
          for (var question = 0; question < 6; question++) {
            await tapVisible(tester, find.byKey(ValueKey('answer-$category')));
            await tapVisible(tester, find.byKey(const ValueKey('next')));
          }
          expect(find.text(resultTitles[quiz][category]), findsOneWidget);
          expect(
            find.textContaining('${resultTitles[quiz][category]}: 6 puan'),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
  testWidgets('ties choose earliest category regardless of answer order', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: QuizzesPage()));
    await tapVisible(tester, find.byKey(const ValueKey('start-1')));
    for (final order in [
      [2, 1, 2, 1, 2, 1],
      [1, 2, 1, 2, 1, 2],
    ]) {
      for (final answer in order) {
        await tapVisible(tester, find.byKey(ValueKey('answer-$answer')));
        await tapVisible(tester, find.byKey(const ValueKey('next')));
      }
      expect(find.text('Yeni durak avcısı'), findsOneWidget);
      expect(find.textContaining('Yeni durak avcısı: 3 puan'), findsOneWidget);
      expect(
        find.textContaining('Birlikte güzel planlayıcısı: 3 puan'),
        findsOneWidget,
      );
      await tapVisible(tester, find.text('Yeniden başla'));
    }
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    '320px bare Scaffold scrolls catalog, questions and results at enlarged text',
    (tester) async {
      tester.view.resetPhysicalSize();
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(1.4)),
            child: child!,
          ),
          home: const QuizzesPage(),
        ),
      );
      for (var quiz = 0; quiz < 6; quiz++) {
        await tapVisible(tester, find.byKey(ValueKey('start-$quiz')));
        expect(tester.takeException(), isNull);
        for (var question = 0; question < 6; question++) {
          await tapVisible(tester, find.byKey(const ValueKey('answer-3')));
          await tapVisible(tester, find.byKey(const ValueKey('next')));
          expect(tester.takeException(), isNull);
        }
        expect(find.text(resultTitles[quiz][3]), findsOneWidget);
        await tapVisible(tester, find.text('Yeniden başla'));
        await tapVisible(tester, find.text('Testlere dön'));
        expect(tester.takeException(), isNull);
      }
    },
  );
  testWidgets(
    'back preserves later answers and editing replaces rather than adds points',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: QuizzesPage()));
      await tapVisible(tester, find.byKey(const ValueKey('start-0')));
      await tapVisible(tester, find.byKey(const ValueKey('answer-0')));
      await tapVisible(tester, find.byKey(const ValueKey('next')));
      await tapVisible(tester, find.byKey(const ValueKey('answer-2')));
      await tapVisible(tester, find.text('Önceki soru'));
      expect(
        find.textContaining('A · Bir fincanın yanındaki sessiz pencereye ✓'),
        findsOneWidget,
      );
      await tapVisible(tester, find.byKey(const ValueKey('answer-1')));
      await tapVisible(tester, find.byKey(const ValueKey('next')));
      expect(
        find.textContaining('C · Masadaki tatlı sohbet ✓'),
        findsOneWidget,
      );
      await tapVisible(tester, find.byKey(const ValueKey('next')));
      for (var i = 2; i < 6; i++) {
        await tapVisible(tester, find.byKey(const ValueKey('answer-1')));
        await tapVisible(tester, find.byKey(const ValueKey('next')));
      }
      expect(find.text('Köşe başı kâşifi'), findsOneWidget);
      expect(
        find.textContaining('Pencere kenarı gezgini: 0 puan'),
        findsOneWidget,
      );
      expect(find.textContaining('Köşe başı kâşifi: 5 puan'), findsOneWidget);
      expect(find.textContaining('Muhabbet kıvılcımı: 1 puan'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Soru 6 / 6'), findsOneWidget);
      await tapVisible(tester, find.text('Testlere dön'));
      await tapVisible(tester, find.byKey(const ValueKey('start-0')));
      expect(
        tester
            .widget<FilledButton>(find.byKey(const ValueKey('next')))
            .onPressed,
        isNull,
      );
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Biraz hayal, biraz sen'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  for (var quiz = 0; quiz < 6; quiz++) {
    testWidgets('quiz $quiz completes six questions and restarts', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: QuizzesPage()));
      await tapVisible(tester, find.byKey(ValueKey('start-$quiz')));
      for (var question = 0; question < 6; question++) {
        expect(find.text('Soru ${question + 1} / 6'), findsOneWidget);
        expect(find.byKey(const ValueKey('answer-0')), findsOneWidget);
        expect(find.byKey(const ValueKey('answer-3')), findsOneWidget);
        expect(
          tester
              .widget<FilledButton>(find.byKey(const ValueKey('next')))
              .onPressed,
          isNull,
        );
        await tapVisible(
          tester,
          find.byKey(ValueKey('answer-${question % 4}')),
        );
        await tapVisible(tester, find.byKey(const ValueKey('next')));
      }
      expect(find.text('Senin hayali sonucun'), findsOneWidget);
      expect(find.textContaining('Nasıl hesaplandı?'), findsOneWidget);
      await tapVisible(tester, find.text('Yeniden başla'));
      expect(find.text('Soru 1 / 6'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const ValueKey('next')))
            .onPressed,
        isNull,
      );
      await tapVisible(tester, find.text('Testlere dön'));
      expect(find.text('Biraz hayal, biraz sen'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('catalog keeps original titles and entertainment disclaimer', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: QuizzesPage()));
    expect(find.text('Mola karakterin'), findsOneWidget);
    expect(find.text('Hayali hafta sonun'), findsOneWidget);
    await tester.ensureVisible(find.text('Bir ekipteki süper gücün'));
    expect(find.text('Bir ekipteki süper gücün'), findsOneWidget);
    expect(
      find.text(
        'Yalnızca eğlence amaçlıdır; bilimsel kişilik ölçümü değildir.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
