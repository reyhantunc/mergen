import 'package:flutter/material.dart';

import 'artwork.dart';
import 'quiz_catalog.dart';

const _disclaimer =
    'Yalnızca eğlence amaçlıdır; bilimsel kişilik ölçümü değildir.';

class QuizzesPage extends StatefulWidget {
  const QuizzesPage({super.key});
  @override
  State<QuizzesPage> createState() => _QuizzesPageState();
}

class _QuizzesPageState extends State<QuizzesPage> {
  int? _quiz;
  int _question = 0;
  List<int?> _answers = [];
  bool _complete = false;
  final _scroll = ScrollController();
  final _search = TextEditingController();

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  void _top() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _start(int index) {
    setState(() {
      _quiz = index;
      _question = 0;
      _answers = List.filled(quizCatalog[index].content.questions.length, null);
      _complete = false;
    });
    _top();
  }

  void _catalog() {
    setState(() {
      _quiz = null;
      _answers = [];
      _question = 0;
      _complete = false;
    });
    _top();
  }

  void _back() {
    if (!_complete && _question == 0) {
      _catalog();
      return;
    }
    setState(() {
      if (_complete) {
        _complete = false;
      } else {
        _question--;
      }
    });
    _top();
  }

  Widget _notice() => Text(
    _disclaimer,
    style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
  );

