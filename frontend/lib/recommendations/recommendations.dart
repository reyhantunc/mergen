import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';
import 'catalog.dart';
import 'source_links.dart';

export 'catalog.dart';
export 'source_links.dart';

typedef RecommendationSourceLauncher = Future<bool> Function(Uri uri);

enum RecommendationKind {
  series('Dizi Önerileri', '/diziler', Icons.live_tv_outlined),
  films('Film Önerileri', '/filmler', Icons.movie_outlined),
  books('Kitap Köşesi', '/kitaplar', Icons.menu_book_outlined);

  const RecommendationKind(this.title, this.route, this.icon);
  final String title, route;
  final IconData icon;
  List<Recommendation> get entries => switch (this) {
    series => seriesRecommendations,
    films => filmRecommendations,
    books => bookRecommendations,
  };
}

/// Standalone routed pages; inherit the application's current light/dark theme.
class SeriesPage extends StatelessWidget {
  const SeriesPage({super.key, this.sourceLauncher});
  final RecommendationSourceLauncher? sourceLauncher;
  @override
  Widget build(BuildContext context) => _RecommendationPage(
    kind: RecommendationKind.series,
    sourceLauncher: sourceLauncher,
  );
}

class FilmsPage extends StatelessWidget {
  const FilmsPage({super.key, this.sourceLauncher});
  final RecommendationSourceLauncher? sourceLauncher;
  @override
  Widget build(BuildContext context) => _RecommendationPage(
    kind: RecommendationKind.films,
    sourceLauncher: sourceLauncher,
  );
}

class BooksPage extends StatelessWidget {
  const BooksPage({super.key, this.sourceLauncher});
  final RecommendationSourceLauncher? sourceLauncher;
  @override
  Widget build(BuildContext context) => _RecommendationPage(
    kind: RecommendationKind.books,
    sourceLauncher: sourceLauncher,
  );
}

class _RecommendationPage extends StatefulWidget {
  const _RecommendationPage({required this.kind, this.sourceLauncher});
  final RecommendationKind kind;
  final RecommendationSourceLauncher? sourceLauncher;
  @override
  State<_RecommendationPage> createState() => _RecommendationPageState();
}

class _RecommendationPageState extends State<_RecommendationPage> {
  final search = TextEditingController();
  String? genre;
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void reset() => setState(() {
    genre = null;
    search.clear();
  });

