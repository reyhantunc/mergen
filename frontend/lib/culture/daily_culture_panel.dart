import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'daily_culture.dart';

/// Self-contained home panel: no assets, network content, preferences or routes.
/// The injected clock is an instant (UTC or local), never a Turkey wall clock.
class DailyCulturePanel extends StatefulWidget {
  const DailyCulturePanel({super.key, this.clock});
  final DateTime Function()? clock;

  @override
  State<DailyCulturePanel> createState() => _DailyCulturePanelState();
}

class _DailyCulturePanelState extends State<DailyCulturePanel>
    with WidgetsBindingObserver {
  late DateTime _instant;
  Timer? _timer;

  DateTime _readClock() => (widget.clock ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _instant = _readClock();
    WidgetsBinding.instance.addObserver(this);
    _schedule(_instant);
  }

  // Like the existing Atatürk quote, recheck at least once a minute and on
  // resume. Also target the exact next UTC+03 midnight (no minute-long lag).
  void _schedule(DateTime now) {
    _timer?.cancel();
    final date = now.toUtc().add(const Duration(hours: 3));
    final nextMidnight = DateTime.utc(
      date.year,
      date.month,
      date.day + 1,
    ).subtract(const Duration(hours: 3));
    final remaining = nextMidnight.difference(now.toUtc());
    final delay = remaining < const Duration(minutes: 1)
        ? remaining
        : const Duration(minutes: 1);
    _timer = Timer(delay, _refresh);
  }

  void _refresh() {
    final now = _readClock();
    if (turkeyDayNumber(now) != turkeyDayNumber(_instant)) {
      setState(() => _instant = now);
    }
    _schedule(now);
  }

  @override
  void didUpdateWidget(covariant DailyCulturePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.clock != widget.clock) _refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quote = cultureQuoteFor(_instant);
    final myth = cultureMythFor(_instant);
    final date = _instant.toUtc().add(const Duration(hours: 3));
    final label =
        '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.${date.year} · Türkiye UTC+03';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final sections = [
              _CultureCard(
                heading: 'Türk Büyüklerinden Günün Sözü',
                name: quote.author,
                body: '“${quote.quote}”',
                contextNote: quote.context,
                source: quote.source,
              ),
              _CultureCard(
                heading: 'Günün Türk Mitolojik Karakteri',
                name: myth.name,
                body: myth.summary,
                contextNote: myth.tradition,
                caveat: myth.caveat,
                source: myth.source,
              ),
            ];
            final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
            if (constraints.maxWidth >= 900 && scale <= 1.4) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: sections[0]),
                  const SizedBox(width: 12),
                  Expanded(child: sections[1]),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [sections[0], const SizedBox(height: 12), sections[1]],
            );
          },
        ),
        const SizedBox(height: 6),
        Text(
          '$label · Yedi yazar ve yedi karakter sırayla döner; yedi günde tekrar eder. '
          'Mit, destan ve inanç anlatıları tek ve değişmez bir panteon değildir.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
        ),
      ],
    );
  }
}

class _CultureCard extends StatelessWidget {
  const _CultureCard({
    required this.heading,
    required this.name,
    required this.body,
    required this.contextNote,
    required this.source,
    this.caveat,
  });
  final String? caveat;
  final String heading;
  final String name;
  final String body;
  final String contextNote;
  final CultureSource source;

  Future<void> _open(BuildContext context) async {
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(source.url),
        mode: LaunchMode.externalApplication,
        webOnlyWindowName: '_blank',
      );
    } catch (_) {
      // A failed platform handoff must not silently swallow the source action.
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kaynak açılamadı. Bağlantıyı yeniden deneyin.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              heading,
              style: theme.textTheme.titleSmall?.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            contextNote,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 12,
              height: 1.4,
            ),
          ),
          if (caveat != null) ...[
            const SizedBox(height: 4),
            Text(
              caveat!,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 6),
          TextButton(
            onPressed: () => _open(context),
            style: TextButton.styleFrom(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Kaynak: ${source.title}',
                  style: const TextStyle(fontSize: 12),
                ),
                Text(source.locator, style: const TextStyle(fontSize: 11)),
                const SizedBox(height: 4),
                Text(
                  source.url,
                  softWrap: true,
                  style: const TextStyle(
                    fontSize: 11,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