  List<Widget> _play() {
    final colors = Theme.of(context).colorScheme;
    final quiz = quizCatalog[_quiz!];
    final content = quiz.content;
    final count = content.questions.length;
    final scores = List.filled(content.results.length, 0);
    for (final answer in _answers) {
      if (answer != null) scores[answer]++;
    }
    var winner = 0;
    for (var i = 1; i < scores.length; i++) {
      if (scores[i] > scores[winner]) winner = i;
    }
    final result = content.results[winner];
    return [
      Text(
        quiz.title,
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: colors.onSurface,
        ),
      ),
      const SizedBox(height: 12),
      _notice(),
      const SizedBox(height: 8),
      Text(
        'Yanıtlar yalnızca bu açık testte tutulur; kaydedilmez veya gönderilmez.',
        style: TextStyle(color: colors.onSurfaceVariant),
      ),
      const SizedBox(height: 20),
      if (_complete) ...[
        Text(
          'Senin hayali sonucun',
          style: TextStyle(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        Icon(Icons.auto_awesome_outlined, size: 64, color: colors.primary),
        const SizedBox(height: 16),
        Semantics(
          liveRegion: true,
          header: true,
          child: Text(
            result.title,
            style: TextStyle(
              fontSize: 28,
              color: colors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          result.description,
          style: TextStyle(fontSize: 18, color: colors.onSurface),
        ),
        const SizedBox(height: 24),
        Text(
          'Nasıl hesaplandı? Her yanıt, aynı sıradaki sonuç kategorisine 1 puan ekler. En çok seçtiğin kategori kazanır. Eşitlikte aşağıdaki listede önce gelen kategori seçilir. Bu bir ölçüm değil, oyun kuralıdır.\n\n${List.generate(content.results.length, (i) => '${i + 1}. ${content.results[i].title}: ${scores[i]} puan').join('\n')}',
          style: TextStyle(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => _start(_quiz!),
          child: const Text('Yeniden başla'),
        ),
        TextButton(onPressed: _back, child: const Text('Yanıtları düzenle')),
      ] else ...[
        Semantics(
          liveRegion: true,
          header: true,
          child: Text(
            'Soru ${_question + 1} / $count',
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
        ),
        const SizedBox(height: 12),
        LinearProgressIndicator(
          value: (_question + 1) / count,
          semanticsLabel: 'Soru ilerlemesi',
        ),
        const SizedBox(height: 24),
        Text(
          content.questions[_question].prompt,
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
            color: colors.onSurface,
          ),
        ),
        const SizedBox(height: 20),
        for (var i = 0; i < content.questions[_question].options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: MergeSemantics(
              child: Semantics(
                selected: _answers[_question] == i,
                child: OutlinedButton(
                  key: ValueKey('answer-$i'),
                  style: OutlinedButton.styleFrom(
                    alignment: Alignment.centerLeft,
                    minimumSize: const Size(48, 56),
                    padding: const EdgeInsets.all(16),
                    foregroundColor: colors.onSurface,
                    backgroundColor: _answers[_question] == i
                        ? colors.primaryContainer
                        : colors.surface,
                    side: BorderSide(
                      color: _answers[_question] == i
                          ? colors.primary
                          : colors.outline,
                    ),
                  ),
                  onPressed: () => setState(() => _answers[_question] = i),
                  child: Text(
                    '${String.fromCharCode(65 + i)} · ${content.questions[_question].options[i]}${_answers[_question] == i ? ' ✓' : ''}',
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 8),
        FilledButton(
          key: const ValueKey('next'),
          onPressed: _answers[_question] == null
              ? null
              : () {
                  setState(() {
                    if (_question == count - 1) {
                      _complete = true;
                    } else {
                      _question++;
                    }
                  });
                  _top();
                },
          child: Text(_question == count - 1 ? 'Sonucumu gör' : 'Sonraki soru'),
        ),
        if (_question > 0)
          TextButton(onPressed: _back, child: const Text('Önceki soru')),
      ],
      const SizedBox(height: 12),
      TextButton(onPressed: _catalog, child: const Text('Testlere dön')),
    ];
  }

  List<Widget> _listing() {
    final colors = Theme.of(context).colorScheme;
    final query = quizSearchKey(_search.text.trim());
    final visible = [
      for (var i = 0; i < quizCatalog.length; i++)
        if (quizSearchKey('${quizCatalog[i].title} ${quizCatalog[i].summary}')
            .contains(query))
          i,
    ];
    return [
      Text(
        'Biraz hayal, biraz sen',
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: colors.onSurface,
        ),
      ),
      const SizedBox(height: 12),
      _notice(),
      const SizedBox(height: 20),
      TextField(
        controller: _search,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          labelText: 'Test ara',
          hintText: 'Başlık veya konu',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _search.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Aramayı temizle',
                  onPressed: () => setState(_search.clear),
                  icon: const Icon(Icons.clear),
                ),
          border: const OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 12),
      Semantics(
        liveRegion: true,
        child: Text(
          '${visible.length} test gösteriliyor',
          style: TextStyle(color: colors.onSurfaceVariant),
        ),
      ),
      const SizedBox(height: 20),
      if (visible.isEmpty) const Text('Aramana uygun test yok.'),
      LayoutBuilder(
        builder: (context, bounds) {
          final columns = bounds.maxWidth >= 1000
              ? 3
              : bounds.maxWidth >= 660
              ? 2
              : 1;
          final width = (bounds.maxWidth - 16 * (columns - 1)) / columns;
          return Wrap(
            spacing: 16,
            children: [
              for (final i in visible)
                SizedBox(width: width, child: _catalogCard(i)),
            ],
          );
        },
      ),
    ];
  }

  Widget _catalogCard(int index) {
    final colors = Theme.of(context).colorScheme;
    final quiz = quizCatalog[index];
    final count = quiz.content.questions.length;
    return Card(
      color: colors.surfaceContainerLow,
      margin: const EdgeInsets.only(bottom: 20),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LocalPhoto(slug: quiz.cover, height: 144),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  quiz.title,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  quiz.summary,
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  key: ValueKey('start-$index'),
                  onPressed: () => _start(index),
                  child: Text(
                    '$count soru · Başla',
                    semanticsLabel:
                        '${quiz.title}: $count soruluk testi başlat',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    appBar: AppBar(
      title: const Text('Eğlencelik testler'),
      leading: _quiz == null ? null : BackButton(onPressed: _back),
    ),
    body: SingleChildScrollView(
      controller: _scroll,
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: _quiz == null ? 1120 : 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _quiz == null ? _listing() : _play(),
          ),
        ),
      ),
    ),
  );
}
