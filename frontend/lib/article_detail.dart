import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'api.dart';
import 'article_image.dart';
import 'article_translation.dart';

String articlePath(String id) => '/haber/${Uri.encodeComponent(id)}';

Future<void> openArticleSource(BuildContext context, Uri url) async {
  var opened = false;
  if ((url.scheme == 'https' || url.scheme == 'http') &&
      url.hasAuthority &&
      url.host.isNotEmpty &&
      url.userInfo.isEmpty &&
      !RegExp(r'[\\\x00-\x1f\x7f]').hasMatch(url.toString())) {
    try {
      opened = await launchUrl(url, webOnlyWindowName: '_blank');
    } catch (_) {
      opened = false;
    }
  }
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Kaynak açılamadı. Tarayıcı izinlerinizi kontrol edin.'),
      ),
    );
  }
}

String articleDate(DateTime value) {
  final d = value.toUtc().add(const Duration(hours: 3));
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}.${two(d.month)}.${d.year} • ${two(d.hour)}:${two(d.minute)} TSİ';
}

class ArticleDetailLoader extends StatefulWidget {
  const ArticleDetailLoader({
    super.key,
    required this.api,
    required this.id,
    this.initialArticle,
  });
  final NewsApi api;
  final String id;
  final Article? initialArticle;
  @override
  State<ArticleDetailLoader> createState() => _ArticleDetailLoaderState();
}

class _ArticleDetailLoaderState extends State<ArticleDetailLoader> {
  Timer? _refresh;
  int _refreshes = 0;
  late Article? _current = widget.initialArticle;
  late Future<Article?> article;

  @override
  void initState() {
    super.initState();
    article = _current == null ? _fetch() : Future.value(_current);
    if (_current != null) _scheduleRefresh();
  }

  void _scheduleRefresh() {
    if (_refreshes < 12 &&
        _current?.isEnglish == true &&
        _current?.translationStatus == 'pending') {
      _refresh = Timer(const Duration(seconds: 5), () {
        _refreshes++;
        setState(() {
          article = _fetch();
        });
      });
    }
  }

  Future<Article?> _fetch() async {
    try {
      final updated = await widget.api.article(widget.id);
      if (updated != null) {
        _current = updated;
        if (mounted) _scheduleRefresh();
      }
      return _current;
    } catch (_) {
      // A refresh failure must not replace the readable source with an error.
      // Initial failures still use the normal loading/error/retry screen.
      if (_current == null) rethrow;
      return _current;
    }
  }

  @override
  void dispose() {
    _refresh?.cancel();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) => FutureBuilder<Article?>(
    future: article,
    builder: (context, state) {
      if (_current != null) {
        return ArticleDetailPage(article: _current!);
      }
      return Scaffold(
        appBar: AppBar(title: const Text('Haber özeti')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (state.connectionState != ConnectionState.done) ...[
                  const CircularProgressIndicator(
                    semanticsLabel: 'Haber yükleniyor',
                  ),
                  const SizedBox(height: 16),
                  const Text('Haber yükleniyor…'),
                ] else ...[
                  Text(
                    state.hasError ? 'Haber yüklenemedi.' : 'Haber bulunamadı.',
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Bağlantınızı kontrol edin veya haber akışına dönün.',
                    textAlign: TextAlign.center,
                  ),
                  TextButton(
                    onPressed: () => setState(() {
                      article = _fetch();
                    }),
                    child: const Text('Tekrar dene'),
                  ),
                  TextButton(
                    onPressed: () =>
                        Navigator.of(context).pushReplacementNamed('/haberler'),
                    child: const Text('Haber akışına dön'),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}

class ArticleDetailPage extends StatelessWidget {
  const ArticleDetailPage({super.key, required this.article});
  final Article article;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: IconButton(
        tooltip: 'Geri',
        icon: const Icon(Icons.arrow_back),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: const Text('Haber özeti'),
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: article.isEnglish ? 1200 : 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!article.isEnglish) Text(
                article.title,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              Text(article.sourceName),
              Text(
                '${article.categoryName} · ${articleDate(article.publishedAt)}',
              ),
              const SizedBox(height: 20),
              if (article.imageUrl != null) ArticleImage(article: article),
              if (article.isEnglish)
                ArticleBilingualPreview(article: article, showSummary: true,
                  compact: false, maxTitleLines: null, maxSummaryLines: null,
                  titleStyle: Theme.of(context).textTheme.headlineSmall)
              else Text(
                article.summary.trim().isEmpty
                    ? 'Kaynak bu haber için kısa açıklama paylaşmamış.'
                    : article.summary,
                style: const TextStyle(fontSize: 17, height: 1.7),
              ),
              const SizedBox(height: 20),
              const Text(
                'Kaynağın kısa açıklaması. Tam haber için özgün kaynağı ziyaret edin.',
              ),
              if (article.cveId != null) Text(article.cveId!),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => openArticleSource(context, article.url),
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Kaynağa git'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}