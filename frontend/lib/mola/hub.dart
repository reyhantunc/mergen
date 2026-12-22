import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'preferences.dart';

class MolaEntry {
  const MolaEntry({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.builder,
  });
  final String id, title, description;
  final IconData icon;
  final WidgetBuilder builder;
}

class MolaHub extends StatefulWidget {
  const MolaHub({super.key, required this.entries, this.preferences});
  final List<MolaEntry> entries;
  final MolaPreferences? preferences;
  @override
  State<MolaHub> createState() => _MolaHubState();
}

class _MolaHubState extends State<MolaHub> {
  MolaPreferences? store;
  bool ready = false, showHidden = false, storageUnavailable = false;
  final sessionHidden = <String>{}, sessionKept = <String>{};
  Set<String> get hidden => store?.hidden ?? sessionHidden;
  Set<String> get kept => store?.kept ?? sessionKept;
  @override
  void initState() {
    super.initState();
    store = widget.preferences;
    ready = store != null;
    if (!ready) loadPreferences();
  }

  Future<void> loadPreferences() async {
    try {
      store = MolaPreferences(await SharedPreferences.getInstance());
    } catch (_) {
      storageUnavailable = true;
    }
    if (mounted) setState(() => ready = true);
  }

  Future<void> choose(String id, {bool keep = false, bool hide = false}) async {
    try {
      if (store != null) {
        if (keep) {
          await store!.setKept(id, !kept.contains(id));
        } else {
          await store!.setHidden(id, hide);
        }
      } else if (keep) {
        if (!sessionKept.remove(id)) sessionKept.add(id);
        sessionHidden.remove(id);
      } else {
        hide ? sessionHidden.add(id) : sessionHidden.remove(id);
        if (hide) sessionKept.remove(id);
      }
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Tercih kaydedilemedi. Tarayıcı depolama izinlerini kontrol et.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final visible = widget.entries
        .where((entry) => showHidden || !hidden.contains(entry.id))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Mergen Mola')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Kısa bir mola, tamamen sana ait.',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text('Reklamsız • Ücretsiz • Mergen’in kendi oyunları'),
            const SizedBox(height: 10),
            const Text(
              'Kalsın/Gizle tercihleri yalnızca bu tarayıcıya aittir; diğer ziyaretçileri etkilemez.',
            ),
            if (storageUnavailable)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Tarayıcı depolaması kullanılamıyor; tercihler yalnızca bu oturumda geçerli.',
                ),
              ),
            const SizedBox(height: 16),
            FilterChip(
              label: const Text('Gizlenenleri göster'),
              selected: showHidden,
              onSelected: (value) => setState(() => showHidden = value),
            ),
            const SizedBox(height: 20),
            if (visible.isEmpty)
              const Text(
                'Tüm oyunları gizledin. Geri getirmek için gizlenenleri göster.',
              ),
            LayoutBuilder(
              builder: (context, space) {
                final columns = space.maxWidth >= 1100
                    ? 3
                    : space.maxWidth >= 620
                    ? 2
                    : 1;
                final width = (space.maxWidth - 16 * (columns - 1)) / columns;
                return Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: visible
                      .map(
                        (entry) => SizedBox(
                          width: width,
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    entry.icon,
                                    size: 32,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    entry.title,
                                    style: const TextStyle(
                                      fontSize: 21,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (hidden.contains(entry.id))
                                    const Text('Bu tarayıcıda gizli'),
                                  const SizedBox(height: 10),
                                  Text(entry.description),
                                  const SizedBox(height: 20),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      FilledButton.icon(
                                        onPressed: () =>
                                            Navigator.of(context).push(
                                              MaterialPageRoute<void>(
                                                builder: (context) => Scaffold(
                                                  appBar: AppBar(
                                                    title: Text(entry.title),
                                                  ),
                                                  body: entry.builder(context),
                                                ),
                                              ),
                                            ),
                                        icon: const Icon(Icons.play_arrow),
                                        label: const Text('Oyna'),
                                      ),
                                      OutlinedButton.icon(
                                        key: ValueKey('keep-${entry.id}'),
                                        onPressed: ready
                                            ? () => choose(entry.id, keep: true)
                                            : null,
                                        icon: Icon(
                                          kept.contains(entry.id)
                                              ? Icons.star
                                              : Icons.star_border,
                                        ),
                                        label: Text(
                                          kept.contains(entry.id)
                                              ? 'Kalsın ✓'
                                              : 'Kalsın',
                                        ),
                                      ),
                                      TextButton(
                                        key: ValueKey('hide-${entry.id}'),
                                        onPressed: ready
                                            ? () => choose(
                                                entry.id,
                                                hide: !hidden.contains(
                                                  entry.id,
                                                ),
                                              )
                                            : null,
                                        child: Text(
                                          hidden.contains(entry.id)
                                              ? 'Göster'
                                              : 'Gizle',
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
