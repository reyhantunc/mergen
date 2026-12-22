import 'package:flutter/material.dart';

import 'api.dart';

/// Publisher-supplied feed imagery; not a claim that it depicts the event.
class ArticleImage extends StatelessWidget {
  const ArticleImage({super.key, required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    final url = article.imageUrl;
    if (url == null) return const SizedBox.shrink();
    return Image.network(
      url,
      key: ValueKey('source-image-${article.id}-$url'),
      semanticLabel: '${article.title} — ${article.sourceName} kaynak görseli',
      fit: BoxFit.cover,
      // SDK 3.47 supports native HTML images, avoiding publisher CORS failures.
      // No custom headers: these are direct browser requests, not a proxy/copy.
      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
      errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final height = (constraints.maxWidth * 9 / 16).clamp(0.0, 190.0);
              return ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: double.infinity,
                  height: height,
                  child: child,
                ),
              );
            },
          ),
          const SizedBox(height: 6),
          Text(
            'Görsel: ${article.sourceName} · Kaynak akışından',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