  Future<void> openSource(Recommendation entry) async {
    final uri = safeRecommendationSource(entry.sourceUrl);
    var opened = false;
    if (uri != null) {
      try {
        opened =
            await (widget.sourceLauncher?.call(uri) ??
                launchUrl(
                  uri,
                  mode: LaunchMode.externalApplication,
                  webOnlyWindowName: '_blank',
                ));
      } catch (_) {
        /* An unavailable browser/plugin is a recoverable state. */
      }
    }
    if (!mounted || opened) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Kaynak açılamadı. Lütfen daha sonra yeniden deneyin.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kind = widget.kind;
    final p = MergenColors.of(context);
    final entries = kind.entries;
    final results = filterRecommendations(
      entries,
      genre: genre,
      query: search.text,
    );
    final groups = <String, List<Recommendation>>{};
    for (final entry in results) {
      final group =
          genre ??
          entry.genres.firstWhere(
            (g) => g != 'Klasikler',
            orElse: () => entry.genres.first,
          );
      groups.putIfAbsent(group, () => []).add(entry);
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'MERGEN',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: 'Ana sayfa',
            icon: const Icon(Icons.home_outlined),
            onPressed: () =>
                Navigator.of(context)
                    .pushNamedAndRemoveUntil('/', (route) => false),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          key: PageStorageKey('recommendations-${kind.name}'),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(kind.icon, size: 34, color: p.accent),
                  const SizedBox(height: 10),
                  Semantics(
                    header: true,
                    child: Text(
                      kind.title,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: p.text,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    kind == RecommendationKind.books
                        ? 'Bir sonraki okumanız için türlere ayrılmış bir başlangıç rafı.'
                        : 'Bir sonraki hikâyenizi türüne ve merak ettiğiniz temalara göre seçin.',
                    style: TextStyle(fontSize: 16, color: p.muted),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final other in RecommendationKind.values.where(
                        (k) => k != kind,
                      ))
                        OutlinedButton.icon(
                          onPressed: () =>
                              Navigator.of(context).pushNamed(other.route),
                          icon: Icon(other.icon, size: 18),
                          label: Text(other.title),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: p.toolbar,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: p.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Mergen seçkisi · ${entries.length} ${kind == RecommendationKind.books
                              ? 'kitap'
                              : kind == RecommendationKind.films
                              ? 'film'
                              : 'dizi'}',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: p.accent,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Editoryal önerilerdir; kişisel zevke göre değişir. Canlı yapay zekâ, puan veya popülerlik sıralaması değildir. Tür ve tema etiketleri editoryal değerlendirmedir.',
                        ),
                        const SizedBox(height: 6),
                        Text(
                          kind == RecommendationKind.books
                              ? 'Bu ilk raf dünya klasikleri ağırlıklıdır. Türkçe adlar bir çeviri baskısı belirtmez. Kütüphane bağlantıları İngilizce kayıtlara gider; tam metin burada sunulmaz.'
                              : 'Kaynaklar eser bilgisini doğrulamak içindir; Türkiye’de güncel izleme platformu veya erişilebilirlik garantisi verilmez.',
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Eser bilgileri 8 Aralık 2026 tarihinde kontrol edildi. İçerik notları kapsamlı bir yaş derecelendirmesi değildir.',
                          style: TextStyle(color: p.muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: search,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: kind == RecommendationKind.books
                          ? 'Kitap, yazar veya tema ara'
                          : 'Eser veya tema ara',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: search.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Aramayı temizle',
                              onPressed: () => setState(search.clear),
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Semantics(
                    header: true,
                    child: Text(
                      'Türlere göz at',
                      style: TextStyle(
                        color: p.text,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        key: const ValueKey('genre-all'),
                        label: const Text('Tümü'),
                        selected: genre == null,
                        onSelected: (_) => setState(() => genre = null),
                      ),
                      for (final g in recommendationGenres(entries))
                        ChoiceChip(
                          key: ValueKey('genre-$g'),
                          label: Text(g),
                          selected: genre == g,
                          onSelected: (_) =>
                              setState(() => genre = genre == g ? null : g),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      '${results.length} / ${entries.length} öneri',
                      style: TextStyle(color: p.muted),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (genre == null && search.text.trim().isEmpty)
                    Text(
                      'Eserler ana türüne göre bir kez listelenir. Tür düğmeleri, birden fazla türe giren eserleri de bulur.',
                      style: TextStyle(color: p.muted, fontSize: 12),
                    ),
                  if (results.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Bu arama ve tür için öneri bulunamadı.'),
                          const SizedBox(height: 8),
                          OutlinedButton(
                            onPressed: reset,
                            child: const Text('Tüm önerileri göster'),
                          ),
                        ],
                      ),
                    ),
                  for (final group in groups.entries) ...[
                    const SizedBox(height: 24),
                    Semantics(
                      header: true,
                      child: Text(
                        '${group.key} · ${group.value.length}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: p.accent,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns =
                            constraints.maxWidth >= 850 &&
                                MediaQuery.textScalerOf(context).scale(16) <= 20
                            ? 2
                            : 1;
                        final width =
                            (constraints.maxWidth - (columns - 1) * 14) /
                            columns;
                        return Wrap(
                          spacing: 14,
                          runSpacing: 14,
                          children: [
                            for (final entry in group.value)
                              SizedBox(
                                width: width,
                                child: _RecommendationCard(
                                  entry: entry,
                                  onSource: () => openSource(entry),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({required this.entry, required this.onSource});
  final Recommendation entry;
  final VoidCallback onSource;
  @override
  Widget build(BuildContext context) {
    final p = MergenColors.of(context);
    return Material(
      key: ValueKey('entry-${entry.id}'),
      color: p.panel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: p.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                entry.title,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: p.text,
                ),
              ),
            ),
            if (entry.author.isNotEmpty) ...[
              const SizedBox(height: 5),
              Text(
                entry.author,
                style: TextStyle(color: p.accent, fontWeight: FontWeight.w700),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              entry.genres.join(' · '),
              style: TextStyle(color: p.muted, fontSize: 12),
            ),
            const SizedBox(height: 12),
            Text(entry.recommendation, style: const TextStyle(height: 1.5)),
            const SizedBox(height: 8),
            ExpansionTile(
              key: PageStorageKey('notes-${entry.id}'),
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: 12),
              title: Text(
                'Temalar ve içerik notu',
                key: ValueKey('details-${entry.id}'),
                style: const TextStyle(fontSize: 14),
              ),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Temalar: ${entry.themes}'),
                      const SizedBox(height: 8),
                      Text(
                        entry.consideration,
                        style: TextStyle(color: p.muted, height: 1.5),
                      ),
                      if (entry.author.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Kaynak kaydındaki ad: ${entry.originalTitle}',
                          style: TextStyle(color: p.muted),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            Semantics(
              link: true,
              child: TextButton(
                key: ValueKey('source-${entry.id}'),
                onPressed: onSource,
                child: Text(
                  'Kaynak: ${entry.sourceName}\nYeni sekmede açılır ↗',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
