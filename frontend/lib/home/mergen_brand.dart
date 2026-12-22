import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The radar identity restored at the user's request.
class MergenBrand extends StatelessWidget {
  const MergenBrand({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = MergenColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        width: math.min(330, constraints.maxWidth),
        child: Semantics(
          label: 'Mergen ana sayfa logosu — radar',
          header: true,
          child: ExcludeSemantics(
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: palette.accent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.radar_rounded,
                    size: 34,
                    color: scheme.onPrimary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'MERGEN',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                            height: 1.1,
                            color: palette.text,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'HABER RADARI',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.5,
                          color: palette.muted,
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
    );
  }
}
