import 'package:flutter/material.dart';

/// Reading pages use the available desktop width without narrowing mobile text.
class ReadingRails extends StatelessWidget {
  const ReadingRails({
    super.key,
    required this.main,
    this.leading,
    this.trailing,
  });

  final Widget main;
  final Widget? leading, trailing;

  static bool hasLeading(double width, double textScale) =>
      width >= 1280 && textScale <= 1.4;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final three = hasLeading(bounds.maxWidth, scale);
      final side = bounds.maxWidth >= 1000 && scale <= 1.4;
      final central = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          main,
          if (!three && leading != null) ...[
            const SizedBox(height: 20),
            leading!,
          ],
          if (!side && trailing != null) ...[
            const SizedBox(height: 20),
            trailing!,
          ],
        ],
      );
      Widget scroll(Widget child, String name, {bool primary = false}) =>
          SingleChildScrollView(
            key: PageStorageKey(name),
            primary: primary,
            padding: const EdgeInsets.all(20),
            child: child,
          );
      if (!side) {
        return scroll(
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: central,
            ),
          ),
          'reading-main-scroll',
          primary: true,
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (three && leading != null)
            SizedBox(
              key: const ValueKey('reading-left-rail'),
              width: 240,
              child: scroll(leading!, 'reading-left-scroll'),
            ),
          Expanded(
            child: scroll(central, 'reading-main-scroll', primary: true),
          ),
          if (trailing != null)
            SizedBox(
              key: const ValueKey('reading-right-rail'),
              width: 300,
              child: scroll(trailing!, 'reading-right-scroll'),
            ),
        ],
      );
    },
  );
}
