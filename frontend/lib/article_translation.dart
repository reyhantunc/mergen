import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'api.dart';

/// Both languages are visible together. Originals are never replaced or hidden.
/// Parent cards can wrap this widget in their existing link/tap handling.
class ArticleBilingualPreview extends StatelessWidget {
  const ArticleBilingualPreview({
    super.key,
    required this.article,
    this.showSummary = false,
    this.titleStyle,
    this.maxTitleLines = 3,
    this.maxSummaryLines = 3,
    this.compact = true,
  });
  final Article article;
  final bool showSummary, compact;
  final TextStyle? titleStyle;
  final int? maxTitleLines, maxSummaryLines;
  @override
  Widget build(BuildContext context) {
    final style = titleStyle ?? Theme.of(context).textTheme.titleMedium;
    Widget pane(bool translated) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (article.isEnglish) ...[
          Text(
            translated ? 'Türkçe · Otomatik çeviri' : 'English · Özgün',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 8),
        ],
        if (!translated || article.translationReady) ...[
          Text(
            translated ? article.translatedTitle! : article.title,
            style: style,
            maxLines: maxTitleLines,
            overflow: maxTitleLines == null ? null : TextOverflow.ellipsis,
          ),
          if (showSummary) ...[
            const SizedBox(height: 14),
            Text(
              translated
                  ? (article.translatedSummary?.trim().isNotEmpty ?? false)
                        ? article.translatedSummary!
                        : article.summary.trim().isEmpty
                        ? 'Kaynak kısa açıklama paylaşmamış.'
                        : 'Türkçe kısa açıklama henüz hazır değil. Özgün açıklama yanında korunuyor.'
                  : article.summary.trim().isEmpty
                  ? 'Kaynak bu haber için kısa açıklama paylaşmamış.'
                  : article.summary,
              style: TextStyle(fontSize: compact ? 13 : 17, height: 1.7),
              maxLines: maxSummaryLines,
              overflow: maxSummaryLines == null ? null : TextOverflow.ellipsis,
            ),
          ],
        ] else
          Text(switch (article.translationStatus) {
            'pending' =>
              'Türkçe çeviri hazırlanıyor. Özgün metin yanında okunabilir.',
            'error' =>
              'Türkçe çeviri tamamlanamadı. Otomatik olarak yeniden denenecek.',
            _ => 'Türkçe çeviri şu anda kullanılamıyor. Özgün metin korunuyor.',
          }),
        if (translated && !compact) ...[
          if (!article.translationReady) ...[
            const SizedBox(height: 14),
            const Text(
              'İsteğe bağlı dış hizmet: Google Translate yeni sekmede açılır. '
              'Yalnızca tıkladığınızda görünen özgün başlık ve kısa kaynak açıklaması '
              'Google’a gönderilir; Mergen içinde çeviri sağlamaz.',
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () async {
                  var opened = false;
                  try {
                    opened = await launchUrl(
                      Uri.https('translate.google.com', '/', {
                        'sl': 'en',
                        'tl': 'tr',
                        'op': 'translate',
                        'text': showSummary && article.summary.isNotEmpty
                            ? '${article.title}\n\n${article.summary}'
                            : article.title,
                      }),
                      mode: LaunchMode.externalApplication,
                      webOnlyWindowName: '_blank',
                    );
                  } catch (_) {
                    // Blocked popups/platform failures must keep originals readable.
                  }
                  if (!opened && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Google Translate açılamadı. Tarayıcı izinlerinizi kontrol edin.',
                        ),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.open_in_new),
                label: const Text('Google Translate ile aç'),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Text(
            'Yerel otomatik çeviri (QuickMT · CC BY 4.0) hata içerebilir; teknik kararlar için özgün kaynağı doğrulayın.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
    if (!article.isEnglish) return pane(false);
    return LayoutBuilder(
      builder: (context, constraints) {
        // Keep a real split whenever each language has a readable width.
        if (constraints.maxWidth >= 420) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: pane(true)),
              const SizedBox(width: 24),
              Expanded(child: pane(false)),
            ],
          );
        }
        // Narrow cards/phones retain both complete languages, never a toggle.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [pane(true), const Divider(height: 28), pane(false)],
        );
      },
    );
  }
}

/// Convenient headline-only alias; still bilingual, never Turkish-only.
class ArticleTranslationTitle extends StatelessWidget {
  const ArticleTranslationTitle({
    super.key,
    required this.article,
    this.style,
    this.maxLines = 3,
  });
  final Article article;
  final TextStyle? style;
  final int? maxLines;
  @override
  Widget build(BuildContext context) => ArticleBilingualPreview(
    article: article,
    titleStyle: style,
    maxTitleLines: maxLines,
  );
}
