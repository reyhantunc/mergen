import '../theme/app_theme.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api.dart';
import '../article_detail.dart';
import '../article_translation.dart';
import '../discover/artwork.dart';
import '../discover/recommendation_links.dart';
import '../history/ataturk.dart';
import '../culture/daily_culture_panel.dart';
import '../mola/catalog.dart';
import '../sports/super_lig_api.dart';

class MixedHome extends StatefulWidget {
  const MixedHome({super.key, required this.api, required this.sportsApi});
  final NewsApi api;
  final SuperLigApi sportsApi;
  @override
  State<MixedHome> createState() => _MixedHomeState();
}

class _MixedHomeState extends State<MixedHome> {
  late Future<ArticlePage> news = widget.api.articles(
    pageSize: 3,
    category: 'gundem',
  );
  late Future<ArticlePage> sportStories = widget.api.articles(
    pageSize: 3,
    category: 'spor',
  );
  late Future<SuperLigSnapshot> sports = widget.sportsApi.fetch();
  void route(String name) => Navigator.of(context).pushNamed(name);
  String stamp(DateTime d) {
    final v = d.toUtc().add(const Duration(hours: 3));
    return '${v.day}.${v.month}.${v.year} ${v.hour.toString().padLeft(2, '0')}:${v.minute.toString().padLeft(2, '0')} TSİ';
  }

