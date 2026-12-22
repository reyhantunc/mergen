import '../theme/app_theme.dart';

import 'package:flutter/material.dart';

import 'artwork.dart';

const _destinations = [
  (
    title: 'Mergen Mola',
    route: '/mola',
    image: 'games',
    subtitle: 'Kısa oyunlar ve karar araçları',
  ),
  (
    title: 'Eğlencelik Testler',
    route: '/testler',
    image: 'quizzes',
    subtitle: 'Seçimlerini yap, eğlencelik sonucunu gör',
  ),
  (
    title: 'Astroloji',
    route: '/astroloji',
    image: 'astrology',
    subtitle: 'Burcunu seç, günün temasına göz at',
  ),
];

/// Browsable content destinations, shown even if the news API is unavailable.
class DiscoveryPanel extends StatelessWidget {
  const DiscoveryPanel({super.key});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Gündemden kısa bir mola',
        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
      SizedBox(height: 12),
      LayoutBuilder(
        builder: (context, bounds) {
          final columns = bounds.maxWidth >= 600
              ? 3
              : bounds.maxWidth >= 440
              ? 2
              : 1;
          final width = (bounds.maxWidth - 12 * (columns - 1)) / columns;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final item in _destinations)
                SizedBox(
                  width: width,
                  child: Material(
                    color: MergenColors.of(context).panel,
                    clipBehavior: Clip.antiAlias,
                    borderRadius: BorderRadius.circular(12),
                    child: Semantics(
                      button: true,
                      child: InkWell(
                        key: ValueKey('discovery-${item.route}'),
                        onTap: () =>
                            Navigator.of(context).pushNamed(item.route),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LocalPhoto(slug: item.image, height: 88),
                            Padding(
                              padding: EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.title,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Icon(
                                        Icons.north_east,
                                        size: 16,
                                        color: MergenColors.of(context).accent,
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    item.subtitle,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      height: 1.5,
                                      color: MergenColors.of(context).muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );
}
