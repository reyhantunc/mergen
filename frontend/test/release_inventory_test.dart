import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/api.dart';
import 'package:mergen_frontend/discover/quiz_catalog.dart';
import 'package:mergen_frontend/mola/catalog.dart';

void main() {
  test('release inventory contains forty complete quizzes and eight added games', () {
    final api = NewsApi();
    addTearDown(api.client.close);
    final games = molaCatalog(api);
    final quizIds = quizCatalog.map((q) => q.id).toSet();
    expect(quizCatalog.length, greaterThanOrEqualTo(40));
    expect(quizIds.length, quizCatalog.length);
    expect(games.map((g) => g.id).toSet().length, games.length);
    final addedGames = games.skip(6).toList();
    expect(addedGames.length, 8);
    final questions = quizCatalog.expand((q) => q.content.questions).toList();
    final results = quizCatalog.expand((q) => q.content.results).toList();
    expect(questions.map((q) => q.prompt).toSet().length, questions.length);
    expect(results.map((r) => r.title).toSet().length, results.length);
    expect(results.map((r) => r.description).toSet().length, results.length);
    for (final quiz in quizCatalog) {
      expect(quiz.content.questions.length, greaterThanOrEqualTo(4));
      expect(quiz.content.results.length, 4);
      for (final question in quiz.content.questions) {
        expect(question.options.length, 4);
        expect(question.options.toSet().length, 4);
      }
    }
    final inventory = {
      'counts': {
        'quizzes': quizCatalog.length,
        'questions': questions.length,
        'options': questions.fold<int>(0, (n, q) => n + q.options.length),
        'results': results.length,
        'catalogEntries': games.length,
        'newGames': addedGames.length,
      },
      'quizzes': [
        for (final q in quizCatalog)
          {
            'id': q.id,
            'title': q.title,
            'summary': q.summary,
            'cover': q.cover,
            'questions': q.content.questions.length,
            'results': q.content.results.length,
          },
      ],
      'games': [
        for (final g in games)
          {
            'id': g.id,
            'title': g.title,
            'description': g.description,
            'new': addedGames.contains(g),
          },
      ],
    };
    final destination = Platform.environment['MERGEN_RELEASE_INVENTORY'];
    if (destination != null) {
      File(destination).writeAsStringSync(
        const JsonEncoder.withIndent('  ').convert(inventory),
      );
    }
    // Emitted from the actual executable catalogs, not hand-counted summaries.
    // ignore: avoid_print
    print(jsonEncode(inventory['counts']));
  });
}
