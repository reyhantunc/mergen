import 'dart:math';

class HeadlineRound {
  HeadlineRound(String title, {Random? random})
    : words = title.trim().split(RegExp(r'\s+')) {
    if (words.length < 2 || title.trim().isEmpty) {
      throw ArgumentError('En az iki kelime gerekir.');
    }
    _order = List.generate(words.length, (i) => i)..shuffle(random ?? Random());
    if (_order.asMap().entries.every((e) => e.key == e.value)) {
      _order.add(_order.removeAt(0));
    }
  }
  final List<String> words;
  final List<int> selected = [];
  late final List<int> _order;
  List<int> get bank => _order.where((id) => !selected.contains(id)).toList();
  bool get solved =>
      selected.length == words.length &&
      List.generate(
        words.length,
        (i) => words[selected[i]] == words[i],
      ).every((x) => x);
  bool pick(int id) {
    if (id < 0 || id >= words.length || selected.contains(id) || solved) {
      return false;
    }
    selected.add(id);
    return true;
  }

  void removeAt(int position) {
    if (position >= 0 && position < selected.length) {
      selected.removeAt(position);
    }
  }

  void clear() {
    selected.clear();
  }

  bool check() {
    attempts++;
    return solved;
  }

  void hint() {
    if (solved) return;
    var prefix = 0;
    while (prefix < selected.length &&
        words[selected[prefix]] == words[prefix]) {
      prefix++;
    }
    if (prefix < selected.length) selected.removeRange(prefix, selected.length);
    final next = List.generate(
      words.length,
      (i) => i,
    ).firstWhere((id) => !selected.contains(id) && words[id] == words[prefix]);
    selected.add(next);
    hints++;
  }

  int attempts = 0, hints = 0;
}