  Widget note(String text) => Text(
    text,
    style: TextStyle(
      fontSize: 11,
      color: MergenColors.of(context).muted,
      height: 1.4,
    ),
  );
  Widget retry(String label, VoidCallback action) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      note(label),
      TextButton.icon(
        onPressed: action,
        icon: const Icon(Icons.refresh, size: 18),
        label: const Text('Yeniden dene'),
      ),
    ],
  );
  Widget link(
    String title,
    String subtitle,
    VoidCallback action, {
    IconData? icon,
  }) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: icon == null ? null : Icon(icon, size: 22),
    title: Text(
      title,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
    ),
    subtitle: Text(
      subtitle,
      style: TextStyle(fontSize: 11, color: MergenColors.of(context).muted),
    ),
    onTap: action,
  );
  void reloadNews(bool sporting) => setState(() {
    if (sporting) {
      sportStories = widget.api.articles(pageSize: 3, category: 'spor');
    } else {
      news = widget.api.articles(pageSize: 3, category: 'gundem');
    }
  });

  Widget newsPanel({bool sporting = false}) => FutureBuilder<ArticlePage>(
    future: sporting ? sportStories : news,
    builder: (c, state) {
      if (state.connectionState != ConnectionState.done) {
        return Text(
          sporting ? 'Spor haberleri yükleniyor…' : 'Haberler yükleniyor…',
        );
      }
      if (state.hasError) {
        return retry(
          sporting
              ? 'Spor haberlerine ulaşılamadı.'
              : 'Haber kaynağına ulaşılamadı.',
          () => reloadNews(sporting),
        );
      }
      final articles = state.data!.items
          .where((a) => !sporting || a.categorySlug == 'spor')
          .take(3);
      if (articles.isEmpty) {
        return retry(
          sporting ? 'Henüz spor haberi yok.' : 'Henüz haber yok.',
          () => reloadNews(sporting),
        );
      }
      return Column(
        children: [
          for (final article in articles)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: InkWell(
                onTap: () =>
                    Navigator.of(context)
                        .pushNamed(articlePath(article.id), arguments: article),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (article.imageUrl != null)
                      Image.network(
                        article.imageUrl!,
                        key: ValueKey('compact-image-${article.id}'),
                        semanticLabel: '${article.sourceName} kaynak görseli',
                        fit: BoxFit.cover,
                        webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        frameBuilder: (context, child, frame, sync) => Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: SizedBox(
                            width: 58,
                            height: 46,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: child,
                            ),
                          ),
                        ),
                      ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ArticleTranslationTitle(
                            article: article,
                            maxLines: 3,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 5),
                          note(
                            '${article.sourceName} · ${stamp(article.publishedAt)}',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
  Widget sportsPanel() => FutureBuilder<SuperLigSnapshot>(
    future: sports,
    builder: (c, state) {
      if (state.connectionState != ConnectionState.done) {
        return const Text('Spor verisi yükleniyor…');
      }
      if (state.hasError) {
        return retry(
          'TFF verisine ulaşılamadı. Örnek skor gösterilmez.',
          () => setState(() {
            sports = widget.sportsApi.fetch(force: true);
          }),
        );
      }
      final data = state.data!;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${data.season} · ${data.roundLabel}',
            style: const TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 10),
          if (data.standings.isEmpty && data.matches.isEmpty)
            retry(
              'Henüz lig verisi yok.',
              () => setState(() {
                sports = widget.sportsApi.fetch(force: true);
              }),
            ),
          for (final team in data.standings.take(3))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${team.position}. ',
                    style: TextStyle(color: MergenColors.of(context).accent),
                  ),
                  Expanded(
                    child: Text(
                      team.team,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  Text(
                    '${team.points} p',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          if (data.matches.isNotEmpty) ...[
            const Divider(height: 24),
            Text(
              '${data.matches.first.homeTeam} — ${data.matches.first.awayTeam}',
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 5),
            note(
              data.matches.first.status == 'scoreAvailable'
                  ? '${data.matches.first.homeScore} : ${data.matches.first.awayScore}'
                  : data.matches.first.date == null
                  ? 'Saat bekleniyor · Skor yayımlanmadı'
                  : '${stamp(data.matches.first.date!)} · Skor yayımlanmadı',
            ),
          ],
          const SizedBox(height: 12),
          note(
            data.stale
                ? 'Önbellek · Güncel olmayabilir'
                : 'Kaynak verisi · Anlık skor garantisi yok',
          ),
          note('Güncelleme: ${stamp(data.fetchedAt)}'),
          TextButton(
            onPressed: () =>
                launchUrl(data.sourceUrl, mode: LaunchMode.externalApplication),
            child: Text('Kaynak: ${data.sourceName}'),
          ),
        ],
      );
    },
  );
  Widget panel(
    String title,
    String caption,
    String path,
    Widget content, {
    bool top = false,
  }) => Container(
    key: ValueKey('${top ? 'top' : 'panel'}-$title'),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: MergenColors.of(context).panel,
      border: Border.all(color: MergenColors.of(context).border),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Material(
      type: MaterialType.transparency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: () => route(path),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: top ? 22 : 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const Icon(Icons.north_east, size: 18),
                    ],
                  ),
                ),
              ),
              note(caption),
              const Divider(height: 24),
              if (!top && (title == 'Oyun' || title == 'Test')) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LocalPhoto(
                    slug: title == 'Oyun' ? 'games' : 'quizzes',
                    height: 80,
                    description: '$title keşif kapağı · Temsili fotoğraf',
                  ),
                ),
                const SizedBox(height: 8),
              ],
              content,
              const SizedBox(height: 12),
            ],
          ),
          OutlinedButton(
            key: ValueKey('${top ? 'top' : 'panel'}-cta-$title'),
            onPressed: () => route(path),
            child: Text(switch (title) {
              'Haber' => 'Tüm haberler',
              'Spor' => 'Tüm spor haberleri',
              'Süper Lig' => 'Süper Lig’e git',
              'Oyun' => 'Tüm oyunlar',
              _ => 'Tüm testler',
            }),
          ),
        ],
      ),
    ),
  );
  Widget gameLinks({bool featured = false}) => Column(
    children: [
      for (final game
          in molaCatalog(widget.api)
              .where(
                (game) => featured
                    ? game.id == 'kelime'
                    : game.id != 'kelime' && game.id != 'manset',
              )
              .take(featured ? 1 : 3))
        link(
          game.title,
          game.description,
          () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (c) => Scaffold(
                appBar: AppBar(title: Text(game.title)),
                body: game.builder(c),
              ),
            ),
          ),
          icon: game.icon,
        ),
    ],
  );

  Widget panelRows(List<Widget> panels, int columns) => Column(
    children: [
      for (var start = 0; start < panels.length; start += columns) ...[
        if (start != 0) const SizedBox(height: 16),
        if (columns == 1)
          panels[start]
        else
          _EqualHeightRow(children: panels.skip(start).take(columns).toList()),
      ],
    ],
  );

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: const PageStorageKey('mixed-home-scroll'),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Gündemi yakala. Molanı seç.',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          note('Haber, sahadan notlar ve reklamsız küçük keşifler.'),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, box) {
              final scale = MediaQuery.textScalerOf(context).scale(1);
              final columns = box.maxWidth >= 1280 && scale <= 1.4
                  ? 4
                  : box.maxWidth >= 640 && scale <= 1.6
                  ? 2
                  : 1;
              final topColumns = box.maxWidth >= 1100 && scale <= 1.4
                  ? 3
                  : columns.clamp(1, 2);
              final topPanels = [
                panel(
                  'Süper Lig',
                  'Puan tablosu ve sahadan · TFF',
                  '/super-lig',
                  sportsPanel(),
                  top: true,
                ),
                panel(
                  'Oyun',
                  'Öne çıkan oyun · Günün kelimesini bul',
                  '/mola',
                  gameLinks(featured: true),
                  top: true,
                ),
                Container(
                  key: const ValueKey('top-Atatürk'),
                  child: const AtaturkCorner(),
                ),
              ];
              final panels = [
                panel(
                  'Haber',
                  'Gündemden üç başlık · Özgün kaynaklarıyla',
                  '/haberler',
                  newsPanel(),
                ),
                panel(
                  'Spor',
                  'Spor kaynaklarından üç başlık',
                  '/spor-haberleri',
                  newsPanel(sporting: true),
                ),
                panel(
                  'Oyun',
                  'Diğer oyunlar · Farklı bir mola seç',
                  '/mola',
                  gameLinks(),
                ),
                panel(
                  'Test',
                  'Eğlence amaçlı küçük senaryolar',
                  '/testler',
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      link(
                        'Mola karakterin',
                        'Molana hangi hayal eşlik ediyor?',
                        () => route('/testler'),
                        icon: Icons.local_cafe_outlined,
                      ),
                      link(
                        'Hayali hafta sonun',
                        'İki günlük kaçamağını tasarla.',
                        () => route('/testler'),
                        icon: Icons.landscape_outlined,
                      ),
                      const SizedBox(height: 12),
                      note(
                        'Yalnızca eğlence amaçlıdır; bilimsel kişilik ölçümü değildir.',
                      ),
                    ],
                  ),
                ),
              ];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  panelRows(topPanels, topColumns),
                  const SizedBox(height: 24),
                  const DailyCulturePanel(),
                  const SizedBox(height: 24),
                  panelRows(panels, columns),
                  const RecommendationLinks(),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => route('/astroloji'),
              icon: const Icon(Icons.nightlight_outlined, size: 16),
              label: const Text('Burç yorumları · Yalnızca eğlence amaçlı'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Measures real layouts, not intrinsics (HTML images/LayoutBuilder do not
/// support intrinsics). Re-measures when async children change, then stretches
/// each card to the tallest sibling; content remains on the outer page scroll.
class _EqualHeightRow extends MultiChildRenderObjectWidget {
  const _EqualHeightRow({required super.children});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _EqualHeightRenderRow();
}

class _PanelParentData extends ContainerBoxParentData<RenderBox> {}

class _EqualHeightRenderRow extends RenderBox
    with
        ContainerRenderObjectMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        >,
        RenderBoxContainerDefaultsMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        > {
  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! ContainerBoxParentData<RenderBox>) {
      child.parentData = _PanelParentData();
    }
  }

  @override
  void performLayout() {
    const gap = 16.0;
    final width = (constraints.maxWidth - gap * (childCount - 1)) / childCount;
    var height = 0.0;
    var child = firstChild;
    while (child != null) {
      child.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
      height = math.max(height, child.size.height);
      child = childAfter(child);
    }
    var x = 0.0;
    child = firstChild;
    while (child != null) {
      child.layout(
        BoxConstraints(minWidth: width, maxWidth: width, minHeight: height),
        parentUsesSize: true,
      );
      (child.parentData! as ContainerBoxParentData<RenderBox>).offset = Offset(
        x,
        0,
      );
      x += width + gap;
      child = childAfter(child);
    }
    size = constraints.constrain(Size(constraints.maxWidth, height));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
