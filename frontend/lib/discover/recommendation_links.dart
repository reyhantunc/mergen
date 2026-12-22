import 'package:flutter/material.dart';

/// Separate editorial destinations; never mixed into news categories.
class RecommendationLinks extends StatelessWidget {
  const RecommendationLinks({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('İzle ve oku', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 6),
        const Text('Gündemin yanında, türüne göre yeni hikâyeler keşfet.'),
        const SizedBox(height: 12),
        LayoutBuilder(builder: (context, bounds) {
          final columns = bounds.maxWidth >= 1050 ? 3 : bounds.maxWidth >= 650 ? 2 : 1;
          final width = (bounds.maxWidth - 12 * (columns - 1)) / columns;
          return Wrap(spacing: 12, runSpacing: 12, children: [
            for (final item in const [
              (route: '/diziler', title: 'Dizi önerileri', subtitle: 'Aksiyon, bilim kurgu, dram ve daha fazlası', icon: Icons.live_tv_outlined),
              (route: '/filmler', title: 'Film önerileri', subtitle: 'Aksiyon, bilim kurgu, gerilim ve sinema hikâyeleri', icon: Icons.movie_outlined),
              (route: '/kitaplar', title: 'Kitap köşesi', subtitle: 'Roman, bilim kurgu, polisiye ve farklı okuma rotaları', icon: Icons.menu_book_outlined),
            ])
              SizedBox(width: width, child: Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: ValueKey('recommendation-${item.route}'),
                  onTap: () => Navigator.of(context).pushNamed(item.route),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Icon(item.icon, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(item.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        Text(item.subtitle, style: const TextStyle(height: 1.5)),
                      ])),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward, size: 18),
                    ]),
                  ),
                ),
              )),
          ]);
        }),
      ],
    ),
  );
}
