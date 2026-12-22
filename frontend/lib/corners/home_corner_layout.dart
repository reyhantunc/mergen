import 'package:flutter/material.dart';

/// Keeps supplemental content beside the feed, without narrowing mobile news.
class HomeCornerLayout extends StatelessWidget {
  const HomeCornerLayout({
    super.key,
    required this.content,
    required this.corners,
  });
  final Widget content;
  final Widget corners;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      if (bounds.maxWidth >= 900) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: content),
            const SizedBox(width: 24),
            SizedBox(width: 280, child: corners),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              key: const PageStorageKey('homepage-corners'),
              title: const Text('Sayfa köşeleri'),
              subtitle: const Text('Süper Lig ve Atatürk'),
              leading: const Icon(Icons.dashboard_outlined),
              childrenPadding: const EdgeInsets.all(12),
              children: [corners],
            ),
          ),
          const SizedBox(height: 24),
          content,
        ],
      );
    },
  );
}
