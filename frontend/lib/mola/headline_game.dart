import 'dart:math';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api.dart';
import 'headline_round.dart';

class HeadlineGame extends StatefulWidget {
  const HeadlineGame({
    super.key,
    this.api,
    this.roundDuration = const Duration(seconds: 90),
  });
  final NewsApi? api;
  final Duration roundDuration;
  @override
  State<HeadlineGame> createState() => _HeadlineGameState();
}

class _HeadlineGameState extends State<HeadlineGame>
    with WidgetsBindingObserver {
  late final NewsApi api;
  List<Article> articles = [];
  int current = 0;
  HeadlineRound? round;
  bool loading = true,
      won = false,
      timed = false,
      expired = false,
      paused = false;
  Timer? timer;
  int remaining = 90;
  String? error, feedback;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    api = widget.api ?? NewsApi();
    load();
  }

  void startClock() {
    timer?.cancel();
    if (!timed || round == null || won || expired || paused) return;
    timer = Timer.periodic(const Duration(seconds: 1), (tick) {
      if (!mounted) {
        tick.cancel();
        return;
      }
      setState(() {
        remaining--;
        if (remaining <= 0) {
          remaining = 0;
          expired = true;
          feedback = 'Süre doldu. Yeni bir tur başlatabilirsin.';
          tick.cancel();
        }
      });
    });
  }

  void resetClock() {
    timer?.cancel();
    remaining = max(1, widget.roundDuration.inSeconds);
    expired = false;
    paused = false;
    startClock();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed &&
        timed &&
        !won &&
        !expired &&
        round != null) {
      timer?.cancel();
      if (mounted) setState(() => paused = true);
    }
  }

  Future<void> load() async {
    timer?.cancel();
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final page = await api.articles(category: 'teknoloji', pageSize: 100);
      final candidates = page.items.where((a) {
        final count = a.title.trim().split(RegExp(r'\s+')).length;
        return count >= 4 && count <= 14;
      }).toList()..shuffle(Random());
      if (!mounted) return;
      setState(() {
        articles = candidates;
        current = 0;
        loading = false;
        won = false;
        feedback = null;
        round = articles.isEmpty ? null : HeadlineRound(articles.first.title);
        resetClock();
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'Manşetler alınamadı. Bağlantıyı kontrol edip tekrar dene.';
        });
      }
    }
  }

  void next() {
    if (articles.length < 2) {
      load();
      return;
    }
    setState(() {
      current = (current + 1) % articles.length;
      round = HeadlineRound(articles[current].title);
      won = false;
      feedback = null;
      resetClock();
    });
  }

  Future<void> openSource() async {
    final url = articles[current].url;
    var opened = false;
    if ((url.scheme == 'http' || url.scheme == 'https') &&
        url.host.isNotEmpty &&
        url.userInfo.isEmpty) {
      try {
        opened = await launchUrl(url, webOnlyWindowName: '_blank');
      } catch (_) {
        opened = false;
      }
    }
    if (!opened && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Kaynak açılamadı.')));
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    if (widget.api == null) api.client.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = round;
    final locked = won || expired || paused;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Manşet Yapbozu',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                'Gerçek teknoloji haberinin kelimelerini doğru sıraya yerleştir. Kelimeye tıklayarak ekle; seçtiğin kelimeye tekrar tıklayarak geri al.',
              ),
              const SizedBox(height: 20),
              if (loading)
                const Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: 'Manşetler yükleniyor',
                  ),
                ),
              if (error != null) ...[
                Text(error!),
                const SizedBox(height: 12),
                FilledButton(onPressed: load, child: const Text('Tekrar dene')),
              ],
              if (!loading && error == null && r == null) ...[
                const Text(
                  'Bu tur için uygun uzunlukta manşet bulunamadı. Örnek haber uydurulmaz.',
                ),
                TextButton(onPressed: load, child: const Text('Yenile')),
              ],
              if (!loading && error == null && r != null) ...[
                Text('Kaynak: ${articles[current].sourceName}'),
                SwitchListTile(
                  key: const ValueKey('headline-timed'),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Süreli mod'),
                  subtitle: Text(
                    timed
                        ? 'Kalan süre: $remaining saniye'
                        : 'Süresiz, rahatça çöz',
                  ),
                  value: timed,
                  onChanged: (value) => setState(() {
                    timed = value;
                    won = false;
                    feedback = null;
                    r.clear();
                    resetClock();
                  }),
                ),
                if (paused)
                  OutlinedButton(
                    onPressed: () => setState(() {
                      paused = false;
                      startClock();
                    }),
                    child: const Text('Oyun duraklatıldı · Devam et'),
                  ),
                if (expired)
                  OutlinedButton(
                    onPressed: () => setState(() {
                      round = HeadlineRound(articles[current].title);
                      won = false;
                      feedback = null;
                      resetClock();
                    }),
                    child: const Text('Yeni tur'),
                  ),
                const SizedBox(height: 16),
                Text('Deneme: ${r.attempts} • İpucu: ${r.hints}'),
                const SizedBox(height: 16),
                const Text(
                  'Senin manşetin',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: r.selected.isEmpty
                      ? const Text('Kelimeleri aşağıdan seç…')
                      : Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: List.generate(
                            r.selected.length,
                            (position) => ActionChip(
                              label: Text(r.words[r.selected[position]]),
                              onPressed: locked
                                  ? null
                                  : () => setState(() {
                                      r.removeAt(position);
                                      feedback = null;
                                    }),
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: 20),
                const Text('Kelime havuzu'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: r.bank
                      .map(
                        (id) => OutlinedButton(
                          key: ValueKey('headline-bank-$id'),
                          onPressed: locked
                              ? null
                              : () => setState(() {
                                  r.pick(id);
                                  feedback = null;
                                }),
                          child: Text(r.words[id]),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton(
                      onPressed: locked || r.selected.length != r.words.length
                          ? null
                          : () => setState(() {
                              won = r.check();
                              if (won) timer?.cancel();
                              feedback = won ? 'Manşet tamamlandı!' : 'Sıralama henüz doğru değil. Kelimeleri değiştirebilir veya ipucu alabilirsin.';
                            }),
                      child: const Text('Kontrol et'),
                    ),
                    OutlinedButton(
                      onPressed: locked
                          ? null
                          : () => setState(() {
                              r.hint();
                              feedback = 'Sıradaki doğru kelime yerleştirildi.';
                            }),
                      child: const Text('İpucu'),
                    ),
                    TextButton(
                      onPressed: locked
                          ? null
                          : () => setState(() {
                              r.clear();
                              feedback = null;
                            }),
                      child: const Text('Temizle'),
                    ),
                  ],
                ),
                if (feedback != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      feedback!,
                      style: TextStyle(
                        color: won
                            ? Theme.of(context).colorScheme.primary
                            : null,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                if (won) ...[
                  Text(
                    articles[current].title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: openSource,
                        icon: const Icon(Icons.open_in_new),
                        label: const Text('Haberi oku'),
                      ),
                      OutlinedButton(
                        onPressed: next,
                        child: const Text('Yeni manşet'),
                      ),
                    ],
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
