import 'theme/app_theme.dart';

import 'package:flutter/material.dart';

import 'article_detail.dart';
import 'article_translation.dart';
import 'recommendations/recommendations.dart';

import 'api.dart';
import 'home/home_shell.dart';
import 'home/mixed_home.dart';

import 'package:flutter_web_plugins/url_strategy.dart';

import 'mola/catalog.dart';
import 'mola/hub.dart';
import 'article_image.dart';
import 'discover/discovery_panel.dart';
import 'discover/recommendation_links.dart';
import 'discover/quizzes.dart';
import 'discover/astrology.dart';
import 'sports/super_lig.dart';
import 'sports/super_lig_api.dart';
import 'history/ataturk.dart';
import 'culture/daily_culture_panel.dart';
import 'corners/home_corner_layout.dart';

const ink = Color(0xFF0B1018);
const panel = Color(0xFF131B27);
const accent = Color(0xFF69E4BB);
const muted = Color(0xFF99A8BA);

void main() {
  usePathUrlStrategy();
  runApp(MergenApp());
}

class MergenApp extends StatelessWidget {
  MergenApp({
    super.key,
    NewsApi? api,
    SuperLigApi? sportsApi,
    this.initialRoute,
    this.loadThemePreferences,
  }) : api = api ?? NewsApi(),
       _providedSportsApi = sportsApi,
       initialMixed = false,
       loadHomePreferences = null,
       _legacyMixedHome = false;

  /// Reversible archive entry point for mixed-layout regression tests only.
  /// The real main() and normal constructor never load the old layout choice.
  @visibleForTesting
  MergenApp.legacyMixedHome({
    super.key,
    NewsApi? api,
    SuperLigApi? sportsApi,
    this.initialMixed = mixedHomeDefault,
    this.initialRoute,
    this.loadHomePreferences,
    this.loadThemePreferences,
  }) : api = api ?? NewsApi(),
       _providedSportsApi = sportsApi,
       _legacyMixedHome = true;
  final bool _legacyMixedHome;
  final NewsApi api;
  final bool initialMixed;
  final String? initialRoute;
  final HomePreferenceLoader? loadHomePreferences;
  final ThemePreferenceLoader? loadThemePreferences;
  Widget home({bool forceClassic = false, String? initialCategory}) =>
      HomeShell(
        classicOnly: !_legacyMixedHome,
        initialMixed: initialMixed,
        forceClassic: forceClassic,
        loadPreferences: loadHomePreferences,
        classicBuilder: (_) => NewsHome(
          api: api,
          sportsApi: sportsApi,
          initialCategory: initialCategory,
        ),
        mixedBuilder: (_) => MixedHome(api: api, sportsApi: sportsApi),
      );
  final SuperLigApi? _providedSportsApi;
  late final SuperLigApi sportsApi =
      _providedSportsApi ??
      SuperLigApi(client: api.client, baseUrl: api.baseUrl);
  @override
  Widget build(BuildContext context) => ThemePreferences(
    loadPreferences: loadThemePreferences,
    builder: (context, mode) => MaterialApp(
      title: 'Mergen • Haber radarı',
      debugShowCheckedModeBanner: false,
      theme: mergenTheme(Brightness.light),
      darkTheme: mergenTheme(Brightness.dark),
      themeMode: mode,
      home: home(),
      initialRoute: initialRoute,
      onGenerateRoute: (settings) {
        final uri = Uri.tryParse(settings.name ?? '');
        if (uri != null &&
            uri.pathSegments.length == 2 &&
            uri.pathSegments.first == 'haber') {
          final id = uri.pathSegments[1];
          final cached = settings.arguments;
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => cached is Article && cached.id == id
                ? cached.isEnglish && cached.translationStatus == 'pending'
                    ? ArticleDetailLoader(api: api, id: id, initialArticle: cached)
                    : ArticleDetailPage(article: cached)
                : ArticleDetailLoader(api: api, id: id),
          );
        }
        return null;
      },
      routes: {
        '/klasik': (_) => home(forceClassic: true),
        '/haberler': (_) => home(forceClassic: true),
        '/spor-haberleri': (_) =>
            home(forceClassic: true, initialCategory: 'spor'),
        '/teknoloji': (_) =>
            home(forceClassic: true, initialCategory: 'teknoloji'),
        '/siber-guvenlik': (_) =>
            home(forceClassic: true, initialCategory: 'siber-guvenlik'),
        '/mola': (_) => MolaHub(entries: molaCatalog(api)),
        '/testler': (_) => const QuizzesPage(),
        '/astroloji': (_) => const AstrologyPage(),
        '/super-lig': (_) => SuperLigPage(api: sportsApi),
        '/ataturk': (_) => const AtaturkPage(),
        '/diziler': (_) => const SeriesPage(),
        '/filmler': (_) => const FilmsPage(),
        '/kitaplar': (_) => const BooksPage(),
      },
    ),
  );
}

