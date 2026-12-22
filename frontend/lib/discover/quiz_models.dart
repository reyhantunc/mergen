/// Local entertainment choices, never a diagnostic instrument.
class QuizQuestion {
  const QuizQuestion(this.prompt, this.options);
  final String prompt;
  final List<String> options;
}

class QuizResult {
  const QuizResult(this.title, this.description);
  final String title, description;
}

class QuizContent {
  const QuizContent(this.questions, this.results);
  final List<QuizQuestion> questions;
  final List<QuizResult> results;
}

class QuizDefinition {
  const QuizDefinition(
    this.id,
    this.title,
    this.summary,
    this.cover,
    this.content,
  );
  final String id, title, summary, cover;
  final QuizContent content;
}