class NewsHome extends StatefulWidget {
  const NewsHome({
    super.key,
    required this.api,
    this.sportsApi,
    this.initialCategory,
  });
  final NewsApi api;
  final SuperLigApi? sportsApi;
  final String? initialCategory;
  @override
  State<NewsHome> createState() => _NewsHomeState();
}

class _NewsHomeState extends State<NewsHome> {
  late final SuperLigApi sportsApi =
      widget.sportsApi ??
      SuperLigApi(client: widget.api.client, baseUrl: widget.api.baseUrl);
  final search = TextEditingController();
  List<NewsCategory> categories = [];
  ArticlePage? result;
  String? category;
  String query = '';
  int page = 1;
  bool loading = true;
  Object? error;
  int generation = 0;

  @override
  void initState() {
    super.initState();
    category = widget.initialCategory;
    load();
  }

  Future<void> load() async {
    final request = ++generation;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final fetchedCategories = await widget.api.categories();
      final fetched = await widget.api.articles(
        page: page,
        category: category,
        q: query,
      );
      if (!mounted || request != generation) return;
      setState(() {
        categories = fetchedCategories;
        result = fetched;
        loading = false;
      });
    } catch (failure) {
      if (!mounted || request != generation) return;
      setState(() {
        error = failure;
        loading = false;
      });
    }
  }

  void selectCategory(String? slug) {
    category = slug;
    page = 1;
    load();
  }

  void submitSearch() {
    query = search.text.trim();
    page = 1;
    load();
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  Widget brand() => Row(
    children: [
      Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: MergenColors.of(context).accent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          Icons.radar_rounded,
          color: Theme.of(context).colorScheme.onPrimary,
          size: 27,
        ),
      ),
      SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'MERGEN',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
            Text(
              'HABER RADARI',
              style: TextStyle(
                color: MergenColors.of(context).muted,
                fontSize: 9,
                letterSpacing: 2.6,
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget categoryButton(String? slug, String name, IconData icon) => Padding(
    padding: EdgeInsets.only(bottom: 6),
    child: ListTile(
      dense: true,
      selected: category == slug,
      selectedColor: MergenColors.of(context).accent,
      selectedTileColor: MergenColors.of(context).accent.withValues(alpha: .09),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      leading: Icon(icon, size: 20),
      title: Text(name),
      trailing: category == slug ? Icon(Icons.chevron_right, size: 17) : null,
      onTap: () => selectCategory(slug),
    ),
  );

  IconData categoryIcon(String slug) => switch (slug) {
    'gundem' => Icons.public,
    'spor' => Icons.sports_soccer,
    'magazin' => Icons.auto_awesome_outlined,
    'teknoloji' => Icons.memory,
    'saglik' => Icons.favorite_border,
    'yazilim' => Icons.code,
    'siber-guvenlik' => Icons.shield_outlined,
    _ => Icons.article_outlined,
  };

  Widget sidebar() => Container(
    width: 254,
    decoration: BoxDecoration(
      border: Border(right: BorderSide(color: MergenColors.of(context).border)),
    ),
    child: Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          brand(),
          SizedBox(height: 48),
          Text(
            'KEŞFET',
            style: TextStyle(
              color: MergenColors.of(context).muted,
              fontSize: 10,
              letterSpacing: 2,
            ),
          ),
          SizedBox(height: 16),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                categoryButton(null, 'Tüm haberler', Icons.grid_view_rounded),
                ...categories.map(
                  (c) => categoryButton(c.slug, c.name, categoryIcon(c.slug)),
                ),
                Divider(height: 28),
                ListTile(
                  leading: Icon(Icons.sports_esports_outlined),
                  title: Text('Mola oyunları'),
                  onTap: () => Navigator.of(context).pushNamed('/mola'),
                ),
                ListTile(
                  leading: Icon(Icons.quiz_outlined),
                  title: Text('Eğlencelik testler'),
                  onTap: () => Navigator.of(context).pushNamed('/testler'),
                ),
                ListTile(
                  leading: Icon(Icons.nightlight_outlined),
                  title: Text('Burç yorumları'),
                  onTap: () => Navigator.of(context).pushNamed('/astroloji'),
                ),
                ListTile(
                  leading: Icon(Icons.sports_soccer),
                  title: Text('Süper Lig'),
                  onTap: () => Navigator.of(context).pushNamed('/super-lig'),
                ),
                ListTile(
                  leading: Icon(Icons.live_tv_outlined),
                  title: Text('Dizi önerileri'),
                  onTap: () => Navigator.of(context).pushNamed('/diziler'),
                ),
                ListTile(
                  leading: Icon(Icons.movie_outlined),
                  title: Text('Film önerileri'),
                  onTap: () => Navigator.of(context).pushNamed('/filmler'),
                ),
                ListTile(
                  leading: Icon(Icons.menu_book_outlined),
                  title: Text('Kitap köşesi'),
                  onTap: () => Navigator.of(context).pushNamed('/kitaplar'),
                ),
                ListTile(
                  leading: Icon(Icons.history_edu),
                  title: Text('Atatürk'),
                  onTap: () => Navigator.of(context).pushNamed('/ataturk'),
                ),
              ],
            ),
          ),
          Divider(),
          SizedBox(height: 16),
          Icon(
            Icons.hub_outlined,
            color: MergenColors.of(context).accent,
            size: 25,
          ),
          SizedBox(height: 10),
          Text(
            'Farklı kaynaklar.\nTek bir akış.',
            style: TextStyle(fontWeight: FontWeight.w600, height: 1.6),
          ),
          SizedBox(height: 10),
          Text(
            'Haberin özeti burada,\nayrıntısı kaynağında.',
            style: TextStyle(
              color: MergenColors.of(context).muted,
              fontSize: 12,
              height: 1.7,
            ),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 1050;
          return Row(
            children: [
              if (wide) sidebar(),
              Expanded(
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: wide ? 36 : 12,
                        vertical: 22,
                      ),
                      child: Row(
                        children: [
                          if (!wide) Expanded(child: brand()),
                          if (wide)
                            Text(
                              'Gürültünün ötesinde, haberin izinde.',
                              style: TextStyle(
                                color: MergenColors.of(context).muted,
                                fontSize: 13,
                              ),
                            ),
                          if (wide) Spacer(),
                          if (wide)
                            TextButton.icon(
                              onPressed: () =>
                                  Navigator.of(context).pushNamed('/mola'),
                              icon: Icon(Icons.sports_esports_outlined),
                              label: Text('Mola'),
                            )
                          else
                            IconButton(
                              tooltip: 'Mergen Mola',
                              onPressed: () =>
                                  Navigator.of(context).pushNamed('/mola'),
                              icon: Icon(Icons.sports_esports_outlined),
                            ),
                          IconButton.outlined(
                            tooltip: 'Yenile',
                            onPressed: loading ? null : load,
                            icon: Icon(Icons.refresh_rounded, size: 20),
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 1),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: 1440),
                            child: Padding(
                              padding: EdgeInsets.all(wide ? 36 : 18),
                              child: HomeCornerLayout(
                                corners: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    AtaturkCorner(),
                                    SizedBox(height: 20),
                                    DailyCulturePanel(),
                                    SizedBox(height: 20),
                                    SuperLigCorner(api: sportsApi),
                                  ],
                                ),
                                content: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.circle,
                                          size: 6,
                                          color: MergenColors.of(context)
                                              .accent,
                                        ),
                                        SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'GÜNCEL PERSPEKTİF',
                                            style: TextStyle(
                                              color: MergenColors.of(context)
                                                  .accent,
                                              fontSize: 10,
                                              letterSpacing: 2,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 12),
                                    Text(
                                      'Haber akışı',
                                      style: TextStyle(
                                        fontSize: 38,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -1.3,
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'Gündemi keşfet. İlgi alanını seç. Kaynağından oku.',
                                      style: TextStyle(
                                        color: MergenColors.of(context).muted,
                                        height: 1.6,
                                      ),
                                    ),
                                    SizedBox(height: 20),
                                    DiscoveryPanel(),
                                    const RecommendationLinks(),
                                    SizedBox(height: 20),
                                    TextField(
                                      controller: search,
                                      textInputAction: TextInputAction.search,
                                      onSubmitted: (_) => submitSearch(),
                                      decoration: InputDecoration(
                                        hintText: 'Haberlerde ara…',
                                        prefixIcon: Icon(
                                          Icons.search,
                                          color: MergenColors.of(context).muted,
                                        ),
                                        suffixIcon: IconButton(
                                          tooltip: 'Ara',
                                          icon: Icon(
                                            Icons.arrow_forward,
                                            color: MergenColors.of(context)
                                                .accent,
                                          ),
                                          onPressed: submitSearch,
                                        ),
                                      ),
                                    ),
                                    if (!wide) ...[
                                      SizedBox(height: 18),
                                      SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        child: Row(
                                          children: [
                                            ChoiceChip(
                                              label: Text('Tüm haberler'),
                                              selected: category == null,
                                              onSelected: (_) =>
                                                  selectCategory(null),
                                            ),
                                            ...categories.map(
                                              (c) => Padding(
                                                padding: EdgeInsets.only(
                                                  left: 8,
                                                ),
                                                child: ChoiceChip(
                                                  label: Text(c.name),
                                                  selected: category == c.slug,
                                                  onSelected: (_) =>
                                                      selectCategory(c.slug),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                    SizedBox(height: 30),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            'SON HABERLER',
                                            style: TextStyle(
                                              fontSize: 11,
                                              letterSpacing: 1.8,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        Flexible(
                                          child: Text(
                                            loading
                                                ? 'Yükleniyor'
                                                : error != null
                                                ? 'Bağlantı hatası'
                                                : '${result?.total ?? 0} haber',
                                            textAlign: TextAlign.end,
                                            style: TextStyle(
                                              color: MergenColors.of(context)
                                                  .muted,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 18),
                                    if (loading)
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 60,
                                        ),
                                        child: Center(
                                          child: Column(
                                            children: [
                                              CircularProgressIndicator(
                                                semanticsLabel:
                                                    'Haberler yükleniyor',
                                              ),
                                              SizedBox(height: 20),
                                              Text(
                                                'Haberler yükleniyor…',
                                                style: TextStyle(
                                                  color: MergenColors.of(
                                                    context,
                                                  ).muted,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    if (!loading && error != null)
                                      Container(
                                        width: double.infinity,
                                        padding: EdgeInsets.all(36),
                                        decoration: BoxDecoration(
                                          color: MergenColors.of(context).panel,
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        child: Column(
                                          children: [
                                            Icon(
                                              Icons.cloud_off_outlined,
                                              color: MergenColors.of(context)
                                                  .muted,
                                              size: 36,
                                            ),
                                            SizedBox(height: 16),
                                            Text(
                                              'Haberler yüklenemedi',
                                              style: TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            SizedBox(height: 8),
                                            Text(
                                              'Bağlantınızı kontrol edip yeniden deneyin.',
                                              style: TextStyle(
                                                color: MergenColors.of(context)
                                                    .muted,
                                              ),
                                            ),
                                            SizedBox(height: 20),
                                            FilledButton.icon(
                                              onPressed: load,
                                              icon: Icon(Icons.refresh),
                                              label: Text('Tekrar dene'),
                                            ),
                                          ],
                                        ),
                                      ),
                                    if (!loading &&
                                        error == null &&
                                        result?.items.isEmpty == true)
                                      Container(
                                        width: double.infinity,
                                        padding: EdgeInsets.all(40),
                                        decoration: BoxDecoration(
                                          color: MergenColors.of(context).panel,
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        child: Column(
                                          children: [
                                            Icon(
                                              Icons.travel_explore,
                                              color: MergenColors.of(context)
                                                  .accent,
                                              size: 40,
                                            ),
                                            SizedBox(height: 18),
                                            Text(
                                              'Henüz haber bulunamadı',
                                              style: TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            SizedBox(height: 10),
                                            Text(
                                              'Aramanızı veya kategorinizi değiştirin; yeni haberler için akışı yenileyin.',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                color: MergenColors.of(context)
                                                    .muted,
                                                height: 1.7,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    if (!loading &&
                                        error == null &&
                                        result != null)
                                      LayoutBuilder(
                                        builder: (context, space) {
                                          final columns = space.maxWidth >= 1050
                                              ? 3
                                              : space.maxWidth >= 650
                                              ? 2
                                              : 1;
                                          return Wrap(
                                            spacing: 18,
                                            runSpacing: 18,
                                            children: result!.items
                                                .map(
                                                  (a) => SizedBox(
                                                    width:
                                                        (space.maxWidth -
                                                            18 *
                                                                (columns - 1)) /
                                                        columns,
                                                    child: ArticleCard(
                                                      article: a,
                                                    ),
                                                  ),
                                                )
                                                .toList(),
                                          );
                                        },
                                      ),
                                    if (!loading &&
                                        error == null &&
                                        result != null &&
                                        result!.total > 0) ...[
                                      SizedBox(height: 28),
                                      Wrap(
                                        alignment: WrapAlignment.center,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        runSpacing: 10,
                                        children: [
                                          OutlinedButton(
                                            onPressed: result!.page > 1
                                                ? () {
                                                    page = result!.page - 1;
                                                    load();
                                                  }
                                                : null,
                                            child: Text('Önceki'),
                                          ),
                                          Padding(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 18,
                                            ),
                                            child: Text(
                                              'Sayfa ${result!.page} / ${(result!.total / result!.pageSize).ceil()}',
                                              style: TextStyle(
                                                color: MergenColors.of(context)
                                                    .muted,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                          OutlinedButton(
                                            onPressed:
                                                result!.page *
                                                        result!.pageSize <
                                                    result!.total
                                                ? () {
                                                    page = result!.page + 1;
                                                    load();
                                                  }
                                                : null,
                                            child: Text('Sonraki'),
                                          ),
                                        ],
                                      ),
                                    ],
                                    SizedBox(height: 32),
                                    Divider(),
                                    SizedBox(height: 16),
                                    Text(
                                      'MERGEN  /  Bilgiye açılan pencereniz',
                                      style: TextStyle(
                                        color: MergenColors.of(context).muted,
                                        fontSize: 11,
                                        letterSpacing: .5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

class ArticleCard extends StatelessWidget {
  const ArticleCard({super.key, required this.article});
  final Article article;
  Future<void> openSource(BuildContext context) =>
      openArticleSource(context, article.url);

  String dateLabel(DateTime value) {
    final date = value.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(date.day)}.${two(date.month)}.${date.year} • ${two(date.hour)}:${two(date.minute)}';
  }

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () =>
          Navigator.of(context)
              .pushNamed(articlePath(article.id), arguments: article),
      child: Container(
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: MergenColors.of(context).panel,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: MergenColors.of(context).border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (article.imageUrl != null)
              ArticleImage(
                key: ValueKey(
                  'article-image-${article.id}-${article.imageUrl}',
                ),
                article: article,
              ),
            Row(
              children: [
                Icon(
                  Icons.circle,
                  size: 5,
                  color: MergenColors.of(context).accent,
                ),
                SizedBox(width: 7),
                Expanded(
                  child: Text(
                    article.categoryName,
                    style: TextStyle(
                      color: MergenColors.of(context).accent,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  Icons.north_east,
                  size: 17,
                  color: MergenColors.of(context).muted,
                ),
              ],
            ),
            SizedBox(height: 22),
            if (article.isEnglish)
              ArticleBilingualPreview(
                article: article,
                showSummary: true,
                maxTitleLines: null,
                maxSummaryLines: 5,
                titleStyle: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  height: 1.4,
                ),
              )
            else ...[
              Text(
                article.title,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                article.summary,
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: MergenColors.of(context).muted,
                  fontSize: 13,
                  height: 1.8,
                ),
              ),
            ],
            if (article.cveId != null) ...[
              SizedBox(height: 18),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: MergenColors.of(context).warningSurface,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  article.cveId!,
                  style: TextStyle(
                    color: MergenColors.of(context).warning,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
            SizedBox(height: 24),
            Divider(),
            SizedBox(height: 12),
            Text(
              article.sourceName,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 5),
            Text(
              dateLabel(article.publishedAt),
              style: TextStyle(
                color: MergenColors.of(context).muted,
                fontSize: 10,
              ),
            ),
            SizedBox(height: 16),
            TextButton.icon(
              onPressed: () => openSource(context),
              icon: Icon(Icons.open_in_new, size: 15),
              label: Text('Kaynağa git'),
            ),
          ],
        ),
      ),
    ),
  );
}
